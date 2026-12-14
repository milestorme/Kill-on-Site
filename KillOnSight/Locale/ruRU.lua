-- Locale/ruRU.lua
local ADDON_NAME = ...
KillOnSight_L_data = KillOnSight_L_data or {}
KillOnSight_L_used = KillOnSight_L_used or {}
KillOnSight_L = KillOnSight_L or {}

if not KillOnSight_L.__kos_proxy then
  KillOnSight_L.__kos_proxy = true
  setmetatable(KillOnSight_L, {
    __index = function(_, k)
      KillOnSight_L_used[k] = true
      local v = KillOnSight_L_data[k]
      if v == nil then
        return k -- fallback so missing keys are obvious
      end
      return v
    end,
  })
end

local L = KillOnSight_L_data


if not (GetLocale() == "ruRU") then return end

L.ENEMY_NAMEPLATES_REQUIRED = "Пассивное обнаружение поблизости требует включённых вражеских индикаторов имён."

L.ACTIVITY = "%s рядом: %s (%s)%s"
L.ADDED_GUILD = "Гильдия добавлена в %s: %s"
L.ADDED_PLAYER = "Игрок добавлен в %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "Команды: /kos help | show | add [имя] | remove <имя> | addguild <гильдия> | removeguild <гильдия> | list | sync | statsprune"
L.GUILD_KOS = "Гильд-КоS"
L.HIDDEN = "Скрыт"
L.KOS = "KoS"
L.NOT_FOUND = "Не найдено: %s"
L.REMOVED_GUILD = "Гильдия удалена: %s"
L.REMOVED_PLAYER = "Игрок удалён: %s"
L.SEEN = "%s рядом: %s%s"
L.SEEN_GUILD = "Гильдия %s рядом: %s (%s)%s"
L.SEEN_HIDDEN = "Обнаружен скрытник: %s"
L.SYNC_COOLDOWN = "Синхронизация на перезарядке: осталось %ds."
L.SYNC_DISABLED = "Синхронизация требует состоять в гильдии."
L.SYNC_SENT = "Запрос синхронизации отправлен."
L.SYNC_TOO_OLD = "Синхронизация не удалась: участник слишком далеко позади (oldest=%s, current=%s)."
L.UI_ADD = "Добавить"
L.UI_ADD_GUILD = "Добавить гильдию"
L.UI_ADD_KOS = "Добавить KoS"
L.UI_ANNOUNCE = "Объявить"
L.UI_ANNOUNCE_SAY = "Сказать"
L.UI_ANNOUNCE_PARTY = "Группа"
L.UI_ANNOUNCE_RAID = "Рейд"
L.UI_ANNOUNCE_GUILD = "Гильдия"
L.UI_ANNOUNCE_LOCAL = "Локальная оборона"
L.LOCAL_DEFENSE_CHANNEL_NAME = "ОборонаЛокальный"
L.UI_CLEAR = "Очистить"
L.UI_CLOSE = "Закрыть"
L.UI_FLASH = "Мигание"
L.UI_GUILD = "Гильдия"
L.UI_ALERTS = "KoS / Гильдия"
L.UI_NEARBY_HEADING = "Рядом"
L.UI_LAST_SEEN = "Последний раз"
L.UI_CLASS = "Класс"
L.UI_NAME = "Имя"
L.UI_NEARBY_AUTOHIDE = "Автоскрытие, если пусто"
L.UI_DISABLE_GOBLIN_TOWNS = "Отключить оповещения в Пиратской Бухте / Прибамбасске"
L.SUBZONE_BOOTY_BAY = "Пиратская Бухта"
L.SUBZONE_GADGETZAN = "Прибамбасск"
L.UI_NEARBY_FRAME = "Окно рядом"
L.UI_NEARBY_LOCK = "Закрепить окно рядом"
L.UI_NEARBY_SCALE = "Масштаб окна рядом"
L.UI_NEARBY_NAME_FONT = "Шрифт имён рядом"
L.UI_NEARBY_NAME_SIZE = "Размер шрифта имён рядом"
L.UI_NEARBY_RANGE_CLAMP = "Дальность обнаружения (как в Classic)"

L.UI_OPTIONS = "Настройки"

L.UI_OPTIONS_TITLE = "Настройки"
L.UI_REMOVE = "Удалить"
L.UI_SOUND = "Звук"
L.UI_STEALTH = "Обнаружение скрытности"
L.UI_STEALTH_ADD_NEARBY = "Добавлять скрытников в список рядом"
L.UI_STEALTH_BANNER = "Показывать центральный баннер"
L.UI_STEALTH_CHAT = "Уведомление в чат"
L.UI_STEALTH_ENABLE = "Включить обнаружение скрытности"
L.UI_STEALTH_FADE = "Затухание баннера (сек.)"
L.UI_STEALTH_HOLD = "Показ баннера (сек.)"
L.UI_STEALTH_SOUND = "Звук скрытности"
L.UI_STEALTH_FLASH = "Мигать экраном при скрытности"
L.UI_SYNC = "Синхр. сейчас"
L.UI_TAB_ATTACKERS = "Нападавшие"
L.UI_TAB_GUILDS = "Гильдии"
L.UI_TAB_PLAYERS = "Игроки"
L.UI_TAB_STATS = "Статистика"
L.UI_TITLE = "Kill on Sight"
L.UI_TYPE = "Тип"
L.UI_ZONE = "Зона"
L.UI_REMOVE_KOS = "Удалить из KoS"
L.UI_CLEAR_NEARBY = "Очистить список рядом"
L.UI_NEARBY_COUNT = "Рядом: %d"
L.UI_ADD_KOS_TARGET = "Добавить KoS (цель)"
L.ERR_NO_PLAYER_TARGET = "Игрок не выбран."
L.UI_BANNER_TIMING = "Время баннера"
L.UI_BANNER_HOLD_HELP = "Сколько времени предупреждение полностью видно перед затуханием."
L.UI_BANNER_FADE_HELP = "Как долго предупреждение плавно исчезает."
L.UI_LIST_PLAYERS = "Игроки: %s"
L.UI_LIST_GUILDS = "Гильдии: %s"

L.MSG_LOADED = "Загружено. Введите /kos show"
L.UI_NEARBY_HEADER = "Имя / Уровень / Время"

L.STEALTH_DETECTED_TITLE = "Обнаружен игрок в скрытности!"

L.UI_STATS_TITLE = "Статистика врагов"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "Гильдия"
L.UI_STATS_KOS_ONLY = "Только KoS"
L.UI_STATS_PVP_ONLY = "Только PvP"
L.UI_STATS_RESET = "Сбросить"
L.UI_STATS_SEEN = "Видели"
L.UI_STATS_WINS = "Победа"
L.UI_STATS_LOSES = "Поражение"
L.UI_STATS_RESET_CONFIRM = "Сбросить статистику врагов?"
L.UI_STATS_FIRSTSEEN = "Впервые видели"
L.UI_STATS_SORT_LASTSEEN = "Последний раз видели"
L.UI_STATS_SORT_NAME = "Имя"
L.UI_STATS_SORT_SEEN = "Видели"
L.UI_STATS_SORT_WINS = "Победы"
L.UI_STATS_SORT_LOSES = "Поражения"

L.TT_MINIMAP_TITLE = "Убить при встрече"
L.TT_MINIMAP_LEFTCLICK = "ЛКМ: Открыть/Закрыть"
L.TT_MINIMAP_RIGHTCLICK = "ПКМ: Меню"
L.TT_KOS = "Убить при встрече"
L.TT_GUILD = "Гильдия"
L.TT_NOT_TARGETABLE = "Сейчас нельзя выбрать целью"
L.TT_GUILD_KOS = "Гильдейский KoS"
L.TT_LEVEL_FMT = "Уровень %s"

L.UI_NEARBY_SOUND = "Звук списка рядом"

L.UI_ATTACKERS_TITLE = "Нападавшие"

-- Notes / Spy import
L.UI_NOTE = L.UI_NOTE or "Note"
L.UI_NOTE_EDIT = L.UI_NOTE_EDIT or "Edit Note"
L.UI_NOTE_SAVE = L.UI_NOTE_SAVE or "Save"
L.UI_NOTE_CLEAR = L.UI_NOTE_CLEAR or "Clear"
L.UI_NOTE_CANCEL = L.UI_NOTE_CANCEL or "Cancel"
L.UI_NOTE_EMPTY = L.UI_NOTE_EMPTY or "(No note)"
L.UI_IMPORTSPY_NONE = L.UI_IMPORTSPY_NONE or "Spy import complete - no new KoS entries found."
L.UI_IMPORTSPY_RESULT = L.UI_IMPORTSPY_RESULT or "Spy import complete: %d added, %d already existed."
L.UI_NOTES = "Заметки"

L.UI_NEARBY_BG_DARKNESS = "Темнота фона окна рядом"

-- Battleground options
L.UI_BATTLEGROUNDS = "Поля боя"
L.UI_BG_MUTE_SOUNDS = "Отключить все звуки уведомлений на полях боя"

L.UI_WHATS_NEW_TITLE = "Новое в KillOnSight %s"
L.UI_SHARE = "Поделиться"
L.UI_SHARE_DIALOG_TITLE = "Поделиться выбранной записью"
L.UI_SHARE_COPY_HINT = "Нажмите Ctrl+C, чтобы скопировать сообщение, вставьте его в чат и нажмите Enter."
L.UI_SHARE_IMPORT = "Импортировать"
L.UI_SHARE_CANCEL = "Отмена"
L.UI_SHARE_IMPORT_KOS_TITLE = "Импортировать цель KoS?"
L.UI_SHARE_IMPORT_GUILD_TITLE = "Импортировать Guild KoS?"
L.UI_SHARE_IMPORT_HONOR_TITLE = "Импортировать запись Honor?"
L.UI_SHARE_REVIEW_KOS = "Проверьте имя. После импорта оно появится в вашем списке KoS."
L.UI_SHARE_REVIEW_GUILD = "Проверьте гильдию. После импорта она появится в вашем списке Guild KoS."
L.UI_SHARE_REVIEW_HONOR = "Проверьте имя. После импорта оно появится в вашем списке Honor."
L.UI_SHARE_SELECT_ONE = "Выберите одну запись для отправки."
L.UI_SHARE_IMPORTED = "Импортировано новых записей: %d."
L.UI_SHARE_TARGET_LABEL = "Поделиться целью KoS"
L.UI_SHARE_GUILD_LABEL = "Поделиться Guild KoS"
L.UI_SHARE_HONOR_LABEL = "Поделиться Honor"
L.UI_TARGETED_ALERTS_HEADING = "Оповещения о наведении"
L.UI_TAB_HONOR = "Уважение"
L.UI_ADD_HONOR = "Добавить в список уважаемых"
L.UI_REMOVE_HONOR = "Удалить из списка уважаемых"
L.UI_TARGETED_ALERT = "Противник выбирает вас целью"
L.UI_TARGETED_WARNING = "ПРОТИВНИК ВЫБРАЛ ВАС ЦЕЛЬЮ: %s"

L.MSG_NEWER_VERSION = 'Обнаружена более новая версия KillOnSight: %s'
L.MSG_CURRENT_VERSION = 'Ваша версия: %s'
L.MSG_UPDATE_HINT = 'Обновите аддон через привычный источник загрузки.'
L.MSG_VERSION = 'Версия KillOnSight: %s'
