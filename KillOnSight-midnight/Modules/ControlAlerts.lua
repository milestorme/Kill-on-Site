-- Say a short callout when a recognized hostile crowd-control aura is applied.
-- Combat-log access is unavailable in Forever; use the player's aura API instead.
local frame = CreateFrame("Frame")
local util = _G.KillOnSight_Util

local CONTROL_AURAS = {
  { 6770, "sap", "Sapped!" }, { 2070, "sap", "Sapped!" }, { 11297, "sap", "Sapped!" },
  { 118, "polymorph", "Sheeped!" }, { 12824, "polymorph", "Sheeped!" },
  { 12825, "polymorph", "Sheeped!" }, { 12826, "polymorph", "Sheeped!" },
  { 28271, "polymorph", "Sheeped!" }, { 28272, "polymorph", "Sheeped!" },
  { 710, "banish", "Banished!" }, { 18647, "banish", "Banished!" },
}

local instanceDisabled = false
local activeControls = {}
local scanPending = false
local scanGeneration = 0
local pendingAnnouncements = {}

-- An independent, non-mouse keyboard listener. Never change keyboard
-- propagation during combat; configure it before accepting any input.
local inputFrame = CreateFrame("Frame", nil, UIParent)
inputFrame:Hide()
inputFrame:SetSize(1, 1)
inputFrame:SetFrameStrata("DIALOG")
local inputReady = false

local function UpdateInputFrame()
  if inputReady and not instanceDisabled and next(pendingAnnouncements) then
    inputFrame:Show()
  else
    inputFrame:Hide()
  end
end

local function PrepareInput()
  if inputReady then return end
  if util:IsCombatBlocked() then return end
  if not inputFrame.EnableKeyboard or not inputFrame.SetPropagateKeyboardInput then return end
  inputReady = pcall(function() inputFrame:EnableKeyboard(true); inputFrame:SetPropagateKeyboardInput(true) end)
  UpdateInputFrame()
end

local function IsSecret(value)
  if type(issecretvalue) == "function" and issecretvalue(value) then return true end
  if type(issecrettable) == "function" and issecrettable(value) then return true end
  return false
end

local function IsDisabledInstance()
  if util and util.IsDisabledInstance then
    local ok, disabled = pcall(function() return util:IsDisabledInstance() end)
    return not ok or disabled == true
  end
  if type(IsInInstance) ~= "function" then return false end
  local ok, inside = pcall(function() return IsInInstance() == true end)
  return not ok or inside == true
end

local function ReadAuraState(spellID)
  local secrets = C_Secrets
  if secrets and type(secrets.ShouldSpellAuraBeSecret) == "function" then
    local ok, hidden = pcall(secrets.ShouldSpellAuraBeSecret, spellID)
    if not ok or IsSecret(hidden) or hidden == true then return nil end
  end

  local auraAPI = C_UnitAuras
  if not auraAPI or type(auraAPI.GetUnitAuraBySpellID) ~= "function" then return nil end
  local ok, aura = pcall(auraAPI.GetUnitAuraBySpellID, "player", spellID)
  if not ok or IsSecret(aura) then return nil end
  return aura ~= nil
end

local function ScanControlAuras()
  scanPending = false
  if instanceDisabled or IsDisabledInstance() then return end

  local nextControls, uncertainGroups, announcements = {}, {}, {}
  for _, entry in ipairs(CONTROL_AURAS) do
    local spellID, group, message = entry[1], entry[2], entry[3]
    local state = ReadAuraState(spellID)
    if state == true then
      nextControls[group] = true
      if not activeControls[group] then announcements[group] = message end
    elseif state == nil then
      uncertainGroups[group] = true
    end
  end

  -- Keep prior state while Forever hides an aura, so an unreadable aura
  -- cannot cause duplicate callouts on every later UNIT_AURA event.
  for group in pairs(activeControls) do
    if uncertainGroups[group] then nextControls[group] = true end
  end

  -- Aura events only queue messages; never call protected chat APIs here.
  -- Drop pending callouts as soon as a control is known to have ended.
  for group in pairs(pendingAnnouncements) do
    if not nextControls[group] then pendingAnnouncements[group] = nil end
  end
  for group, message in pairs(announcements) do
    pendingAnnouncements[group] = message
  end
  activeControls = nextControls
  UpdateInputFrame()
end

local function ScheduleScan()
  if scanPending then return end
  scanPending = true
  if C_Timer and C_Timer.After then
    local generation = scanGeneration
    C_Timer.After(0.05, function()
      if generation == scanGeneration then ScanControlAuras() end
    end)
  else
    ScanControlAuras()
  end
end

-- Send at most one callout per genuine key event. Recheck the aura at
-- the moment of input, including during the 50 ms coalescing window.
-- Unknown/secret aura states are not sufficient to send public chat.
inputFrame:SetScript("OnKeyDown", function()
  if instanceDisabled or IsDisabledInstance() then
    pendingAnnouncements = {}
    UpdateInputFrame()
    return
  end
  local messageToSend
  for group, message in pairs(pendingAnnouncements) do
    local confirmed = false
    for _, entry in ipairs(CONTROL_AURAS) do
      if entry[2] == group and ReadAuraState(entry[1]) == true then
        confirmed = true
        break
      end
    end
    if not confirmed then
      pendingAnnouncements[group] = nil
    elseif not messageToSend then
      messageToSend = message
      pendingAnnouncements[group] = nil
    end
  end
  UpdateInputFrame()
  if not messageToSend then return end
  -- Use the current chat API directly rather than its deprecated wrapper.
  -- No timer, retry, synthetic input, or automatic send outside this handler.
  local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
  if type(send) == "function" then pcall(send,messageToSend,"SAY") end
end)

frame:SetScript("OnEvent", function(_, event, unit)
  if event == "PLAYER_REGEN_ENABLED" then
    PrepareInput()
    return
  end
  if event == "PLAYER_ENTERING_WORLD" then
    instanceDisabled = IsDisabledInstance()
    activeControls = {}
    pendingAnnouncements = {}
    scanPending = false
    scanGeneration = scanGeneration + 1
    PrepareInput()
    UpdateInputFrame()
    return
  end

  unit=util:PublicValue(unit)
  if event == "UNIT_AURA" and unit == "player" and not instanceDisabled then
    ScheduleScan()
  end
end)

instanceDisabled = IsDisabledInstance()
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("UNIT_AURA")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
PrepareInput()
