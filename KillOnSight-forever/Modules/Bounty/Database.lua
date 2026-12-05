local B=_G.KillOnSight_Bounty
local function integer(s,lo,hi)
  local n=tonumber(s); if n and n==math.floor(n) and n>=lo and n<=hi then return n end
end
local function id(s) return type(s)=="string" and #s<=22 and s:match("^%d+%.%d+$") and s or nil end
local function split(s)
  local t={}; for x in (s.."|"):gmatch("(.-)|") do t[#t+1]=x end; return t
end
function B:Encode(r)
  local fields={r.kind,r.id,r.rev}
  if r.kind=="B" then
    fields[4]=r.target; fields[5]=r.points; fields[6]=r.repeatable and 1 or 0; fields[7]=r.active and 1 or 0; fields[8]=r.note
  elseif r.kind=="C" then
    fields[4]=r.bowner; fields[5]=r.bid; fields[6]=r.brev; fields[7]=r.evidence; fields[8]=r.target
    if r.note or r.zone then fields[9]=r.note or ""; fields[10]=r.zone or "" end
  elseif r.kind=="D" then
    fields[4]=r.cowner; fields[5]=r.cid; fields[6]=r.bid; fields[7]=r.brev; fields[8]=r.points; fields[9]=r.approved and 1 or 0
    if r.bowner then fields[10]=r.bowner end
  end
  return table.concat(fields,"|")
end
function B:Decode(s)
  if type(s)~="string" or #s>250 or s:find("%c") then return end
  local f=split(s); local r={kind=f[1],id=id(f[2]),rev=integer(f[3],1,2147483647)}
  if not r.id or not r.rev then return end
  if r.kind=="B" and #f==8 then
    r.target=self:Name(f[4]); r.points=integer(f[5],0,100000); r.repeatable=f[6]=="1"; r.active=f[7]=="1"; r.note=f[8]
    if not r.target or not r.points or not (f[6]=="0" or f[6]=="1") or not (f[7]=="0" or f[7]=="1") or #r.note>100 then return end
  elseif r.kind=="C" and (#f==8 or #f==10) then
    r.bowner=self:Key(f[4]); r.bid=id(f[5]); r.brev=integer(f[6],1,2147483647); r.evidence=f[7]; r.target=self:Name(f[8])
    if not r.bowner or not r.bid or not r.brev or not r.target or (r.evidence~="manual" and r.evidence~="kill") then return end
    if #f==10 then r.note=f[9]; r.zone=f[10]; if #r.note>60 or #r.zone>60 then return end end
  elseif r.kind=="D" and (#f==9 or #f==10) then
    r.cowner=self:Key(f[4]); r.cid=id(f[5]); r.bid=id(f[6]); r.brev=integer(f[7],1,2147483647); r.points=integer(f[8],0,100000); r.approved=f[9]=="1"
    if not r.cowner or not r.cid or not r.bid or not r.brev or not r.points or (f[9]~="0" and f[9]~="1") then return end
    if #f==10 then r.bowner=self:Key(f[10]); if not r.bowner then return end end
  else return end
  return r
end
function B:Record(owner,id) local t=self.store and self.store.records[owner]; return t and t[id] end
-- Derived counters are never persisted. Recount only on scope/roster rebuilds.
function B:RecordCounts()
  local c=self.recordCounts
  if c and c.store==self.store then return c end
  c={store=self.store,total=0,owners={}}
  for owner,records in pairs(self.store.records) do
    local count=0; for _ in pairs(records) do count=count+1 end
    c.owners[owner]=count; c.total=c.total+count
  end
  self.recordCounts=c; return c
end
function B:Accept(owner,r,relay)
  if not self:Ready() or not self.roster[owner] or not r then return false,"not ready" end
  if relay and (owner==self.me or self.roster[owner].online~=false) then return false,"author not offline" end
  if r.rev~=(r.kind=="B" and not r.active and 2 or 1) then return false,"invalid revision" end
  local records=self.store.records[owner] or {}; local old=records[r.id]
  -- A direct author can correct an unverified relay, including same-revision data.
  -- A relay can never replace immutable terms or reopen a known withdrawal.
  local correction=old and old.cached and not relay
  if old and not correction then
    if old.rev>=r.rev or old.kind~=r.kind then return false,"stale" end
    if r.kind~="B" or not old.active or r.active or old.target~=r.target or old.points~=r.points or old.note~=r.note or old.repeatable~=r.repeatable then return false,"invalid update" end
  end
  if r.kind=="D" and r.bowner and r.bowner~=owner then
    if not self:IsOfficer(owner) and not (old and old.officerAuthorized and self:Encode(old)==self:Encode(r)) then return false,"officer approval required" end
    r.officerAuthorized=true
  end
  if not old then
    local c=self:RecordCounts(); local count=c.owners[owner] or 0
    if count>=500 or c.total>=4000 then return false,"record limit" end
    c.owners[owner]=count+1; c.total=c.total+1
  end
  if relay then r.cached=true end
  local previous=r.kind=="D" and self.decisions and self.decisions[r.cowner.."|"..r.cid]
  records[r.id]=r; self.store.records[owner]=records; self:Changed(owner,r,old)
  if r.kind=="D" and not relay and not old and not previous and self.OnDirectDecision then self:OnDirectDecision(owner,r) end
  return true
end
function B:NewID()
  local seq=(self.store.serials[self.me] or 0)+1; self.store.serials[self.me]=seq
  return tostring(self:Now()).."."..seq
end
function B:Write(r)
  if not self:Ready() then return false,"Guild roster not ready" end
  local wire=self:Encode(r); local decoded=self:Decode(wire)
  if not decoded then return false,"Invalid fields or message too long" end
  local ok,why=self:Accept(self.me,decoded)
  if ok then self:Enqueue(wire,r.id) end
  return ok,why
end
function B:Place(name,note,points,repeatable)
  if not self:Ready() then return false,"Join a guild and wait for its roster" end
  name=self:Name(name); points=integer(points,0,100000)
  if not name or not points then return false,"Use full First Last name and 0–100000 whole points" end
  if self.roster[self:Key(name)] then return false,"Cannot place a bounty on a guild member" end
  note=note or ""; if #note>100 or note:find("[%c|]") then return false,"Reason must be at most 100 bytes, no | or control characters" end
  for _,offer in ipairs((self:Get(name) or {}).offers or {}) do if offer.owner==self.me then return false,"You already have an active bounty on this player" end end
  local id=self:NewID()
  local ok,why=self:Write({kind="B",id=id,rev=1,target=name,points=points,repeatable=not not repeatable,active=true,note=note})
  return ok,why,ok and id or nil
end
function B:Withdraw(owner,id)
  local r=self:Record(owner,id)
  if owner~=self.me or not r or r.kind~="B" or not r.active then return false,"Only the creator can withdraw" end
  local copy={}; for k,v in pairs(r) do copy[k]=v end; copy.rev=r.rev+1; copy.active=false
  return self:Write(copy)
end

-- Replacing an open offer preserves its original terms and any approved claims.
-- The old offer closes; pending claims on it can no longer earn points.
function B:Replace(owner,id,note,points,repeatable)
  local old=self:Record(owner,id)
  if not self:Ready() or owner~=self.me or not old or old.kind~="B" or not old.active or self:IsCompleted(owner,id,old) then return false,"Only the creator can edit an open bounty" end
  points=integer(points,0,100000); note=note or ""
  if not points or #note>100 or note:find("[%c|]") then return false,"Invalid points or reason" end
  if self.roster[self:Key(old.target)] then return false,"Target is now a guild member" end
  local fresh={kind="B",id=self:NewID(),rev=1,target=old.target,points=points,repeatable=not not repeatable,active=true,note=note}
  local closed={}; for k,v in pairs(old) do closed[k]=v end; closed.rev=old.rev+1; closed.active=false
  local a,b=self:Encode(fresh),self:Encode(closed)
  local f,c=self:Decode(a),self:Decode(b)
  if not f or not c then return false,"Invalid fields or message too long" end
  local counts=self:RecordCounts()
  if (counts.owners[self.me] or 0)>=500 or counts.total>=4000 then return false,"Record limit reached" end
  local records=self.store.records[self.me]; records[id]=c; records[f.id]=f
  self:Changed(); self:Enqueue(b,id); self:Enqueue(a,f.id)
  return true,nil,f.id
end
