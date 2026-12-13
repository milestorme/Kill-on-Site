local root=arg[1]
local timers={}
C_Timer={After=function(delay,fn) timers[#timers+1]={delay=delay,fn=fn} end}
GetServerTime=function() return 1000 end
time=os.time; date=os.date
KillOnSightDB={}
dofile(root..'/Modules/PlayerIdentity.lua')
dofile(root..'/Modules/Util.lua')
for _,f in ipairs({'Core','Database','Claims','Sync','DeathRecap','Progress','Revenge','Tests'}) do dofile(root..'/Modules/Bounty/'..f..'.lua') end
local B=KillOnSight_Bounty
local ok,msg=B:SelfTest(true); print(msg); assert(ok)
