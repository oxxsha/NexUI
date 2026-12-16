-- NexUI | Core/State | Tabel Library + nilai default (versi, parent GUI, folder config, tema dan icon default).
local NX = ...

local Library = {}
Library.__index = Library
Library.Version = "3.4.0"
Library.ParentMode = "Auto" -- "Auto" | "PlayerGui"
Library.Parent = nil -- isi Instance sendiri untuk menimpa
Library.ConfigFolder = "NexUI" -- folder config/cache di executor
Library.Flags = {}
Library.WarnIcons = false
Library.GlyphFallback = true
Library._flagObjs = {}
Library._owners = {}
Library.DefaultIconSet = "lucide"
Library.DefaultStyle = "Nex"
Library.DefaultMode = "Dark"
Library.FontFamily = nil -- contoh: "rbxassetid://1234567890" (Font Family Geist milikmu)

NX.Library = Library
