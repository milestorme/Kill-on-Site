local B=_G.KillOnSight_Bounty
local U=_G.KillOnSight_Util
B.queue={}; B.queued={}; B.peerHello={}; B.rx={}; B.relayParts={}; B.relaySeen={}
local encoded=setmetatable({}, {__mode="k"})
local function storedWire(self,r)
  local wire=encoded[r]
  if not wire then wire=self:Encode(r); encoded[r]=wire end
  return wire
end
-- Replay records in small batches so a large guild cache cannot overflow the send queue.
function B:Enqueue(wire,id)
  if not self:Ready() or not self.registered or #wire>250 then return end
  local key=id or wire
  if self.queued[key] then
    local pending=self.queued[key]
    if pending.wire~=wire then pending.wire=wire; pending.retries=nil end
  else
    if #self.queue>=600 then return end
    local e={wire=wire,key=key,scope=self.scope,me=self.me}; self.queue[#self.queue+1]=e; self.queued[key]=e
  end
  if not self.fillingRelay then self:Pump() end
end
function B:RelayFrames(owner,r)
  local member=self.roster[owner]; if not member then return end
  local guid=member.guid or "-"
  if type(guid)~="string" or #guid>48 or guid:find("[%c|]") then return end
  local body=storedWire(self,r); if #body>250 then return end
  local base="R|"..owner.."|"..r.id.."|"..r.rev.."|"..guid.."|"
  local size=250-#base-4 -- one-digit part and total, each followed by a separator
  if size<40 then return end
  local n=math.ceil(#body/size); if n>9 then return end
  local frames={}
  for i=1,n do frames[i]=base..i.."|"..n.."|"..body:sub((i-1)*size+1,i*size) end
  return frames
end
-- Scan lazily: at most 24 candidates in a callback, even when every record is suppressed.
-- Record tables are append-only within a scope. A scope change cancels both cursors.
function B:FillRelay()
  local job=self.relayJob; if not job or self.fillingRelay then return end
  self.fillingRelay=true
  local examined=0
  while #self.queue<16 and examined<24 do
    if not job.records then
      local owner,records=next(self.store.records,job.owner)
      job.owner=owner; job.id=nil; examined=examined+1
      if not owner then self.relayJob=nil; break end
      if owner~=self.me and self.roster[owner] and self.roster[owner].online==false then job.records=records end
    else
      local id,r=next(job.records,job.id); job.id=id; examined=examined+1
      if not id then job.records=nil
      elseif self.roster[job.owner] and self.roster[job.owner].online==false then
        local frames=self:RelayFrames(job.owner,r)
        local seen=frames and self.relaySeen[frames[1]]
        if frames and (not seen or self:Now()-seen>=30) then for _,wire in ipairs(frames) do self:Enqueue(wire) end end
      end
    end
  end
  self.fillingRelay=nil
end
function B:PublishCached()
  if not self:Ready() or self.relayJob then return end
  self.relayJob={}; self:Pump()
end
function B:FillMine()
  local job=self.mineJob; if not job then return end
  local records=self.store.records[self.me] or {}
  self.fillingRelay=true
  local examined=0
  while #self.queue<16 and examined<16 do
    local id,r=next(records,job.id); job.id=id; examined=examined+1
    if not id then self.mineJob=job.again and {} or nil; break end
    -- Never overwrite a newer queued local update with history.
    if not self.queued[id] then self:Enqueue(storedWire(self,r),id) end
  end
  self.fillingRelay=nil
end
function B:ScheduleReply()
  if self.replyPending then return end
  local token={}; self.replyPending=token
  local delay=math.max(2,15-(self:Now()-(self.lastReply or 0)))
  C_Timer.After(delay,function()
    if self.replyPending~=token then return end
    self.replyPending=nil
    if not self:Ready() then return end
    self.lastReply=self:Now(); self:PublishMine(); self:ScheduleRelay()
  end)
end
function B:ScheduleRelay()
  if self.relayJob then self.relayAgain=true; return end
  if self.relayDelay or not C_Timer or not C_Timer.After then return end
  local token={}; self.relayDelay=token; self.relaySeen={}; self.relaySweepAt=nil
  local hash=0; for i=1,#self.me do hash=(hash*31+self.me:byte(i))%17 end
  C_Timer.After(2+hash*0.35,function()
    if self.relayDelay~=token then return end
    self.relayDelay=nil
    if self:Ready() then self:PublishCached() end
  end)
end
function B:Pump()
  if self.pumpPending or self:Blocked() or not self:Ready() then return end
  self:FillMine(); self:FillRelay()
  if #self.queue==0 then
    if self.mineJob or self.relayJob then
      self.pumpPending=true
      C_Timer.After(0.1,function() self.pumpPending=nil; self:Pump() end)
      return
    end
    if self.relayAgain then self.relayAgain=nil; self:ScheduleRelay() end
    return
  end
  local scope,me=self.scope,self.me
  self.pumpPending=true
  C_Timer.After(1.3,function()
    self.pumpPending=nil
    if scope~=self.scope or me~=self.me then self:Pump(); return end
    if self:Blocked() or not self:Ready() then return end
    local e=self.queue[1]; if not e then return end
    local retry=false
    local seen=self.relaySeen[e.wire]
    local relayOwner,relayID,relayRev=e.wire:match("^R|([^|]+)|([^|]+)|(%d+)|")
    local eligible=not relayOwner
    if relayOwner and self.roster[relayOwner] and self.roster[relayOwner].online==false and (not seen or self:Now()-seen>=30) then
      local r=self:Record(relayOwner,relayID)
      if r and r.rev==tonumber(relayRev) then
        for _,frame in ipairs(self:RelayFrames(relayOwner,r) or {}) do if frame==e.wire then eligible=true; break end end
      end
    end
    if eligible and e.scope==self.scope and e.me==self.me and self:Read(GetGuildInfo,"player") and self:Key(_G.KillOnSight_Identity:UnitPlayerName("player"))==self.me then
      local guild=self:Read(GetGuildInfo,"player"); local faction=self:Read(UnitFactionGroup,"player")
      if type(guild)=="string" and type(faction)=="string" and faction..":"..guild==e.scope then
        local f=(C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage
        local wire=e.wire
        local ok,result,code=pcall(f,self.prefix,wire,"GUILD")
        result,code=U:PublicValue(result),U:PublicValue(code)
        -- Legacy clients may return nothing or a boolean. Newer clients
        -- return the enum directly or after a compatibility boolean.
        if type(code)=="number" then result=code end
        local success=Enum and Enum.SendAddonMessageResult and Enum.SendAddonMessageResult.Success or 0
        if not ok or result==false or (type(result)=="number" and result~=success) then
          self.lastSendError=tostring(result)
          if e.wire==wire and (e.retries or 0)<2 then
            e.retries=(e.retries or 0)+1
            retry=true
          end
        else
          self.lastSendError=nil
        end
        if e.wire~=wire then retry=true end
      end
    end
    -- Recheck guild, character, combat and relay eligibility on every attempt.
    if not retry and self.queue[1]==e then
      table.remove(self.queue,1)
      self.queued[e.key]=nil
    end
    self:RefreshSyncDisplay(); self:Pump()
  end)
end
function B:PublishMine()
  if not self:Ready() then return end
  if self.mineJob then self.mineJob.again=true; return end
  self.mineJob={}; self:Pump()
end
function B:Hello(force)
  local T=_G.KillOnSight_BountyText or function(s) return s end
  if not self:Ready() or not self.registered then return false,T("Guild roster unavailable. Press Sync.") end
  if self:Blocked() then return false,T("Synchronization unavailable during combat or instances.") end
  local now=self:Now(); if self.helloAt and now-self.helloAt<20 then return false,T("Sync cooldown: %d seconds."):format(20-(now-self.helloAt)) end
  self.helloAt=now; self:BeginSync(force==true); self:Enqueue("H"); self:PublishMine(); return true
end
function B:ReceiveRelay(wire,sender,now)
  local author,id,rev,guid,part,total,body=wire:match("^R|([^|]+)|(%d+%.%d+)|(%d+)|([^|]+)|(%d)|(%d)|(.*)$")
  if not author or #id>22 or #rev>10 or #guid>48 or author~=self:Key(author) or author==self.me or author==sender then return end
  local member=self.roster[author]
  if not member or member.online~=false or (member.guid and guid~=member.guid) then return end
  part,total=tonumber(part),tonumber(total)
  if part<1 or total<1 or part>total or #body==0 then return end
  self.relayParts=self.relayParts or {}; self.relaySeen=self.relaySeen or {}
  local known=self.relaySeen[wire]
  if known and now-known<30 then
    if self.syncSession then self:SyncObserved(sender) end
    return
  end
  local key=sender.."|"..author.."|"..id.."|"..rev.."|"..guid
  if not self.partsSweepAt or now-self.partsSweepAt>=5 then
    self.partsSweepAt=now
    for k,v in pairs(self.relayParts) do if now-v.at>45 then self.relayParts[k]=nil end end
  end
  local entry=self.relayParts[key]
  if entry and now-entry.at>45 then self.relayParts[key]=nil; entry=nil end
  if not entry then
    local count=0; for _ in pairs(self.relayParts) do count=count+1 end
    if count>=128 then return end
    entry={at=now,total=total,parts={},frames={},bytes=0,n=0}; self.relayParts[key]=entry
  end
  if entry.total~=total or (entry.parts[part] and entry.parts[part]~=body) then self.relayParts[key]=nil; return end
  if not entry.parts[part] then
    entry.parts[part]=body; entry.frames[part]=wire; entry.bytes=entry.bytes+#body; entry.n=entry.n+1
  end
  if entry.bytes>250 then self.relayParts[key]=nil; return end
  if entry.n~=total then return end
  self.relayParts[key]=nil
  local r=self:Decode(table.concat(entry.parts))
  if not r or r.id~=id or r.rev~=tonumber(rev) then return end
  local prior=self:Record(author,id); local ok=self:Accept(author,r,true); local old=self:Record(author,id)
  local equivalent=ok or (old and storedWire(self,old)==self:Encode(r))
  if equivalent then
    self:SyncObserved(sender,r,prior,ok,true)
    -- Only suppress equivalent frames after a complete valid record arrived.
    if not self.relaySweepAt or now-self.relaySweepAt>=30 then
      self.relaySweepAt=now
      for k,v in pairs(self.relaySeen) do if now-v>=30 then self.relaySeen[k]=nil end end
    end
    for _,frame in ipairs(entry.frames) do self.relaySeen[frame]=now end
  end
end
function B:Receive(prefix,wire,channel,sender)
  if (issecretvalue and (issecretvalue(prefix) or issecretvalue(wire) or issecretvalue(channel) or issecretvalue(sender))) then return end
  if prefix~=self.prefix or channel~="GUILD" or not self:HasStore() or type(wire)~="string" or #wire>250 or wire:find("%c") then return end
  local owner=self:Key(sender); if not owner or owner==self.me then return end
  if not self.roster[owner] and not (self==B and (self.rosterRefreshPending or self.rosterRefreshDeferred or not self.rosterReady)) then return end
  local now=self:Now(); local rate=self.rx[owner]
  if not self.roster[owner] and not rate then
    local n=0; for _ in pairs(self.rx) do n=n+1 end; if n>=2000 then return end
  end
  if not rate or now-rate.at>=10 then rate={at=now,n=0}; self.rx[owner]=rate end
  rate.n=rate.n+1; if rate.n>30 then return end
  if self~=B then self:ProcessIncoming(wire,owner,now); return end
  local q=self.incoming
  if not q then q={first=1,last=0,keys={}}; self.incoming=q end
  local key=owner.."|"..wire
  if q.keys[key] then return end
  if q.last-q.first+1>=8192 then self.incomingOverflow=true; return end
  q.last=q.last+1; q[q.last]={wire=wire,owner=owner,at=now,key=key}; q.keys[key]=true
  self:ScheduleIncoming()
end
function B:ScheduleIncoming(delay)
  if self.incomingPending or self:Blocked() or not self:Ready() or self.rosterRefreshPending or self.rosterRefreshDeferred then return end
  if not self.incoming and not self.incomingOverflow then return end
  local token={}; self.incomingPending=token
  C_Timer.After(delay or 0.2,function()
    if self.incomingPending~=token then return end
    self.incomingPending=nil
    if self:Blocked() or not self:Ready() or self.rosterRefreshPending or self.rosterRefreshDeferred then return end
    self:DrainIncoming()
  end)
end
function B:DrainIncoming()
  local q=self.incoming
  if self:Blocked() or not self:Ready() then return end
  if q then
    self.processingIncoming=true
    local start=type(debugprofilestop)=="function" and debugprofilestop()
    local count=0
    while q.first<=q.last and count<16 do
      local item=q[q.first]; q[q.first]=nil; q.first=q.first+1; q.keys[item.key]=nil
      count=count+1
      -- Only historical data can safely share a derived-state rebuild. Flush
      -- before current decisions/withdrawals so live notifications remain consistent.
      local at=tonumber(item.wire:match("^[BCD]|(%d+)%."))
      local historical=item.wire:sub(1,2)=="R|" or (at and (at<(self.sessionStarted or item.at) or item.at-at>120) and not item.wire:match("^B|[^|]+|2|"))
      if not historical then self:FlushIncomingChanges() end
      self.bulkIncoming=historical and true or nil
      if self.roster[item.owner] then self:ProcessIncoming(item.wire,item.owner,item.at) end
      if start and debugprofilestop()-start>=0.8 then break end
    end
    self.bulkIncoming=nil; self:FlushIncomingChanges(); self.processingIncoming=nil
    if q.first>q.last then self.incoming=nil end
  end
  if self.incoming then self:ScheduleIncoming(0.05)
  elseif self.incomingOverflow then
    -- The queue is bounded; request a recovery replay instead of silently losing records.
    local wait=math.max(0,20-(self:Now()-(self.helloAt or 0)))
    if wait>0 then self:ScheduleIncoming(wait+0.1)
    else self.incomingOverflow=nil; self:Hello() end
  end
end
function B:ProcessIncoming(wire,owner,now)
  if wire=="H" then
    self:Enqueue("A|"..owner)
    if not self.peerHello[owner] or now-self.peerHello[owner]>=30 then
      self.peerHello[owner]=now; self:ScheduleReply()
    end
    return
  end
  if wire=="A|"..self.me then if self.syncSession then self:SyncObserved(owner) end; return end
  if wire:sub(1,2)=="R|" then self:ReceiveRelay(wire,owner,now); return end
  -- Skip parsing/normalizing exact immutable duplicates. Cached records must
  -- still go through Accept so the real author can correct or confirm them.
  local _,id,rev=wire:match("^([BCD])|([^|]+)|(%d+)|")
  local old=id and self:Record(owner,id)
  if old and not old.cached and old.rev>=tonumber(rev) then
    if old.rev==tonumber(rev) and storedWire(self,old)==wire then self:SyncObserved(owner,nil,old,false,false) end
    return
  end
  local r=self:Decode(wire)
  if r then
    old=self:Record(owner,r.id); local ok=self:Accept(owner,r)
    if ok or (old and storedWire(self,old)==self:Encode(r)) then self:SyncObserved(owner,r,old,ok,false) end
  end
end

-- UI-only feedback. Acknowledgements are optional; older clients ignore them.
local T=_G.KillOnSight_BountyText or function(s) return s end
local function text(s) return tostring(s or ""):gsub("|","||") end
function B:SyncPrefs(create)
  return self:ProgressPrefs(create) or {}
end
function B:SyncDisplay()
  if not self.syncScope or self.syncScope~=self.scope then return T("No synchronization activity") end
  local peers=0; for _ in pairs(self.syncPeers or {}) do peers=peers+1 end
  local at=self.syncActivity and date("%H:%M:%S",self.syncActivity) or "--"
  return (self.syncMessage or T("No synchronization activity")).."   —   "..T("Peers: %d / Queued: %d / Activity: %s"):format(peers,#self.queue,at)
end
function B:RefreshSyncDisplay()
  if self~=B or not self.panel or not self.panel:IsVisible() or not self.panel.syncStatus or self.syncDisplayPending then return end
  self.syncDisplayPending=true
  C_Timer.After(0.5,function()
    self.syncDisplayPending=nil
    if self.panel and self.panel:IsVisible() and self.panel.syncStatus then self.panel.syncStatus:SetText(self:SyncDisplay()) end
  end)
end
function B:SyncFeedback(message,manual)
  if self~=B then return end
  self.syncScope=self.scope; self.syncMessage=message
  local prefs=self:SyncPrefs()
  if (manual and prefs.syncManual~=false) or (not manual and prefs.syncLogin~=false) then self:Print(message) end
  self:RefreshSyncDisplay()
end
function B:BeginSync(manual)
  if self~=B then return end
  local now=self:Now()
  local job={scope=self.scope,me=self.me,manual=manual,started=now,last=now,new=0,updated=0,peers={}}
  self.syncSession=job; self.syncPeers=job.peers; self.syncActivity=now
  self:SyncFeedback(T("Requesting guild synchronization..."),manual)
  local function finish()
    if self.syncSession~=job then return end
    if self.scope~=job.scope or self.me~=job.me or not self:Ready() then self.syncSession=nil; return end
    local elapsed=self:Now()-job.started; local quiet=self:Now()-job.last
    if elapsed<120 and quiet<25 then C_Timer.After(math.max(1,math.min(25-quiet,120-elapsed)),finish); return end
    self.syncSession=nil
    local n=0; for _ in pairs(job.peers) do n=n+1 end
    local message=n==0 and T("No guild sync responses observed yet.") or T("Sync responses: %d new bounties, %d other record changes, %d peers."):format(job.new,job.updated,n)
    self:SyncFeedback(message,job.manual)
  end
  C_Timer.After(25,finish)
end
function B:SyncObserved(sender,r,old,accepted,relay)
  if self~=B then return end
  local now=self:Now(); self.syncActivity=now; self.syncScope=self.scope
  local job=self.syncSession
  if job and job.scope==self.scope and job.me==self.me then
    job.peers[sender]=true; job.last=now
    if accepted and r then if r.kind=="B" and r.active and not old then job.new=job.new+1 else job.updated=job.updated+1 end end
  end
  if not accepted or not r or relay or job then self:RefreshSyncDisplay(); return end
  -- Live notices only for newly accepted, recent direct records. Never announce cached history.
  local at=tonumber(r.id:match("^(%d+)%."))
  if not (r.kind=="B" and old and not old.cached and old.active and not r.active) and (not at or at<(self.sessionStarted or now) or now-at>120 or at>now+5) then self:RefreshSyncDisplay(); return end
  local prefs=self:SyncPrefs(); local message
  if r.kind=="B" then
    local k=sender.."|"..self:Key(r.target)
    self.noticeWithdrawals=self.noticeWithdrawals or {}
    if old and old.active and not r.active then
      self.noticeWithdrawals[k]={at=now,points=r.points}
      if prefs.noticeWithdraw==true then message=T("Guild bounty withdrawn: %s (%s)"):format(text(r.target),text(self.roster[sender].name)) end
    elseif not old and r.active then
      local previous=self.noticeWithdrawals[k]; self.noticeWithdrawals[k]=nil
      if previous and now-previous.at<=30 and r.points>previous.points then
        if prefs.noticeIncrease~=false then message=T("Guild bounty increased: %s — %d points (%s)"):format(text(r.target),r.points,text(self.roster[sender].name)) end
      elseif prefs.noticeNew~=false then
        message=T("New guild bounty: %s — %d points (%s)"):format(text(r.target),r.points,text(self.roster[sender].name))
        if r.note~="" then message=message.." — "..text(r.note) end
      end
      if message and prefs.noticeSound==true and not self:Blocked() and _G.KillOnSight_AlertAudio then pcall(_G.KillOnSight_AlertAudio.Play,_G.KillOnSight_AlertAudio,"nearby") end
    end
    -- Bound temporary withdrawal hints; never retain them indefinitely.
    for key,v in pairs(self.noticeWithdrawals) do if now-v.at>30 then self.noticeWithdrawals[key]=nil end end
  elseif r.kind=="C" and not old and r.bowner==self.me and prefs.noticeClaim~=false then
    message=T("New claim on your bounty: %s (%s)"):format(text(r.target),text(self.roster[sender].name))
  elseif r.kind=="D" and not old and r.approved and r.cowner~=self.me and prefs.noticeComplete==true and self.decisions[r.cowner.."|"..r.cid]=="Approved" then
    local claim=self:Record(r.cowner,r.cid)
    if claim then message=T("Guild bounty completed: %s — %d points"):format(text(claim.target),r.points) end
  end
  if message then self:Print(message) end
  self:RefreshSyncDisplay()
end
function B:ManualSync()
  if not self:Blocked() then self:RequestRoster(); self:RefreshRoster() end
  local ok,why=self:Hello(true)
  if not ok then self:SyncFeedback(why,true) end
  return ok
end


-- Optional CPU diagnostics; no profiling wrappers installed during normal play.
function B:PerformanceCommand(command)
  local methods={"Receive","DrainIncoming","ProcessIncoming","ReceiveRelay","RefreshRoster","BuildDecisions","RebuildIndex","FillMine","FillRelay","SyncObserved"}
  if command=="on" then
    if type(debugprofilestop)~="function" then self:Print("CPU profiling API unavailable."); return end
    if not self.perfOriginal then
      self.perfOriginal={}; self.perfStats={}
      for _,name in ipairs(methods) do
        local original=self[name]; local label=name
        self.perfOriginal[name]=original
        self[name]=function(obj,...)
          local started=debugprofilestop()
          local function finish(...)
            local elapsed=debugprofilestop()-started
            local stats=obj.perfStats[label] or {n=0,total=0,peak=0}; obj.perfStats[label]=stats
            stats.n=stats.n+1; stats.total=stats.total+elapsed; stats.peak=math.max(stats.peak,elapsed)
            return ...
          end
          return finish(original(obj,...))
        end
      end
    end
    self:Print("Bounty CPU profiling enabled. Use /kos perf to report; /kos perf off to stop."); return
  elseif command=="off" then
    for name,original in pairs(self.perfOriginal or {}) do self[name]=original end
    self.perfOriginal=nil; self:Print("Bounty CPU profiling disabled."); return
  elseif command=="reset" then
    self.perfStats={}; self:Print("Bounty CPU counters reset."); return
  end
  local q=self.incoming; local pending=q and q.last-q.first+1 or 0
  self:Print(("Bounty CPU profiling: %s; incoming: %d; outgoing: %d; records: %d"):format(self.perfOriginal and "on" or "off",pending,#self.queue,self:HasStore() and self:RecordCounts().total or 0))
  for _,name in ipairs(methods) do
    local stats=self.perfStats and self.perfStats[name]
    if stats then self:Print(("%s: %d calls, %.2f ms total, %.3f ms avg, %.3f ms peak"):format(name,stats.n,stats.total,stats.total/stats.n,stats.peak)) end
  end
end
