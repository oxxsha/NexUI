# Changelog

## 3.7.0
- **Glass**: `Glass = true` / `Dock:SetGlass(v)`, baris elemen semi-transparan agar Background terlihat.
- **Persist**: `Persist = true` menyimpan posisi, tema, aksen, glass, dan background ke `NexUI/dock_<Name>.json`
  lalu memuatnya lagi; `SaveSettings` / `ResetSettings`.
- **ReduceMotion**: `Library:SetReduceMotion(true)` / `Dock:SetReduceMotion(true)` / opsi `ReduceMotion`.
- **Swipe tab**: geser horizontal di panel untuk ganti tab (tertahan di ujung, tidak bentrok dengan slider/scroll).
- **Pencarian**: `Search = true` menambah tombol cari di header; filter elemen dan sembunyikan section kosong.
- **Tooltip**: opsi `Tooltip = "teks"` di semua elemen `Add*`.
- Feedback tekan (mengecil lalu membal) juga di AddButton, AddToggle, AddStepper, AddDropdown, dan tombol header.
- `ci/check.yml`: GitHub Action opsional untuk memastikan `nexui.lua` sama dengan hasil build.

## 3.6.0
- Dock bisa diberi background gambar: `CreateDock({ Background = ... })`, `Dock:SetBackground(src, opts)`,
  `Dock:ClearBackground()`. Sumber: `rbxassetid://ID`, angka ID, atau URL (executor). Opsi `Transparency`,
  `ScaleType`, `Target` (Panel/Bar/Both), `Color`. Gambar muncul dan berganti dengan fade.

## 3.5.0
- **Dock jadi UI utama.** Window dihapus; `Library:CreateWindow(opts)` sekarang alias ke `CreateDock`
  (`Size` dipetakan ke `PanelSize`), jadi hub lama tetap jalan. Ditambah `Library:Create(opts)`.
- `Examples/Example_Hub.lua` dihapus; `Examples/Example_Dock.lua` jadi contoh tunggal (executor dan Studio).

## 3.4.0

**Struktur**
- `nexui.lua` (4.5 ribu baris) dipecah jadi 43 modul per-file di `src/Core`, `src/Elements`, `src/Components`.
  `nexui.lua` di root sekarang hasil build (`python3 build.py`), jadi URL `loadstring` tidak berubah.
- `Example_*.lua` pindah ke `Examples/`, `LucideIcons.lua` pindah ke `Icons/`
  (URL icon: `.../main/Icons/LucideIcons.lua`).
- `loader.lua`: mode dev yang memuat `src/` per-file langsung dari GitHub.

**Animasi Dock** (sebelumnya kaku: banyak perubahan state yang langsung potong)
- Tile tidak lagi dihancurkan dan dibuat ulang tiap klik. Highlight aktif, warna icon, dan icon tile
  titik tiga berubah dengan tween; badge titik tiga muncul/hilang dengan pop.
- Tile punya feedback tekan (mengecil saat ditekan, membal saat dilepas).
- Panel buka/tutup: fade + geser + tumbuh dari sisi bar (sebelumnya hanya fade + geser 16px).
- Ganti tab saat panel terbuka: isi fade keluar, halaman baru geser masuk dari arah tab-nya, judul dan icon
  header cross-fade (sebelumnya potong langsung).
- Menu titik tiga: fade + scale masuk/keluar, hover pada baris.
- Drag bar: bar mengejar kursor dengan redaman eksponensial (halus walau input tersendat), "terangkat"
  (scale 1.07) selama digeser, snap 0.45 dtk, panel muncul lagi setelah bar hampir sampai
  (sebelumnya langsung muncul di sisi baru saat bar masih bergerak).
- Ghost snap: fade in/out, meluncur saat pindah ke sisi dengan orientasi sama.

**Notifikasi** (Window dan Dock)
- Tiap notifikasi punya slot yang tingginya di-tween: yang lain bergeser halus saat notifikasi masuk/keluar,
  tidak melompat. Masuk/keluar dengan geser + fade.
- Saat dock di `Top`, notifikasi turun di bawah bar supaya tidak saling menimpa.

## 3.3.1
- Glyph cadangan icon hanya memakai karakter ASCII (sebelumnya simbol di luar font Roblox tampil sebagai kotak).
- `LucideIcons.lua`: 23 icon PNG (di-embed) untuk executor. `Library:LoadIconSet("lucide", url)`.

## 3.3
- Dihapus dari Window: tombol minimize dan tombol buka bulat. Untuk panel yang menciut jadi bar di tepi layar
  pakai `Library:CreateDock`.

## 3.2
- Jalan di Studio (ModuleScript) dan executor: `loadstring(game:HttpGet(URL))()`. Parent GUI otomatis:
  `gethui()` → CoreGui → PlayerGui. Menjalankan ulang script dengan Name sama mengganti UI lama.
- `Library:Unload()`, Flags + Config (`Flag = "esp"` → `Library.Flags.esp`, `SaveConfig/LoadConfig/AutoLoad`,
  `AddConfigManager`).
- Elemen baru: `AddCode`, `AddSpace`, `AddImage`, `AddTag`, `AddPopup`, `AddTabSection`, `Dialog`; Section bisa
  di-collapse. Icon glyph fallback. Animasi buka/tutup, notifikasi bertipe.

## 3.1
- Elemen baru: `AddKeybind`, `AddMultiDropdown`, `AddColorPicker`, `AddStepper`, `AddProgress`, `AddDivider`.
- `AddButton` mengembalikan object: `:SetText`, `:SetDisabled`, `:Fire`.

## 3.0
- Dock bisa digeser dan snap ke Left / Right / Top / Bottom (`OnMoved`, `SetPosition`, `GetPosition`).
- Tema live: `SetAccent`, `SetMode`, `SetStyle`, `SetTheme`, `OnThemeChanged`. Style Nex dan Geist.
- Elemen baru: `AddColorSwatches`, `AddAccentPicker`, `AddThemeControls`, `AddParagraph`.
- Icon set: lucide, solar, sf, geist (`RegisterIconSet`, `SetDefaultIconSet`).
