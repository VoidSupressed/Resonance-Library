--[[
    Exemplo de uso — Resonance Library (standalone)
    ------------------------------------------------
    A library é baixada via HTTP (GitHub raw) e executada com loadstring.
    Repositorio: https://github.com/VoidSupressed/Resonance-Library

    A library já embute:
      - IconAtlas  -> ícones Lucide por nome (ex.: "house", "settings")
      - Themes     -> ThemeManager (temas, editor de cores, salvar/carregar)
      - Configs    -> SaveManager (criar/carregar configs, autoload, JSON)

    Controles:
      RightShift  -> abre/fecha a janela
]]

local LIBRARY_URL = "https://raw.githubusercontent.com/VoidSupressed/Resonance-Library/main/library.lua"

local function LoadLibrary()
    local source = game:HttpGet(LIBRARY_URL)
    assert(type(source) == "string" and #source > 0, "Falha ao baixar a library: " .. LIBRARY_URL)

    local chunk, err = loadstring(source, "@Resonance/Library")
    assert(chunk, "Erro de sintaxe na library: " .. tostring(err))

    local ok, result = pcall(chunk)
    assert(ok, "Erro ao executar a library: " .. tostring(result))
    assert(type(result) == "table", "A library não retornou uma tabela")

    return result
end

local Library = LoadLibrary()

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function Notify(Title, Description)
    Library:Notify({
        Title = Title,
        Description = Description,
        Time = 5,
    })
end

--[[ Janela ]]
-- Os ícones Lucide (por nome) são registrados automaticamente pelo IconAtlas
-- embutido na library; também é possível usar número (rbxassetid) ou deixar sem ícone.

local Window = Library:CreateWindow({
    Title = "Meu Script",
    Footer = "Demo | Resonance Library",
    ToggleKeybind = Enum.KeyCode.RightShift,
    Center = true,
    AutoShow = true,
    Resizable = true,
    EnableSidebarResize = true,
    CornerRadius = 6,
    Animations = {
        TabSwitch = true,
        Dropdown = true,
        Groupbox = true,
        KeyPicker = true,
        ToggleWindow = false,
    },
    TabTransitionTime = 0.25,
    TabSwipeOffset = 26,
    TabSwipeFrom = "bottom",
})

local Home = Window:AddTab("Home", "house", "Visão geral e ações básicas")
local Components = Window:AddTab("Componentes", "sliders-horizontal", "Todos os elementos da library")
local Extras = Window:AddTab("Extras", "sparkles", "Dialog, watermark e utilidades")
local Settings = Window:AddTab("Config", "settings", "Display, animações, temas e configurações")

--[[ Home ]]

local Welcome = Home:AddLeftGroupbox("Bem-vindo", "sparkles")

Welcome:AddLabel("Este script carrega a Resonance Library via <b>HttpGet</b>.")
Welcome:AddDivider()
Welcome:AddLabel("A janela abre e fecha com <b>RightShift</b>. Arraste pelo topo para mover.", true)
Welcome:AddButton({
    Text = "Enviar notificação",
    Icon = "bell",
    Func = function()
        Notify("Resonance Demo", "Notificação de teste enviada com sucesso!")
    end,
})

local Actions = Home:AddRightGroupbox("Ações", "zap")

Actions:AddButton({
    Text = "Botão esquerdo",
    Half = "Left",
    Func = function()
        Notify("Half", "Clicou no botão esquerdo")
    end,
})
Actions:AddButton({
    Text = "Botão direito",
    Half = "Right",
    Func = function()
        Notify("Half", "Clicou no botão direito")
    end,
})
Actions:AddButton({
    Text = "Fechar janela",
    Icon = "x",
    Func = function()
        Window:Toggle(false)
    end,
})
Actions:AddDivider({ Text = "Zona de perigo" })
Actions:AddButton({
    Text = "Botão destrutivo",
    Risky = true,
    Func = function()
        Notify("Risky", "Esse botão é estilizado em vermelho (Risky = true).")
    end,
})

--[[ Componentes ]]

local Controls = Components:AddLeftGroupbox("Controles", "settings-2")

-- Toggle + KeyPicker como addon (sincroniza o estado ligado/desligado com a tecla)
local MsgToggle = Controls:AddToggle("MsgToggle", {
    Text = "Mensagens no console",
    Default = false,
    Tooltip = "Liga/desliga prints de debug",
    Callback = function(state)
        print("[Demo] Mensagens no console:", state)
    end,
}):AddKeyPicker("MsgToggleKey", {
    Text = "Alternar mensagens",
    Mode = "Toggle",
    SyncToggleState = true,
    NoUI = true,
})

-- Toggle + ColorPicker como addon (quadradinho de cor ao lado do label)
Controls:AddToggle("AccentToggle", {
    Text = "Mudar cor de destaque",
    Default = false,
}):AddColorPicker("DemoAccentColor", {
    Default = Color3.fromRGB(255, 235, 59),
    Transparency = 0.4,
    Callback = function(color)
        Library.Scheme.AccentColor = color
        Library:UpdateColorsUsingRegistry()
    end,
})

local SpeedSlider = Controls:AddSlider("SpeedSlider", {
    Text = "Velocidade",
    Default = 16,
    Min = 1,
    Max = 100,
    Rounding = 0,
    Suffix = " studs",
    Callback = function(value)
        print("[Demo] Velocidade:", value)
    end,
})

Controls:AddInput("NickInput", {
    Text = "Apelido",
    Default = "He",
    Placeholder = "Digite seu apelido...",
    ClearTextOnFocus = false,
    Callback = function(value)
        print("[Demo] Apelido:", value)
    end,
})

Controls:AddDropdown("ModeDropdown", {
    Text = "Modo",
    Values = { "Normal", "Rápido", "Turbo" },
    Default = "Normal",
    Callback = function(value)
        print("[Demo] Modo:", value)
    end,
})

Controls:AddDropdown("CategoryDropdown", {
    Text = "Categorias (múltipla escolha)",
    Values = { "Alpha", "Beta", "Gamma" },
    Multi = true,
    DragSelect = true,
    Default = { "Alpha" },
    Callback = function(value)
        local active = {}
        for name, enabled in pairs(value) do
            if enabled then
                table.insert(active, name)
            end
        end
        print("[Demo] Categorias:", table.concat(active, ", "))
    end,
})

--[[ Grupo com DependencyBox ]]

local ExtraBox = Components:AddRightGroupbox("Dependência", "git-branch")

local ShowExtras = ExtraBox:AddToggle("ShowExtras", {
    Text = "Mostrar opções extras",
    Default = false,
})

local Dep = ExtraBox:AddDependencyBox()
Dep:SetupDependencies({
    { ShowExtras, true },
})
Dep:AddLabel("Estas opções só aparecem quando o toggle acima está ligado.", true)
Dep:AddSlider("ExtraSlider", {
    Text = "Multiplicador",
    Default = 1,
    Min = 1,
    Max = 10,
    Rounding = 1,
    Callback = function(value)
        print("[Demo] Multiplicador:", value)
    end,
})
Dep:AddButton({
    Text = "Ação dependente",
    Func = function()
        Notify("Dependência", "Você usou uma opção dentro do DependencyBox.")
    end,
})

--[[ Feature ao vivo: WalkSpeed usando o slider + toggle ]]

local LiveBox = Components:AddRightGroupbox("Feature ao vivo", "activity")

local WalkSpeedToggle = LiveBox:AddToggle("WalkSpeedToggle", {
    Text = "Aplicar velocidade",
    Default = false,
    Callback = function(state)
        print("[Demo] Aplicar velocidade:", state)
    end,
})

LiveBox:AddLabel("Enquanto ligado, o WalkSpeed do personagem segue o slider de Velocidade.", true)

Library:GiveSignal(RunService.Heartbeat:Connect(function()
    if not WalkSpeedToggle.Value then
        return
    end

    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = SpeedSlider.Value
    end
end))

--[[ Extras ]]

local Utilities = Extras:AddLeftGroupbox("Utilidades", "wrench")

Utilities:AddToggle("AlwaysOnTop", {
    Text = "Sempre no topo",
    Default = false,
    Callback = function(state)
        Window:SetAlwaysOnTop(state)
    end,
})

Utilities:AddButton({
    Text = "Abrir diálogo de confirmação",
    Icon = "message-circle-question-mark",
    Func = function()
        local Dialog = Window:AddDialog("DemoConfirm", {
            Title = "Confirmar ação",
            Description = "Deseja realmente executar essa ação de exemplo?",
            AutoDismiss = true,
            OutsideClickDismiss = true,
            FooterButtons = {
                Cancel = {
                    Title = "Cancelar",
                    Variant = "Secondary",
                    Callback = function()
                        Notify("Cancelado", "Nenhuma ação foi executada.")
                    end,
                },
                Confirm = {
                    Title = "Confirmar",
                    Variant = "Primary",
                    Callback = function()
                        local nick = Library.Options.NickInput.Value
                        local mode = Library.Options.ModeDropdown.Value
                        Notify("Confirmado", ("Apelido: %s | Modo: %s"):format(nick, mode))
                    end,
                },
            },
        })
        return Dialog
    end,
})

Utilities:AddDivider()
Utilities:AddLabel("Também é possível ler qualquer elemento pelos registries:", true)
Utilities:AddLabel("<code>Library.Toggles.MsgToggle.Value</code> / <code>Library.Options.SpeedSlider.Value</code>", true)

local InfoBox = Extras:AddRightGroupbox("Info", "info")

InfoBox:AddLabel("O watermark abaixo é um DraggableLabel criado pela library.", true)

local Watermark = Library:AddDraggableLabel("Meu Script | Demo")
Watermark:SetVisible(true)

task.spawn(function()
    while not Library.Unloaded and Watermark.Label and Watermark.Label.Parent do
        Watermark:SetText("Meu Script | Demo | " .. os.date("%H:%M:%S"))
        task.wait(1)
    end
end)

--[[ Config: Display (cursor, escala e cantos) ]]

local Display = Settings:AddLeftGroupbox("Display", "monitor")

local CursorIconSize

local function ApplyCursorSize(size)
    size = tonumber(size) or 20
    Library.Cursor:ChangeIconSize(UDim2.fromOffset(size, size))

    -- A mira (sem ícone) acompanha o slider proporcionalmente (20 px -> 11 px)
    local cross = math.max(6, math.floor(size * 0.55 + 0.5))
    Library.Cursor:ChangeCrossSize(UDim2.fromOffset(cross, cross))
end

local function ApplyCursorColor(color)
    Library.Cursor:ChangeIconColor(color)
    Library.Cursor:ChangeCrossColor(color)
end

Display:AddToggle("ShowCustomCursor", {
    Text = "Cursor customizado",
    Default = true,
    Tooltip = "Usa o cursor desenhado pela library no lugar do cursor do Roblox",
    Callback = function(state)
        Library.ShowCustomCursor = state
    end,
}):AddColorPicker("CursorIconColor", {
    Default = Color3.new(1, 1, 1),
    Title = "Cor do cursor",
    Callback = ApplyCursorColor,
})

Display:AddInput("CursorImage", {
    Text = "Ícone do cursor (Enter para aplicar)",
    Default = "",
    Placeholder = "mouse-pointer ou ID do asset",
    ClearTextOnFocus = false,
    Finished = true,
    Callback = function(value)
        value = typeof(value) == "string" and value:match("^%s*(.-)%s*$") or ""

        if value == "" then
            Library.Cursor:ResetIcon()
            return
        end

        local ok = pcall(function()
            Library.Cursor:ChangeIcon(value)
            ApplyCursorSize(Library.Options.CursorIconSize.Value)
            ApplyCursorColor(Library.Options.CursorIconColor.Value)
        end)

        if not ok then
            Notify("Cursor", "Ícone inválido: " .. value .. ". Use um nome Lucide (ex.: mouse-pointer) ou um ID de asset.")
        end
    end,
})

CursorIconSize = Display:AddSlider("CursorIconSize", {
    Text = "Tamanho do cursor",
    Default = 20,
    Min = 8,
    Max = 64,
    Rounding = 0,
    Suffix = " px",
    Compact = true,
    Callback = ApplyCursorSize,
})

Display:AddButton({
    Text = "Resetar cursor",
    Icon = "rotate-ccw",
    Func = function()
        Library.Options.CursorImage:SetValue("")
        Library.Options.CursorIconColor:SetValue(Color3.new(1, 1, 1))
        CursorIconSize:SetValue(20)
        Library.Cursor:ResetCursor()
        ApplyCursorSize(20)
    end,
})

Display:AddDivider({ Text = "Escala" })

Display:AddDropdown("DPIDropdown", {
    Text = "Escala da UI",
    Values = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" },
    Default = "100%",
    Callback = function(value)
        local percent = tonumber(tostring(value):match("%d+"))
        if not percent then
            return
        end

        Library:SetDPIScale(percent)
    end,
})

Display:AddSlider("UICornerSlider", {
    Text = "Arredondamento",
    Default = Library.CornerRadius,
    Min = 0,
    Max = 20,
    Rounding = 0,
    Suffix = " px",
    Callback = function(radius)
        Window:SetCornerRadius(radius)
    end,
})

--[[ Config: Interface -> Animações ]]

local InterfaceBox = Settings:AddLeftTabbox("Interface", "app-window")
local AnimationsTab = InterfaceBox:AddTab("Animações", "refresh-cw")

local function ApplyAnimations()
    local dropdown = Library.Options.AnimateToggles
    if not dropdown then
        return
    end

    local selected = dropdown.Value or {}

    Window:SetAnimations({
        TabSwitch = selected.Tabs == true,
        Dropdown = selected.Dropdowns == true,
        Groupbox = selected.Groupboxes == true,
        KeyPicker = selected["Key Pickers"] == true,
        ToggleWindow = selected.Window == true,
    })
end

AnimationsTab:AddDropdown("AnimateToggles", {
    Text = "Animar",
    Values = { "Tabs", "Dropdowns", "Groupboxes", "Key Pickers", "Window" },
    ValueImages = {
        ["Tabs"] = "layout-panel-left",
        ["Dropdowns"] = "square-chevron-down",
        ["Groupboxes"] = "layout-grid",
        ["Key Pickers"] = "keyboard",
        ["Window"] = "app-window",
    },
    Default = { "Tabs", "Dropdowns", "Groupboxes", "Key Pickers" },
    Multi = true,
    AllowNull = true,
    Callback = function()
        ApplyAnimations()
    end,
})

AnimationsTab:AddSlider("TabTransitionDuration", {
    Text = "Duração",
    Default = 0.25,
    Min = 0.05,
    Max = 1,
    Rounding = 2,
    Suffix = " s",
    Compact = true,
    Callback = function(duration)
        Window:SetAnimations(nil, duration)
    end,
})

AnimationsTab:AddSlider("TabSlideDistance", {
    Text = "Distância do slide",
    Default = 26,
    Min = 1,
    Max = 100,
    Rounding = 0,
    Suffix = " px",
    Compact = true,
    Callback = function(distance)
        Window:SetAnimations(nil, nil, distance)
    end,
})

AnimationsTab:AddDropdown("TabSlideFrom", {
    Text = "Slide de",
    Values = { "Auto", "Left", "Right", "Top", "Bottom" },
    ValueImages = {
        ["Auto"] = "wand",
        ["Left"] = "arrow-left",
        ["Right"] = "arrow-right",
        ["Top"] = "arrow-up",
        ["Bottom"] = "arrow-down",
    },
    Default = "Auto",
    Multi = false,
    Callback = function(from)
        Window:SetAnimations(nil, nil, nil, from:lower())
    end,
})

AnimationsTab:AddButton({
    Text = "Restaurar padrão",
    Icon = "rotate-ccw",
    Func = function()
        Window:SetAnimations({
            TabSwitch = true,
            Dropdown = true,
            Groupbox = true,
            KeyPicker = true,
            ToggleWindow = false,
        }, 0.25, 26, "bottom")

        if Library.Options.AnimateToggles then
            Library.Options.AnimateToggles:SetValue({ Tabs = true, Dropdowns = true, Groupboxes = true, ["Key Pickers"] = true })
        end
        if Library.Options.TabTransitionDuration then
            Library.Options.TabTransitionDuration:SetValue(0.25)
        end
        if Library.Options.TabSlideDistance then
            Library.Options.TabSlideDistance:SetValue(26)
        end
        if Library.Options.TabSlideFrom then
            Library.Options.TabSlideFrom:SetValue("Auto")
        end
    end,
})

--[[ Config: Temas e Configurações (módulos embutidos) ]]

local ThemeManager = Library.ThemeManager
local SaveManager = Library.SaveManager

assert(ThemeManager and SaveManager, "Os módulos Themes/Configs não foram embutidos corretamente na library.")

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)

-- Pasta onde temas e configs serão salvos (relativa ao workspace do executor)
ThemeManager:SetFolder("MeuScript")
SaveManager:SetFolder("MeuScript")

-- Não salvar as opções do gerenciador de temas dentro das configs
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "DemoAccentColor" })

-- Groupbox "Themes" (esquerda): lista de temas, cores, fonte, imagem de fundo e temas custom
ThemeManager:SetDefaultTheme({
    BackgroundColor = Color3.fromRGB(28, 28, 28),
    MainColor = Color3.fromRGB(34, 34, 34),
    AccentColor = Color3.fromRGB(255, 235, 59),
    OutlineColor = Color3.fromRGB(70, 70, 70),
    FontColor = Color3.fromRGB(255, 255, 255),
    FontFace = "Gotham",
})

ThemeManager:ApplyToTab(Settings)

-- Groupbox "Configuration" (direita): criar/carregar/deletar configs, autoload e JSON
SaveManager:BuildConfigSection(Settings)
SaveManager:LoadAutoloadConfig()

--[[ Unload limpo ]]

Library:OnUnload(function()
    print("[Demo] Script finalizado.")
end)

Notify("Meu Script", "Carregado com sucesso! Pressione RightShift para abrir/fechar.")
