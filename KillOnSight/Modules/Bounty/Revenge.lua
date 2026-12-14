local T = _G.KillOnSight_BountyText or function(s) return s end
-- Local per-character revenge settings; no wire changes or new detection events.
local B=_G.KillOnSight_Bounty
local I=_G.KillOnSight_Identity
local U=_G.KillOnSight_Util
function B:RevengeCharacter()
  if self.revengeIdentity then return self.revengeIdentity end
  local me=self:Key(self:Read(I.UnitPlayerName,I,"player"))
  if me and self==B then self.revengeIdentity=me end
  return me
end
function B:RevengePrefs(create)
  if self~=B then
    if create then self.testRevengePrefs=self.testRevengePrefs or {} end
    return self.testRevengePrefs
  end
  local me=self:RevengeCharacter(); if not me then return end
  local root=KillOnSightDB.revengePreferences
  if create then root=root or {}; KillOnSightDB.revengePreferences=root; root[me]=root[me] or {} end
  return root and root[me]
end
function B:RevengeStatus(name,guid)
  local prefs=self:RevengePrefs() or {}; if prefs.enabled==false then return nil end
  local db=self:RevengeStore(); local r=db and db[self:Key(name) or ""]
  if not r or r.skipped or (guid and guid~="" and guid~=r.guid) or self:Now()-r.at>30*86400 then return nil end
  return r.avenged and "|cff72db83"..T("Revenge achieved").."|r" or "|cffff5555"..T("Revenge pending").."|r"
end
function B:RefreshRevengeDetail()
  if self~=B then return end
  if self.panel and self.panel:IsVisible() then if self.panel.mode=="Revenge" then self.panel:Refresh() elseif self.panel.RefreshRevengeDetail then self.panel:RefreshRevengeDetail() end end
  local g=_G.KillOnSight_GUI; if g and g.RefreshBountyTags then g:RefreshBountyTags() end
  local n=_G.KillOnSight_Nearby; if n and n.frame and n.frame:IsShown() then n:ScheduleRefresh(true) end
end
function B:CheckRevenge(name,guid)
  if self:ProgressInstanceBlocked() then return end
  local key=self:Key(name); guid=U:SafePublicGUID(guid); if not key or not guid then return end
  local db=self:RevengeStore(); local r=db and db[key]
  if not r or r.guid~=guid or r.avenged or self:Now()-r.at>30*86400 then return end
  r.avenged=true -- consume the outstanding revenge before any side effect
  local prefs=self:RevengePrefs() or {}; if prefs.enabled==false then r.skipped=true; return end
  r.revengeCount=(r.revengeCount or 0)+1; r.lastRevengeAt=self:Now()
  self:RefreshRevengeDetail()
  self:NotifyRevenge(name,prefs)
  return true
end
function B:NotifyRevenge(name,prefs)
  if prefs.alerts~=false then self:Print(T("Revenge achieved against %s!"):format(name)) end
  if self~=B then return end -- isolated tests never emit live effects
  if prefs.alerts~=false then
    local d=_G.KillOnSight_DB; local s=d and d:StatsGetPlayer(name) or {}
    local msg=T("REVENGE ACHIEVED! %s (%d W / %d L)"):format(name,s.wins or 0,s.loses or 0)
    if UIErrorsFrame and UIErrorsFrame.AddMessage then pcall(UIErrorsFrame.AddMessage,UIErrorsFrame,msg,1,.25,.25,1) end
  end
  if prefs.sound~=false and _G.KillOnSight_AlertAudio then pcall(_G.KillOnSight_AlertAudio.Play,_G.KillOnSight_AlertAudio,"revenge") end
  if prefs.say or prefs.party or prefs.guild then self:QueueRevenge(name,prefs) end
  if prefs.screenshot==true and C_Timer and C_Timer.After and type(Screenshot)=="function" then
    local me=self:RevengeCharacter(); local generation=self.revengeGeneration or 0
    -- Coalesce rapid revenge kills into one screenshot, never take one after a zone change.
    if not self.screenshotPending then
      local token={}; self.screenshotPending=token
      C_Timer.After(.7,function()
        if self.screenshotPending~=token then return end
        self.screenshotPending=nil
        local current=self:RevengePrefs() or {}
        if current.enabled~=false and current.screenshot==true and self:RevengeCharacter()==me and (self.revengeGeneration or 0)==generation and not self:ProgressInstanceBlocked() then pcall(Screenshot) end
      end)
    end
  end
end
function B:RevengeChannelAvailable(channel)
  if channel=="SAY" then return true end
  if channel=="PARTY" then return self:Read(IsInGroup)==true and self:Read(IsInRaid)~=true end
  if channel=="GUILD" then return self:Read(IsInGuild)==true end
end
function B:QueueRevenge(name,prefs)
  self.revengeQueue=self.revengeQueue or {}; local q=self.revengeQueue
  local me=self:RevengeCharacter(); if not me then return end
  for _,pair in ipairs({{"say","SAY"},{"party","PARTY"},{"guild","GUILD"}}) do
    if prefs[pair[1]]==true and self:RevengeChannelAvailable(pair[2]) and #q<20 then
      local item={name=name,channel=pair[2],pref=pair[1],me=me,at=self:Now()}; q[#q+1]=item
      if self==B and C_Timer and C_Timer.After then C_Timer.After(120,function()
        local queue=self.revengeQueue or {}; for i=#queue,1,-1 do if queue[i]==item then table.remove(queue,i) end end; self:UpdateCompletionInput()
      end) end
    end
  end
  self:UpdateCompletionInput()
end
function B:ClearRevengeQueue()
  self.revengeQueue=nil; self.revengeGeneration=(self.revengeGeneration or 0)+1; self.screenshotPending=nil
  self:UpdateCompletionInput()
end
function B:NextRevengeMessage()
  if self:Blocked() then return end
  local prefs=self:RevengePrefs() or {}; local q=self.revengeQueue or {}
  while #q>0 do
    local item=table.remove(q,1)
    if prefs.enabled~=false and prefs[item.pref]==true and item.me==self:RevengeCharacter() and self:Now()-item.at<=120 and self:RevengeChannelAvailable(item.channel) then
      self:UpdateCompletionInput(); return "[KillOnSight] "..T("Revenge achieved against %s!"):format(item.name),item.channel
    end
  end
  self:UpdateCompletionInput()
end

-- Read-only lookup; no new scanners or periodic revenge polling.
function B:PendingRevenge(name,guid,records,prefs)
  prefs=prefs or self:RevengePrefs() or {}
  if prefs.enabled==false then return false end
  records=records or self:RevengeStore(); if not records or not next(records) then return false end
  local r=records[self:Key(I:Qualify(name)) or ""]
  return r and not r.avenged and not r.skipped and (not guid or guid=="" or guid==r.guid) and self:Now()-r.at<=30*86400 or false
end
function B:RevengeNearby(entry)
  local prefs=self:RevengePrefs() or {}
  if prefs.nearbyAlert==false or not self:PendingRevenge(entry.fullName or entry.name,entry.guid,nil,prefs) or self:ProgressInstanceBlocked() then return end
  local name=entry.fullName or entry.name
  local message=T("Revenge target nearby: %s"):format(name)
  self:Print(message)
  if UIErrorsFrame and UIErrorsFrame.AddMessage then pcall(UIErrorsFrame.AddMessage,UIErrorsFrame,message,1,.25,.25,1) end
end

