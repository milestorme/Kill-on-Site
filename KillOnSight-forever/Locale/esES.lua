-- Locale/esES.lua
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

if not (GetLocale() == "esES" or GetLocale() == "esMX") then return end

L.ACTIVITY = "%s cerca: %s (%s)%s"
L.ADDED_GUILD = "Hermandad añadida a %s: %s"
L.ADDED_PLAYER = "Jugador añadido a %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "Comandos: /kos help | show | add [nombre] | remove <nombre> | addguild <hermandad> | removeguild <hermandad> | list | statsprune"
L.CMD_VERSION = '/kos version - Mostrar la versión instalada del addon.'
L.GUILD_KOS = "KoS-Gremio"
L.HIDDEN = "Oculto"
L.KOS = "KoS"
L.NOT_FOUND = "No encontrado: %s"
L.REMOVED_GUILD = "Hermandad eliminada: %s"
L.REMOVED_PLAYER = "Jugador eliminado: %s"
L.SEEN = "%s visto cerca: %s%s"
L.SEEN_GUILD = "Hermandad de %s cerca: %s (%s)%s"
L.SEEN_HIDDEN = "Sigilo detectado: %s"
L.UI_ADD_GUILD = "Añadir hermandad"
L.UI_ADD_KOS = "Añadir KoS"
L.UI_ATTACKED_AT = "Atacado"
L.UI_CLEAR = "Limpiar"
L.UI_CLOSE = "Cerrar"
L.UI_WHATS_NEW_TITLE = "Novedades de KillOnSight %s"
L.UI_SHARE = "Compartir"
L.UI_SHARE_DIALOG_TITLE = "Compartir entrada seleccionada"
L.UI_SHARE_COPY_HINT = "Pulsa Ctrl+C para copiar este mensaje, pégalo en el chat y pulsa Intro."
L.UI_SHARE_IMPORT = "Importar"
L.UI_SHARE_CANCEL = "Cancelar"
L.UI_SHARE_IMPORT_KOS_TITLE = "¿Importar objetivo KoS?"
L.UI_SHARE_IMPORT_GUILD_TITLE = "¿Importar Guild KoS?"
L.UI_SHARE_IMPORT_HONOR_TITLE = "¿Importar entrada de Honor?"
L.UI_SHARE_REVIEW_KOS = "Revisa este nombre. Al importarlo se añadirá a tu lista KoS."
L.UI_SHARE_REVIEW_GUILD = "Revisa esta hermandad. Al importarla se añadirá a tu lista Guild KoS."
L.UI_SHARE_REVIEW_HONOR = "Revisa este nombre. Al importarlo se añadirá a tu lista de Honor."
L.UI_SHARE_SELECT_ONE = "Selecciona una entrada para compartir."
L.UI_SHARE_IMPORTED = "Se importaron %d entradas nuevas."
L.UI_SHARE_TARGET_LABEL = "Compartir objetivo KoS"
L.UI_SHARE_GUILD_LABEL = "Compartir Guild KoS"
L.UI_SHARE_HONOR_LABEL = "Compartir Honor"
L.UI_FLASH = "Destello"
L.UI_GUILD = "Hermandad"
L.UI_FACTION = "Facción"
L.UI_INSTANCES = "Notificar en instancias"
L.UI_LAST_SEEN = "Visto por última vez"
L.UI_CLASS = "Clase"
L.UI_NAME = "Nombre"
L.UI_NEARBY_ALPHA = "Transparencia de cercanos"
L.UI_NEARBY_AUTOHIDE = "Ocultar automáticamente si está vacía"
L.UI_DISABLE_GOBLIN_TOWNS = "Desactivar alertas en Bahía del Botín / Gadgetzan"
L.SUBZONE_BOOTY_BAY = "Bahía del Botín"
L.SUBZONE_GADGETZAN = "Gadgetzan"
L.UI_NEARBY_FADE = "Aparecer/desaparecer"
L.UI_NEARBY_FRAME = "Ventana de cercanos"
L.UI_NEARBY_LOCK = "Bloquear ventana de cercanos"
L.UI_NEARBY_MINIMAL = "Ventana de cercanos ultra minimal"
L.UI_NEARBY_ROWFADE = "Temporizadores de desvanecer por fila"
L.UI_NEARBY_ROWICONS = "Iconos por fila (clase/calavera)"
L.UI_NEARBY_SCALE = "Escala de la ventana de cercanos"
L.UI_NEARBY_BACKGROUND = "Fondo (Cercanos)"
L.UI_NEARBY_NAME_FONT = "Fuente de nombres cercanos"
L.UI_NEARBY_NAME_SIZE = "Tamaño de fuente de nombres cercanos"
L.UI_NEARBY_MAX_ROWS = "Máx. filas en cercanos"

L.UI_OPTIONS_TITLE = "Opciones"
L.UI_SOUND = "Sonido"
L.UI_ALERT_VOLUME = "Volumen de alertas"
L.UI_STEALTH = "Detección de sigilo"
L.UI_STEALTH_ADD_NEARBY = "Añadir ocultos a la lista Cercanos"
L.UI_STEALTH_BANNER = "Mostrar aviso central"
L.UI_STEALTH_ENABLE = "Activar detección de sigilo"
L.UI_STEALTH_FADE = "Desvanecer aviso (seg.)"
L.UI_STEALTH_HOLD = "Duración del aviso (seg.)"
L.UI_STEALTH_SOUND = "Reproducir sonido de sigilo"
L.UI_TAB_ATTACKERS = "Atacantes"
L.UI_TAB_GUILDS = "Hermandades"
L.UI_TAB_PLAYERS = "Jugadores"
L.UI_TAB_STATS = "Estadísticas"
L.UI_THROTTLE = "Límite (s)"
L.UI_TITLE = "Kill on Sight"
L.UI_TYPE = "Tipo"
L.UI_ZONE = "Zona"
L.UI_REMOVE_KOS = "Quitar de KoS"
L.UI_CLEAR_NEARBY = "Limpiar lista cercana"
L.UI_NEARBY_COUNT = "Cerca: %d"
L.UI_ADD_KOS_TARGET = "Añadir KoS (objetivo)"
L.ERR_NO_PLAYER_TARGET = "No hay jugador seleccionado."
L.UI_BANNER_TIMING = "Temporización del aviso"
L.UI_BANNER_HOLD_HELP = "Cuánto tiempo permanece el aviso totalmente visible antes de desvanecerse."
L.UI_BANNER_FADE_HELP = "Cuánto tarda el aviso en desvanecerse suavemente."
L.UI_LIST_PLAYERS = "Jugadores: %s"
L.UI_LIST_GUILDS = "Gremios: %s"


L.MSG_LOADED = "Cargado. Escribe /kos show"
L.MSG_NEWER_VERSION = 'Se detectó una versión más reciente de KillOnSight: %s'
L.MSG_CURRENT_VERSION = 'Tu versión: %s'
L.MSG_UPDATE_HINT = 'Actualiza desde tu fuente habitual de addons.'
L.MSG_VERSION = 'Versión de KillOnSight: %s'
L.UI_NEARBY_HEADER = "Nombre / Nivel / Hora"



L.STEALTH_DETECTED_TITLE = "¡Jugador en sigilo detectado!"

L.UI_STATS_TITLE = "Estadísticas de enemigos"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "Hermandad"
L.UI_STATS_KOS_ONLY = "Solo KoS"
L.UI_STATS_PVP_ONLY = "Solo JcJ"
L.UI_STATS_RESET = "Restablecer"
L.UI_STATS_SEEN = "Visto"
L.UI_STATS_WINS = "Victoria"
L.UI_STATS_LOSES = "Derrota"
L.UI_STATS_RESET_CONFIRM = "¿Restablecer estadísticas de enemigos?"
L.UI_STATS_FIRSTSEEN = "Visto por primera vez"
L.UI_STATS_SORT_LASTSEEN = "Visto por última vez"
L.UI_STATS_SORT_NAME = "Nombre"
L.UI_STATS_SORT_SEEN = "Visto"
L.UI_STATS_SORT_WINS = "Victorias"
L.UI_STATS_SORT_LOSES = "Derrotas"










-- Added/updated for new 3.0.x UI & features
L.UI_ADD = "Añadir"
L.UI_REMOVE = "Eliminar"
L.UI_OPTIONS = "Opciones"
L.UI_ALERT_NEW = "Alertar al detectar un nuevo enemigo cercano"
L.UI_STEALTH_CHAT = "Notificación en el chat"
L.UI_NEARBY_SOUND = "Sonido de la lista de cercanos"
L.UI_ALERTS = "KoS / Hermandad"
L.UI_TARGETED_ALERTS_HEADING = "Alertas de objetivo"
L.UI_NEARBY_HEADING = "Cercanos"
L.TT_MINIMAP_TITLE = "Matar a la vista"
L.TT_MINIMAP_LEFTCLICK = "Clic izquierdo: Abrir/Cerrar"
L.TT_MINIMAP_RIGHTCLICK = "Clic derecho: Menú"
L.TT_ON_KOS = "En la lista KoS"
L.TT_GUILD_KOS = "KoS de hermandad"
L.TT_LEVEL_FMT = "Nivel %s"
L.UI_ATTACKERS_TITLE = "Atacantes"

-- Notes / Spy import
L.UI_NOTE = "Nota"
L.UI_NOTE_EDIT = "Editar nota"
L.UI_NOTE_SAVE = "Guardar"
L.UI_NOTE_CLEAR = "Borrar"
L.UI_NOTE_CANCEL = "Cancelar"
L.UI_NOTE_EMPTY = "(Sin nota)"
L.UI_IMPORTSPY_NONE = "Importación de Spy completada: no se encontraron nuevas entradas KoS."
L.UI_IMPORTSPY_RESULT = "Importación de Spy completada: %d añadidas, %d ya existentes."
L.UI_NOTES = "Notas"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "Cercanos está limitado porque las placas de nombre enemigas están DESACTIVADAS. Activa las placas de nombre enemigas (Interfaz > Nombres) para detección completa. Puedes alternarlas con la tecla V."
L.NEARBY_DISABLED_INSTANCE = "El modo cercano normal está desactivado en campos de batalla y arenas. El modo ligero está disponible en campos de batalla."
L.TT_SPEC_LOADING = "Inspeccionando…"

-- Profiles (options presets)
L.UI_PROFILES = "Perfiles"
L.UI_PROFILE_NEW = "Nuevo"
L.UI_PROFILE_COPY = "Copiar"
L.UI_PROFILE_RESET = "Restablecer"
L.UI_PROFILE_DELETE = "Eliminar"

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "Introduce un nombre para el nuevo perfil:"

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "Anunciar"
L.UI_ANNOUNCE_SAY = "Decir"
L.UI_ANNOUNCE_PARTY = "Grupo"
L.UI_ANNOUNCE_RAID = "Banda"
L.UI_ANNOUNCE_GUILD = "Hermandad"
L.UI_ANNOUNCE_LOCAL = "Defensa local"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "Honor"
L.UI_ADD_HONOR = "Añadir a la lista de honor"
L.UI_REMOVE_HONOR = "Quitar de la lista de honor"
L.UI_ADD_GUILD_KOS = "Añadir hermandad a KoS"
L.UI_HONOURED = "Honrado"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "Un enemigo te está seleccionando"
L.UI_TARGETED_WARNING = "UN ENEMIGO TE ESTÁ SELECCIONANDO: %s"

-- Enemy-targeting sound selector.
L.UI_TARGET_SOUND_SELECT = "Sonido de selección como objetivo"
L.UI_TARGET_SOUND_PREVIEW = "Vista previa"
L.UI_TARGET_SOUND_HIGH_THREAT = "Amenaza alta (predeterminado)"
L.UI_TARGET_SOUND_NEARBY = "Detección cercana"
L.UI_TARGET_SOUND_RADAR = "Barrido de radar"
L.UI_TARGET_SOUND_SIREN = "Sirena de alerta"
L.UI_TARGET_SOUND_PULSE = "Doble pulso"
L.UI_TARGET_SOUND_CHIME = "Campanilla de alerta"

-- Profile actions and Guild-KoS removal labels.
L.UI_PROFILE_EDIT = 'Editar'
L.UI_PROFILE_RENAME = 'Renombrar perfil:'
L.UI_PROFILE_ERR_EMPTY = 'El nombre no puede estar vacío.'
L.UI_PROFILE_ERR_EXISTS = 'Ya existe un perfil con ese nombre.'
L.UI_PROFILE_ERR_INVALID = 'No se puede usar ese nombre.'
L.UI_REMOVE_GUILD_KOS = 'Eliminar hermandad de KoS'
L.UI_NEARBY_LAST_NAMES = "Mostrar apellidos en Nearby"

-- Battleground Nearby Lite
L.BG_TITLE = "Cercanos en CdB"
L.BG_EMPTY = "No hay enemigos identificados"
L.BG_MATCH = "%s — enemigo rastreado: %s"
L.BG_ACTIVE = "Modo cercano de campo de batalla activo."
L.BG_LEFT = "Has salido del campo de batalla. %d identificaciones, %d alertas."
L.BG_OFF = "Desactivado hasta /kosbg on o recargar."
L.BG_ON = "Activado."
L.BG_COMMANDS = "Comandos: report, on, off, target, debug on/off."

-- Legacy command messages
L.PRUNE_LABEL = "Limpieza de estadísticas"
L.PRUNE_ON = "Activado"
L.PRUNE_OFF = "Desactivado"
L.PRUNE_REMOVED = "Entradas eliminadas: %d"
L.SPY_IMPORT_LABEL = "Importar desde Spy"
L.SPY_IMPORT_UNAVAILABLE = "Importación de Spy no disponible."
L.SPY_IMPORT_TIP = "Puedes desactivar Spy tras importar si solo necesitas KillOnSight."
L.CMD_USAGE_LABEL = "Uso"
