-- Locale/koKR.lua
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

if not (GetLocale() == "koKR") then return end

L.ACTIVITY = "%s 근처: %s (%s)%s"
L.ADDED_GUILD = "%s에 길드 추가: %s"
L.ADDED_PLAYER = "%s에 플레이어 추가: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "명령어: /kos help | show | add [이름] | remove <이름> | addguild <길드> | removeguild <길드> | list | statsprune"
L.CMD_VERSION = '/kos version - 설치된 애드온 버전 표시.'
L.GUILD_KOS = "길드-KoS"
L.HIDDEN = "은신"
L.KOS = "KoS"
L.NOT_FOUND = "찾을 수 없음: %s"
L.REMOVED_GUILD = "길드 제거: %s"
L.REMOVED_PLAYER = "플레이어 제거: %s"
L.SEEN = "근처에서 %s 발견: %s%s"
L.SEEN_GUILD = "근처에서 %s의 길드 발견: %s (%s)%s"
L.SEEN_HIDDEN = "은신 감지: %s"
L.UI_ADD_GUILD = "길드 추가"
L.UI_ADD_KOS = "KoS 추가"
L.UI_ATTACKED_AT = "공격 받음"
L.UI_CLEAR = "지우기"
L.UI_CLOSE = "닫기"
L.UI_WHATS_NEW_TITLE = "KillOnSight %s 새로운 기능"
L.UI_SHARE = "공유"
L.UI_SHARE_DIALOG_TITLE = "선택한 항목 공유"
L.UI_SHARE_COPY_HINT = "Ctrl+C를 눌러 복사한 뒤 채팅에 붙여넣고 Enter를 누르세요."
L.UI_SHARE_IMPORT = "가져오기"
L.UI_SHARE_CANCEL = "취소"
L.UI_SHARE_IMPORT_KOS_TITLE = "KoS 대상자를 가져올까요?"
L.UI_SHARE_IMPORT_GUILD_TITLE = "Guild KoS를 가져올까요?"
L.UI_SHARE_IMPORT_HONOR_TITLE = "명예 목록 항목을 가져올까요?"
L.UI_SHARE_REVIEW_KOS = "이 이름을 확인하세요. 가져오면 KoS 목록에 추가됩니다."
L.UI_SHARE_REVIEW_GUILD = "이 길드를 확인하세요. 가져오면 Guild KoS 목록에 추가됩니다."
L.UI_SHARE_REVIEW_HONOR = "이 이름을 확인하세요. 가져오면 명예 목록에 추가됩니다."
L.UI_SHARE_SELECT_ONE = "공유할 항목 하나를 선택하세요."
L.UI_SHARE_IMPORTED = "새 항목 %d개를 가져왔습니다."
L.UI_SHARE_TARGET_LABEL = "KoS 대상 공유"
L.UI_SHARE_GUILD_LABEL = "KoS 길드 공유"
L.UI_SHARE_HONOR_LABEL = "명예 목록 공유"
L.UI_FLASH = "점멸"
L.UI_GUILD = "길드"
L.UI_FACTION = "진영"
L.UI_INSTANCES = "인스턴스에서 알림"
L.UI_LAST_SEEN = "마지막 목격"
L.UI_CLASS = "직업"
L.UI_NAME = "이름"
L.UI_NEARBY_ALPHA = "근처 투명도"
L.UI_NEARBY_AUTOHIDE = "비어 있으면 자동 숨김"
L.UI_DISABLE_GOBLIN_TOWNS = "무법항 / 가젯잔에서 알림 끄기"
L.SUBZONE_BOOTY_BAY = "무법항"
L.SUBZONE_GADGETZAN = "가젯잔"
L.UI_NEARBY_FADE = "페이드 인/아웃"
L.UI_NEARBY_FRAME = "근처 창"
L.UI_NEARBY_LOCK = "근처 창 잠금"
L.UI_NEARBY_MINIMAL = "초미니 근처 창"
L.UI_NEARBY_ROWFADE = "행별 페이드 타이머"
L.UI_NEARBY_ROWICONS = "행 아이콘 (직업/해골)"
L.UI_NEARBY_SCALE = "근처 창 크기"
L.UI_NEARBY_BACKGROUND = "근처 배경"
L.UI_NEARBY_NAME_FONT = "근처 이름 글꼴"
L.UI_NEARBY_NAME_SIZE = "근처 이름 크기"
L.UI_NEARBY_MAX_ROWS = "근처 최대 행 수"

L.UI_OPTIONS_TITLE = "옵션"
L.UI_SOUND = "소리"
L.UI_ALERT_VOLUME = "경고 음량"
L.UI_STEALTH = "은신 감지"
L.UI_STEALTH_ADD_NEARBY = "은신자를 근처 목록에 추가"
L.UI_STEALTH_BANNER = "중앙 경고 배너 표시"
L.UI_STEALTH_ENABLE = "은신 감지 사용"
L.UI_STEALTH_FADE = "배너 페이드 (초)"
L.UI_STEALTH_HOLD = "배너 유지 (초)"
L.UI_STEALTH_SOUND = "은신 소리 재생"
L.UI_TAB_ATTACKERS = "공격자"
L.UI_TAB_GUILDS = "길드"
L.UI_TAB_PLAYERS = "플레이어"
L.UI_TAB_STATS = "통계"
L.UI_THROTTLE = "제한 (초)"
L.UI_TITLE = "Kill on Sight"
L.UI_TYPE = "유형"
L.UI_ZONE = "지역"
L.UI_REMOVE_KOS = "KoS 제거"
L.UI_CLEAR_NEARBY = "근처 목록 비우기"
L.UI_NEARBY_COUNT = "근처: %d"
L.UI_ADD_KOS_TARGET = "KoS 추가(대상)"
L.ERR_NO_PLAYER_TARGET = "대상 플레이어가 없습니다."
L.UI_BANNER_TIMING = "배너 시간"
L.UI_BANNER_HOLD_HELP = "사라지기 전에 경고가 완전히 보이는 시간입니다."
L.UI_BANNER_FADE_HELP = "경고가 부드럽게 사라지는 데 걸리는 시간입니다."
L.UI_LIST_PLAYERS = "플레이어: %s"
L.UI_LIST_GUILDS = "길드: %s"


L.MSG_LOADED = "로드됨. /kos show 입력"
L.MSG_NEWER_VERSION = '더 새로운 KillOnSight 버전을 확인했습니다: %s'
L.MSG_CURRENT_VERSION = '현재 버전: %s'
L.MSG_UPDATE_HINT = '평소 이용하는 애드온 배포처에서 업데이트하세요.'
L.MSG_VERSION = 'KillOnSight 버전: %s'
L.UI_NEARBY_HEADER = "이름 / 레벨 / 시간"



L.STEALTH_DETECTED_TITLE = "은신 플레이어 감지!"

L.UI_STATS_TITLE = "적 통계"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "길드"
L.UI_STATS_KOS_ONLY = "KoS만"
L.UI_STATS_PVP_ONLY = "PvP만"
L.UI_STATS_RESET = "초기화"
L.UI_STATS_SEEN = "목격"
L.UI_STATS_WINS = "승리"
L.UI_STATS_LOSES = "패배"
L.UI_STATS_RESET_CONFIRM = "적 통계를 초기화할까요?"
L.UI_STATS_FIRSTSEEN = "최초 목격"
L.UI_STATS_SORT_LASTSEEN = "마지막 목격"
L.UI_STATS_SORT_NAME = "이름"
L.UI_STATS_SORT_SEEN = "목격"
L.UI_STATS_SORT_WINS = "승리"
L.UI_STATS_SORT_LOSES = "패배"










-- Added/updated for new 3.0.x UI & features
L.UI_ADD = "추가"
L.UI_REMOVE = "제거"
L.UI_OPTIONS = "옵션"
L.UI_ALERT_NEW = "근처에 새로운 적이 나타나면 알림"
L.UI_STEALTH_CHAT = "채팅 알림"
L.UI_NEARBY_SOUND = "근처 목록 소리"
L.UI_ALERTS = "KoS / 길드"
L.UI_TARGETED_ALERTS_HEADING = "대상 지정 알림"
L.UI_NEARBY_HEADING = "근처"
L.TT_MINIMAP_TITLE = "Kill on Sight"
L.TT_MINIMAP_LEFTCLICK = "왼쪽 클릭: 열기/닫기"
L.TT_MINIMAP_RIGHTCLICK = "오른쪽 클릭: 메뉴"
L.TT_ON_KOS = "KoS 목록에 있음"
L.TT_GUILD_KOS = "길드 KoS"
L.TT_LEVEL_FMT = "레벨 %s"
L.UI_ATTACKERS_TITLE = "공격자"

-- Notes / Spy import
L.UI_NOTE = "메모"
L.UI_NOTE_EDIT = "메모 편집"
L.UI_NOTE_SAVE = "저장"
L.UI_NOTE_CLEAR = "지우기"
L.UI_NOTE_CANCEL = "취소"
L.UI_NOTE_EMPTY = "(메모 없음)"
L.UI_IMPORTSPY_NONE = "Spy 가져오기 완료: 새로운 KoS 항목이 없습니다."
L.UI_IMPORTSPY_RESULT = "Spy 가져오기 완료: %d개 추가, %d개 기존 항목."
L.UI_NOTES = "메모"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "근처 감지는 적 이름표가 꺼져 있어 제한됩니다. 전체 감지를 위해 적 이름표(인터페이스 > 이름)를 켜세요. V 키로 토글할 수 있습니다."
L.NEARBY_DISABLED_INSTANCE = "전장과 투기장에서는 일반 주변 감지가 비활성화됩니다. 전장에서는 간편 모드를 사용할 수 있습니다."
L.TT_SPEC_LOADING = "살펴보는 중…"

-- Profiles (options presets)
L.UI_PROFILES = "프로필"
L.UI_PROFILE_NEW = "새로 만들기"
L.UI_PROFILE_COPY = "복사"
L.UI_PROFILE_RESET = "초기화"
L.UI_PROFILE_DELETE = "삭제"

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "새 프로필 이름을 입력하세요:"

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "알리기"
L.UI_ANNOUNCE_SAY = "일반 대화"
L.UI_ANNOUNCE_PARTY = "파티"
L.UI_ANNOUNCE_RAID = "공격대"
L.UI_ANNOUNCE_GUILD = "길드"
L.UI_ANNOUNCE_LOCAL = "지역 방어"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "명예"
L.UI_ADD_HONOR = "명예 목록에 추가"
L.UI_REMOVE_HONOR = "명예 목록에서 제거"
L.UI_ADD_GUILD_KOS = "길드를 KoS 목록에 추가"
L.UI_HONOURED = "명예"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "적 플레이어가 나를 대상으로 지정"
L.UI_TARGETED_WARNING = "적이 나를 대상으로 지정: %s"

-- Enemy-targeting sound selector.
L.UI_TARGET_SOUND_SELECT = "대상 지정 경고음"
L.UI_TARGET_SOUND_PREVIEW = "미리 듣기"
L.UI_TARGET_SOUND_HIGH_THREAT = "높은 위협 (기본값)"
L.UI_TARGET_SOUND_NEARBY = "주변 감지"
L.UI_TARGET_SOUND_RADAR = "레이더 탐색"
L.UI_TARGET_SOUND_SIREN = "경고 사이렌"
L.UI_TARGET_SOUND_PULSE = "이중 펄스"
L.UI_TARGET_SOUND_CHIME = "경고 차임"

-- Profile actions and Guild-KoS removal labels.
L.UI_PROFILE_EDIT = '편집'
L.UI_PROFILE_RENAME = '프로필 이름 변경:'
L.UI_PROFILE_ERR_EMPTY = '이름은 비워 둘 수 없습니다.'
L.UI_PROFILE_ERR_EXISTS = '같은 이름의 프로필이 이미 있습니다.'
L.UI_PROFILE_ERR_INVALID = '이 이름은 사용할 수 없습니다.'
L.UI_REMOVE_GUILD_KOS = 'KoS 목록에서 길드 제거'
L.UI_NEARBY_LAST_NAMES = "Nearby에 성 표시"

-- Battleground Nearby Lite
L.BG_TITLE = "전장 주변 적"
L.BG_EMPTY = "식별된 적 없음"
L.BG_MATCH = "%s — 추적 중인 적: %s"
L.BG_ACTIVE = "전장 간편 주변 감지 활성화."
L.BG_LEFT = "전장 퇴장. 적 식별 %d회, 추적 경고 %d회."
L.BG_OFF = "/kosbg on 또는 재접속 전까지 비활성화."
L.BG_ON = "활성화됨."
L.BG_COMMANDS = "명령어: report, on, off, target, debug on/off."

-- Legacy command messages
L.PRUNE_LABEL = "통계 정리"
L.PRUNE_ON = "활성화"
L.PRUNE_OFF = "비활성화"
L.PRUNE_REMOVED = "삭제된 항목: %d"
L.SPY_IMPORT_LABEL = "Spy에서 가져오기"
L.SPY_IMPORT_UNAVAILABLE = "Spy 가져오기를 사용할 수 없습니다."
L.SPY_IMPORT_TIP = "KillOnSight만 필요하면 가져온 후 Spy를 비활성화할 수 있습니다."
L.CMD_USAGE_LABEL = "사용법"
