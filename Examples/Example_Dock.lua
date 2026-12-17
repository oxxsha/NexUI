--[[
	Contoh hub NexUI v3.5 (Dock): bar kecil di tepi layar, tile ke-4 dst masuk menu titik tiga,
	tap tile buka panel, bar bisa digeser dan snap ke Left / Right / Top / Bottom.
	Tidak ada tombol minimize dan tombol buka bulat: bar itu sendiri yang selalu terlihat.

	EXECUTOR
	  local NexUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/oxxsha/NexUI/main/nexui.lua"))()

	STUDIO (LocalScript)
	  local NexUI = require(game.ReplicatedStorage.UILibrary)
]]

local NexUI
if type(loadstring) == "function" and type(game.HttpGet) == "function" then
	NexUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/oxxsha/NexUI/main/nexui.lua"))()
else
	NexUI = require(game:GetService("ReplicatedStorage"):WaitForChild("UILibrary"))
end

-- Icon gambar (Lucide). Butuh executor dengan writefile + getcustomasset; kalau tidak ada,
-- icon otomatis jadi huruf/simbol sederhana.
NexUI:LoadIconSet("lucide", "https://raw.githubusercontent.com/oxxsha/NexUI/main/Icons/LucideIcons.lua")

NexUI.ConfigFolder = "MyHub" -- folder config di workspace executor

local Dock = NexUI:CreateDock({
	Name = "MyHub", -- nama sama = menjalankan ulang script mengganti UI lama
	Position = "Bottom", -- "Left" | "Right" | "Top" | "Bottom"
	Draggable = true, -- tahan bar lalu geser, lepas = snap ke tepi terdekat
	MaxVisible = 3, -- tile yang tampil; sisanya masuk menu titik tiga
	Accent = Color3.fromRGB(99, 102, 241),
	ToggleKey = Enum.KeyCode.RightShift, -- sembunyikan / tampilkan seluruh bar (PC)
	-- Background = "rbxassetid://0", -- gambar latar: rbxassetid://ID, angka ID, atau URL png/jpg
	-- (opsi lengkap: { Image = ..., Transparency = 0.3, ScaleType = "Crop", Target = "Panel" | "Bar" | "Both" })
	-- Opsi tambahan (semua opsional):
	-- Glass = true,         -- baris elemen semi-transparan supaya Background terlihat (atau angka 0..1)
	-- Search = true,        -- tombol cari di header panel (filter elemen berdasarkan nama)
	-- Persist = true,       -- ingat posisi, tema, aksen, glass, dan background antar sesi (butuh writefile)
	-- ReduceMotion = true,  -- matikan animasi (HP lemah)
	-- SwipeTabs = false,    -- nonaktifkan geser kiri/kanan untuk ganti tab
	-- Elemen bisa diberi Tooltip = "keterangan", mis. AddToggle({ Name = "ESP", Tooltip = "Tampilkan kotak di pemain" })
})

----------------------------------------------------------------------
-- Tile 1: Home
----------------------------------------------------------------------
local Home = Dock:AddTab("Home", "house")
local Welcome = Home:AddSection("Welcome")
Welcome:AddToggle({
	Name = "Feature",
	Flag = "feature", -- masuk NexUI.Flags.feature + ikut tersimpan di config
	Default = true,
	Callback = function(v)
		print("feature:", v)
	end,
})
Welcome:AddButton({
	Name = "Test notification",
	Icon = "bell",
	Callback = function()
		Dock:Notify({ Title = "Halo", Content = "Notifikasi bertipe Success.", Type = "Success" })
	end,
})

----------------------------------------------------------------------
-- Tile 2: Settings
----------------------------------------------------------------------
local Settings = Dock:AddTab("Settings", "settings")
local General = Settings:AddSection("General")
General:AddSlider({ Name = "Volume", Min = 0, Max = 100, Default = 50, Suffix = "%", Flag = "volume" })
General:AddDropdown({ Name = "Quality", Options = { "Low", "Medium", "High" }, Default = "Medium", Flag = "quality" })
Settings:AddSection("Config"):AddConfigManager() -- simpan / muat / hapus / auto-load

----------------------------------------------------------------------
-- Tile 3: Combat (icon pedang) -- isi sesuai kebutuhan hub-mu
----------------------------------------------------------------------
local Combat = Dock:AddTab("Combat", "sword")
local Main = Combat:AddSection("Main")
Main:AddToggle({ Name = "Enabled", Flag = "combat_on" })
Main:AddSlider({ Name = "Range", Min = 5, Max = 50, Default = 20, Suffix = " st", Flag = "combat_range" })
Main:AddKeybind({ Name = "Toggle key", Default = Enum.KeyCode.R, Flag = "combat_key" })

----------------------------------------------------------------------
-- Tile ke-4 dst otomatis masuk menu titik tiga (MaxVisible = 3)
----------------------------------------------------------------------
local Theme = Dock:AddTab("Theme", "palette")
Theme:AddSection("Theme"):AddThemeControls({}) -- Accent + Mode

local About = Dock:AddTab("About", "info")
About:AddSection("About"):AddParagraph({
	Title = "My Hub",
	Content = "Dibuat dengan NexUI. Tahan bar lalu geser untuk memindahkannya ke tepi layar lain.",
})

-- Setelah semua elemen dibuat: muat config auto-load (kalau ada)
NexUI:AutoLoad()

Dock:Notify({ Title = "My Hub", Content = "Siap. Tap tile untuk membuka panel.", Duration = 4 })
