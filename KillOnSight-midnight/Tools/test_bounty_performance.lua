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
local checked=0; local function check(v,msg) assert(v,msg); checked=checked+1 end
local function queued() local q=B.incoming; return q and q.last-q.first+1 or 0 end
local function resetTimers() timers={}; B.incomingPending=nil; B.refreshPending=nil end
local function drain() B.incomingPending=nil; B:DrainIncoming() end
local function offer(i) return {kind='B',id='1000.'..i,rev=1,target=name('Enemy','Target'..i),points=i,repeatable=false,active=true,note=''} end
local function claim(i) return {kind='C',id='2000.'..i,rev=1,bowner=a,bid='1000.'..i,brev=1,evidence='kill',target=name('Enemy','Target'..i)} end
local function decision(i) return {kind='D',id='3000.'..i,rev=1,cowner=b,cid='2000.'..i,bid='1000.'..i,brev=1,points=i,approved=true} end
for i=1,64 do assert(B:Accept(a,offer(i))); assert(B:Accept(b,claim(i))) end
local build=B.BuildDecisions; local rebuilds=0; B.BuildDecisions=function(self) rebuilds=rebuilds+1; return build(self) end
combat=true
for i=1,64 do if i%20==1 then now=now+10 end; B:Receive(B.prefix,B:Encode(decision(i)),'GUILD',a) end
check(queued()==64,'combat queue receives all valid messages'); check(not B.incomingPending and rebuilds==0,'combat no drain or rebuild'); drain(); check(queued()==64,'explicit combat drain blocked')
combat=false; B:ScheduleIncoming(); check(B.incomingPending~=nil,'resume schedules'); drain(); check(queued()==48,'16 message slice'); check(rebuilds==1,'one rebuild for 16 decisions'); check(B.leaders[b].points==136,'first slice leaderboard accurate')
while queued()>0 do drain() end
check(rebuilds==4,'64 decisions coalesced into 4 rebuilds'); check(B.leaders[b].points==2080 and next(B.index)==nil,'all historic decisions converge'); check(B:RecordCounts().total==192,'record counts correct')
now=now+20; local wire=B:Encode(decision(1)); B:Receive(B.prefix,wire,'GUILD',a); B:Receive(B.prefix,wire,'GUILD',a); check(queued()==1,'pending exact duplicate suppressed'); drain(); check(rebuilds==4,'stored exact duplicate no rebuild')
-- A roster-only online change does not rebuild historical decisions.
local before=calls; resetTimers(); for i=1,50 do B:ScheduleRosterRefresh() end
check(#timers==1,'50 roster events collapse to 1 timer'); online=false; timers[1].fn(); check(calls-before==3 and rebuilds==4,'one roster scan, no historical rebuild'); check(B.roster[a].online==false,'roster reflects changed status')
-- Cached replay scans at most 24 candidates even if none need sending.
B.pumpPending=true; B.queue={}; B.queued={}; B.relayJob={}; B.relaySeen={}; local frames=0
local original=B.RelayFrames; B.RelayFrames=function(self,owner,r) frames=frames+1; local f=original(self,owner,r); if f then self.relaySeen[f[1]]=now end; return f end
B:FillRelay(); check(frames<=24 and B.relayJob~=nil and #B.queue==0,'suppressed relay scan bounded'); local slices=1; while B.relayJob do B:FillRelay(); slices=slices+1; assert(slices<1000) end; check(frames==128,'entire offline cache examined'); B.RelayFrames=original
-- Concurrent hello requests share one response timer.
resetTimers(); B.replyPending=nil; B.lastReply=nil; B.peerHello={}; B.queue={}; B.queued={}; B.pumpPending=true; B:ProcessIncoming('H',a,now); B:ProcessIncoming('H',b,now); check(#timers==1 and B.replyPending,'coalesced hello response'); check(#B.queue==2,'individual acknowledgements retained')
-- Deferred queue is discarded on genuine guild scope change.
B.pumpPending=nil; now=now+20; combat=true; B:Receive(B.prefix,B:Encode(offer(90)),'GUILD',a); check(queued()==1,'scope test message queued'); GetGuildInfo=function() return 'Other Guild',nil,nil,'Tester' end; combat=false; B:RefreshRoster(); check(queued()==0 and not B:Record(a,'1000.90'),'scope isolation')
-- Profile wrappers return original values, then restore methods.
local ticks=0; debugprofilestop=function() ticks=ticks+0.01; return ticks end; B.Print=function() end
local old=B.BuildDecisions; B:PerformanceCommand('on'); B:BuildDecisions(); check(B.perfStats.BuildDecisions.n==1,'profiling counts calls'); B:PerformanceCommand('off'); check(B.BuildDecisions==old,'profiling disabled restores method')
print(checked..' stress assertions passed; 64 decisions: 4 rebuilds; 50 roster events: 1 scan; cache slices: '..slices)
