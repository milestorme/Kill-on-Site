-- Experimental, session-only BG kill attribution diagnostics. No claims or writes.
local D = {}
_G.KillOnSight_BGKillDiagnostic = D
local enabled, active, started = false, false, false
local counts, names, registrations = {}, {}, {}
local cacheSize, lastHonor, lastVictim = 0, nil, nil
local LIMIT = 200
local function bump(k) counts[k]=(counts[k] or 0)+1 end
local function n(k) return counts[k] or 0 end
local function say(s)
  if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffffcc55KoS BG kills:|r "..s) end
end
local function classify(v)
  if type(issecretvalue)~="function" then return "guard" end
  if issecretvalue(v) then return "secret" end
  if type(canaccessvalue)=="function" and not canaccessvalue(v) then return "secret" end
  if type(v)=="table" and type(issecrettable)=="function" and issecrettable(v) then return "secret" end
  if v==nil then return "nil" end
  return "public",v
end
local function checked(v)
  local ok,s,x=pcall(classify,v)
  if not ok then bump("errors"); return "error" end
  return s,x
end
local function read(fn,...)
  if type(fn)~="function" then return "missing" end
  local ok,v=pcall(fn,...)
  if not ok then bump("errors"); return "error" end
  return checked(v)
end
local function guid(v)
  local s,x=checked(v)
  if s~="public" then return s end
  if type(x)~="string" or #x>128 or not x:match("^[%w%-]+$") then return "invalid" end
  return "public",x
end
local function unitGuid(unit)
  local s,v=read(UnitGUID,unit)
  if s~="public" then return s end
  return guid(v)
end
local function fullName(v,second,realmStatus)
  if type(v)~="string" or #v>128 then return end
  local I=_G.KillOnSight_Identity
  local name=I:NormalizePlayerName(v)
  if not name then return end
  if name:find("-",1,true) then return name end
  if realmStatus=="public" or realmStatus=="nil" then return I:Qualify(name,second) end
end

local function inBG()
  if type(IsInInstance)~="function" then return false end
  local ok,a,b=pcall(IsInInstance)
  if not ok then bump("errors"); return false end
  local sa,x=checked(a); local sb,y=checked(b)
  return sa=="public" and x==true and sb=="public" and y=="pvp"
end
local function reset()
  counts,names={},{}; cacheSize=0; lastHonor,lastVictim=nil,nil
end
local function refresh()
  local now=inBG()
  if now and not active then reset(); started=true end
  active=now
  return now
end
-- Called only after BG Nearby has positively identified a public enemy name.
-- Never store restricted GUIDs, and never use a unit token as a victim identity.
function D:Observe(unit,name)
  if not enabled or not active then return end
  local s,g=unitGuid(unit); bump("obs_"..s)
  if s~="public" or not g:match("^Player%-") then return end
  local ns,public=checked(name)
  local clean=ns=="public" and fullName(public)
  if not clean then return end
  local old=names[g]
  if old==false then return end
  if old then
    if old:lower()~=clean:lower() then names[g]=false; bump("conflict") end
  elseif cacheSize<LIMIT then names[g]=clean; cacheSize=cacheSize+1
  else bump("cache_full") end
end
function D:ObserveSafe(unit,name)
  local ok=pcall(self.Observe,self,unit,name)
  if not ok then bump("errors") end
end
-- Independently probe documented name returns. This is a candidate only,
-- not evidence of enemy status, and cannot override conflicting observations.
local function apiName(g)
  if type(GetPlayerInfoByGUID)~="function" then bump("lookup_missing"); return end
  local ok,_,_,_,_,_,first,second=pcall(GetPlayerInfoByGUID,g)
  if not ok then bump("errors"); bump("lookup_error"); return end
  local a,f=checked(first); local b,s=checked(second)
  bump("lookup_"..a)
  if a~="public" then return end
  return fullName(f,b=="public" and s or nil,b)
end
local function partyKill(a,b)
  bump("party")
  local ks,k=guid(a); local vs,v=guid(b)
  bump("killer_"..ks); bump("victim_"..vs)
  if ks~="public" or vs~="public" then return end
  bump("both")
  if not v:match("^Player%-") then bump("nonplayer"); return end
  local _,me=unitGuid("player"); local _,pet=unitGuid("pet")
  if not me then bump("self_unavailable") end
  if (not me or k~=me) and (not pet or k~=pet) then bump("not_ours"); return end
  bump("ours"); if me and k==me then bump("player") else bump("pet") end
  local cached=names[v]; local candidate=apiName(v)
  if candidate then bump("api_named") end
  if cached==false or (cached and candidate and cached:lower()~=candidate:lower()) then bump("kill_conflict"); return end
  if not cached then if candidate then bump("api_only") else bump("unresolved") end; return end
  bump("enemy_named"); lastVictim=cached
  local B=_G.KillOnSight_Bounty
  if B and B.scope and B.index and B.index[cached:lower()] then bump("bounty") end
end
local function handle(event,...)
  if event=="PLAYER_LOGIN" or event=="PLAYER_ENTERING_WORLD" then refresh(); return end
  if not enabled or not active or not inBG() then return end
  if event=="PARTY_KILL" then partyKill(...)
  elseif event=="UNIT_DIED" then
    bump("died"); local s,g=guid((...)); bump("died_"..s)
    if s=="public" and g:match("^Player%-") then bump("died_player") end
  elseif event=="CHAT_MSG_COMBAT_HONOR_GAIN" then
    bump("honor"); local s,v=checked((...)); bump("honor_"..s)
    if s=="public" and type(v)=="string" then
      -- Example only; never parse chat into a kill claim. Strip chat markup.
      lastHonor=v:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("[%c|]", " "):sub(1,160)
    end
  elseif event=="PLAYER_PVP_KILLS_CHANGED" then bump("pvp") end
end
local frame=CreateFrame("Frame")
frame:SetScript("OnEvent",function(_,event,...)
  local ok=pcall(handle,event,...); if not ok then bump("errors") end
end)
local events={"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PARTY_KILL","UNIT_DIED","CHAT_MSG_COMBAT_HONOR_GAIN","PLAYER_PVP_KILLS_CHANGED"}
for _,e in ipairs(events) do registrations[e]=pcall(frame.RegisterEvent,frame,e) end
local function status(prefix)
  return ("%d public / %d secret / %d other"):format(n(prefix.."_public"),n(prefix.."_secret"),n(prefix.."_nil")+n(prefix.."_invalid")+n(prefix.."_guard")+n(prefix.."_error")+n(prefix.."_missing"))
end
function D:Report()
  say(("%s; %s; caught errors %d; no claims submitted."):format(enabled and "ON" or "OFF",active and "in BG" or started and "last BG" or "no BG yet",n("errors")))
  say(("PARTY_KILL %d; both GUIDs public %d; own player-victim kills %d (self %d / pet %d). "):format(n("party"),n("both"),n("ours"),n("player"),n("pet")))
  say("Killer GUID: "..status("killer").."; victim: "..status("victim"))
  say(("Enemy GUID observations: %s; cached %d; identity conflicts %d."):format(status("obs"),cacheSize,n("conflict")))
  say(("Own kills: exact observed enemy names %d; API-only candidates %d; unresolved %d; conflicts %d; bounty matches %d."):format(n("enemy_named"),n("api_only"),n("unresolved"),n("kill_conflict"),n("bounty")))
  say(("UNIT_DIED %d (public player GUID %d); honor chat %d (%s); PvP kill changes %d."):format(n("died"),n("died_player"),n("honor"),status("honor"),n("pvp")))
  if n("ours")>0 then say("Victim name API: "..status("lookup").."; full candidates "..n("api_named")) end
  if lastVictim then say("Last exact enemy victim: "..lastVictim) end
  if lastHonor then say("Last public honor message: "..lastHonor) end
  local bad={}; for _,e in ipairs(events) do if not registrations[e] then bad[#bad+1]=e end end
  if #bad>0 then say("Registration unavailable: "..table.concat(bad,", ")) end
end
SLASH_KOSBGKILL1="/kosbgkill"
SlashCmdList.KOSBGKILL=function(msg)
  msg=(msg or ""):lower():match("^%s*(.-)%s*$")
  if msg=="off" then enabled=false; say("Diagnostic disabled.")
  elseif msg=="on" then enabled=true; refresh(); say("Diagnostic enabled.")
  else D:Report() end
end
