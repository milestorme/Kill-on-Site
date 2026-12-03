-- Portrait.lua (Retail / Midnight only)
-- Overlay ring anchored to modern TargetFrame portrait.
--
-- Player KoS  -> Rare (silver) ring
-- Guild KoS   -> Elite (gold) ring
-- Honor       -> Elite-style green ring (when not also KoS)
--
-- We do NOT re-skin Blizzard's own TargetFrame textures.
-- We render our own overlay texture so we don't stretch/mis-size the default UI assets.

local f = CreateFrame("Frame")
local U = _G.KillOnSight_Util

local function InRestrictedInstance() return U:IsDisabledInstance() end

local function SafeToString(v)
  v=U:PublicValue(v)
  local ok, result = pcall(function()
    if type(v) ~= "string" then return nil end
    if v == "" then return nil end
    return v
  end)
  if not ok then return nil end
  return result
end

-- Forever stores surnames in the realm component of UnitFullName.
-- Check exact full identities before any legacy first-name fallback.
local function GetTargetIdentityKeys()
  local util = _G.KillOnSight_Util
  local full = util and util:UnitPlayerName("target")
  local key = util and util:PlayerKey(full)
  -- No first-name fallback: two Forever characters may share a given name.
  return key and {key} or {}
end

local function GetDataTables()
  local DB = _G.KillOnSight_DB
  if DB and DB.GetData then
    local ok, data = pcall(DB.GetData, DB)
    if ok and data then return data.players, data.guilds, data.honorPlayers end
  end
  return nil, nil, nil
end

local function IsListedTarget(list)
  if not list then return false end
  for _, key in ipairs(GetTargetIdentityKeys()) do
    if list[key] then return true end
  end
  return false
end

local function IsKoSTarget()
  if InRestrictedInstance() then return false end
  if U:ReadPublic(UnitExists,"target")~=true or U:ReadPublic(UnitIsPlayer,"target")~=true then return false end
  return IsListedTarget(select(1, GetDataTables()))
end

local function IsHonorTarget()
  if InRestrictedInstance() then return false end
  if U:ReadPublic(UnitExists,"target")~=true or U:ReadPublic(UnitIsPlayer,"target")~=true then return false end
  local _, _, honor = GetDataTables()
  return IsListedTarget(honor)
end

local function IsGuildKoSTarget()
  if InRestrictedInstance() then return false end
  if U:ReadPublic(UnitExists,"target")~=true or U:ReadPublic(UnitIsPlayer,"target")~=true then return false end
  local ok, rawGuildName = pcall(GetGuildInfo, "target")
  local guildName = ok and SafeToString(rawGuildName)
  if not guildName then return false end
  local _, guilds = GetDataTables()
  return guilds and guilds[guildName:lower()] ~= nil or false
end

-- Overlay texture management
local OVERLAY_TEX
local OVERLAY_PARENT
local OVERLAY_ANCHOR

local function GetTargetPortraitFrame()
  if _G.TargetFrame and _G.TargetFrame.TargetFrameContainer then
    local c = _G.TargetFrame.TargetFrameContainer
    if c.Portrait then
      return c.Portrait
    end
  end

  if _G.TargetFrame and _G.TargetFrame.portrait then
    return _G.TargetFrame.portrait
  end

  return nil
end

local function GetOverlayBaseSize(anchor)
  local w = (anchor and anchor.GetWidth and anchor:GetWidth()) or 0
  local h = (anchor and anchor.GetHeight and anchor:GetHeight()) or 0
  local size = math.max(w, h)
  if not size or size <= 0 then
    size = 64
  end

  local ringScale = 1.55
  size = math.floor(size * ringScale + 0.5)
  return size, size
end

local function EnsureOverlay()
  local anchor = GetTargetPortraitFrame()
  if not anchor then return nil end

  -- The "portrait" is often a Texture object, not a Frame.
  -- Textures do not have :CreateTexture(), so we create our overlay on the parent frame,
  -- but keep it anchored to the portrait region for perfect alignment.
  local parent = (anchor.CreateTexture and anchor) or (anchor.GetParent and anchor:GetParent()) or _G.TargetFrame
  if not parent or not parent.CreateTexture then return nil end

  if OVERLAY_TEX and OVERLAY_PARENT == parent and OVERLAY_ANCHOR == anchor then
    return OVERLAY_TEX
  end

  OVERLAY_PARENT = parent
  OVERLAY_ANCHOR = anchor

  OVERLAY_TEX = parent:CreateTexture(nil, "OVERLAY", nil, 7)
  OVERLAY_TEX:ClearAllPoints()
  OVERLAY_TEX:SetPoint("CENTER", anchor, "CENTER", 0, 0)

  local w, h = GetOverlayBaseSize(anchor)
  if OVERLAY_TEX.SetSize then
    OVERLAY_TEX:SetSize(w, h)
  end

  OVERLAY_TEX:Hide()
  return OVERLAY_TEX
end

local function ApplyOverlay(mode)
  -- Do not create new regions on Blizzard unit frames while locked down.
  local locked=U:IsCombatBlocked()
  local tex=OVERLAY_TEX
  if not locked then tex=EnsureOverlay() end
  if not tex then return end

  if mode == "none" then
    tex:Hide()
    return
  end

  local anchor = OVERLAY_ANCHOR or GetTargetPortraitFrame() or tex

  local w,h=64,64
  if not locked then w,h=GetOverlayBaseSize(anchor) end
  local offsetX = 0

  if mode == "rare" or mode == "bounty" then
    w = math.floor(w * 0.88 + 0.5)
    h = w
    offsetX = 4
  end

  if mode == "elite" or mode == "honor" then
    w = math.floor(w * 0.94 + 0.5)
    h = w
    offsetX = 12
  end

  if not locked then
    tex:ClearAllPoints()
    tex:SetPoint("CENTER", anchor, "CENTER", offsetX, 0)
    if tex.SetSize then tex:SetSize(w,h) end
  end

  local function TryAtlas(list)
    if not tex.SetAtlas then return false end
    for _, a in ipairs(list) do
      local ok = pcall(function()
        tex:SetAtlas(a, false)
      end)
      if ok and (not C_Texture or not C_Texture.GetAtlasInfo or C_Texture.GetAtlasInfo(a)) then
        return true
      end
    end
    return false
  end

  local applied = false

  if mode == "rare" or mode == "bounty" then
    applied = TryAtlas({
      "ui-hud-unitframe-target-portraiton-boss-rare-silver",
      "ui-hud-unitframe-target-portraiton-boss-rare-silver-2x",
      "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare",
    })

    if not applied then
      tex:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Rare")
      tex:SetTexCoord(0, 1, 0, 1)
    end
  else
    applied = TryAtlas({
      "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged",
      "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold",
      "ui-hud-unitframe-target-portraiton-boss-gold-winged",
      "ui-hud-unitframe-target-portraiton-boss-gold",
    })

    if not applied then
      tex:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Elite")
      tex:SetTexCoord(0, 1, 0, 1)
    end
  end

  if tex.SetVertexColor then
    if mode == "bounty" then tex:SetVertexColor(0.72, 0.45, 1, 1)
    elseif mode == "honor" then tex:SetVertexColor(0.15, 1, 0.3, 1)
    else tex:SetVertexColor(1, 1, 1, 1) end
  end
  tex:Show()
end

-- Do NOT touch Blizzard's TargetFrame frame textures.
-- On modern Retail unitframes, these textures are atlas-driven; calling :SetTexture()
-- on them can break the entire TargetFrame (missing art / displaced regions).
local function RestoreTargetFrameArt()
  if InRestrictedInstance() or U:IsCombatBlocked() then return end
  if _G.TargetFrame_Update then
    pcall(_G.TargetFrame_Update, _G.TargetFrame)
  end
  if _G.TargetFrame_CheckClassification then
    pcall(_G.TargetFrame_CheckClassification, _G.TargetFrame)
  end
end

local function Update()
  if InRestrictedInstance() then
    if OVERLAY_TEX then OVERLAY_TEX:Hide() end
    return
  end
  if U:ReadPublic(UnitExists,"target")~=true then
    ApplyOverlay("none")
    RestoreTargetFrameArt()
    return
  end

  if U:ReadPublic(UnitIsPlayer,"target")==true then
    if IsKoSTarget() then
      ApplyOverlay("rare")
    elseif IsHonorTarget() then
      ApplyOverlay("honor")
    elseif IsGuildKoSTarget() then
      ApplyOverlay("elite")
    elseif not InRestrictedInstance() and _G.KillOnSight_Bounty and _G.KillOnSight_Bounty:Get(_G.KillOnSight_Identity:UnitPlayerName("target")) and U:ReadPublic(UnitIsEnemy,"player","target")==true then
      ApplyOverlay("bounty")
    else
      ApplyOverlay("none")
      RestoreTargetFrameArt()
    end
    return
  end

  -- NPCs: never apply rings.
  ApplyOverlay("none")
  RestoreTargetFrameArt()
end

_G.KillOnSight_RefreshBountyPortrait = Update

f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("GROUP_ROSTER_UPDATE")
f:RegisterEvent("GUILD_ROSTER_UPDATE")
f:RegisterEvent("UNIT_CLASSIFICATION_CHANGED")
f:RegisterEvent("UNIT_NAME_UPDATE")
f:RegisterEvent("ADDON_LOADED")

f:SetScript("OnEvent", function(_, event, arg1)
  arg1=U:PublicValue(arg1)
  if event == "ADDON_LOADED" then
    if arg1 == "Blizzard_TargetingUI" or arg1 == "KillOnSight" then
      C_Timer.After(0.1, Update)
    end
    return
  end

  if event == "UNIT_CLASSIFICATION_CHANGED" or event == "UNIT_NAME_UPDATE" then
    if arg1 ~= "target" then return end
  end

  Update()
  if event == "PLAYER_TARGET_CHANGED" and not InRestrictedInstance() and U:ReadPublic(UnitExists,"target")==true and U:ReadPublic(UnitIsPlayer,"target")==false then
    C_Timer.After(0.15, Update)
    C_Timer.After(0.45, Update)
  end
end)

C_Timer.After(0.2, RestoreTargetFrameArt)
