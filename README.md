# NexUI

UI library untuk Roblox (Luau) v3.3.1. Jalan di Studio (ModuleScript) dan di executor (`loadstring`).

Dua bentuk UI:

- **Dock**: bar kecil di tepi layar, tap tile membuka panel, tile berlebih masuk menu titik tiga,
  bar bisa digeser dan snap ke kiri / kanan / atas / bawah.
- **Window**: window dengan sidebar tab dan panel (tanpa tombol minimize).

Elemen: toggle, slider, dropdown (single/multi), keybind, color picker, stepper, tombol, tag, kode,
dialog, notifikasi. Tema live (Dark/Light, style Nex/Geist, aksen), config manager (simpan/muat/auto-load).

## Dock di executor

```lua
local NexUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/oxxsha/NexUI/main/nexui.lua"))()

local Dock = NexUI:CreateDock({
	Name = "MyHub",
	Position = "Bottom",
	Draggable = true,
})

local Home = Dock:AddTab("Home", "house")
Home:AddSection("Welcome"):AddToggle({ Name = "Feature", Flag = "feature", Default = true })
```

Contoh lengkap: [`Example_Dock.lua`](Example_Dock.lua).

## Window di executor

```lua
local NexUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/oxxsha/NexUI/main/nexui.lua"))()
local Window = NexUI:CreateWindow({ Name = "MyHub", Title = "My Hub" })
```

Contoh lengkap: [`Example_Hub.lua`](Example_Hub.lua).

## Pakai di Studio

1. Buat `ModuleScript` di `ReplicatedStorage`, beri nama `UILibrary`, tempel isi `nexui.lua`.
2. Dari `LocalScript`:

```lua
local NexUI = require(game:GetService("ReplicatedStorage"):WaitForChild("UILibrary"))
```

## File

| File | Isi |
|------|-----|
| `nexui.lua` | library utama |
| `Example_Dock.lua` | contoh hub versi Dock (bar + panel) |
| `Example_Hub.lua` | contoh hub versi Window (sidebar + panel) |
| `LucideIcons.lua` | 23 icon Lucide (PNG di-embed) untuk executor |

## Icon

Icon gambar (Lucide) dimuat dari `LucideIcons.lua`. Butuh executor dengan `writefile` dan `getcustomasset`:

```lua
NexUI:LoadIconSet("lucide", "https://raw.githubusercontent.com/oxxsha/NexUI/main/LucideIcons.lua")
```

Tanpa itu (atau di executor yang tidak mendukungnya), icon tampil sebagai huruf atau simbol ASCII sederhana.
