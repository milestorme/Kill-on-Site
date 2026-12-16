-- Locale/itIT.lua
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

if not (GetLocale() == "itIT") then return end

L.ACTIVITY = "%s nelle vicinanze: %s (%s)%s"
L.ADDED_GUILD = "Gilda aggiunta a %s: %s"
L.ADDED_PLAYER = "Giocatore aggiunto a %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "Comandi: /kos help | show | add [nome] | remove <nome> | addguild <gilda> | removeguild <gilda> | list | statsprune"
L.CMD_VERSION = '/kos version - Mostra la versione installata dell’addon.'
L.GUILD_KOS = "Gilda-KoS"
L.HIDDEN = "Nascosto"
L.KOS = "KoS"
L.NOT_FOUND = "Non trovato: %s"
L.REMOVED_GUILD = "Gilda rimossa: %s"
L.REMOVED_PLAYER = "Giocatore rimosso: %s"
L.SEEN = "%s avvistato nelle vicinanze: %s%s"
L.SEEN_GUILD = "Gilda di %s avvistata nelle vicinanze: %s (%s)%s"
L.SEEN_HIDDEN = "Nascosto rilevato: %s"
L.UI_ADD = "Aggiungi"
L.UI_ADD_GUILD = "Aggiungi gilda"
L.UI_ADD_KOS = "Aggiungi KoS"
L.UI_ALERT_NEW = "Avvisa per nuovo nemico nelle vicinanze"
L.UI_ATTACKED_AT = "Attaccato"
L.UI_CLEAR = "Pulisci"
L.UI_CLOSE = "Chiudi"
L.UI_WHATS_NEW_TITLE = "Novità di KillOnSight %s"
L.UI_SHARE = "Condividi"
L.UI_SHARE_DIALOG_TITLE = "Condividi la voce selezionata"
L.UI_SHARE_COPY_HINT = "Premi Ctrl+C per copiare il messaggio, incollalo in chat e premi Invio."
L.UI_SHARE_IMPORT = "Importa"
L.UI_SHARE_CANCEL = "Annulla"
L.UI_SHARE_IMPORT_KOS_TITLE = "Importare questo bersaglio KoS?"
L.UI_SHARE_IMPORT_GUILD_TITLE = "Importare Guild KoS?"
L.UI_SHARE_IMPORT_HONOR_TITLE = "Importare questa voce Honor?"
L.UI_SHARE_REVIEW_KOS = "Controlla questo nome. L’importazione lo aggiunge alla lista KoS."
L.UI_SHARE_REVIEW_GUILD = "Controlla questa gilda. L’importazione la aggiunge alla lista Guild KoS."
L.UI_SHARE_REVIEW_HONOR = "Controlla questo nome. L’importazione lo aggiunge alla lista Honor."
L.UI_SHARE_SELECT_ONE = "Seleziona una voce da condividere."
L.UI_SHARE_IMPORTED = "Importate %d nuove voci."
L.UI_SHARE_TARGET_LABEL = "Condividi bersaglio KoS"
L.UI_SHARE_GUILD_LABEL = "Condividi Guild KoS"
L.UI_SHARE_HONOR_LABEL = "Condividi Honor"
L.UI_FLASH = "Lampeggia"
L.UI_GUILD = "Gilda"
L.UI_FACTION = "Fazione"
L.UI_INSTANCES = "Notifica nelle istanze"
L.UI_ALERTS = "KoS / Gilda"
L.UI_TARGETED_ALERTS_HEADING = "Avvisi di puntamento"
L.UI_NEARBY_HEADING = "Nelle vicinanze"
L.UI_LAST_SEEN = "Ultima volta visto"
L.UI_CLASS = "Classe"
L.UI_NAME = "Nome"
L.UI_NEARBY_ALPHA = "Trasparenza vicinanze"
L.UI_NEARBY_AUTOHIDE = "Nascondi automaticamente se vuoto"
L.UI_DISABLE_GOBLIN_TOWNS = "Disattiva avvisi a Baia del Bottino / Gadgetzan"
L.SUBZONE_BOOTY_BAY = "Baia del Bottino"
L.SUBZONE_GADGETZAN = "Gadgetzan"
L.UI_NEARBY_FADE = "Dissolvenza in/​out"
L.UI_NEARBY_FRAME = "Finestra vicinanze"
L.UI_NEARBY_LOCK = "Blocca finestra vicinanze"
L.UI_NEARBY_MINIMAL = "Finestra vicinanze ultra-minimale"
L.UI_NEARBY_ROWFADE = "Timer dissolvenza per riga"
L.UI_NEARBY_ROWICONS = "Icone riga (classe/teschio)"
L.UI_NEARBY_SCALE = "Scala finestra vicinanze"
L.UI_NEARBY_BACKGROUND = "Sfondo (Vicini)"
L.UI_NEARBY_NAME_FONT = "Carattere dei nomi vicini"
L.UI_NEARBY_NAME_SIZE = "Dimensione carattere dei nomi vicini"
L.UI_NEARBY_MAX_ROWS = "Righe massime nei vicini"
L.UI_OPTIONS = "Opzioni"

L.UI_OPTIONS_TITLE = "Opzioni"
L.UI_REMOVE = "Rimuovi"
L.UI_SOUND = "Suono"
L.UI_ALERT_VOLUME = "Volume degli avvisi"
L.UI_STEALTH = "Rilevamento furtività"
L.UI_STEALTH_ADD_NEARBY = "Aggiungi nascosti alla lista Vicinanze"
L.UI_STEALTH_BANNER = "Mostra avviso centrale"
L.UI_STEALTH_CHAT = "Notifica in chat"
L.UI_STEALTH_ENABLE = "Abilita rilevamento furtività"
L.UI_STEALTH_FADE = "Dissolvenza banner (secondi)"
L.UI_STEALTH_HOLD = "Durata banner (secondi)"
L.UI_STEALTH_SOUND = "Riproduci suono furtività"
L.UI_TAB_ATTACKERS = "Aggressori"
L.UI_TAB_GUILDS = "Gilde"
L.UI_TAB_PLAYERS = "Giocatori"
L.UI_TAB_STATS = "Statistiche"
L.UI_THROTTLE = "Limitazione (sec)"
L.UI_TITLE = "Uccidi a Vista"
L.UI_TYPE = "Tipo"
L.UI_ZONE = "Zona"
L.UI_REMOVE_KOS = "Rimuovi KoS"
L.UI_CLEAR_NEARBY = "Svuota lista vicinanze"
L.UI_NEARBY_COUNT = "Vicinanze: %d"
L.UI_ADD_KOS_TARGET = "Aggiungi KoS (bersaglio)"
L.ERR_NO_PLAYER_TARGET = "Nessun giocatore selezionato."
L.UI_BANNER_TIMING = "Tempi banner"
L.UI_BANNER_HOLD_HELP = "Quanto a lungo l'avviso resta completamente visibile prima di dissolversi."
L.UI_BANNER_FADE_HELP = "Quanto a lungo l'avviso si dissolve gradualmente."
L.UI_LIST_PLAYERS = "Giocatori: %s"
L.UI_LIST_GUILDS = "Gilde: %s"
L.MSG_LOADED = "Caricato. Digita /kos show"
L.MSG_NEWER_VERSION = 'È stata rilevata una versione più recente di KillOnSight: %s'
L.MSG_CURRENT_VERSION = 'La tua versione: %s'
L.MSG_UPDATE_HINT = 'Aggiorna dalla tua consueta fonte di addon.'
L.MSG_VERSION = 'Versione di KillOnSight: %s'
L.UI_NEARBY_HEADER = "Nome / Livello / Tempo"
L.STEALTH_DETECTED_TITLE = "Giocatore in furtività rilevato!"
L.UI_STATS_TITLE = "Statistiche nemici"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "Gilda"
L.UI_STATS_KOS_ONLY = "Solo KoS"
L.UI_STATS_PVP_ONLY = "Solo PvP"
L.UI_STATS_RESET = "Reimposta"
L.UI_STATS_RESET_CONFIRM = "Reimpostare le statistiche dei nemici? Non può essere annullato."
L.UI_STATS_FIRSTSEEN = "Prima volta visto"
L.UI_STATS_SORT_LASTSEEN = "Ultima vista"
L.UI_STATS_SORT_NAME = "Nome"
L.UI_STATS_SORT_SEEN = "Visto"
L.UI_STATS_SORT_WINS = "Vittorie"
L.UI_STATS_SORT_LOSES = "Sconfitte"
L.UI_STATS_SEEN = "Visto"
L.UI_STATS_WINS = "Vittoria"
L.UI_STATS_LOSES = "Sconfitta"
L.TT_MINIMAP_TITLE = "Uccidi a Vista"
L.TT_MINIMAP_LEFTCLICK = "Clic sx: Apri/Chiudi"
L.TT_MINIMAP_RIGHTCLICK = "Clic dx: Menu"
L.TT_ON_KOS = "Nella lista KoS"
L.TT_GUILD_KOS = "Gilda-KoS"
L.TT_LEVEL_FMT = "Livello %s"
L.UI_NEARBY_SOUND = "Suono lista vicinanze"
L.UI_ATTACKERS_TITLE = "Aggressori"

-- Notes / Spy import
L.UI_NOTE = "Nota"
L.UI_NOTE_EDIT = "Modifica nota"
L.UI_NOTE_SAVE = "Salva"
L.UI_NOTE_CLEAR = "Cancella"
L.UI_NOTE_CANCEL = "Annulla"
L.UI_NOTE_EMPTY = "(Nessuna nota)"
L.UI_IMPORTSPY_NONE = "Importazione Spy completata: nessuna nuova voce KoS trovata."
L.UI_IMPORTSPY_RESULT = "Importazione Spy completata: %d aggiunte, %d già presenti."
L.UI_NOTES = "Note"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "Vicini è limitato perché le barre dei nomi nemiche sono DISATTIVATE. Abilita le barre dei nomi nemiche (Interfaccia > Nomi) per il rilevamento completo. Puoi alternarle con il tasto V."
L.NEARBY_DISABLED_INSTANCE = "Le vicinanze standard sono disattivate nei campi di battaglia e nelle arene. La modalità leggera è disponibile nei campi di battaglia."
L.TT_SPEC_LOADING = "Ispezione…"

-- Profiles (options presets)
L.UI_PROFILES = "Profili"
L.UI_PROFILE_NEW = "Nuovo"
L.UI_PROFILE_COPY = "Copia"
L.UI_PROFILE_RESET = "Ripristina"
L.UI_PROFILE_DELETE = "Elimina"

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "Inserisci un nome per il nuovo profilo:"

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "Annuncia"
L.UI_ANNOUNCE_SAY = "Dì"
L.UI_ANNOUNCE_PARTY = "Gruppo"
L.UI_ANNOUNCE_RAID = "Incursione"
L.UI_ANNOUNCE_GUILD = "Gilda"
L.UI_ANNOUNCE_LOCAL = "Difesa locale"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "Onore"
L.UI_ADD_HONOR = "Aggiungi alla lista d’onore"
L.UI_REMOVE_HONOR = "Rimuovi dalla lista d’onore"
L.UI_ADD_GUILD_KOS = "Aggiungi gilda alla lista KoS"
L.UI_HONOURED = "Onorato"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "Nemico che ti prende di mira"
L.UI_TARGETED_WARNING = "NEMICO CHE TI PRENDE DI MIRA: %s"

-- Enemy-targeting sound selector.
L.UI_TARGET_SOUND_SELECT = "Suono di puntamento"
L.UI_TARGET_SOUND_PREVIEW = "Anteprima"
L.UI_TARGET_SOUND_HIGH_THREAT = "Minaccia elevata (predefinito)"
L.UI_TARGET_SOUND_NEARBY = "Rilevamento nelle vicinanze"
L.UI_TARGET_SOUND_RADAR = "Scansione radar"
L.UI_TARGET_SOUND_SIREN = "Sirena di avviso"
L.UI_TARGET_SOUND_PULSE = "Doppio impulso"
L.UI_TARGET_SOUND_CHIME = "Campanello di avviso"

-- Profile actions and Guild-KoS removal labels.
L.UI_PROFILE_EDIT = 'Modifica'
L.UI_PROFILE_RENAME = 'Rinomina profilo:'
L.UI_PROFILE_ERR_EMPTY = 'Il nome non può essere vuoto.'
L.UI_PROFILE_ERR_EXISTS = 'Esiste già un profilo con questo nome.'
L.UI_PROFILE_ERR_INVALID = 'Questo nome non può essere usato.'
L.UI_REMOVE_GUILD_KOS = 'Rimuovi la gilda dalla lista KoS'
L.UI_NEARBY_LAST_NAMES = "Mostra i cognomi in Nearby"

-- Battleground Nearby Lite
L.BG_TITLE = "Vicinanze in CB"
L.BG_EMPTY = "Nessun nemico identificato"
L.BG_MATCH = "%s — nemico tracciato: %s"
L.BG_ACTIVE = "Vicinanze leggere in campo di battaglia attive."
L.BG_LEFT = "Campo di battaglia lasciato. %d identificazioni, %d avvisi."
L.BG_OFF = "Disattivato fino a /kosbg on o al ricaricamento."
L.BG_ON = "Attivato."
L.BG_COMMANDS = "Comandi: report, on, off, target, debug on/off."

-- Legacy command messages
L.PRUNE_LABEL = "Pulizia statistiche"
L.PRUNE_ON = "Attivato"
L.PRUNE_OFF = "Disattivato"
L.PRUNE_REMOVED = "Voci rimosse: %d"
L.SPY_IMPORT_LABEL = "Importa da Spy"
L.SPY_IMPORT_UNAVAILABLE = "Importazione Spy non disponibile."
L.SPY_IMPORT_TIP = "Puoi disattivare Spy dopo l’importazione se ti serve solo KillOnSight."
L.CMD_USAGE_LABEL = "Uso"
