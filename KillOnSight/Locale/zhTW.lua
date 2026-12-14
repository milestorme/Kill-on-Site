-- Locale/zhTW.lua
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


if not (GetLocale() == "zhTW") then return end

L.ENEMY_NAMEPLATES_REQUIRED = "附近被動偵測需要啟用敵方姓名板。"

L.ACTIVITY = "%s 附近: %s (%s)%s"
L.ADDED_GUILD = "已將公會加入 %s: %s"
L.ADDED_PLAYER = "已將玩家加入 %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "指令: /kos help | show | add [名字] | remove <名字> | addguild <公會> | removeguild <公會> | list | sync | statsprune"
L.GUILD_KOS = "公會-KoS"
L.HIDDEN = "隱藏"
L.KOS = "KoS"
L.NOT_FOUND = "找不到: %s"
L.REMOVED_GUILD = "已移除公會: %s"
L.REMOVED_PLAYER = "已移除玩家: %s"
L.SEEN = "%s 附近發現: %s%s"
L.SEEN_GUILD = "%s 的公會附近發現: %s (%s)%s"
L.SEEN_HIDDEN = "偵測到隱藏: %s"
L.SYNC_COOLDOWN = "同步冷卻中: 剩餘 %ds。"
L.SYNC_DISABLED = "同步需要加入公會。"
L.SYNC_SENT = "已送出同步請求。"
L.SYNC_TOO_OLD = "同步失敗：對等方版本過舊（oldest=%s，current=%s）。"
L.UI_ADD = "新增"
L.UI_ADD_GUILD = "新增公會"
L.UI_ADD_KOS = "新增 KoS"
L.UI_ANNOUNCE = "喊話"
L.UI_ANNOUNCE_SAY = "說"
L.UI_ANNOUNCE_PARTY = "隊伍"
L.UI_ANNOUNCE_RAID = "團隊"
L.UI_ANNOUNCE_GUILD = "公會"
L.UI_ANNOUNCE_LOCAL = "本地防禦"
L.LOCAL_DEFENSE_CHANNEL_NAME = "本地防務"
L.UI_CLEAR = "清除"
L.UI_CLOSE = "關閉"
L.UI_FLASH = "閃爍"
L.UI_GUILD = "公會"
L.UI_ALERTS = "KoS / 公會"
L.UI_NEARBY_HEADING = "附近"
L.UI_LAST_SEEN = "最後出現"
L.UI_CLASS = "職業"
L.UI_NAME = "名稱"
L.UI_NEARBY_AUTOHIDE = "空白時自動隱藏"
L.UI_DISABLE_GOBLIN_TOWNS = "在藏寶海灣 / 加基森停用警報"
L.SUBZONE_BOOTY_BAY = "藏寶海灣"
L.SUBZONE_GADGETZAN = "加基森"
L.UI_NEARBY_FRAME = "附近視窗"
L.UI_NEARBY_LOCK = "鎖定附近視窗"
L.UI_NEARBY_SCALE = "附近視窗縮放"
L.UI_NEARBY_NAME_FONT = "附近名字字體"
L.UI_NEARBY_NAME_SIZE = "附近名字字號"
L.UI_NEARBY_RANGE_CLAMP = "偵測範圍（經典風格）"

L.UI_OPTIONS = "選項"

L.UI_OPTIONS_TITLE = "選項"
L.UI_REMOVE = "移除"
L.UI_SOUND = "音效"
L.UI_STEALTH = "潛行偵測"
L.UI_STEALTH_ADD_NEARBY = "將隱藏加入附近清單"
L.UI_STEALTH_BANNER = "顯示中央警告橫幅"
L.UI_STEALTH_CHAT = "聊天提醒"
L.UI_STEALTH_ENABLE = "啟用潛行偵測"
L.UI_STEALTH_FADE = "橫幅淡出 (秒)"
L.UI_STEALTH_HOLD = "橫幅停留 (秒)"
L.UI_STEALTH_SOUND = "播放潛行音效"
L.UI_STEALTH_FLASH = "潛行偵測時閃屏"
L.UI_SYNC = "立即同步"
L.UI_TAB_ATTACKERS = "攻擊者"
L.UI_TAB_GUILDS = "公會"
L.UI_TAB_PLAYERS = "玩家"
L.UI_TAB_STATS = "統計"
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
L.UI_NEARBY_HEADER = "名稱 / 等級 / 時間"

L.STEALTH_DETECTED_TITLE = "偵測到潛行玩家!"

L.UI_STATS_TITLE = "敵方統計"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "公會"
L.UI_STATS_KOS_ONLY = "僅 KoS"
L.UI_STATS_PVP_ONLY = "僅 PvP"
L.UI_STATS_RESET = "重置"
L.UI_STATS_SEEN = "出現次數"
L.UI_STATS_WINS = "勝"
L.UI_STATS_LOSES = "敗"
L.UI_STATS_RESET_CONFIRM = "重置敵方統計？此操作無法復原。"
L.UI_STATS_FIRSTSEEN = "首次出現"
L.UI_STATS_SORT_LASTSEEN = "最後出現"
L.UI_STATS_SORT_NAME = "名稱"
L.UI_STATS_SORT_SEEN = "出現次數"
L.UI_STATS_SORT_WINS = "勝利"
L.UI_STATS_SORT_LOSES = "失敗"

L.TT_MINIMAP_TITLE = "格殺勿論"
L.TT_MINIMAP_LEFTCLICK = "左鍵：開啟/關閉"
L.TT_MINIMAP_RIGHTCLICK = "右鍵：選單"
L.TT_KOS = "見面即殺"
L.TT_GUILD = "公會"
L.TT_NOT_TARGETABLE = "目前無法選為目標"
L.TT_GUILD_KOS = "公會-KoS"
L.TT_LEVEL_FMT = "等級 %s"

L.UI_NEARBY_SOUND = "附近清單音效"

L.UI_ATTACKERS_TITLE = "攻擊者"

-- Notes / Spy import
L.UI_NOTE = L.UI_NOTE or "Note"
L.UI_NOTE_EDIT = L.UI_NOTE_EDIT or "Edit Note"
L.UI_NOTE_SAVE = L.UI_NOTE_SAVE or "Save"
L.UI_NOTE_CLEAR = L.UI_NOTE_CLEAR or "Clear"
L.UI_NOTE_CANCEL = L.UI_NOTE_CANCEL or "Cancel"
L.UI_NOTE_EMPTY = L.UI_NOTE_EMPTY or "(No note)"
L.UI_IMPORTSPY_NONE = L.UI_IMPORTSPY_NONE or "Spy import complete - no new KoS entries found."
L.UI_IMPORTSPY_RESULT = L.UI_IMPORTSPY_RESULT or "Spy import complete: %d added, %d already existed."
L.UI_NOTES = "備註"

L.UI_NEARBY_BG_DARKNESS = "附近視窗背景深色度"

-- Battleground options
L.UI_BATTLEGROUNDS = "戰場"
L.UI_BG_MUTE_SOUNDS = "在戰場中靜音所有提示音"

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
L.UI_TARGETED_ALERTS_HEADING = "被敵方鎖定提醒"
L.UI_TAB_HONOR = "榮譽"
L.UI_ADD_HONOR = "加入榮譽名單"
L.UI_REMOVE_HONOR = "從榮譽名單移除"
L.UI_TARGETED_ALERT = "敵方玩家正在鎖定你"
L.UI_TARGETED_WARNING = "敵方玩家正在鎖定你：%s"

L.MSG_NEWER_VERSION = '偵測到較新的 KillOnSight 版本：%s'
L.MSG_CURRENT_VERSION = '目前版本：%s'
L.MSG_UPDATE_HINT = '請透過你慣用的插件下載管道更新。'
L.MSG_VERSION = 'KillOnSight 版本：%s'
