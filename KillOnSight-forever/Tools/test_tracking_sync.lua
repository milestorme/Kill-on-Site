local root=arg[1]
local toc=assert(io.open(root..'/KillOnSight-forever.toc','r') or io.open(root..'/KillOnSight.toc','r')); local retail=not toc:read('*a'):find('## Interface: 16001',1,true); toc:close()
local sep=retail and '-' or ' '
local function name(a,b) return a..sep..b end
local a,b,c=name('alpha','tester'),name('bravo','tester'),name('charlie','tester')
local now=100000; local combat=false; local timers={}; local calls=0
GetServerTime=function() return now end; time=os.time; date=os.date
InCombatLockdown=function() return combat end; IsInInstance=function() return false end
C_Timer={After=function(delay,fn) timers[#timers+1]={delay=delay,fn=fn} end}
GetGuildInfo=function() return 'Guild',nil,nil,'Tester' end; UnitFactionGroup=function() return 'Alliance' end; IsInGuild=function() return true end
RegionalUniqueNamesEnabled=function() return not retail end; UnitFullName=function() return 'Charlie','Tester' end; GetUnitName=function() return name('Charlie','Tester') end; UnitGUID=function() return 'Player-C' end
GetNumGuildMembers=function() return 3 end
local online=true; GetGuildRosterInfo=function(i) calls=calls+1; return ({name('Alpha','Tester'),name('Bravo','Tester'),name('Charlie','Tester')})[i],nil,i==3 and 0 or 2,nil,nil,nil,nil,nil,i==1 and online or i~=1,nil,nil,nil,nil,nil,nil,nil,({'Player-A','Player-B','Player-C'})[i] end
KillOnSightDB={}; dofile(root..'/Modules/PlayerIdentity.lua'); dofile(root..'/Modules/Util.lua')
for _,f in ipairs({'Core','Database','Claims','Sync','DeathRecap','Progress','Revenge','Tests'}) do dofile(root..'/Modules/Bounty/'..f..'.lua') end
local B=KillOnSight_Bounty; B.registered=true; B.sessionStarted=now; B:RefreshRoster(); assert(B:Ready()); timers={}
B.queue={}; B.queued={}; B.pumpPending=nil; B.mineJob=nil; B.relayJob=nil
local target=name('Enemy','One')
local other=name('Enemy','Two')
local sends=0
local function step()
 for i,t in ipairs(timers) do if t.delay==1.3 then table.remove(timers,i); t.fn(); return end end
 error('no pending timer')
end
SendAddonMessage=function() sends=sends+1; if sends==1 then return false elseif sends==2 then return true,3 end return 0 end
assert(B:Place(target,'',1,false))
step(); assert(#B.queue==1)
step(); assert(#B.queue==1)
step(); assert(sends==3 and #B.queue==0 and not B.lastSendError)
SendAddonMessage=function() error('temporary') end
B:Enqueue('H'); step(); step(); step(); assert(#B.queue==0 and B.lastSendError)
SendAddonMessage=function() return 3 end
B:Enqueue('old','k'); step(); B:Enqueue('new','k')
local sent
SendAddonMessage=function(_,w) sent=w end
combat=true; step(); assert(not sent and #B.queue==1)
combat=false; B:Pump(); step(); assert(sent=='new' and #B.queue==0)
B:Enqueue('H'); B.scope='changed'; step(); assert(sent=='new')
local cb,tick
CreateFrame=function() return {RegisterEvent=function() end,SetScript=function(_,_,fn) cb=fn end} end
C_Timer.NewTicker=function(d,fn) if d==10 then tick=fn end end
GetTime=function() return now end
local wins,claims,losses=0,0,0
KillOnSight_DB={StatsAddWin=function(_,n) wins=wins+1; assert(n==target,n) end,StatsAddLoss=function(_,n) losses=losses+1; assert(n==other,n) end}
B.OnConfirmedKill=function(_,n,g) assert(n==target and g=='Player-V'); claims=claims+1 end
B.CheckRevenge=function() end
B.RememberDeath=function() end
local D=dofile(root..'/Modules/Detector.lua')
local S=dofile(root..'/Modules/Midnight_Stats.lua')
local track
for i=1,100 do local k,v=debug.getupvalue(D.ObserveUnit,i); if k=='TrackEngagement' then track=v end end
assert(track)
track(other,nil,nil,'Player-X')
S:TouchEncounter('Player-V',target)
cb(nil,'PARTY_KILL','Player-C','Player-V')
assert(wins==1 and claims==1)
cb(nil,'PARTY_KILL','Player-C','Player-V')
assert(wins==1 and claims==1)
S:OnEvent('PLAYER_DEAD'); assert(losses==0)
C_DeathRecap={GetRecapEvents=function() return {{sourceGUID='Player-X',sourceName=other,overkill=1}} end}
S:OnEvent('PLAYER_DEAD'); assert(losses==1)
track(target,nil,nil,'Player-V')
track(other,nil,nil,'Player-X')
now=now+6
cb(nil,'PARTY_KILL','Player-C','Player-V')
assert(wins==2 and claims==2)
now=now+61; tick()
assert(not D:PopEngagementForGUID('Player-X'))
track(other,nil,nil,'Player-X'); S:OnResetStats(); assert(not D:PopEngagementForGUID('Player-X'))
print('PASS: retry, limits, supersession, combat, scope, GUIDs, duplicates, death attribution, expiry, reset')
