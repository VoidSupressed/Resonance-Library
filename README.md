# Resonance Library (standalone)

Biblioteca de UI do **Resonance v2.10** empacotada em um único arquivo `library.lua` (Interface + IconAtlas + Themes + Configs), carregável via HTTP com `loadstring`.

- **Repositório:** https://github.com/VoidSupressed/Resonance-Library
- **Library (raw):** https://raw.githubusercontent.com/VoidSupressed/Resonance-Library/main/library.lua
- **Exemplo completo (raw):** https://raw.githubusercontent.com/VoidSupressed/Resonance-Library/main/example.lua

---

## Índice

1. [Inicialização](#inicialização)
2. [O que a library retorna](#o-que-a-library-retorna)
3. [Janela — `Library:CreateWindow`](#janela--librarycreatewindow)
4. [Abas — `Window:AddTab`](#abas--windowaddtab)
5. [Groupboxes e Tabboxes](#groupboxes-e-tabboxes)
6. [Elementos](#elementos)
   - [Label e Divider](#label-e-divider)
   - [Button](#button)
   - [Toggle e Checkbox](#toggle-e-checkbox)
   - [Input](#input)
   - [Slider](#slider)
   - [Dropdown](#dropdown)
   - [ColorPicker](#colorpicker)
   - [KeyPicker](#keypicker)
   - [DependencyBox](#dependencybox)
   - [Viewport, Image, Video e UIPassthrough](#viewport-image-video-e-uipassthrough)
7. [Addons (`:AddKeyPicker`, `:AddColorPicker`)](#addons-addkeypicker-addcolorpicker)
8. [Diálogos — `Window:AddDialog`](#diálogos--windowadddialog)
9. [Notificações — `Library:Notify`](#notificações--librarynotify)
10. [Ícones Lucide](#ícones-lucide)
11. [Cursor customizado](#cursor-customizado)
12. [DPI / Escala da UI e bordas](#dpi--escala-da-ui-e-bordas)
13. [Animações](#animações)
14. [Cores / Tema (`Library.Scheme`)](#cores--tema-libraryscheme)
15. [Elementos flutuantes (watermark, botões, menus)](#elementos-flutuantes-watermark-botões-menus)
16. [ThemeManager (módulo Themes)](#thememanager-módulo-themes)
17. [SaveManager (módulo Configs)](#savemanager-módulo-configs)
18. [Registries (`Options`, `Toggles`, `Buttons`, `Labels`)](#registries-options-toggles-buttons-labels)
19. [Unload](#unload)
20. [Referência rápida de métodos](#referência-rápida-de-métodos)

---

## Inicialização

### Script mínimo

```lua
local LIBRARY_URL = "https://raw.githubusercontent.com/VoidSupressed/Resonance-Library/main/library.lua"

local Library = loadstring(game:HttpGet(LIBRARY_URL))()

local Window = Library:CreateWindow({
    Title = "Meu Script",
    Footer = "Meu Script | v1.0",
    ToggleKeybind = Enum.KeyCode.RightShift,
    Center = true,
    AutoShow = true,
})

local Main = Window:AddTab("Principal", "house")

local Box = Main:AddLeftGroupbox("Geral", "settings")

Box:AddToggle("MeuToggle", {
    Text = "Ativar recurso",
    Default = false,
    Callback = function(state)
        print("Toggle:", state)
    end,
})

Box:AddButton({
    Text = "Clique aqui",
    Icon = "bell",
    Func = function()
        Library:Notify({ Title = "Pronto", Description = "Botão clicado!" })
    end,
})
```

### Com temas, configs, animações, cursor e DPI

O arquivo `example.lua` mostra a montagem completa. O esqueleto é:

```lua
local Library = loadstring(game:HttpGet(LIBRARY_URL))()

-- 1) Janela com animações
local Window = Library:CreateWindow({
    Title = "Meu Script",
    Footer = "Demo",
    ToggleKeybind = Enum.KeyCode.RightShift,
    Center = true,
    AutoShow = true,
    Resizable = true,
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

local Settings = Window:AddTab("Config", "settings")

-- 2) Temas e Configs (módulos embutidos)
local ThemeManager = Library.ThemeManager
local SaveManager = Library.SaveManager

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)

ThemeManager:SetFolder("MeuScript")
SaveManager:SetFolder("MeuScript")

SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MeuColorPicker" })

ThemeManager:SetDefaultTheme({
    BackgroundColor = Color3.fromRGB(28, 28, 28),
    MainColor = Color3.fromRGB(34, 34, 34),
    AccentColor = Color3.fromRGB(255, 235, 59),
    OutlineColor = Color3.fromRGB(70, 70, 70),
    FontColor = Color3.fromRGB(255, 255, 255),
    FontFace = "Gotham",
})
ThemeManager:ApplyToTab(Settings)      -- groupbox "Themes" à esquerda

SaveManager:BuildConfigSection(Settings) -- groupbox "Configuration" à direita
SaveManager:LoadAutoloadConfig()

-- 3) Unload limpo
Library:OnUnload(function()
    print("Script finalizado.")
end)
```

### Controles padrão

- **RightShift / ToggleKeybind** — abre/fecha a janela (definido em `CreateWindow`).
- Arrastar pelo topo move a janela; borda/`Resizable` redimensiona.

---

## O que a library retorna

`loadstring(game:HttpGet(url))()` retorna a tabela `Library`:

| Campo | Descrição |
|---|---|
| `Library.IconAtlas` | Módulo Lucide (`GetAsset(name)`, `Icons`). Já registrado automaticamente. |
| `Library.ThemeManager` | Gerenciador de temas (módulo Themes). |
| `Library.SaveManager` | Gerenciador de configs (módulo Configs). |
| `Library.Options` | Tabela `Idx -> elemento` de todas as opções criadas. |
| `Library.Toggles` | Tabela `Idx -> Toggle` (toggles e checkboxes). |
| `Library.Buttons` | Tabela `Idx -> Button`. |
| `Library.Labels` | Tabela `Idx -> Label`. |
| `Library.Cursor` | API do cursor customizado. |
| `Library.Scheme` | Cores/fonte atuais do tema. |
| `Library.ShowCustomCursor` | `boolean` — usa o cursor customizado. |
| `Library.CornerRadius` | Raio de canto atual (global). |
| `Library.DPIScale` | Escala atual (1 = 100%). |
| `Library.Toggled` | `boolean` — janela aberta. |
| `Library.Unloaded` | `boolean` — script finalizado. |
| `Library.ScreenGui` | ScreenGui criado pela library. |
| `Library.Notify(...)` | Ver [Notificações](#notificações--librarynotify). |
| `Library:Toggle(value?)` | Abre/fecha a janela (sem argumento alterna). |
| `Library:Unload()` | Fecha tudo, desconecta sinais e limpa a GUI. |

Também é exposto `getgenv().Library` e aliases `getgenv().ResonanceIconAtlas / ResonanceThemeManager / ResonanceSaveManager`.

---

## Janela — `Library:CreateWindow`

Todas as opções (todas têm valor padrão):

| Opção | Padrão | Descrição |
|---|---|---|
| `Title` | `"No Title"` | Título no topo. |
| `Footer` | `"No Footer"` | Texto do rodapé. |
| `Position` | `UDim2.fromOffset(6, 6)` | Posição inicial (quando `Center = false`). |
| `Size` | `UDim2.fromOffset(720, 600)` | Tamanho inicial. |
| `IconSize` | `UDim2.fromOffset(30, 30)` | Tamanho do ícone da janela. |
| `AutoShow` | `true` | Abre a janela ao criar. |
| `Center` | `true` | Centraliza na tela. |
| `Resizable` | `true` | Permite redimensionar. |
| `AlwaysOnTop` | `false` | Mantém sobre a UI do jogo (`OnTopOfCoreBlur`). |
| `Snapping` | `false` | Imã nas bordas ao arrastar. |
| `SnapDistance` | `28` | Distância do ímã. |
| `SnapMargin` | `8` | Margem da tela para o ímã. |
| `SnapAvoidCoreGui` | `true` | Evita sobrepor botões do CoreGui. |
| `SearchbarSize` | `UDim2.fromScale(1, 1)` | Tamanho da barra de busca da sidebar. |
| `GlobalSearch` | `false` | Busca global (também procura em opções de abas não ativas). |
| `CornerRadius` | `4` | Arredondamento inicial dos cantos. |
| `NotifySide` | `"Right"` | Lado das notificações (`"Right"`/`"Left"`). |
| `ShowCustomCursor` | `true` | Usa o cursor customizado da library. |
| `Font` | `Enum.Font.Gotham` | Fonte padrão. |
| `ToggleKeybind` | `Enum.KeyCode.RightControl` | Tecla que abre/fecha a janela. |
| `ShowMobileButtons` | `true` | Mostra botões de toque no mobile. |
| `MobileButtonsSide` | `"Left"` | Lado dos botões mobile. |
| `UnlockMouseWhileOpen` | `true` | Libera o mouse enquanto a janela está aberta (Modal). |
| `EnableSidebarResize` | `false` | Permite redimensionar a sidebar pela borda. |
| `EnableCompacting` | `true` | Permite compactar a sidebar. |
| `DisableCompactingSnap` | `false` | Desativa o ímã ao compactar. |
| `SidebarCompacted` | `false` | Inicia a sidebar compacta. |
| `MinContainerWidth` | `256` | Largura mínima da área de conteúdo. |
| `MinSidebarWidth` | `128` | Largura mínima da sidebar. |
| `SidebarCompactWidth` | `48` | Largura da sidebar compacta. |
| `SidebarCollapseThreshold` | `0.5` | Limiar de colapso ao redimensionar. |
| `CompactWidthActivation` | `128` | Largura que ativa o modo compacto. |
| `BackgroundImage` | `""` | Imagem de fundo da janela (asset id / URL / nome Lucide). |
| `Animations` | tudo `false` | `{ ToggleWindow, TabSwitch, Groupbox, Dropdown, KeyPicker }`. |
| `TabTransitionTime` | `0.22` | Duração (s) da transição entre abas. |
| `TabSwipeOffset` | `26` | Distância (px) do slide das abas. |
| `TabSwipeFrom` | `"bottom"` | Origem do slide: `"left"`, `"right"`, `"top"`, `"bottom"` ou `"auto"`. |
| `TabButtonsStyle` | `{...}` | `{ Gap, Padding, CornerRadius, Indicator, IndicatorWidth, IndicatorHeight }`. |

### Métodos da janela

```lua
Window:AddTab(Name, Icon, Description, Order)          -- ou Window:AddTab({ Name=, Icon=, Description=, Tooltip=, Order= })
Window:AddKeyTab(Name, Icon, Description, Order)       -- aba de keybinds (tecla "key" por padrão)
Window:AddDialog(Idx, Info)                            -- ver Diálogos

Window:ChangeTitle(title)
Window:SetFooter(footer)
Window:SetBackgroundImage(image)
Window:SetAlwaysOnTop(enabled)
Window:SetSnapping(enabled, distance?, margin?, avoidCoreGui?)
Window:SetCornerRadius(radius)                         -- 0..20 (aplica em toda a library)
Window:SetAnimations(animations?, transitionTime?, swipeOffset?, swipeFrom?)
Window:SetCompact(state)
Window:IsSidebarCompacted() -> boolean
Window:GetSidebarWidth() -> number
Window:SetSidebarWidth(width)
Window:ShowTabInfo(name, description)                  -- mostra o box de descrição da aba
Window:HideTabInfo()
Window:Toggle(value?)                                  -- true/false ou alterna
```

---

## Abas — `Window:AddTab`

```lua
local Home = Window:AddTab("Home", "house", "Visão geral")
```

Métodos da aba:

```lua
Home:AddLeftGroupbox(Name, Icon?, Visible?, Collapsed?, DisableCollapsing?)
Home:AddRightGroupbox(Name, Icon?, Visible?, Collapsed?, DisableCollapsing?)
Home:AddGroupbox({ Side = 1, Name = "...", IconName = "house", Visible = true, Collapsed = false, DisableCollapsing = false, PopOut = true })
Home:AddLeftTabbox(Name?, Icon?)
Home:AddRightTabbox(Name?, Icon?)

Home:Show()
Home:Hide()
Home:SetVisible(visible)
Home:SetOrder(order)
Home:SetTooltip(text)
Home:Destroy()
```

---

## Groupboxes e Tabboxes

### Groupbox

```lua
local Box = Home:AddLeftGroupbox("Geral", "settings", true, false, false)
```

Opções (via `AddGroupbox`): `Side` (`1` esquerda, `2` direita), `Name`, `IconName`, `Description`, `Visible`, `Collapsed`, `DisableCollapsing`, `PopOut`, `MaxPopOutHeight`, `PopOutWidth`.

Métodos:

```lua
Box:SetDescription(text)
Box:SetCollapsed(collapsed)
Box:ToggleCollapsed()
Box:SetVisible(visible)
Box:Show()
Box:Hide()
Box:Destroy()
```

### Tabbox

```lua
local Tabs = Home:AddLeftTabbox("Configurações", "app-window")
local Sub = Tabs:AddTab("Geral", "settings")
-- Sub é uma aba: use Sub:AddLeftGroupbox / AddRightGroupbox / etc.
```

Opções: `Side`, `Name`, `IconName`, `PopOut`, `MaxPopOutHeight`, `PopOutWidth`. Métodos: `Tabs:AddTab(Name, Icon)`, `Tabs:Destroy()`.

---

## Elementos

Todos os elementos são criados nos **groupboxes** (ou dentro de um `DependencyBox`, que se comporta como groupbox). Todo elemento com `Idx` fica disponível em `Library.Options[Idx]`.

### Label e Divider

```lua
Box:AddLabel("Texto simples")
Box:AddLabel("Texto com <b>negrito</b> e <code>código</code>", true) -- true = quebra de linha (wrap)

Box:AddLabel({
    Text = "Label com tamanho custom",
    DoesWrap = true,
    Size = 15,
    Visible = true,
})

Box:AddDivider()                          -- linha divisória
Box:AddDivider("Seção")                   -- divisória com título
Box:AddDivider({ Text = "Seção", MarginTop = 4, MarginBottom = 4 })
```

### Button

```lua
Box:AddButton({
    Text = "Enviar notificação",
    Icon = "bell",              -- nome Lucide, asset id ou URL (alias: IconName)
    Func = function()           -- alias: Callback
        print("clique")
    end,
    Half = "Left",              -- "Left" / "Right": dois botões na mesma linha
    Risky = false,              -- estilo vermelho/destrutivo
    Disabled = false,
    Visible = true,
    DoubleClick = false,        -- true = exige clique duplo
    Tooltip = "Dica",
})
```

Também aceita a forma antiga `Box:AddButton("Texto", function() end)`.

Métodos: `button:SetText(text)`, `button:SetIcon(icon)`, `button:SetDisabled(disabled)`, `button:SetVisible(visible)`, `button:Destroy()`. Adiciona um KeyPicker com `button:AddKeyPicker(...)` (modo `"Press"`).

### Toggle e Checkbox

```lua
local MeuToggle = Box:AddToggle("MeuToggle", {
    Text = "Ativar recurso",
    Default = false,
    Callback = function(state)       -- state = boolean
        print(state)
    end,
    Changed = function(state) end,   -- alias de callback
    Risky = false,
    Disabled = false,
    Visible = true,
    Tooltip = "Explicação",
})

local Check = Box:AddCheckbox("MeuCheck", {
    Text = "Opção em checkbox",
    Default = false,
    Callback = function(state) end,
})
```

Addons encadeáveis: `:AddKeyPicker(idx, info)` e `:AddColorPicker(idx, info)`.

Métodos (toggle/checkbox):

```lua
MeuToggle:SetValue(true)             -- dispara Callback/Changed
MeuToggle:OnChanged(fn)
MeuToggle:SetText("Outro texto")
MeuToggle:SetDisabled(true)
MeuToggle:SetVisible(true)
MeuToggle:Destroy()
```

Leitura: `MeuToggle.Value`.

### Input

```lua
local MeuInput = Box:AddInput("MeuInput", {
    Text = "Apelido",
    Default = "He",
    Placeholder = "Digite algo...",
    Numeric = false,             -- só números
    Finished = false,            -- true: Callback só no Enter; false: a cada tecla
    ClearTextOnFocus = false,
    ClearTextOnBlur = false,
    AllowEmpty = true,
    EmptyReset = "---",          -- valor quando vazio não é permitido
    VerifyValue = function(text) -- retorne true para aceitar
        return #text <= 20
    end,
    Callback = function(text) end,
    Changed = function(text) end,
    Tooltip = "Dica",
    Disabled = false,
    Visible = true,
})
```

Métodos: `SetValue(text)`, `SetText(text)` (só o label), `OnChanged(fn)`, `SetDisabled(bool)`, `SetVisible(bool)`, `Destroy()`.

### Slider

```lua
local MeuSlider = Box:AddSlider("MeuSlider", {
    Text = "Velocidade",
    Default = 16,
    Min = 1,
    Max = 100,
    Rounding = 0,                -- casas decimais
    Prefix = "",
    Suffix = " studs",
    Compact = false,             -- true: barra fina (sem label extra)
    AllowRightClickInput = true, -- clique direito digita o valor
    Callback = function(value)   -- value = number
        print(value)
    end,
    Changed = function(value) end,
    Disabled = false,
    Visible = true,
})
```

Métodos: `SetValue(number)`, `SetMin(n)`, `SetMax(n)`, `SetPrefix(text)`, `SetSuffix(text)`, `SetText(text)`, `OnChanged(fn)`, `SetDisabled(bool)`, `SetVisible(bool)`, `Destroy()`. Leitura: `MeuSlider.Value`.

### Dropdown

```lua
local MeuDropdown = Box:AddDropdown("MeuDropdown", {
    Text = "Modo",
    Values = { "Normal", "Rápido", "Turbo" },          -- lista ou tabela valor -> label
    DisabledValues = {},                               -- itens desabilitados
    ValueImages = {                                    -- ícone por item (opcional)
        Normal = "circle",
        Rápido = "zap",
    },
    Default = "Normal",
    Multi = false,                 -- múltipla escolha
    DragSelect = false,            -- arrastar mouse para marcar (com Multi)
    MaxVisibleDropdownItems = 8,
    KeepDisabledValuePosition = false,
    AllowNull = true,              -- (Multi) permite desmarcar todos
    Callback = function(value)     -- simples: string | multi: { [valor] = boolean }
        print(value)
    end,
    Changed = function(value) end,
    Disabled = false,
    Visible = true,
})
```

Exemplo `Multi`:

```lua
local Categorias = Box:AddDropdown("Categorias", {
    Text = "Categorias",
    Values = { "Alpha", "Beta", "Gamma" },
    Multi = true,
    DragSelect = true,
    Default = { "Alpha" },
    Callback = function(selected)
        for name, enabled in pairs(selected) do
            if enabled then print("ativa:", name) end
        end
    end,
})
```

Métodos: `SetValue(value)` (simples: string; multi: tabela `{ valor = true/false }`), `SetValues(values)`, `AddValues(values)`, `SetDisabledValues(list)`, `AddDisabledValues(list)`, `SetValueImages(map)`, `AddValueImages(map)`, `GetActiveValues(returnCount?)` (retorna lista, ou número se `true`), `SetDragSelect(bool)`, `SetText(text)`, `OnChanged(fn)`, `SetDisabled(bool)`, `SetVisible(bool)`, `Destroy()`. Leitura: `MeuDropdown.Value`.

### ColorPicker

Criado diretamente no groupbox:

```lua
local Cor = Box:AddColorPicker("MinhaCor", {
    Default = Color3.fromRGB(255, 235, 59),
    Transparency = 0.4,            -- ativa barra de transparência (0..1)
    Title = "Cor de destaque",
    Resizable = true,
    Callback = function(color)     -- color = Color3
        print(color)
    end,
    Changed = function(color) end,
})
```

Métodos: `SetValue(Color3 | {h,s,v}, transparency?)`, `SetValueRGB(color, transparency?)`, `OnChanged(fn)`, `Destroy()`. Leitura: `Cor.Value` (`Color3`) e `Cor.Transparency`.

### KeyPicker

Geralmente usado como addon de um Toggle/Label/Button, mas também funciona direto no groupbox:

```lua
local Key = MeuToggle:AddKeyPicker("MinhaTecla", {
    Text = "Tecla do recurso",
    Default = "None",
    DefaultModifiers = {},
    Mode = "Toggle",             -- "Always" | "Toggle" | "Hold" ("Press" só em Button/Label)
    Modes = { "Always", "Toggle", "Hold" },
    SyncToggleState = false,     -- sincroniza com o Toggle pai
    NoUI = false,                -- true = não aparece na caixa de keybinds
    Blacklisted = {},
    BlacklistedModifiers = {},
    Whitelisted = {},
    WhitelistedModifiers = {},
    Callback = function() end,
    ChangedCallback = function() end,
    Clicked = function() end,
})
```

Métodos: `SetValue({ "KeyCode", "Mode", { "Modifier" } })`, `GetState()` (`true`/`false`/`nil`), `Update()`, `OnChanged(fn)`, `OnClick(fn)`, `DoClick()`, `SetText(text)`, `SetMenuVisibility(visible)`, `Destroy()`.

Leitura: `Key.Value` (string da tecla), `Key.Mode`, `Key.Toggled`, `Key.Modifiers`.

### DependencyBox

Mostra elementos somente quando as dependências são satisfeitas:

```lua
local Dep = Box:AddDependencyBox()

Dep:SetupDependencies({
    { MeuToggle, true },                     -- MeuToggle.Value == true
    { MeuDropdown, "Turbo", true },          -- MeuDropdown.Value == "Turbo"
})
-- ou Dep:SetupDependencies({ MeuToggle })   -- truthy

Dep:AddLabel("Só aparece quando as condições batem.")
Dep:AddSlider("DepSlider", { Text = "Valor", Default = 1, Min = 1, Max = 10 })
```

O `DependencyBox` tem os mesmos `Add*` de um groupbox. Existe também `Box:AddDependencyGroupbox(Info)` para um groupbox inteiro condicional.

### Viewport, Image, Video e UIPassthrough

```lua
local V = Box:AddViewport("Viewport", {
    Object = game.Workspace:FindFirstChild("Modelo"), -- instância exibida
    Camera = nil,
    Clone = true,
    AutoFocus = true,
    Interactive = false,
    Height = 200,
})
-- V:SetObject(instance, clone?), V:SetCamera(cam), V:Focus(), V:SetInteractive(bool), V:SetHeight(n), V:SetVisible(bool), V:Destroy()

local Img = Box:AddImage("Imagem", {
    Image = "rbxassetid://123456",
    Transparency = 0,
    BackgroundTransparency = 0,
    Color = Color3.new(1, 1, 1),
    RectOffset = Vector2.zero,
    RectSize = Vector2.zero,
    ScaleType = Enum.ScaleType.Fit,
    Height = 200,
})
-- Img:SetImage(img), SetColor(c), SetRectOffset(v), SetRectSize(v), SetScaleType(e), SetTransparency(n), SetHeight(n), SetVisible(b)

local Vid = Box:AddVideo("Video", {
    Video = "rbxassetid://123456",
    Looped = true,
    Playing = false,
    Volume = 1,
    Height = 200,
})
-- Vid:Play(), Pause(), SetVideo(v), SetLooped(b), SetVolume(n), SetPlaying(b), SetHeight(n)

local Pass = Box:AddUIPassthrough("MinhaUI", {
    Instance = meuGui,   -- instância GuiObject do seu script
    Height = 24,
})
```

---

## Addons (`:AddKeyPicker`, `:AddColorPicker`)

Disponíveis em **Toggle**, **Button**, **Label** e **SubButton** (retorno do método é o próprio elemento pai, então dá para encadear):

```lua
local Toggle = Box:AddToggle("ESP", {
    Text = "ESP",
    Default = false,
}):AddKeyPicker("ESP_Key", {
    Text = "Tecla do ESP",
    Mode = "Toggle",
    SyncToggleState = true,
}):AddColorPicker("ESP_Color", {
    Default = Color3.fromRGB(0, 255, 120),
    Title = "Cor do ESP",
    Transparency = 0.2,
    Callback = function(color)
        print("cor:", color)
    end,
})
```

O addon também é registrado em `Library.Options[Idx]`.

---

## Diálogos — `Window:AddDialog`

```lua
local Dialog = Window:AddDialog("Confirmar", {
    Title = "Confirmar ação",
    Description = "Deseja continuar?",
    AutoDismiss = true,          -- fecha ao clicar em um botão
    OutsideClickDismiss = true,  -- fecha clicando fora
    FooterButtons = {
        Cancel = {
            Title = "Cancelar",
            Variant = "Secondary",   -- "Primary" | "Secondary" | "Destructive" | "Ghost"
            Callback = function() end,
        },
        Confirm = {
            Title = "Confirmar",
            Variant = "Primary",
            WaitTime = 0,            -- (opcional) espera antes de fechar
            Order = 0,               -- (opcional) ordem no rodapé
            Callback = function() end,
        },
    },
})
```

Métodos: `Dialog:SetTitle(text)`, `Dialog:SetDescription(text)`, `Dialog:Dismiss()`, `Dialog:AddFooterButton(idx, info)`, `Dialog:RemoveFooterButton(idx)`, `Dialog:SetButtonDisabled(idx, disabled)`, `Dialog:SetButtonOrder(idx, order)`.

---

## Notificações — `Library:Notify`

Forma com tabela (recomendada):

```lua
Library:Notify({
    Title = "Resonance",
    Description = "Notificação de teste!",
    Time = 5,                  -- segundos (ou uma Instance: fecha quando ela for destruída)
    Icon = "bell",             -- Lucide / asset id / URL
    BigIcon = false,
    IconColor = Color3.new(1, 1, 1),
    TitleColor = Color3.new(1, 1, 1),
    DescriptionColor = Color3.new(1, 1, 1),
    SoundId = nil,
    Volume = 3,
    Steps = nil,               -- notificação com etapas
    Persist = false,           -- não expira sozinha
    Closable = false,          -- botão X
    Callback = function() end, -- chamado quando a notificação fecha
})
```

Forma posicional: `Library:Notify("Descrição", time?, soundId?, volume?)`.

Posição: `Library:SetNotifySide("Right" | "Left")`.

---

## Ícones Lucide

Qualquer campo de ícone (`Icon`, `IconName`, `ValueImages`, `Image`, `Dialog` etc.) aceita:

- **Nome Lucide** (via `IconAtlas` embutido). Ex.: `"house"`, `"settings"`, `"mouse-pointer"`, `"bell"`, `"x"`.
  - São 1791 ícones; nomes válidos ficam em `Library.IconAtlas.Icons`.
- **Asset ID numérico** (`1234567890`) ou string `"rbxassetid://1234567890"`.
- **URL / rbxasset** (`"rbxasset://textures/..."`, `"rbxtthumb://..."`, URL https de imagem).

API:

```lua
local Icon = Library:GetCustomIcon("house")   -- retorna { Url, ImageRectOffset, ImageRectSize } ou nil
Library:ApplyLucideIcon(imageLabel, Icon)      -- aplica em um ImageLabel/ImageButton
Library:GetIcon("house")                       -- retorna direto do módulo IconAtlas
Library.IconAtlas.GetAsset("house")            -- { IconName, Url, ImageRectSize, ImageRectOffset }
```

Os ícones usam os spritesheets em asset do Roblox (`rbxassetid://97854828246256` e `rbxassetid://96738291359702`); se existirem os PNGs locais em `lucide-icons/` e `getcustomasset` funcionar, a library usa os arquivos locais automaticamente.

---

## Cursor customizado

Ativado por padrão (`ShowCustomCursor = true` e `WindowInfo.ShowCustomCursor`). Enquanto a janela está aberta, a library esconde o cursor do Roblox e desenha o dela.

```lua
Library.ShowCustomCursor = true            -- liga/desliga em tempo real

-- Mira (cursor padrão em cruz)
Library.Cursor:ChangeCrossColor(Color3.new(1, 1, 1))
Library.Cursor:ChangeCrossSize(UDim2.fromOffset(11, 11))
Library.Cursor:ResetCross()                -- cor branca + tamanho 11x11

-- Ícone customizado no lugar da mira
Library.Cursor:ChangeIcon("mouse-pointer") -- nome Lucide, asset id ou URL (erro se inválido)
Library.Cursor:ChangeIconColor(Color3.new(1, 0.9, 0.2))
Library.Cursor:ChangeIconSize(UDim2.fromOffset(24, 24))
Library.Cursor:ResetIcon()                 -- volta para a mira

Library.Cursor:ResetCursor()               -- reseta mira + ícone (cor e tamanho)
```

Alternando `ShowCustomCursor = false`, o cursor nativo do jogo volta (`UserInputService.MouseIconEnabled = true`). Fechar a janela também restaura o cursor nativo; ao reabrir, o cursor customizado volta.

Funções antigas (`Library:ChangeCursorIcon`, `ChangeCursorIconColor`, `ChangeCursorIconSize`, `ResetCursorIcon`, `ChangeCursorCrossColor`, `ResetCursorCross`) continuam funcionando com `warn()` de depreciação — prefira `Library.Cursor:*`.

---

## DPI / Escala da UI e bordas

```lua
Library:SetDPIScale(125)      -- percentual: 50, 75, 100, 125, 150, 175, 200...
```

- Atualiza `Library.DPIScale` (`percentual / 100`), todos os `UIScale` registrados (janela, notificações, menus, flutuantes), `Library.MinSize`, tamanho dos dropdowns e das notificações.
- Também disponível: `Window:SetCornerRadius(radius)` (0–20, aplica em toda a UI) e a opção `CornerRadius` na criação da janela.

Exemplo de dropdown de escala:

```lua
Box:AddDropdown("Escala", {
    Text = "Escala da UI",
    Values = { "75%", "100%", "125%", "150%" },
    Default = "100%",
    Callback = function(value)
        local percent = tonumber(value:match("%d+"))
        if percent then
            Library:SetDPIScale(percent)
        end
    end,
})
```

---

## Animações

```lua
Window:SetAnimations({
    ToggleWindow = false,   -- animação ao abrir/fechar a janela
    TabSwitch = true,       -- transição entre abas
    Groupbox = true,        -- animação de abrir/fechar groupbox
    Dropdown = true,        -- animação de abertura dos dropdowns/menus
    KeyPicker = true,       -- animação do menu de keypicker
}, 0.25, 26, "bottom")      -- duração (s), distância do slide (px), direção do slide
```

`swipeFrom`: `"left"`, `"right"`, `"top"`, `"bottom"` ou `"auto"`.

---

## Cores / Tema (`Library.Scheme`)

```lua
Library.Scheme.AccentColor = Color3.fromRGB(0, 255, 160)
Library:UpdateColorsUsingRegistry()   -- reaplica o Scheme em todos os elementos registrados
```

Campos do Scheme: `BackgroundColor`, `MainColor`, `AccentColor`, `OutlineColor`, `FontColor`, `Font` (`Font.fromEnum`), `RedColor`, `DestructiveColor`, `DarkColor`, `WhiteColor`, `BackgroundImage`.

Outros helpers:

```lua
Library:SetFont(Enum.Font.Gotham)              -- ou FontFace
Library:SetBackgroundImage("")                 -- imagem de fundo global
Library:GetLighterColor(Color3)
Library:GetDarkerColor(Color3)
Library:MakeOutline(frame, corner?, zIndex?)
Library:GiveSignal(connection)                 -- registra conexão para desconectar no Unload
```

---

## Elementos flutuantes (watermark, botões, menus)

```lua
-- Label arrastável (watermark)
local Watermark = Library:AddDraggableLabel("Meu Script | Demo", "sparkles", "left")
-- ou Library:AddDraggableLabel({ Text = "...", Icon = "...", IconPosition = "left" | "right" })
Watermark:SetText("Meu Script | v1 | " .. os.date("%H:%M:%S"))
Watermark:SetIcon("star")
Watermark:SetIconPosition("left")
Watermark:SetVisible(true)
Watermark:Destroy()

-- Também existem os atalhos:
Library:SetWatermark("Texto")
Library:SetWatermarkVisibility(true)

-- Botão flutuante
local FloatButton = Library:AddDraggableButton({
    Text = "Abrir",
    Callback = function() Window:Toggle() end,
    ExcludeScaling = false,
    ExcludeDragging = false,
})
FloatButton:SetText("Fechar")
FloatButton:Destroy()

-- Botão flutuante só com ícone
local IconButton = Library:AddDraggableImageButton({
    Icon = "settings",
    IconSize = 24,
    Callback = function() Window:Toggle() end,
})
IconButton:SetIcon("x")
IconButton:SetIconSize(28)
IconButton:Destroy()

-- Menu flutuante (retorna Holder, Container onde você adiciona seus elementos)
local Holder, Container = Library:AddDraggableMenu("Menu")
```

---

## ThemeManager (módulo Themes)

Cria o groupbox **Themes** com lista de temas prontos (ex.: BBot, Aqua, Amethyst, Rose, etc.), editor de cores (`BackgroundColor`, `MainColor`, `AccentColor`, `OutlineColor`, `FontColor`, `FontFace`, `BackgroundImage`), temas custom e relatório de contraste.

```lua
local ThemeManager = Library.ThemeManager

ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("MeuScript")                 -- pasta raiz dos temas
ThemeManager:SetDefaultTheme({                      -- definir ANTES de ApplyToTab
    BackgroundColor = Color3.fromRGB(28, 28, 28),
    MainColor = Color3.fromRGB(34, 34, 34),
    AccentColor = Color3.fromRGB(255, 235, 59),
    OutlineColor = Color3.fromRGB(70, 70, 70),
    FontColor = Color3.fromRGB(255, 255, 255),
    FontFace = "Gotham",
})
ThemeManager:ApplyToTab(Settings)                   -- groupbox "Themes" (esquerda)
-- ou ThemeManager:ApplyToGroupbox(existingGroupbox)
-- ou ThemeManager:CreateGroupBox(Tab, "palette")
```

Métodos disponíveis:

```lua
ThemeManager:GetPaths() -> { string }
ThemeManager:BuildFolderTree(skipWhenCreated?)
ThemeManager:CheckFolderTree()
ThemeManager:ReloadCustomThemes()
ThemeManager:GetCustomTheme(name)
ThemeManager:SaveCustomTheme(name) / ThemeManager:Delete(name)
ThemeManager:GetDefaultTheme() / SetDefaultTheme(theme) / SaveDefault(name) / LoadDefault() / DeleteDefaultTheme()
ThemeManager:GetContrastReport() / UpdateContrastWarning()
ThemeManager:ThemeUpdate()
ThemeManager:ApplyTheme(name) / ApplyThemeData(themeData)
ThemeManager:SaveJSON() / LoadJSON(content)
ThemeManager:CreateThemeManager(themesbox) / CreateGroupBox(tab, iconName) / ApplyToTab(tab, iconName) / ApplyToGroupbox(groupbox)
```

---

## SaveManager (módulo Configs)

Cria o groupbox **Configuration** com: nome da config, lista de configs salvas, botão salvar, carregar, deletar, autoload, exportar/importar JSON e clipboard.

```lua
local SaveManager = Library.SaveManager

SaveManager:SetLibrary(Library)
SaveManager:SetFolder("MeuScript")
SaveManager:SetSubFolder("configs")             -- opcional: subpasta
SaveManager:IgnoreThemeSettings()               -- não salva as opções do ThemeManager
SaveManager:SetIgnoreIndexes({ "MeuColorPicker", "DemoAccentColor" })
SaveManager:SetLoadingOrder(true, { ... })      -- ordem de carregamento (opcional)

SaveManager:BuildConfigSection(Settings)        -- groupbox "Configuration" (direita)
SaveManager:LoadAutoloadConfig()                -- carrega config marcada como autoload
```

Métodos:

```lua
SaveManager:SaveJSON(configName) -> json, success?, err?
SaveManager:Save(configName) -> success?, err?
SaveManager:LoadJSON(content) -> success?
SaveManager:Load(configName) -> success?, err?
SaveManager:Delete(configName) -> result?
SaveManager:RefreshConfigList()
SaveManager:GetAutoloadConfig() / SaveAutoloadConfig(configName) / LoadAutoloadConfig() / DeleteAutoLoadConfig()
SaveManager:BuildFolderTree(skip?) / CheckFolderTree() / CheckSubFolder(create?) / GetPaths()
SaveManager:SetFolder(folder) / SetSubFolder(subFolder) / SetIgnoreIndexes(indexes?) / IgnoreThemeSettings()
```

As configs salvam automaticamente todos os elementos registrados em `Library.Options` (com `Idx`) que não estejam em `IgnoreIndexes` — inclusive valores de sliders, drops, cores, inputs e keypicks.

---

## Registries (`Options`, `Toggles`, `Buttons`, `Labels`)

```lua
local toggle  = Library.Toggles.MeuToggle
local slider  = Library.Options.SpeedSlider
local dropdown = Library.Options.ModeDropdown

print(toggle.Value)          -- boolean
print(slider.Value)          -- number
print(dropdown.Value)        -- string (ou tabela se Multi)
print(dropdown:GetActiveValues())
```

`Library.Options[Idx]` contém todos os elementos com `Idx`, incluindo addons (ex.: `Library.Options.MinhaCor`) e opções criadas pelos módulos Themes/Configs.

---

## Unload

```lua
Library:OnUnload(function()
    print("Limpando...")
end)

-- Para encerrar manualmente:
Library:Unload()
```

`Library:GiveSignal(connection)` registra conexões para serem desconectadas automaticamente no unload. `Library:OnUnload(fn)` executa o callback antes de desconectar/limpar a GUI.

---

## Referência rápida de métodos

### Elementos

| Elemento | Métodos |
|---|---|
| Toggle / Checkbox | `SetValue`, `SetText`, `SetDisabled`, `SetVisible`, `OnChanged`, `Destroy`, `AddKeyPicker`, `AddColorPicker` |
| Button | `SetText`, `SetIcon`, `SetDisabled`, `SetVisible`, `Destroy`, `AddKeyPicker` |
| Input | `SetValue`, `SetText`, `SetDisabled`, `SetVisible`, `OnChanged`, `Destroy` |
| Slider | `SetValue`, `SetMin`, `SetMax`, `SetPrefix`, `SetSuffix`, `SetText`, `SetDisabled`, `SetVisible`, `OnChanged`, `Destroy` |
| Dropdown | `SetValue`, `SetValues`, `AddValues`, `SetDisabledValues`, `AddDisabledValues`, `SetValueImages`, `AddValueImages`, `GetActiveValues`, `SetDragSelect`, `SetText`, `SetDisabled`, `SetVisible`, `OnChanged`, `Destroy` |
| ColorPicker | `SetValue`, `SetValueRGB`, `OnChanged`, `Destroy` |
| KeyPicker | `SetValue`, `GetState`, `Update`, `OnChanged`, `OnClick`, `DoClick`, `SetText`, `SetMenuVisibility`, `Destroy` |
| Groupbox | `AddLabel`, `AddDivider`, `AddButton`, `AddToggle`, `AddCheckbox`, `AddInput`, `AddSlider`, `AddDropdown`, `AddColorPicker`, `AddKeyPicker`, `AddViewport`, `AddImage`, `AddVideo`, `AddUIPassthrough`, `AddDependencyBox`, `AddDependencyGroupbox`, `SetDescription`, `SetCollapsed`, `ToggleCollapsed`, `SetVisible`, `Show`, `Hide`, `Destroy` |
| Tab | `AddLeftGroupbox`, `AddRightGroupbox`, `AddGroupbox`, `AddLeftTabbox`, `AddRightTabbox`, `Show`, `Hide`, `SetVisible`, `SetOrder`, `SetTooltip`, `Destroy` |
| Tabbox | `AddTab`, `Destroy` |
| Window | `AddTab`, `AddKeyTab`, `AddDialog`, `ChangeTitle`, `SetFooter`, `SetBackgroundImage`, `SetAlwaysOnTop`, `SetSnapping`, `SetCornerRadius`, `SetAnimations`, `SetCompact`, `IsSidebarCompacted`, `GetSidebarWidth`, `SetSidebarWidth`, `ShowTabInfo`, `HideTabInfo`, `Toggle` |
| Dialog | `SetTitle`, `SetDescription`, `Dismiss`, `AddFooterButton`, `RemoveFooterButton`, `SetButtonDisabled`, `SetButtonOrder` |

### Library

`CreateWindow`, `Notify`, `SetNotifySide`, `UpdateNotificationPositions`, `SetFont`, `SetBackgroundImage`, `SetDPIScale`, `SetWatermark`, `SetWatermarkVisibility`, `AddDraggableLabel`, `AddDraggableButton`, `AddDraggableMenu`, `AddDraggableImageButton`, `AddTooltip`, `AddContextMenu`, `MakeDraggable`, `MakeResizable`, `MakeOutline`, `MakeOutline`, `GetIcon`, `GetCustomIcon`, `ApplyLucideIcon`, `GetLighterColor`, `GetDarkerColor`, `GetBetterColor`, `GetKeyString`, `GetTextBounds`, `GiveSignal`, `OnUnload`, `Unload`, `Toggle`, `CreateLoading`.

### Arquivos

- `library.lua` — biblioteca standalone completa (Interface + IconAtlas + Themes + Configs).
- `example.lua` — demonstração de todos os elementos e recursos (abas, groupboxes, dialog, watermark, dependências, cursor, DPI, cantos, animações, temas, configs e unload).
