local B=_G.KillOnSight_Bounty
local U=_G.KillOnSight_Util
B.queue={}; B.queued={}; B.peerHello={}; B.rx={}; B.relayParts={}; B.relaySeen={}
-- Replay records in small batches so a large guild cache cannot overflow the send queue.
function B:Enqueue(wire,id)
  if not self:Ready() or not self.registered or #wire>250 then return end
  local key=id or wire
  if self.queued[key] then self.queued[key].wire=wire else
    if #self.queue>=600 then return end
    local e={wire=wire,key=key,scope=self.scope,me=self.me}; self.queue[#self.queue+1]=e; self.queued[key]=e
  end
  if not self.fillingRelay then self:Pump() end
end
function B:RelayFrames(owner,r)
  local member=self.roster[owner]; if not member then return end
  local guid=member.guid or "-"
  if type(guid)~="string" or #guid>48 or guid:find("[%c|]") then return end
  local body=self:Encode(r); if #body>250 then return end
  local base="R|"..owner.."|"..r.id.."|"..r.rev.."|"..guid.."|"
  local size=250-#base-4 -- one-digit part and total, each followed by a separator
  if size<40 then return end
  local n=math.ceil(#body/size); if n>9 then return end
  local frames={}
  for i=1,n do frames[i]=base..i.."|"..n.."|"..body:sub((i-1)*size+1,i*size) end
  return frames
end
function B:FillRelay()
  local job=self.relayJob; if not job or self.fillingRelay then return end
  self.fillingRelay=true
  while #self.queue<16 and job.next<=#job.items do
    local item=job.items[job.next]; job.next=job.next+1
    local member=self.roster[item.owner]; local r=self:Record(item.owner,item.id)
    if member and member.online==false and r then
      local frames=self:RelayFrames(item.owner,r)
      local seen=frames and self.relaySeen[frames[1]]
      if frames and (not seen or self:Now()-seen>=30) then for _,wire in ipairs(frames) do self:Enqueue(wire) end end
    end
  end
  if job.next>#job.items then self.relayJob=nil end
  self.fillingRelay=nil
end
function B:PublishCached()
  if not self:Ready() or self.relayJob then return end
  local items={}
  for owner,records in pairs(self.store.records) do
    if owner~=self.me and self.roster[owner] and self.roster[owner].online==false then
      for id in pairs(records) do items[#items+1]={owner=owner,id=id} end
    end
  end
  -- Withdrawals first, then offers, claims and decisions. Missing dependencies are harmless.
  table.sort(items,function(a,b)
    local ar,br=self:Record(a.owner,a.id),self:Record(b.owner,b.id)
    local function priority(r) return r.kind=="B" and (r.active and 2 or 1) or r.kind=="C" and 3 or 4 end
    local ap,bp=priority(ar),priority(br)
    if ap~=bp then return ap<bp end
    if a.owner~=b.owner then return a.owner<b.owner end
    return a.id<b.id
  end)
  self.relayJob={items=items,next=1}; self:Pump()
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
  self:FillRelay()
  if #self.queue==0 then
    if self.relayAgain then self.relayAgain=nil; self:ScheduleRelay() end
    return
  end
  local scope,me=self.scope,self.me
  self.pumpPending=true
  C_Timer.After(1.3,function()
    self.pumpPending=nil
    if scope~=self.scope or me~=self.me then self:Pump(); return end
    if self:Blocked() or not self:Ready() then return end
    local e=table.remove(self.queue,1); if not e then return end
    self.queued[e.key]=nil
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
        if f then local ok,err=pcall(f,self.prefix,e.wire,"GUILD"); err=U:PublicValue(err); if not ok or err==false then self.lastSendError=tostring(err) else self.lastSendError=nil end end
      end
    end
    self:RefreshSyncDisplay(); self:Pump()
  end)
end
function B:PublishMine()
  if not self:Ready() then return end
  for id,r in pairs(self.store.records[self.me] or {}) do self:Enqueue(self:Encode(r),id) end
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
  local key=sender.."|"..author.."|"..id.."|"..rev.."|"..guid
  local count=0
  for k,v in pairs(self.relayParts) do if now-v.at>45 then self.relayParts[k]=nil else count=count+1 end end
  local entry=self.relayParts[key]
  if not entry then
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
  if ok or (old and self:Encode(old)==self:Encode(r)) then self:SyncObserved(sender,r,prior,ok,true) end
  if ok or (old and self:Encode(old)==self:Encode(r)) then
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
  if prefix~=self.prefix or channel~="GUILD" or not self:Ready() or type(wire)~="string" or #wire>250 or wire:find("%c") then return end
  local owner=self:Key(sender); if not owner or owner==self.me or not self.roster[owner] then return end
  local now=self:Now(); local rate=self.rx[owner]
  if not rate or now-rate.at>=10 then rate={at=now,n=0}; self.rx[owner]=rate end
  rate.n=rate.n+1; if rate.n>30 then return end
  if wire=="H" then
    self:Enqueue("A|"..owner)
    if not self.peerHello[owner] or now-self.peerHello[owner]>=30 then self.peerHello[owner]=now; self:PublishMine(); self:ScheduleRelay() end
    return
  end
  if wire=="A|"..self.me then if self.syncSession then self:SyncObserved(owner) end; return end
  if wire:sub(1,2)=="R|" then self:ReceiveRelay(wire,owner,now); return end
  local r=self:Decode(wire); if r then local old=self:Record(owner,r.id); local ok=self:Accept(owner,r); if ok or (old and self:Encode(old)==self:Encode(r)) then self:SyncObserved(owner,r,old,ok,false) end end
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
  if self==B and self.panel and self.panel:IsVisible() and self.panel.syncStatus then self.panel.syncStatus:SetText(self:SyncDisplay()) end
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
  self:RequestRoster(); self:RefreshRoster()
  local ok,why=self:Hello(true)
  if not ok then self:SyncFeedback(why,true) end
  return ok
end

