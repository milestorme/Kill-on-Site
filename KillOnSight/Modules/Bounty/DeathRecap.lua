-- Classic receives verified deaths from Core combat events.
local B=KillOnSight_Bounty
local U=KillOnSight_Util
function B:RevengeStore()
  local me=self:RevengeCharacter(); if not me then return end
  KillOnSightDB.bountyRevenge=KillOnSightDB.bountyRevenge or {}
  local root=KillOnSightDB.bountyRevenge
  root[me]=root[me] or {}; return root[me]
end
function B:RememberDeath(name,guid)
  local key=self:Key(name); guid=U:SafePublicGUID(guid); if not key or type(guid)~="string" or not guid:match("^Player%-") or self:ProgressInstanceBlocked() then return end
  local db=self:RevengeStore(); if not db then return end
  local now=self:Now(); local count=0; local oldest,at
  for k,r in pairs(db) do
    if now-r.at>30*86400 then db[k]=nil else count=count+1; if not at or r.at<at then oldest,at=k,r.at end end
  end
  if count>=200 and not db[key] then db[oldest]=nil end
  local prior=db[key]
  local count=math.min(1000,((prior and prior.guid==guid and prior.count) or 0)+1)
  local prefs=self:RevengePrefs() or {}
  db[key]={name=self:Name(name),guid=guid,at=now,count=count,avenged=prefs.enabled==false,skipped=prefs.enabled==false,revengeCount=prior and prior.guid==guid and prior.revengeCount or 0,lastRevengeAt=prior and prior.guid==guid and prior.lastRevengeAt or nil}
  self:RefreshRevengeDetail()
  if self.AutoEscalate then self:AutoEscalate(name,count) end
end
