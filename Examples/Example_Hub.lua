--[[
	Contoh hub NexUI v3.4 versi WINDOW (sidebar + panel). Untuk versi bar/dock lihat Example_Dock.lua.
	Jalan di executor (loadstring) maupun Studio.

	EXECUTOR
	  1. Upload repo ini ke GitHub / host raw (atau taruh di folder workspace executor).
	  2. local NexUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/oxxsha/NexUI/main/nexui.lua"))()
	     atau dari file lokal: local NexUI = loadstring(readfile("nexui.lua"))()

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

local Window = NexUI:CreateWindow({
	Name = "MyHub", -- nama sama = menjalankan ulang script mengganti UI lama
	Title = "My Hub",
	Icon = "house",
	Size = UDim2.fromOffset(560, 380),
	Accent = Color3.fromRGB(99, 102, 241),
	ToggleKey = Enum.KeyCode.RightShift,
})

----------------------------------------------------------------------
-- Tab Main
----------------------------------------------------------------------
local Main = Window:AddTab("Main", "house")

local General = Main:AddSection("General")
General:AddToggle({
	Name = "Notifications",
	Flag = "notif", -- masuk NexUI.Flags.notif + ikut tersimpan di config
	Default = true,
	Callback = function(v)
		print("notif:", v)
	end,
})
General:AddSlider({ Name = "Volume", Min = 0, Max = 100, Default = 50, Suffix = "%", Flag = "volume" })
General:AddDropdown({ Name = "Quality", Options = { "Low", "Medium", "High" }, Default = "Medium", Flag = "quality" })
General:AddMultiDropdown({ Name = "Targets", Options = { "A", "B", "C" }, Default = { "A" }, Flag = "targets" })
General:AddKeybind({
	Name = "Panic key",
	Default = Enum.KeyCode.End,
	Flag = "panic",
	Pressed = function()
		Window:Toggle()
	end,
})
General:AddColorPicker({ Name = "Highlight", Default = Color3.fromRGB(236, 72, 153), Flag = "hl" })
General:AddStepper({ Name = "Level", Min = 1, Max = 10, Default = 3, Flag = "level" })

local Actions = Main:AddSection("Actions")
Actions:AddButton({
	Name = "Show notification",
	Callback = function()
		Window:Notify({ Title = "Halo", Content = "Notifikasi bertipe Success.", Type = "Success" })
	end,
})
Actions:AddButton({
	Name = "Reset semua?",
	Callback = function()
		Window:Dialog({
			Title = "Reset pengaturan?",
			Content = "Semua nilai kembali ke default.",
			Buttons = {
				{ Name = "Batal" },
				{
					Name = "Reset",
					Callback = function()
						NexUI:SetFlag("volume", 50)
						NexUI:SetFlag("notif", true)
					end,
				},
			},
		})
	end,
})
Actions:AddPopup({
	Name = "Menu",
	Label = "Aksi...",
	Items = { "Duplikat", "Ganti nama", "Hapus" },
	Callback = function(item)
		Window:Notify({ Title = "Menu", Content = item, Duration = 2 })
	end,
})

----------------------------------------------------------------------
-- Tab Extras (komponen tampilan)
----------------------------------------------------------------------
local Extras = Window:AddTab("Extras", "sliders-horizontal")
local Info = Extras:AddSection("Info")
Info:AddTag({ Items = { "New", { Text = "Stable", Color = Color3.fromRGB(34, 197, 94) } }, Closable = true })
Info:AddCode({
	Title = "Lua",
	Code = 'local NexUI = loadstring(game:HttpGet(URL))()\nlocal Window = NexUI:CreateWindow({ Name = "MyHub" })',
})
Info:AddSpace(4)
-- Info:AddImage({ Image = "rbxassetid://0", Height = 120, Caption = "Logo" }) -- atau URL (executor)

local Sub = Extras:AddSection("Tab section")
local ts = Sub:AddTabSection({ Tabs = { "Satu", "Dua" } })
ts.Tabs.Satu:AddParagraph({ Title = "Sub tab", Content = "Isi tiap sub-tab berpindah dengan animasi." })
ts.Tabs.Dua:AddToggle({ Name = "Opsi di sub-tab 2" })

----------------------------------------------------------------------
-- Tab Settings: tema + config
----------------------------------------------------------------------
local Settings = Window:AddTab("Settings", "settings")
Settings:AddSection("Tema"):AddThemeControls({})
Settings:AddSection("Config"):AddConfigManager() -- simpan / muat / hapus / auto-load

-- Setelah semua elemen dibuat: muat config auto-load (kalau ada)
NexUI:AutoLoad()

Window:Notify({ Title = "My Hub", Content = "Siap. RightShift untuk buka-tutup.", Duration = 4 })
