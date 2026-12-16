# NexUI

UI library untuk Roblox (Luau) **v3.5.0**. Satu bentuk UI: **Dock**, bar kecil di tepi layar. Tap tile membuka panel,
tile berlebih masuk menu titik tiga, bar bisa digeser dan snap ke kiri / kanan / atas / bawah.
Dipakai sama untuk hub executor (`loadstring`) dan game di Studio (ModuleScript).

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

Contoh lengkap: [`Examples/Example_Dock.lua`](Examples/Example_Dock.lua).

## Skrip lama (CreateWindow)

`NexUI:CreateWindow({ ... })` masih bisa dipakai: sekarang hanya nama lain untuk `CreateDock` (`Size` jadi `PanelSize`).
Seluruh API tab/section/elemen sama, jadi hub lama langsung tampil sebagai Dock. `NexUI:Create(opts)` juga sama.

## Pakai di Studio

1. Buat `ModuleScript` di `ReplicatedStorage`, beri nama `UILibrary`, tempel isi `nexui.lua`.
2. Dari `LocalScript`:

```lua
local NexUI = require(game:GetService("ReplicatedStorage"):WaitForChild("UILibrary"))
local Dock = NexUI:CreateDock({ Name = "MyGame", Position = "Bottom" })
```

Parent GUI otomatis: `gethui()` di executor, `PlayerGui` di Studio. `Examples/Example_Dock.lua` otomatis memilih
`loadstring` atau `require` sesuai lingkungan.

## Struktur repo

```
NexUI/
├── nexui.lua          library utama, satu file (hasil build, ini yang di-loadstring)
├── loader.lua         mode dev: ambil src/ per-file dari GitHub tanpa build
├── build.py           gabung src/ jadi nexui.lua
├── src/
│   ├── modules.txt    urutan muat modul
│   ├── Core/          services, state, tema, util, icon, config, registry, gambar
│   ├── Elements/      satu file per elemen (Toggle, Slider, Dropdown, ...)
│   └── Components/    Dock, Tab/Section, Notify, Dialog, Dashes
├── Icons/
│   └── LucideIcons.lua
├── Examples/
│   └── Example_Dock.lua
├── README.md
└── CHANGELOG.md
```

## Mengubah library

Edit file di `src/`, lalu bangun ulang `nexui.lua`:

```sh
python3 build.py          # tulis nexui.lua
python3 build.py --check  # cek urutan modul dan impor saja
```

Tiap modul adalah file Lua biasa yang menerima tabel bersama lewat `local NX = ...`, mengimpor yang ia butuh
di baris atas (`local create, tween = NX.create, NX.tween`) dan mengekspor yang dipakai modul lain di baris bawah
(`NX.create = create`). Modul baru: buat file di folder yang sesuai, tambahkan namanya di `src/modules.txt`
(setelah modul yang ia butuhkan), jalankan `build.py`.

## Icon

Icon gambar (Lucide) dimuat dari `Icons/LucideIcons.lua`. Butuh executor dengan `writefile` dan `getcustomasset`:

```lua
NexUI:LoadIconSet("lucide", "https://raw.githubusercontent.com/oxxsha/NexUI/main/Icons/LucideIcons.lua")
```

Tanpa itu (atau di executor yang tidak mendukungnya), icon tampil sebagai huruf atau simbol ASCII sederhana.
