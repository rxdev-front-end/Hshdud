--[[
    STARLING MENU v1.0
    Abas: Visuais | Aimbot | Movimento | Info | Config
    Universal: funciona em qualquer jogo que use Players/Characters.
    Todo o desenho (ESP, FOV, linhas) e feito com elementos de interface,
    sem Drawing API, entao roda em qualquer executor.
]]

local cloneref = cloneref or function(inst) return inst end

local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local TweenService = cloneref(game:GetService("TweenService"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local StarterGui = cloneref(game:GetService("StarterGui"))
local HttpService = cloneref(game:GetService("HttpService"))

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local env = (getgenv and getgenv()) or _G
if env.StarlingUnload then pcall(env.StarlingUnload) end
if env.AzureUnload then pcall(env.AzureUnload) end

local WIN_W, WIN_H, SIDE_W = 620, 430, 156
local BIND_NAME = "StarlingAim"
local CFG_FOLDER = "StarlingMenu"
local CFG_FILE = CFG_FOLDER .. "/default.json"

----------------------------------------------------------------------
-- Configuracoes
----------------------------------------------------------------------
local S = {
    -- ESP
    Enabled = true,
    TeamCheck = false,
    MaxDistance = 2000,
    RGBSpeed = 4,

    Box = true,
    BoxColor = Color3.fromRGB(45, 108, 246),
    BoxRGB = false,

    Tracer = false,
    TracerColor = Color3.fromRGB(0, 190, 230),
    TracerRGB = false,

    Skeleton = false,
    SkeletonColor = Color3.fromRGB(255, 255, 255),
    SkeletonRGB = false,

    Chams = false,
    ChamsFill = Color3.fromRGB(45, 108, 246),
    ChamsOutline = Color3.fromRGB(255, 255, 255),
    ChamsTransparency = 60,
    ChamsRGB = false,

    Name = true,
    NameColor = Color3.fromRGB(255, 255, 255),
    NameRGB = false,

    Distance = true,
    DistanceColor = Color3.fromRGB(190, 215, 255),
    DistanceRGB = false,

    Health = true,
    HealthColor = Color3.fromRGB(60, 220, 120),
    HealthGradient = true,
    HealthRGB = false,

    HealthText = false,
    Weapon = false,
    WeaponColor = Color3.fromRGB(255, 205, 90),
    WeaponRGB = false,

    ShowNPCs = false,
    ItemESP = false,
    ItemColor = Color3.fromRGB(250, 200, 40),
    ItemRGB = false,
    ItemMaxDist = 400,

    Radar = false,
    RadarSize = 150,
    RadarRange = 200,
    EnemyCount = false,
    NearRange = 100,
    LookAlert = false,

    Fullbright = false,
    NoFog = false,
    CamFov = false,
    CamFovValue = 70,
    Zoom = false,
    ZoomKey = "Z",
    ZoomFov = 20,

    -- Movimento
    Speed = false,
    SpeedValue = 40,
    Fly = false,
    FlyKey = "None",
    FlySpeed = 60,
    Noclip = false,
    NoclipKey = "None",
    InfJump = false,
    AntiAFK = false,

    -- Aimbot
    Aimbot = false,
    AimMode = "Shoot",         -- Always | Shoot | Aim
    AimPart = "Head",          -- Head | Neck | Chest | Auto
    AimKey = "None",
    AimSmooth = 15,
    AimPrediction = 0,
    AimMaxDist = 1500,
    AimNPCs = false,
    AimMethod = "Camera",      -- Camera | Mouse
    AimNearest = false,
    AimSticky = true,
    AimWallCheck = true,
    AimTeamCheck = true,
    AimPauseOnMenu = true,

    FovVisible = true,
    FovColor = Color3.fromRGB(255, 255, 255),
    FovRGB = false,
    FovSize = 150,
    FovFilled = false,
    FovThickness = 1.5,
    FovOrigin = "Auto",        -- Auto | Center | Mouse

    TargetLine = false,
    TargetLineColor = Color3.fromRGB(240, 60, 80),
    TargetLineRGB = false,

    Hitbox = false,
    HitboxSize = 6,
    HitboxOpacity = 35,
    HitboxColor = Color3.fromRGB(240, 60, 80),
    HitboxRGB = false,

    -- Menu
    Language = "pt",
    Dark = false,
    AccentColor = Color3.fromRGB(45, 108, 246),
    MenuScale = 100,
    Notifications = true,
    MenuKey = "RightShift",
}

local DEFAULTS = {}
for k, v in pairs(S) do DEFAULTS[k] = v end

-- Cabecas modificadas pelo hitbox (chave fraca: some sozinho quando o objeto morre)
local HB = { orig = setmetatable({}, { __mode = "k" }) }

----------------------------------------------------------------------
-- Idiomas
----------------------------------------------------------------------
local STR = {}
local function def(key, pt, en, es)
    STR[key] = { pt = pt, en = en, es = es }
end

def("tab_visuals", "Visuais", "Visuals", "Visuales")
def("tab_aimbot", "Aimbot", "Aimbot", "Aimbot")
def("tab_config", "Configurações", "Settings", "Ajustes")
def("desc_visuals", "Ligue os ESPs e escolha as cores", "Toggle ESPs and pick colors", "Activa los ESP y elige colores")
def("desc_aimbot", "Mira, FOV, alvo e hitbox", "Aim, FOV, target and hitbox", "Puntería, FOV, objetivo y hitbox")
def("desc_config", "Idioma, tema, teclas e perfil", "Language, theme, keys and profile", "Idioma, tema, teclas y perfil")
def("unload", "Bypass", "Bypass", "Bypass")
def("unload_confirm", "Clique p/ confirmar", "Click to confirm", "Clic para confirmar")

def("sec_general", "GERAL", "GENERAL", "GENERAL")
def("sec_visuals", "VISUAIS", "VISUALS", "VISUALES")
def("sec_aimbot", "AIMBOT", "AIMBOT", "AIMBOT")
def("sec_targeting", "SELEÇÃO DE ALVO", "TARGETING", "SELECCIÓN DE OBJETIVO")
def("sec_fov", "CÍRCULO DE FOV", "FOV CIRCLE", "CÍRCULO DE FOV")
def("sec_hitbox", "HITBOX", "HITBOX", "HITBOX")
def("sec_language", "IDIOMA", "LANGUAGE", "IDIOMA")
def("sec_appearance", "APARÊNCIA", "APPEARANCE", "APARIENCIA")
def("sec_keys", "TECLAS", "KEYBINDS", "TECLAS")
def("sec_profile", "PERFIL", "PROFILE", "PERFIL")
def("sec_about", "SOBRE", "ABOUT", "ACERCA DE")

def("esp_enable", "Ativar ESP", "Enable ESP", "Activar ESP")
def("esp_team", "Ignorar meu time", "Ignore my team", "Ignorar mi equipo")
def("esp_maxdist", "Distância máxima", "Max distance", "Distancia máxima")
def("rgb_speed", "Velocidade do RGB", "RGB speed", "Velocidad RGB")
def("esp_box", "ESP Box", "ESP Box", "ESP Caja")
def("esp_tracer", "ESP Linha", "ESP Tracer", "ESP Líneas")
def("esp_skeleton", "ESP Esqueleto", "ESP Skeleton", "ESP Esqueleto")
def("esp_chams", "ESP Chams", "ESP Chams", "ESP Chams")
def("chams_transp", "Transparência do Chams", "Chams transparency", "Transparencia de Chams")
def("esp_name", "ESP Nome", "ESP Name", "ESP Nombre")
def("esp_dist", "ESP Distância", "ESP Distance", "ESP Distancia")
def("esp_health", "ESP Vida", "ESP Health", "ESP Vida")
def("health_grad", "Vida em gradiente", "Health gradient", "Vida en degradado")

def("tab_move", "Movimento", "Movement", "Movimiento")
def("desc_move", "Speed, fly, noclip, teleporte e AFK", "Speed, fly, noclip, teleport and AFK", "Speed, fly, noclip, teletransporte y AFK")
def("sec_extra_esp", "EXTRAS DO ESP", "ESP EXTRAS", "EXTRAS DEL ESP")
def("sec_world", "MUNDO E CÂMERA", "WORLD AND CAMERA", "MUNDO Y CÁMARA")
def("sec_radar", "RADAR E ALERTAS", "RADAR AND ALERTS", "RADAR Y ALERTAS")
def("sec_move", "MOVIMENTO", "MOVEMENT", "MOVIMIENTO")
def("sec_tp", "TELEPORTE", "TELEPORT", "TELETRANSPORTE")
def("sec_misc", "OUTROS", "MISC", "OTROS")

def("esp_hptext", "Vida em texto", "Health text", "Vida en texto")
def("esp_weapon", "Arma na mão", "Held weapon", "Arma en mano")
def("esp_npcs", "ESP de NPCs", "NPC ESP", "ESP de NPCs")
def("esp_items", "ESP de itens", "Item ESP", "ESP de objetos")
def("item_dist", "Distância dos itens", "Item distance", "Distancia de objetos")
def("radar", "Radar 2D", "2D radar", "Radar 2D")
def("radar_size", "Tamanho do radar", "Radar size", "Tamaño del radar")
def("radar_range", "Alcance do radar", "Radar range", "Alcance del radar")
def("enemy_count", "Contagem de inimigos perto", "Nearby enemy count", "Conteo de enemigos cerca")
def("near_range", "Raio da contagem", "Count radius", "Radio del conteo")
def("look_alert", "Alerta: inimigo te olhando", "Alert: enemy looking at you", "Alerta: enemigo mirándote")
def("fullbright", "Fullbright", "Fullbright", "Fullbright")
def("nofog", "Sem neblina", "No fog", "Sin niebla")
def("cam_fov", "Mudar FOV da câmera", "Change camera FOV", "Cambiar FOV de cámara")
def("cam_fov_val", "FOV da câmera", "Camera FOV", "FOV de cámara")
def("zoom", "Zoom (segurar tecla)", "Zoom (hold key)", "Zoom (mantener tecla)")
def("zoom_key", "Tecla do zoom", "Zoom key", "Tecla del zoom")
def("zoom_fov", "FOV do zoom", "Zoom FOV", "FOV del zoom")

def("aim_npcs", "Mirar em NPCs", "Target NPCs", "Apuntar a NPCs")
def("aim_method", "Método de mira", "Aim method", "Método de puntería")
def("opt_cam", "Câmera", "Camera", "Cámara")
def("opt_mousemove", "Mouse", "Mouse", "Ratón")

def("speed", "Speed", "Speed", "Speed")
def("speed_val", "Velocidade", "Speed value", "Velocidad")
def("fly", "Fly", "Fly", "Fly")
def("fly_key", "Tecla do fly", "Fly key", "Tecla del fly")
def("fly_speed", "Velocidade do fly", "Fly speed", "Velocidad del fly")
def("noclip", "Noclip", "Noclip", "Noclip")
def("noclip_key", "Tecla do noclip", "Noclip key", "Tecla del noclip")
def("infjump", "Pulo infinito", "Infinite jump", "Salto infinito")
def("antiafk", "Anti-AFK", "Anti-AFK", "Anti-AFK")
def("tp_player", "Jogador", "Player", "Jugador")
def("btn_tp", "Ir", "Go", "Ir")
def("tp_none", "Nenhum jogador", "No players", "Sin jugadores")

def("n_tp_ok", "Teleportado", "Teleported", "Teletransportado")
def("n_tp_fail", "Jogador indisponível", "Player unavailable", "Jugador no disponible")
def("hud_enemies", "Inimigos perto: %d", "Enemies nearby: %d", "Enemigos cerca: %d")
def("hud_looking", "%s está te olhando", "%s is looking at you", "%s te está mirando")

def("aim_enable", "Ativar Aimbot", "Enable Aimbot", "Activar Aimbot")
def("aim_mode", "Modo de ativação", "Activation mode", "Modo de activación")
def("opt_always", "Sempre", "Always", "Siempre")
def("opt_shoot", "Ao atirar", "On shoot", "Al disparar")
def("opt_rmb", "Botão direito", "Right click", "Clic derecho")
def("aim_part", "Parte do corpo", "Target part", "Parte del cuerpo")
def("opt_head", "Cabeça", "Head", "Cabeza")
def("opt_neck", "Pescoço", "Neck", "Cuello")
def("opt_chest", "Peito", "Chest", "Pecho")
def("opt_auto", "Auto", "Auto", "Auto")
def("aim_key", "Tecla liga/desliga", "Toggle key", "Tecla de activación")
def("aim_smooth", "Suavidade", "Smoothness", "Suavidad")
def("aim_pred", "Predição de movimento", "Movement prediction", "Predicción de movimiento")
def("aim_maxdist", "Distância máx. do alvo", "Max target distance", "Distancia máx. objetivo")
def("aim_nearest", "Sempre o mais próximo", "Always nearest", "Siempre el más cercano")
def("aim_sticky", "Manter alvo travado", "Sticky target", "Mantener objetivo")
def("aim_wall", "Checar paredes", "Wall check", "Comprobar paredes")
def("aim_pause", "Pausar com menu aberto", "Pause while menu open", "Pausar con menú abierto")
def("fov_show", "Mostrar FOV", "Show FOV", "Mostrar FOV")
def("fov_size", "Tamanho do FOV", "FOV size", "Tamaño del FOV")
def("fov_fill", "Preencher FOV", "Fill FOV", "Rellenar FOV")
def("fov_thick", "Espessura da borda", "Outline thickness", "Grosor del borde")
def("fov_origin", "Origem do FOV", "FOV origin", "Origen del FOV")
def("opt_auto_origin", "Auto", "Auto", "Auto")
def("opt_center", "Centro da tela", "Screen center", "Centro de pantalla")
def("opt_mouse", "Mouse", "Mouse", "Ratón")
def("aim_line", "Linha até o alvo", "Line to target", "Línea al objetivo")
def("hb_enable", "Aumentar hitbox da cabeça", "Expand head hitbox", "Ampliar hitbox de cabeza")
def("hb_size", "Tamanho da hitbox", "Hitbox size", "Tamaño de hitbox")
def("hb_opacity", "Opacidade da hitbox", "Hitbox opacity", "Opacidad de hitbox")

def("lang_label", "Idioma do menu", "Menu language", "Idioma del menú")
def("theme", "Tema", "Theme", "Tema")
def("opt_light", "Claro", "Light", "Claro")
def("opt_dark", "Escuro", "Dark", "Oscuro")
def("accent", "Cor do menu", "Menu color", "Color del menú")
def("accent_presets", "Cores rápidas", "Quick colors", "Colores rápidos")
def("ui_scale", "Escala do menu", "Menu scale", "Escala del menú")
def("notifs", "Notificações", "Notifications", "Notificaciones")
def("key_menu", "Tecla do menu", "Menu key", "Tecla del menú")
def("profile", "Configuração", "Config", "Configuración")
def("btn_save", "Salvar", "Save", "Guardar")
def("btn_load", "Carregar", "Load", "Cargar")
def("btn_reset", "Resetar", "Reset", "Restablecer")
def("press_key", "Pressione...", "Press...", "Pulsa...")
def("none", "Nenhuma", "None", "Ninguna")
def("about_text",
    "Starling Menu v1.0 · Universal: funciona em qualquer jogo com jogadores. A hitbox altera a cabeça apenas no seu cliente; o efeito depende de como o jogo valida os acertos. Salve a configuração para ela carregar sozinha ao iniciar.",
    "Starling Menu v1.0 · Universal: works in any game with players. The hitbox only changes heads on your client; the effect depends on how the game validates hits. Save your config to auto-load it on start.",
    "Starling Menu v1.0 · Universal: funciona en cualquier juego con jugadores. La hitbox solo cambia las cabezas en tu cliente; el efecto depende de cómo el juego valide los impactos. Guarda tu configuración para cargarla al iniciar.")

def("n_aim_on", "Aimbot ligado", "Aimbot enabled", "Aimbot activado")
def("n_aim_off", "Aimbot desligado", "Aimbot disabled", "Aimbot desactivado")
def("n_saved", "Configuração salva", "Config saved", "Configuración guardada")
def("n_loaded", "Configuração carregada", "Config loaded", "Configuración cargada")
def("n_nofile", "Nenhuma configuração salva", "No saved config", "No hay configuración guardada")
def("n_nofs", "Executor sem suporte a arquivos", "Executor has no file support", "El ejecutor no soporta archivos")
def("n_reset", "Valores padrão restaurados", "Defaults restored", "Valores restaurados")
def("n_welcome", "Starling Menu carregado", "Starling Menu loaded", "Starling Menu cargado")
def("n_hidden", "Painel oculto. Toque 2x com 3 dedos para abrir", "Panel hidden. Double-tap with 3 fingers to open", "Panel oculto. Toca 2 veces con 3 dedos para abrir")
def("n_copied", "Key copiada", "Key copied", "Key copiada")
def("n_nocopy", "Não foi possível copiar", "Could not copy", "No se pudo copiar")

def("tab_info", "Info", "Info", "Info")
def("desc_info", "Conta, key e sessão", "Account, key and session", "Cuenta, key y sesión")
def("sec_account", "CONTA ROBLOX", "ROBLOX ACCOUNT", "CUENTA ROBLOX")
def("sec_key", "KEY / LICENÇA", "KEY / LICENSE", "KEY / LICENCIA")
def("sec_session", "SESSÃO", "SESSION", "SESIÓN")
def("info_age_fmt", "Conta: %d dias", "Account: %d days", "Cuenta: %d días")
def("key_status", "Status", "Status", "Estado")
def("key_value", "Key", "Key", "Key")
def("key_plan", "Plano", "Plan", "Plan")
def("key_left", "TEMPO RESTANTE", "TIME LEFT", "TIEMPO RESTANTE")
def("key_expdate", "Expira em", "Expires on", "Expira el")
def("key_active", "ATIVA", "ACTIVE", "ACTIVA")
def("key_expired", "EXPIRADA", "EXPIRED", "EXPIRADA")
def("key_lifetime", "VITALÍCIA", "LIFETIME", "VITALICIA")
def("key_none", "SEM KEY", "NO KEY", "SIN KEY")
def("key_never", "Nunca", "Never", "Nunca")
def("btn_show", "Mostrar", "Show", "Mostrar")
def("btn_hide", "Ocultar", "Hide", "Ocultar")
def("btn_copy", "Copiar", "Copy", "Copiar")
def("sess_game", "Jogo", "Game", "Juego")
def("sess_place", "Place ID", "Place ID", "Place ID")
def("sess_server", "Servidor", "Server", "Servidor")
def("sess_players", "Jogadores", "Players", "Jugadores")
def("sess_ping", "Ping", "Ping", "Ping")
def("sess_fps", "FPS", "FPS", "FPS")
def("sess_exec", "Executor", "Executor", "Ejecutor")

local function T(key, ...)
    local e = STR[key]
    local s = e and (e[S.Language] or e.en) or key
    if select("#", ...) > 0 then return string.format(s, ...) end
    return s
end

local locs = {}
local function applyLoc(entry)
    local args = entry.args and entry.args() or nil
    entry.inst[entry.prop] = args and T(entry.key, table.unpack(args)) or T(entry.key)
end
local function localize(inst, key, args, prop)
    local entry = { inst = inst, key = key, args = args, prop = prop or "Text" }
    locs[#locs + 1] = entry
    applyLoc(entry)
    return entry
end

----------------------------------------------------------------------
-- Tema (claro/escuro + cor de destaque, atualizado ao vivo)
----------------------------------------------------------------------
local Theme = {}
local themed = {}
local refreshers = {}

local function buildTheme()
    local acc = S.AccentColor
    if S.Dark then
        Theme.Background = Color3.fromRGB(13, 15, 21)
        Theme.Panel = Color3.fromRGB(19, 22, 30)
        Theme.Row = Color3.fromRGB(25, 29, 39)
        Theme.RowStroke = Color3.fromRGB(37, 43, 57)
        Theme.Text = Color3.fromRGB(236, 240, 248)
        Theme.SubText = Color3.fromRGB(139, 149, 170)
        Theme.Off = Color3.fromRGB(58, 66, 84)
        Theme.Chip = Color3.fromRGB(35, 40, 54)
        Theme.Track = Color3.fromRGB(41, 47, 63)
        Theme.Line = Color3.fromRGB(33, 38, 51)
        Theme.Border = Color3.fromRGB(44, 51, 68)
        Theme.RowHover = Color3.fromRGB(32, 37, 50):Lerp(acc, 0.10)
        Theme.AccentSoft = Color3.fromRGB(25, 29, 39):Lerp(acc, 0.24)
        Theme.DangerSoft = Color3.fromRGB(58, 28, 34)
        Theme.DangerHover = Color3.fromRGB(76, 33, 41)
    else
        Theme.Background = Color3.fromRGB(244, 246, 251)
        Theme.Panel = Color3.fromRGB(255, 255, 255)
        Theme.Row = Color3.fromRGB(255, 255, 255)
        Theme.RowStroke = Color3.fromRGB(223, 230, 241)
        Theme.Text = Color3.fromRGB(17, 24, 39)
        Theme.SubText = Color3.fromRGB(100, 112, 135)
        Theme.Off = Color3.fromRGB(196, 205, 220)
        Theme.Chip = Color3.fromRGB(236, 240, 247)
        Theme.Track = Color3.fromRGB(222, 229, 241)
        Theme.Line = Color3.fromRGB(228, 233, 242)
        Theme.Border = Color3.fromRGB(210, 218, 232)
        Theme.RowHover = Color3.new(1, 1, 1):Lerp(acc, 0.07)
        Theme.AccentSoft = Color3.new(1, 1, 1):Lerp(acc, 0.13)
        Theme.DangerSoft = Color3.fromRGB(254, 238, 240)
        Theme.DangerHover = Color3.fromRGB(252, 224, 228)
    end
    Theme.Accent = acc
    local lum = 0.299 * acc.R + 0.587 * acc.G + 0.114 * acc.B
    Theme.OnAccent = lum > 0.62 and Color3.fromRGB(17, 24, 39) or Color3.new(1, 1, 1)
end
buildTheme()

local function bind(inst, map)
    for prop, key in pairs(map) do
        themed[#themed + 1] = { inst, prop, key }
        inst[prop] = Theme[key]
    end
end

local refreshTabs -- definido junto das abas

local function applyTheme()
    buildTheme()
    for i = 1, #themed do
        local t = themed[i]
        t[1][t[2]] = Theme[t[3]]
    end
    if refreshTabs then refreshTabs() end
    for _, fn in ipairs(refreshers) do pcall(fn) end
end

local function applyLanguage()
    for _, e in ipairs(locs) do applyLoc(e) end
    for _, fn in ipairs(refreshers) do pcall(fn) end
end

local themeQueued = false
local function queueTheme()
    if themeQueued then return end
    themeQueued = true
    task.defer(function()
        themeQueued = false
        applyTheme()
    end)
end

local connections = {}
local function track(conn)
    connections[#connections + 1] = conn
    return conn
end

track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = workspace.CurrentCamera
end))

local function getRainbow()
    return Color3.fromHSV((os.clock() * S.RGBSpeed * 0.1) % 1, 0.85, 1)
end

----------------------------------------------------------------------
-- Helpers de UI
----------------------------------------------------------------------
local function create(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" and k ~= "Bind" and k ~= "Loc" then inst[k] = v end
    end
    if props.Bind then bind(inst, props.Bind) end
    if props.Loc then localize(inst, props.Loc) end
    if children then
        for _, child in ipairs(children) do child.Parent = inst end
    end
    if props.Parent then inst.Parent = props.Parent end
    return inst
end

local function corner(radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function stroke(color, thickness, transparency)
    local props = { Thickness = thickness or 1, Transparency = transparency or 0 }
    if type(color) == "string" then
        props.Bind = { Color = color }
    else
        props.Color = color
    end
    return create("UIStroke", props)
end

local function tween(inst, time, props, style, dir)
    local t = TweenService:Create(
        inst,
        TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

local function newLabel(props)
    props.BackgroundTransparency = 1
    props.Font = props.Font or Enum.Font.GothamMedium
    props.TextSize = props.TextSize or 14
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    props.TextTruncate = props.TextTruncate or Enum.TextTruncate.AtEnd
    local colorKey = props.Color or "Text"
    props.Color = nil
    if not props.TextColor3 then
        props.Bind = props.Bind or {}
        props.Bind.TextColor3 = colorKey
    end
    return create("TextLabel", props)
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function inside(obj, p)
    if not obj then return false end
    local a, s = obj.AbsolutePosition, obj.AbsoluteSize
    return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
end

local function mount(g)
    local parent
    if gethui then
        local ok, res = pcall(gethui)
        if ok then parent = res end
    end
    parent = parent or CoreGui
    local ok = pcall(function() g.Parent = parent end)
    if not ok or not g.Parent then
        g.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
end

local function setLine(frame, a, b, thickness)
    local delta = b - a
    frame.Size = UDim2.fromOffset(math.max(delta.Magnitude, 1), thickness)
    frame.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
    frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
end

local swatches = {}
local function updateSwatches()
    local rainbow = getRainbow()
    for _, sw in ipairs(swatches) do
        sw.btn.BackgroundColor3 = (sw.rgbKey and S[sw.rgbKey]) and rainbow or S[sw.key]
    end
end

----------------------------------------------------------------------
-- ScreenGuis (painel e overlay)
----------------------------------------------------------------------
local gui = create("ScreenGui", {
    Name = "Starling" .. tostring(math.random(1000, 9999)),
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = false,
    DisplayOrder = 100,
})
mount(gui)

local espGui = create("ScreenGui", {
    Name = "StarlingOverlay" .. tostring(math.random(1000, 9999)),
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 10,
})
mount(espGui)

local baseScale = 1
do
    local size = gui.AbsoluteSize
    if size.X > 0 and size.Y > 0 then
        baseScale = math.min(1, (size.X - 24) / WIN_W, (size.Y - 24) / WIN_H)
    end
end
local function uiScale() return baseScale * (S.MenuScale / 100) end

local visible = false
local unloading = false
-- O painel e todos os recursos ficam bloqueados até a API autorizar a licença.
local licenseAuthorized = false
local function isLicenseAuthorized()
    return licenseAuthorized and not unloading
end
local unload
local setVisible
local activeDrag
local notify, refreshAll, saveConfig, loadConfig, resetConfig
local selectTab
local tpTo

----------------------------------------------------------------------
-- Janela principal
----------------------------------------------------------------------
local main = create("CanvasGroup", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(WIN_W, WIN_H),
    GroupTransparency = 1,
    Visible = false,
    Bind = { BackgroundColor3 = "Background" },
    Parent = gui,
}, {
    corner(14),
    stroke("Border", 1.5, 0),
})
local mainScale = create("UIScale", { Scale = uiScale() * 0.9, Parent = main })

----------------------------------------------------------------------
-- Seletor de cor (paleta)
----------------------------------------------------------------------
local Picker = {}
do
    local h, s, v = 0, 1, 1
    local callback, anchor
    local open = false

    local frame = create("CanvasGroup", {
        Name = "Picker",
        Size = UDim2.fromOffset(230, 190),
        GroupTransparency = 1,
        Visible = false,
        Bind = { BackgroundColor3 = "Panel" },
        Parent = gui,
    }, {
        corner(12),
        stroke("Border", 1.5, 0),
    })
    local pickerScale = create("UIScale", { Scale = 0.9, Parent = frame })

    local sv = create("Frame", {
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.fromOffset(210, 110),
        BackgroundColor3 = Color3.fromHSV(0, 1, 1),
        BorderSizePixel = 0,
        Parent = frame,
    }, { corner(8) })

    create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Parent = sv,
    }, {
        corner(8),
        create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }),
    })

    create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        Parent = sv,
    }, {
        corner(8),
        create("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
            }),
        }),
    })

    local svCursor = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = sv,
    }, { corner(6), stroke(Color3.new(0, 0, 0), 1.5, 0.2) })

    local svHit = create("TextButton", {
        Text = "",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = sv,
    })

    local hueKeys = {}
    for i = 0, 6 do
        hueKeys[#hueKeys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(math.min(i / 6, 0.999), 1, 1))
    end
    local hueBar = create("Frame", {
        Position = UDim2.fromOffset(10, 130),
        Size = UDim2.fromOffset(210, 12),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Parent = frame,
    }, {
        corner(6),
        create("UIGradient", { Color = ColorSequence.new(hueKeys) }),
    })
    local hueCursor = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(8, 18),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = hueBar,
    }, { corner(4), stroke(Color3.new(0, 0, 0), 1.5, 0.2) })
    local hueHit = create("TextButton", {
        Text = "",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = hueBar,
    })

    local function apply(fire)
        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svCursor.Position = UDim2.fromScale(s, 1 - v)
        hueCursor.Position = UDim2.fromScale(h, 0.5)
        if fire and callback then callback(Color3.fromHSV(h, s, v)) end
    end

    svHit.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        activeDrag = function(pos)
            local a, sz = sv.AbsolutePosition, sv.AbsoluteSize
            s = math.clamp((pos.X - a.X) / sz.X, 0, 1)
            v = 1 - math.clamp((pos.Y - a.Y) / sz.Y, 0, 1)
            apply(true)
        end
        activeDrag(input.Position)
    end)

    hueHit.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        activeDrag = function(pos)
            local a, sz = hueBar.AbsolutePosition, hueBar.AbsoluteSize
            h = math.clamp((pos.X - a.X) / sz.X, 0, 0.999)
            apply(true)
        end
        activeDrag(input.Position)
    end)

    local presets = {
        Color3.fromRGB(45, 108, 246),
        Color3.fromRGB(0, 190, 230),
        Color3.fromRGB(255, 255, 255),
        Color3.fromRGB(240, 60, 80),
        Color3.fromRGB(40, 200, 110),
        Color3.fromRGB(250, 200, 40),
        Color3.fromRGB(160, 90, 250),
        Color3.fromRGB(255, 100, 190),
    }
    local presetRow = create("Frame", {
        Position = UDim2.fromOffset(10, 152),
        Size = UDim2.fromOffset(210, 24),
        BackgroundTransparency = 1,
        Parent = frame,
    }, {
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })
    for i, color in ipairs(presets) do
        local b = create("TextButton", {
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.fromOffset(20, 20),
            BackgroundColor3 = color,
            LayoutOrder = i,
            Parent = presetRow,
        }, { corner(6), stroke("Border", 1, 0) })
        b.MouseEnter:Connect(function() tween(b, 0.12, { Size = UDim2.fromOffset(23, 23) }) end)
        b.MouseLeave:Connect(function() tween(b, 0.12, { Size = UDim2.fromOffset(20, 20) }) end)
        b.MouseButton1Click:Connect(function()
            h, s, v = Color3.toHSV(color)
            apply(true)
        end)
    end

    function Picker.IsOpen() return open end
    function Picker.Frame() return frame end
    function Picker.Anchor() return anchor end

    function Picker.Close()
        if not open then return end
        open = false
        anchor = nil
        callback = nil
        tween(frame, 0.18, { GroupTransparency = 1 })
        tween(pickerScale, 0.18, { Scale = 0.9 * uiScale() }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.2, function()
            if not open then frame.Visible = false end
        end)
    end

    function Picker.Open(anchorBtn, color, cb)
        callback = nil
        anchor = anchorBtn
        h, s, v = Color3.toHSV(color)
        apply(false)
        callback = cb

        local screen = gui.AbsoluteSize
        local mp, ms = main.AbsolutePosition, main.AbsoluteSize
        local sc = uiScale()
        local pw, ph = 230 * sc, 190 * sc
        local x = mp.X + ms.X + 10
        if x + pw > screen.X - 8 then x = mp.X - pw - 10 end
        x = math.clamp(x, 8, math.max(8, screen.X - pw - 8))
        local y = math.clamp(anchorBtn.AbsolutePosition.Y - 20, 8, math.max(8, screen.Y - ph - 8))
        frame.Position = UDim2.fromOffset(x, y)
        pickerScale.Scale = 0.9 * sc

        open = true
        frame.Visible = true
        tween(frame, 0.22, { GroupTransparency = 0 })
        tween(pickerScale, 0.3, { Scale = sc }, Enum.EasingStyle.Back)
    end

    function Picker.Toggle(anchorBtn, color, cb)
        if open and anchor == anchorBtn then
            Picker.Close()
        else
            Picker.Open(anchorBtn, color, cb)
        end
    end
end

----------------------------------------------------------------------
-- Entrada global (arrastar, seletor, teclas, toque)
----------------------------------------------------------------------
local listening      -- keybind aguardando tecla
local touches, touchCount = {}, 0

-- Rastreio de dedos: gesto de 3 dedos (reabrir painel) e separar arrasto de camera de toque parado
local FG = { fingers = {}, gStart = 0, gMax = 0, gMoved = false, lastTap = 0 }

function FG.count()
    local n = 0
    for _ in pairs(FG.fingers) do n += 1 end
    return n
end

function FG.prune()
    for input in pairs(FG.fingers) do
        local st = input.UserInputState
        if st == Enum.UserInputState.End or st == Enum.UserInputState.Cancel then
            FG.fingers[input] = nil
        end
    end
end

function FG.began(input)
    if input.UserInputType ~= Enum.UserInputType.Touch then return end
    FG.prune()
    local now = os.clock()
    if next(FG.fingers) == nil then
        FG.gStart, FG.gMax, FG.gMoved = now, 0, false
    end
    FG.fingers[input] = { p0 = Vector2.new(input.Position.X, input.Position.Y), t0 = now, panned = false }
    FG.gMax = math.max(FG.gMax, FG.count())
end

function FG.changed(input)
    local f = FG.fingers[input]
    if not f then return end
    local d = (Vector2.new(input.Position.X, input.Position.Y) - f.p0).Magnitude
    if d > 30 then FG.gMoved = true end
    if d > 20 and os.clock() - f.t0 < 0.35 then f.panned = true end
end

function FG.ended(input)
    if not FG.fingers[input] then return end
    FG.fingers[input] = nil
    FG.prune()
    if next(FG.fingers) ~= nil then return end
    local now = os.clock()
    -- um "toque" de 3 dedos: curto e sem arrastar; dois seguidos reabrem o painel
    if FG.gMax >= 3 and now - FG.gStart < 0.6 and not FG.gMoved then
        if now - FG.lastTap < 0.8 then
            FG.lastTap = 0
            if isLicenseAuthorized() and not visible then setVisible(true) end
        else
            FG.lastTap = now
        end
    end
    FG.gMax = 0
end

track(UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then FG.changed(input) end
    if activeDrag and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        activeDrag(input.Position)
    end
end))

track(UserInputService.InputEnded:Connect(function(input)
    if isPress(input) then activeDrag = nil end
    if input.UserInputType == Enum.UserInputType.Touch then FG.ended(input) end
    if input.UserInputType == Enum.UserInputType.Touch and touches[input] then
        touches[input] = nil
        touchCount = math.max(touchCount - 1, 0)
    end
end))

local function makeDraggable(handle)
    handle.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        local startPos = main.Position
        local startMouse = Vector2.new(input.Position.X, input.Position.Y)
        Picker.Close()
        activeDrag = function(pos)
            local d = Vector2.new(pos.X, pos.Y) - startMouse
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

----------------------------------------------------------------------
-- Barra lateral, abas e topo
----------------------------------------------------------------------
local sidebar = create("Frame", {
    Size = UDim2.new(0, SIDE_W, 1, 0),
    BorderSizePixel = 0,
    Bind = { BackgroundColor3 = "Panel" },
    Parent = main,
})
create("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.fromScale(1, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BorderSizePixel = 0,
    Bind = { BackgroundColor3 = "Line" },
    Parent = sidebar,
})

local brand = create("Frame", {
    Size = UDim2.new(1, 0, 0, 64),
    BackgroundTransparency = 1,
    Parent = sidebar,
})
newLabel({
    Text = "Starling Menu",
    Font = Enum.Font.GothamBlack,
    TextSize = 17,
    Color = "Accent",
    Position = UDim2.fromOffset(16, 14),
    Size = UDim2.new(1, -20, 0, 24),
    Parent = brand,
})
newLabel({
    Text = "UNIVERSAL  v1.0",
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    Color = "SubText",
    Position = UDim2.fromOffset(16, 39),
    Size = UDim2.new(1, -20, 0, 14),
    Parent = brand,
})

local topbar = create("Frame", {
    Position = UDim2.fromOffset(SIDE_W + 1, 0),
    Size = UDim2.new(1, -(SIDE_W + 1), 0, 54),
    BackgroundTransparency = 1,
    Parent = main,
})
local topTitle = newLabel({
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    Position = UDim2.fromOffset(15, 9),
    Size = UDim2.new(1, -70, 0, 20),
    Parent = topbar,
})
local topSub = newLabel({
    TextSize = 12,
    Color = "SubText",
    Position = UDim2.fromOffset(15, 30),
    Size = UDim2.new(1, -70, 0, 14),
    Parent = topbar,
})
local topTitleEntry = { inst = topTitle, key = "tab_visuals", prop = "Text" }
local topSubEntry = { inst = topSub, key = "desc_visuals", prop = "Text" }
locs[#locs + 1] = topTitleEntry
locs[#locs + 1] = topSubEntry

local minBtn = create("TextButton", {
    Text = "",
    AutoButtonColor = false,
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -14, 0, 13),
    Size = UDim2.fromOffset(28, 28),
    Bind = { BackgroundColor3 = "Chip" },
    Parent = topbar,
}, { corner(8) })
local minIcon = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(12, 2),
    BorderSizePixel = 0,
    Bind = { BackgroundColor3 = "SubText" },
    Parent = minBtn,
}, { corner(1) })
minBtn.MouseEnter:Connect(function()
    tween(minBtn, 0.15, { BackgroundColor3 = Theme.AccentSoft })
    tween(minIcon, 0.15, { BackgroundColor3 = Theme.Accent })
end)
minBtn.MouseLeave:Connect(function()
    tween(minBtn, 0.15, { BackgroundColor3 = Theme.Chip })
    tween(minIcon, 0.15, { BackgroundColor3 = Theme.SubText })
end)
minBtn.MouseButton1Click:Connect(function() setVisible(false) end)

makeDraggable(brand)
makeDraggable(topbar)

-- Paginas e abas
local tabs = {}
local activeTab
local curPage

local function newPage(id)
    local f = create("ScrollingFrame", {
        Name = id,
        Position = UDim2.fromOffset(SIDE_W + 16, 56),
        Size = UDim2.new(1, -(SIDE_W + 32), 1, -70),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false,
        Bind = { ScrollBarImageColor3 = "Accent" },
        Parent = main,
    }, {
        create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
        create("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6), PaddingTop = UDim.new(0, 2) }),
    })
    return { frame = f, order = 0 }
end

local function makeTab(id, nameKey, descKey, pos, anchor)
    local btn = create("TextButton", {
        Text = "",
        AutoButtonColor = false,
        AnchorPoint = anchor or Vector2.new(0, 0),
        Position = pos,
        Size = UDim2.new(1, -20, 0, 38),
        BackgroundTransparency = 1,
        Bind = { BackgroundColor3 = "AccentSoft" },
        Parent = sidebar,
    }, { corner(10) })
    local ind = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(3, 0),
        BorderSizePixel = 0,
        Bind = { BackgroundColor3 = "Accent" },
        Parent = btn,
    }, { corner(2) })
    local label = newLabel({
        Font = Enum.Font.GothamBold,
        TextColor3 = Theme.SubText,
        Loc = nameKey,
        Position = UDim2.fromOffset(18, 0),
        Size = UDim2.new(1, -18, 1, 0),
        Parent = btn,
    })
    tabs[id] = { btn = btn, ind = ind, label = label, page = newPage(id), nameKey = nameKey, descKey = descKey }
    btn.MouseEnter:Connect(function()
        if activeTab ~= id then tween(btn, 0.15, { BackgroundTransparency = 0.55 }) end
    end)
    btn.MouseLeave:Connect(function()
        if activeTab ~= id then tween(btn, 0.15, { BackgroundTransparency = 1 }) end
    end)
    btn.MouseButton1Click:Connect(function() selectTab(id) end)
end

selectTab = function(id)
    if activeTab == id then return end
    activeTab = id
    Picker.Close()
    for tid, t in pairs(tabs) do
        local on = tid == id
        t.page.frame.Visible = on
        tween(t.btn, 0.2, { BackgroundTransparency = on and 0 or 1 })
        tween(t.ind, 0.3, { Size = UDim2.fromOffset(3, on and 18 or 0) }, Enum.EasingStyle.Back)
        tween(t.label, 0.2, { TextColor3 = on and Theme.Accent or Theme.SubText })
    end
    topTitleEntry.key = tabs[id].nameKey
    topSubEntry.key = tabs[id].descKey
    applyLoc(topTitleEntry)
    applyLoc(topSubEntry)
    tabs[id].page.frame.CanvasPosition = Vector2.new(0, 0)
end

refreshTabs = function()
    for tid, t in pairs(tabs) do
        local on = tid == activeTab
        t.label.TextColor3 = on and Theme.Accent or Theme.SubText
        t.btn.BackgroundTransparency = on and 0 or 1
    end
end

makeTab("visuals", "tab_visuals", "desc_visuals", UDim2.fromOffset(10, 76))
makeTab("aimbot", "tab_aimbot", "desc_aimbot", UDim2.fromOffset(10, 120))
makeTab("move", "tab_move", "desc_move", UDim2.fromOffset(10, 164))
makeTab("info", "tab_info", "desc_info", UDim2.fromOffset(10, 208))
makeTab("config", "tab_config", "desc_config", UDim2.new(0, 10, 1, -54), Vector2.new(0, 1))

local unloadBtn = create("TextButton", {
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Color3.fromRGB(214, 48, 64),
    AutoButtonColor = false,
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 10, 1, -12),
    Size = UDim2.new(1, -20, 0, 32),
    Bind = { BackgroundColor3 = "DangerSoft" },
    Parent = sidebar,
}, { corner(9) })
local unloadEntry = localize(unloadBtn, "unload")
unloadBtn.MouseEnter:Connect(function()
    tween(unloadBtn, 0.15, { BackgroundColor3 = Theme.DangerHover })
end)
unloadBtn.MouseLeave:Connect(function()
    tween(unloadBtn, 0.15, { BackgroundColor3 = Theme.DangerSoft })
end)
local confirming = false
unloadBtn.MouseButton1Click:Connect(function()
    if not confirming then
        confirming = true
        unloadBtn.Text = T("unload_confirm")
        task.delay(2.5, function()
            confirming = false
            pcall(function() applyLoc(unloadEntry) end)
        end)
    else
        unloading = true
        setVisible(false)
        task.delay(0.35, function() unload() end)
    end
end)

----------------------------------------------------------------------
-- Componentes
----------------------------------------------------------------------
local function nextOrder()
    curPage.order += 1
    return curPage.order
end

local function hoverable(row)
    row.MouseEnter:Connect(function() tween(row, 0.15, { BackgroundColor3 = Theme.RowHover }) end)
    row.MouseLeave:Connect(function() tween(row, 0.15, { BackgroundColor3 = Theme.Row }) end)
end

local function newRow(height)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        LayoutOrder = nextOrder(),
        Bind = { BackgroundColor3 = "Row" },
        Parent = curPage.frame,
    }, { corner(10), stroke("RowStroke", 1, 0) })
    hoverable(row)
    return row
end

local function addSection(textKey)
    local f = create("Frame", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        LayoutOrder = nextOrder(),
        Parent = curPage.frame,
    })
    create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(3, 12),
        BorderSizePixel = 0,
        Bind = { BackgroundColor3 = "Accent" },
        Parent = f,
    }, { corner(2) })
    newLabel({
        Loc = textKey,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        Color = "SubText",
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -10, 1, 0),
        Parent = f,
    })
end

local function addRow(textKey)
    local row = newRow(42)
    newLabel({
        Loc = textKey,
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(0.5, 0, 1, 0),
        Parent = row,
    })
    local right = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Parent = row,
    }, {
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
        }),
    })
    return row, right
end

local function addSwitch(right, key, onChange)
    local sw = create("TextButton", {
        Text = "",
        AutoButtonColor = false,
        Size = UDim2.fromOffset(40, 22),
        LayoutOrder = 100,
        Parent = right,
    }, { corner(11) })
    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = sw,
    }, { corner(8) })

    local function render(animate)
        local on = S[key]
        local color = on and Theme.Accent or Theme.Off
        local pos = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if animate then
            tween(sw, 0.22, { BackgroundColor3 = color })
            tween(knob, 0.28, { Position = pos }, Enum.EasingStyle.Back)
        else
            sw.BackgroundColor3 = color
            knob.Position = pos
        end
    end
    refreshers[#refreshers + 1] = function() render(false) end
    render(false)

    sw.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        render(true)
        if onChange then onChange(S[key]) end
    end)
end

local function addSwatch(right, key, rgbKey, layoutOrder, onChange)
    local btn = create("TextButton", {
        Text = "",
        AutoButtonColor = false,
        Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = S[key],
        LayoutOrder = layoutOrder,
        Parent = right,
    }, { corner(7), stroke("Border", 1.5, 0) })
    btn.MouseEnter:Connect(function() tween(btn, 0.12, { Size = UDim2.fromOffset(25, 25) }) end)
    btn.MouseLeave:Connect(function() tween(btn, 0.12, { Size = UDim2.fromOffset(22, 22) }) end)
    btn.MouseButton1Click:Connect(function()
        Picker.Toggle(btn, S[key], function(color)
            S[key] = color
            if not (rgbKey and S[rgbKey]) then btn.BackgroundColor3 = color end
            if onChange then onChange(color) end
        end)
    end)
    swatches[#swatches + 1] = { btn = btn, key = key, rgbKey = rgbKey }
end

local function addChip(right, rgbKey)
    local chip = create("TextButton", {
        Text = "RGB",
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false,
        Size = UDim2.fromOffset(34, 22),
        LayoutOrder = 50,
        Parent = right,
    }, { corner(7) })
    local function render(animate)
        local on = S[rgbKey]
        local goal = {
            BackgroundColor3 = on and Theme.Accent or Theme.Chip,
            TextColor3 = on and Theme.OnAccent or Theme.SubText,
        }
        if animate then
            tween(chip, 0.2, goal)
        else
            for k, val in pairs(goal) do chip[k] = val end
        end
    end
    refreshers[#refreshers + 1] = function() render(false) end
    render(false)
    chip.MouseButton1Click:Connect(function()
        S[rgbKey] = not S[rgbKey]
        render(true)
    end)
end

local function addToggle(textKey, key, rgbKey, colorKeys, onChange)
    local _, right = addRow(textKey)
    if rgbKey then
        for i, colorKey in ipairs(colorKeys) do
            addSwatch(right, colorKey, rgbKey, i)
        end
        addChip(right, rgbKey)
    end
    addSwitch(right, key, onChange)
end

local function addSlider(textKey, key, min, max, step, suffix, onChange)
    local row = newRow(58)
    newLabel({
        Loc = textKey,
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(0.6, 0, 0, 18),
        Parent = row,
    })
    local valueLabel = newLabel({
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        Color = "Accent",
        TextXAlignment = Enum.TextXAlignment.Right,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 8),
        Size = UDim2.new(0.4, 0, 0, 18),
        Parent = row,
    })
    local bar = create("TextButton", {
        Text = "",
        AutoButtonColor = false,
        Position = UDim2.new(0, 14, 0, 40),
        Size = UDim2.new(1, -28, 0, 6),
        Bind = { BackgroundColor3 = "Track" },
        Parent = row,
    }, { corner(3) })
    local fill = create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BorderSizePixel = 0,
        Bind = { BackgroundColor3 = "Accent" },
        Parent = bar,
    }, { corner(3) })
    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = bar,
    }, { corner(8), stroke("Accent", 2, 0) })

    local function render(animate)
        local a = (S[key] - min) / (max - min)
        valueLabel.Text = tostring(S[key]) .. suffix
        if animate then
            tween(fill, 0.08, { Size = UDim2.fromScale(a, 1) })
            tween(knob, 0.08, { Position = UDim2.fromScale(a, 0.5) })
        else
            fill.Size = UDim2.fromScale(a, 1)
            knob.Position = UDim2.fromScale(a, 0.5)
        end
    end
    refreshers[#refreshers + 1] = function() render(false) end
    render(false)

    bar.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        Picker.Close()
        local function setFrom(pos)
            local a = math.clamp((pos.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            S[key] = math.floor((min + (max - min) * a) / step + 0.5) * step
            render(true)
            if onChange then onChange(S[key]) end
        end
        activeDrag = setFrom
        setFrom(input.Position)
    end)
end

-- options: { { v = valor, key = "chave_idioma" } | { v = valor, text = "texto fixo" } }
local function addSegment(textKey, key, options, onChange)
    local row = newRow(66)
    newLabel({
        Loc = textKey,
        Position = UDim2.fromOffset(14, 7),
        Size = UDim2.new(1, -28, 0, 18),
        Parent = row,
    })
    local holder = create("Frame", {
        Position = UDim2.fromOffset(14, 32),
        Size = UDim2.new(1, -28, 0, 26),
        BackgroundTransparency = 1,
        Parent = row,
    }, {
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })
    local n = #options
    local btns = {}
    local function render(animate)
        for i, opt in ipairs(options) do
            local on = S[key] == opt.v
            local goal = {
                BackgroundColor3 = on and Theme.Accent or Theme.Chip,
                TextColor3 = on and Theme.OnAccent or Theme.SubText,
            }
            if animate then
                tween(btns[i], 0.2, goal)
            else
                for k, val in pairs(goal) do btns[i][k] = val end
            end
        end
    end
    for i, opt in ipairs(options) do
        local b = create("TextButton", {
            Text = opt.text or "",
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
            Size = UDim2.new(1 / n, -(6 * (n - 1)) / n, 1, 0),
            LayoutOrder = i,
            Parent = holder,
        }, { corner(8) })
        if opt.key then localize(b, opt.key) end
        btns[i] = b
        b.MouseButton1Click:Connect(function()
            S[key] = opt.v
            render(true)
            if onChange then onChange(opt.v) end
        end)
    end
    refreshers[#refreshers + 1] = function() render(false) end
    render(false)
end

local function addKeybind(textKey, key, onChange)
    local _, right = addRow(textKey)
    local btn = create("TextButton", {
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        Size = UDim2.fromOffset(104, 24),
        Parent = right,
    }, { corner(8) })
    local function render()
        local waiting = listening and listening.btn == btn
        if waiting then
            btn.Text = T("press_key")
        else
            btn.Text = S[key] == "None" and T("none") or S[key]
        end
        btn.BackgroundColor3 = waiting and Theme.Accent or Theme.Chip
        btn.TextColor3 = waiting and Theme.OnAccent or Theme.Text
    end
    refreshers[#refreshers + 1] = render
    render()
    btn.MouseButton1Click:Connect(function()
        local prev = listening
        listening = { btn = btn, key = key, cb = onChange, render = render }
        if prev then pcall(prev.render) end
        render()
    end)
end

local function addButtons(textKey, list)
    local _, right = addRow(textKey)
    for i, b in ipairs(list) do
        local btn = create("TextButton", {
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            AutoButtonColor = false,
            Size = UDim2.fromOffset(68, 26),
            LayoutOrder = i,
            Bind = { BackgroundColor3 = "Chip", TextColor3 = "Text" },
            Parent = right,
        }, { corner(8) })
        localize(btn, b.key)
        btn.MouseEnter:Connect(function() tween(btn, 0.12, { BackgroundColor3 = Theme.AccentSoft }) end)
        btn.MouseLeave:Connect(function() tween(btn, 0.12, { BackgroundColor3 = Theme.Chip }) end)
        btn.MouseButton1Click:Connect(function() b.cb() end)
    end
end

local function addPresets(textKey, key, colors, onChange)
    local row = newRow(66)
    newLabel({
        Loc = textKey,
        Position = UDim2.fromOffset(14, 7),
        Size = UDim2.new(1, -28, 0, 18),
        Parent = row,
    })
    local holder = create("Frame", {
        Position = UDim2.fromOffset(14, 32),
        Size = UDim2.new(1, -28, 0, 26),
        BackgroundTransparency = 1,
        Parent = row,
    }, {
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })
    for i, color in ipairs(colors) do
        local b = create("TextButton", {
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.fromOffset(24, 24),
            BackgroundColor3 = color,
            LayoutOrder = i,
            Parent = holder,
        }, { corner(12), stroke("Border", 1, 0) })
        b.MouseEnter:Connect(function() tween(b, 0.12, { Size = UDim2.fromOffset(27, 27) }) end)
        b.MouseLeave:Connect(function() tween(b, 0.12, { Size = UDim2.fromOffset(24, 24) }) end)
        b.MouseButton1Click:Connect(function()
            S[key] = color
            updateSwatches()
            if onChange then onChange(color) end
        end)
    end
end

local function addInfo(textKey, height)
    local row = newRow(height)
    newLabel({
        Loc = textKey,
        TextSize = 12,
        Color = "SubText",
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None,
        TextYAlignment = Enum.TextYAlignment.Top,
        Position = UDim2.fromOffset(14, 9),
        Size = UDim2.new(1, -28, 1, -16),
        Parent = row,
    })
end

local function addTeleportRow()
    local _, right = addRow("tp_player")
    local list, idx = {}, 1
    local function mkBtn(text, order, w)
        local b = create("TextButton", {
            Text = text,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            AutoButtonColor = false,
            Size = UDim2.fromOffset(w, 24),
            LayoutOrder = order,
            Bind = { BackgroundColor3 = "Chip", TextColor3 = "Text" },
            Parent = right,
        }, { corner(7) })
        b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundColor3 = Theme.AccentSoft }) end)
        b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundColor3 = Theme.Chip }) end)
        return b
    end
    local prev = mkBtn("<", 1, 24)
    local nameLbl = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.fromOffset(92, 24),
        LayoutOrder = 2,
        Bind = { TextColor3 = "Text" },
        Parent = right,
    })
    local nxt = mkBtn(">", 3, 24)
    local go = mkBtn("", 4, 34)
    localize(go, "btn_tp")

    local function refresh()
        table.clear(list)
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then list[#list + 1] = p end
        end
        table.sort(list, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
        if idx > #list then idx = #list end
        if idx < 1 then idx = 1 end
        nameLbl.Text = list[idx] and list[idx].DisplayName or T("tp_none")
    end
    refreshers[#refreshers + 1] = refresh
    track(Players.PlayerAdded:Connect(function() task.defer(refresh) end))
    track(Players.PlayerRemoving:Connect(function() task.defer(refresh) end))
    refresh()

    prev.MouseButton1Click:Connect(function()
        if #list == 0 then return end
        idx = idx - 1
        if idx < 1 then idx = #list end
        refresh()
    end)
    nxt.MouseButton1Click:Connect(function()
        if #list == 0 then return end
        idx = idx + 1
        if idx > #list then idx = 1 end
        refresh()
    end)
    go.MouseButton1Click:Connect(function()
        if list[idx] and tpTo then tpTo(list[idx]) end
    end)
end

----------------------------------------------------------------------
-- Aba: Visuals
----------------------------------------------------------------------
curPage = tabs.visuals.page
addSection("sec_general")
addToggle("esp_enable", "Enabled")
addToggle("esp_team", "TeamCheck")
addSlider("esp_maxdist", "MaxDistance", 100, 5000, 100, " studs")
addSlider("rgb_speed", "RGBSpeed", 1, 10, 1, "x")

addSection("sec_visuals")
addToggle("esp_box", "Box", "BoxRGB", { "BoxColor" })
addToggle("esp_tracer", "Tracer", "TracerRGB", { "TracerColor" })
addToggle("esp_skeleton", "Skeleton", "SkeletonRGB", { "SkeletonColor" })
addToggle("esp_chams", "Chams", "ChamsRGB", { "ChamsFill", "ChamsOutline" })
addSlider("chams_transp", "ChamsTransparency", 0, 100, 5, "%")
addToggle("esp_name", "Name", "NameRGB", { "NameColor" })
addToggle("esp_dist", "Distance", "DistanceRGB", { "DistanceColor" })
addToggle("esp_health", "Health", "HealthRGB", { "HealthColor" })
addToggle("health_grad", "HealthGradient")
addToggle("esp_hptext", "HealthText")
addToggle("esp_weapon", "Weapon", "WeaponRGB", { "WeaponColor" })

addSection("sec_extra_esp")
addToggle("esp_npcs", "ShowNPCs")
addToggle("esp_items", "ItemESP", "ItemRGB", { "ItemColor" })
addSlider("item_dist", "ItemMaxDist", 50, 3000, 50, " studs")

addSection("sec_radar")
addToggle("radar", "Radar")
addSlider("radar_size", "RadarSize", 100, 260, 10, " px")
addSlider("radar_range", "RadarRange", 50, 1000, 50, " studs")
addToggle("enemy_count", "EnemyCount")
addSlider("near_range", "NearRange", 20, 500, 10, " studs")
addToggle("look_alert", "LookAlert")

addSection("sec_world")
addToggle("fullbright", "Fullbright")
addToggle("nofog", "NoFog")
addToggle("cam_fov", "CamFov")
addSlider("cam_fov_val", "CamFovValue", 30, 120, 1, "°")
addToggle("zoom", "Zoom")
addKeybind("zoom_key", "ZoomKey")
addSlider("zoom_fov", "ZoomFov", 5, 60, 1, "°")

----------------------------------------------------------------------
-- Aba: Aimbot
----------------------------------------------------------------------
curPage = tabs.aimbot.page
addSection("sec_aimbot")
addToggle("aim_enable", "Aimbot", nil, nil, function(on)
    notify(T(on and "n_aim_on" or "n_aim_off"))
end)
addSegment("aim_mode", "AimMode", {
    { v = "Always", key = "opt_always" },
    { v = "Shoot", key = "opt_shoot" },
    { v = "Aim", key = "opt_rmb" },
})
addSegment("aim_method", "AimMethod", {
    { v = "Camera", key = "opt_cam" },
    { v = "Mouse", key = "opt_mousemove" },
})
addSegment("aim_part", "AimPart", {
    { v = "Head", key = "opt_head" },
    { v = "Neck", key = "opt_neck" },
    { v = "Chest", key = "opt_chest" },
    { v = "Auto", key = "opt_auto" },
})
addKeybind("aim_key", "AimKey")
addSlider("aim_smooth", "AimSmooth", 0, 95, 1, "%")
addSlider("aim_pred", "AimPrediction", 0, 300, 5, " ms")
addSlider("aim_maxdist", "AimMaxDist", 100, 5000, 100, " studs")

addSection("sec_targeting")
addToggle("aim_npcs", "AimNPCs")
addToggle("aim_nearest", "AimNearest")
addToggle("aim_sticky", "AimSticky")
addToggle("aim_wall", "AimWallCheck")
addToggle("esp_team", "AimTeamCheck")
addToggle("aim_pause", "AimPauseOnMenu")

addSection("sec_fov")
addToggle("fov_show", "FovVisible", "FovRGB", { "FovColor" })
addSlider("fov_size", "FovSize", 20, 800, 5, " px")
addToggle("fov_fill", "FovFilled")
addSlider("fov_thick", "FovThickness", 1, 5, 0.5, " px")
addSegment("fov_origin", "FovOrigin", {
    { v = "Auto", key = "opt_auto_origin" },
    { v = "Center", key = "opt_center" },
    { v = "Mouse", key = "opt_mouse" },
})
addToggle("aim_line", "TargetLine", "TargetLineRGB", { "TargetLineColor" })

addSection("sec_hitbox")
addToggle("hb_enable", "Hitbox", "HitboxRGB", { "HitboxColor" })
addSlider("hb_size", "HitboxSize", 2, 30, 1, " studs")
addSlider("hb_opacity", "HitboxOpacity", 0, 100, 5, "%")

----------------------------------------------------------------------
-- Aba: Movimento
----------------------------------------------------------------------
curPage = tabs.move.page
addSection("sec_move")
addToggle("speed", "Speed")
addSlider("speed_val", "SpeedValue", 16, 200, 2, " studs/s")
addToggle("fly", "Fly")
addKeybind("fly_key", "FlyKey")
addSlider("fly_speed", "FlySpeed", 10, 250, 5, " studs/s")
addToggle("noclip", "Noclip")
addKeybind("noclip_key", "NoclipKey")
addToggle("infjump", "InfJump")

addSection("sec_tp")
addTeleportRow()

addSection("sec_misc")
addToggle("antiafk", "AntiAFK")

----------------------------------------------------------------------
-- Aba: Config
----------------------------------------------------------------------
curPage = tabs.config.page
addSection("sec_language")
addSegment("lang_label", "Language", {
    { v = "pt", text = "Português" },
    { v = "en", text = "English" },
    { v = "es", text = "Español" },
}, function() applyLanguage() end)

addSection("sec_appearance")
addSegment("theme", "Dark", {
    { v = false, key = "opt_light" },
    { v = true, key = "opt_dark" },
}, function() queueTheme() end)
do
    local _, right = addRow("accent")
    addSwatch(right, "AccentColor", nil, 1, function() queueTheme() end)
end
addPresets("accent_presets", "AccentColor", {
    Color3.fromRGB(45, 108, 246),
    Color3.fromRGB(0, 170, 220),
    Color3.fromRGB(40, 190, 120),
    Color3.fromRGB(250, 180, 30),
    Color3.fromRGB(240, 85, 70),
    Color3.fromRGB(235, 90, 170),
    Color3.fromRGB(150, 90, 245),
    Color3.fromRGB(110, 120, 140),
}, function() queueTheme() end)
addSlider("ui_scale", "MenuScale", 70, 130, 5, "%", function()
    if visible then tween(mainScale, 0.15, { Scale = uiScale() }) end
end)
addToggle("notifs", "Notifications")

addSection("sec_keys")
addKeybind("key_menu", "MenuKey")

addSection("sec_profile")
addButtons("profile", {
    { key = "btn_save", cb = function() saveConfig() end },
    { key = "btn_load", cb = function() loadConfig() end },
    { key = "btn_reset", cb = function() resetConfig() end },
})

addSection("sec_about")
addInfo("about_text", 92)

----------------------------------------------------------------------
-- Aba: Info (conta Roblox, key e sessao)
--
-- Como alimentar com o seu sistema de key (antes de carregar o menu):
--   getgenv().StarlingKey = {
--       Key = "XXXX-XXXX-XXXX",
--       Plan = "Premium",                      -- opcional
--       ExpiresAt = os.time() + 86400 * 30,    -- unix em segundos (UTC)
--       -- Lifetime = true,                    -- key vitalicia (sem expiracao)
--       -- StartedAt = os.time(),              -- opcional: melhora a barra de progresso
--   }
--   getgenv().StarlingSetKey({ ... })          -- atualizar depois de carregado
--   getgenv().StarlingOnKeyExpired = function() ... end   -- chamado 1x quando expirar
----------------------------------------------------------------------
do
curPage = tabs.info.page

env.StarlingSetKey = function(data) env.StarlingKey = data end

local MarketplaceService = cloneref(game:GetService("MarketplaceService"))
local Stats = cloneref(game:GetService("Stats"))

local infoTick = {}
local fpsAvg = 60
local COL_OK = Color3.fromRGB(46, 190, 110)
local COL_BAD = Color3.fromRGB(230, 70, 82)
local COL_GOLD = Color3.fromRGB(240, 170, 30)

local function fmtLeft(sec)
    sec = math.max(math.floor(sec), 0)
    local d = sec // 86400
    local h = (sec % 86400) // 3600
    local m = (sec % 3600) // 60
    local s = sec % 60
    if d > 0 then return string.format("%dd %02dh %02dm %02ds", d, h, m, s) end
    return string.format("%02dh %02dm %02ds", h, m, s)
end

local function maskKey(s)
    s = tostring(s)
    if #s <= 8 then return string.rep("*", #s) end
    return s:sub(1, 4) .. string.rep("*", math.min(#s - 8, 12)) .. s:sub(-4)
end

-- estado da key: "none" | "lifetime" | "active" | "expired", restante(s), total(s)
local firstSeen = {}
local function keyState()
    local k = env.StarlingKey
    if type(k) ~= "table" or k.Key == nil or tostring(k.Key) == "" then return "none" end
    if k.Lifetime then return "lifetime" end
    local exp = tonumber(k.ExpiresAt)
    if not exp then return "active" end
    local left = exp - os.time()
    if firstSeen[exp] == nil then firstSeen[exp] = math.max(left, 1) end
    local total = tonumber(k.Duration) or (k.StartedAt and exp - tonumber(k.StartedAt)) or firstSeen[exp]
    total = math.max(total or left, left, 1)
    return left > 0 and "active" or "expired", math.max(left, 0), total
end

local function stateStyle(st)
    if st == "active" then return "key_active", COL_OK end
    if st == "lifetime" then return "key_lifetime", COL_GOLD end
    if st == "expired" then return "key_expired", COL_BAD end
    return "key_none", Theme.SubText
end

local function infoRefresh()
    for _, fn in ipairs(infoTick) do pcall(fn) end
end
refreshers[#refreshers + 1] = infoRefresh

local function addKV(labelKey, getter)
    local row = newRow(40)
    newLabel({
        Loc = labelKey,
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(0.4, 0, 1, 0),
        Parent = row,
    })
    local val = newLabel({
        Text = "",
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        Position = UDim2.new(0.4, 0, 0, 0),
        Size = UDim2.new(0.6, -14, 1, 0),
        Parent = row,
    })
    infoTick[#infoTick + 1] = function()
        local s, c = getter()
        if val.Text ~= s then val.Text = s end
        val.TextColor3 = c or Theme.Text
    end
    return row, val
end

-- ---- Conta Roblox
addSection("sec_account")
do
    local row = newRow(108)
    local avatar = create("ImageLabel", {
        Position = UDim2.fromOffset(14, 16),
        Size = UDim2.fromOffset(76, 76),
        Image = "",
        ScaleType = Enum.ScaleType.Crop,
        BorderSizePixel = 0,
        Bind = { BackgroundColor3 = "Chip" },
        Parent = row,
    }, { corner(38), stroke("Accent", 2, 0) })
    task.spawn(function()
        local ok, img = pcall(function()
            return Players:GetUserThumbnailAsync(
                LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        end)
        if not ok or type(img) ~= "string" or img == "" then
            img = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
        end
        if avatar.Parent then avatar.Image = img end
    end)

    newLabel({
        Text = LocalPlayer.DisplayName,
        Font = Enum.Font.GothamBlack,
        TextSize = 18,
        Position = UDim2.fromOffset(106, 16),
        Size = UDim2.new(1, -120, 0, 24),
        Parent = row,
    })
    newLabel({
        Text = "@" .. LocalPlayer.Name,
        TextSize = 13,
        Color = "SubText",
        Position = UDim2.fromOffset(106, 41),
        Size = UDim2.new(1, -120, 0, 18),
        Parent = row,
    })
    local pills = create("Frame", {
        Position = UDim2.fromOffset(106, 68),
        Size = UDim2.new(1, -120, 0, 22),
        BackgroundTransparency = 1,
        Parent = row,
    }, {
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
        }),
    })
    local function pill(order)
        return create("TextLabel", {
            Text = "",
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 22),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            LayoutOrder = order,
            Bind = { BackgroundColor3 = "AccentSoft", TextColor3 = "Accent" },
            Parent = pills,
        }, {
            corner(7),
            create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
        })
    end
    pill(1).Text = "ID " .. tostring(LocalPlayer.UserId)
    pill(3).Text = LocalPlayer.MembershipType == Enum.MembershipType.Premium and "Premium" or "Free"
end

-- ---- Key / licenca
addSection("sec_key")
addKV("key_status", function()
    local st = keyState()
    local tk, col = stateStyle(st)
    return T(tk), col
end)

do
    local row = newRow(104)
    newLabel({
        Loc = "key_left",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        Color = "SubText",
        Position = UDim2.fromOffset(14, 10),
        Size = UDim2.new(1, -28, 0, 14),
        Parent = row,
    })
    local big = newLabel({
        Text = "--",
        Font = Enum.Font.GothamBlack,
        TextSize = 28,
        Position = UDim2.fromOffset(14, 28),
        Size = UDim2.new(1, -28, 0, 36),
        Parent = row,
    })
    local pct = newLabel({
        Text = "",
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        Color = "SubText",
        Position = UDim2.new(0, 14, 1, -40),
        Size = UDim2.new(1, -28, 0, 14),
        Parent = row,
    })
    local track = create("Frame", {
        Position = UDim2.new(0, 14, 1, -22),
        Size = UDim2.new(1, -28, 0, 6),
        BorderSizePixel = 0,
        Bind = { BackgroundColor3 = "Track" },
        Parent = row,
    }, { corner(3) })
    local fill = create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BorderSizePixel = 0,
        Parent = track,
    }, { corner(3) })

    infoTick[#infoTick + 1] = function()
        local st, left, total = keyState()
        local _, col = stateStyle(st)
        local ratio = 0
        if st == "lifetime" then
            big.Text = T("key_lifetime")
            ratio = 1
            pct.Text = ""
        elseif st == "none" then
            big.Text = "--"
            pct.Text = ""
        elseif left == nil then
            big.Text = "--"
            ratio = 1
            pct.Text = ""
        else
            big.Text = fmtLeft(left)
            ratio = math.clamp(left / total, 0, 1)
            pct.Text = string.format("%d%%", math.floor(ratio * 100 + 0.5))
            if st == "active" and ratio < 0.15 then col = COL_BAD end
        end
        big.TextColor3 = (st == "none") and Theme.Text or col
        fill.BackgroundColor3 = col
        fill.Size = UDim2.fromScale(ratio, 1)
    end
end

do
    local revealKey = false
    local row = newRow(40)
    newLabel({
        Loc = "key_value",
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(0.2, 0, 1, 0),
        Parent = row,
    })
    local right = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0.8, -24, 0, 26),
        BackgroundTransparency = 1,
        Parent = row,
    }, {
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
        }),
    })
    local keyLabel = newLabel({
        Text = "",
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        Size = UDim2.new(1, -138, 1, 0),
        LayoutOrder = 1,
        Parent = right,
    })
    local function smallBtn(order)
        return create("TextButton", {
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            AutoButtonColor = false,
            Size = UDim2.fromOffset(62, 26),
            LayoutOrder = order,
            Bind = { BackgroundColor3 = "AccentSoft", TextColor3 = "Accent" },
            Parent = right,
        }, { corner(8) })
    end
    local showBtn = smallBtn(2)
    local showEntry = localize(showBtn, "btn_show")
    local copyBtn = smallBtn(3)
    localize(copyBtn, "btn_copy")

    local function render()
        local k = env.StarlingKey
        local has = type(k) == "table" and k.Key ~= nil and tostring(k.Key) ~= ""
        if not has then
            keyLabel.Text = "--"
        else
            keyLabel.Text = revealKey and tostring(k.Key) or maskKey(k.Key)
        end
    end
    infoTick[#infoTick + 1] = render
    showBtn.MouseButton1Click:Connect(function()
        revealKey = not revealKey
        showEntry.key = revealKey and "btn_hide" or "btn_show"
        applyLoc(showEntry)
        render()
    end)
    copyBtn.MouseButton1Click:Connect(function()
        local k = env.StarlingKey
        local clip = setclipboard or toclipboard
        if clip and type(k) == "table" and k.Key ~= nil then
            pcall(clip, tostring(k.Key))
            notify(T("n_copied"))
        else
            notify(T("n_nocopy"))
        end
    end)
end

addKV("key_plan", function()
    local k = env.StarlingKey
    if type(k) == "table" and k.Plan ~= nil then return tostring(k.Plan) end
    return "--"
end)
addKV("key_expdate", function()
    local k = env.StarlingKey
    if type(k) ~= "table" or k.Key == nil then return "--" end
    if k.Lifetime then return T("key_never") end
    local exp = tonumber(k.ExpiresAt)
    if not exp then return "--" end
    local ok, s = pcall(os.date, "%d/%m/%Y  %H:%M", exp)
    return ok and s or "--"
end)

-- ---- Sessao
addSection("sec_session")
local gameName
task.spawn(function()
    local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
    gameName = (ok and info and info.Name) or ("Place " .. tostring(game.PlaceId))
end)
addKV("sess_game", function() return gameName or "..." end)
addKV("sess_place", function() return tostring(game.PlaceId) end)
addKV("sess_server", function()
    local id = game.JobId
    return (id and id ~= "") and id:sub(1, 8) or "--"
end)
addKV("sess_players", function()
    return string.format("%d / %d", #Players:GetPlayers(), Players.MaxPlayers)
end)
addKV("sess_ping", function()
    local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if not ok or type(v) ~= "number" then return "--" end
    local col = v < 90 and COL_OK or (v < 180 and COL_GOLD or COL_BAD)
    return string.format("%d ms", math.floor(v + 0.5)), col
end)
addKV("sess_fps", function()
    local col = fpsAvg >= 50 and COL_OK or (fpsAvg >= 30 and COL_GOLD or COL_BAD)
    return string.format("%d", math.floor(fpsAvg + 0.5)), col
end)
addKV("sess_exec", function()
    local ok, name, ver = pcall(function() return identifyexecutor() end)
    if ok and name then return ver and (tostring(name) .. " " .. tostring(ver)) or tostring(name) end
    return "--"
end)

-- Atualizacao em tempo real + aviso de expiracao (roda mesmo com o painel oculto)
local expiredFired = false
local infoAcc = 0
track(RunService.Heartbeat:Connect(function(dt)
    if not isLicenseAuthorized() then return end
    fpsAvg += (1 / math.max(dt, 1e-3) - fpsAvg) * 0.08
    infoAcc += dt
    if infoAcc < 0.25 then return end
    infoAcc = 0
    local st = keyState()
    if st == "expired" then
        if not expiredFired then
            expiredFired = true
            if type(env.StarlingOnKeyExpired) == "function" then
                task.spawn(env.StarlingOnKeyExpired)
            end
        end
    else
        expiredFired = false
    end
    if visible and activeTab == "info" then infoRefresh() end
end))
infoRefresh()
end

selectTab("visuals")
for _, t in pairs(tabs) do t.ind.Size = UDim2.fromOffset(3, 0) end
tabs.visuals.ind.Size = UDim2.fromOffset(3, 18)

----------------------------------------------------------------------
-- Notificacoes (toasts) e watermark
----------------------------------------------------------------------
local toastHolder = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -70),
    Size = UDim2.fromOffset(360, 170),
    BackgroundTransparency = 1,
    Parent = gui,
}, {
    create("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }),
})
local toastCount = 0

notify = function(text)
    if not S.Notifications or unloading then return end
    toastCount += 1
    local toast = create("CanvasGroup", {
        Size = UDim2.fromOffset(0, 34),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Theme.Panel,
        GroupTransparency = 1,
        LayoutOrder = toastCount,
        Parent = toastHolder,
    }, {
        corner(10),
        stroke(Theme.Border, 1.2, 0),
        create("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
        create("TextLabel", {
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 34),
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextColor3 = Theme.Text,
            Text = text,
        }),
    })
    tween(toast, 0.25, { GroupTransparency = 0 })
    task.delay(2.4, function()
        if not toast.Parent then return end
        tween(toast, 0.3, { GroupTransparency = 1 })
        task.delay(0.35, function() pcall(function() toast:Destroy() end) end)
    end)
end

----------------------------------------------------------------------
-- Salvar / carregar configuracao
----------------------------------------------------------------------
local function serialize()
    local out = {}
    for k, v in pairs(S) do
        local t = typeof(v)
        if t == "Color3" then
            out[k] = { __c = { v.R, v.G, v.B } }
        elseif t == "boolean" or t == "number" or t == "string" then
            out[k] = v
        end
    end
    return HttpService:JSONEncode(out)
end

local function deserialize(json)
    local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
    if not ok or type(data) ~= "table" then return false end
    for k, v in pairs(data) do
        local cur = S[k]
        if cur ~= nil then
            if typeof(cur) == "Color3" then
                if type(v) == "table" and type(v.__c) == "table" then
                    S[k] = Color3.new(v.__c[1] or 0, v.__c[2] or 0, v.__c[3] or 0)
                end
            elseif typeof(cur) == type(v) then
                S[k] = v
            end
        end
    end
    return true
end

refreshAll = function()
    if visible then mainScale.Scale = uiScale() end
    applyTheme()
    applyLanguage()
    updateSwatches()
end

saveConfig = function()
    if not (writefile and makefolder) then
        notify(T("n_nofs"))
        return
    end
    local ok = pcall(function()
        if isfolder and not isfolder(CFG_FOLDER) then makefolder(CFG_FOLDER) end
        writefile(CFG_FILE, serialize())
    end)
    if ok then notify(T("n_saved")) else notify(T("n_nofs")) end
end

loadConfig = function(silent)
    if not (readfile and isfile) then
        if not silent then notify(T("n_nofs")) end
        return
    end
    local ok, exists = pcall(isfile, CFG_FILE)
    if not (ok and exists) then
        if not silent then notify(T("n_nofile")) end
        return
    end
    local ok2, raw = pcall(readfile, CFG_FILE)
    if ok2 and deserialize(raw) then
        refreshAll()
        if not silent then notify(T("n_loaded")) end
    end
end

resetConfig = function()
    for k, v in pairs(DEFAULTS) do S[k] = v end
    refreshAll()
    notify(T("n_reset"))
end

----------------------------------------------------------------------
-- Motor do ESP (overlay com elementos de interface)
----------------------------------------------------------------------
local R15_BONES = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local R6_BONES = {
    { "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
    { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

----------------------------------------------------------------------
-- Alvos (jogadores + NPCs) e utilidades compartilhadas
----------------------------------------------------------------------
local NPCS = {}
local npcScanned = false

local function considerHumanoid(h)
    local m = h.Parent
    if m and m:IsA("Model") and m ~= LocalPlayer.Character then NPCS[m] = true end
end

local function ensureNPCScan()
    if npcScanned then return end
    npcScanned = true
    track(workspace.DescendantAdded:Connect(function(d)
        if d:IsA("Humanoid") then considerHumanoid(d) end
    end))
    track(workspace.DescendantRemoving:Connect(function(d)
        if d:IsA("Humanoid") and d.Parent then NPCS[d.Parent] = nil end
    end))
    task.spawn(function()
        local n = 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if unloading then return end
            if d:IsA("Humanoid") then considerHumanoid(d) end
            n += 1
            if n % 2500 == 0 then task.wait() end
        end
    end)
end

-- fn(chave, personagem, jogador|nil)
local function forEachTarget(withNPCs, fn)
    local myChar = LocalPlayer.Character
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then fn(p, p.Character, p) end
    end
    if withNPCs then
        ensureNPCScan()
        for m in pairs(NPCS) do
            if not m.Parent then
                NPCS[m] = nil
            elseif m ~= myChar and not Players:GetPlayerFromCharacter(m) then
                fn(m, m, nil)
            end
        end
    end
end

-- Time do jogador: Team do Roblox, cor do time ou atributos comuns (no jogador ou no personagem)
local teamsMatter, sameTeam, isAlive
do
    -- Time do jogador: Team do Roblox, cor do time ou atributos comuns (no jogador ou no personagem)
    local TEAM_ATTRS = { "Team", "TeamName", "TeamId", "TeamID", "team", "teamId", "Side", "Faction", "Squad" }
    local teamMemo = setmetatable({}, { __mode = "k" })

    local function teamKeyRaw(plr, char)
        if plr then
            local t = plr.Team
            if t then return "T:" .. t.Name end
            if not plr.Neutral then return "C:" .. tostring(plr.TeamColor) end
            for _, a in ipairs(TEAM_ATTRS) do
                local v = plr:GetAttribute(a)
                if v ~= nil then return "A:" .. tostring(v) end
            end
        end
        if char then
            for _, a in ipairs(TEAM_ATTRS) do
                local v = char:GetAttribute(a)
                if v ~= nil then return "A:" .. tostring(v) end
            end
            local tv = char:FindFirstChild("Team")
            if tv and tv:IsA("ValueBase") then return "V:" .. tostring(tv.Value) end
        end
        return nil
    end

    local function teamKey(plr)
        local m = teamMemo[plr]
        local now = os.clock()
        if m and now - m.t < 0.25 then return m.k end
        local k = teamKeyRaw(plr, plr.Character)
        teamMemo[plr] = { k = k, t = now }
        return k
    end

    -- Times so contam se o jogo realmente tem mais de um time
    local teamsCache, teamsStamp = false, 0
    teamsMatter = function()
        local now = os.clock()
        if now - teamsStamp > 1 then
            teamsStamp = now
            local seen, n = {}, 0
            for _, p in ipairs(Players:GetPlayers()) do
                local key = teamKey(p) or "none"
                if not seen[key] then
                    seen[key] = true
                    n += 1
                end
            end
            teamsCache = n > 1
        end
        return teamsCache
    end

    sameTeam = function(plr)
        if not plr or not teamsMatter() then return false end
        local mine = teamKey(LocalPlayer)
        if mine == nil then return false end
        return mine == teamKey(plr)
    end

    -- Vivo de verdade: vida > 0, estado nao e Dead e sem marcas de morte/derrubado
    local DEAD_ATTRS = { "Dead", "IsDead", "dead", "isDead", "Died", "Downed", "Knocked", "KnockedOut" }
    isAlive = function(char)
        if not char or not char.Parent then return false end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if hum.Health <= 0.01 then return false end
            local ok, st = pcall(hum.GetState, hum)
            if ok and st == Enum.HumanoidStateType.Dead then return false end
        end
        for _, a in ipairs(DEAD_ATTRS) do
            if char:GetAttribute(a) == true then return false end
        end
        return true
    end
end

local function charParts(char)
    if not char or not char.Parent then return end
    if not isAlive(char) then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
        or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart")
    if not root then return end
    return hum, root
end

----------------------------------------------------------------------
-- Motor do ESP (overlay com elementos de interface)
----------------------------------------------------------------------
local ESP = {}
local espFrame = 0

local function createEntry(key)
    if ESP[key] then return ESP[key] end
    local holder = create("Frame", {
        Name = "e",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = espGui,
    })
    local e = { Holder = holder, Bones = {}, Parts = {}, PartsStamp = 0 }

    e.BoxOutline = create("Frame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = holder,
    }, { stroke(Color3.new(0, 0, 0), 3, 0.45) })
    e.BoxStroke = stroke(Color3.new(1, 1, 1), 1.5, 0)
    e.Box = create("Frame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = holder,
    }, { e.BoxStroke })
    e.Tracer = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Parent = holder,
    })

    local function text(anchor, size, font, h)
        return create("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = anchor,
            Size = UDim2.fromOffset(240, h),
            Font = font,
            TextSize = size,
            TextStrokeTransparency = 0.35,
            TextStrokeColor3 = Color3.new(0, 0, 0),
            Parent = holder,
        })
    end
    e.Name = text(Vector2.new(0.5, 1), 13, Enum.Font.GothamBold, 16)
    e.Dist = text(Vector2.new(0.5, 0), 12, Enum.Font.GothamMedium, 14)
    e.Info = text(Vector2.new(0.5, 0), 12, Enum.Font.GothamMedium, 14)

    e.HealthBack = create("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        Parent = holder,
    })
    e.Health = create("Frame", { BorderSizePixel = 0, Parent = holder })

    ESP[key] = e
    return e
end

local function removeEntry(key)
    local e = ESP[key]
    if not e then return end
    pcall(function() e.Holder:Destroy() end)
    if e.Chams then pcall(function() e.Chams:Destroy() end) end
    ESP[key] = nil
end

local function refreshParts(e, char)
    local now = os.clock()
    if e.Char == char and now - e.PartsStamp < 1 then return end
    e.Char = char
    e.PartsStamp = now
    table.clear(e.Parts)
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("BasePart") then e.Parts[#e.Parts + 1] = c end
    end
end

-- caixa alinhada ao mundo que envolve o corpo (usa o tamanho original da cabeca)
local function bodyBounds(e)
    local minV, maxV
    for _, part in ipairs(e.Parts) do
        if part.Parent then
            local cf = part.CFrame
            local o = HB.orig[part]
            local sz = o and o.Size or part.Size
            local hx, hy, hz = sz.X / 2, sz.Y / 2, sz.Z / 2
            local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
            local ex = math.abs(r.X) * hx + math.abs(u.X) * hy + math.abs(l.X) * hz
            local ey = math.abs(r.Y) * hx + math.abs(u.Y) * hy + math.abs(l.Y) * hz
            local ez = math.abs(r.Z) * hx + math.abs(u.Z) * hy + math.abs(l.Z) * hz
            local p = cf.Position
            local lo = Vector3.new(p.X - ex, p.Y - ey, p.Z - ez)
            local hi = Vector3.new(p.X + ex, p.Y + ey, p.Z + ez)
            if not minV then
                minV, maxV = lo, hi
            else
                minV, maxV = minV:Min(lo), maxV:Max(hi)
            end
        end
    end
    return minV, maxV
end

local function update()
    local cam = Camera
    if not cam then return end
    espFrame += 1
    local frame = espFrame
    local viewport = cam.ViewportSize
    local camPos = cam.CFrame.Position
    local rainbow = getRainbow()
    local useTeam = S.TeamCheck and teamsMatter()
    local function pick(key, rgbKey)
        if S[rgbKey] then return rainbow end
        return S[key]
    end

    local function process(key, char, plr)
        local hum, root = charParts(char)
        if not root then return end
        if useTeam and sameTeam(plr) then return end
        local dist = (camPos - root.Position).Magnitude
        if dist > S.MaxDistance then return end

        local e = createEntry(key)
        e.seen = frame

        -- Chams
        if S.Chams then
            if not e.Chams or e.Chams.Parent ~= char then
                if e.Chams then pcall(function() e.Chams:Destroy() end) end
                e.Chams = create("Highlight", {
                    Name = "StarlingChams",
                    DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                    Parent = char,
                })
            end
            local hl = e.Chams
            hl.FillColor = pick("ChamsFill", "ChamsRGB")
            hl.OutlineColor = pick("ChamsOutline", "ChamsRGB")
            hl.FillTransparency = S.ChamsTransparency / 100
            hl.Enabled = true
        elseif e.Chams then
            e.Chams.Enabled = false
        end

        refreshParts(e, char)
        local minV, maxV = bodyBounds(e)
        if not minV then
            local rp = root.Position
            minV, maxV = rp - Vector3.new(1, 3, 1), rp + Vector3.new(1, 3, 1)
        end
        local mx, mz = (minV.X + maxV.X) / 2, (minV.Z + maxV.Z) / 2
        local topV = cam:WorldToViewportPoint(Vector3.new(mx, maxV.Y + 0.1, mz))
        local botV = cam:WorldToViewportPoint(Vector3.new(mx, minV.Y, mz))
        if topV.Z <= 0 or botV.Z <= 0 then
            e.Holder.Visible = false
            return
        end

        local hStuds = math.max(maxV.Y - minV.Y + 0.1, 0.5)
        local wStuds = math.max(hStuds * 0.5, math.max(maxV.X - minV.X, maxV.Z - minV.Z) * 0.8)
        local height = math.floor(math.max(botV.Y - topV.Y, 4))
        local width = math.floor(math.max(height * wStuds / hStuds, 4))
        local cx = math.floor((topV.X + botV.X) / 2)
        local x = cx - math.floor(width / 2)
        local y = math.floor(topV.Y)

        -- Box
        e.Box.Visible = S.Box
        e.BoxOutline.Visible = S.Box
        if S.Box then
            local pos = UDim2.fromOffset(x, y)
            local size = UDim2.fromOffset(width, height)
            e.Box.Position = pos
            e.Box.Size = size
            e.BoxOutline.Position = pos
            e.BoxOutline.Size = size
            e.BoxStroke.Color = pick("BoxColor", "BoxRGB")
        end

        -- Linha
        e.Tracer.Visible = S.Tracer
        if S.Tracer then
            setLine(e.Tracer, Vector2.new(viewport.X / 2, viewport.Y), Vector2.new(cx, y + height), 2)
            e.Tracer.BackgroundColor3 = pick("TracerColor", "TracerRGB")
        end

        -- Nome
        e.Name.Visible = S.Name
        if S.Name then
            e.Name.Text = plr and plr.DisplayName or char.Name
            e.Name.Position = UDim2.fromOffset(cx, y - 3)
            e.Name.TextColor3 = pick("NameColor", "NameRGB")
        end

        -- Distancia, arma e vida em texto (empilhados embaixo da caixa)
        local lineY = y + height + 3
        e.Dist.Visible = S.Distance
        if S.Distance then
            e.Dist.Text = string.format("%d studs", math.floor(dist))
            e.Dist.Position = UDim2.fromOffset(cx, lineY)
            e.Dist.TextColor3 = pick("DistanceColor", "DistanceRGB")
            lineY += 14
        end
        local info = {}
        if S.Weapon then
            local tool = char:FindFirstChildOfClass("Tool")
            info[#info + 1] = tool and tool.Name or "-"
        end
        if S.HealthText and hum then
            info[#info + 1] = string.format("%d/%d HP", math.floor(hum.Health), math.floor(hum.MaxHealth))
        end
        e.Info.Visible = #info > 0
        if #info > 0 then
            e.Info.Text = table.concat(info, "  |  ")
            e.Info.Position = UDim2.fromOffset(cx, lineY)
            e.Info.TextColor3 = S.Weapon and pick("WeaponColor", "WeaponRGB") or pick("DistanceColor", "DistanceRGB")
        end

        -- Vida (barra)
        local showBar = S.Health and hum ~= nil
        e.HealthBack.Visible = showBar
        e.Health.Visible = showBar
        if showBar then
            local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            local bx = x - 7
            e.HealthBack.Position = UDim2.fromOffset(bx - 1, y - 1)
            e.HealthBack.Size = UDim2.fromOffset(4, height + 2)
            e.Health.Position = UDim2.fromOffset(bx, y + math.floor(height * (1 - ratio)))
            e.Health.Size = UDim2.fromOffset(2, math.max(math.floor(height * ratio), 1))
            if S.HealthRGB then
                e.Health.BackgroundColor3 = rainbow
            elseif S.HealthGradient then
                e.Health.BackgroundColor3 = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 255, 120), ratio)
            else
                e.Health.BackgroundColor3 = S.HealthColor
            end
        end

        -- Esqueleto
        if S.Skeleton then
            local r15 = hum and hum.RigType == Enum.HumanoidRigType.R15 or char:FindFirstChild("UpperTorso") ~= nil
            local bones = r15 and R15_BONES or R6_BONES
            local color = pick("SkeletonColor", "SkeletonRGB")
            for i, pair in ipairs(bones) do
                local line = e.Bones[i]
                if not line then
                    line = create("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        BorderSizePixel = 0,
                        Visible = false,
                        Parent = e.Holder,
                    })
                    e.Bones[i] = line
                end
                local a = char:FindFirstChild(pair[1])
                local b = char:FindFirstChild(pair[2])
                if a and b then
                    local av = cam:WorldToViewportPoint(a.Position)
                    local bv = cam:WorldToViewportPoint(b.Position)
                    if av.Z > 0 and bv.Z > 0 then
                        setLine(line, Vector2.new(av.X, av.Y), Vector2.new(bv.X, bv.Y), 2)
                        line.BackgroundColor3 = color
                        line.Visible = true
                    else
                        line.Visible = false
                    end
                else
                    line.Visible = false
                end
            end
            for i = #bones + 1, #e.Bones do e.Bones[i].Visible = false end
        else
            for _, line in ipairs(e.Bones) do line.Visible = false end
        end

        e.Holder.Visible = true
    end

    if S.Enabled then forEachTarget(S.ShowNPCs, process) end

    for key, e in pairs(ESP) do
        if e.seen ~= frame then
            e.Holder.Visible = false
            if e.Chams then e.Chams.Enabled = false end
            if typeof(key) == "Instance" and (not S.ShowNPCs or not key.Parent) then
                removeEntry(key)
            end
        end
    end
end

track(Players.PlayerRemoving:Connect(function(p)
    removeEntry(p)
end))

----------------------------------------------------------------------
-- ESP de itens (Tools no chao e ProximityPrompts)
----------------------------------------------------------------------
local ITEMS = {}
local itemScanned = false
local itemLabels = {}

local function considerItem(d)
    if d:IsA("Tool") then
        local par = d.Parent
        if par and not par:FindFirstChildOfClass("Humanoid") then ITEMS[d] = true end
    elseif d:IsA("ProximityPrompt") then
        ITEMS[d] = true
    end
end

local function ensureItemScan()
    if itemScanned then return end
    itemScanned = true
    track(workspace.DescendantAdded:Connect(considerItem))
    track(workspace.DescendantRemoving:Connect(function(d) ITEMS[d] = nil end))
    task.spawn(function()
        local n = 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if unloading then return end
            considerItem(d)
            n += 1
            if n % 2500 == 0 then task.wait() end
        end
    end)
end

local function itemInfo(obj)
    if obj:IsA("Tool") then
        local h = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
        return h and h.Position, obj.Name
    end
    local par = obj.Parent
    local pos
    if par then
        if par:IsA("BasePart") then
            pos = par.Position
        elseif par:IsA("Attachment") then
            pos = par.WorldPosition
        elseif par:IsA("Model") then
            pos = par:GetPivot().Position
        end
    end
    local nm = obj.ObjectText ~= "" and obj.ObjectText
        or obj.ActionText ~= "" and obj.ActionText
        or par and par.Name or "Item"
    return pos, nm
end

local function updateItems()
    local cam = Camera
    if not cam then return end
    if not S.ItemESP or not S.Enabled then
        for _, l in ipairs(itemLabels) do l.Visible = false end
        return
    end
    ensureItemScan()
    local camPos = cam.CFrame.Position
    local color = S.ItemRGB and getRainbow() or S.ItemColor
    local n = 0
    for obj in pairs(ITEMS) do
        if not obj.Parent then
            ITEMS[obj] = nil
        else
            local pos, nm = itemInfo(obj)
            if pos then
                local d = (pos - camPos).Magnitude
                if d <= S.ItemMaxDist then
                    local sp = cam:WorldToViewportPoint(pos)
                    if sp.Z > 0 then
                        n += 1
                        if n > 70 then
                            n = 70
                            break
                        end
                        local l = itemLabels[n]
                        if not l then
                            l = create("TextLabel", {
                                BackgroundTransparency = 1,
                                AnchorPoint = Vector2.new(0.5, 0.5),
                                Size = UDim2.fromOffset(200, 14),
                                Font = Enum.Font.GothamMedium,
                                TextSize = 12,
                                TextStrokeTransparency = 0.35,
                                TextStrokeColor3 = Color3.new(0, 0, 0),
                                Parent = espGui,
                            })
                            itemLabels[n] = l
                        end
                        l.Text = string.format("%s [%d]", nm, math.floor(d))
                        l.Position = UDim2.fromOffset(sp.X, sp.Y)
                        l.TextColor3 = color
                        l.Visible = true
                    end
                end
            end
        end
    end
    for i = n + 1, #itemLabels do itemLabels[i].Visible = false end
end

----------------------------------------------------------------------
-- Aimbot (universal) + hitbox da cabeca
----------------------------------------------------------------------
local AIM = { target = nil, accX = 0, accY = 0, cf = nil }

local fovFrame = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
    Parent = espGui,
}, { create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
local fovStroke = create("UIStroke", {
    Thickness = 1.5,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Parent = fovFrame,
})
local targetLine = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    BorderSizePixel = 0,
    Visible = false,
    Parent = espGui,
})

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true

-- Deteccao de tiro: Tool.Activated (PC e celular) + botao do mouse + toque em botao de UI
local toolDown = false
local toolConns = {}
local function clearToolConns()
    for _, c in ipairs(toolConns) do pcall(function() c:Disconnect() end) end
    table.clear(toolConns)
    toolDown = false
end
local function hookTool(tool)
    toolConns[#toolConns + 1] = tool.Activated:Connect(function() toolDown = true end)
    toolConns[#toolConns + 1] = tool.Deactivated:Connect(function() toolDown = false end)
    toolConns[#toolConns + 1] = tool.Unequipped:Connect(function() toolDown = false end)
end
local function hookCharacter(char)
    clearToolConns()
    if not char then return end
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("Tool") then hookTool(c) end
    end
    toolConns[#toolConns + 1] = char.ChildAdded:Connect(function(c)
        if c:IsA("Tool") then hookTool(c) end
    end)
end
hookCharacter(LocalPlayer.Character)
track(LocalPlayer.CharacterAdded:Connect(hookCharacter))

local isShooting
do
    local lastShoot = 0

    -- ha algum dedo "parado" na tela? (arrastar a camera nao conta como atirar)
    local function stationaryTouch()
        for input, f in pairs(FG.fingers) do
            local st = input.UserInputState
            if st ~= Enum.UserInputState.End and st ~= Enum.UserInputState.Cancel and not f.panned then
                return true
            end
        end
        return false
    end

    local function rawShooting()
        if FG.count() >= 3 then return false end  -- gesto de 3 dedos nunca e tiro
        if toolDown and (UserInputService.MouseEnabled or stationaryTouch()) then return true end
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then return true end
        for input in pairs(touches) do
            local st = input.UserInputState
            if st == Enum.UserInputState.End or st == Enum.UserInputState.Cancel then
                touches[input] = nil
                touchCount = math.max(touchCount - 1, 0)
            else
                return true
            end
        end
        return false
    end

    isShooting = function()
        local now = os.clock()
        if rawShooting() then
            lastShoot = now
            return true
        end
        return now - lastShoot < 0.12
    end
end

local function aimActive()
    if S.AimMode == "Always" then return true end
    if S.AimMode == "Shoot" then return isShooting() end
    return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
end

-- Onde a mira realmente esta: centro da tela se o mouse esta travado (1a pessoa / shift lock), senao o cursor
local function aimReference(cam)
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter or not UserInputService.MouseEnabled then
        local vs = cam.ViewportSize
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    local m = UserInputService:GetMouseLocation()
    return Vector2.new(m.X, m.Y)
end

local function fovOrigin(cam)
    if S.FovOrigin == "Mouse" then
        local m = UserInputService:GetMouseLocation()
        return Vector2.new(m.X, m.Y)
    elseif S.FovOrigin == "Center" then
        local vs = cam.ViewportSize
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    return aimReference(cam)
end

local function partPosition(char, root, which)
    local head = char:FindFirstChild("Head")
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or root
    if which == "Head" then
        return ((head and head:IsA("BasePart")) and head or torso).Position
    elseif which == "Neck" then
        if head and head:IsA("BasePart") then
            local hs = (HB.orig[head] and HB.orig[head].Size.Y) or head.Size.Y
            return head.Position - head.CFrame.UpVector * (hs / 2)
        end
        return torso.Position
    end
    return torso.Position
end

-- Raio que ignora vidro/partes invisiveis e o proprio corpo de personagens
local visibleFrom
do
local function rayClear(cam, point, char)
    local origin = cam.CFrame.Position
    local filter = { cam, char }
    if LocalPlayer.Character then filter[#filter + 1] = LocalPlayer.Character end
    for _ = 1, 6 do
        rayParams.FilterDescendantsInstances = filter
        local hit = workspace:Raycast(origin, point - origin, rayParams)
        if not hit then return true end
        local inst = hit.Instance
        if inst:IsA("Terrain") then return false end
        local model = inst:FindFirstAncestorWhichIsA("Model")
        local isChar = model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
        if isChar or inst.Transparency >= 0.95 then
            filter[#filter + 1] = isChar and model or inst
        else
            return false
        end
    end
    return false
end

visibleFrom = function(cam, point, char)
    if rayClear(cam, point, char) then return true end
    local cf = cam.CFrame
    local r, u = cf.RightVector * 0.45, cf.UpVector * 0.45
    return rayClear(cam, point + u, char) or rayClear(cam, point - u, char)
        or rayClear(cam, point + r, char) or rayClear(cam, point - r, char)
end
end

local function evaluate(char, plr, cam, origin, camPos)
    local _, root = charParts(char)
    if not root then return end
    if S.AimTeamCheck and sameTeam(plr) then return end
    local dist = (camPos - root.Position).Magnitude
    if dist > S.AimMaxDist then return end

    local choices = S.AimPart == "Auto" and { "Head", "Neck", "Chest" } or { S.AimPart }
    local best
    for _, which in ipairs(choices) do
        local point = partPosition(char, root, which)
        if S.AimPrediction > 0 then
            point = point + root.AssemblyLinearVelocity * (S.AimPrediction / 1000)
        end
        local sp = cam:WorldToViewportPoint(point)
        local screenDist = (Vector2.new(sp.X, sp.Y) - origin).Magnitude
        local ok = true
        if not S.AimNearest and (sp.Z <= 0 or screenDist > S.FovSize) then ok = false end
        if ok and S.AimWallCheck and not visibleFrom(cam, point, char) then ok = false end
        if ok and (not best or screenDist < best.screen) then
            best = { char = char, point = point, dist = dist, screen = screenDist, sp = sp }
        end
    end
    return best
end

local function findTarget(cam, origin)
    local camPos = cam.CFrame.Position
    if S.AimSticky and AIM.target and AIM.target.Parent then
        local c = evaluate(AIM.target, Players:GetPlayerFromCharacter(AIM.target), cam, origin, camPos)
        if c then return c end
    end
    local best
    forEachTarget(S.AimNPCs, function(_, char, plr)
        local c = evaluate(char, plr, cam, origin, camPos)
        if c then
            c.score = S.AimNearest and c.dist or c.screen
            if not best or c.score < best.score then best = c end
        end
    end)
    return best
end

local function updateFov(origin)
    local show = S.Aimbot and S.FovVisible
    fovFrame.Visible = show
    if not show then return end
    local d = S.FovSize * 2
    local c = S.FovRGB and getRainbow() or S.FovColor
    fovFrame.Size = UDim2.fromOffset(d, d)
    fovFrame.Position = UDim2.fromOffset(origin.X, origin.Y)
    fovFrame.BackgroundColor3 = c
    fovFrame.BackgroundTransparency = S.FovFilled and 0.88 or 1
    fovStroke.Color = c
    fovStroke.Thickness = S.FovThickness
end

-- Gira a camera para que o ponto caia EXATAMENTE no pixel da mira.
-- Mantem o proprio estado (AIM.cf): o script de camera do jogo reescreve o CFrame
-- todo frame, entao suavizar a partir dele deixava a mira sempre ao lado da cabeca.
local aimCamera
do
local LOCK_ANGLE = math.rad(2.5)

aimCamera = function(cam, ref, point, alpha)
    local camCF = cam.CFrame
    local camPos = camCF.Position
    local want = point - camPos
    if want.Magnitude < 0.05 then return end
    local base = camCF
    if AIM.cf then base = CFrame.new(camPos) * (AIM.cf - AIM.cf.Position) end
    local pixel = camCF:VectorToObjectSpace(cam:ViewportPointToRay(ref.X, ref.Y).Direction)
    local cur = base:VectorToWorldSpace(pixel).Unit
    local goal = want.Unit
    local ang = math.acos(math.clamp(cur:Dot(goal), -1, 1))
    if ang < 1e-5 then
        AIM.cf = base
        cam.CFrame = base
        return
    end
    local axis = cur:Cross(goal)
    if axis.Magnitude < 1e-6 then return end
    local a = ang <= LOCK_ANGLE and 1 or alpha
    local rotated = CFrame.fromAxisAngle(axis.Unit, ang * a) * (base - base.Position)
    AIM.cf = rotated + camPos
    cam.CFrame = AIM.cf
end
end

local function aimStep(dt)
    local cam = Camera
    if not cam then return end
    local origin = fovOrigin(cam)
    updateFov(origin)

    local active = S.Aimbot and aimActive() and not (S.AimPauseOnMenu and visible)
    if not active then
        AIM.target = nil
        AIM.cf = nil
        AIM.accX, AIM.accY = 0, 0
        targetLine.Visible = false
        return
    end

    local t = findTarget(cam, origin)
    if not t then
        AIM.target = nil
        AIM.cf = nil
        AIM.accX, AIM.accY = 0, 0
        targetLine.Visible = false
        return
    end
    AIM.target = t.char

    local sm = math.clamp(S.AimSmooth / 100, 0, 0.98)
    local alpha = 1 - sm ^ (math.clamp(dt, 0, 0.1) * 60)

    if S.AimMethod == "Mouse" and mousemoverel and t.sp.Z > 0 then
        AIM.cf = nil
        local ref = aimReference(cam)
        local errPx = (Vector2.new(t.sp.X, t.sp.Y) - ref).Magnitude
        local a = errPx <= 14 and 1 or alpha
        AIM.accX += (t.sp.X - ref.X) * a
        AIM.accY += (t.sp.Y - ref.Y) * a
        local ix = AIM.accX >= 0 and math.floor(AIM.accX) or math.ceil(AIM.accX)
        local iy = AIM.accY >= 0 and math.floor(AIM.accY) or math.ceil(AIM.accY)
        if ix ~= 0 or iy ~= 0 then
            AIM.accX -= ix
            AIM.accY -= iy
            pcall(mousemoverel, ix, iy)
        end
    else
        AIM.accX, AIM.accY = 0, 0
        aimCamera(cam, aimReference(cam), t.point, alpha)
    end

    if S.TargetLine and t.sp.Z > 0 then
        setLine(targetLine, origin, Vector2.new(t.sp.X, t.sp.Y), 1.5)
        targetLine.BackgroundColor3 = S.TargetLineRGB and getRainbow() or S.TargetLineColor
        targetLine.Visible = true
    else
        targetLine.Visible = false
    end
end

-- prioridade maxima: roda depois do script de camera do jogo
RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Last.Value, function(dt)
    if not isLicenseAuthorized() then return end
    pcall(aimStep, dt)
end)

-- Hitbox da cabeca
local function hbRestore(head)
    local o = HB.orig[head]
    if not o then return end
    HB.orig[head] = nil
    pcall(function()
        head.Size = o.Size
        head.Transparency = o.Transparency
        head.CanCollide = o.CanCollide
        head.Massless = o.Massless
        head.Color = o.Color
    end)
end

local function hbStep()
    if not S.Hitbox then
        if next(HB.orig) ~= nil then
            for head in pairs(HB.orig) do hbRestore(head) end
        end
        return
    end
    local size = S.HitboxSize
    local color = S.HitboxRGB and getRainbow() or S.HitboxColor
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local head = char and char:FindFirstChild("Head")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local ok = head ~= nil and head:IsA("BasePart") and hum ~= nil and hum.Health > 0
            if ok and S.AimTeamCheck and sameTeam(plr) then ok = false end
            if ok then
                if not HB.orig[head] then
                    HB.orig[head] = {
                        Size = head.Size,
                        Transparency = head.Transparency,
                        CanCollide = head.CanCollide,
                        Massless = head.Massless,
                        Color = head.Color,
                    }
                end
                head.Size = Vector3.new(size, size, size)
                head.Transparency = 1 - S.HitboxOpacity / 100
                head.CanCollide = false
                head.Massless = true
                head.Color = color
            elseif head then
                hbRestore(head)
            end
        end
    end
end

track(RunService.Heartbeat:Connect(function()
    if not isLicenseAuthorized() then return end
    pcall(hbStep)
end))

----------------------------------------------------------------------
-- Mundo: fullbright, sem neblina, FOV e zoom
----------------------------------------------------------------------
local Lighting = cloneref(game:GetService("Lighting"))
local LIGHT = { fb = nil, fog = nil }

local function restoreLighting()
    if LIGHT.fb then
        for k, v in pairs(LIGHT.fb) do pcall(function() Lighting[k] = v end) end
        LIGHT.fb = nil
    end
    if LIGHT.fog then
        pcall(function()
            Lighting.FogStart = LIGHT.fog.FogStart
            Lighting.FogEnd = LIGHT.fog.FogEnd
        end)
        for a, d in pairs(LIGHT.fog.atmos) do
            if a.Parent then pcall(function() a.Density = d end) end
        end
        LIGHT.fog = nil
    end
end

local function lightingStep()
    if S.Fullbright then
        if not LIGHT.fb then
            LIGHT.fb = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                GlobalShadows = Lighting.GlobalShadows,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
            }
        end
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
    elseif LIGHT.fb then
        for k, v in pairs(LIGHT.fb) do pcall(function() Lighting[k] = v end) end
        LIGHT.fb = nil
    end

    if S.NoFog then
        if not LIGHT.fog then
            LIGHT.fog = { FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd, atmos = {} }
        end
        Lighting.FogStart = 1e6
        Lighting.FogEnd = 1e6 + 1000
        for _, a in ipairs(Lighting:GetChildren()) do
            if a:IsA("Atmosphere") then
                if LIGHT.fog.atmos[a] == nil then LIGHT.fog.atmos[a] = a.Density end
                a.Density = 0
            end
        end
    elseif LIGHT.fog then
        restoreLighting()
    end
end

local CAMFOV = { orig = nil, cur = nil }
local function restoreCam()
    if CAMFOV.orig and Camera then pcall(function() Camera.FieldOfView = CAMFOV.orig end) end
    CAMFOV.orig = nil
end

local function camStep(dt)
    local cam = Camera
    if not cam then return end
    local zoomHeld = false
    if S.Zoom and S.ZoomKey ~= "None" then
        local ok, kc = pcall(function() return Enum.KeyCode[S.ZoomKey] end)
        zoomHeld = ok and kc ~= nil and UserInputService:IsKeyDown(kc)
    end
    local goal
    if zoomHeld then
        goal = S.ZoomFov
    elseif S.CamFov then
        goal = S.CamFovValue
    end
    local k = math.clamp(dt * 14, 0, 1)
    if goal then
        if not CAMFOV.orig then
            CAMFOV.orig = cam.FieldOfView
            CAMFOV.cur = cam.FieldOfView
        end
        CAMFOV.cur = CAMFOV.cur + (goal - CAMFOV.cur) * k
        cam.FieldOfView = CAMFOV.cur
    elseif CAMFOV.orig then
        CAMFOV.cur = CAMFOV.cur + (CAMFOV.orig - CAMFOV.cur) * k
        cam.FieldOfView = CAMFOV.cur
        if math.abs(CAMFOV.cur - CAMFOV.orig) < 0.3 then
            cam.FieldOfView = CAMFOV.orig
            CAMFOV.orig = nil
        end
    end
end

RunService:BindToRenderStep(BIND_NAME .. "Cam", Enum.RenderPriority.Last.Value, function(dt)
    if not isLicenseAuthorized() then return end
    pcall(camStep, dt)
end)

----------------------------------------------------------------------
-- Radar 2D, contagem de inimigos e alerta de "te olhando"
----------------------------------------------------------------------
local radar = create("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -14, 0, 14),
    Size = UDim2.fromOffset(S.RadarSize, S.RadarSize),
    BackgroundColor3 = Color3.fromRGB(12, 14, 20),
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true,
    Parent = espGui,
}, {
    create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
    create("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.6, Thickness = 1.5 }),
})
create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.8, BorderSizePixel = 0, Parent = radar,
})
create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.8, BorderSizePixel = 0, Parent = radar,
})
create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0, ZIndex = 3, Parent = radar,
}, { create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })

local radarDots = {}
local function getDot(i)
    local d = radarDots[i]
    if not d then
        d = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(7, 7),
            BorderSizePixel = 0,
            ZIndex = 2,
            Visible = false,
            Parent = radar,
        }, { create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
        radarDots[i] = d
    end
    return d
end

local hudCount = newLabel({
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = Color3.new(1, 1, 1),
    TextXAlignment = Enum.TextXAlignment.Center,
    TextStrokeTransparency = 0.3,
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 14),
    Size = UDim2.fromOffset(300, 20),
    Visible = false,
    Parent = espGui,
})
local hudLook = newLabel({
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = Color3.fromRGB(255, 70, 80),
    TextXAlignment = Enum.TextXAlignment.Center,
    TextStrokeTransparency = 0.3,
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 38),
    Size = UDim2.fromOffset(360, 20),
    Visible = false,
    Parent = espGui,
})

local function hudStep()
    local cam = Camera
    if not cam then return end
    local wantRadar, wantCount, wantLook = S.Radar, S.EnemyCount, S.LookAlert
    radar.Visible = wantRadar
    hudCount.Visible = wantCount
    hudLook.Visible = wantLook
    if not (wantRadar or wantCount or wantLook) then return end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar.PrimaryPart)
    local myPos = myRoot and myRoot.Position or cam.CFrame.Position

    local size = S.RadarSize
    if radar.Size.X.Offset ~= size then radar.Size = UDim2.fromOffset(size, size) end
    local half = size / 2
    local range = S.RadarRange

    local look = cam.CFrame.LookVector
    local fwd = Vector3.new(look.X, 0, look.Z)
    if fwd.Magnitude < 0.001 then fwd = Vector3.new(0, 0, -1) else fwd = fwd.Unit end
    local right = fwd:Cross(Vector3.yAxis)

    local dotCount, nearCount = 0, 0
    local lookers = {}
    local useTeam = teamsMatter()

    forEachTarget(S.ShowNPCs, function(_, char, plr)
        local _, root = charParts(char)
        if not root then return end
        local ally = plr ~= nil and useTeam and sameTeam(plr)
        local rel = root.Position - myPos
        local flat = Vector3.new(rel.X, 0, rel.Z)

        if wantRadar then
            local px = flat:Dot(right) / range
            local py = -flat:Dot(fwd) / range
            local v = Vector2.new(px, py)
            if v.Magnitude > 1 then v = v.Unit end
            dotCount += 1
            local d = getDot(dotCount)
            d.Position = UDim2.fromOffset(half + v.X * (half - 5), half + v.Y * (half - 5))
            d.BackgroundColor3 = ally and Color3.fromRGB(70, 220, 130)
                or (plr and Color3.fromRGB(240, 70, 80) or Color3.fromRGB(255, 170, 60))
            d.Visible = true
        end

        if not ally then
            if wantCount and rel.Magnitude <= S.NearRange then nearCount += 1 end
            if wantLook and rel.Magnitude <= 400 then
                local head = char:FindFirstChild("Head")
                local part = (head and head:IsA("BasePart")) and head or root
                local toMe = (myPos - part.Position)
                if toMe.Magnitude > 1 and part.CFrame.LookVector:Dot(toMe.Unit) > 0.97 then
                    lookers[#lookers + 1] = plr and plr.DisplayName or char.Name
                end
            end
        end
    end)

    for i = dotCount + 1, #radarDots do radarDots[i].Visible = false end

    if wantCount then hudCount.Text = T("hud_enemies", nearCount) end
    if wantLook then
        if #lookers > 0 then
            hudLook.Text = T("hud_looking", #lookers > 1 and (lookers[1] .. " +" .. (#lookers - 1)) or lookers[1])
        else
            hudLook.Text = ""
        end
    end
end

----------------------------------------------------------------------
-- Movimento: speed, fly, noclip, pulo infinito, teleporte, anti-AFK
----------------------------------------------------------------------
local MOVE = { nc = setmetatable({}, { __mode = "k" }), wasFlying = false }

local function myParts()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
    return char, hum, root
end

local function moveStep()
    local cam = Camera
    local _, hum, root = myParts()
    if not (cam and hum and root) or hum.Health <= 0 then return end

    if S.Fly then
        MOVE.wasFlying = true
        local cf = cam.CFrame
        local md = hum.MoveDirection
        local dir = Vector3.zero
        if md.Magnitude > 0 then
            local flat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
            local amt = flat.Magnitude > 0.001 and md:Dot(flat.Unit) or 0
            dir = md + Vector3.new(0, cf.LookVector.Y * amt, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
        root.AssemblyLinearVelocity = dir.Magnitude > 0.01 and dir.Unit * S.FlySpeed or Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    else
        if MOVE.wasFlying then
            MOVE.wasFlying = false
            root.AssemblyLinearVelocity = Vector3.zero
        end
        if S.Speed and not hum.Sit then
            local md = hum.MoveDirection
            if md.Magnitude > 0.01 then
                local v = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(md.X * S.SpeedValue, v.Y, md.Z * S.SpeedValue)
            end
        end
    end
end

local function restoreNoclip()
    for part in pairs(MOVE.nc) do
        pcall(function() part.CanCollide = true end)
    end
    table.clear(MOVE.nc)
end

local function noclipStep()
    local char = LocalPlayer.Character
    if S.Noclip and char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.CanCollide then
                MOVE.nc[d] = true
                d.CanCollide = false
            end
        end
    elseif next(MOVE.nc) ~= nil then
        restoreNoclip()
    end
end

track(RunService.Heartbeat:Connect(function()
    if not isLicenseAuthorized() then return end
    pcall(lightingStep)
    pcall(moveStep)
end))
track(RunService.Stepped:Connect(function()
    if not isLicenseAuthorized() then return end
    pcall(noclipStep)
end))

track(UserInputService.JumpRequest:Connect(function()
    if not S.InfJump then return end
    local _, hum = myParts()
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

tpTo = function(plr)
    local _, _, root = myParts()
    local tc = plr and plr.Character
    local troot = tc and (tc:FindFirstChild("HumanoidRootPart") or tc.PrimaryPart)
    if root and troot then
        root.CFrame = troot.CFrame * CFrame.new(0, 0, 3)
        root.AssemblyLinearVelocity = Vector3.zero
        notify(T("n_tp_ok"))
    else
        notify(T("n_tp_fail"))
    end
end

local VirtualUser = cloneref(game:GetService("VirtualUser"))
track(LocalPlayer.Idled:Connect(function()
    if not isLicenseAuthorized() then return end
    if not S.AntiAFK then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end))

local function restoreFeatures()
    pcall(function() RunService:UnbindFromRenderStep(BIND_NAME .. "Cam") end)
    pcall(restoreLighting)
    pcall(restoreCam)
    pcall(restoreNoclip)
    pcall(clearToolConns)
    local _, _, root = myParts()
    if root and MOVE.wasFlying then pcall(function() root.AssemblyLinearVelocity = Vector3.zero end) end
end

----------------------------------------------------------------------
-- Loop principal (ESP, HUD, swatches)
----------------------------------------------------------------------
local lastErr
track(RunService.RenderStepped:Connect(function(dt)
    if not isLicenseAuthorized() then return end
    local ok, err = pcall(update)
    pcall(updateItems)
    pcall(hudStep)
    if not ok and err ~= lastErr then
        lastErr = err
        warn("[Starling] " .. tostring(err))
    end
    if visible then pcall(updateSwatches) end
end))

----------------------------------------------------------------------
-- Minimizar / abrir, teclas e descarregar
----------------------------------------------------------------------
do
local hintShown = false
setVisible = function(state)
    if state and not isLicenseAuthorized() then
        visible = false
        main.Visible = false
        return
    end
    if visible == state and main.Visible == state then return end
    visible = state
    if state then
        main.Visible = true
        tween(main, 0.35, { GroupTransparency = 0 })
        tween(mainScale, 0.45, { Scale = uiScale() }, Enum.EasingStyle.Back)
    else
        Picker.Close()
        listening = nil
        pcall(function() for _, fn in ipairs(refreshers) do fn() end end)
        tween(main, 0.25, { GroupTransparency = 1 })
        tween(mainScale, 0.25, { Scale = uiScale() * 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.27, function()
            if not visible then main.Visible = false end
        end)
        -- sem botao flutuante: so reabre com 2 toques de 3 dedos (ou a tecla do menu no PC)
        if not unloading and not hintShown then
            hintShown = true
            pcall(notify, T("n_hidden"))
        end
    end
end
end

track(UserInputService.InputBegan:Connect(function(input, processed)
    FG.began(input)

    -- so conta como "atirando" o toque em um BOTAO de UI do jogo (ex.: botao de tiro);
    -- arrastar a camera, tocar em paineis grandes, no menu ou nos controles padrao do Roblox nao conta
    if input.UserInputType == Enum.UserInputType.Touch and processed then
        local pos = Vector2.new(input.Position.X, input.Position.Y)
        local mine = visible and inside(main, pos)
        local native, fire = false, false
        pcall(function()
            local vs = Camera and Camera.ViewportSize or Vector2.new(1920, 1080)
            for _, g in ipairs(LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(pos.X, pos.Y)) do
                if g:FindFirstAncestor("TouchGui") then native = true break end
                if g:IsA("GuiButton") or g.Active then
                    local sz = g.AbsoluteSize
                    if sz.X <= vs.X * 0.35 and sz.Y <= vs.Y * 0.45 then fire = true end
                end
            end
        end)
        if not mine and not native and fire then
            touches[input] = true
            touchCount += 1
        end
    end

    -- fecha o seletor de cor ao clicar fora
    if Picker.IsOpen() and isPress(input) then
        local p = Vector2.new(input.Position.X, input.Position.Y)
        if not (inside(Picker.Frame(), p) or inside(Picker.Anchor(), p)) then
            Picker.Close()
        end
    end

    -- captura de tecla para os keybinds
    if listening then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local l = listening
            listening = nil
            local code = input.KeyCode
            local name = code.Name
            if code == Enum.KeyCode.Escape or code == Enum.KeyCode.Backspace or code == Enum.KeyCode.Delete then
                name = "None"
            end
            if l.key == "MenuKey" and name == "None" then name = DEFAULTS.MenuKey end
            S[l.key] = name
            pcall(l.render)
            if l.cb then l.cb(name) end
        end
        return
    end

    if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if not isLicenseAuthorized() then return end
    local name = input.KeyCode.Name
    if name == S.MenuKey then
        setVisible(not visible)
    elseif S.FlyKey ~= "None" and name == S.FlyKey then
        S.Fly = not S.Fly
        for _, fn in ipairs(refreshers) do pcall(fn) end
    elseif S.NoclipKey ~= "None" and name == S.NoclipKey then
        S.Noclip = not S.Noclip
        for _, fn in ipairs(refreshers) do pcall(fn) end
    elseif S.AimKey ~= "None" and name == S.AimKey then
        S.Aimbot = not S.Aimbot
        for _, fn in ipairs(refreshers) do pcall(fn) end
        notify(T(S.Aimbot and "n_aim_on" or "n_aim_off"))
    end
end))

unload = function()
    licenseAuthorized = false
    visible = false
    pcall(function() RunService:UnbindFromRenderStep(BIND_NAME) end)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    table.clear(connections)
    for head in pairs(HB.orig) do hbRestore(head) end
    pcall(restoreFeatures)
    for key in pairs(ESP) do removeEntry(key) end
    pcall(function() gui:Destroy() end)
    pcall(function() espGui:Destroy() end)
    env.StarlingUnload = nil
end
env.StarlingUnload = unload

-- Inicio: carrega a configuracao salva (se existir) e valida a licença antes de abrir o menu.
-- O valor placeholder de versões antigas é ignorado automaticamente.
local STARLING_PUBLIC_API = "https://starling-dpj89dex.manus.space/api"
local STARLING_API_BASE = tostring(env.StarlingApiBase or "")
local STARLING_OLD_PREVIEW_API = "https://8328-iefdf3zt3sqcf2yamebos-2cdccc0e.us5.manus.computer/api"
if STARLING_API_BASE == "" or STARLING_API_BASE:find("SEU%-DOMINIO") or STARLING_API_BASE == STARLING_OLD_PREVIEW_API then
    STARLING_API_BASE = STARLING_PUBLIC_API
    env.StarlingApiBase = STARLING_PUBLIC_API
end
local rememberedStarlingKey = type(env.StarlingKey) == "table" and env.StarlingKey.Key or ""
local STARLING_KEY_INPUT = tostring(env.StarlingKeyInput or rememberedStarlingKey or "")
local LICENSE_GATE_COLOR = Color3.fromRGB(91, 140, 255)

local function starlingDeviceId()
    local ok, analytics = pcall(function() return game:GetService("RbxAnalyticsService") end)
    if ok and analytics then
        local okId, id = pcall(function() return analytics:GetClientId() end)
        if okId and id and id ~= "" then return tostring(id) end
    end
    return "roblox-" .. tostring(LocalPlayer.UserId) .. "-" .. tostring(game.PlaceId)
end

local function starlingHttpPost(url, body)
    local payload = HttpService:JSONEncode(body)
    local fn = request or http_request or (syn and syn.request)
    if fn then
        local ok, response = pcall(fn, {
            Url = url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = payload,
        })
        if not ok then return false, { message = "Falha de rede ao chamar a API." } end
        local raw = response and (response.Body or response.body or response.ResponseBody or response.responseBody) or ""
        if type(raw) == "table" then return true, raw end
        if type(raw) ~= "string" or raw == "" then
            local status = response and (response.StatusCode or response.status_code or response.Status) or "desconhecido"
            return false, { message = "A API não retornou dados (HTTP " .. tostring(status) .. ")." }
        end
        local decodedOk, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
        if decodedOk and type(decoded) == "table" then return true, decoded end
        local status = response and (response.StatusCode or response.status_code or response.Status) or "desconhecido"
        return false, { message = "A API retornou uma resposta não-JSON (HTTP " .. tostring(status) .. ")." }
    end
    return false, { message = "Seu executor não expõe uma função HTTP compatível." }
end

local function starlingHttpGet(url)
    local fn = request or http_request or (syn and syn.request)
    if not fn then return false, { message = "Seu executor não expõe uma função HTTP compatível." } end
    local ok, response = pcall(fn, { Url = url, Method = "GET", Headers = { ["Accept"] = "application/json" } })
    if not ok then return false, { message = "Falha de rede ao consultar a licença." } end
    local raw = response and (response.Body or response.body or response.ResponseBody or response.responseBody) or ""
    if type(raw) == "table" then return true, raw end
    if type(raw) ~= "string" or raw == "" then
        local status = response and (response.StatusCode or response.status_code or response.Status) or "desconhecido"
        return false, { message = "A API não retornou dados (HTTP " .. tostring(status) .. ")." }
    end
    local decodedOk, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
    if decodedOk and type(decoded) == "table" then return true, decoded end
    local status = response and (response.StatusCode or response.status_code or response.Status) or "desconhecido"
    return false, { message = "A API retornou uma resposta não-JSON (HTTP " .. tostring(status) .. ")." }
end

local function buildStarlingGate()
    local gate = create("Frame", {
        Name = "LicenseGate",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(448, 338),
        BackgroundColor3 = Color3.fromRGB(250, 252, 255),
        BorderSizePixel = 0,
        ZIndex = 40,
        Parent = gui,
    }, { corner(18), stroke(Color3.fromRGB(205, 218, 242), 1.5, 0) })
    create("UIScale", { Scale = uiScale(), Parent = gate })
    local mark = create("Frame", { Position = UDim2.fromOffset(28, 25), Size = UDim2.fromOffset(42, 42), BackgroundColor3 = LICENSE_GATE_COLOR, BorderSizePixel = 0, ZIndex = 41, Parent = gate }, { corner(13) })
    newLabel({ Text = "✦", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 1), ZIndex = 42, Parent = mark })
    newLabel({ Text = "STARLING", Font = Enum.Font.GothamBlack, TextSize = 20, TextColor3 = Color3.fromRGB(22, 35, 61), Position = UDim2.fromOffset(82, 26), Size = UDim2.new(1, -110, 0, 25), ZIndex = 41, Parent = gate })
    newLabel({ Text = "LICENSE ACCESS", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromRGB(115, 132, 160), Position = UDim2.fromOffset(83, 51), Size = UDim2.new(1, -112, 0, 15), ZIndex = 41, Parent = gate })
    newLabel({ Text = "Ative sua licença para continuar", Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = Color3.fromRGB(24, 37, 62), Position = UDim2.fromOffset(28, 91), Size = UDim2.new(1, -56, 0, 24), ZIndex = 41, Parent = gate })
    newLabel({ Text = "A key fica vinculada a este dispositivo no primeiro uso.", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(111, 128, 155), Position = UDim2.fromOffset(29, 118), Size = UDim2.new(1, -58, 0, 16), ZIndex = 41, Parent = gate })
    newLabel({ Text = "KEY DE ACESSO", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.fromRGB(92, 113, 145), Position = UDim2.fromOffset(29, 151), Size = UDim2.new(1, -58, 0, 14), ZIndex = 41, Parent = gate })
    local input = create("TextBox", { Text = STARLING_KEY_INPUT, PlaceholderText = "STARLING-XXXXXXXXXX", ClearTextOnFocus = false, TextColor3 = Color3.fromRGB(26, 42, 70), PlaceholderColor3 = Color3.fromRGB(148, 163, 187), TextSize = 14, Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = Color3.fromRGB(240, 245, 252), BorderSizePixel = 0, Position = UDim2.fromOffset(28, 169), Size = UDim2.new(1, -56, 0, 45), ZIndex = 41, Parent = gate }, { corner(10), stroke(Color3.fromRGB(210, 222, 240), 1, 0) })
    local activate = create("TextButton", { Text = "VALIDAR LICENÇA", AutoButtonColor = false, TextColor3 = Color3.new(1, 1, 1), TextSize = 12, Font = Enum.Font.GothamBold, BackgroundColor3 = LICENSE_GATE_COLOR, BorderSizePixel = 0, Position = UDim2.fromOffset(28, 228), Size = UDim2.new(1, -56, 0, 42), ZIndex = 41, Parent = gate }, { corner(10) })
    local status = newLabel({ Text = "Pronto para validar", Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromRGB(111, 128, 155), Position = UDim2.fromOffset(28, 286), Size = UDim2.new(1, -56, 0, 29), TextWrapped = true, ZIndex = 41, Parent = gate })
    return gate, input, activate, status
end

local gate, gateInput, gateButton, gateStatus = buildStarlingGate()
local gateBusy = false
local licensePollEnabled = false
local licensePollKey = nil
local function validateStarlingKey()
    if gateBusy then return end
    local key = tostring(gateInput.Text or ""):upper():gsub("%s+", "")
    if not key:match("^STARLING%-%w+$") then
        licenseAuthorized = false
        gateStatus.TextColor3 = Color3.fromRGB(244, 119, 131)
        gateStatus.Text = "Formato inválido. Use STARLING-XXXXXXXXXX."
        return
    end
    gateBusy = true
    gateButton.Text = "VALIDANDO"
    gateStatus.TextColor3 = Color3.fromRGB(91, 140, 255)
    gateStatus.Text = "Consultando licença, usuário e dispositivo..."
    task.spawn(function()
        local dots = 0
        while gateBusy and gateButton.Parent do
            dots = (dots % 3) + 1
            gateButton.Text = "VALIDANDO" .. string.rep(".", dots)
            task.wait(0.35)
        end
    end)
    local ok, result = starlingHttpPost(STARLING_API_BASE .. "/license/activate", {
        key = key,
        deviceId = starlingDeviceId(),
        robloxUserId = tostring(LocalPlayer.UserId),
        username = LocalPlayer.Name,
        executor = "Roblox",
        placeId = tostring(game.PlaceId),
        platform = "Roblox",
    })
    if ok and result and result.ok then
        licenseAuthorized = true
        env.StarlingSetKey({ Key = result.key, Plan = result.plan, StartedAt = result.startedAt, ExpiresAt = result.expiresAt, Duration = result.duration, Lifetime = result.lifetime })
        env.StarlingKeyInput = result.key
        licensePollKey = result.key
        licensePollEnabled = true
        gateStatus.TextColor3 = Color3.fromRGB(70, 220, 145)
        gateStatus.Text = "Licença validada. Acesso liberado."
        task.delay(0.45, function()
            if gate.Parent then gate:Destroy() end
            setVisible(true)
            notify("Licença Starling ativa")
        end)
    else
        licenseAuthorized = false
        gateStatus.TextColor3 = Color3.fromRGB(220, 74, 91)
        gateStatus.Text = (result and result.message) or "Não foi possível validar a key."
        gateBusy = false
        gateButton.Text = "VALIDAR LICENÇA"
    end
end
gateButton.MouseButton1Click:Connect(validateStarlingKey)
gateInput.FocusLost:Connect(function(enterPressed) if enterPressed then validateStarlingKey() end end)

task.spawn(function()
    while gui.Parent do
        task.wait(1)
        if licensePollEnabled and licensePollKey then
            local device = starlingDeviceId()
            local url = STARLING_API_BASE .. "/license/info?key=" .. HttpService:UrlEncode(tostring(licensePollKey)) .. "&deviceId=" .. HttpService:UrlEncode(device)
            local ok, result = starlingHttpGet(url)
            if ok and result and result.ok then
                env.StarlingSetKey({ Key = result.key, Plan = result.plan, StartedAt = result.startedAt, ExpiresAt = result.expiresAt, Duration = result.duration, Lifetime = result.lifetime })
            elseif result and (result.code == "KEY_EXPIRED" or result.code == "KEY_REVOKED" or result.code == "KEY_DISABLED" or result.code == "KEY_BOUND_OTHER_DEVICE" or result.code == "USER_BANNED" or result.code == "DEVICE_BANNED") then
                licensePollEnabled = false
                licenseAuthorized = false
                env.StarlingKey = nil
                local blockMessage = result.message or "Licença bloqueada pela API."
                if type(env.StarlingOnKeyExpired) == "function" then pcall(env.StarlingOnKeyExpired) end
                pcall(unload)
                pcall(function()
                    StarterGui:SetCore("SendNotification", { Title = "Starling", Text = blockMessage, Duration = 8 })
                end)
            end
        end
    end
end)

pcall(loadConfig, true)
refreshAll()
if STARLING_KEY_INPUT ~= "" then task.defer(validateStarlingKey) end
task.delay(0.6, function()
    if not unloading then notify(T("n_welcome")) end
end)
