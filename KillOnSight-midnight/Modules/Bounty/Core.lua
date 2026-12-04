local T = _G.KillOnSight_BountyText or function(s) return s end
-- KillOnSight Bounty: independent guild record implementation, Midnight.
local B = { prefix = "KOSBountyR1", roster = {}, index = {}, revision = 0 }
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
function B:Now() return self:Read(GetServerTime) or time() end
function B:Print(s) if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffb478ff"..T("Bounty")..":|r "..s) end end
function B:Blocked() return U:IsDisabledInstance() or U:IsCombatBlocked() end
function B:Ready() return self.scope and self.store and self.me and self.roster[self.me] and self.rosterReady end
function B:AlertsEnabled() return not self.store or self.store.alerts ~= false end
function B:Get(name) if not next(self.index) then return end; return self.index[self:Key(name) or ""] end
-- Bounty names are already canonical Retail Name-Realm after Name().
-- Keep the shared identity validator but avoid a second normalization and API probe.
function B:UpdateOffer(owner,r)
  local key=self:Key(r.target)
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
  if not self:Ready() then return end
  for owner,records in pairs(self.store.records) do
    if self.roster[owner] then for id,r in pairs(records) do
      if r.kind=="B" and r.active and not self:IsCompleted(owner,id,r) then
        local key=self:Key(r.target)
        if key then
          local t=self.index[key] or {name=r.target,count=0,points=0,offers={}}
          self.index[key]=t; t.count=t.count+1; t.points=t.points+r.points
          t.offers[#t.offers+1]={owner=owner,id=id,record=r}
        end
      end
    end end
  end
end
function B:Changed(owner,r,old)
  self.revision=self.revision+1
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
  if refreshTargets then self.refreshTargets=true end
  -- Coalesce UI/Nearby refreshes; no permanent ticker.
  if self.refreshPending then return end
  self.refreshPending = true
  if C_Timer and C_Timer.After then C_Timer.After(0.15,function()
    self.refreshPending=nil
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
  return "retail:"..realm:gsub("%s+",""):lower()..":"..guild:lower()
end
function B:RefreshRoster()
  local scope=self:GuildScope()
  local me=self:Key(I:UnitPlayerName("player"))
  if not me or (not scope and self:Read(IsInGuild)~=false) then
    if self.rosterReady then self.rosterReady=false; self:Changed() end
    return false
  end
  if scope ~= self.scope or me ~= self.me then
    -- Only remove the current character's old contributions on a confirmed guild departure.
    if self.scope and self.store and me and me==self.me and scope~=self.scope and (scope or self:Read(IsInGuild)==false) then
      self.store.departed=self.store.departed or {}; self.store.departed[me]=self:Now(); self.store.records[me]=nil
    end
    self.scope,self.me=scope,me; self.rosterReady=false; self.roster={}; self.store=nil
    self.syncSession=nil; self.syncScope=nil; self.syncPeers=nil; self.syncActivity=nil; self.syncMessage=nil; self.noticeWithdrawals=nil
    self.queue={}; self.queued={}; self.helloAt=nil; self.peerHello={}; self.rx={}; self.relayJob=nil; self.relayParts={}; self.relaySeen={}; self.relaySweepAt=nil; self.relayDelay=nil; self.relayAgain=nil
    if scope then
      KillOnSightDB.bounty = KillOnSightDB.bounty or {guilds={}}
      local root=KillOnSightDB.bounty
      root.guilds[scope]=root.guilds[scope] or {records={}, serials={}}
      self.store=root.guilds[scope]
    end
    self:Changed()
  end
  if not scope or not me then return false end
  local total=self:Read(GetNumGuildMembers)
  if type(total)~="number" or total<1 or total>2000 then
    if self.rosterReady then self.rosterReady=false; self:Changed() end
    return false
  end
  local roster={}; local count=0
  for n=1,total do
    local name,_,rank,_,_,_,_,_,online,_,_,_,_,_,_,_,guid=self:Read(GetGuildRosterInfo,n)
    local normalized=self:Name(I:Qualify(name)); local key=normalized and normalized:lower()
    if key and not roster[key] and type(rank)=="number" and type(online)=="boolean" then roster[key]={name=normalized,rank=rank,online=online,guid=U:SafePublicGUID(guid)}; count=count+1 end
  end
  -- Never prune or accept writes against a partial/online-only roster.
  if count~=total or not roster[me] then
    if self.rosterReady then self.rosterReady=false; self:Changed() end
    return false
  end
  local changed=not self.rosterReady
  if changed then self.helloAt=nil end
  self.store.memberGUIDs=self.store.memberGUIDs or {}
  for k,v in pairs(roster) do local old=self.roster[k]; if not old or old.rank~=v.rank or old.guid~=v.guid then changed=true end end
  for k in pairs(self.roster) do if not roster[k] then changed=true end end
  local previousRoster=self.roster
  self.roster,self.rosterReady=roster,true
  if changed then
    self.store.departed=self.store.departed or {}
    for k in pairs(self.store.records) do
      if not roster[k] then self.store.departed[k]=self:Now(); self.store.records[k]=nil end
    end
    for k,old in pairs(previousRoster) do
      if not roster[k] or (old.guid and roster[k].guid and old.guid~=roster[k].guid) then
        self.store.departed[k]=self:Now(); self.store.records[k]=nil
      end
    end
    for k,v in pairs(roster) do
      local old=self.store.memberGUIDs[k]
      if old and v.guid and old~=v.guid then self.store.departed[k]=self:Now(); self.store.records[k]=nil end
      if v.guid then self.store.memberGUIDs[k]=v.guid end
    end
    self:Changed()
  end
  return true
end
function B:ResumePortrait()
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
function B:CanDecide(owner) return owner==self.me or self:IsOfficer(self.me) end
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
