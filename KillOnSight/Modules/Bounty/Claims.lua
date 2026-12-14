local T = _G.KillOnSight_BountyText or function(s) return s end
local B=_G.KillOnSight_Bounty
function B:DecisionRows()
  local out={}; local deps={}; self.decisionDeps=deps; self.legacyOfficerOwners={}; if not self:HasStore() then return out end
  for owner,records in pairs(self.store.records) do
    for id,r in pairs(records) do
      if r.kind=="D" then
        local c=self:Record(r.cowner,r.cid); local bo=r.bowner or owner; local b=self:Record(bo,r.bid)
        deps[r.cowner.."|"..r.cid]=true; deps[bo.."|"..r.bid]=true
        -- Legacy officer decisions did not persist authorization. Capture it only from a valid roster.
        if owner~=bo and r.officerAuthorized==nil then
          if self:Ready() and self:IsOfficer(owner) then r.officerAuthorized=true
          else self.legacyOfficerOwners[owner]=true end
        end
        if (owner==bo or r.officerAuthorized==true) and r.cowner~=owner and r.cowner~=bo and c and c.kind=="C" and b and b.kind=="B" and c.bowner==bo and c.bid==r.bid and c.brev==r.brev and r.brev==1 and r.points==b.points and self:RecordTargetKey(c)==self:RecordTargetKey(b) then
          local at,seq=id:match("^(%d+)%.(%d+)$")
          out[#out+1]={owner=owner,bowner=bo,id=id,record=r,claim=c,bounty=b,at=tonumber(at),seq=tonumber(seq)}
        end
      end
    end
  end
  table.sort(out,function(a,b)
    if a.at~=b.at then return a.at<b.at end
    if a.seq~=b.seq then return a.seq<b.seq end
    return a.owner<b.owner
  end)
  return out
end
function B:BuildDecisions()
  local byClaim,completed,leaders={},{},{}
  for _,d in ipairs(self:DecisionRows()) do
    local r=d.record; local ck=r.cowner.."|"..r.cid; local bk=d.bowner.."|"..r.bid
    if not byClaim[ck] then
      byClaim[ck]=r.approved and "Approved" or "Rejected"
      if r.approved then
        if not d.bounty.repeatable and completed[bk] then byClaim[ck]="Already completed" else
          completed[bk]=true
          local l=leaders[r.cowner] or {owner=r.cowner,points=0,kills=0}; leaders[r.cowner]=l; l.points=l.points+r.points; l.kills=l.kills+1; if r.cached or d.claim.cached or d.bounty.cached then l.cached=(l.cached or 0)+1 end
        end
      end
    end
  end
  self.decisions,self.completed,self.leaders=byClaim,completed,leaders
end
function B:IsCompleted(owner,id,r) return not r.repeatable and self.completed and self.completed[owner.."|"..id] end
function B:Claim(owner,id,evidence,note)
  if not self:Ready() then return false,"Guild roster not ready" end
  local b=self:Record(owner,id)
  if not b or b.kind~="B" or not b.active or self:IsCompleted(owner,id,b) then return false,"Bounty is no longer active" end
  if owner==self.me then return false,"Cannot claim your own bounty" end
  for cid,c in pairs(self.store.records[self.me] or {}) do
    if c.kind=="C" and c.bowner==owner and c.bid==id and not self.decisions[self.me.."|"..cid] then return false,"A claim is already pending" end
  end
  note=note or ""; if #note>60 or note:find("[%c|]") then return false,"Claim note: 60 bytes maximum; no | or control characters" end
  local zone=self:Read(GetRealZoneText) or ""; if type(zone)~="string" or zone:find("[%c|]") or #zone>60 then zone="" end
  local r={kind="C",id=self:NewID(),rev=1,bowner=owner,bid=id,brev=b.rev,evidence=evidence or "manual",target=b.target,note=note,zone=zone}
  if #self:Encode(r)>250 then r.zone="" end
  if #self:Encode(r)>250 and note=="" then r.note=nil; r.zone=nil end
  return self:Write(r)
end
function B:Decide(owner,id,approved)
  if not self:Ready() then return false,"Guild roster not ready" end
  local c=self:Record(owner,id); local b=c and c.kind=="C" and self:Record(c.bowner,c.bid)
  if not self.roster[owner] or not c or c.kind~="C" or not self:CanDecide(c.bowner) or not b or b.kind~="B" or c.brev~=1 or self:Key(c.target)~=self:Key(b.target) or owner==self.me or owner==c.bowner then return false,"Creator or officer approval required; no self-approval" end
  if self.decisions[owner.."|"..id] then return false,"Claim already decided" end
  if approved and (not b.active or self:IsCompleted(c.bowner,c.bid,b)) then return false,"Bounty no longer active" end
  return self:Write({kind="D",id=self:NewID(),rev=1,cowner=owner,cid=id,bid=c.bid,brev=c.brev,points=b.points,bowner=c.bowner~=self.me and c.bowner or nil,approved=not not approved})
end
function B:OnConfirmedKill(name,guid)
  local target=self:Get(name); if not target or not self:Ready() then return end
  local now=GetTime(); self.lastKill=self.lastKill or {}
  for k,at in pairs(self.lastKill) do if now-at>60 then self.lastKill[k]=nil end end
  local key=self:Key(name); if self.lastKill[key] and now-self.lastKill[key]<5 then return end
  self.lastKill[key]=now
  for _,offer in ipairs(target.offers) do
    if offer.owner~=self.me then local ok=self:Claim(offer.owner,offer.id,"kill"); if ok then self:Print(T("Kill claim submitted for %s (creator or officer approval required)."):format(name)) end end
  end
end
