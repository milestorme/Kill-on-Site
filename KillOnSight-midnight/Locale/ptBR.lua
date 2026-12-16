-- Locale/ptBR.lua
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

if not (GetLocale() == "ptBR") then return end

L.ACTIVITY = "%s por perto: %s (%s)%s"
L.ADDED_GUILD = "Guilda adicionada a %s: %s"
L.ADDED_PLAYER = "Jogador adicionado a %s: %s"
L.ADDON_PREFIX = "KILLONSIGHT"
L.CMD_HELP = "Comandos: /kos help | show | add [nome] | remove <nome> | addguild <guilda> | removeguild <guilda> | list | statsprune"
L.CMD_VERSION = '/kos version - Mostrar a versão instalada do addon.'
L.GUILD_KOS = "KoS-Guilda"
L.HIDDEN = "Oculto"
L.KOS = "KoS"
L.NOT_FOUND = "Não encontrado: %s"
L.REMOVED_GUILD = "Guilda removida: %s"
L.REMOVED_PLAYER = "Jogador removido: %s"
L.SEEN = "%s avistado por perto: %s%s"
L.SEEN_GUILD = "Guilda de %s avistada por perto: %s (%s)%s"
L.SEEN_HIDDEN = "Oculto detectado: %s"
L.UI_ADD_GUILD = "Adicionar guilda"
L.UI_ADD_KOS = "Adicionar KoS"
L.UI_ATTACKED_AT = "Atacado"
L.UI_CLEAR = "Limpar"
L.UI_CLOSE = "Fechar"
L.UI_WHATS_NEW_TITLE = "Novidades do KillOnSight %s"
L.UI_SHARE = "Compartilhar"
L.UI_SHARE_DIALOG_TITLE = "Compartilhar entrada selecionada"
L.UI_SHARE_COPY_HINT = "Pressione Ctrl+C para copiar a mensagem, cole no chat e pressione Enter."
L.UI_SHARE_IMPORT = "Importar"
L.UI_SHARE_CANCEL = "Cancelar"
L.UI_SHARE_IMPORT_KOS_TITLE = "Importar alvo KoS?"
L.UI_SHARE_IMPORT_GUILD_TITLE = "Importar Guild KoS?"
L.UI_SHARE_IMPORT_HONOR_TITLE = "Importar entrada de Honor?"
L.UI_SHARE_REVIEW_KOS = "Confira este nome. A importação o adiciona à sua lista KoS."
L.UI_SHARE_REVIEW_GUILD = "Confira esta guilda. A importação a adiciona à sua lista Guild KoS."
L.UI_SHARE_REVIEW_HONOR = "Confira este nome. A importação o adiciona à sua lista de Honor."
L.UI_SHARE_SELECT_ONE = "Selecione uma entrada para compartilhar."
L.UI_SHARE_IMPORTED = "%d novas entradas importadas."
L.UI_SHARE_TARGET_LABEL = "Compartilhar alvo KoS"
L.UI_SHARE_GUILD_LABEL = "Compartilhar Guild KoS"
L.UI_SHARE_HONOR_LABEL = "Compartilhar Honor"
L.UI_FLASH = "Piscar"
L.UI_GUILD = "Guilda"
L.UI_FACTION = "Facção"
L.UI_INSTANCES = "Notificar em instâncias"
L.UI_LAST_SEEN = "Visto por último"
L.UI_CLASS = "Classe"
L.UI_NAME = "Nome"
L.UI_NEARBY_ALPHA = "Transparência da janela"
L.UI_NEARBY_AUTOHIDE = "Ocultar automaticamente quando vazia"
L.UI_DISABLE_GOBLIN_TOWNS = "Desativar alertas em Angra do Butim / Gadgetzan"
L.SUBZONE_BOOTY_BAY = "Angra do Butim"
L.SUBZONE_GADGETZAN = "Gadgetzan"
L.UI_NEARBY_FADE = "Aparecer/desaparecer"
L.UI_NEARBY_FRAME = "Janela de próximos"
L.UI_NEARBY_LOCK = "Bloquear janela de próximos"
L.UI_NEARBY_MINIMAL = "Janela de próximos ultra-minimalista"
L.UI_NEARBY_ROWFADE = "Temporizadores de desvanecer por linha"
L.UI_NEARBY_ROWICONS = "Ícones na linha (classe/caveira)"
L.UI_NEARBY_SCALE = "Escala da janela de próximos"
L.UI_NEARBY_BACKGROUND = "Fundo (Próximos)"
L.UI_NEARBY_NAME_FONT = "Fonte dos nomes próximos"
L.UI_NEARBY_NAME_SIZE = "Tamanho da fonte dos nomes próximos"
L.UI_NEARBY_MAX_ROWS = "Máx. linhas em próximos"

L.UI_OPTIONS_TITLE = "Opções"
L.UI_SOUND = "Som"
L.UI_ALERT_VOLUME = "Volume dos alertas"
L.UI_STEALTH = "Detecção de furtividade"
L.UI_STEALTH_ADD_NEARBY = "Adicionar ocultos à lista Próximos"
L.UI_STEALTH_BANNER = "Mostrar aviso central"
L.UI_STEALTH_ENABLE = "Ativar detecção de furtividade"
L.UI_STEALTH_FADE = "Desvanecer aviso (segundos)"
L.UI_STEALTH_HOLD = "Duração do aviso (segundos)"
L.UI_STEALTH_SOUND = "Tocar som de furtividade"
L.UI_TAB_ATTACKERS = "Atacantes"
L.UI_TAB_GUILDS = "Guildas"
L.UI_TAB_PLAYERS = "Jogadores"
L.UI_TAB_STATS = "Estatísticas"
L.UI_THROTTLE = "Limite (s)"
L.UI_TITLE = "Kill on Sight"
L.UI_TYPE = "Tipo"
L.UI_ZONE = "Zona"
L.UI_REMOVE_KOS = "Remover KoS"
L.UI_CLEAR_NEARBY = "Limpar lista de proximidade"
L.UI_NEARBY_COUNT = "Perto: %d"
L.UI_ADD_KOS_TARGET = "Adicionar KoS (alvo)"
L.ERR_NO_PLAYER_TARGET = "Nenhum jogador selecionado."
L.UI_BANNER_TIMING = "Tempo do aviso"
L.UI_BANNER_HOLD_HELP = "Quanto tempo o aviso fica totalmente visível antes de desaparecer."
L.UI_BANNER_FADE_HELP = "Quanto tempo o aviso leva para desaparecer suavemente."
L.UI_LIST_PLAYERS = "Jogadores: %s"
L.UI_LIST_GUILDS = "Guildas: %s"


L.MSG_LOADED = "Carregado. Digite /kos show"
L.MSG_NEWER_VERSION = 'Foi detectada uma versão mais recente do KillOnSight: %s'
L.MSG_CURRENT_VERSION = 'Sua versão: %s'
L.MSG_UPDATE_HINT = 'Atualize pela sua fonte habitual de addons.'
L.MSG_VERSION = 'Versão do KillOnSight: %s'
L.UI_NEARBY_HEADER = "Nome / Nível / Hora"



L.STEALTH_DETECTED_TITLE = "Jogador furtivo detectado!"

L.UI_STATS_TITLE = "Estatísticas de inimigos"
L.UI_STATS_KOS_TAG = "KoS"
L.UI_TAG_KOS = "KoS"
L.UI_TAG_GUILD = "Guilda"
L.UI_STATS_KOS_ONLY = "Apenas KoS"
L.UI_STATS_PVP_ONLY = "Apenas JxJ"
L.UI_STATS_RESET = "Redefinir"
L.UI_STATS_SEEN = "Visto"
L.UI_STATS_WINS = "Vitória"
L.UI_STATS_LOSES = "Derrota"
L.UI_STATS_RESET_CONFIRM = "Redefinir estatísticas de inimigos?"
L.UI_STATS_FIRSTSEEN = "Visto pela primeira vez"
L.UI_STATS_SORT_LASTSEEN = "Visto por último"
L.UI_STATS_SORT_NAME = "Nome"
L.UI_STATS_SORT_SEEN = "Visto"
L.UI_STATS_SORT_WINS = "Vitórias"
L.UI_STATS_SORT_LOSES = "Derrotas"










-- Added/updated for new 3.0.x UI & features
L.UI_ADD = "Adicionar"
L.UI_REMOVE = "Remover"
L.UI_OPTIONS = "Opções"
L.UI_ALERT_NEW = "Alertar ao detectar um novo inimigo próximo"
L.UI_STEALTH_CHAT = "Notificação no chat"
L.UI_NEARBY_SOUND = "Som da lista de próximos"
L.UI_ALERTS = "KoS / Guilda"
L.UI_TARGETED_ALERTS_HEADING = "Alertas de alvo"
L.UI_NEARBY_HEADING = "Próximos"
L.TT_MINIMAP_TITLE = "Matar à Vista"
L.TT_MINIMAP_LEFTCLICK = "Clique esquerdo: Abrir/Fechar"
L.TT_MINIMAP_RIGHTCLICK = "Clique direito: Menu"
L.TT_ON_KOS = "Na lista KoS"
L.TT_GUILD_KOS = "KoS da guilda"
L.TT_LEVEL_FMT = "Nível %s"
L.UI_ATTACKERS_TITLE = "Atacantes"

-- Notes / Spy import
L.UI_NOTE = "Nota"
L.UI_NOTE_EDIT = "Editar nota"
L.UI_NOTE_SAVE = "Salvar"
L.UI_NOTE_CLEAR = "Limpar"
L.UI_NOTE_CANCEL = "Cancelar"
L.UI_NOTE_EMPTY = "(Sem nota)"
L.UI_IMPORTSPY_NONE = "Importação do Spy concluída: nenhuma nova entrada KoS encontrada."
L.UI_IMPORTSPY_RESULT = "Importação do Spy concluída: %d adicionadas, %d já existentes."
L.UI_NOTES = "Notas"

L.RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF = "O modo Próximos é limitado porque as Placas de Nome inimigas estão DESLIGADAS. Ative as Placas de Nome inimigas (Interface > Nomes) para detecção completa. Você pode alternar com a tecla V."
L.NEARBY_DISABLED_INSTANCE = "A proximidade normal está desativada em campos de batalha e arenas. O modo leve está disponível em campos de batalha."
L.TT_SPEC_LOADING = "Inspecionando…"

-- Profiles (options presets)
L.UI_PROFILES = "Perfis"
L.UI_PROFILE_NEW = "Novo"
L.UI_PROFILE_COPY = "Copiar"
L.UI_PROFILE_RESET = "Redefinir"
L.UI_PROFILE_DELETE = "Excluir"

-- Profiles UI
L.UI_PROFILE_NEW_NAME = "Digite um nome para o novo perfil:"

-- Nearby right-click announcements (v3.4.9)
L.UI_ANNOUNCE = "Anunciar"
L.UI_ANNOUNCE_SAY = "Dizer"
L.UI_ANNOUNCE_PARTY = "Grupo"
L.UI_ANNOUNCE_RAID = "Raide"
L.UI_ANNOUNCE_GUILD = "Guilda"
L.UI_ANNOUNCE_LOCAL = "Defesa Local"


-- Honor list and Stats actions (v3.5.1)
L.UI_TAB_HONOR = "Honra"
L.UI_ADD_HONOR = "Adicionar à lista de honra"
L.UI_REMOVE_HONOR = "Remover da lista de honra"
L.UI_ADD_GUILD_KOS = "Adicionar guilda à lista KoS"
L.UI_HONOURED = "Honrado"
L.UI_HON_TAG = "Hon"

L.UI_TARGETED_ALERT = "Inimigo mirando em você"
L.UI_TARGETED_WARNING = "INIMIGO MIRANDO EM VOCÊ: %s"

-- Enemy-targeting sound selector.
L.UI_TARGET_SOUND_SELECT = "Som de seleção como alvo"
L.UI_TARGET_SOUND_PREVIEW = "Prévia"
L.UI_TARGET_SOUND_HIGH_THREAT = "Ameaça alta (padrão)"
L.UI_TARGET_SOUND_NEARBY = "Detecção próxima"
L.UI_TARGET_SOUND_RADAR = "Varredura de radar"
L.UI_TARGET_SOUND_SIREN = "Sirene de alerta"
L.UI_TARGET_SOUND_PULSE = "Pulso duplo"
L.UI_TARGET_SOUND_CHIME = "Toque de alerta"

-- Profile actions and Guild-KoS removal labels.
L.UI_PROFILE_EDIT = 'Editar'
L.UI_PROFILE_RENAME = 'Renomear perfil:'
L.UI_PROFILE_ERR_EMPTY = 'O nome não pode ficar vazio.'
L.UI_PROFILE_ERR_EXISTS = 'Já existe um perfil com esse nome.'
L.UI_PROFILE_ERR_INVALID = 'Este nome não pode ser usado.'
L.UI_REMOVE_GUILD_KOS = 'Remover guilda da lista KoS'
L.UI_NEARBY_LAST_NAMES = "Mostrar sobrenomes no Nearby"

-- Battleground Nearby Lite
L.BG_TITLE = "Próximos no CB"
L.BG_EMPTY = "Nenhum inimigo identificado"
L.BG_MATCH = "%s — inimigo rastreado: %s"
L.BG_ACTIVE = "Modo leve de proximidade no campo de batalha ativo."
L.BG_LEFT = "Saiu do campo de batalha. %d identificações, %d alertas."
L.BG_OFF = "Desativado até /kosbg on ou recarregar."
L.BG_ON = "Ativado."
L.BG_COMMANDS = "Comandos: report, on, off, target, debug on/off."

-- Legacy command messages
L.PRUNE_LABEL = "Limpeza de estatísticas"
L.PRUNE_ON = "Ativado"
L.PRUNE_OFF = "Desativado"
L.PRUNE_REMOVED = "Entradas removidas: %d"
L.SPY_IMPORT_LABEL = "Importar do Spy"
L.SPY_IMPORT_UNAVAILABLE = "Importação do Spy indisponível."
L.SPY_IMPORT_TIP = "Você pode desativar o Spy após importar se precisar apenas do KillOnSight."
L.CMD_USAGE_LABEL = "Uso"
