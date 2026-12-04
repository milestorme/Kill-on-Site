-- Conservative recap attribution. Never treat a nearby-player guess as verified.
local B=_G.KillOnSight_Bounty
local I=_G.KillOnSight_Identity
local U=_G.KillOnSight_Util
function B:ReadDeathRecap()
  if U:IsDisabledInstance() or not C_DeathRecap then return end
  local events=self:Read(C_DeathRecap.GetRecapEvents)
  if type(events)~="table" then return end
  local ok,result=pcall(function()
    local candidate,signature,positive= nil,{},0
    for _,e in ipairs(events) do
      e=U:PublicValue(e)
      if type(e)~="table" then return end
      if type(e)=="table" then
        local guid=U:SafePublicGUID(e.sourceGUID)
        if type(issecretvalue)=="function" and issecretvalue(e.overkill) then return end
        local overkill=U:PublicValue(e.overkill)
        local stamp=U:PublicValue(e.timestamp)
        local amount=U:PublicValue(e.amount)
        signature[#signature+1]=(guid or "?")..":"..tostring(stamp or "?")..":"..tostring(amount or "?")
        if type(overkill)=="number" and overkill>0 then
          positive=positive+1
          local name=self:Name(e.sourceName)
          if guid and guid:match("^Player%-") and not name then
            local _,_,_,_,_,first,last=self:Read(GetPlayerInfoByGUID,guid)
            if type(first)=="string" and type(last)=="string" then name=self:Name(first.." "..last) end
          end
          candidate={guid=guid,name=name}
        end
      end
    end
    if #signature==0 then return end
    local sig=table.concat(signature,";")
    if sig==self.lastRecapSignature then return end
    local player=U:SafePublicGUID(self:Read(UnitGUID,"player"))
    if player and positive==1 and candidate and candidate.guid and candidate.guid:match("^Player%-") and candidate.guid~=player then
      self.lastRecapSignature=sig
      return candidate
    end
  end)
  if ok then return result end
end
function B:RevengeStore()
  local me=self:Key(self:Read(I.UnitPlayerName,I,"player")); if not me then return end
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
