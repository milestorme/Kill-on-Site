-- Locale/jaJP.lua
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

if not (GetLocale() == "jaJP") then return end

L.ACTIVITY = "%s 付近: %s (%s)%s"
L.ADDED_GUILD = "ギルドを %s に追加: %s"
L.ADDED_PLAYER = "プレイヤーを %s に追加: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "コマンド: /kos help | show | add [名前] | remove <名前> | addguild <ギルド> | removeguild <ギルド> | list | statsprune"
L.CMD_VERSION = '/kos version - インストール済みアドオンのバージョンを表示。'
L.GUILD_KOS = "ギルド-KoS"
L.HIDDEN = "隠密"
L.KOS = "KoS"
L.NOT_FOUND = "見つかりません: %s"
L.REMOVED_GUILD = "ギルドを削除: %s"
L.REMOVED_PLAYER = "プレイヤーを削除: %s"
L.SEEN = "%s 付近で発見: %s%s"
L.SEEN_GUILD = "%s のギルド付近で発見: %s (%s)%s"
L.SEEN_HIDDEN = "隠密を検知: %s"
L.UI_ADD = "追加"
L.UI_ADD_GUILD = "ギルド追加"
L.UI_ADD_KOS = "KoS 追加"
L.UI_ALERT_NEW = "新しい付近の敵を通知"
L.UI_ATTACKED_AT = "攻撃"
L.UI_CLEAR = "クリア"
L.UI_CLOSE = "閉じる"
L.UI_WHATS_NEW_TITLE = "KillOnSight %s の新機能"
L.UI_SHARE = "共有"
L.UI_SHARE_DIALOG_TITLE = "選択した項目を共有"
L.UI_SHARE_COPY_HINT = "Ctrl+Cでコピーし、チャットに貼り付けてEnterを押してください。"
L.UI_SHARE_IMPORT = "インポート"
L.UI_SHARE_CANCEL = "キャンセル"
L.UI_SHARE_IMPORT_KOS_TITLE = "KoS対象をインポートしますか？"
L.UI_SHARE_IMPORT_GUILD_TITLE = "Guild KoSをインポートしますか？"
L.UI_SHARE_IMPORT_HONOR_TITLE = "Honor項目をインポートしますか？"
L.UI_SHARE_REVIEW_KOS = "この名前を確認してください。インポートするとKoSリストに追加されます。"
L.UI_SHARE_REVIEW_GUILD = "このギルドを確認してください。インポートするとGuild KoSリストに追加されます。"
L.UI_SHARE_REVIEW_HONOR = "この名前を確認してください。インポートするとHonorリストに追加されます。"
L.UI_SHARE_SELECT_ONE = "共有する項目を1つ選択してください。"
L.UI_SHARE_IMPORTED = "新しい項目を%d件インポートしました。"
L.UI_SHARE_TARGET_LABEL = "KoS対象を共有"
L.UI_SHARE_GUILD_LABEL = "KoSギルドを共有"
L.UI_SHARE_HONOR_LABEL = "Honorを共有"
L.UI_FLASH = "点滅"
L.UI_GUILD = "ギルド"
L.UI_FACTION = "陣営"
L.UI_INSTANCES = "インスタンスで通知"
L.UI_ALERTS = "KoS / ギルド"
L.UI_TARGETED_ALERTS_HEADING = "ターゲット警告"
L.UI_NEARBY_HEADING = "付近"
L.UI_LAST_SEEN = "最終確認"
L.UI_CLASS = "クラス"
L.UI_NAME = "名前"
L.UI_NEARBY_ALPHA = "付近の透明度"
L.UI_NEARBY_AUTOHIDE = "空なら自動非表示"
L.UI_DISABLE_GOBLIN_TOWNS = "ブーティベイ / ガジェッツァンでは通知を無効化"
L.SUBZONE_BOOTY_BAY = "ブーティベイ"
L.SUBZONE_GADGETZAN = "ガジェッツァン"
L.UI_NEARBY_FADE = "フェードイン/アウト"
L.UI_NEARBY_FRAME = "付近ウィンドウ"
L.UI_NEARBY_LOCK = "付近ウィンドウを固定"
L.UI_NEARBY_MINIMAL = "超ミニマル付近ウィンドウ"
L.UI_NEARBY_ROWFADE = "行ごとのフェードタイマー"
L.UI_NEARBY_ROWICONS = "行アイコン (クラス/髑髏)"
L.UI_NEARBY_SCALE = "付近ウィンドウの倍率"
L.UI_NEARBY_BACKGROUND = "付近ウィンドウの背景"
L.UI_NEARBY_NAME_FONT = "近くの名前のフォント"
L.UI_NEARBY_NAME_SIZE = "近くの名前のサイズ"
L.UI_NEARBY_MAX_ROWS = "近くの最大行数"
L.UI_OPTIONS = "オプション"

L.UI_OPTIONS_TITLE = "オプション"
L.UI_REMOVE = "削除"
L.UI_SOUND = "サウンド"
L.UI_ALERT_VOLUME = "警告音量"
L.UI_STEALTH = "ステルス検知"
L.UI_STEALTH_ADD_NEARBY = "隠密を付近リストに追加"
L.UI_STEALTH_BANNER = "中央警告バナーを表示"
L.UI_STEALTH_CHAT = "チャット通知"
L.UI_STEALTH_ENABLE = "ステルス検知を有効化"
L.UI_STEALTH_FADE = "バナーのフェード(秒)"
L.UI_STEALTH_HOLD = "バナー表示時間(秒)"
L.UI_STEALTH_SOUND = "ステルス音を再生"
L.UI_TAB_ATTACKERS = "攻撃者"
L.UI_TAB_GUILDS = "ギルド"
L.UI_TAB_PLAYERS = "プレイヤー"
L.UI_TAB_STATS = "統計"
L.UI_THROTTLE = "間隔 (秒)"
L.UI_TITLE = "即排除"
L.UI_TYPE = "種類"
L.UI_ZONE = "ゾーン"
L.UI_REMOVE_KOS = "KoS を削除"
L.UI_CLEAR_NEARBY = "付近リストをクリア"
L.UI_NEARBY_COUNT = "付近: %d"
L.UI_ADD_KOS_TARGET = "KoS 追加 (ターゲット)"
L.ERR_NO_PLAYER_TARGET = "プレイヤーをターゲットしていません。"
L.UI_BANNER_TIMING = "バナー時間設定"
L.UI_BANNER_HOLD_HELP = "警告が完全に表示されたまま維持される時間。"
L.UI_BANNER_FADE_HELP = "警告が滑らかにフェードアウトする時間。"
L.UI_LIST_PLAYERS = "プレイヤー: %s"
L.UI_LIST_GUILDS = "ギルド: %s"
L.MSG_LOADED = "読み込み完了。/kos show"
L.MSG_NEWER_VERSION = '新しい KillOnSight のバージョンを検出しました: %s'
L.MSG_CURRENT_VERSION = '現在のバージョン: %s'
L.MSG_UPDATE_HINT = '普段利用しているアドオン配布元から更新してください。'
L.MSG_VERSION = 'KillOnSight のバージョン: %s'
L.UI_NEARBY_HEADER = "名前 / レベル / 時間"
L.STEALTH_DETECTED_TITLE = "ステルスプレイヤーを検知!"
L.UI_STATS_TITLE = "敵統計"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "ギルド"
L.UI_STATS_KOS_ONLY = "KoSのみ"
L.UI_STATS_PVP_ONLY = "PvPのみ"
L.UI_STATS_RESET = "リセット"
L.UI_STATS_RESET_CONFIRM = "敵統計をリセットしますか？元に戻せません。"
L.UI_STATS_FIRSTSEEN = "初確認"
L.UI_STATS_SORT_LASTSEEN = "最終確認"
L.UI_STATS_SORT_NAME = "名前"
L.UI_STATS_SORT_SEEN = "確認回数"
L.UI_STATS_SORT_WINS = "勝利"
L.UI_STATS_SORT_LOSES = "敗北"
L.UI_STATS_SEEN = "確認回数"
L.UI_STATS_WINS = "勝"
L.UI_STATS_LOSES = "敗"
L.TT_MINIMAP_TITLE = "即排除"
L.TT_MINIMAP_LEFTCLICK = "左クリック: 開閉"
L.TT_MINIMAP_RIGHTCLICK = "右クリック: メニュー"
L.TT_ON_KOS = "KoSリストに登録"
L.TT_GUILD_KOS = "ギルド-KoS"
L.TT_LEVEL_FMT = "レベル %s"
L.UI_NEARBY_SOUND = "付近リスト音"
L.UI_ATTACKERS_TITLE = "攻撃者"

-- Notes / Spy import
L.UI_NOTE = "メモ"
L.UI_NOTE_EDIT = "メモを編集"
L.UI_NOTE_SAVE = "保存"
L.UI_NOTE_CLEAR = "クリア"
L.UI_NOTE_CANCEL = "キャンセル"
L.UI_NOTE_EMPTY = "（メモなし）"
L.UI_IMPORTSPY_NONE = "Spy のインポート完了：新しい KoS 項目はありません。"
L.UI_IMPORTSPY_RESULT = "Spy のインポート完了：%d 件追加、%d 件は登録済み。"
L.UI_NOTES = "メモ"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "近くの検知は敵のネームプレートがOFFのため制限されています。完全な検知には敵ネームプレート（インターフェース > 名前）を有効にしてください。Vキーで切り替えできます。"
L.NEARBY_DISABLED_INSTANCE = "戦場と闘技場では通常の周辺検出は無効です。戦場では簡易モードを利用できます。"
L.TT_SPEC_LOADING = "調査中…"

-- Profiles (options presets)
L.UI_PROFILES = "プロファイル"
L.UI_PROFILE_NEW = "新規"
L.UI_PROFILE_COPY = "コピー"
L.UI_PROFILE_RESET = "リセット"
L.UI_PROFILE_DELETE = "削除"

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "新しいプロファイル名を入力:"

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "通知"
L.UI_ANNOUNCE_SAY = "発言"
L.UI_ANNOUNCE_PARTY = "パーティ"
L.UI_ANNOUNCE_RAID = "レイド"
L.UI_ANNOUNCE_GUILD = "ギルド"
L.UI_ANNOUNCE_LOCAL = "ローカル防衛"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "名誉"
L.UI_ADD_HONOR = "名誉リストに追加"
L.UI_REMOVE_HONOR = "名誉リストから削除"
L.UI_ADD_GUILD_KOS = "ギルドをKoSリストに追加"
L.UI_HONOURED = "名誉"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "敵プレイヤーがあなたをターゲット中"
L.UI_TARGETED_WARNING = "敵があなたをターゲット中: %s"

-- Enemy-targeting sound selector.
L.UI_TARGET_SOUND_SELECT = "ターゲット警告音"
L.UI_TARGET_SOUND_PREVIEW = "試聴"
L.UI_TARGET_SOUND_HIGH_THREAT = "高脅威（既定）"
L.UI_TARGET_SOUND_NEARBY = "付近の検知"
L.UI_TARGET_SOUND_RADAR = "レーダースキャン"
L.UI_TARGET_SOUND_SIREN = "警告サイレン"
L.UI_TARGET_SOUND_PULSE = "ダブルパルス"
L.UI_TARGET_SOUND_CHIME = "警告チャイム"

-- Profile actions and Guild-KoS removal labels.
L.UI_PROFILE_EDIT = '編集'
L.UI_PROFILE_RENAME = 'プロフィール名を変更:'
L.UI_PROFILE_ERR_EMPTY = '名前を空欄にはできません。'
L.UI_PROFILE_ERR_EXISTS = '同じ名前のプロフィールが既に存在します。'
L.UI_PROFILE_ERR_INVALID = 'この名前は使用できません。'
L.UI_REMOVE_GUILD_KOS = 'KoSリストからギルドを削除'
L.UI_NEARBY_LAST_NAMES = "Nearbyに姓を表示"

-- Battleground Nearby Lite
L.BG_TITLE = "戦場の周辺敵"
L.BG_EMPTY = "識別された敵なし"
L.BG_MATCH = "%s — 追跡対象の敵：%s"
L.BG_ACTIVE = "戦場の簡易周辺検出が有効になりました。"
L.BG_LEFT = "戦場を退出しました。敵の識別 %d 件、追跡警告 %d 件。"
L.BG_OFF = "/kosbg on または再読み込みまで無効。"
L.BG_ON = "有効になりました。"
L.BG_COMMANDS = "コマンド：report, on, off, target, debug on/off。"

-- Legacy command messages
L.PRUNE_LABEL = "統計の整理"
L.PRUNE_ON = "有効"
L.PRUNE_OFF = "無効"
L.PRUNE_REMOVED = "削除された項目：%d"
L.SPY_IMPORT_LABEL = "Spyからインポート"
L.SPY_IMPORT_UNAVAILABLE = "Spyのインポートは利用できません。"
L.SPY_IMPORT_TIP = "KillOnSightのみ必要な場合は、インポート後にSpyを無効にできます。"
L.CMD_USAGE_LABEL = "使い方"
