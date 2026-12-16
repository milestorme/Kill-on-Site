-- Locale/daDK.lua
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

if not (GetLocale() == "daDK") then return end

L.ACTIVITY = "%s i nærheden: %s (%s)%s"
L.ADDED_GUILD = "Guild tilføjet til %s: %s"
L.ADDED_PLAYER = "Spiller tilføjet til %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "Kommandoer: /kos help | show | add [navn] | remove <navn> | addguild <guild> | removeguild <guild> | list | statsprune"
L.CMD_VERSION = '/kos version - Vis den installerede addonversion.'
L.HIDDEN = "Skjult"
L.KOS = "KoS"
L.NOT_FOUND = "Ikke fundet: %s"
L.REMOVED_GUILD = "Guild fjernet: %s"
L.REMOVED_PLAYER = "Spiller fjernet: %s"
L.SEEN = "%s set i nærheden: %s%s"
L.SEEN_GUILD = "%s's guild set i nærheden: %s (%s)%s"
L.SEEN_HIDDEN = "Skjult registreret: %s"
L.UI_ADD_GUILD = "Tilføj guild"
L.UI_ADD_KOS = "Tilføj KoS"
L.UI_ATTACKED_AT = "Angrebet"
L.UI_CLEAR = "Ryd"
L.UI_CLOSE = "Luk"
L.UI_WHATS_NEW_TITLE = "Nyt i KillOnSight %s"
L.UI_SHARE = "Del"
L.UI_SHARE_DIALOG_TITLE = "Del valgt post"
L.UI_SHARE_COPY_HINT = "Tryk Ctrl+C for at kopiere beskeden, indsæt den i chatten, og tryk Enter."
L.UI_SHARE_IMPORT = "Importér"
L.UI_SHARE_CANCEL = "Annuller"
L.UI_SHARE_IMPORT_KOS_TITLE = "Importér KoS-mål?"
L.UI_SHARE_IMPORT_GUILD_TITLE = "Importér Guild KoS?"
L.UI_SHARE_IMPORT_HONOR_TITLE = "Importér Honor-post?"
L.UI_SHARE_REVIEW_KOS = "Gennemse dette navn. Import føjer det til din KoS-liste."
L.UI_SHARE_REVIEW_GUILD = "Gennemse denne guild. Import føjer den til din Guild KoS-liste."
L.UI_SHARE_REVIEW_HONOR = "Gennemse dette navn. Import føjer det til din Honor-liste."
L.UI_SHARE_SELECT_ONE = "Vælg én post, der skal deles."
L.UI_SHARE_IMPORTED = "%d nye poster importeret."
L.UI_SHARE_TARGET_LABEL = "Del KoS-mål"
L.UI_SHARE_GUILD_LABEL = "Del KoS-guild"
L.UI_SHARE_HONOR_LABEL = "Del Honor"
L.UI_FLASH = "Blink"
L.UI_FACTION = "Fraktion"
L.UI_INSTANCES = "Notificér i instances"
L.UI_LAST_SEEN = "Sidst set"
L.UI_CLASS = "Klasse"
L.UI_NAME = "Navn"
L.UI_NEARBY_ALPHA = "Nær-gennemsigtighed"
L.UI_NEARBY_AUTOHIDE = "Skjul automatisk når tom"
L.UI_DISABLE_GOBLIN_TOWNS = "Deaktiver advarsler i Booty Bay / Gadgetzan"
L.SUBZONE_BOOTY_BAY = "Booty Bay"
L.SUBZONE_GADGETZAN = "Gadgetzan"
L.UI_NEARBY_FADE = "Fade ind/ud"
L.UI_NEARBY_FRAME = "Nær-vindue"
L.UI_NEARBY_LOCK = "Lås nær-vindue"
L.UI_NEARBY_MINIMAL = "Ultra-minimalt nær-vindue"
L.UI_NEARBY_ROWFADE = "Fade-timere pr. række"
L.UI_NEARBY_ROWICONS = "Rækkeikoner (klasse/kranie)"
L.UI_NEARBY_SCALE = "Skala for nær-vindue"
L.UI_NEARBY_BACKGROUND = "Baggrund (i nærheden)"
L.UI_NEARBY_NAME_FONT = "Skrifttype for navne i nærheden"
L.UI_NEARBY_NAME_SIZE = "Skriftstørrelse for navne i nærheden"
L.UI_NEARBY_MAX_ROWS = "Maks. rækker i nærheden"

L.UI_OPTIONS_TITLE = "Indstillinger"
L.UI_SOUND = "Lyd"
L.UI_ALERT_VOLUME = "Advarselslydstyrke"
L.UI_STEALTH = "Stealth-detektion"
L.UI_STEALTH_ADD_NEARBY = "Tilføj skjulte til Nær-liste"
L.UI_STEALTH_BANNER = "Vis central advarsel"
L.UI_STEALTH_ENABLE = "Aktivér stealth-detektion"
L.UI_STEALTH_FADE = "Advarsel fade (sek)"
L.UI_STEALTH_HOLD = "Advarsel varighed (sek)"
L.UI_STEALTH_SOUND = "Afspil stealth-lyd"
L.UI_TAB_ATTACKERS = "Angribere"
L.UI_TAB_PLAYERS = "Spillere"
L.UI_TAB_STATS = "Statistik"
L.UI_THROTTLE = "Begrænsning (s)"
L.UI_TITLE = "Kill on Sight"
L.UI_REMOVE_KOS = "Fjern KoS"
L.UI_CLEAR_NEARBY = "Ryd nærliste"
L.UI_NEARBY_COUNT = "I nærheden: %d"
L.UI_ADD_KOS_TARGET = "Tilføj KoS (mål)"
L.ERR_NO_PLAYER_TARGET = "Ingen spiller er målrettet."
L.UI_BANNER_TIMING = "Banner-timing"
L.UI_BANNER_HOLD_HELP = "Hvor længe advarslen forbliver fuldt synlig før den toner ud."
L.UI_BANNER_FADE_HELP = "Hvor længe advarslen toner blødt ud."
L.UI_LIST_PLAYERS = "Spillere: %s"


L.MSG_LOADED = "Indlæst. Skriv /kos show"
L.MSG_NEWER_VERSION = 'En nyere KillOnSight-version blev fundet: %s'
L.MSG_CURRENT_VERSION = 'Din version: %s'
L.MSG_UPDATE_HINT = 'Opdater via din sædvanlige addon-downloadkilde.'
L.MSG_VERSION = 'KillOnSight-version: %s'
L.UI_NEARBY_HEADER = "Navn / Level / Tid"



L.STEALTH_DETECTED_TITLE = "Skjult spiller opdaget!"

L.UI_STATS_TITLE = "Fjendestatistik"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "Gilde"
L.UI_STATS_KOS_ONLY = "Kun KoS"
L.UI_STATS_PVP_ONLY = "Kun PvP"
L.UI_STATS_RESET = "Nulstil"
L.UI_STATS_SEEN = "Set"
L.UI_STATS_WINS = "Sejr"
L.UI_STATS_LOSES = "Nederlag"
L.UI_STATS_RESET_CONFIRM = "Nulstil fjendestatistik?"
L.UI_STATS_FIRSTSEEN = "Først set"
L.UI_STATS_SORT_LASTSEEN = "Sidst set"
L.UI_STATS_SORT_NAME = "Navn"
L.UI_STATS_SORT_SEEN = "Set"
L.UI_STATS_SORT_WINS = "Sejre"
L.UI_STATS_SORT_LOSES = "Nederlag"










-- Added/updated for new 3.0.x UI & features
L.UI_ADD = "Tilføj"
L.UI_REMOVE = "Fjern"
L.UI_OPTIONS = "Indstillinger"
L.UI_GUILD = "Gilde"
L.UI_TYPE = "Type"
L.UI_ZONE = "Zone"
L.UI_TAB_GUILDS = "Gilder"
L.UI_LIST_GUILDS = "Gilder: %s"
L.GUILD_KOS = "Gilde-KoS"
L.UI_ALERT_NEW = "Advar ved ny fjende i nærheden"
L.UI_STEALTH_CHAT = "Chat-besked"
L.UI_NEARBY_SOUND = "Lyd for nærhedsliste"
L.UI_ALERTS = "KoS / Gilde"
L.UI_TARGETED_ALERTS_HEADING = "Målrettelsesalarmer"
L.UI_NEARBY_HEADING = "I nærheden"
L.TT_MINIMAP_TITLE = "Kill on Sight"
L.TT_MINIMAP_LEFTCLICK = "Venstreklik: Åbn/Luk"
L.TT_MINIMAP_RIGHTCLICK = "Højreklik: Menu"
L.TT_ON_KOS = "På KoS-listen"
L.TT_GUILD_KOS = "Gilde-KoS"
L.TT_LEVEL_FMT = "Niveau %s"
L.UI_ATTACKERS_TITLE = "Angribere"

-- Notes / Spy import
L.UI_NOTE = "Note"
L.UI_NOTE_EDIT = "Rediger note"
L.UI_NOTE_SAVE = "Gem"
L.UI_NOTE_CLEAR = "Ryd"
L.UI_NOTE_CANCEL = "Annuller"
L.UI_NOTE_EMPTY = "(Ingen note)"
L.UI_IMPORTSPY_NONE = "Spy-import fuldført: ingen nye KoS-poster fundet."
L.UI_IMPORTSPY_RESULT = "Spy-import fuldført: %d tilføjet, %d fandtes allerede."
L.UI_NOTES = "Noter"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "Nearby er begrænset fordi Fjendtlige navneskilte er SLÅET FRA. Aktivér Fjendtlige navneskilte (Interface > Navne) for fuld registrering. Du kan skifte med V-tasten."
L.NEARBY_DISABLED_INSTANCE = "Normal nærhedsregistrering er deaktiveret på slagmarker og i arenaer. Let tilstand er tilgængelig på slagmarker."
L.TT_SPEC_LOADING = "Inspicerer…"

-- Profiles (options presets)
L.UI_PROFILES = "Profiler"
L.UI_PROFILE_NEW = "Ny"
L.UI_PROFILE_COPY = "Kopiér"
L.UI_PROFILE_RESET = "Nulstil"
L.UI_PROFILE_DELETE = "Slet"

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "Indtast et navn til den nye profil:"

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "Annoncér"
L.UI_ANNOUNCE_SAY = "Sig"
L.UI_ANNOUNCE_PARTY = "Gruppe"
L.UI_ANNOUNCE_RAID = "Raid"
L.UI_ANNOUNCE_GUILD = "Gilde"
L.UI_ANNOUNCE_LOCAL = "Lokalt forsvar"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "Ære"
L.UI_ADD_HONOR = "Føj til æreslisten"
L.UI_REMOVE_HONOR = "Fjern fra æreslisten"
L.UI_ADD_GUILD_KOS = "Føj guild til KoS"
L.UI_HONOURED = "Hædret"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "Fjende har dig som mål"
L.UI_TARGETED_WARNING = "FJENDE HAR DIG SOM MÅL: %s"

-- Enemy-targeting sound selector.
L.UI_TARGET_SOUND_SELECT = "Lyd ved målretning"
L.UI_TARGET_SOUND_PREVIEW = "Prøvelyt"
L.UI_TARGET_SOUND_HIGH_THREAT = "Høj trussel (standard)"
L.UI_TARGET_SOUND_NEARBY = "Registrering i nærheden"
L.UI_TARGET_SOUND_RADAR = "Radarscanning"
L.UI_TARGET_SOUND_SIREN = "Advarselssirene"
L.UI_TARGET_SOUND_PULSE = "Dobbeltpuls"
L.UI_TARGET_SOUND_CHIME = "Alarmklokke"

-- Profile actions and Guild-KoS removal labels.
L.UI_PROFILE_EDIT = 'Rediger'
L.UI_PROFILE_RENAME = 'Omdøb profil:'
L.UI_PROFILE_ERR_EMPTY = 'Navnet må ikke være tomt.'
L.UI_PROFILE_ERR_EXISTS = 'Der findes allerede en profil med det navn.'
L.UI_PROFILE_ERR_INVALID = 'Dette navn kan ikke bruges.'
L.UI_REMOVE_GUILD_KOS = 'Fjern guild fra KoS'
L.UI_NEARBY_LAST_NAMES = "Vis efternavne i Nearby"

-- Battleground Nearby Lite
L.BG_TITLE = "Nærhed på slagmark"
L.BG_EMPTY = "Ingen identificerede fjender"
L.BG_MATCH = "%s — sporet fjende: %s"
L.BG_ACTIVE = "Let nærhedsregistrering på slagmark aktiv."
L.BG_LEFT = "Forlod slagmarken. %d identificeringer, %d advarsler."
L.BG_OFF = "Deaktiveret indtil /kosbg on eller genindlæsning."
L.BG_ON = "Aktiveret."
L.BG_COMMANDS = "Kommandoer: report, on, off, target, debug on/off."

-- Legacy command messages
L.PRUNE_LABEL = "Oprydning i statistik"
L.PRUNE_ON = "Aktiveret"
L.PRUNE_OFF = "Deaktiveret"
L.PRUNE_REMOVED = "Fjernede poster: %d"
L.SPY_IMPORT_LABEL = "Importér fra Spy"
L.SPY_IMPORT_UNAVAILABLE = "Spy-import er ikke tilgængelig."
L.SPY_IMPORT_TIP = "Du kan deaktivere Spy efter import, hvis du kun har brug for KillOnSight."
L.CMD_USAGE_LABEL = "Brug"
