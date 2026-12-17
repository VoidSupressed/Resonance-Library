# Resonance Library (standalone)

Biblioteca UI do Resonance v2.10 empacotada em um unico arquivo library.lua (Interface + IconAtlas + Themes + Configs), carregavel via HTTP.

## Uso

``lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/VoidSupressed/Resonance-Library/main/library.lua"))()
``

## Arquivos

- library.lua — biblioteca completa (retorna Library, com Library.IconAtlas, Library.ThemeManager, Library.SaveManager).
- example.lua — script de exemplo demonstrando todos os recursos: abas, groupboxes, dropdowns, sliders, inputs, color pickers, keypickers, icones Lucide, animacoes, DPI scale, bordas arredondadas, cursor customizado, temas e configs.

## Controles do exemplo

- RightShift — abre/fecha a janela
