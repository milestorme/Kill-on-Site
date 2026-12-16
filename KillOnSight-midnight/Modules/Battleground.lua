-- Midnight BG Nearby Lite. Independent, transient, read-only tracking.
local BG = {}
_G.KillOnSight_BattlegroundTest = BG
local enabled, active, diagnostics = true, false, false
local L = _G.KillOnSight_L or {}
local T = _G.KillOnSight_BountyText or function(v) return v end
local function tr(k, fallback) local v=L[k]; return v and v~=k and v or fallback end
local byUnit, alerted, classCache = {}, {}, {}
local held, expiryPending = {}, false
-- Only public full names and validated class tokens, scoped to this BG.
local scoreClasses, scoreConflicts = {}, {}
local scorePending, lastScoreScan, lastScoreRequest = false, nil, nil
local scoreScans, scoreRequests, scoreRejected = 0, 0, 0
local SCORE_SCAN_INTERVAL, SCORE_REQUEST_INTERVAL, SCORE_LIMIT = 5, 20, 200
local HOLD_SECONDS = 30 -- matches normal Nearby inactive retention
local samples, identified, matches, conflicts, failures, removals = 0,0,0,0,0,0
local stats, registrations = {}, {}
local playerKey, pending, generation = nil, false, 0
local function say(s)
  if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffffcc55KoS BG:|r " .. s) end
end
local function classify(v)
  -- Never compare, format, index or test truthiness of an unchecked API result.
  if type(issecretvalue) ~= "function" then return "guard" end
  if issecretvalue(v) then return "secret" end
  if type(canaccessvalue) == "function" and not canaccessvalue(v) then return "secret" end
  if type(v) == "table" and type(issecrettable) == "function" and issecrettable(v) then return "secret" end
  if v == nil then return "nil" end
  return "public", v
end
local function checked(v)
  local ok, status, value = pcall(classify, v)
  if ok then return status, value end
  return "error"
end
local function read(fn, ...)
  if type(fn) ~= "function" then return "missing", nil, "missing" end
  local ok, a, b = pcall(fn, ...)
  if not ok then return "error", nil, "error" end
  local sa, va = checked(a)
  local sb, vb = checked(b)
  return sa, va, sb, vb
end
local Identity = _G.KillOnSight_Identity
local function full(a,b,realmStatus,allowLocal)
  if type(a) ~= "string" or a == "" or #a > 128 then return end
  local name=Identity:NormalizePlayerName(a)
  if not name then return end
  if name:find("-",1,true) then return name end
  if realmStatus=="public" and type(b)=="string" and b~="" then
    return Identity:Qualify(name,b)
  end
  if allowLocal and (realmStatus=="nil" or (realmStatus=="public" and b=="")) then
    return Identity:Qualify(name)
  end
end

local function inBG()
  local a, inside, b, kind = read(IsInInstance)
  return a == "public" and inside == true and b == "public" and kind == "pvp"
end
local function get(fn,...)
  local s,a,t,b=read(fn,...)
  if s=="error" or t=="error" then failures=failures+1 end
  return a,b,s,t
end
local function nameFor(unit)
  local n,n2,ns,nr=get(UnitName,unit)
  local f,f2,fs,fr=get(UnitFullName,unit)
  local x=get(GetUnitName,unit,true)
  -- Prefer an explicit qualified identity. An omitted realm on UnitName/UnitFullName
  -- denotes the local realm only when that return is actually public or nil.
  local a,b,c=full(x),full(f,f2,fr,true),full(n,n2,nr,true)
  local name=a or b or c
  if name and ((a and a:lower()~=name:lower()) or (b and b:lower()~=name:lower()) or (c and c:lower()~=name:lower())) then
    conflicts=conflicts+1; return nil
  end
  return name
end

local function profile()
  local db=_G.KillOnSight_DB
  return db and (db.activeProfile or (db.realmDB and db.realmDB.profile)) or {}
end
local function data()
  local db=_G.KillOnSight_DB
  return db and db.realmDB and db.realmDB.data
end
local function classValid(c)
  c = _G.KillOnSight_Util:PublicClass(c)
  return type(c)=="string" and RAID_CLASS_COLORS and RAID_CLASS_COLORS[c] and c or nil
end
local function resolveClass(key, liveClass)
  local d=data()
  local entry=d and d.players and d.players[key]
  local known=d and d.statsPlayers and d.statsPlayers[key]
  return classValid(liveClass) or classCache[key] or scoreClasses[key] or classValid(entry and entry.class) or classValid(known and known.classFile)
end
local function decorate(key, liveClass)
  local d=data()
  local entry=d and d.players and d.players[key]
  local kos=entry and (entry.type==nil or entry.type=="KoS" or entry.type==(_G.KillOnSight_L and _G.KillOnSight_L.KOS))
  local bounty=_G.KillOnSight_Bounty
  local offer=bounty and bounty.scope and bounty.index and bounty.index[key]
  local root=_G.KillOnSightDB
  local prefs=root and root.revengePreferences and playerKey and root.revengePreferences[playerKey]
  local store=root and root.bountyRevenge and playerKey and root.bountyRevenge[playerKey]
  local revenge=store and store[key]
  local now=revenge and get(GetServerTime)
  local pendingRevenge=revenge and not revenge.avenged and not revenge.skipped and (not prefs or prefs.enabled~=false) and type(now)=="number" and type(revenge.at)=="number" and now-revenge.at<=30*86400
  return kos==true, offer and type(offer.points)=="number" and offer.points or nil, pendingRevenge==true,
      resolveClass(key,liveClass)
end
local function tags(e, forAlert)
  local t=e.kos and "KoS" or ""
  local function append(v) t=t=="" and v or t.." / "..v end
  if e.bounty then append(T("Bounty").." "..e.bounty) end
  local root=_G.KillOnSightDB
  local prefs=root and root.revengePreferences and playerKey and root.revengePreferences[playerKey]
  if e.revenge and (forAlert or not prefs or prefs.nearbyTag~=false) then append(T("Revenge")) end
  return t
end
local function notify(e)
  if alerted[e.key] or not (e.kos or e.bounty or e.revenge) then return end
  local p=profile()
  local b=_G.KillOnSight_Bounty
  local root=_G.KillOnSightDB
  local rp=root and root.revengePreferences and playerKey and root.revengePreferences[playerKey]
  local soundWanted=e.kos or (e.bounty and (not b or not b.store or b.store.alerts~=false)) or (e.revenge and (not rp or rp.nearbyAlert~=false))
  if not soundWanted then return end
  alerted[e.key]=true; matches=matches+1
  if p.printToChat~=false then say(tr("BG_MATCH","%s — tracked enemy: %s"):format("|cffff5555"..e.name.."|r", tags(e,true))) end
  if p.enableSound~=false and p.nearbySound~=false then
    local v=math.max(0,math.min(100,tonumber(p.alertVolume) or 100))
    if v>0 then
      local level=math.max(1,math.min(10,math.floor(v/10+0.5)))
      get(PlaySoundFile,("Interface\\AddOns\\KillOnSight\\Sounds\\Volumes\\kos-%02d.mp3"):format(level),"Master")
      -- get() already counts caught API errors.
    end
  end
end
-- Pre-create plain, non-secure UI objects before entering instances. No unit frames or nameplate anchors.
local panel=CreateFrame("Frame",nil,UIParent)
local currentWidth=295
panel:SetSize(currentWidth,42); panel:SetPoint("CENTER",UIParent,"CENTER",280,80)
panel:SetFrameStrata("MEDIUM"); panel:SetClampedToScreen(true); panel:SetMovable(true)
local bg=panel:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.035,0.035,0.035,0.85)
local header=CreateFrame("Frame",nil,panel); header:SetPoint("TOPLEFT",5,-3); header:SetPoint("TOPRIGHT",-5,-3); header:SetHeight(24)
header:EnableMouse(true); header:RegisterForDrag("LeftButton")
-- Persist the independent BG window in the active options profile. Use its
-- top-left corner so changes to width/height do not shift the saved anchor.
local function positionProfile()
  local db=_G.KillOnSight_DB
  return db and (db.activeProfile or (db.realmDB and db.realmDB.profile))
end
local function finite(v)
  return type(v)=="number" and v==v and v>-math.huge and v<math.huge
end
-- Saved offsets are in UIParent units (the original BG scale was 1).
-- Convert to frame units so changing scale preserves the top-left location.
local currentScale=1
local function configuredScale()
  local p=profile()
  local scale=p.nearbyFrame and p.nearbyFrame.scale
  return finite(scale) and scale>0 and scale or 1
end
local function anchorPosition(x,y)
  panel:ClearAllPoints()
  panel:SetPoint("TOPLEFT",UIParent,"TOPLEFT",x/currentScale,y/currentScale)
end
local function restorePosition()
  local scale=configuredScale()
  if scale~=currentScale then panel:SetScale(scale); currentScale=scale end
  local p=positionProfile()
  local pos=p and p.bgNearbyPosition
  if type(pos)=="table" and finite(pos.x) and finite(pos.y) then
    anchorPosition(pos.x,pos.y)
  else
    panel:ClearAllPoints()
    panel:SetPoint("CENTER",UIParent,"CENTER",280,80)
  end
end
local dragging=false
local function finishDrag()
  if not dragging then return end
  dragging=false
  panel:StopMovingOrSizing()
  -- Read only the coordinates of our own plain frame and its UIParent.
  local _,left=read(panel.GetLeft,panel)
  local _,top=read(panel.GetTop,panel)
  local _,parentLeft=read(UIParent.GetLeft,UIParent)
  local _,parentTop=read(UIParent.GetTop,UIParent)
  if finite(left) and finite(top) and finite(parentLeft) and finite(parentTop) then
    local x,y=left*currentScale-parentLeft,top*currentScale-parentTop
    if finite(x) and finite(y) then
      local p=positionProfile()
      if p then p.bgNearbyPosition={x=x,y=y} end
      anchorPosition(x,y)
    end
  end
  -- StartMoving marks the frame user-placed; our SavedVariables own its layout.
  if panel.SetUserPlaced then panel:SetUserPlaced(false) end
end
header:SetScript("OnDragStart",function()
  local _,c=read(InCombatLockdown)
  if c==false and not dragging and profile().nearbyFrameLocked~=true then panel:StartMoving(); dragging=true end
end)
header:SetScript("OnDragStop",finishDrag)
panel:SetScript("OnHide",finishDrag)
local title=header:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("LEFT",4,0); title:SetText("KillOnSight |cffaaaaaa"..tr("BG_TITLE","BG Nearby").."|r")
local count=header:CreateFontString(nil,"OVERLAY","GameFontHighlight"); count:SetPoint("RIGHT",-4,0)
local rows={}; local maxRows=20
for i=1,maxRows do
  local r=CreateFrame("Frame",nil,panel); r:SetHeight(19); r:SetPoint("TOPLEFT",5,-27-(i-1)*19); r:SetPoint("TOPRIGHT",-5,-27-(i-1)*19)
  r.icon=r:CreateTexture(nil,"ARTWORK"); r.icon:SetSize(16,16); r.icon:SetPoint("LEFT",2,0)
  r.name=r:CreateFontString(nil,"OVERLAY","GameFontHighlight"); r.name:SetPoint("LEFT",22,0); r.name:SetJustifyH("LEFT")
  r.tag=r:CreateFontString(nil,"OVERLAY","GameFontHighlight"); r.tag:SetPoint("RIGHT",-2,0); r.tag:SetJustifyH("RIGHT")
  r:Hide(); rows[i]=r
end
local empty=panel:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); empty:SetPoint("TOPLEFT",9,-27); empty:SetText(tr("BG_EMPTY","No identified enemies"))
panel:Hide()
local function rank(e) return e.kos and 1 or e.bounty and 2 or e.revenge and 3 or 4 end
-- Font strings have only one horizontal anchor, so their measured width is not clipped
-- by the panel's previous width. All text is generated from public/local values.
local function textWidth(fs)
  local status,w=read(fs.GetStringWidth,fs)
  if status=="public" and type(w)=="number" and w>=0 and w<math.huge then return w end
  return nil
end
local entries,keys={},{}
local currentHeight, lastCount, lastAlpha, lastFont, lastSize = 42,nil,nil,nil,nil
local lastDefaultFont,lastFlags
-- Match regular Nearby's Unicode fallback and preserve the default font flags.
-- Cache the requested style even if a custom font is unavailable, to avoid
-- repeatedly trying an invalid file on every nameplate event.
local function applyTextFont(r, field, text, font, defaultFont, size, flags)
  local want=text:find("[\128-\255]") and defaultFont or font
  local key=field.."Font"
  if r[key]==want then return end
  local fs=r[field]
  if want then
    local ok,result=pcall(fs.SetFont,fs,want,size,flags)
    local _,actual=read(fs.GetFont,fs)
    if (not ok or result==false or actual~=want) and defaultFont and want~=defaultFont then
      pcall(fs.SetFont,fs,defaultFont,size,flags)
    end
  end
  r[key]=want
  if field=="name" then r.nw=nil else r.sw=nil end
end
local function render()
  if not active or not enabled then panel:Hide(); return end
  for i=#entries,1,-1 do entries[i]=nil end
  for k in pairs(keys) do keys[k]=nil end
  for _,e in pairs(byUnit) do
    if not keys[e.key] then entries[#entries+1]=e; keys[e.key]=true end
  end
  for key,e in pairs(held) do
    if not keys[key] then entries[#entries+1]=e; keys[key]=true end
  end
  table.sort(entries,function(a,b)
    local x,y=rank(a),rank(b)
    if x~=y then return x<y end
    if (a.expiresAt~=nil)~=(b.expiresAt~=nil) then return a.expiresAt==nil end
    return a.key<b.key
  end)
  local n=#entries
  local p=profile()
  -- Use the same visibility preference as the normal Nearby window. Keep
  -- collecting nameplate events while hidden so the first enemy shows it again.
  if p.showNearbyFrame==false or (p.nearbyAutoHide~=false and n==0) then
    panel:Hide()
    return
  end
  local cap=math.max(1,math.min(maxRows,math.floor(tonumber(p.nearbyMaxVisibleRows) or maxRows)))
  local alpha=math.max(0,math.min(1,tonumber(p.nearbyFrame and p.nearbyFrame.bgAlpha or p.nearbyAlpha) or .85))
  if alpha~=lastAlpha then bg:SetColorTexture(.035,.035,.035,alpha); lastAlpha=alpha end
  if not dragging and configuredScale()~=currentScale then restorePosition() end
  local nearby=_G.KillOnSight_Nearby
  local choice,font,size,defaultFont,defaultSize,flags=nearby:GetNameFontStyle(p)
  defaultFont=defaultFont or STANDARD_TEXT_FONT
  font=font or defaultFont
  size=size or defaultSize or 12
  flags=flags or ""
  local rowHeight=math.max(19,size+7)
  if size~=lastSize or font~=lastFont or defaultFont~=lastDefaultFont or flags~=lastFlags then
    for i,r in ipairs(rows) do
      r:SetHeight(rowHeight); r:ClearAllPoints(); r:SetPoint("TOPLEFT",5,-27-(i-1)*rowHeight); r:SetPoint("TOPRIGHT",-5,-27-(i-1)*rowHeight)
      r.nameFont,r.tagFont,r.nw,r.sw=nil,nil,nil,nil
    end
    lastSize,lastFont,lastDefaultFont,lastFlags=size,font,defaultFont,flags
  end
  local c=n>cap and (cap.."/"..n) or tostring(n)
  if c~=lastCount then count:SetText(c); lastCount=c end
  local tw,cw=textWidth(title),textWidth(count)
  local desired=tw and cw and (10+4+tw+12+cw+4) or currentWidth
  for i=1,maxRows do
    local r,e=rows[i],i<=cap and entries[i] or nil
    if e then
      local label=p.nearbyShowLastNames==false and e.name:match("^[^-]+") or e.name
      local tag=tags(e)
      applyTextFont(r,"name",label,font,defaultFont,size,flags)
      applyTextFont(r,"tag",tag,font,defaultFont,size,flags)
      if r.label~=label then r.name:SetText(label); r.label=label; r.nw=nil end
      if r.tagText~=tag then r.tag:SetText(tag); r.tagText=tag; r.sw=nil end
      if r.class~=e.class or not r.classSet then
        local color=e.class and RAID_CLASS_COLORS[e.class]
        if color then r.name:SetTextColor(color.r,color.g,color.b) else r.name:SetTextColor(1,1,1) end
        local coords=e.class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[e.class]
        if coords then r.icon:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"); r.icon:SetTexCoord(coords[1],coords[2],coords[3],coords[4]); r.icon:Show() else r.icon:Hide() end
        r.class=e.class; r.classSet=true
      end
      local priority=rank(e)
      if r.priority~=priority then
        if e.kos then r.tag:SetTextColor(1,.3,.3) elseif e.bounty then r.tag:SetTextColor(.77,.5,1) else r.tag:SetTextColor(1,.65,.35) end
        r.priority=priority
      end
      local opacity=e.expiresAt and .5 or 1
      if r.opacity~=opacity then r:SetAlpha(opacity); r.opacity=opacity end
      if not r.visible then r:Show(); r.visible=true end
      r.nw=r.nw or textWidth(r.name); r.sw=r.sw or textWidth(r.tag)
      local nw,sw=r.nw,r.sw
      if nw and sw then
        desired=math.max(desired,10+22+nw+(sw>0 and 12+sw or 0)+2)
      else
        desired=math.max(desired,currentWidth)
      end
    elseif r.visible then r:Hide(); r.visible=false end
  end
  if n==0 then
    empty:Show()
    local ew=textWidth(empty)
    desired=math.max(desired,ew and (18+ew) or currentWidth)
  else empty:Hide() end
  desired=math.ceil(desired)
  if desired~=currentWidth then
    panel:SetWidth(desired)
    currentWidth=desired
  end
  local height=31+math.max(1,math.min(n,cap))*rowHeight
  if height~=currentHeight then panel:SetHeight(height); currentHeight=height end
  panel:Show()
end
local function safeRender()
  local ok=pcall(render); if not ok then failures=failures+1 end
end
-- Options changes must take effect even when no nameplate events are arriving.
local lastProfile
function BG:RefreshVisibility()
  if active and enabled then
    local p=positionProfile()
    if lastProfile~=p then lastProfile=p; restorePosition() end
    safeRender()
  end
end
local function queueRender()
  if pending then return end
  if not C_Timer or type(C_Timer.After)~="function" then safeRender(); return end
  pending=true; local gen=generation
  C_Timer.After(.08,function() if gen~=generation then return end; pending=false; safeRender() end)
end
-- A single one-shot wakeup handles all held rows. No periodic polling, and
-- callbacks from a previous battleground or disabled session are ignored.
local function clock()
  local status,now=read(GetTime)
  if status=="public" and finite(now) then return now end
end
-- Do not inspect GUIDs, combat scores, or any other scoreboard fields.
local function publicField(row, field)
  local ok,v=pcall(function() return row[field] end)
  if not ok then failures=failures+1; return nil end
  local status,value=checked(v)
  if status=="error" then failures=failures+1 end
  return value
end
local function scoreRow(i)
  local modern=C_PvP and C_PvP.GetScoreInfo
  if type(modern)=="function" then
    local row=get(modern,i)
    if type(row)=="table" then
      local name=full(publicField(row,"name"),nil,"nil",true)
      local class=classValid(publicField(row,"classToken"))
      if name and class then return name,class end
    end
  end
  -- Legacy API returns classToken as its ninth result. Other fields are ignored.
  if type(GetBattlefieldScore)=="function" then
    local ok,name,_,_,_,_,_,_,_,class=pcall(GetBattlefieldScore,i)
    if not ok then failures=failures+1; return end
    local _,n=checked(name); local _,c=checked(class)
    return full(n,nil,"nil",true),classValid(c)
  end
end
local function updateRowClasses(key)
  local changed=false
  local function apply(e)
    if key and e.key~=key then return end
    local cf=resolveClass(e.key, nil)
    if e.class~=cf then e.class=cf; changed=true end
  end
  for _,e in pairs(byUnit) do apply(e) end
  for _,e in pairs(held) do apply(e) end
  if changed then queueRender() end
end
function BG:RefreshTracked(key)
  if not active or not enabled then return end
  local changed=false
  local function apply(e)
    if key and e.key~=key then return end
    local k,b,r,c=decorate(e.key,nil)
    if e.kos~=k or e.bounty~=b or e.revenge~=r or e.class~=c then
      e.kos,e.bounty,e.revenge,e.class=k,b,r,c; changed=true
      if not e.expiresAt then notify(e) end
    end
  end
  for _,e in pairs(byUnit) do apply(e) end
  for _,e in pairs(held) do apply(e) end
  -- Preferences can change the tag even if the record itself is unchanged.
  if changed or not key then queueRender() end
end
local function scanScoreboard()
  if not active or not enabled or not inBG() then return end
  local n=get(GetNumBattlefieldScores)
  if not finite(n) or n<1 then return end
  n=math.min(SCORE_LIMIT,math.floor(n))
  scoreScans=scoreScans+1
  local changed=false
  for i=1,n do
    local name,cf=scoreRow(i)
    if name and cf then
      local key=name:lower()
      if not scoreConflicts[key] then
        local old=scoreClasses[key]
        if old and old~=cf then
          scoreClasses[key]=nil; scoreConflicts[key]=true; changed=true
        elseif not old then scoreClasses[key]=cf; changed=true end
      end
    else scoreRejected=scoreRejected+1 end
  end
  if changed then updateRowClasses() end
end
local function queueScoreScan()
  if scorePending or not active or not enabled or type(GetNumBattlefieldScores)~="function" then return end
  local now=clock()
  if not now then return end
  local delay=lastScoreScan and math.max(0,lastScoreScan+SCORE_SCAN_INTERVAL-now) or 0
  local function run()
    scorePending=false; lastScoreScan=clock()
    local ok=pcall(scanScoreboard)
    if not ok then failures=failures+1 end
  end
  if delay==0 then run(); return end
  if not C_Timer or type(C_Timer.After)~="function" then return end
  scorePending=true; local gen=generation
  C_Timer.After(delay,function() if gen==generation then run() end end)
end
local function requestScores()
  if not active or not enabled or type(RequestBattlefieldScoreData)~="function" then return end
  -- Passive scoreboard events still work in combat. Only actively request out of combat.
  if get(InCombatLockdown)~=false then return end
  local now=clock()
  if not now or (lastScoreRequest and now-lastScoreRequest<SCORE_REQUEST_INTERVAL) then return end
  lastScoreRequest=now; scoreRequests=scoreRequests+1
  get(RequestBattlefieldScoreData)
end
local function startScoreboard()
  queueScoreScan(); requestScores()
end
local function scheduleExpiry()
  if expiryPending or not active or not enabled then return end
  local soonest
  for _,e in pairs(held) do
    if not soonest or e.expiresAt<soonest then soonest=e.expiresAt end
  end
  if not soonest then return end
  local now=clock()
  if not now or not C_Timer or type(C_Timer.After)~="function" then
    held={}; queueRender(); return
  end
  expiryPending=true
  local gen=generation
  C_Timer.After(math.max(.01,soonest-now),function()
    if gen~=generation then return end
    expiryPending=false
    if not active or not enabled then return end
    local t=clock()
    local changed=false
    for key,e in pairs(held) do
      if not t or e.expiresAt<=t then held[key]=nil; changed=true end
    end
    if changed then queueRender() end
    scheduleExpiry()
  end)
end
local function detach(unit)
  local e=byUnit[unit]
  if not e then return end
  byUnit[unit]=nil
  -- Another live token may still represent this exact player.
  for _,other in pairs(byUnit) do if other.key==e.key then return end end
  local now=clock()
  if now then
    e.expiresAt=now+HOLD_SECONDS
    held[e.key]=e
    scheduleExpiry()
  end
end
local function unitToken(unit)
  local s,u=checked(unit)
  if s=="public" and type(u)=="string" and u:match("^nameplate%d+$") then return u end
end
local function observe(u, source)
  if not active or not enabled or not inBG() then return end
  samples=samples+1
  local st
  if diagnostics then
    local combat=get(InCombatLockdown); local phase=combat==true and "combat" or combat==false and "peace" or "unknown"
    local group=source.."/"..phase; st=stats[group] or {0,0}; stats[group]=st; st[1]=st[1]+1
  end
  local exists=get(UnitExists,u); local player=get(UnitIsPlayer,u); local enemy=get(UnitIsEnemy,"player",u)
  if source=="plate" then detach(u) end -- release old occupant of a recycled token
  if exists~=true or player~=true or enemy~=true then return end
  local name=nameFor(u); if not name then return end
  identified=identified+1; if st then st[2]=st[2]+1 end
  local kd=_G.KillOnSight_BGKillDiagnostic
  if kd then kd:ObserveSafe(u,name) end
  local key=name:lower(); local _,class=get(UnitClass,u); class=classValid(class)
  if class and classCache[key]~=class then classCache[key]=class; updateRowClasses(key) end
  local kos,bounty,revenge,cf=decorate(key,class)
  local e={name=name,key=key,kos=kos,bounty=bounty,revenge=revenge,class=cf}
  if source=="plate" then
    held[key]=nil; byUnit[u]=e
    if not cf then requestScores() end
  end
  notify(e)
end
local lastMouse
local function safeObserve(unit,source)
  if not enabled or not active then return end
  local u=source=="plate" and unitToken(unit) or (source=="target" and "target" or source=="mouse" and "mouseover")
  if not u then return end
  if source=="mouse" then
    local now=clock()
    if now and lastMouse and now-lastMouse<.12 then return end
    lastMouse=now
  end
  local ok=pcall(observe,u,source)
  if not ok then failures=failures+1; if source=="plate" then detach(u) end end
  if source=="plate" then queueRender() end
end
local function clear()
  byUnit={}; held={}; scoreClasses={}; scoreConflicts={}; lastMouse=nil
  generation=generation+1; pending=false; expiryPending=false; scorePending=false
  lastScoreScan=nil; lastScoreRequest=nil; panel:Hide()
end
local function refresh()
  local now=inBG()
  if now and not active then
    clear(); alerted={}; classCache={}; stats={}; samples,identified,matches,conflicts,failures,removals=0,0,0,0,0,0
    local n=nameFor("player"); playerKey=n and n:lower()
    active=true
    scoreScans,scoreRequests,scoreRejected=0,0,0
    lastProfile=positionProfile(); restorePosition()
    if enabled then say(tr("BG_ACTIVE","Battleground Nearby Lite active.")); queueRender(); startScoreboard() end
  elseif active and not now then
    active=false; clear(); if enabled then say(tr("BG_LEFT","Left battleground. %d enemy identifications, %d tracked alerts."):format(identified,matches)) end
  end
end
local function report()
  say(("%s; %s; samples %d; enemy identities %d; tracked alerts %d; removals %d; conflicts %d; caught errors %d."):format(enabled and "ON" or "OFF",active and "in BG" or "outside BG",samples,identified,matches,removals,conflicts,failures))
  local cached,ambiguous=0,0
  for _ in pairs(scoreClasses) do cached=cached+1 end
  for _ in pairs(scoreConflicts) do ambiguous=ambiguous+1 end
  say(("Scoreboard classes: %d cached; %d scans; %d requests; %d rejected rows; %d ambiguous names."):format(cached,scoreScans,scoreRequests,scoreRejected,ambiguous))
  for g,s in pairs(stats) do say(g..": "..s[1].." samples; full enemy identities "..s[2]) end
  local bad={}; for e,ok in pairs(registrations) do if not ok then bad[#bad+1]=e end end
  if #bad>0 then say("Registration failed: "..table.concat(bad,", ")) end
end
local eventFrame=CreateFrame("Frame")
eventFrame:SetScript("OnEvent",function(_,event,...)
  if event=="PLAYER_LOGIN" or event=="PLAYER_ENTERING_WORLD" then refresh()
  elseif not active or not enabled then return
  elseif event=="NAME_PLATE_UNIT_ADDED" then safeObserve((...),"plate")
  elseif event=="NAME_PLATE_UNIT_REMOVED" then local u=unitToken((...)); if u and byUnit[u] then detach(u); removals=removals+1; queueRender() end
  elseif event=="PLAYER_TARGET_CHANGED" then safeObserve("target","target")
  elseif event=="UPDATE_MOUSEOVER_UNIT" then safeObserve("mouseover","mouse")
  elseif event=="UPDATE_BATTLEFIELD_SCORE" then queueScoreScan()
  elseif event=="PLAYER_REGEN_ENABLED" then
    for _,e in pairs(byUnit) do if not e.class then requestScores(); break end end
  end
end)
for _,e in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","PLAYER_TARGET_CHANGED","UPDATE_MOUSEOVER_UNIT","UPDATE_BATTLEFIELD_SCORE","PLAYER_REGEN_ENABLED"}) do registrations[e]=pcall(eventFrame.RegisterEvent,eventFrame,e) end
SLASH_KOSBGTEST1="/kosbg"
SlashCmdList.KOSBGTEST=function(msg)
  msg=(msg or ""):lower():match("^%s*(.-)%s*$")
  if msg=="off" then enabled=false; clear(); say(tr("BG_OFF","Disabled until /kosbg on or reload."))
  elseif msg=="on" then enabled=true; refresh(); if active then
    queueRender(); startScoreboard()
    -- Enumerate only accessible public plate tokens, never inspect protected frames.
    local plates=C_NamePlate and get(C_NamePlate.GetNamePlates)
    if type(plates)=="table" then pcall(function()
      for _,plate in ipairs(plates) do
        local status,p=checked(plate)
        if status=="public" then local u=publicField(p,"namePlateUnitToken"); if u then safeObserve(u,"plate") end end
      end
    end) end
  end; say(tr("BG_ON","Enabled."))
  elseif msg=="debug on" then diagnostics=true; say("BG diagnostics ON")
  elseif msg=="debug off" then diagnostics=false; say("BG diagnostics OFF")
  elseif msg=="report" or msg=="" then report()
  elseif msg=="target" then safeObserve("target","target"); report()
  else say(tr("BG_COMMANDS","Commands: report, on, off, target, debug on/off.")) end
end
