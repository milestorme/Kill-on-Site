local T = _G.KillOnSight_BountyText or function(s) return s end
-- Verified-death escalation and fresh, approved reward notifications.
-- No new wire fields, detection hooks or idle polling.
local B=_G.KillOnSight_Bounty
local I=_G.KillOnSight_Identity
local U=_G.KillOnSight_Util
local defaults={1,2,3,5,10}
function B:ProgressInstanceBlocked() return U:IsDisabledInstance() end
function B:ProgressPrefs(create)
  if not self.store or not self.me then return end
  local all=self.store.progress
  if create then all=all or {}; self.store.progress=all; all[self.me]=all[self.me] or {} end
  return all and all[self.me]
end
function B:DeathThreshold(i)
  local p=self:ProgressPrefs(); return p and p.thresholds and p.thresholds[i] or defaults[i]
end
function B:ParseThresholds(s)
  if type(s)~="string" or not s:match("^%s*%d+%s*,%s*%d+%s*,%s*%d+%s*,%s*%d+%s*,%s*%d+%s*$") then return end
  local out={}; for digit in s:gmatch("%d+") do local n=tonumber(digit); if n<1 or n>1000 or (#out>0 and n<=out[#out]) then return end; out[#out+1]=n end
  return out
end
function B:TierForDeaths(n)
  for i=5,1,-1 do if n>=self:DeathThreshold(i) then return i end end
  return 1
end
function B:VerifiedDeaths(name)
  local db=self:RevengeStore(); local r=db and db[self:Key(name) or ""]
  return r and self:Now()-r.at<=30*86400 and r.count or 0
end
function B:CurrentGuild()
  if not self:Ready() then return false end
  local guild=self:Read(GetGuildInfo,"player"); local faction=self:Read(UnitFactionGroup,"player")
  return type(guild)=="string" and type(faction)=="string" and faction..":"..guild==self.scope and self:Key(I:UnitPlayerName("player"))==self.me
end
function B:AutoEscalate(name,count)
  local p=self:ProgressPrefs()
  if not p or p.autoPost~=true or not self:CurrentGuild() or self:ProgressInstanceBlocked() or count<self:DeathThreshold(1) then return end
  local key=self:Key(name); if not key or self.roster[key] or key==self.me then return end
  local points=self:TierPoints(self:TierForDeaths(count))
  local note="Verified PvP deaths: "..count
  p.autoOffers=p.autoOffers or {}
  local own
  for _,offer in ipairs((self:Get(name) or {}).offers or {}) do if offer.owner==self.me then own=offer; break end end
  if own then
    -- Only escalate offers created by this automation; never replace manually edited offers.
    if p.autoOffers[key]~=own.id or own.record.points>=points then return end
    -- Preserve all pending or approved claims on the old offer. No implicit cancellation.
    for _,records in pairs(self.store.records) do for id,c in pairs(records) do
      if c.kind=="C" and c.bowner==self.me and c.bid==own.id then return end
    end end
    local ok,why,id=self:Replace(self.me,own.id,note,points,false)
    if ok then p.autoOffers[key]=id; self:Print(T("Automatic bounty increased on %s to %d points."):format(name,points)) end
  else
    local ok,why,id=self:Place(name,note,points,false)
    if ok then p.autoOffers[key]=id; self:Print(T("Automatic bounty placed on %s for %d points."):format(name,points)) end
  end
end
function B:AwardDetails(owner,r)
  if r.kind~="D" or not r.approved or r.cached or r.cowner~=self.me or not self:Ready() then return end
  if self.decisions[r.cowner.."|"..r.cid]~="Approved" then return end
  local c=self:Record(r.cowner,r.cid); local b=c and self:Record(c.bowner,c.bid)
  if not c or not b or c.cached or b.cached or (owner~=c.bowner and not self:IsOfficer(owner)) then return end
  return b.target,r.points
end
function B:OnDirectDecision(owner,r)
  local at=tonumber(r.id:match("^(%d+)%."))
  local now=self:Now()
  if not self.sessionStarted or not at or at<self.sessionStarted or now-at>120 or at>now+5 then return end
  if not self:CurrentGuild() or self:ProgressInstanceBlocked() then return end
  local target,points=self:AwardDetails(owner,r)
  if not target then return end
  self:NotifyCompletion(target,points,owner,r.id)
end
function B:NotifyCompletion(target,points,owner,id)
  local prefs=self:ProgressPrefs() or {}
  local message=T("Bounty completed! %s — +%d bounty points"):format(target,points)
  if prefs.completionAlerts~=false then
    self:Print(message)
    if UIErrorsFrame and UIErrorsFrame.AddMessage then pcall(UIErrorsFrame.AddMessage,UIErrorsFrame,message,1,.82,.2,1) end
  end
  if prefs.guildAnnouncements==true then self:QueueCompletion(owner,id) end
end
-- Only a real key event sends optional public guild chat. Revalidate the award,
-- current guild and preferences at send time; never announce historical/cached records.
local input,prepared
function B:UpdateCompletionInput()
  if self~=B or not input then return end
  if not prepared and not U:IsCombatBlocked() and input.EnableKeyboard and input.SetPropagateKeyboardInput then
    local ok=pcall(function() input:EnableKeyboard(true); input:SetPropagateKeyboardInput(true) end); prepared=ok
  end
  if prepared and ((self.completionQueue and #self.completionQueue>0) or (self.revengeQueue and #self.revengeQueue>0)) and not self:Blocked() then input:Show() else input:Hide() end
end
function B:ClearCompletionQueue()
  self.completionQueue=nil; self:UpdateCompletionInput()
end
function B:QueueCompletion(owner,id)
  if self~=B or not input then return end
  self.completionQueue=self.completionQueue or {}
  if #self.completionQueue>=20 then return end
  local item={owner=owner,id=id,scope=self.scope,me=self.me,at=self:Now()}
  self.completionQueue[#self.completionQueue+1]=item
  if C_Timer and C_Timer.After then C_Timer.After(120,function()
    local q=self.completionQueue or {}; for i=#q,1,-1 do if q[i]==item then table.remove(q,i) end end
    self:UpdateCompletionInput()
  end) end
  self:UpdateCompletionInput()
end
function B:NextCompletionMessage()
  if self:Blocked() then return end
  local p=self:ProgressPrefs()
  if not p or p.guildAnnouncements~=true or not self:CurrentGuild() then self:ClearCompletionQueue(); return end
  local q=self.completionQueue or {}
  while #q>0 do
    local item=table.remove(q,1)
    if item.scope==self.scope and item.me==self.me and self:Now()-item.at<=120 then
      local r=self:Record(item.owner,item.id)
      local target,points
      if r then target,points=self:AwardDetails(item.owner,r) end
      if target then self:UpdateCompletionInput(); return "[KillOnSight] "..T("Bounty completed! %s defeated by %s - %d bounty points earned."):format(target,(self.roster[self.me].name or self.me),points) end
    end
  end
  self:UpdateCompletionInput()
end
if CreateFrame then
  input=CreateFrame("Frame",nil,UIParent); input:Hide(); input:SetSize(1,1); input:SetFrameStrata("DIALOG")
  input:SetScript("OnKeyDown",function()
    local message=B:NextCompletionMessage()
    local channel="GUILD"
    if not message and B.NextRevengeMessage then message,channel=B:NextRevengeMessage() end
    local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if message and type(send)=="function" then pcall(send,message,channel) end
  end)
  local events=CreateFrame("Frame")
  for _,event in ipairs({"PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","PLAYER_ENTERING_WORLD","PLAYER_GUILD_UPDATE"}) do pcall(events.RegisterEvent,events,event) end
  events:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_ENTERING_WORLD" or event=="PLAYER_GUILD_UPDATE" then B:ClearCompletionQueue(); if B.ClearRevengeQueue then B:ClearRevengeQueue() end else B:UpdateCompletionInput() end
  end)
  B:UpdateCompletionInput()
end
