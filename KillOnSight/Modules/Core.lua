-- Notice for enemy nameplates (shown every login/reload if disabled)
local function CheckEnemyNameplatesNotice()
  -- Some clients split enemy nameplate CVars; treat enemy nameplates as enabled if ANY relevant toggle is on.
  local function cvarOn(name)
    local v = GetCVar and GetCVar(name)
    return v == "1"
  end

  local enemyOn = cvarOn("nameplateShowEnemies") or cvarOn("nameplateShowEnemyNPCs") or cvarOn("nameplateShowEnemyMinions")
  if enemyOn then return end

  local Loc = KillOnSight_L
  local msg = (Loc and Loc.ENEMY_NAMEPLATES_REQUIRED) or "Nearby passive detection requires Enemy Nameplates enabled."

  local function _print()
    if DEFAULT_CHAT_FRAME then
      DEFAULT_CHAT_FRAME:AddMessage("|cffFF0000KillOnSight:|r " .. msg)
    end
  end

  -- Delay so it shows after other startup messages
  if C_Timer and C_Timer.After then
    C_Timer.After(5, _print)
  else
    _print()
  end
end


-- Core.lua
local ADDON_NAME = ...
local L = KillOnSight_L

local Core = CreateFrame("Frame")
local I,U,B,A=KillOnSight_Identity,KillOnSight_Util,KillOnSight_Bounty,KillOnSight_ClassicAlerts
local T=KillOnSight_BountyText
local D=KillOnSight_Detector
local pendingBlows,credited={},{}
KillOnSight_WhatsNew={version="4.0.0",body=[[Classic detection rebuild

• Combat log events, nameplates, targets and mouseovers share one record per enemy. Routine updates run in batches during crowded fights.

• Stats credits killing blows once. Attackers still lists other enemies who hit you.

• Open /kos bounty for guild offers, claims and rankings. Track personal rivals with /kos revenge, even without a guild.

• Use /kos alerts to choose targeting sounds or turn on open-world /say callouts for Sap, Polymorph and Banish.

• Add exceptions to Guild KoS with /kos honor. Share individual entries without including private notes.

• Use /kos profile list to view your settings profiles.]]}
local function ShowWhatsNewOnce(force)
  local db = _G.KillOnSight_DB
  if not db or not db.realmDB or not CreateFrame or not UIParent then return end

  local getMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  local version = getMetadata and getMetadata(ADDON_NAME, "Version")
  if not version or version == "" then return end

  local saved = db.realmDB
  if not force and saved.whatsNewSeenVersionClassicPipelineTest == version then return end

  local title = string.format(L.UI_WHATS_NEW_TITLE, version)
  local changelog = _G.KillOnSight_WhatsNew
  if not changelog or changelog.version ~= version or not changelog.body then return end
  local body = changelog.body

  local dialog = _G.KillOnSight_WhatsNewFrame
  if not dialog then
    dialog = CreateFrame("Frame", "KillOnSight_WhatsNewFrame", UIParent, "BackdropTemplate")
    dialog:Hide()
    dialog:SetSize(570, 420)
    dialog:SetPoint("CENTER")
    dialog:SetFrameStrata("DIALOG")
    dialog:SetClampedToScreen(true)
    dialog:SetMovable(true)
    dialog:EnableMouse(true)
    if dialog.SetBackdrop then
      dialog:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 },
      })
    end

    local titleBar = CreateFrame("Frame", nil, dialog)
    titleBar:SetPoint("TOPLEFT", 12, -8)
    titleBar:SetPoint("TOPRIGHT", -12, -8)
    titleBar:SetHeight(38)
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() dialog:StartMoving() end)
    titleBar:SetScript("OnDragStop", function() dialog:StopMovingOrSizing() end)

    dialog.title = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    dialog.title:SetPoint("CENTER")

    dialog.scroll = CreateFrame("ScrollFrame", nil, dialog, "UIPanelScrollFrameTemplate")
    dialog.scroll:SetPoint("TOPLEFT", 22, -54)
    dialog.scroll:SetPoint("BOTTOMRIGHT", -38, 52)
    dialog.content = CreateFrame("Frame", nil, dialog.scroll)
    dialog.content:SetWidth(486)
    dialog.scroll:SetScrollChild(dialog.content)
    dialog.body = dialog.content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    dialog.body:SetPoint("TOPLEFT", 8, -6)
    dialog.body:SetWidth(462)
    dialog.body:SetJustifyH("LEFT")
    dialog.body:SetJustifyV("TOP")

    dialog.close = CreateFrame("Button", nil, dialog, "UIPanelButtonTemplate")
    dialog.close:SetSize(120, 24)
    dialog.close:SetPoint("BOTTOM", 0, 16)
    dialog.close:SetText(L.UI_CLOSE)
    dialog.close:SetScript("OnClick", function() dialog:Hide() end)
  end

  dialog.title:SetText(title)
  dialog.body:SetText(body)
  dialog.content:SetHeight(math.max(dialog.body:GetStringHeight() + 14, dialog.scroll:GetHeight()))
  dialog:Show()
  -- Save at display time: relogs and /reload won't repeat this version's notice.
  saved.whatsNewSeenVersionClassicPipelineTest = version
end




-- Fallback: fire the notice once on first PLAYER_ENTERING_WORLD in case the ADDON_LOADED path changes.
local KOS_NameplateNoticePEW
local band = (bit and bit.band) or (bit32 and bit32.band)

local function GetDB()       return _G.KillOnSight_DB       end
local function GetDetector() return _G.KillOnSight_Detector end

local function GetSync()     return _G.KillOnSight_Sync     end
local function GetGUI()      return _G.KillOnSight_GUI      end
local function GetMinimap()  return _G.KillOnSight_Minimap  end
local function GetNotifier() return _G.KillOnSight_Notifier end
local function GetNearby()   return _G.KillOnSight_Nearby   end

local LocaleSanityCheck   -- forward (assigned at bottom)


local encounterTicker
local function StartEncounterTicker()
  if encounterTicker then return end
  if not C_Timer or not C_Timer.NewTicker then return end
  encounterTicker = C_Timer.NewTicker(5, function()
    local DB = GetDB()
    if not DB then return end
    local tick=GetTime()
    A:Prune(tick)
    for k,v in pairs(pendingBlows) do if tick-v.at>3 then pendingBlows[k]=nil end end
    for k,v in pairs(credited) do if tick-v>3 then credited[k]=nil end end
    D:Prune(tick)
  end)
end

function Core:ResetEncounters()
  pendingBlows,credited={},{}
  D:Reset(false)
end

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff00d0ff"..L.ADDON_PREFIX..":|r "..msg)
end

local VERSION_PREFIX = "KOS_VERSION"
local getAddonMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
local ADDON_VERSION = tostring((getAddonMetadata and getAddonMetadata(ADDON_NAME, "Version")) or "0")
local sentVersionThisGroup = false
local sentVersionToGuild = nil

local function VersionParts(version)
  if type(version) ~= "string" or not version:match("^%d+%.%d+%.?%d*$") then return nil end
  local parts = {}
  for part in version:gmatch("%d+") do
    parts[#parts + 1] = tonumber(part) or 0
  end
  return parts
end

local function IsNewerVersion(remoteVersion)
  local remoteParts = VersionParts(tostring(remoteVersion or ""))
  local localParts = VersionParts(ADDON_VERSION)
  if not remoteParts or not localParts then return false end
  for i = 1, math.max(#remoteParts, #localParts) do
    local remotePart, localPart = remoteParts[i] or 0, localParts[i] or 0
    if remotePart ~= localPart then return remotePart > localPart end
  end
  return false
end

local registerAddonMessagePrefix = (C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix) or RegisterAddonMessagePrefix
local sendAddonMessage = (C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage
if type(registerAddonMessagePrefix) == "function" then
  pcall(registerAddonMessagePrefix, VERSION_PREFIX)
end

local function AnnounceVersionToGuild()
  if U:IsDisabledInstance() or U:IsCombatBlocked() then return end
  local guildName = U:ReadPublic(GetGuildInfo,"player")
  if not guildName then
    sentVersionToGuild = nil
    return
  end
  if sentVersionToGuild == guildName or type(sendAddonMessage) ~= "function" then return end
  local ok,result=pcall(sendAddonMessage,VERSION_PREFIX,ADDON_VERSION,"GUILD")
  if ok and U:PublicValue(result)~=false then sentVersionToGuild=guildName end
end

local function AnnounceVersionToGroup()
  if U:IsDisabledInstance() or U:IsCombatBlocked() then return end
  local raid=U:ReadPublic(IsInRaid)
  local grouped = raid==true or U:ReadPublic(IsInGroup)==true
  if not grouped then
    sentVersionThisGroup = false
    return
  end
  if sentVersionThisGroup or type(sendAddonMessage) ~= "function" then return end
  local ok,result=pcall(sendAddonMessage,VERSION_PREFIX,ADDON_VERSION,raid==true and "RAID" or "PARTY")
  if ok and U:PublicValue(result)~=false then sentVersionThisGroup=true end
end

local function AnnounceVersion()
  AnnounceVersionToGuild()
  AnnounceVersionToGroup()
end

local function CheckPeerVersion(remoteVersion)
  remoteVersion = tostring(remoteVersion or "")
  if not IsNewerVersion(remoteVersion) then return end
  local db = _G.KillOnSight_DB
  local saved = db and db.realmDB
  if not saved then return end
  saved.newerVersionsSeen = saved.newerVersionsSeen or {}
  if saved.newerVersionsSeen[remoteVersion] then return end
  saved.newerVersionsSeen[remoteVersion] = true
  Print(string.format(L.MSG_NEWER_VERSION, remoteVersion))
  Print(string.format(L.MSG_CURRENT_VERSION, ADDON_VERSION))
  Print(L.MSG_UPDATE_HINT)
end

local function ShowAddonVersion()
  Print(string.format(L.MSG_VERSION, ADDON_VERSION))
end

local nearbyTicker

local function StartNearbyNameplateScan()
  if nearbyTicker then return end
  if not C_NamePlate or not C_NamePlate.GetNamePlates then return end
  nearbyTicker = C_Timer.NewTicker(2.5, function()
    local Detector = GetDetector()
    if not Detector then return end
    local Nearby = GetNearby()
    if Nearby and Nearby.IsShown and (not Nearby:IsShown()) then return end
    Detector:ScanPlates(C_NamePlate.GetNamePlates(false))
  end)
end

local function SplitFirst(s)
  if not s or s == "" then return nil, nil end
  local a, b = s:match("^(%S+)%s*(.-)%s*$")
  return a, b
end

local function Help()
  Print("/kos bounty | revenge | honor | alerts | profile | version | whatsnew | perf")
  Print(L.CMD_HELP)
  Print("Pruning policy (Stats): /kos statsprune on|off|maxdays N|maxentries N|now")
  Print("Tip: /kos statsprune   (with no args) prints current status")
  Print("Import from Spy: /kos importspy")
end

local function EnsureName(rest)
  local name = SplitFirst(rest or "")
  if not name or name == "" then
    local unit = "target"
    if UnitExists(unit) and UnitIsPlayer(unit) then
      name = I:UnitPlayerName(unit)
    end
  end
  return name
end

local function AddPlayer(rest)
  local DB = GetDB()
  local Notifier = GetNotifier()
  if not DB or not Notifier then return end

  local name = EnsureName(rest)
  if not name then return Help() end
  if DB:HasPlayer(name) then return end
  DB:AddPlayer(name, L.KOS, nil, UnitName("player"))
  Notifier:Chat(string.format(L.ADDED_PLAYER, L.KOS, name))
  local GUI = GetGUI()
  if GUI then GUI:RefreshAll() end
  local Nearby = GetNearby()
  if Nearby and Nearby.Refresh then Nearby:Refresh() end
end

local function RemovePlayer(rest)
  local DB = GetDB()
  local Notifier = GetNotifier()
  if not DB or not Notifier then return end

  local name = SplitFirst(rest or "")
  if not name then return Help() end
  if DB:RemovePlayer(name) then
    Notifier:Chat(string.format(L.REMOVED_PLAYER, name))
  else
    Notifier:Chat(string.format(L.NOT_FOUND, name))
  end
  local GUI = GetGUI()
  if GUI then GUI:RefreshAll() end
  local Nearby = GetNearby()
  if Nearby and Nearby.Refresh then Nearby:Refresh() end
end

local function AddGuild(rest)
  local DB = GetDB()
  local Notifier = GetNotifier()
  if not DB or not Notifier then return end

  local guild = (rest or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if guild == "" then return Help() end
  if DB:HasGuild(guild) then return end
  DB:AddGuild(guild, L.GUILD_KOS, nil, UnitName("player"))
  Notifier:Chat(string.format(L.ADDED_GUILD, L.GUILD_KOS, guild))
  local GUI = GetGUI()
  if GUI then GUI:RefreshAll() end
  local Nearby = GetNearby()
  if Nearby and Nearby.Refresh then Nearby:Refresh() end
end

local function RemoveGuild(rest)
  local DB = GetDB()
  local Notifier = GetNotifier()
  if not DB or not Notifier then return end

  local guild = (rest or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if guild == "" then return Help() end
  if DB:RemoveGuild(guild) then
    Notifier:Chat(string.format(L.REMOVED_GUILD, guild))
  else
    Notifier:Chat(string.format(L.NOT_FOUND, guild))
  end
  local GUI = GetGUI()
  if GUI then GUI:RefreshAll() end
  local Nearby = GetNearby()
  if Nearby and Nearby.Refresh then Nearby:Refresh() end
end

local function List()
  local DB = GetDB()
  if not DB then return end
  local d = DB:GetData()
  local function count(t)
    local n = 0
    for _ in pairs(t or {}) do n = n + 1 end
    return n
  end
  Print(string.format(L.UI_LIST_PLAYERS, tostring(count(d.players))))
  Print(string.format(L.UI_LIST_GUILDS, tostring(count(d.guilds))))
  Print("Enemy stats: " .. tostring(count(d.statsPlayers)))
end

SLASH_KILLONSIGHT1 = "/kos"
SlashCmdList["KILLONSIGHT"] = function(msg)
  local cmd, rest = SplitFirst(msg or "")
  cmd = (cmd or ""):lower()

  if cmd == "bounty" or cmd == "bounties" then
    local B=_G.KillOnSight_Bounty
    if B then
      if rest=="test" then B:SelfTest()
      elseif rest=="sync" then B:ManualSync()
      elseif rest=="status" then B:Print(T("%s; roster ready: %s; queued: %d; registered: %s; send error: %s"):format(tostring(B.scope),tostring(not not B:Ready()),#B.queue,tostring(B.registered),tostring(B.lastSendError or "none")))
      else B:Open() end
    end
    return
  end
  if cmd == "whatsnew" then return ShowWhatsNewOnce(true) end
  if cmd == "perf" then local B=_G.KillOnSight_Bounty; if B then B:PerformanceCommand(rest) end; return end
  if cmd == "version" or cmd == "ver" then return ShowAddonVersion() end
  if cmd=="profile" then return Print(GetDB():ProfileCommand(rest)) end
  if cmd=="alerts" then return GetGUI():OpenAlerts() end
  if cmd=="revenge" then return GetGUI():OpenBounty(nil,true) end
  if cmd=="honor" then return GetGUI():OpenHonor() end
  if cmd == "" or cmd == "show" then
    local GUI = GetGUI()
    if GUI then GUI:Toggle() end
    return
  end

  if cmd == "help"                    then return Help()            end
  if cmd == "add"                     then return AddPlayer(rest)   end
  if cmd == "remove" or cmd == "del"  then return RemovePlayer(rest) end
  if cmd == "addguild"                then return AddGuild(rest)    end
  if cmd == "removeguild"             then return RemoveGuild(rest) end
  if cmd == "list" or cmd == "stats"  then return List()            end

  if cmd == "importspy" then
    local imp = _G.KillOnSight_SpyImport
    if imp and imp.Run then
      imp:Run()
    else
      Print("Spy import is unavailable (module not loaded).")
    end
    return
  end

  if cmd == "localesanity" then
    LocaleSanityCheck()
    return
  end

  if cmd == "statsprune" then
    local DB = GetDB()
    if not DB then return end
    local prof = DB.GetProfile and DB:GetProfile() or {}
    local sub, arg = SplitFirst((rest or ""):lower())
    sub = sub or ""

    if sub == "" then
      Print((prof.statsPruneEnabled and "Stats prune: ON" or "Stats prune: OFF") ..
        " |cffbbbbbb(maxDays=" .. tostring(prof.statsPruneMaxDays or "-") ..
        ", maxEntries=" .. tostring(prof.statsPruneMaxEntries or "-") .. ")|r")
      return
    end
    if sub == "on"         then prof.statsPruneEnabled  = true;              Print("Stats prune enabled.");                         return end
    if sub == "off"        then prof.statsPruneEnabled  = false;             Print("Stats prune disabled.");                        return end
    if sub == "maxdays"    and tonumber(arg) then prof.statsPruneMaxDays    = tonumber(arg); Print("Stats prune maxDays set to "    ..arg); return end
    if sub == "maxentries" and tonumber(arg) then prof.statsPruneMaxEntries = tonumber(arg); Print("Stats prune maxEntries set to " ..arg); return end
    if sub == "now" then
      local removed = DB.PruneStatsPlayers and DB:PruneStatsPlayers() or 0
      Print("Stats prune removed " .. tostring(removed) .. " entries.")
      return
    end
    Print("Usage: /kos statsprune on|off|maxdays N|maxentries N|now")
    return
  end

  if cmd == "sync" then
    local Sync = GetSync()
    if Sync then
      Sync:Hello()
      return Sync:RequestDiff()
    end
    return
  end

  Help()
end

local function hostile(flags)
  return flags and band and band(flags,COMBATLOG_OBJECT_TYPE_PLAYER)~=0
    and band(flags,COMBATLOG_OBJECT_REACTION_HOSTILE)~=0
end

local STEALTH_SPELL_IDS = {
  [1785]=true,[1786]=true,[1787]=true,[6783]=true,[9913]=true,[1857]=true,[26889]=true,[58984]=true,
  [1784]   = true, -- Rogue: Stealth
  [5215]   = true, -- Druid: Prowl
  [1856]   = true, -- Rogue: Vanish (often logged as aura)
  [102547] = true, -- Druid: Prowl (some combat log variants)
  [11327]  = true, -- Rogue: Vanish (legacy/rank variant)
  [20580]  = true, -- Night Elf: Shadowmeld
}

local STEALTH_SPELL_NAMES = {
  ["Stealth"]    = true,
  ["Prowl"]      = true,
  ["Vanish"]     = true,
  ["Shadowmeld"] = true,
}

local function IsStealthAura(spellId, spellName)
  if spellId   and STEALTH_SPELL_IDS[spellId]     then return true end
  if spellName and STEALTH_SPELL_NAMES[spellName] then return true end
  return false
end

local function Outcome(victim,enemy,name,win,now)
  if not victim or not enemy or (credited[victim] and now-credited[victim]<2) then return end
  local full=D:Resolve(enemy,name,win,now)
  if not full then return end
  credited[victim]=now; pendingBlows[victim]=nil
  if U:IsDisabledInstance() then return end
  if win then B:OnConfirmedKill(full,enemy); B:CheckRevenge(full,enemy)
  else B:RememberDeath(full,enemy) end
end

local attacks={}
for _,kind in ipairs({"SWING_DAMAGE","RANGE_DAMAGE","SPELL_DAMAGE","SPELL_PERIODIC_DAMAGE",
  "DAMAGE_SHIELD","DAMAGE_SPLIT","SWING_MISSED","RANGE_MISSED","SPELL_MISSED",
  "SPELL_PERIODIC_MISSED","DAMAGE_SHIELD_MISSED","SPELL_AURA_APPLIED","SPELL_AURA_REFRESH",
  "SPELL_AURA_APPLIED_DOSE"}) do attacks[kind]=true end

local function HandleCombatLog()
  if not CombatLogGetCurrentEventInfo then return end

  local timestamp, subevent, hideCaster,
    srcGUID, srcName, srcFlags, srcRaidFlags,
    dstGUID, dstName, dstFlags, dstRaidFlags,
    spellId, spellName, school, amount, excess = CombatLogGetCurrentEventInfo()

  local now=GetTime()
  local playerGUID=UnitGUID("player")
  if not playerGUID or not subevent then return end
  local hostileSrc=hostile(srcFlags)
  local hostileDst=hostile(dstFlags)
  if dstGUID==playerGUID and subevent:find("SPELL_AURA_",1,true)==1 and (hostileSrc or subevent~="SPELL_AURA_APPLIED") then
    A:Control(subevent,spellId)
  end
  if subevent=="UNIT_DIED" then
    local hit=pendingBlows[dstGUID]
    if hit and now-hit.at<=3 then Outcome(dstGUID,hit.enemy,hit.name,hit.win,now) end
    if dstGUID then pendingBlows[dstGUID]=nil end
    return
  end
  if dstGUID and pendingBlows[dstGUID] and (subevent:find("_DAMAGE",1,true) or subevent=="PARTY_KILL") then pendingBlows[dstGUID]=nil end
  if not hostileSrc and not hostileDst then return end
  local mine=srcGUID and (srcGUID==playerGUID or (hostileDst and not hostileSrc and srcGUID==UnitGUID("pet")))
  if subevent=="PARTY_KILL" then
    if mine and hostileDst then Outcome(dstGUID,dstGUID,dstName,true,now)
    elseif dstGUID==playerGUID and hostileSrc then Outcome(dstGUID,srcGUID,srcName,false,now) end
    return
  end
  if dstGUID and ((mine and hostileDst) or (hostileSrc and dstGUID==playerGUID)) then
    local over
    if subevent=="SWING_DAMAGE" then over=spellName
    elseif subevent=="SPELL_DAMAGE" or subevent=="SPELL_PERIODIC_DAMAGE" or subevent=="RANGE_DAMAGE" or subevent=="DAMAGE_SHIELD" or subevent=="DAMAGE_SPLIT" then over=excess end
    if type(over)=="number" and over>=0 and srcGUID and ((mine and dstName) or (not mine and srcName)) then
      pendingBlows[dstGUID]={enemy=mine and dstGUID or srcGUID,name=mine and dstName or srcName,win=mine,at=now}
    end
  end

  if hostileSrc then
    local stealth
    if (subevent=="SPELL_AURA_APPLIED" or subevent=="SPELL_AURA_REFRESH" or subevent=="SPELL_CAST_SUCCESS")
       and IsStealthAura(spellId,spellName) then stealth=spellName or L.HIDDEN end
    D:Combat(srcGUID,srcName,now,dstGUID==playerGUID and attacks[subevent],stealth)
  end
  if hostileDst and dstGUID~=srcGUID then D:Combat(dstGUID,dstName,now) end
end

Core:SetScript("OnEvent", function(self, event, ...)
  if event=="COMBAT_LOG_EVENT_UNFILTERED" then if KillOnSight_DB.realmDB then HandleCombatLog() end; return end
  local Detector = GetDetector()
  local Sync     = GetSync()
  local GUI      = GetGUI()
  local Minimap  = GetMinimap()


  if event == "ADDON_LOADED" then
    local addon = ...
    if addon ~= ADDON_NAME then return end
    local DB = GetDB()
    if DB then DB:Init() end
    -- Periodic stats pruning (optional; controlled by profile.statsPruneEnabled)
    if DB and DB.PruneStatsPlayers and C_Timer and C_Timer.NewTicker then
      if not Core._statsPruneTicker then
        Core._statsPruneTicker = C_Timer.NewTicker(1800, function()
          local db = GetDB()
          if db and db.PruneStatsPlayers then db:PruneStatsPlayers() end
        end)
      end
    end
    if Sync then Sync:Init() end
    if Minimap and Minimap.Create then Minimap:Create() end
    local Nearby = GetNearby()
    if Nearby and Nearby.Init then Nearby:Init() end
    StartNearbyNameplateScan()
    StartEncounterTicker()

    Print(L.MSG_LOADED)
    CheckEnemyNameplatesNotice()
    if C_Timer and C_Timer.After and KillOnSightDB and KillOnSightDB.localeSanity == true then
      C_Timer.After(10, LocaleSanityCheck)
    end
    return
  end

  if event=="PLAYER_LOGOUT" then D:Reset(true);return end
  if event=="PLAYER_LOGIN" then B:Start(); AnnounceVersion(); return end
  if event=="UNIT_TARGET" then
    local u=...
    if u and (u=="target" or u=="mouseover" or u:match("^nameplate")) then A:CheckTarget(u) end
    return
  end
  if event=="GROUP_ROSTER_UPDATE" then AnnounceVersionToGroup(); return end
  if event=="GUILD_ROSTER_UPDATE" or event=="PLAYER_GUILD_UPDATE" then
    if B.started then B:ScheduleRosterRefresh(); AnnounceVersionToGuild() end
    return
  end
  if event=="PLAYER_REGEN_ENABLED" then
    A:Prepare()
    if B.started then
      if B.rosterRefreshDeferred or not B:Ready() then B:ScheduleRosterRefresh() end
      B:Pump(); B:ScheduleIncoming(); B:ResumePortrait()
    end
    AnnounceVersion(); return
  end
  if event == "CHAT_MSG_ADDON" then
    local prefix,msg,channel,sender=...
    if prefix==B.prefix then B:Receive(prefix,msg,channel,sender); return end
    if prefix==VERSION_PREFIX then
      if type(msg)=="string" and #msg<=24 and msg:match("^%d+%.%d+%.%d+$") then CheckPeerVersion(msg) end
      return
    end
    if Sync then Sync:OnMessage(...) end
    return
  end

  if event == "PLAYER_ENTERING_WORLD" then
    D:Reset(true); A:Reset(); pendingBlows,credited={},{}
    if B.started then B:ScheduleRosterRefresh() end
    AnnounceVersion()
    if not U:IsCombatBlocked() and not U:IsDisabledInstance() then ShowWhatsNewOnce() end
    if Detector then Detector:CheckUnit("target") end
    if GUI then GUI:RefreshAll() end
    if Sync then Sync:Hello() end
    return
  end

  if event == "PLAYER_TARGET_CHANGED" then
    if Detector then Detector:CheckUnit("target",true) end
    return
  end

  if event == "UPDATE_MOUSEOVER_UNIT" then
    if Detector then Detector:CheckUnit("mouseover") end
    return
  end

  if event == "NAME_PLATE_UNIT_ADDED" then
    local unit = ...
    if Detector then Detector:CheckUnit(unit,true) end
    return
  end

  if event == "NAME_PLATE_UNIT_REMOVED" then
    local unit = ...
    if KillOnSight_Nearby and KillOnSight_Nearby.OnNameplateRemoved then
      KillOnSight_Nearby:OnNameplateRemoved(unit)
    end
    return
  end

  if event=="UNIT_NAME_UPDATE" or event=="UNIT_FACTION" then
    local unit = ...
    if unit and (unit == "target" or unit == "mouseover" or unit:match("^nameplate")) then
      if Detector then Detector:CheckUnit(unit,true) end
    end
    return
  end

end)

for _,event in ipairs({"PLAYER_LOGIN","PLAYER_GUILD_UPDATE","GUILD_ROSTER_UPDATE","GROUP_ROSTER_UPDATE","PLAYER_REGEN_ENABLED","UNIT_TARGET"}) do Core:RegisterEvent(event) end
Core:RegisterEvent("PLAYER_LOGOUT")
Core:RegisterEvent("ADDON_LOADED")
Core:RegisterEvent("CHAT_MSG_ADDON")
Core:RegisterEvent("PLAYER_ENTERING_WORLD")
Core:RegisterEvent("PLAYER_TARGET_CHANGED")
Core:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
Core:RegisterEvent("NAME_PLATE_UNIT_ADDED")
Core:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
Core:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
-- Combat log handles casts and control events without rediscovering
-- the same visible units on every spellcast start, stop and aura update.
Core:RegisterEvent("UNIT_NAME_UPDATE")
Core:RegisterEvent("UNIT_FACTION")

-- Export for other modules.
_G.KillOnSight_Core = Core


-- Locale sanity checker: warns about keys defined in locales but never read by the UI/code.
LocaleSanityCheck = function()
  if not KillOnSight_L_data or not KillOnSight_L_used then return end

  -- Disable by setting KillOnSightDB.localeSanity = false
  if KillOnSightDB and KillOnSightDB.localeSanity == false then return end

  local unused = {}
  for k in pairs(KillOnSight_L_data) do
    if k ~= "__kos_proxy" and not KillOnSight_L_used[k] then
      unused[#unused+1] = k
    end
  end

  if #unused > 0 then
    table.sort(unused)
    local prefix = (KillOnSight_L and KillOnSight_L.ADDON_PREFIX) or "KILLONSIGHT"
    DEFAULT_CHAT_FRAME:AddMessage("|cff00d0ff"..prefix..":|r Locale sanity: "..#unused.." key(s) defined but unused. Set KillOnSightDB.localeSanity=false to silence.")
    DEFAULT_CHAT_FRAME:AddMessage("|cff00d0ff"..prefix..":|r "..table.concat(unused, ", "))
  end
end
