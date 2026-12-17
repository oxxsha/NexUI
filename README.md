# NexUI

UI library untuk Roblox (Luau) **v3.7.0**. Satu bentuk UI: **Dock**, bar kecil di tepi layar. Tap tile membuka panel,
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

## Background gambar

```lua
-- saat membuat
local Dock = NexUI:CreateDock({ Name = "MyHub", Background = "rbxassetid://1234567890" })

-- atau kapan saja
Dock:SetBackground("rbxassetid://1234567890")         -- rbxassetid
Dock:SetBackground(1234567890)                        -- angka ID
Dock:SetBackground("https://situs.com/gambar.png")    -- URL (png/jpg)
Dock:SetBackground({ Image = "https://.../a.png", Transparency = 0.3, ScaleType = "Crop", Target = "Both" })
Dock:ClearBackground()
```

Opsi tabel: `Transparency` (0 = penuh, default 0.35), `ScaleType` (`Crop` default, `Fit`, `Stretch`, `Tile`),
`Target` (`Panel` default, `Bar`, `Both`), `Color` (Color3 untuk mewarnai gambar).
ID harus **Image asset**, bukan Decal id. URL butuh executor dengan `request`, `writefile`, dan `getcustomasset`
(gambar disimpan di cache folder config); kalau tidak ada, background dilewati dengan peringatan di console.

## Fitur Dock

```lua
local Dock = NexUI:CreateDock({
	Name = "MyHub",
	Glass = true,        -- baris elemen semi-transparan (true = 0.45, atau angka 0..1)
	Search = true,       -- tombol cari di header panel
	Persist = true,      -- simpan posisi, tema, aksen, glass, background ke NexUI/dock_<Name>.json
	ReduceMotion = false,
	SwipeTabs = true,    -- geser kiri/kanan di panel untuk ganti tab (default aktif)
})

Dock:SetGlass(0.3)            Dock:GetGlass()
Dock:SetReduceMotion(true)    -- juga: NexUI:SetReduceMotion(true)
Dock:Search("esp")            -- isi pencarian lewat kode, Dock:Search("") menutup
Dock:SaveSettings()           Dock:ResetSettings()

Section:AddToggle({ Name = "ESP", Tooltip = "Tampilkan kotak di pemain" })  -- Tooltip untuk semua elemen
```

- **Glass** paling terasa bersama `Background`: baris elemen jadi tembus pandang, gambarnya kelihatan di sela-selanya.
- **Persist** menyimpan lewat `writefile` (executor). Nilai tersimpan menimpa opsi default saat Dock dibuat lagi;
  `Dock:ResetSettings()` menghapusnya.
- **Swipe tab** tidak aktif saat slider atau color picker sedang digeser, dan tidak bentrok dengan scroll vertikal.
- **ReduceMotion** membuat semua tween selesai seketika.
- Semua tombol dan toggle punya feedback tekan (mengecil lalu membal).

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
│   ├── Core/          services, state, tema, util, motion, hints, icon, config, registry, gambar
│   ├── Elements/      satu file per elemen (Toggle, Slider, Dropdown, ...)
│   └── Components/    Dock, Tab/Section, Notify, Dialog, Dashes
├── Icons/
│   └── LucideIcons.lua
├── Examples/
│   └── Example_Dock.lua
├── ci/check.yml       opsional: GitHub Action pengecek build (lihat isinya)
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
