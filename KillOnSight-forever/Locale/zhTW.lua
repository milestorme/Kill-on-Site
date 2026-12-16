-- Locale/zhTW.lua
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

if not (GetLocale() == "zhTW") then return end

L.ACTIVITY = "%s 附近: %s (%s)%s"
L.ADDED_GUILD = "已將公會加入 %s: %s"
L.ADDED_PLAYER = "已將玩家加入 %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "指令: /kos help | show | add [名字] | remove <名字> | addguild <公會> | removeguild <公會> | list | statsprune"
L.CMD_VERSION = '/kos version - 顯示已安裝的插件版本。'
L.GUILD_KOS = "公會-KoS"
L.HIDDEN = "隱藏"
L.KOS = "KoS"
L.NOT_FOUND = "找不到: %s"
L.REMOVED_GUILD = "已移除公會: %s"
L.REMOVED_PLAYER = "已移除玩家: %s"
L.SEEN = "%s 附近發現: %s%s"
L.SEEN_GUILD = "%s 的公會附近發現: %s (%s)%s"
L.SEEN_HIDDEN = "偵測到隱藏: %s"
L.UI_ADD = "新增"
L.UI_ADD_GUILD = "新增公會"
L.UI_ADD_KOS = "新增 KoS"
L.UI_ALERT_NEW = "附近出現新敵人時提醒"
L.UI_ATTACKED_AT = "被攻擊"
L.UI_CLEAR = "清除"
L.UI_CLOSE = "關閉"
L.UI_WHATS_NEW_TITLE = "KillOnSight %s 更新內容"
L.UI_SHARE = "分享"
L.UI_SHARE_DIALOG_TITLE = "分享選取的項目"
L.UI_SHARE_COPY_HINT = "按 Ctrl+C 複製此訊息，貼到聊天視窗後按 Enter。"
L.UI_SHARE_IMPORT = "匯入"
L.UI_SHARE_CANCEL = "取消"
L.UI_SHARE_IMPORT_KOS_TITLE = "匯入 KoS 目標？"
L.UI_SHARE_IMPORT_GUILD_TITLE = "匯入 Guild KoS？"
L.UI_SHARE_IMPORT_HONOR_TITLE = "匯入榮譽名單項目？"
L.UI_SHARE_REVIEW_KOS = "請確認此名稱。匯入後會加入你的 KoS 名單。"
L.UI_SHARE_REVIEW_GUILD = "請確認此公會。匯入後會加入你的 Guild KoS 名單。"
L.UI_SHARE_REVIEW_HONOR = "請確認此名稱。匯入後會加入你的榮譽名單。"
L.UI_SHARE_SELECT_ONE = "請選取一個項目來分享。"
L.UI_SHARE_IMPORTED = "已匯入 %d 個新項目。"
L.UI_SHARE_TARGET_LABEL = "分享 KoS 目標"
L.UI_SHARE_GUILD_LABEL = "分享 KoS 公會"
L.UI_SHARE_HONOR_LABEL = "分享榮譽名單"
L.UI_FLASH = "閃爍"
L.UI_GUILD = "公會"
L.UI_FACTION = "陣營"
L.UI_INSTANCES = "副本內提醒"
L.UI_ALERTS = "KoS / 公會"
L.UI_TARGETED_ALERTS_HEADING = "被敵方鎖定提醒"
L.UI_NEARBY_HEADING = "附近"
L.UI_LAST_SEEN = "最後出現"
L.UI_CLASS = "職業"
L.UI_NAME = "名稱"
L.UI_NEARBY_ALPHA = "附近視窗透明度"
L.UI_NEARBY_AUTOHIDE = "空白時自動隱藏"
L.UI_DISABLE_GOBLIN_TOWNS = "在藏寶海灣 / 加基森停用警報"
L.SUBZONE_BOOTY_BAY = "藏寶海灣"
L.SUBZONE_GADGETZAN = "加基森"
L.UI_NEARBY_FADE = "淡入/淡出"
L.UI_NEARBY_FRAME = "附近視窗"
L.UI_NEARBY_LOCK = "鎖定附近視窗"
L.UI_NEARBY_MINIMAL = "超精簡附近視窗"
L.UI_NEARBY_ROWFADE = "每列淡出計時"
L.UI_NEARBY_ROWICONS = "列圖示 (職業/骷髏)"
L.UI_NEARBY_SCALE = "附近視窗縮放"
L.UI_NEARBY_BACKGROUND = "附近背景"
L.UI_NEARBY_NAME_FONT = "附近名字字體"
L.UI_NEARBY_NAME_SIZE = "附近名字字號"
L.UI_NEARBY_MAX_ROWS = "附近最大行數"
L.UI_OPTIONS = "選項"

L.UI_OPTIONS_TITLE = "選項"
L.UI_REMOVE = "移除"
L.UI_SOUND = "音效"
L.UI_ALERT_VOLUME = "警報音量"
L.UI_STEALTH = "潛行偵測"
L.UI_STEALTH_ADD_NEARBY = "將隱藏加入附近清單"
L.UI_STEALTH_BANNER = "顯示中央警告橫幅"
L.UI_STEALTH_CHAT = "聊天提醒"
L.UI_STEALTH_ENABLE = "啟用潛行偵測"
L.UI_STEALTH_FADE = "橫幅淡出 (秒)"
L.UI_STEALTH_HOLD = "橫幅停留 (秒)"
L.UI_STEALTH_SOUND = "播放潛行音效"
L.UI_TAB_ATTACKERS = "攻擊者"
L.UI_TAB_GUILDS = "公會"
L.UI_TAB_PLAYERS = "玩家"
L.UI_TAB_STATS = "統計"
L.UI_THROTTLE = "間隔 (秒)"
L.UI_TITLE = "格殺勿論"
L.UI_TYPE = "類型"
L.UI_ZONE = "區域"
L.UI_REMOVE_KOS = "移除 KoS"
L.UI_CLEAR_NEARBY = "清除附近清單"
L.UI_NEARBY_COUNT = "附近: %d"
L.UI_ADD_KOS_TARGET = "新增 KoS (目標)"
L.ERR_NO_PLAYER_TARGET = "未選取玩家目標。"
L.UI_BANNER_TIMING = "橫幅時間"
L.UI_BANNER_HOLD_HELP = "警告保持完全顯示多久後才開始淡出。"
L.UI_BANNER_FADE_HELP = "警告平滑淡出的時間長度。"
L.UI_LIST_PLAYERS = "玩家: %s"
L.UI_LIST_GUILDS = "公會: %s"
L.MSG_LOADED = "已載入。輸入 /kos show"
L.MSG_NEWER_VERSION = '偵測到較新的 KillOnSight 版本：%s'
L.MSG_CURRENT_VERSION = '目前版本：%s'
L.MSG_UPDATE_HINT = '請透過你慣用的插件下載管道更新。'
L.MSG_VERSION = 'KillOnSight 版本：%s'
L.UI_NEARBY_HEADER = "名稱 / 等級 / 時間"
L.STEALTH_DETECTED_TITLE = "偵測到潛行玩家!"
L.UI_STATS_TITLE = "敵方統計"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "公會"
L.UI_STATS_KOS_ONLY = "僅 KoS"
L.UI_STATS_PVP_ONLY = "僅 PvP"
L.UI_STATS_RESET = "重置"
L.UI_STATS_RESET_CONFIRM = "重置敵方統計？此操作無法復原。"
L.UI_STATS_FIRSTSEEN = "首次出現"
L.UI_STATS_SORT_LASTSEEN = "最後出現"
L.UI_STATS_SORT_NAME = "名稱"
L.UI_STATS_SORT_SEEN = "出現次數"
L.UI_STATS_SORT_WINS = "勝利"
L.UI_STATS_SORT_LOSES = "失敗"
L.UI_STATS_SEEN = "出現次數"
L.UI_STATS_WINS = "勝"
L.UI_STATS_LOSES = "敗"
L.TT_MINIMAP_TITLE = "格殺勿論"
L.TT_MINIMAP_LEFTCLICK = "左鍵：開啟/關閉"
L.TT_MINIMAP_RIGHTCLICK = "右鍵：選單"
L.TT_ON_KOS = "在 KoS 清單"
L.TT_GUILD_KOS = "公會-KoS"
L.TT_LEVEL_FMT = "等級 %s"
L.UI_NEARBY_SOUND = "附近清單音效"
L.UI_ATTACKERS_TITLE = "攻擊者"

-- Notes / Spy import
L.UI_NOTE = "備註"
L.UI_NOTE_EDIT = "編輯備註"
L.UI_NOTE_SAVE = "儲存"
L.UI_NOTE_CLEAR = "清除"
L.UI_NOTE_CANCEL = "取消"
L.UI_NOTE_EMPTY = "（無備註）"
L.UI_IMPORTSPY_NONE = "Spy 匯入完成：未發現新的 KoS 項目。"
L.UI_IMPORTSPY_RESULT = "Spy 匯入完成：新增 %d 筆，已有 %d 筆。"
L.UI_NOTES = "備註"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "附近偵測受限，因為敵方名條已關閉。請在「介面 > 名稱」中啟用敵方名條以獲得完整偵測。可按 V 鍵切換。"
L.NEARBY_DISABLED_INSTANCE = "戰場和競技場中停用一般附近偵測。戰場中可使用輕量模式。"
L.TT_SPEC_LOADING = "檢查中…"

-- Profiles (options presets)
L.UI_PROFILES = "設定檔"
L.UI_PROFILE_NEW = "新增"
L.UI_PROFILE_COPY = "複製"
L.UI_PROFILE_RESET = "重設"
L.UI_PROFILE_DELETE = "刪除"

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "輸入新設定檔名稱："

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "通報"
L.UI_ANNOUNCE_SAY = "說"
L.UI_ANNOUNCE_PARTY = "隊伍"
L.UI_ANNOUNCE_RAID = "團隊"
L.UI_ANNOUNCE_GUILD = "公會"
L.UI_ANNOUNCE_LOCAL = "本地防務"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "榮譽"
L.UI_ADD_HONOR = "加入榮譽名單"
L.UI_REMOVE_HONOR = "從榮譽名單移除"
L.UI_ADD_GUILD_KOS = "將公會加入仇殺名單"
L.UI_HONOURED = "受尊敬"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "敵方玩家正在鎖定你"
L.UI_TARGETED_WARNING = "敵方玩家正在鎖定你：%s"

-- Enemy-targeting sound selector.
L.UI_TARGET_SOUND_SELECT = "被選為目標的音效"
L.UI_TARGET_SOUND_PREVIEW = "試聽"
L.UI_TARGET_SOUND_HIGH_THREAT = "高威脅（預設）"
L.UI_TARGET_SOUND_NEARBY = "附近偵測"
L.UI_TARGET_SOUND_RADAR = "雷達掃描"
L.UI_TARGET_SOUND_SIREN = "警報器"
L.UI_TARGET_SOUND_PULSE = "雙脈衝"
L.UI_TARGET_SOUND_CHIME = "警報提示音"

-- Profile actions and Guild-KoS removal labels.
L.UI_PROFILE_EDIT = '編輯'
L.UI_PROFILE_RENAME = '重新命名設定檔：'
L.UI_PROFILE_ERR_EMPTY = '名稱不可為空。'
L.UI_PROFILE_ERR_EXISTS = '已有同名的設定檔。'
L.UI_PROFILE_ERR_INVALID = '無法使用此名稱。'
L.UI_REMOVE_GUILD_KOS = '從 KoS 名單移除公會'
L.UI_NEARBY_LAST_NAMES = "在附近清單中顯示姓氏"

-- Battleground Nearby Lite
L.BG_TITLE = "戰場附近敵人"
L.BG_EMPTY = "沒有已識別的敵人"
L.BG_MATCH = "%s — 追蹤敵人：%s"
L.BG_ACTIVE = "戰場輕量附近偵測已啟用。"
L.BG_LEFT = "已離開戰場。識別敵人 %d 次，追蹤警報 %d 次。"
L.BG_OFF = "已停用，直到 /kosbg on 或重新載入。"
L.BG_ON = "已啟用。"
L.BG_COMMANDS = "指令：report, on, off, target, debug on/off。"

-- Legacy command messages
L.PRUNE_LABEL = "統計清理"
L.PRUNE_ON = "已啟用"
L.PRUNE_OFF = "已停用"
L.PRUNE_REMOVED = "已移除項目：%d"
L.SPY_IMPORT_LABEL = "從 Spy 匯入"
L.SPY_IMPORT_UNAVAILABLE = "無法從 Spy 匯入。"
L.SPY_IMPORT_TIP = "如果只需要 KillOnSight，匯入後可以停用 Spy。"
L.CMD_USAGE_LABEL = "用法"
