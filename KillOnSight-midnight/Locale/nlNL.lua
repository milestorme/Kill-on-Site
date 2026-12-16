-- Locale/nlNL.lua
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

if not (GetLocale() == "nlNL") then return end

L.ACTIVITY = "%s in de buurt: %s (%s)%s"
L.ADDED_GUILD = "Gilde toegevoegd aan %s: %s"
L.ADDED_PLAYER = "Speler toegevoegd aan %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "Commando's: /kos help | show | add [naam] | remove <naam> | addguild <gilde> | removeguild <gilde> | list | statsprune"
L.CMD_VERSION = '/kos version - Toon de geïnstalleerde addonversie.'
L.GUILD_KOS = "Gilde-KoS"
L.HIDDEN = "Verborgen"
L.KOS = "KoS"
L.NOT_FOUND = "Niet gevonden: %s"
L.REMOVED_GUILD = "Gilde verwijderd: %s"
L.REMOVED_PLAYER = "Speler verwijderd: %s"
L.SEEN = "%s gespot in de buurt: %s%s"
L.SEEN_GUILD = "Gilde van %s in de buurt: %s (%s)%s"
L.SEEN_HIDDEN = "Verborgen gedetecteerd: %s"
L.UI_ADD_GUILD = "Gilde toevoegen"
L.UI_ADD_KOS = "KoS toevoegen"
L.UI_ATTACKED_AT = "Aangevallen"
L.UI_CLEAR = "Wissen"
L.UI_CLOSE = "Sluiten"
L.UI_WHATS_NEW_TITLE = "Nieuw in KillOnSight %s"
L.UI_SHARE = "Delen"
L.UI_SHARE_DIALOG_TITLE = "Geselecteerde item delen"
L.UI_SHARE_COPY_HINT = "Druk op Ctrl+C om dit bericht te kopiëren, plak het in de chat en druk op Enter."
L.UI_SHARE_IMPORT = "Importeren"
L.UI_SHARE_CANCEL = "Annuleren"
L.UI_SHARE_IMPORT_KOS_TITLE = "KoS-doel importeren?"
L.UI_SHARE_IMPORT_GUILD_TITLE = "Guild KoS importeren?"
L.UI_SHARE_IMPORT_HONOR_TITLE = "Honor-item importeren?"
L.UI_SHARE_REVIEW_KOS = "Controleer deze naam. Importeren voegt deze toe aan je KoS-lijst."
L.UI_SHARE_REVIEW_GUILD = "Controleer deze gilde. Importeren voegt deze toe aan je Guild KoS-lijst."
L.UI_SHARE_REVIEW_HONOR = "Controleer deze naam. Importeren voegt deze toe aan je Honor-lijst."
L.UI_SHARE_SELECT_ONE = "Selecteer één item om te delen."
L.UI_SHARE_IMPORTED = "%d nieuwe items geïmporteerd."
L.UI_SHARE_TARGET_LABEL = "KoS-doel delen"
L.UI_SHARE_GUILD_LABEL = "KoS-gilde delen"
L.UI_SHARE_HONOR_LABEL = "Honor delen"
L.UI_FLASH = "Flitsen"
L.UI_GUILD = "Gilde"
L.UI_FACTION = "Factie"
L.UI_INSTANCES = "Melden in instances"
L.UI_LAST_SEEN = "Laatst gezien"
L.UI_CLASS = "Klasse"
L.UI_NAME = "Naam"
L.UI_NEARBY_ALPHA = "Nabij-transparantie"
L.UI_NEARBY_AUTOHIDE = "Automatisch verbergen als leeg"
L.UI_DISABLE_GOBLIN_TOWNS = "Schakel waarschuwingen uit in Booty Bay / Gadgetzan"
L.SUBZONE_BOOTY_BAY = "Booty Bay"
L.SUBZONE_GADGETZAN = "Gadgetzan"
L.UI_NEARBY_FADE = "In-/uitfaden"
L.UI_NEARBY_FRAME = "Nabij-venster"
L.UI_NEARBY_LOCK = "Nabij-venster vergrendelen"
L.UI_NEARBY_MINIMAL = "Ultra-minimaal nabij-venster"
L.UI_NEARBY_ROWFADE = "Vervagtimers per rij"
L.UI_NEARBY_ROWICONS = "Rijpictogrammen (klasse/schedel)"
L.UI_NEARBY_SCALE = "Schaal van nabij-venster"
L.UI_NEARBY_BACKGROUND = "Achtergrond (in de buurt)"
L.UI_NEARBY_NAME_FONT = "Lettertype van namen in de buurt"
L.UI_NEARBY_NAME_SIZE = "Lettergrootte van namen in de buurt"
L.UI_NEARBY_MAX_ROWS = "Max. regels in de buurt"

L.UI_OPTIONS_TITLE = "Opties"
L.UI_SOUND = "Geluid"
L.UI_ALERT_VOLUME = "Waarschuwingsvolume"
L.UI_STEALTH = "Stealth-detectie"
L.UI_STEALTH_ADD_NEARBY = "Verborgen in Nabij-lijst zetten"
L.UI_STEALTH_BANNER = "Middenbanner tonen"
L.UI_STEALTH_ENABLE = "Stealth-detectie inschakelen"
L.UI_STEALTH_FADE = "Banner vervagen (sec)"
L.UI_STEALTH_HOLD = "Banner vasthouden (sec)"
L.UI_STEALTH_SOUND = "Stealth-geluid afspelen"
L.UI_TAB_ATTACKERS = "Aanvallers"
L.UI_TAB_GUILDS = "Gildes"
L.UI_TAB_PLAYERS = "Spelers"
L.UI_TAB_STATS = "Statistieken"
L.UI_THROTTLE = "Beperking (s)"
L.UI_TITLE = "Kill on Sight"
L.UI_REMOVE_KOS = "KoS verwijderen"
L.UI_CLEAR_NEARBY = "Dichtbij-lijst wissen"
L.UI_NEARBY_COUNT = "Dichtbij: %d"
L.UI_ADD_KOS_TARGET = "KoS toevoegen (doel)"
L.ERR_NO_PLAYER_TARGET = "Geen speler als doelwit."
L.UI_BANNER_TIMING = "Banner-timing"
L.UI_BANNER_HOLD_HELP = "Hoe lang de waarschuwing volledig zichtbaar blijft voordat hij vervaagt."
L.UI_BANNER_FADE_HELP = "Hoe lang de waarschuwing soepel vervaagt."
L.UI_LIST_PLAYERS = "Spelers: %s"


L.MSG_LOADED = "Geladen. Typ /kos show"
L.MSG_NEWER_VERSION = 'Een nieuwere KillOnSight-versie is gevonden: %s'
L.MSG_CURRENT_VERSION = 'Jouw versie: %s'
L.MSG_UPDATE_HINT = 'Werk bij via je gebruikelijke addon-downloadbron.'
L.MSG_VERSION = 'KillOnSight-versie: %s'
L.UI_NEARBY_HEADER = "Naam / Level / Tijd"



L.STEALTH_DETECTED_TITLE = "Sluipende speler gedetecteerd!"

L.UI_STATS_TITLE = "Vijandstatistieken"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "Gilde"
L.UI_STATS_KOS_ONLY = "Alleen KoS"
L.UI_STATS_PVP_ONLY = "Alleen PvP"
L.UI_STATS_RESET = "Resetten"
L.UI_STATS_SEEN = "Gezien"
L.UI_STATS_WINS = "Overwinning"
L.UI_STATS_LOSES = "Nederlaag"
L.UI_STATS_RESET_CONFIRM = "Vijandstatistieken resetten?"
L.UI_STATS_FIRSTSEEN = "Eerst gezien"
L.UI_STATS_SORT_LASTSEEN = "Laatst gezien"
L.UI_STATS_SORT_NAME = "Naam"
L.UI_STATS_SORT_SEEN = "Gezien"
L.UI_STATS_SORT_WINS = "Overwinningen"
L.UI_STATS_SORT_LOSES = "Nederlagen"










-- Added/updated for new 3.0.x UI & features
L.UI_ADD = "Toevoegen"
L.UI_REMOVE = "Verwijderen"
L.UI_OPTIONS = "Opties"
L.UI_TYPE = "Type"
L.UI_ZONE = "Zone"
L.UI_LIST_GUILDS = "Gilden: %s"
L.UI_ALERT_NEW = "Waarschuw bij nieuwe vijand in de buurt"
L.UI_STEALTH_CHAT = "Chatmelding"
L.UI_NEARBY_SOUND = "Geluid voor nabijheidslijst"
L.UI_ALERTS = "KoS / Gilde"
L.UI_TARGETED_ALERTS_HEADING = "Doelwitmeldingen"
L.UI_NEARBY_HEADING = "In de buurt"
L.TT_MINIMAP_TITLE = "Kill on Sight"
L.TT_MINIMAP_LEFTCLICK = "Linksklik: Openen/Sluiten"
L.TT_MINIMAP_RIGHTCLICK = "Rechtsklik: Menu"
L.TT_ON_KOS = "Op KoS-lijst"
L.TT_GUILD_KOS = "Gilde-KoS"
L.TT_LEVEL_FMT = "Niveau %s"
L.UI_ATTACKERS_TITLE = "Aanvallers"

-- Notes / Spy import
L.UI_NOTE = "Notitie"
L.UI_NOTE_EDIT = "Notitie bewerken"
L.UI_NOTE_SAVE = "Opslaan"
L.UI_NOTE_CLEAR = "Wissen"
L.UI_NOTE_CANCEL = "Annuleren"
L.UI_NOTE_EMPTY = "(Geen notitie)"
L.UI_IMPORTSPY_NONE = "Spy-import voltooid: geen nieuwe KoS-items gevonden."
L.UI_IMPORTSPY_RESULT = "Spy-import voltooid: %d toegevoegd, %d bestonden al."
L.UI_NOTES = "Notities"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "Dichtbij is beperkt omdat vijandelijke naamplaten UIT staan. Schakel vijandelijke naamplaten in (Interface > Namen) voor volledige detectie. Je kunt ze toggelen met de V-toets."
L.NEARBY_DISABLED_INSTANCE = "Normale nabijheidsdetectie is uitgeschakeld in slagvelden en arena’s. De lichte modus is beschikbaar in slagvelden."
L.TT_SPEC_LOADING = "Inspecteren…"

-- Profiles (options presets)
L.UI_PROFILES = "Profielen"
L.UI_PROFILE_NEW = "Nieuw"
L.UI_PROFILE_COPY = "Kopiëren"
L.UI_PROFILE_RESET = "Herstellen"
L.UI_PROFILE_DELETE = "Verwijderen"

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "Voer een naam in voor het nieuwe profiel:"

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "Aankondigen"
L.UI_ANNOUNCE_SAY = "Zeggen"
L.UI_ANNOUNCE_PARTY = "Groep"
L.UI_ANNOUNCE_RAID = "Raid"
L.UI_ANNOUNCE_GUILD = "Gilde"
L.UI_ANNOUNCE_LOCAL = "Lokale verdediging"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "Eer"
L.UI_ADD_HONOR = "Toevoegen aan erelijst"
L.UI_REMOVE_HONOR = "Verwijderen van erelijst"
L.UI_ADD_GUILD_KOS = "Gilde toevoegen aan KoS"
L.UI_HONOURED = "Geëerd"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "Vijand richt zich op jou"
L.UI_TARGETED_WARNING = "VIJAND RICHT ZICH OP JOU: %s"

-- Enemy-targeting sound selector.
L.UI_TARGET_SOUND_SELECT = "Doelwitgeluid"
L.UI_TARGET_SOUND_PREVIEW = "Voorbeeld"
L.UI_TARGET_SOUND_HIGH_THREAT = "Hoge dreiging (standaard)"
L.UI_TARGET_SOUND_NEARBY = "Detectie in de buurt"
L.UI_TARGET_SOUND_RADAR = "Radarscan"
L.UI_TARGET_SOUND_SIREN = "Waarschuwingssirene"
L.UI_TARGET_SOUND_PULSE = "Dubbele puls"
L.UI_TARGET_SOUND_CHIME = "Waarschuwingsbel"

-- Profile actions and Guild-KoS removal labels.
L.UI_PROFILE_EDIT = 'Bewerken'
L.UI_PROFILE_RENAME = 'Profiel hernoemen:'
L.UI_PROFILE_ERR_EMPTY = 'De naam mag niet leeg zijn.'
L.UI_PROFILE_ERR_EXISTS = 'Er bestaat al een profiel met die naam.'
L.UI_PROFILE_ERR_INVALID = 'Deze naam kan niet worden gebruikt.'
L.UI_REMOVE_GUILD_KOS = 'Gilde uit KoS verwijderen'
L.UI_NEARBY_LAST_NAMES = "Achternamen tonen in Nearby"

-- Battleground Nearby Lite
L.BG_TITLE = "Nabij in slagveld"
L.BG_EMPTY = "Geen geïdentificeerde vijanden"
L.BG_MATCH = "%s — gevolgde vijand: %s"
L.BG_ACTIVE = "Lichte nabijheidsmodus in slagveld actief."
L.BG_LEFT = "Slagveld verlaten. %d identificaties, %d waarschuwingen."
L.BG_OFF = "Uitgeschakeld tot /kosbg on of herladen."
L.BG_ON = "Ingeschakeld."
L.BG_COMMANDS = "Opdrachten: report, on, off, target, debug on/off."

-- Legacy command messages
L.PRUNE_LABEL = "Statistieken opschonen"
L.PRUNE_ON = "Ingeschakeld"
L.PRUNE_OFF = "Uitgeschakeld"
L.PRUNE_REMOVED = "Verwijderde items: %d"
L.SPY_IMPORT_LABEL = "Importeren uit Spy"
L.SPY_IMPORT_UNAVAILABLE = "Spy-import niet beschikbaar."
L.SPY_IMPORT_TIP = "Je kunt Spy na het importeren uitschakelen als je alleen KillOnSight nodig hebt."
L.CMD_USAGE_LABEL = "Gebruik"
