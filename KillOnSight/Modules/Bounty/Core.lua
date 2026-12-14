local T = _G.KillOnSight_BountyText or function(s) return s end
-- KillOnSight Bounty: independent guild record implementation, Classic.
local B = { prefix = "KOSBountyC1", roster = {}, index = {}, revision = 0 }
_G.KillOnSight_Bounty = B
local I = _G.KillOnSight_Identity
local U = _G.KillOnSight_Util
local function public(v)
  return U:PublicValue(v)
end
function B:Read(fn, ...)
  if type(fn) ~= "function" then return end
  local ok, a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q = pcall(fn, ...)
  if ok then return public(a),public(b),public(c),public(d),public(e),public(f),public(g),public(h),public(i),public(j),public(k),public(l),public(m),public(n),public(o),public(p),public(q) end
end
function B:Name(s)
  s=public(s)
  if type(s) ~= "string" or #s > 64 or s:find("[%c|]") then return end
  s = I:NormalizePlayerName(s)
  if s and s:match("^[^%s%-]+%-.+$") then return s end
end
function B:Key(s) local n = self:Name(s); return n and n:lower() end
local recordKeys=setmetatable({}, {__mode="k"})
function B:RecordTargetKey(r)
  local cached=recordKeys[r]
  if cached and cached.target==r.target then return cached.key end
  local key=self:Key(r.target)
  if key then recordKeys[r]={target=r.target,key=key} end
  return key
end
function B:Now() return self:Read(GetServerTime) or time() end
function B:Print(s) if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffb478ff"..T("Bounty")..":|r "..s) end end
function B:Blocked() return U:IsDisabledInstance() or U:IsCombatBlocked() end
function B:HasStore() return self.scope and self.store and self.me end
function B:Ready() return self.scope and self.store and self.me and self.roster[self.me] and self.rosterReady end
function B:AlertsEnabled() return not self.store or self.store.alerts ~= false end
function B:Get(name) if not next(self.index) then return end; return self.index[self:Key(I:Qualify(name)) or ""] end
-- Bounty names are already canonical Retail Name-Realm after Name().
-- Keep the shared identity validator but avoid a second normalization and API probe.
function B:UpdateOffer(owner,r)
  local key=self:RecordTargetKey(r)
  if not key then return false end
  local t=self.index[key]
  local before=t~=nil
  local offers,count,points={},0,0
  if t then for _,o in ipairs(t.offers) do
    if o.owner~=owner or o.id~=r.id then offers[#offers+1]=o; count=count+1; points=points+o.record.points end
  end end
  if r.active and not self:IsCompleted(owner,r.id,r) then
    offers[#offers+1]={owner=owner,id=r.id,record=r}; count=count+1; points=points+r.points
  end
  self.index[key]=count>0 and {name=r.target,count=count,points=points,offers=offers} or nil
  return before~=(count>0)
end
function B:RebuildIndex()
  self.index={}
  if not self:HasStore() then return end
  for owner,records in pairs(self.store.records) do
    for id,r in pairs(records) do
      if r.kind=="B" and r.active and not self:IsCompleted(owner,id,r) then
        local key=self:RecordTargetKey(r)
        if key then
          local t=self.index[key] or {name=r.target,count=0,points=0,offers={}}
          self.index[key]=t; t.count=t.count+1; t.points=t.points+r.points
          t.offers[#t.offers+1]={owner=owner,id=id,record=r}
        end
      end
    end
  end
end
function B:Changed(owner,r,old)
  self.revision=self.revision+1
  if self.bulkIncoming and owner then
    if self.bulkDirty or not self.decisions or not self.decisionDeps or r.kind=="D" or
       (old and (old.kind~=r.kind or old.target~=r.target)) or self.decisionDeps[owner.."|"..r.id] then
      self.bulkDirty=true; return
    end
  end
  local refreshTargets=false
  -- A correction can change a cached target or even the record kind. Rebuild
  -- in those exceptional cases, and when a decision dependency changes.
  if not owner or not self.decisions or not self.decisionDeps or r.kind=="D" or
     (old and (old.kind~=r.kind or old.target~=r.target)) or
     self.decisionDeps[owner.."|"..r.id] then
    local previous=self.index
    self:BuildDecisions(); self:RebuildIndex()
    refreshTargets=not owner
    if not refreshTargets then
      for key in pairs(previous) do if not self.index[key] then refreshTargets=true; break end end
      if not refreshTargets then for key in pairs(self.index) do if not previous[key] then refreshTargets=true; break end end end
    end
  elseif r.kind=="B" then
    refreshTargets=self:UpdateOffer(owner,r)
  end
  if not owner then self.recordCounts=nil end
  self:ScheduleChangedUI(refreshTargets)
end
function B:FlushIncomingChanges()
  if not self.bulkDirty then return end
  self.bulkDirty=nil
  local previous=self.index
  self:BuildDecisions(); self:RebuildIndex()
  local targets=false
  for key in pairs(previous) do if not self.index[key] then targets=true; break end end
  if not targets then for key in pairs(self.index) do if not previous[key] then targets=true; break end end end
  self:ScheduleChangedUI(targets)
end
function B:ScheduleRosterRefresh()
  if self.rosterRefreshPending then return end
  if self:Blocked() then self.rosterRefreshDeferred=true; return end
  local token={}; self.rosterRefreshPending=token
  C_Timer.After(1,function()
    if self.rosterRefreshPending~=token then return end
    self.rosterRefreshPending=nil
    if self:Blocked() then self.rosterRefreshDeferred=true; return end
    self:RefreshRoster()
    if not self.helloAt then self:Hello() end
    self:Pump(); self:ScheduleIncoming()
  end)
end
function B:ScheduleChangedUI(refreshTargets)
  if refreshTargets then self.refreshTargets=true end
  -- Coalesce UI/Nearby refreshes; no permanent ticker.
  if not self.processingIncoming then self.refreshFromSync=nil
  elseif not self.refreshPending then self.refreshFromSync=true end
  if self.refreshPending then return end
  self.refreshPending = true
  if C_Timer and C_Timer.After then C_Timer.After(self.processingIncoming and 0.65 or 0.15,function()
    self.refreshPending=nil
    if self.refreshFromSync and self:Blocked() then self.refreshUIDeferred=true; return end
    self.refreshFromSync=nil; self.refreshUIDeferred=nil
    local targets=self.refreshTargets; self.refreshTargets=nil
    if targets then
    local N=_G.KillOnSight_Nearby
    if N and N.RefreshBountyTags then N:RefreshBountyTags() end
    local G=_G.KillOnSight_GUI
    if self==B and G and G.RefreshBountyTags then G:RefreshBountyTags() end
    if _G.KillOnSight_RefreshBountyPortrait then
      if self:Blocked() then self.portraitPending=true else self.portraitPending=nil; _G.KillOnSight_RefreshBountyPortrait() end
    end
    end
    if self.panel and self.panel:IsVisible() and self.panel.Refresh then self.panel:Refresh() end
  end) else self.refreshPending=nil; self.refreshTargets=nil end
end
function B:GuildScope()
  if type(GetGuildInfo)~="function" then return nil end
  local ok,guild,_,_,realm=pcall(GetGuildInfo,"player")
  if not ok or (type(issecretvalue)=="function" and (issecretvalue(guild) or issecretvalue(realm))) then return nil end
  if type(guild)~="string" or guild=="" then return nil end
  if type(realm)~="string" or realm=="" then realm=I:LocalRealm() end
  if not realm then return nil end
  local faction=self:Read(UnitFactionGroup,"player")
  if not faction then return nil end
  return "classic:"..faction..":"..realm:gsub("%s+",""):lower()..":"..guild:lower()
end
-- One-time repair of the earlier roster-based archive schema. Never run on a roster change.
-- Preserve higher revisions (especially withdrawals); preserve conflicting originals for inspection.
function B:RecoverLegacyRecords()
  local s=self.store
  if not s then return end
  for owner,buckets in pairs(s.archived or {}) do
    local records=s.records[owner] or {}; s.records[owner]=records
    for guid,entry in pairs(buckets) do
      for id,r in pairs(entry.records or {}) do
        local old=records[id]
        if not old then records[id]=r
        elseif self:Encode(old)~=self:Encode(r) then
          -- Do not silently discard competing versions or reopen a known withdrawal.
          s.archiveConflicts=s.archiveConflicts or {}
          local c=s.archiveConflicts[owner] or {}; s.archiveConflicts[owner]=c
          local versions=c[guid] or {}; c[guid]=versions; versions[id]={old=old,archived=r}
          if old.kind==r.kind and r.rev>old.rev then records[id]=r end
        end
      end
    end
  end
  s.archived=nil; s.departed=nil
end
function B:RefreshRoster()
  self.rosterRefreshPending=nil; self.rosterRefreshDeferred=nil
  local scope=self:GuildScope()
  local me=self:Key(I:UnitPlayerName("player"))
  if not me or (not scope and self:Read(IsInGuild)~=false) then
    if self.rosterReady then self.rosterReady=false; self:ScheduleChangedUI(false) end
    return false
  end
  if scope ~= self.scope or me ~= self.me then
    -- Guild scope is an isolation boundary, not permission to delete a local record.
    -- A former guild's records stay in its own SavedVariables scope.
    self.scope,self.me=scope,me; self.rosterReady=false; self.roster={}; self.store=nil
    self.syncSession=nil; self.syncScope=nil; self.syncPeers=nil; self.syncActivity=nil; self.syncMessage=nil; self.noticeWithdrawals=nil
    self.queue={}; self.queued={}; self.helloAt=nil; self.peerHello={}; self.rx={}; self.relayJob=nil; self.relayParts={}; self.relaySeen={}; self.relaySweepAt=nil; self.partsSweepAt=nil; self.relayDelay=nil; self.relayAgain=nil
    self.incoming=nil; self.incomingPending=nil; self.incomingOverflow=nil; self.mineJob=nil; self.replyPending=nil; self.lastReply=nil; self.bulkDirty=nil
    if scope then
      KillOnSightDB.bounty = KillOnSightDB.bounty or {guilds={}}
      local root=KillOnSightDB.bounty
      root.guilds[scope]=root.guilds[scope] or {records={}, serials={}}
      self.store=root.guilds[scope]
      self:RecoverLegacyRecords()
    end
    self:Changed()
  end
  if not scope or not me then return false end
  local total=self:Read(GetNumGuildMembers)
  if type(total)~="number" or total<1 or total>2000 then
    if self.rosterReady then self.rosterReady=false; self:ScheduleChangedUI(false) end
    return false
  end
  local roster,guids={},{}; local count=0
  for n=1,total do
    local ok,name,_,rank,_,_,_,_,_,online,_,_,_,_,_,_,_,guid=pcall(GetGuildRosterInfo,n)
    if ok then name,rank,online,guid=public(name),public(rank),public(online),public(guid)
    else name,rank,online,guid=nil,nil,nil,nil end
    local normalized=self:Name(I:Qualify(name)); local key=normalized and normalized:lower()
    local safeGUID=U:SafePublicGUID(guid)
    if key and not roster[key] and (not safeGUID or not guids[safeGUID]) and type(rank)=="number" and type(online)=="boolean" then
      roster[key]={name=normalized,rank=rank,online=online,guid=safeGUID}; count=count+1
      if safeGUID then guids[safeGUID]=true end
    end
  end
  -- Reject incomplete snapshots and a roster row inconsistent with UnitGUID(player).
  local selfGUID=U:SafePublicGUID(self:Read(UnitGUID,"player"))
  if count~=total or not roster[me] or (selfGUID and roster[me].guid and selfGUID~=roster[me].guid) then
    if self.rosterReady then self.rosterReady=false; self:ScheduleChangedUI(false) end
    return false
  end
  if selfGUID then roster[me].guid=selfGUID end
  local changed=not self.rosterReady
  if changed then self.helloAt=nil end
  -- Roster is a transient permissions/transport cache, never a record lifecycle event.
  -- Online changes affect relaying; ranks affect new approvals, not historic approvals.
  for k,v in pairs(roster) do local old=self.roster[k]; if not old or old.rank~=v.rank or old.guid~=v.guid or old.online~=v.online then changed=true end end
  for k in pairs(self.roster) do if not roster[k] then changed=true end end
  self.roster,self.rosterReady=roster,true
  if changed then
    for key in pairs(self.rx or {}) do if not roster[key] then self.rx[key]=nil end end
    for key in pairs(self.peerHello or {}) do if not roster[key] then self.peerHello[key]=nil end end
    -- Only legacy, not-yet-authorized officer decisions depend on the current roster.
    local needsAuthorization=false
    for owner in pairs(self.legacyOfficerOwners or {}) do
      if self:IsOfficer(owner) then needsAuthorization=true; break end
    end
    if needsAuthorization then self:Changed() else self:ScheduleChangedUI(false) end
  end
  self:ScheduleIncoming(0.05)
  return true
end
function B:ResumePortrait()
  if self.refreshUIDeferred and not self:Blocked() then self:ScheduleChangedUI(false) end
  if self.portraitPending and not self:Blocked() then
    self.portraitPending=nil
    if _G.KillOnSight_RefreshBountyPortrait then _G.KillOnSight_RefreshBountyPortrait() end
  end
end
function B:RequestRoster()
  if self:Blocked() or not self:Read(GetGuildInfo,"player") then return end
  local f=(C_GuildInfo and C_GuildInfo.GuildRoster) or GuildRoster
  if f then pcall(f) end
end
function B:Start()
  if self.started then return end
  self.started=true
  self.sessionStarted=self:Now()
  local f=(C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix) or RegisterAddonMessagePrefix
  if f then local ok,result=pcall(f,self.prefix); self.registered=ok and public(result)~=false end
  self:RequestRoster(); self:RefreshRoster(); self:Hello()
end

-- Identical rank policy on every client, not a personal setting.
function B:IsOfficer(owner)
  local r=self.roster[owner]; return r and type(r.rank)=="number" and r.rank>=0 and r.rank<2
end
function B:CanDecide(owner) return self:Ready() and (owner==self.me or self:IsOfficer(self.me)) end
B.tierNames={"Annoyance","Ganker","Corpse Camper","Guild Nemesis","Most Wanted"}
B.tierColors={"ffb0b0b0","ffffd100","ffff9933","ffff4040","ffff2020"}
B.defaultPoints={25,50,100,250,500}
function B:TierPoints(i) return (self.store and self.store.tierPoints and self.store.tierPoints[i]) or self.defaultPoints[i] end
function B:Tier(points)
  for i=5,1,-1 do if points>=self:TierPoints(i) then return T(self.tierNames[i]),self.tierColors[i] end end
  return points==0 and T("No reward") or T("Custom"), "ffb0b0b0"
end
function B:SuggestedTier(name)
  if not self.store or self.store.autoTier==false then return 3 end
  local n=self:VerifiedDeaths(name)
  return n>0 and self:TierForDeaths(n) or 3
end
