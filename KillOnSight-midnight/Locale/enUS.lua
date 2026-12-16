-- Locale/enUS.lua
local ADDON_NAME = ...
KillOnSight_L_data = KillOnSight_L_data or {}
KillOnSight_L = KillOnSight_L or {}

if not KillOnSight_L.__kos_proxy then
  KillOnSight_L.__kos_proxy = true
  setmetatable(KillOnSight_L, {
    __index = function(_, k)
      local v = KillOnSight_L_data[k]
      if v == nil then
        return k -- fallback so missing keys are obvious
      end
      return v
    end,
  })
end

local L = KillOnSight_L_data

-- Default (enUS) strings. Other locale files override these keys.

L.ACTIVITY = "%s nearby: %s (%s)%s"
L.ADDED_GUILD = "Added guild to %s: %s"
L.ADDED_PLAYER = "Added player to %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "Commands: /kos help | show | add [name] | remove <name> | addguild <guild> | removeguild <guild> | list | statsprune"
L.CMD_VERSION = '/kos version - Show the installed addon version.'
L.GUILD_KOS = "Guild-KoS"
L.HIDDEN = "Hidden"
L.KOS = "KoS"
L.NOT_FOUND = "Not found: %s"
L.REMOVED_GUILD = "Removed guild: %s"
L.REMOVED_PLAYER = "Removed player: %s"
L.SEEN = "%s spotted nearby: %s%s"
L.SEEN_GUILD = "%s guild spotted nearby: %s (%s)%s"
L.SEEN_HIDDEN = "Hidden detected: %s"
L.UI_ADD = "Add"
L.UI_ADD_GUILD = "Add Guild"
L.UI_ADD_KOS = "Add KoS"
L.UI_ALERT_NEW = "Alert on new nearby enemy"
L.UI_ATTACKED_AT = "Attacked"
L.UI_CLEAR = "Clear"
L.UI_CLOSE = "Close"
L.UI_WHATS_NEW_TITLE = "What's New in KillOnSight %s"
L.UI_SHARE = "Share"
L.UI_SHARE_DIALOG_TITLE = "Share selected entry"
L.UI_SHARE_COPY_HINT = "Press Ctrl+C to copy this message, then paste it into chat and press Enter."
L.UI_SHARE_IMPORT = "Import"
L.UI_SHARE_CANCEL = "Cancel"
L.UI_SHARE_IMPORT_KOS_TITLE = "Import KoS target?"
L.UI_SHARE_IMPORT_GUILD_TITLE = "Import Guild KoS?"
L.UI_SHARE_IMPORT_HONOR_TITLE = "Import Honor entry?"
L.UI_SHARE_REVIEW_KOS = "Review this name. Import adds it to your KoS list."
L.UI_SHARE_REVIEW_GUILD = "Review this guild. Import adds it to your Guild KoS list."
L.UI_SHARE_REVIEW_HONOR = "Review this name. Import adds it to your Honor list."
L.UI_SHARE_SELECT_ONE = "Select one entry to share."
L.UI_SHARE_IMPORTED = "%d new entries imported."
L.UI_SHARE_TARGET_LABEL = "KoS Target Share"
L.UI_SHARE_GUILD_LABEL = "KoS Guild Share"
L.UI_SHARE_HONOR_LABEL = "Honor Share"
L.UI_FLASH = "Flash"
L.UI_GUILD = "Guild"
L.UI_FACTION = "Faction"
L.UI_INSTANCES = "Notify in instances"
L.UI_ALERTS = "KoS / Guild"
L.UI_TARGETED_ALERTS_HEADING = "Target Alerts"
L.UI_NEARBY_HEADING = "Nearby"
L.UI_LAST_SEEN = "Last seen"
L.UI_CLASS = "Class"
L.UI_NAME = "Name"
L.UI_NEARBY_ALPHA = "Nearby transparency"
L.UI_NEARBY_AUTOHIDE = "Auto-hide when empty"
L.UI_NEARBY_LAST_NAMES = "Show last names in Nearby"
L.UI_DISABLE_GOBLIN_TOWNS = "Disable alerts in Booty Bay / Gadgetzan"
L.SUBZONE_BOOTY_BAY = "Booty Bay"
L.SUBZONE_GADGETZAN = "Gadgetzan"
L.UI_NEARBY_FADE = "Fade in/out"
L.UI_NEARBY_FRAME = "Nearby window"
L.UI_NEARBY_LOCK = "Lock nearby window"
L.UI_NEARBY_MINIMAL = "Ultra-minimal nearby window"
L.UI_NEARBY_ROWFADE = "Per-row fade timers"
L.UI_NEARBY_ROWICONS = "Row icons (class/skull)"
L.UI_NEARBY_SCALE = "Nearby window scale"
L.UI_NEARBY_BACKGROUND = "Nearby Background"
L.UI_NEARBY_NAME_FONT = "Nearby name font"
L.UI_NEARBY_NAME_SIZE = "Nearby name size"
L.UI_NEARBY_MAX_ROWS = "Nearby max rows"
L.UI_OPTIONS = "Options"

L.UI_OPTIONS_TITLE = "Options"
L.UI_REMOVE = "Remove"
L.UI_SOUND = "Sound"
L.UI_ALERT_VOLUME = "Alert Volume"
L.UI_STEALTH = "Stealth Detection"
L.UI_STEALTH_ADD_NEARBY = "Add hidden to Nearby list"
L.UI_STEALTH_BANNER = "Show center warning banner"
L.UI_STEALTH_CHAT = "Chat notification"
L.UI_STEALTH_ENABLE = "Enable stealth detection"
L.UI_STEALTH_FADE = "Banner fade (seconds)"
L.UI_STEALTH_HOLD = "Banner hold (seconds)"
L.UI_STEALTH_SOUND = "Play stealth sound"
L.UI_TAB_ATTACKERS = "Attackers"
L.UI_TAB_GUILDS = "Guilds"
L.UI_TAB_PLAYERS = "Players"
L.UI_TAB_STATS = "Stats"
L.UI_THROTTLE = "Throttle (sec)"
L.UI_TITLE = "Kill on Sight"
L.UI_TYPE = "Type"
L.UI_ZONE = "Zone"
L.UI_REMOVE_KOS = "Remove KoS"
L.UI_CLEAR_NEARBY = "Clear Nearby List"
L.UI_NEARBY_COUNT = "Nearby: %d"
L.UI_ADD_KOS_TARGET = "Add KoS (target)"
L.ERR_NO_PLAYER_TARGET = "No player targeted."
L.UI_BANNER_TIMING = "Banner Timing"
L.UI_BANNER_HOLD_HELP = "How long the warning stays fully visible before fading."
L.UI_BANNER_FADE_HELP = "How long the warning takes to fade out smoothly."
L.UI_LIST_PLAYERS = "Players: %s"
L.UI_LIST_GUILDS = "Guilds: %s"

L.MSG_LOADED = "Loaded. Type /kos show"
L.MSG_NEWER_VERSION = 'A newer KillOnSight version was detected: %s'
L.MSG_CURRENT_VERSION = 'Your version: %s'
L.MSG_UPDATE_HINT = 'Please update via your usual addon download source.'
L.MSG_VERSION = 'KillOnSight version: %s'

L.UI_NEARBY_HEADER = "Name / Level / Time"



L.STEALTH_DETECTED_TITLE = "Stealth player detected!"

L.UI_STATS_TITLE = "Enemy Statistics"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "Guild"
L.UI_STATS_KOS_ONLY = "KoS only"
L.UI_STATS_PVP_ONLY = "PvP only"
L.UI_STATS_RESET = "Reset"
L.UI_STATS_RESET_CONFIRM = "Reset enemy statistics? This cannot be undone."
L.UI_STATS_FIRSTSEEN = "First seen"

L.UI_STATS_SORT_LASTSEEN = "Last Seen"
L.UI_STATS_SORT_NAME = "Name"
L.UI_STATS_SORT_SEEN = "Seen"
L.UI_STATS_SORT_WINS = "Wins"
L.UI_STATS_SORT_LOSES = "Losses"

L.UI_STATS_SEEN = "Seen"
L.UI_STATS_WINS = "Win"
L.UI_STATS_LOSES = "Loss"

L.TT_MINIMAP_TITLE = "Kill on Sight"

L.TT_MINIMAP_LEFTCLICK = "Left-click: Open/Close"

L.TT_MINIMAP_RIGHTCLICK = "Right-click: Menu"

L.TT_ON_KOS = "On KoS list"

L.TT_GUILD_KOS = "Guild-KoS"

L.TT_LEVEL_FMT = "Level %s"

L.UI_NEARBY_SOUND = "Nearby list sound"


-- Added in 3.0.x
L.UI_ATTACKERS_TITLE = "Attackers"

-- Notes / Spy import
L.UI_NOTE = L.UI_NOTE or "Note"
L.UI_NOTE_EDIT = L.UI_NOTE_EDIT or "Edit Note"
L.UI_NOTE_SAVE = L.UI_NOTE_SAVE or "Save"
L.UI_NOTE_CLEAR = L.UI_NOTE_CLEAR or "Clear"
L.UI_NOTE_CANCEL = L.UI_NOTE_CANCEL or "Cancel"
L.UI_NOTE_EMPTY = L.UI_NOTE_EMPTY or "(No note)"
L.UI_IMPORTSPY_NONE = L.UI_IMPORTSPY_NONE or "Spy import complete - no new KoS entries found."
L.UI_IMPORTSPY_RESULT = L.UI_IMPORTSPY_RESULT or "Spy import complete: %d added, %d already existed."
L.UI_NOTES = "Notes"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "Nearby is limited because Enemy Nameplates are OFF. Enable Enemy Nameplates (Interface > Names) for full detection. You can toggle them with the V key."
L.NEARBY_DISABLED_INSTANCE = "Standard Nearby is disabled in battlegrounds and arenas. Nearby Lite is available in battlegrounds."
L.TT_SPEC_LOADING = "Inspecting..."

-- Profiles (options presets)
L.UI_PROFILES = L.UI_PROFILES or "Profiles"
L.UI_PROFILE_NEW = L.UI_PROFILE_NEW or "New"
L.UI_PROFILE_COPY = L.UI_PROFILE_COPY or "Copy"
L.UI_PROFILE_RESET = L.UI_PROFILE_RESET or "Reset"
L.UI_PROFILE_DELETE = L.UI_PROFILE_DELETE or "Delete"

-- Profiles UI
L.UI_PROFILE_EDIT = "Edit"
L.UI_PROFILE_RENAME = "Rename profile:"
L.UI_PROFILE_ERR_EMPTY = "Name can't be empty."
L.UI_PROFILE_ERR_EXISTS = "A profile with that name already exists."
L.UI_PROFILE_ERR_INVALID = "That name can't be used."

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "Enter a name for the new profile:"

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "Announce"
L.UI_ANNOUNCE_SAY = "Say"
L.UI_ANNOUNCE_PARTY = "Party"
L.UI_ANNOUNCE_RAID = "Raid"
L.UI_ANNOUNCE_GUILD = "Guild"
L.UI_ANNOUNCE_LOCAL = "LocalDefense"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "Honor"
L.UI_ADD_HONOR = "Add to Honor List"
L.UI_REMOVE_HONOR = "Remove from Honor List"
L.UI_ADD_GUILD_KOS = "Add Guild to KoS"
L.UI_HONOURED = "Honoured"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "Enemy targeting you"
L.UI_TARGETED_WARNING = "ENEMY TARGETING YOU: %s"

L.UI_REMOVE_GUILD_KOS = "Remove Guild from KoS"

-- Enemy-targeting sound selector (English fallback where translation is pending).
L.UI_TARGET_SOUND_SELECT = L.UI_TARGET_SOUND_SELECT or 'Targeting sound'
L.UI_TARGET_SOUND_PREVIEW = L.UI_TARGET_SOUND_PREVIEW or 'Preview'
L.UI_TARGET_SOUND_HIGH_THREAT = L.UI_TARGET_SOUND_HIGH_THREAT or 'High Threat (Default)'
L.UI_TARGET_SOUND_NEARBY = L.UI_TARGET_SOUND_NEARBY or 'Nearby Detection'
L.UI_TARGET_SOUND_RADAR = L.UI_TARGET_SOUND_RADAR or 'Radar Sweep'
L.UI_TARGET_SOUND_SIREN = L.UI_TARGET_SOUND_SIREN or 'Warning Siren'
L.UI_TARGET_SOUND_PULSE = L.UI_TARGET_SOUND_PULSE or 'Double Pulse'
L.UI_TARGET_SOUND_CHIME = L.UI_TARGET_SOUND_CHIME or 'Alert Chime'

-- Battleground Nearby Lite
L.BG_TITLE = "BG Nearby"
L.BG_EMPTY = "No identified enemies"
L.BG_MATCH = "%s — tracked enemy: %s"
L.BG_ACTIVE = "Battleground Nearby Lite active."
L.BG_LEFT = "Left battleground. %d enemy identifications, %d tracked alerts."
L.BG_OFF = "Disabled until /kosbg on or reload."
L.BG_ON = "Enabled."
L.BG_COMMANDS = "Commands: report, on, off, target, debug on/off."

-- Legacy command messages
L.PRUNE_LABEL = "Stats pruning"
L.PRUNE_ON = "Enabled"
L.PRUNE_OFF = "Disabled"
L.PRUNE_REMOVED = "Removed entries: %d"
L.SPY_IMPORT_LABEL = "Import from Spy"
L.SPY_IMPORT_UNAVAILABLE = "Spy import unavailable."
L.SPY_IMPORT_TIP = "You can disable Spy after importing if you only need KillOnSight."
L.CMD_USAGE_LABEL = "Usage"
