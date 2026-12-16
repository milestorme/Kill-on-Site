-- Locale/plPL.lua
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

if not (GetLocale() == "plPL") then return end

L.ACTIVITY = "%s w pobliżu: %s (%s)%s"
L.ADDED_GUILD = "Dodano gildię do %s: %s"
L.ADDED_PLAYER = "Dodano gracza do %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "Komendy: /kos help | show | add [nazwa] | remove <nazwa> | addguild <gildia> | removeguild <gildia> | list | statsprune"
L.CMD_VERSION = '/kos version - Pokaż zainstalowaną wersję dodatku.'
L.GUILD_KOS = "Gildia-KoS"
L.HIDDEN = "Ukryty"
L.KOS = "KoS"
L.NOT_FOUND = "Nie znaleziono: %s"
L.REMOVED_GUILD = "Usunięto gildię: %s"
L.REMOVED_PLAYER = "Usunięto gracza: %s"
L.SEEN = "%s zauważony w pobliżu: %s%s"
L.SEEN_GUILD = "Gildia %s zauważona w pobliżu: %s (%s)%s"
L.SEEN_HIDDEN = "Wykryto ukrycie: %s"
L.UI_ADD = "Dodaj"
L.UI_ADD_GUILD = "Dodaj gildię"
L.UI_ADD_KOS = "Dodaj KoS"
L.UI_ALERT_NEW = "Powiadom o nowym wrogu w pobliżu"
L.UI_ATTACKED_AT = "Atak"
L.UI_CLEAR = "Wyczyść"
L.UI_CLOSE = "Zamknij"
L.UI_WHATS_NEW_TITLE = "Nowości w KillOnSight %s"
L.UI_SHARE = "Udostępnij"
L.UI_SHARE_DIALOG_TITLE = "Udostępnij wybrany wpis"
L.UI_SHARE_COPY_HINT = "Naciśnij Ctrl+C, aby skopiować wiadomość, wklej ją na czacie i naciśnij Enter."
L.UI_SHARE_IMPORT = "Importuj"
L.UI_SHARE_CANCEL = "Anuluj"
L.UI_SHARE_IMPORT_KOS_TITLE = "Zaimportować cel KoS?"
L.UI_SHARE_IMPORT_GUILD_TITLE = "Zaimportować Guild KoS?"
L.UI_SHARE_IMPORT_HONOR_TITLE = "Zaimportować wpis Honor?"
L.UI_SHARE_REVIEW_KOS = "Sprawdź tę nazwę. Import doda ją do listy KoS."
L.UI_SHARE_REVIEW_GUILD = "Sprawdź tę gildię. Import doda ją do listy Guild KoS."
L.UI_SHARE_REVIEW_HONOR = "Sprawdź tę nazwę. Import doda ją do listy Honor."
L.UI_SHARE_SELECT_ONE = "Wybierz jeden wpis do udostępnienia."
L.UI_SHARE_IMPORTED = "Zaimportowano %d nowych wpisów."
L.UI_SHARE_TARGET_LABEL = "Udostępnij cel KoS"
L.UI_SHARE_GUILD_LABEL = "Udostępnij Guild KoS"
L.UI_SHARE_HONOR_LABEL = "Udostępnij Honor"
L.UI_FLASH = "Migaj"
L.UI_GUILD = "Gildia"
L.UI_FACTION = "Frakcja"
L.UI_INSTANCES = "Powiadamiaj w instancjach"
L.UI_ALERTS = "KoS / Gildia"
L.UI_TARGETED_ALERTS_HEADING = "Alerty namierzania"
L.UI_NEARBY_HEADING = "W pobliżu"
L.UI_LAST_SEEN = "Ostatnio widziany"
L.UI_CLASS = "Klasa"
L.UI_NAME = "Nazwa"
L.UI_NEARBY_ALPHA = "Przezroczystość listy"
L.UI_NEARBY_AUTOHIDE = "Automatycznie ukrywaj gdy puste"
L.UI_DISABLE_GOBLIN_TOWNS = "Wyłącz alerty w Zatoce Łupieżców / Gadgetzan"
L.SUBZONE_BOOTY_BAY = "Zatoka Łupieżców"
L.SUBZONE_GADGETZAN = "Gadgetzan"
L.UI_NEARBY_FADE = "Zanikanie"
L.UI_NEARBY_FRAME = "Okno 'W pobliżu'"
L.UI_NEARBY_LOCK = "Zablokuj okno"
L.UI_NEARBY_MINIMAL = "Ultra-minimalne okno"
L.UI_NEARBY_ROWFADE = "Zanikanie wierszy"
L.UI_NEARBY_ROWICONS = "Ikony wierszy (klasa/czaszka)"
L.UI_NEARBY_SCALE = "Skala okna"
L.UI_NEARBY_BACKGROUND = "Tło listy w pobliżu"
L.UI_NEARBY_NAME_FONT = "Czcionka nazw w pobliżu"
L.UI_NEARBY_NAME_SIZE = "Rozmiar czcionki nazw w pobliżu"
L.UI_NEARBY_MAX_ROWS = "Maks. wiersze w pobliżu"
L.UI_OPTIONS = "Opcje"

L.UI_OPTIONS_TITLE = "Opcje"
L.UI_REMOVE = "Usuń"
L.UI_SOUND = "Dźwięk"
L.UI_ALERT_VOLUME = "Głośność alertów"
L.UI_STEALTH = "Wykrywanie skradania"
L.UI_STEALTH_ADD_NEARBY = "Dodaj ukrytych do listy"
L.UI_STEALTH_BANNER = "Pokaż centralny baner"
L.UI_STEALTH_CHAT = "Powiadomienie na czacie"
L.UI_STEALTH_ENABLE = "Włącz wykrywanie skradania"
L.UI_STEALTH_FADE = "Zanikanie baneru (sek)"
L.UI_STEALTH_HOLD = "Czas trwania baneru (sek)"
L.UI_STEALTH_SOUND = "Odtwórz dźwięk skradania"
L.UI_TAB_ATTACKERS = "Napastnicy"
L.UI_TAB_GUILDS = "Gildie"
L.UI_TAB_PLAYERS = "Gracze"
L.UI_TAB_STATS = "Statystyki"
L.UI_THROTTLE = "Ograniczenie (sek)"
L.UI_TITLE = "Zabij na miejscu"
L.UI_TYPE = "Typ"
L.UI_ZONE = "Strefa"
L.UI_REMOVE_KOS = "Usuń KoS"
L.UI_CLEAR_NEARBY = "Wyczyść listę"
L.UI_NEARBY_COUNT = "W pobliżu: %d"
L.UI_ADD_KOS_TARGET = "Dodaj KoS (cel)"
L.ERR_NO_PLAYER_TARGET = "Brak wybranego gracza."
L.UI_BANNER_TIMING = "Czasy baneru"
L.UI_BANNER_HOLD_HELP = "Jak długo ostrzeżenie pozostaje w pełni widoczne przed zaniknięciem."
L.UI_BANNER_FADE_HELP = "Jak długo ostrzeżenie płynnie zanika."
L.UI_LIST_PLAYERS = "Gracze: %s"
L.UI_LIST_GUILDS = "Gildie: %s"
L.MSG_LOADED = "Wczytano. Wpisz /kos show"
L.MSG_NEWER_VERSION = 'Wykryto nowszą wersję KillOnSight: %s'
L.MSG_CURRENT_VERSION = 'Twoja wersja: %s'
L.MSG_UPDATE_HINT = 'Zaktualizuj dodatek z używanego źródła pobierania.'
L.MSG_VERSION = 'Wersja KillOnSight: %s'
L.UI_NEARBY_HEADER = "Nazwa / Poziom / Czas"
L.STEALTH_DETECTED_TITLE = "Wykryto ukrytego gracza!"
L.UI_STATS_TITLE = "Statystyki wrogów"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "Gildia"
L.UI_STATS_KOS_ONLY = "Tylko KoS"
L.UI_STATS_PVP_ONLY = "Tylko PvP"
L.UI_STATS_RESET = "Resetuj"
L.UI_STATS_RESET_CONFIRM = "Zresetować statystyki wrogów? Nie można cofnąć."
L.UI_STATS_FIRSTSEEN = "Pierwsze spotkanie"
L.UI_STATS_SORT_LASTSEEN = "Ostatnio"
L.UI_STATS_SORT_NAME = "Nazwa"
L.UI_STATS_SORT_SEEN = "Widziano"
L.UI_STATS_SORT_WINS = "Wygrane"
L.UI_STATS_SORT_LOSES = "Przegrane"
L.UI_STATS_SEEN = "Widziano"
L.UI_STATS_WINS = "Wygrana"
L.UI_STATS_LOSES = "Porażka"
L.TT_MINIMAP_TITLE = "Zabij na miejscu"
L.TT_MINIMAP_LEFTCLICK = "LPM: Otwórz/Zamknij"
L.TT_MINIMAP_RIGHTCLICK = "PPM: Menu"
L.TT_ON_KOS = "Na liście KoS"
L.TT_GUILD_KOS = "Gildia-KoS"
L.TT_LEVEL_FMT = "Poziom %s"
L.UI_NEARBY_SOUND = "Dźwięk listy"
L.UI_ATTACKERS_TITLE = "Napastnicy"

-- Notes / Spy import
L.UI_NOTE = "Notatka"
L.UI_NOTE_EDIT = "Edytuj notatkę"
L.UI_NOTE_SAVE = "Zapisz"
L.UI_NOTE_CLEAR = "Wyczyść"
L.UI_NOTE_CANCEL = "Anuluj"
L.UI_NOTE_EMPTY = "(Brak notatki)"
L.UI_IMPORTSPY_NONE = "Import Spy zakończony: nie znaleziono nowych wpisów KoS."
L.UI_IMPORTSPY_RESULT = "Import Spy zakończony: dodano %d, istniało już %d."
L.UI_NOTES = "Notatki"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "Lista w pobliżu jest ograniczona, ponieważ wrogie tabliczki imion są WYŁĄCZONE. Włącz wrogie tabliczki imion (Interfejs > Nazwy), aby uzyskać pełne wykrywanie. Możesz przełączać klawiszem V."
L.NEARBY_DISABLED_INSTANCE = "Standardowe wykrywanie jest wyłączone na polach bitew i arenach. Tryb uproszczony jest dostępny na polach bitew."
L.TT_SPEC_LOADING = "Inspekcja…"

-- Profiles (options presets)
L.UI_PROFILES = "Profile"
L.UI_PROFILE_NEW = "Nowy"
L.UI_PROFILE_COPY = "Kopiuj"
L.UI_PROFILE_RESET = "Resetuj"
L.UI_PROFILE_DELETE = "Usuń"

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "Wpisz nazwę nowego profilu:"

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "Ogłoś"
L.UI_ANNOUNCE_SAY = "Powiedz"
L.UI_ANNOUNCE_PARTY = "Grupa"
L.UI_ANNOUNCE_RAID = "Rajd"
L.UI_ANNOUNCE_GUILD = "Gildia"
L.UI_ANNOUNCE_LOCAL = "Obrona lokalna"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "Honor"
L.UI_ADD_HONOR = "Dodaj do listy honorowej"
L.UI_REMOVE_HONOR = "Usuń z listy honorowej"
L.UI_ADD_GUILD_KOS = "Dodaj gildię do KoS"
L.UI_HONOURED = "Uhonorowany"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "Wróg bierze cię na cel"
L.UI_TARGETED_WARNING = "WRÓG BIERZE CIĘ NA CEL: %s"

-- Enemy-targeting sound selector.
L.UI_TARGET_SOUND_SELECT = "Dźwięk namierzenia"
L.UI_TARGET_SOUND_PREVIEW = "Odsłuchaj"
L.UI_TARGET_SOUND_HIGH_THREAT = "Wysokie zagrożenie (domyślny)"
L.UI_TARGET_SOUND_NEARBY = "Wykrycie w pobliżu"
L.UI_TARGET_SOUND_RADAR = "Skan radarowy"
L.UI_TARGET_SOUND_SIREN = "Syrena alarmowa"
L.UI_TARGET_SOUND_PULSE = "Podwójny impuls"
L.UI_TARGET_SOUND_CHIME = "Dźwięk alarmu"

-- Profile actions and Guild-KoS removal labels.
L.UI_PROFILE_EDIT = 'Edytuj'
L.UI_PROFILE_RENAME = 'Zmień nazwę profilu:'
L.UI_PROFILE_ERR_EMPTY = 'Nazwa nie może być pusta.'
L.UI_PROFILE_ERR_EXISTS = 'Profil o tej nazwie już istnieje.'
L.UI_PROFILE_ERR_INVALID = 'Tej nazwy nie można użyć.'
L.UI_REMOVE_GUILD_KOS = 'Usuń gildię z listy KoS'
L.UI_NEARBY_LAST_NAMES = "Pokazuj nazwiska w Nearby"

-- Battleground Nearby Lite
L.BG_TITLE = "W pobliżu na polu bitwy"
L.BG_EMPTY = "Brak rozpoznanych wrogów"
L.BG_MATCH = "%s — śledzony wróg: %s"
L.BG_ACTIVE = "Uproszczone wykrywanie na polu bitwy aktywne."
L.BG_LEFT = "Opuszczono pole bitwy. Rozpoznania: %d, alerty: %d."
L.BG_OFF = "Wyłączono do /kosbg on lub przeładowania."
L.BG_ON = "Włączono."
L.BG_COMMANDS = "Polecenia: report, on, off, target, debug on/off."

-- Legacy command messages
L.PRUNE_LABEL = "Czyszczenie statystyk"
L.PRUNE_ON = "Włączono"
L.PRUNE_OFF = "Wyłączono"
L.PRUNE_REMOVED = "Usunięte wpisy: %d"
L.SPY_IMPORT_LABEL = "Importuj z Spy"
L.SPY_IMPORT_UNAVAILABLE = "Import z Spy niedostępny."
L.SPY_IMPORT_TIP = "Po imporcie możesz wyłączyć Spy, jeśli potrzebujesz tylko KillOnSight."
L.CMD_USAGE_LABEL = "Użycie"
