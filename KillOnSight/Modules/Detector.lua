-- Classic observations. Unit tokens are volatile: capture the identity now,
-- merge by GUID and never resolve a token in a deferred database write.
local D={}
KillOnSight_Detector=D
local I,DB,L=KillOnSight_Identity,KillOnSight_DB,KillOnSight_L
local records,retries={},{}
local scan
local first,last,count,scheduled=nil,nil,0,nil
local LIMIT,SLICE=512,12
local function unlink(r)
  if not r.queued then return end
  if r.prev then r.prev.next=r.next else first=r.next end
  if r.next then r.next.prev=r.prev else last=r.prev end
  r.prev,r.next,r.queued=nil,nil,nil
  count=count-1
end

local function acquire(id,raw,now)
  if not id or id=="" then return end
  local r=records[id]
  if not r then
    if not raw or raw=="" then return end
    local name=I:ClassicName(raw)
    if not name or name=="" then return end
    r={id=id,name=name,full=I:Qualify(raw),last=now}
    records[id]=r
  elseif raw and not r.remote and raw:find("-",1,true) then
    -- Prefer explicit foreign realm data to an initially unqualified token.
    local name=I:ClassicName(raw)
    if name and name~=r.name then
      r.name,r.full,r.written=name,I:Qualify(raw),nil
      r.dirty=true
    end
  end
  r.remote=r.remote or (raw and raw:find("-",1,true))
  r.last=now
  return r
end

local function refresh(tab)
  local g=KillOnSight_GUI
  if g and g.QueueDetectionRefresh then g:QueueDetectionRefresh(tab) end
end

local function persist(r,now)
  if r.written and not r.dirty and now-r.written<5 then return end
  if not r.class and GetPlayerInfoByGUID then
    r.class=select(2,GetPlayerInfoByGUID(r.id))
  end
  DB:NoteEnemySeen(r.name,r.class,r.guild,r.id,r.full)
  refresh(4)
  r.written,r.dirty=now,nil
  if r.guild and r.guild~=r.savedGuild then
    r.savedGuild=r.guild
    if DB:UpdateLastAttackerGuildByGUID(r.id,r.guild) then refresh(3) end
  end
end

local function apply(r,now)
  unlink(r)
  local name=r.name
  local visible,hidden,level=r.visible,r.hidden,r.level
  r.visible,r.hidden,r.level=nil,nil,nil
  if visible then persist(r,now) end
  local player=DB:LookupPlayer(name)
  local honor=DB:LookupHonor(name)
  local guild=not player and not honor and r.guild and DB:LookupGuild(r.guild)
  local kind=player and L.KOS or guild and L.GUILD_KOS or nil
  local profile=DB:GetProfile()
  local nearby,notifier=KillOnSight_Nearby,KillOnSight_Notifier
  if honor then honor.lastSeenAt=time() end
  if visible and nearby and (not hidden or profile.stealthDetectAddToNearby~=false) then
    nearby:Seen(name,r.class,r.guild,kind,level,r.id,hidden~=nil)
    r.published=now
  end
  if hidden and notifier and profile.stealthDetectEnabled~=false then
    notifier:NotifyHidden(name,hidden,r.id,r.class)
  end
  if player and r.class and player.class~=r.class then DB:SetPlayerClass(name,r.class) end
  local entry=player or guild
  if not entry or not notifier then return end
  if r.alertEntry==entry and now-r.alertAt<(profile.throttleSeconds or 12) then return end
  r.alertEntry,r.alertAt=entry,now
  if player then
    DB:MarkSeenPlayer(name)
    notifier:NotifyPlayer(kind,name,player.reason)
  else
    DB:MarkSeenGuild(r.guild)
    notifier:NotifyGuild(kind,name,r.guild,guild.reason)
  end
end

local schedule
local function drain()
  local start=debugprofilestop and debugprofilestop()
  for i=1,SLICE do
    if not first then break end
    apply(first,GetTime())
    if start and debugprofilestop()-start>=0.8 then break end
  end
  if first then schedule() end
end
schedule=function()
  if scheduled then return end
  local token={}
  scheduled=token
  C_Timer.After(0,function()
    if scheduled~=token then return end
    scheduled=nil
    drain()
  end)
end
local function submit(r,now,visible,urgent)
  if visible then r.active=true; r.touched=now end
  if not r.dirty and not r.hidden and r.published and now-r.published<0.4 and not r.queued then return end
  r.visible=r.visible or visible
  if urgent then apply(r,now); return end
  if r.queued then return end
  if count>=LIMIT then apply(first,now) end
  r.queued=true; r.prev=last
  if last then last.next=r else first=r end
  last=r; count=count+1
  schedule()
end

function D:Combat(id,raw,now,attack,stealth)
  local r=id and records[id]
  if r and (not stealth or (r.hiddenAt and now-r.hiddenAt<8)) and r.logAt and now-r.logAt<1 and
      (not attack or (r.attackAt and now-r.attackAt<1)) then return end
  r=acquire(id,raw,now)
  if not r then return end
  if stealth and (not r.hiddenAt or now-r.hiddenAt>=8) then
    r.hiddenAt=now; r.hidden=stealth
  end
  local hit=attack and (not r.attackAt or now-r.attackAt>=1)
  if hit then r.attackAt=now end
  r.logAt=now
  submit(r,now,true,hit or r.hidden~=nil)
  if hit then
    DB:AddLastAttacker(r.name,id,GetRealZoneText and GetRealZoneText() or "",r.guild,r.class)
    refresh(3)
  end
end

function D:Resolve(id,raw,win,now)
  local r=acquire(id,raw,now)
  if not r then return end
  -- Consume only this player's outstanding work, never the whole raid.
  if r.queued then apply(r,now) end
  persist(r,now)
  if win then DB:StatsAddWin(r.name) else DB:StatsAddLoss(r.name) end
  DB:StatsAddSeenEncounter(r.name)
  r.active=nil
  refresh(4)
  return r.full
end

function D:Prune(now)
  for id,r in pairs(records) do
    if not r.queued then
      if r.active and now-r.touched>=60 then
        DB:StatsAddSeenEncounter(r.name)
        r.active=nil
        refresh(4)
      end
      if now-r.last>=60 then records[id]=nil end
    end
  end
end

function D:Reset(finish)
  if finish then
    for _,r in pairs(records) do
      if r.active then persist(r,GetTime()); DB:StatsAddSeenEncounter(r.name) end
    end
  end
  scan=nil
  records,retries={},{}
  first,last,count,scheduled=nil,nil,0,nil
  if KillOnSight_Nearby then KillOnSight_Nearby.plateNames={} end
end

local _toc = select(4, GetBuildInfo())
local IS_CLASSIC_CLAMP_CLIENT = (type(_toc) == "number") and (_toc >= 20505) and (_toc <= 50504)
local CLASSIC_CLAMP_MAX_YARDS = 28 -- roughly CheckInteractDistance(unit, 4)

local function IsWithinClassicClampRange(unit)
  if not unit then return true end

  -- Prefer a true yard distance if available.
  if UnitDistanceSquared then
    local d2 = UnitDistanceSquared(unit)
    if d2 then
      return d2 <= (CLASSIC_CLAMP_MAX_YARDS * CLASSIC_CLAMP_MAX_YARDS)
    end
  end

  -- Fallback: interaction distance (index 4 ~ 28 yards). Returns true/false/nil.
  if CheckInteractDistance then
    local ok = CheckInteractDistance(unit, 4)
    if ok ~= nil then return ok end
  end

  -- If the client can't answer, don't block detection.
  return true
end


local function retry(unit)
  if unit~="target" and unit~="mouseover" then return end
  local job=retries[unit]
  if not job then job={n=0}; retries[unit]=job end
  if job.pending or job.n>=10 then return end
  job.n=job.n+1; job.pending=true
  C_Timer.After(0.05,function()
    if retries[unit]~=job then return end
    job.pending=nil
    D:CheckUnit(unit)
  end)
end

function D:CheckUnit(unit,force)
  if not unit or not DB.realmDB then return end
  if force then retries[unit]=nil end
  if not UnitExists(unit) then return end
  local plate=unit:match("^nameplate")
  if plate and UnitIsVisible and UnitIsVisible(unit)==false then return end
  if not UnitIsPlayer(unit) or not UnitCanAttack("player",unit) or UnitIsUnit(unit,"player") then return end
  local id=UnitGUID(unit)
  if not id then retry(unit);return end
  local now=GetTime()
  local r=records[id]
  if not force and r and r.unitAt and now-r.unitAt<0.15 and r.unit==unit then return end
  local full=I:UnitPlayerName(unit) or UnitName(unit)
  if not full then retry(unit);return end
  retries[unit]=nil
  r=acquire(id,full,now)
  if not r then return end
  r.unitAt,r.unit=now,unit
  KillOnSight_ClassicAlerts:CheckTarget(unit,id,r.full)
  local visible=not IS_CLASSIC_CLAMP_CLIENT or DB:GetProfile().nearbyRangeClampEnabled==false or IsWithinClassicClampRange(unit)
  local class=select(2,UnitClass(unit))
  local guild=GetGuildInfo and GetGuildInfo(unit)
  local level=UnitLevel(unit)
  if class and class~=r.class then r.class=class; r.dirty=true end
  if guild and guild~="" and guild~=r.guild then r.guild=guild; r.dirty=true end
  if visible then
    if level and r.lastLevel~=level then r.dirty=true; r.lastLevel=level end
    r.level=level
    if plate and KillOnSight_Nearby then
      local n=KillOnSight_Nearby
      n.plateNames=n.plateNames or {}; n.plateNames[unit]=r.name
    end
  end
  submit(r,now,visible,not plate)
end


-- The periodic fallback is the only source that can enumerate a whole raid
-- in one call. Distribute reads and discard recycled tokens between slices.
function D:ScanPlates(plates)
  if scan or not plates or #plates==0 then return end
  local job={index=1}
  for _,p in ipairs(plates) do
    local unit=p.namePlateUnitToken
    local id=unit and UnitGUID(unit)
    if id then job[#job+1]=unit; job[#job+1]=id end
  end
  scan=job
  local function step()
    if scan~=job then return end
    local nearby=KillOnSight_Nearby
    if nearby and nearby.IsShown and not nearby:IsShown() then scan=nil; return end
    local stop=math.min(#job,job.index+15)
    for i=job.index,stop,2 do
      local unit=job[i]
      if UnitGUID(unit)==job[i+1] then D:CheckUnit(unit) end
    end
    job.index=stop+1
    if stop<#job then C_Timer.After(0,step) else scan=nil end
  end
  step()
end
