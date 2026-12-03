local T = _G.KillOnSight_BountyText or function(s) return s end
-- Detector.lua
-- Unit-based detection and notification routing (Retail / Midnight only).
-- No CLEU dependency; relies on nameplates/target/mouseover/unit-scoped events.

local ADDON_NAME = ...
local L = KillOnSight_L
local U = _G.KillOnSight_Util

local DEFAULT_NEARBY_MAX_YARDS = 60
local FORCE_NEARBY_MAX_MULT = 1.5 -- allow a bit more distance for "high confidence" promotions

local function Now() return time() end

local function GetDB() return _G.KillOnSight_DB end
local function GetNotifier() return _G.KillOnSight_Notifier end
local function GetCore() return _G.KillOnSight_Core end

-- Hard gate for every instance, including battlegrounds and arenas.
local function _IsDisabledInstance()
  local util = _G.KillOnSight_Util
  if util and util.IsDisabledInstance then return util:IsDisabledInstance() end
  if type(IsInInstance) ~= "function" then return false end
  local ok, inside = pcall(function() return IsInInstance() == true end)
  return not ok or inside
end
local function GetNearby() return _G.KillOnSight_Nearby end
local function CanonicalName(name)
  local util = _G.KillOnSight_Util
  return (util and util.NormalizePlayerName and util:NormalizePlayerName(name)) or name
end
local function CanonicalKey(name)
  local util = _G.KillOnSight_Util
  if util and util.PlayerKey then return util:PlayerKey(name) end
  return type(name) == "string" and name:lower() or nil
end

-- Stealth/vanish detection via UNIT_AURA on target/mouseover/nameplates.
-- We use spellIDs to avoid localization issues.
local STEALTH_AURA_SPELLIDS = {
  1784,   -- Rogue: Stealth rank 1
  1785,   -- Rogue: Stealth rank 2
  1786,   -- Rogue: Stealth rank 3
  1787,   -- Rogue: Stealth rank 4
  1788,   -- Rogue: Stealth rank 5 (client/variant compatibility)
  1856,   -- Rogue: Vanish (often grants/refreshes Stealth)
  1857,   -- Rogue: Vanish rank 2
  11327,  -- Rogue: Vanish (older/alternate aura id seen on some clients)
  11329,  -- Rogue: Vanish rank 2 aura
  5215,   -- Druid: Prowl
  6783,   -- Druid: Prowl rank 2
  9913,   -- Druid: Prowl rank 3
  58984,  -- Night Elf: Shadowmeld
}

local stealthStateByGUID = {} -- guid -> true (stealthed)
local lastStealthNotifyAt = {} -- nameLower -> time
local visibleStateByGUID = {} -- guid -> true (visible)
local stealthLastSeenByGUID = {} -- guid -> last seen timestamp
local nameplateStealthCache = {} -- unit token -> last known non-secret player identity
local recentTargetGUID = nil
local recentTargetAt = 0
local recentTargetIdentity = nil

local STEALTH_STATE_TTL = 120
local STEALTH_NOTIFY_TTL = 120
local STEALTH_CLEANUP_INTERVAL = 30
local lastStealthCleanupAt = 0

local function CleanupStealthState(now)
  if (now - lastStealthCleanupAt) < STEALTH_CLEANUP_INTERVAL then return end
  lastStealthCleanupAt = now

  for guid, lastSeen in pairs(stealthLastSeenByGUID) do
    if (now - (lastSeen or 0)) > STEALTH_STATE_TTL then
      stealthLastSeenByGUID[guid] = nil
      stealthStateByGUID[guid] = nil
      visibleStateByGUID[guid] = nil
    end
  end

  for nameLower, lastAt in pairs(lastStealthNotifyAt) do
    if (now - (lastAt or 0)) > STEALTH_NOTIFY_TTL then
      lastStealthNotifyAt[nameLower] = nil
    end
  end
end

local function GetStealthNotifyCooldown()
  local DB = GetDB()
  local prof = DB and DB.GetProfile and DB:GetProfile()
  local cooldown = prof and tonumber(prof.stealthNotifyCooldownSeconds)
  if not cooldown or cooldown < 0 then cooldown = 8 end
  return cooldown
end

local function ShouldNotifyStealth(nameLower)
  local now = Now()
  local last = lastStealthNotifyAt[nameLower]
  local cooldown = GetStealthNotifyCooldown()
  if last and (now - last) < cooldown then return false end
  lastStealthNotifyAt[nameLower] = now
  return true
end

local function UnitHasStealthAura(unit)
  if not unit or unit == "" then return false end

  local auraLookup = C_UnitAuras and (C_UnitAuras.GetAuraDataBySpellID or C_UnitAuras.GetUnitAuraBySpellID)
  -- WoW Forever exposes GetUnitAuraBySpellID; other clients use
  -- C_UnitAuras.GetAuraDataBySpellID. Accept the global form as well for
  -- client builds that publish the Forever API outside the namespace.
  if not auraLookup and type(_G.GetUnitAuraBySpellID) == "function" then
    auraLookup = _G.GetUnitAuraBySpellID
  end

  if type(auraLookup) == "function" then
    for i = 1, #STEALTH_AURA_SPELLIDS do
      local id = STEALTH_AURA_SPELLIDS[i]
      local ok, aura = pcall(auraLookup, unit, id)
      if ok then aura=U:PublicValue(aura) else aura=nil end
      if type(aura)=="table" then
        return true, (U:PublicValue(aura.name) or U:ReadPublic(GetSpellInfo,id)) or "Stealth"
      end
    end
  end

  return false
end

-- Enemy stealth auras are not always queryable via UnitAuras for hostile units.
-- As a fallback, infer "hidden" transitions via UnitIsVisible()/nameplate removal while recently engaged.
local function UnitIsActuallyVisible(unit)
  if UnitIsVisible then
    local ok = UnitIsVisible(unit)
    if ok ~= nil then return ok end
  end
  return true
end

-- Only these classes can trigger a disappearance-based Hidden inference.
-- Confirmed stealth auras remain valid for any class (e.g. Shadowmeld).
local INFER_HIDDEN_CLASSES = {
  ROGUE = true,
  DRUID = true,
  HUNTER = true, -- Camouflage
}

-- A dead enemy can lose its nameplate exactly like a vanishing enemy.
-- Guard API values because newer clients may return restricted values.
local function IsUnitConfirmedDead(unit)
  if not unit then return false end
  local dead = false
  pcall(function()
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost(unit) == true then dead = true end
    if UnitIsDead and UnitIsDead(unit) == true then dead = true end
    if UnitHealth and UnitHealth(unit) == 0 then dead = true end
  end)
  return dead
end

-- Mounted players and transport transitions can temporarily lose nameplates.
-- These are not evidence of a stealth transition.
local function IsUnitConfirmedMounted(unit)
  if not unit then return false end
  local mounted = false
  pcall(function()
    if IsMounted and unit == "player" and IsMounted() == true then mounted = true end
    if UnitIsMounted and UnitIsMounted(unit) == true then mounted = true end
    if UnitOnTaxi and UnitOnTaxi(unit) == true then mounted = true end
    if UnitInVehicle and UnitInVehicle(unit) == true then mounted = true end
  end)
  return mounted
end

local function CheckStealthTransition(unit, name, classFile, guild, guid, highConfidence, statsMetadataHandled)
  if not guid or not name or name == "" then return end

  local now = Now()
  stealthLastSeenByGUID[guid] = now
  CleanupStealthState(now)

  local DB = GetDB()
  local Notifier = GetNotifier()
  if not DB or not Notifier then return end

  local prof = DB.GetProfile and DB:GetProfile() or nil
  if prof and prof.stealthDetectEnabled == false then
    stealthStateByGUID[guid] = nil
    return
  end

  if IsUnitConfirmedDead(unit) then
    stealthStateByGUID[guid] = nil
    visibleStateByGUID[guid] = nil
    return
  end

  local nowStealthed, auraName = UnitHasStealthAura(unit)
  local prev = stealthStateByGUID[guid] == true

  -- Spell casts are authoritative; visibility/nameplate loss alone is not stealth.
  -- Retain the aura path for confirmed stealth auras only.
  if nowStealthed and not prev then
    stealthStateByGUID[guid] = true

    local keyLower = CanonicalKey(name)
    if not keyLower then return end
    if ShouldNotifyStealth(keyLower) then
      if (not prof) or prof.stealthDetectAddToNearby ~= false then
        local Nearby = GetNearby()
        if Nearby and Nearby.Seen then
          Nearby:Seen(name, classFile, guild, (L and L.HIDDEN) or "Hidden", nil, guid, unit, statsMetadataHandled)
        end
      end

      if Notifier and Notifier.NotifyHidden then
        Notifier:NotifyHidden(name, auraName or "Stealth", guid)
      end
    end
  elseif (not nowStealthed) and prev then
    stealthStateByGUID[guid] = nil
  end
end

local function GetUnitGuild(unit)
  if not unit then return end
  if not GetGuildInfo then return end
  local ok, g = pcall(GetGuildInfo, unit)
  if not ok then return nil end
  g=U:PublicValue(g)
  local okCmp, result = pcall(function()
    if type(g) ~= "string" then return nil end
    if g == "" then return nil end
    return g
  end)
  if not okCmp or not result then return nil end
  return result
end

local function GetUnitNameSafe(unit)
  if not unit or unit == "" then return nil end
  if not UnitName then return nil end
  local ok, raw = pcall(UnitName, unit)
  if not ok then return nil end
  raw=U:PublicValue(raw)
  -- raw may be a tainted "secret" string; tostring does NOT untaint it.
  -- Wrap ALL comparisons and operations in pcall.
  local okCheck, result = pcall(function()
    if type(raw) ~= "string" then return nil end
    if raw == "" then return nil end
    return raw
  end)
  if not okCheck or not result then return nil end
  return result
end

local function GetUnitFullNameSafe(unit)
  if not unit or unit == "" then return nil, nil end
  if not UnitFullName then return nil, nil end
  local ok, n, r = pcall(UnitFullName, unit)
  if not ok then return nil, nil end
  n,r=U:PublicValue(n),U:PublicValue(r)
  local okN, name = pcall(function()
    if type(n) ~= "string" then return nil end
    if n == "" then return nil end
    return n
  end)
  if not okN or not name then return nil, nil end
  local realm = nil
  if r ~= nil then
    local okR, realmStr = pcall(function()
      if type(r) ~= "string" then return nil end
      if r == "" then return nil end
      return r
    end)
    if okR and realmStr then
      realm = realmStr
    end
  end
  return name, realm
end

local function UnitTargetsPlayer(unit)
  if not unit or unit == "" then return false end
  if not UnitExists or not UnitIsUnit then return false end
  local u = unit .. "target"
  local ok, result = pcall(function()
    if not UnitExists(u) then return false end
    return UnitIsUnit(u, "player") and true or false
  end)
  return (ok and result) or false
end

-- Throttle notifications per key (player/guild) using profile throttleSeconds.
local lastNotifyAt = {}
local function ShouldNotify(key)
  local DB = GetDB()
  if not DB then return false end
  local prof = DB.GetProfile and DB:GetProfile() or nil
  local t = (prof and tonumber(prof.throttleSeconds)) or 12
  local now = Now()
  if lastNotifyAt[key] and (now - lastNotifyAt[key]) < t then
    return false
  end
  lastNotifyAt[key] = now
  return true
end

-- Combat-entry correlation window (short-lived confidence boost).
local combatWindowUntil = 0
local function InCombatWindow()
  if not GetTime then return false end
  local ok, t = pcall(GetTime)
  if not ok or type(t) ~= "number" then return false end
  return (t < combatWindowUntil) and true or false
end

-- Track recent hostile engagements for win attribution (best-effort, no CLEU).
local recentEngagements = {}
local ENGAGE_WINDOW = 20 -- seconds
local function TrackEngagement(name, classFile, guild, guid)
  if not GetTime then return end
  if not name or name == "" then return end

  local key = CanonicalKey(name)
  if not key then return end

  recentEngagements[key] = {
    t = GetTime(),
    name = name,
    classFile = classFile,
    guild = guild,
    guid = guid,
  }
end

local Detector = {}

-- Preserve the last identity briefly, but never infer stealth from plate loss.
local goneNameplates = {}
local recentStealthCasts = {}
local lastCastCleanupAt = 0
local STEALTH_CAST_IDS = {
  [1784] = "Stealth", [1785] = "Stealth", [1786] = "Stealth", [1787] = "Stealth", [1788] = "Stealth",
  [1856] = "Vanish", [1857] = "Vanish",
  [5215] = "Prowl", [6783] = "Prowl", [9913] = "Prowl",
  [58984] = "Shadowmeld",
}
local function StealthCastName(spellID)
  local kind = STEALTH_CAST_IDS[spellID]
  if kind then return kind end
  if C_Spell and C_Spell.GetSpellName then
    local ok, name = pcall(C_Spell.GetSpellName, spellID)
    if ok and type(name) == "string" and (name == "Stealth" or name == "Prowl" or name == "Vanish" or name == "Shadowmeld") then
      return name
    end
  end
end

function Detector:OnNameplateRemoved(unit)
  if type(unit) ~= "string" then return end
  local cached = nameplateStealthCache[unit]
  nameplateStealthCache[unit] = nil
  if cached then
    goneNameplates[unit] = { info = cached, at = GetTime and GetTime() or 0 }
  end
end

function Detector:OnStealthSpellCast(unit, spellID)
  if type(unit) ~= "string" or not (unit == "target" or unit == "focus" or unit == "mouseover" or unit:match("^nameplate%d+$")) then return end
  local okSpell, kind = pcall(StealthCastName, spellID)
  if not okSpell or not kind then return end
  if _IsDisabledInstance() then return end
  local Core = GetCore()
  if Core and (Core._bgDisabled or Core._instDisabled) then return end
  local DB, Notifier = GetDB(), GetNotifier()
  if not DB or not Notifier then return end
  local prof = DB.GetProfile and DB:GetProfile()
  if prof and prof.stealthDetectEnabled == false then return end

  local info
  local okLive, live = pcall(function()
    if not UnitExists(unit) or not UnitIsPlayer(unit) or not UnitIsEnemy("player", unit) then return nil end
    local name, guid = U:UnitPlayerName(unit), U:SafePublicGUID(U:ReadPublic(UnitGUID,unit))
    if type(name) ~= "string" or name == "" or type(guid) ~= "string" then return nil end
    local _, classFile = U:ReadPublic(UnitClass,unit)
    return { name = CanonicalName(name), guid = guid, classFile = classFile, guild = GetUnitGuild(unit) }
  end)
  if okLive then info = live end
  -- Vanish may invalidate the target unit before the succeeded event is handled.
  -- Only recover the exact recently observed target, and only for a very short window.
  if not info and unit == "target" and recentTargetIdentity then
    local now = GetTime and GetTime() or 0
    if now - recentTargetAt <= 0.75 and recentTargetIdentity.guid == recentTargetGUID then
      info = recentTargetIdentity
    end
  end
  if not info and unit:match("^nameplate%d+$") then
    local gone = goneNameplates[unit]
    local now = GetTime and GetTime() or 0
    if gone and now - gone.at <= 1.5 then info = gone.info end
  end
  if not info or not info.name or not info.guid then return end
  local now = GetTime and GetTime() or 0
  local key = (CanonicalKey(info.name) or info.name:lower()) .. ":" .. tostring(spellID)
  if recentStealthCasts[key] and now - recentStealthCasts[key] < 1 then return end
  recentStealthCasts[key] = now
  if now - lastCastCleanupAt >= 30 then
    lastCastCleanupAt = now
    for oldKey, at in pairs(recentStealthCasts) do
      if now - at > 10 then recentStealthCasts[oldKey] = nil end
    end
    for oldUnit, gone in pairs(goneNameplates) do
      if now - (gone.at or 0) > 3 then goneNameplates[oldUnit] = nil end
    end
  end
  stealthStateByGUID[info.guid] = true
  stealthLastSeenByGUID[info.guid] = Now()
  CleanupStealthState(Now())
  local nameKey = CanonicalKey(info.name)
  if not nameKey or not ShouldNotifyStealth(nameKey) then return end
  if not prof or prof.stealthDetectAddToNearby ~= false then
    local Nearby = GetNearby()
    if Nearby and Nearby.Seen then
      pcall(Nearby.Seen, Nearby, info.name, info.classFile, info.guild,
        (L and L.HIDDEN) or "Hidden", nil, info.guid, nil)
    end
  end
  if Notifier.NotifyHidden then
    pcall(Notifier.NotifyHidden, Notifier, info.name, kind, info.guid)
  end
end

function Detector:PopMostRecentEngagement(maxAge)
  if not GetTime then return nil end
  local now = GetTime()
  local window = maxAge or ENGAGE_WINDOW
  local bestKey, bestT, bestEntry = nil, 0, nil
  for k, e in pairs(recentEngagements) do
    local t = (type(e) == "table") and e.t or e
    if t and (now - t) <= window and t > bestT then
      bestKey, bestT, bestEntry = k, t, e
    end
  end
  if bestKey then
    recentEngagements[bestKey] = nil
    if type(bestEntry) == "table" then
      return (bestEntry.name or bestKey), bestEntry.classFile, bestEntry.guild, bestEntry.guid
    end
    return bestKey
  end
end

function Detector:PopEngagementForName(name)
  if not name or name == "" then return nil end
  local clean = CanonicalName(name)
  local key = CanonicalKey(clean)
  if not key then return nil end

  local e = recentEngagements[key]
  if not e or type(e) ~= "table" then return nil end

  recentEngagements[key] = nil
  return (e.name or clean), e.classFile, e.guild, e.guid
end

function Detector:PopEngagementForGUID(guid)
  if type(guid) ~= "string" or guid == "" then return nil end
  for key, e in pairs(recentEngagements) do
    if type(e) == "table" and e.guid == guid then
      recentEngagements[key] = nil
      return (e.name or key), e.classFile, e.guild, e.guid
    end
  end
end

-- Clear the engagement queue (used for best-effort win/loss attribution).
-- Called by Midnight_Stats on Reset Stats so old engagements can't repopulate.
function Detector:ResetEngagementQueue()
  for k in pairs(recentEngagements) do
    recentEngagements[k] = nil
  end
end

-- Combat window timing.
do
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_REGEN_DISABLED")
  f:RegisterEvent("PLAYER_REGEN_ENABLED")
  f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
      combatWindowUntil = (GetTime and GetTime() or 0) + 2
    elseif event == "PLAYER_REGEN_ENABLED" then
      combatWindowUntil = 0
    end
  end)
end

-- Debounced GUI refresh (provided by Core)
local function ScheduleGUIRefresh()
  local Core = GetCore()
  if Core and Core._ScheduleGUIRefresh then
    Core:_ScheduleGUIRefresh()
  elseif Core and Core.ScheduleGUIRefresh then
    Core:ScheduleGUIRefresh()
  end
end

-- Coalesce repeated KoS/Guild GUI refresh requests for unchanged sightings.
-- Notifications and DB seen timestamps still run on every detection.
local trackedRefreshAt = {}
local trackedRefreshSweepAt = 0
local function RefreshTrackedSighting(key)
  local now = (GetTime and GetTime()) or 0
  if now - trackedRefreshSweepAt >= 60 then
    for k, at in pairs(trackedRefreshAt) do
      if now - at > 15 then trackedRefreshAt[k] = nil end
    end
    trackedRefreshSweepAt = now
  end
  local previous = trackedRefreshAt[key]
  if previous and now - previous < 1.0 then return end
  trackedRefreshAt[key] = now
  ScheduleGUIRefresh()
end

-- Determine whether a unit is within Nearby range.
local function IsWithinNearbyRange(unit, forceNearby)
  if not UnitDistanceSquared then
    return true -- no API, can't filter
  end
  local distSq = UnitDistanceSquared(unit)
  if not distSq then return true end

  local maxYards = DEFAULT_NEARBY_MAX_YARDS
  if forceNearby then
    maxYards = maxYards * FORCE_NEARBY_MAX_MULT
  end

  return distSq <= (maxYards * maxYards)
end

-- Avoid repeating expensive Stats writes and full GUI refreshes for an unchanged
-- world mouseover. Other unit paths and all detection/notification logic remain live.
local mouseoverStatsAt = {}
local mouseoverStatsSweepAt = 0
local MOUSEOVER_STATS_INTERVAL = 1.0
local function ShouldUpdateMouseoverStats(unit, guid, name, classFile, guild)
  if unit ~= "mouseover" or not guid then return true end
  local now = (GetTime and GetTime()) or 0
  if now - mouseoverStatsSweepAt >= 60 then
    for key, entry in pairs(mouseoverStatsAt) do
      if now - entry.at > 10 then mouseoverStatsAt[key] = nil end
    end
    mouseoverStatsSweepAt = now
  end
  local old = mouseoverStatsAt[guid]
  if old and now - old.at < MOUSEOVER_STATS_INTERVAL and old.name == name
      and old.classFile == classFile and old.guild == guild then
    return false
  end
  mouseoverStatsAt[guid] = { at = now, name = name, classFile = classFile, guild = guild }
  return true
end

-- Canonical live-unit observation entry point. All detection sources submit the
-- unit token here; source is diagnostic context only and never changes results.
-- Keep the work synchronous so transient nameplate tokens are read while valid.
function Detector:ObserveUnit(unit, forceNearby, source)
  unit=U:PublicValue(unit)
  if type(unit)~="string" or unit=="" then return end
  -- Hard gate: never run detection inside Delves/dungeons/raids/scenarios.
  if _IsDisabledInstance() then return end
  if UnitExists and U:ReadPublic(UnitExists,unit)~=true then return end

  local DB = GetDB()
  local Notifier = GetNotifier()
  if not DB or not Notifier then return end

  local guid = U:SafePublicGUID(U:ReadPublic(UnitGUID,unit))
  local name = GetUnitNameSafe(unit)
  if not name then return end
  -- Use the same unit identity as the rest of the addon.
  local util = _G.KillOnSight_Util
  if util and util.UnitPlayerName then
    local full = util:UnitPlayerName(unit)
    if full then name = full end
  end

  -- Nameplates include NPCs, pets and totems. We must only track *enemy players*.
  local isPlayerUnit = false
  if UnitIsPlayer then
    local okP, p = pcall(UnitIsPlayer, unit)
    isPlayerUnit = okP and U:PublicValue(p)==true or false
  end
  local isPlayerGUID = false
  if guid then
    local okM, m = pcall(string.match, guid, '^Player%-')
    isPlayerGUID = (okM and m ~= nil)
  end

  -- Retail can briefly report hostile nameplate units as not-attackable (UnitCanAttack false)
  -- right as the nameplate appears. Prefer friend/enemy APIs and fall back to GUID-based assumptions.
  -- All WoW API boolean returns can be tainted in instances; wrap in pcall.
  local isHostile = nil
  local hostileReadOK=pcall(function()
    if UnitIsEnemy then
      local e = UnitIsEnemy('player', unit)
      if e ~= nil then isHostile = e and true or false; return end
    end
    if UnitIsFriend then
      local f = UnitIsFriend('player', unit)
      if f ~= nil then isHostile = not f; return end
    end
    if UnitCanAttack then
      local ca = UnitCanAttack('player', unit)
      if ca ~= nil then isHostile = ca and true or false; return end
    end
  end)
  if not hostileReadOK then return end
  if isHostile == nil and isPlayerGUID and tostring(unit):match('^nameplate') then
    isHostile = true
  end

  local isEnemyPlayer = (isPlayerUnit or isPlayerGUID) and (isHostile == true)

  -- Evaluate confidence once per observation. The promoted forceNearby flag
  -- then carries the same result into stealth and engagement handling below.
  if not forceNearby then
    local targetsPlayer = UnitTargetsPlayer(unit)
    if targetsPlayer or InCombatWindow() then
      forceNearby = true
    end
  end

  local classFile = nil
  if isPlayerUnit and UnitClass then
    local okClass, _, classToken = pcall(UnitClass, unit)
    classToken=U:PublicValue(classToken)
    if okClass and type(classToken) == "string" then
      classFile = classToken
    end
  end
  local guild = GetUnitGuild(unit)

  -- Resolve the Stats refresh policy once, then perform at most one DB metadata
  -- write for this observation. Nearby remains responsible for display state.
  local statsIdentityName = name
  local updateStats = isEnemyPlayer and ShouldUpdateMouseoverStats(unit, guid, name, classFile, guild)
  local withinNearbyRange = IsWithinNearbyRange(unit, forceNearby)
  local factionGroup = isEnemyPlayer and U:ReadPublic(UnitFactionGroup,unit) or nil
  local writeStats = (isEnemyPlayer and (updateStats or (withinNearbyRange and factionGroup and factionGroup ~= ""))) and true or false
  if writeStats and DB.NoteEnemySeen then
    DB:NoteEnemySeen(name, classFile, guild, guid, factionGroup)
  end
  if updateStats then
    local Core = GetCore()
    if Core and Core.TouchEncounter then
      Core:TouchEncounter(guid, statsIdentityName, classFile, guild, true)
    end
  end

  -- Snapshot identities BEFORE the nameplate unit token becomes invalid.
  -- Target observations also keep a short-lived GUID association for Vanish.
  if isEnemyPlayer and guid and name and classFile then
    local okCache = pcall(function()
      local key = CanonicalKey(name)
      if key then
        local t = GetTime and GetTime() or 0
        if unit == "target" then
          recentTargetGUID, recentTargetAt = guid, t
          recentTargetIdentity = { guid = guid, name = name, classFile = classFile, guild = guild }
        elseif type(unit) == "string" and unit:match("^nameplate%d+$") then
          goneNameplates[unit] = nil
          nameplateStealthCache[unit] = {
            guid = guid, name = name, key = key, classFile = classFile,
            guild = guild, seenAt = t, dead = IsUnitConfirmedDead(unit),
            mounted = IsUnitConfirmedMounted(unit),
          }
        end
      end
    end)
  end

  -- Stealth detection via UNIT_AURA on target/mouseover/nameplates.
  if isEnemyPlayer then
    local highConfidence = forceNearby or (unit == "target")
    CheckStealthTransition(unit, name, classFile, guild, guid, highConfidence, writeStats)
  end

  -- Class/guild metadata can arrive late; ensure the Stats UI updates.
  if updateStats then
    ScheduleGUIRefresh()
  end

  -- Maintain guild->guid mapping for attacker UI.
  if guid and guild and DB.UpdateLastAttackerGuildByGUID then
    DB:UpdateLastAttackerGuildByGUID(guid, guild)
  elseif name and guild and DB.UpdateLastAttackerGuild then
    DB:UpdateLastAttackerGuild(name, guild)
  end

  -- Resolve list classification once for this observation and reuse it for
  -- both Nearby tagging and notification handling. This is per-call state,
  -- not a cache, so list edits take effect on the next observed unit event.
  local playerEntry = DB.LookupPlayer and DB:LookupPlayer(name)
  local honorEntry, guildEntry
  if not playerEntry and guild and guild ~= "" and DB.LookupGuild then
    if DB.LookupHonor then honorEntry = DB:LookupHonor(name) end
    if not honorEntry then guildEntry = DB:LookupGuild(guild) end
  end

  local B=_G.KillOnSight_Bounty
  local bounty
  if isEnemyPlayer and withinNearbyRange and not playerEntry and not guildEntry and B then
    if not honorEntry and DB.LookupHonor then honorEntry=DB:LookupHonor(name) end
    if not honorEntry then bounty=B:Get(name) end
  end
  -- Nearby list population (hostile players)
  if isEnemyPlayer then
    if withinNearbyRange then
      local kosType = nil
      if playerEntry then
        kosType = playerEntry.type or (L and L.KOS) or "KoS"
      elseif guildEntry then
        kosType = guildEntry.type or (L and L.GUILD_KOS) or "Guild"
      elseif bounty then
        kosType = "Bounty"
      end

      local Nearby = GetNearby()
      if Nearby and Nearby.Seen then
        local nearbyName = name
        Nearby:Seen(nearbyName, classFile, guild, kosType, (UnitLevel and UnitLevel(unit)) or nil, guid, unit, writeStats)
      end
    end

    -- Engagement tracking for win attribution (best-effort).
    local isDirectUnit = (unit == "target" or unit == "mouseover")
    if forceNearby or isDirectUnit then
      TrackEngagement(statsIdentityName or name, classFile, guild, guid)
    end
  end

  -- KoS player notification
  if playerEntry then
    if classFile and DB.SetPlayerClass then DB:SetPlayerClass(name, classFile) end
    DB:MarkSeenPlayer(name)

    local key = "p:" .. (CanonicalKey(name) or name:lower())
    RefreshTrackedSighting(key)
    if ShouldNotify(key) then
      Notifier:NotifyPlayer(playerEntry.type or (L and L.KOS) or "KoS", name, playerEntry.reason)
    end
    return
  end

  -- Guild notification (when guild is known and tracked)
  if guild and guild ~= "" and DB.LookupGuild then
    -- Personal Honor exempts a player from guild-wide KoS alerts.
    -- Personal KoS was already checked above and always takes precedence.
    if honorEntry then return end
    if guildEntry then
      DB:MarkSeenGuild(guild)

      local key = "g:" .. guild:lower()
      RefreshTrackedSighting(key)
      if ShouldNotify(key) then
        Notifier:NotifyGuild(guildEntry.type or (L and L.GUILD_KOS) or "Guild", name, guild, guildEntry.reason)
      end
      return
    end
  end
  if bounty and B:AlertsEnabled() then
    local nearby=GetNearby()
    if nearby and nearby.HasBountyPresence and nearby:HasBountyPresence(name) and nearby.ConsumeKoSGuildAnnouncement then
      local chat,strong=nearby:ConsumeKoSGuildAnnouncement(name,"Bounty")
      if chat then Notifier:Chat("|cffb478ff["..T("Bounty").."]|r "..T("%s — %d contributor(s), %d pts"):format(name,bounty.count,bounty.points)) end
      if strong then Notifier:Sound(); Notifier:Flash() end
    end
  end
end

-- Compatibility adapter for older integrations and saved UI callbacks.
function Detector:CheckUnit(unit, forceNearby, source)
  return self:ObserveUnit(unit, forceNearby, source)
end

_G.KillOnSight_Detector = Detector
return Detector
