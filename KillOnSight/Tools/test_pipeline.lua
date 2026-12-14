-- Standalone Lua smoke and event replay. No WoW account or external services.
local root=arg[1] or "."
local build=tonumber(arg[2]) or 11509
local clock,inside,noteCalls,seen,chat=1000,false,0,0,{}
local unpack=table.unpack or unpack
GetTime=function() return clock end; time=GetTime; GetServerTime=time; date=os.date
GetBuildInfo=function() return "", "", "",build end
GetRealmName=function() return "Home" end
UnitFactionGroup=function() return "Alliance" end
UnitName=function() return "Me","Home" end; UnitFullName=UnitName
UnitGUID=function(u) if u=="player" then return "Player-Me" elseif u=="pet" then return "Pet-1" end end
GetRealZoneText=function() return "World" end
GetLocale=function() return arg[3] or "enUS" end
IsInInstance=function() return inside end; InCombatLockdown=function() return false end
COMBATLOG_OBJECT_TYPE_PLAYER=1; COMBATLOG_OBJECT_REACTION_HOSTILE=2
bit={band=function(f,k) return math.floor(f/k)%2*k end}
SlashCmdList={}; C_Timer={After=function() end,NewTicker=function() return {} end}
DEFAULT_CHAT_FRAME={AddMessage=function() end}; PlaySoundFile=function() return true end
local frames={}
CreateFrame=function()
 local f={SetScript=function(t,k,v)t[k]=v end,RegisterEvent=function()end,SetSize=function()end,SetFrameStrata=function()end,SetPropagateKeyboardInput=function()end,EnableKeyboard=function()end,Show=function(t)t.visible=true end,Hide=function(t)t.visible=false end}
 frames[#frames+1]=f
 return f
end
local function loadmod(file) assert(loadfile(root.."/"..file..".lua"))("KillOnSight") end
loadmod("Locale/enUS")
if GetLocale()~="enUS" then loadmod("Locale/"..GetLocale()) end
loadmod("Locale/Bounty")
for _,file in ipairs({"PlayerIdentity","Database","Util","Detector","Bounty/Core","Bounty/Database","Bounty/Claims","Bounty/Sync","Bounty/DeathRecap","Bounty/Progress","Bounty/Revenge","Bounty/Tests","ClassicAlerts","Core"}) do loadmod("Modules/"..file) end
local input=frames[#frames-1]
local B,DB,core=KillOnSight_Bounty,KillOnSight_DB,KillOnSight_Core
DB:Init()
local ok,msg=B:SelfTest(true);assert(ok,msg)
local orig=DB.NoteEnemySeen
DB.NoteEnemySeen=function(self,...) noteCalls=noteCalls+1;return orig(self,...) end
KillOnSight_Nearby={Seen=function()seen=seen+1 end,ScheduleRefresh=function() end}
KillOnSight_GUI={IsOpen=function() return false end}
B.scope="test";B.me="me-home";B.rosterReady=true; B.roster={["me-home"]={},["ally-home"]={}}
B.store={records={},serials={}}; B:Changed()
assert(B:Accept("ally-home",{kind="B",id="1000.1",rev=1,points=10,target="Red-Other",active=true,note=""}))
local function emit(ev,src,sn,sf,dst,dn,df,...)
 local payload={...}
 CombatLogGetCurrentEventInfo=function() return clock,ev,false,src,sn,sf,0,dst,dn,df,0,unpack(payload) end
 core:OnEvent("COMBAT_LOG_EVENT_UNFILTERED")
end
local me="Player-Me"
local function die(id,n) emit("UNIT_DIED",nil,nil,0,id,n,3) end
local function hit(over) emit("SWING_DAMAGE","Player-A","Red-Other",3,me,"Me",1,100,over) end
-- Identical input sequence also works against the first rebuild with arg[4]="baseline".
local baseline=arg[4]=="baseline"
local D=KillOnSight_Detector
local jobs={}
C_Timer.After=function(delay,f) jobs[#jobs+1]=f end
local function drain()
  local peak,n=0,0
  while #jobs>0 do
    local before=seen
    table.remove(jobs,1)()
    peak=math.max(peak,seen-before)
    n=n+1; assert(n<2000,"timer loop")
  end
  return peak,n
end
local cls,reads,alerts,hidden=0,0,0,0
local lookup=DB.LookupPlayer
function DB:LookupPlayer(n) reads=reads+1;return lookup(self,n) end
GetPlayerInfoByGUID=function() cls=cls+1; return "Rogue","ROGUE" end
KillOnSight_Notifier={NotifyPlayer=function() alerts=alerts+1 end,NotifyGuild=function()alerts=alerts+1 end,NotifyHidden=function() hidden=hidden+1 end}
local function unitIndex(u) return tonumber(u:match("%d+")) or 1 end
local function who(i) return "Enemy"..i end
local function guid(i) return "Player-"..i end
local savedGUID=UnitGUID
UnitGUID=function(u) return savedGUID(u) or guid(unitIndex(u)) end
UnitFullName=function(u) if u=="player" then return "Me","Home" end; return who(unitIndex(u)),"Home" end
UnitExists=function() return true end
UnitCanAttack=UnitExists; UnitIsPlayer=UnitExists
UnitIsUnit=function()return false end
UnitClass=function()return "Rogue","ROGUE" end
GetGuildInfo=function() return "Rivals" end
UnitLevel=function()return 60 end
local function passive(i)
  emit("SPELL_CAST_SUCCESS",guid(i),who(i).."-Home",3,nil,nil,0,123,"Fire")
end
local function wave()
  for i=1,80 do passive(i) end
  for i=1,80 do D:CheckUnit("nameplate"..i) end
  for i=1,80 do D:CheckUnit("nameplate"..i) end
  for i=1,10000 do passive(1+i%80) end
end
wave()
local before=seen
local peak,batches=drain()
print("80 enemies, 10080 CLEU, 160 plate observations. Stats metadata writes",noteCalls,"Nearby calls",seen,"player lookups",reads,"GUID class requests",cls,"inline",before,"peak per drain",peak,"callbacks",batches)
for i=1,80 do
 local e=assert(DB:StatsGetPlayer(who(i)))
 assert(e.guild=="Rivals" and e.classFile=="ROGUE" and e.guid==guid(i),"enrichment")
end
if baseline then return end
assert(noteCalls==80 and seen==80 and reads==80 and cls==0 and before==0 and peak<=12)
-- An outcome arrives before its pending observation drains.
clock=clock+2
passive(81);passive(82);passive(83)
emit("PARTY_KILL",me,"Me",1,guid(82),who(82),3)
assert(not DB:StatsGetPlayer(who(81)))
local e=DB:StatsGetPlayer(who(82))
assert(e.wins==1 and e.seenCount==1)
drain(); D:Prune(clock+61)
assert(e.seenCount==1 and DB:StatsGetPlayer(who(81)).seenCount==1)
clock=clock+65
-- A single pending player merges target, mouseover, stealth and a hit.
DB:AddPlayer(who(90),"KoS")
passive(90)
D:CheckUnit("nameplate90")
emit("SPELL_AURA_APPLIED",guid(90),who(90),3,guid(90),who(90),3,1784,"Stealth")
emit("SPELL_CAST_SUCCESS",guid(90),who(90),3,nil,nil,0,1784,"Stealth")
emit("SWING_DAMAGE",guid(90),who(90),3,me,"Me",1,100,-1)
drain()
assert(alerts==1 and hidden==1 and DB:GetLastAttackers()[1].guid==guid(90))
DB:AddGuild("Rivals","Guild")
DB:AddHonor(who(91))
D:CheckUnit("nameplate91");drain();assert(alerts==1)
D:CheckUnit("nameplate92");drain();assert(alerts==2)
-- A reset must invalidate the old continuation, even if a new queue exists.
passive(95);DB:ClearStatsPlayers();passive(96);drain()
assert(not DB:StatsGetPlayer(who(95)) and DB:StatsGetPlayer(who(96)))
local t=0
debugprofilestop=function() t=t+1;return t end
for i=101,115 do passive(i) end
assert(drain()==1,"time budget")
debugprofilestop=nil
for i=200,800 do passive(i) end
drain()
for i=200,800 do assert(DB:StatsGetPlayer(who(i))) end
print("PASS: kill before drain, timeout, deduplication, Honor, reset, time budget and overflow")

-- Recycled nameplate token: a different GUID occupies the ninth slot.
local plates={}
for i=901,916 do plates[#plates+1]={namePlateUnitToken="nameplate"..i} end
D:ScanPlates(plates)
local previous=UnitGUID
UnitGUID=function(u)if u=="nameplate909" then return "Player-Changed" end;return previous(u) end
drain()
assert(DB:StatsGetPlayer(who(908)) and not DB:StatsGetPlayer(who(909)) and DB:StatsGetPlayer(who(910)))
-- Eighty attackers repeatedly hit the player in the same second.
clock=clock+1
DB:ClearLastAttackers()
local startWrites,startNearby=noteCalls,seen
for turn=1,125 do
 for i=1001,1080 do emit("SWING_DAMAGE",guid(i),who(i),3,me,"Me",1,40,-1) end
end
drain()
assert(#DB:GetLastAttackers()==80 and noteCalls-startWrites==80 and seen-startNearby==80)
clock=clock+2
for i=1081,1220 do D:Combat(guid(i),who(i),clock,true) end
assert(#DB:GetLastAttackers()==200 and not DB:UpdateLastAttackerGuildByGUID(guid(1001),"Gone"))
assert(DB:UpdateLastAttackerGuildByGUID(guid(1220),"Latest"))
assert(DB:GetLastAttackers()[1].guild=="Latest")
print("PASS: nameplate recycling, 10000 direct hits from 80 attackers, 200-row cap and guild index")
