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
for i=1,10000 do hit(-1) end
assert(noteCalls<=2 and seen==1 and #DB:GetLastAttackers()==1,"burst work")
local burst=noteCalls
emit("SPELL_DAMAGE","Player-B","Red-Home",3,me,"Me",1,123,"Fire",4,99,-1)
hit(0);die(me,"Me")
assert(DB:StatsGetPlayer("Red-Other").loses==1 and not DB:StatsGetPlayer("Red").loses,"sole killer")
assert(B:PendingRevenge("Red-Other","Player-A"))
clock=clock+4
emit("SPELL_DAMAGE",me,"Me",1,"Player-A","Red-Other",3,123,"Fire",4,99,-1)
die("Player-A","Red-Other")
assert(not DB:StatsGetPlayer("Red-Other").wins and not B.store.records[B.me],"assist")
clock=clock+4
emit("SPELL_PERIODIC_DAMAGE",me,"Me",1,"Player-A","Red-Other",3,123,"Fire",4,100,5)
die("Player-A","Red-Other")
emit("PARTY_KILL",me,"Me",1,"Player-A","Red-Other",3)
assert(DB:StatsGetPlayer("Red-Other").wins==1 and not B:PendingRevenge("Red-Other","Player-A"))
local _,claim=next(B.store.records[B.me]);assert(claim.kind=="C" and claim.bowner=="ally-home" and claim.evidence=="kill")
emit("PARTY_KILL","Pet-1","Pet",0,"Player-B","Red-Home",3)
assert(DB:StatsGetPlayer("Red").wins==1)
clock=clock+4;hit(-1);die(me,"Me")
assert(DB:StatsGetPlayer("Red-Other").loses==1,"unknown death")
inside=true;hit(1);die(me,"Me")
assert(not B:PendingRevenge("Red-Other","Player-A"),"instance")
DB:GetProfile().controlSay=true
SendChatMessage=function(msg,ch) assert(ch=="SAY");chat[#chat+1]=msg end
C_UnitAuras={GetUnitAuraBySpellID=function() return {} end}
local function aura(event,id) emit(event,"Player-A","Red-Other",3,me,"Me",1,id,"Control") end
KillOnSight_ClassicAlerts:Reset()
aura("SPELL_AURA_APPLIED",6770);assert(not input.visible)
inside=false
for i,id in ipairs({6770,118,710}) do
 aura("SPELL_AURA_APPLIED",id);assert(input.visible and #chat==i-1)
 input:OnKeyDown(); aura("SPELL_AURA_REFRESH",id);input:OnKeyDown();assert(#chat==i)
 aura("SPELL_AURA_REMOVED",id)
end
aura("SPELL_AURA_APPLIED",6770);aura("SPELL_AURA_REMOVED",6770);input:OnKeyDown();assert(#chat==3)
assert(DB:AddPlayer("Twin-Other","KoS","note")); assert(not DB:LookupPlayer("Twin"))
assert(DB:AddPlayer("Twin-Home","KoS")); assert(DB:LookupPlayer("Twin"))
assert(DB:AddHonor("Red") and DB:LookupHonor("Red-Home") and not DB:LookupHonor("Red-Other"))
DB:Init();assert(DB:LookupPlayer("Twin-Other").reason=="note")
DB:ClearStatsPlayers();assert(not DB:StatsGetPlayer("Red-Other"))
print(build,GetLocale(),msg,"Classic replay OK. Burst metadata writes",burst)

DB:GetProfile().alertVolume=40
DB:ProfileCommand("copy PvP"); DB:Init()
assert(DB.profileName=="PvP" and DB:GetProfile().alertVolume==40)
DB:GetProfile().alertVolume=10; DB:ProfileCommand("rename World")
DB:ProfileCommand("use Default");DB:Init()
assert(DB:GetProfile().alertVolume==40 and DB.realmDB.classicProfiles.World.alertVolume==10)
DB:ProfileCommand("delete World");assert(not DB.realmDB.classicProfiles.World)
