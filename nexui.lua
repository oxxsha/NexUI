--[[
	NexUI v3.7.0 -- UI library Roblox (Luau), executor dan Studio.
	FILE INI HASIL BUILD. Jangan diedit langsung: ubah file di src/ lalu jalankan `python3 build.py`.
	Dokumentasi: README.md | Riwayat versi: CHANGELOG.md
]]

local MODULES = {}

----------------------------------------------------------------------
-- src/Core/Services.lua
----------------------------------------------------------------------
MODULES["Core/Services"] = function(...)
-- NexUI | Core/Services | Service Roblox (cloneref bila ada) dan referensi script host.
local NX = ...

-- Executor: cloneref (kalau ada) dipakai untuk semua service.
local cloneref = cloneref or function(x)
	return x
end
local function getService(name)
	local ok, s = pcall(game.GetService, game, name)
	if ok and s then
		local ok2, c = pcall(cloneref, s)
		return ok2 and c or s
	end
	return nil
end

pcall(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
end)

local TweenService = getService("TweenService")
local UserInputService = getService("UserInputService")
local Players = getService("Players")
local GuiService = getService("GuiService")
local HttpService = getService("HttpService")
local CoreGui = getService("CoreGui")
local RunService = getService("RunService")

-- `script` hanya ada di Studio; di executor nilnya.
local hostScript
do
	local ok, s = pcall(function()
		return script
	end)
	if ok and typeof(s) == "Instance" then
		hostScript = s
	end
end

NX.CoreGui = CoreGui
NX.GuiService = GuiService
NX.HttpService = HttpService
NX.Players = Players
NX.TweenService = TweenService
NX.UserInputService = UserInputService
NX.hostScript = hostScript
NX.RunService = RunService
end

----------------------------------------------------------------------
-- src/Core/State.lua
----------------------------------------------------------------------
MODULES["Core/State"] = function(...)
-- NexUI | Core/State | Tabel Library + nilai default (versi, parent GUI, folder config, tema dan icon default).
local NX = ...

local Library = {}
Library.__index = Library
Library.Version = "3.7.0"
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
end

----------------------------------------------------------------------
-- src/Core/Themes.lua
----------------------------------------------------------------------
MODULES["Core/Themes"] = function(...)
-- NexUI | Core/Themes | Preset tema Nex dan Geist (Dark/Light) serta swatch aksen bawaan.
local NX = ...

local Library = NX.Library

Library.Presets = {
	-- Gaya default, sama dengan mockup.
	Nex = {
		Dark = {
			Background = Color3.fromRGB(24, 24, 29),
			Surface = Color3.fromRGB(31, 31, 38),
			Element = Color3.fromRGB(40, 40, 49),
			Stroke = Color3.fromRGB(58, 58, 70),
			Text = Color3.fromRGB(235, 235, 240),
			SubText = Color3.fromRGB(150, 150, 165),
			Accent = Color3.fromRGB(99, 102, 241),
		},
		Light = {
			Background = Color3.fromRGB(243, 243, 247),
			Surface = Color3.fromRGB(255, 255, 255),
			Element = Color3.fromRGB(236, 236, 242),
			Stroke = Color3.fromRGB(214, 214, 224),
			Text = Color3.fromRGB(24, 24, 32),
			SubText = Color3.fromRGB(110, 110, 128),
			Accent = Color3.fromRGB(99, 102, 241),
		},
	},
	-- Skala abu-abu Vercel Geist. Dark memakai nilai resmi (#1a1a1a, #2e2e2e,
	-- #ededed, #a0a0a0, biru #006efe). Light adalah pendekatan dari skala Geist.
	Geist = {
		Dark = {
			Background = Color3.fromRGB(0, 0, 0),
			Surface = Color3.fromRGB(10, 10, 10),
			Element = Color3.fromRGB(26, 26, 26),
			Stroke = Color3.fromRGB(46, 46, 46),
			Text = Color3.fromRGB(237, 237, 237),
			SubText = Color3.fromRGB(160, 160, 160),
			Accent = Color3.fromRGB(0, 110, 254),
		},
		Light = {
			Background = Color3.fromRGB(255, 255, 255),
			Surface = Color3.fromRGB(250, 250, 250),
			Element = Color3.fromRGB(242, 242, 242),
			Stroke = Color3.fromRGB(235, 235, 235),
			Text = Color3.fromRGB(23, 23, 23),
			SubText = Color3.fromRGB(102, 102, 102),
			Accent = Color3.fromRGB(0, 114, 245),
		},
	},
}

-- Kompatibel dengan v1/v2 (dulu Library.Theme dipakai sebagai tema default).
Library.Theme = Library.Presets.Nex.Dark

-- Warna swatch default untuk AddAccentPicker (sama dengan gambar).
Library.AccentPresets = {
	{ Name = "Indigo", Color = Color3.fromRGB(99, 102, 241) },
	{ Name = "Pink", Color = Color3.fromRGB(236, 72, 153) },
	{ Name = "Green", Color = Color3.fromRGB(34, 197, 94) },
	{ Name = "Amber", Color = Color3.fromRGB(245, 158, 11) },
}
end

----------------------------------------------------------------------
-- src/Core/Metrics.lua
----------------------------------------------------------------------
MODULES["Core/Metrics"] = function(...)
-- NexUI | Core/Metrics | Radius sudut dan ukuran komponen (touch vs desktop).
local NX = ...

local UserInputService = NX.UserInputService

-- Radius sudut.
local R = { Window = 14, Bar = 22, Panel = 16, Popup = 16, Row = 10, Item = 10 }

----------------------------------------------------------------------
-- Metrics (touch vs desktop)
----------------------------------------------------------------------

local function getMetrics()
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	return {
		Touch = touch,
		Row = touch and 42 or 40,
		Tab = touch and 40 or 36,
		Tile = touch and 42 or 40,
		Item = touch and 38 or 34,
		Text = touch and 13 or 13,
		Icon = touch and 20 or 18,
	}
end

NX.R = R
NX.getMetrics = getMetrics
end

----------------------------------------------------------------------
-- src/Core/Util.lua
----------------------------------------------------------------------
MODULES["Core/Util"] = function(...)
-- NexUI | Core/Util | Pembantu dasar: create, corner, padding, tween, fire, deteksi pointer.
local NX = ...

local Library, TweenService = NX.Library, NX.TweenService

local function create(class, props, children)
	local inst = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			inst[k] = v
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	inst.Parent = parent
	return inst
end

local function corner(r)
	return create("UICorner", { CornerRadius = UDim.new(0, r or 6) })
end

local function circle()
	return create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

local function padding(p)
	local u = UDim.new(0, p)
	return create("UIPadding", { PaddingTop = u, PaddingBottom = u, PaddingLeft = u, PaddingRight = u })
end

local function tween(inst, props, t, style, dir)
	local tw = TweenService:Create(
		inst,
		TweenInfo.new(Library.ReduceMotion and 0 or (t or 0.15), style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end

local function fire(cb, ...)
	if not cb then
		return
	end
	task.spawn(function(...)
		local ok, err = pcall(cb, ...)
		if not ok then
			warn("[NexUI] callback error: " .. tostring(err))
		end
	end, ...)
end

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

NX.circle = circle
NX.corner = corner
NX.create = create
NX.fire = fire
NX.isMove = isMove
NX.isPointer = isPointer
NX.padding = padding
NX.tween = tween
end

----------------------------------------------------------------------
-- src/Core/Motion.lua
----------------------------------------------------------------------
MODULES["Core/Motion"] = function(...)
-- NexUI | Core/Motion | Feedback tekan dan mode hemat animasi (Library:SetReduceMotion).
local NX = ...

local Library = NX.Library
local create, tween = NX.create, NX.tween

-- Tekan = target mengecil sedikit, lepas = membal kembali. Satu gaya untuk semua tombol.
local function pressable(button, target, depth)
	target = target or button
	local sc = create("UIScale", { Scale = 1, Parent = target })
	local function release()
		tween(sc, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
	end
	button.MouseButton1Down:Connect(function()
		tween(sc, { Scale = depth or 0.95 }, 0.09, Enum.EasingStyle.Quad)
	end)
	button.MouseButton1Up:Connect(release)
	button.MouseLeave:Connect(release)
	return sc
end

-- true = semua animasi selesai seketika (HP lemah, atau preferensi pengguna).
function Library:SetReduceMotion(v)
	Library.ReduceMotion = v and true or false
end

NX.pressable = pressable
end

----------------------------------------------------------------------
-- src/Core/Gui.lua
----------------------------------------------------------------------
MODULES["Core/Gui"] = function(...)
-- NexUI | Core/Gui | ScreenGui: pilih parent (gethui/CoreGui/PlayerGui) dan ukuran layar tersedia.
local NX = ...

local CoreGui, Library, Players, create = NX.CoreGui, NX.Library, NX.Players, NX.create

local function pickParent()
	if Library.Parent then
		return Library.Parent
	end
	if Library.ParentMode ~= "PlayerGui" then
		if type(gethui) == "function" then
			local ok, ui = pcall(gethui)
			if ok and typeof(ui) == "Instance" then
				return ui
			end
		end
		if CoreGui then
			-- Di Studio parenting ke CoreGui gagal (tanpa izin), di executor berhasil.
			local ok = pcall(function()
				local f = Instance.new("Folder")
				f.Parent = CoreGui
				f:Destroy()
			end)
			if ok then
				return CoreGui
			end
		end
	end
	local lp = Players.LocalPlayer
	if not lp then
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		lp = Players.LocalPlayer
	end
	return lp:WaitForChild("PlayerGui")
end

local function newScreenGui(name, displayOrder)
	local gui = create("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = displayOrder or 100,
	})
	if type(syn) == "table" and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, gui)
	end
	gui.Parent = pickParent()
	pcall(function()
		gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	end)
	return gui
end

local function availableSize(gui)
	local a = gui.AbsoluteSize
	if a.X < 10 or a.Y < 10 then
		local cam = workspace.CurrentCamera
		a = cam and cam.ViewportSize or Vector2.new(1280, 720)
	end
	return a
end

local function guiOrigin(gui)
	local o = Vector2.zero
	pcall(function()
		o = gui.AbsolutePosition
	end)
	return o
end

NX.availableSize = availableSize
NX.guiOrigin = guiOrigin
NX.newScreenGui = newScreenGui
end

----------------------------------------------------------------------
-- src/Core/Theme.lua
----------------------------------------------------------------------
MODULES["Core/Theme"] = function(...)
-- NexUI | Core/Theme | Font, binding warna ke tema (bind/refreshTheme), mixin Themable, stroke dan label.
local NX = ...

local Library, create, fire, tween = NX.Library, NX.create, NX.fire, NX.tween

local FONT_ENUM = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
}

local function fontFace(owner, weight)
	local family = owner.FontFamily
	if family then
		return Font.new(family, Enum.FontWeight[weight] or Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	end
	return Font.fromEnum(FONT_ENUM[weight] or Enum.Font.Gotham)
end

----------------------------------------------------------------------
-- Theme binding: warna dihitung dari tema, jadi bisa diganti saat runtime
----------------------------------------------------------------------

local function resolverFor(src)
	if type(src) == "function" then
		return src
	end
	return function(t)
		return t[src]
	end
end

-- src = nama key tema ("Accent") atau function(theme) -> nilai
local function bind(owner, inst, prop, src)
	local fn = resolverFor(src)
	local props = owner._binds[inst]
	if not props then
		props = {}
		owner._binds[inst] = props
	end
	props[prop] = fn
	inst[prop] = fn(owner.Theme)
	return inst
end

local function refreshTheme(owner)
	for inst, props in pairs(owner._binds) do
		if inst.Parent then
			local goal = {}
			for prop, fn in pairs(props) do
				goal[prop] = fn(owner.Theme)
			end
			tween(inst, goal, 0.2)
		end
	end
	for _, cb in ipairs(owner._themeCbs) do
		fire(cb, owner.Theme)
	end
end

local function initTheme(owner, opts)
	local style = Library.DefaultStyle
	if opts.Style and Library.Presets[opts.Style] then
		style = opts.Style
	end
	local mode = Library.DefaultMode
	if opts.Mode and Library.Presets[style][opts.Mode] then
		mode = opts.Mode
	end
	owner._style = style
	owner._mode = mode
	owner._binds = setmetatable({}, { __mode = "k" })
	owner._themeCbs = {}
	owner.FontFamily = opts.FontFamily or Library.FontFamily

	local theme = table.clone(Library.Presets[style][mode])
	for k, v in pairs(opts.Theme or {}) do
		theme[k] = v
	end
	if opts.Accent then
		theme.Accent = opts.Accent
	end
	owner._accent = opts.Accent or (opts.Theme and opts.Theme.Accent) or nil
	owner.Theme = theme
end

-- Mixin untuk Window dan Dock
local Themable = {}

function Themable:GetTheme()
	return self.Theme
end

function Themable:_applyPreset()
	local base = Library.Presets[self._style][self._mode]
	for k, v in pairs(base) do
		self.Theme[k] = v
	end
	if self._accent then
		self.Theme.Accent = self._accent
	end
	refreshTheme(self)
end

function Themable:SetAccent(color)
	self._accent = color
	self.Theme.Accent = color
	refreshTheme(self)
end

function Themable:SetMode(mode)
	if not Library.Presets[self._style][mode] then
		return
	end
	self._mode = mode
	self:_applyPreset()
end

function Themable:SetStyle(style)
	local preset = Library.Presets[style]
	if not preset then
		return
	end
	self._style = style
	if not preset[self._mode] then
		self._mode = "Dark"
	end
	self:_applyPreset()
end

function Themable:SetTheme(tbl)
	for k, v in pairs(tbl or {}) do
		self.Theme[k] = v
	end
	if tbl and tbl.Accent then
		self._accent = tbl.Accent
	end
	refreshTheme(self)
end

function Themable:OnThemeChanged(fn)
	table.insert(self._themeCbs, fn)
end

local function stroke(owner, src, thickness)
	local s = create("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	bind(owner, s, "Color", src or "Stroke")
	return s
end

-- TextLabel dengan font + warna dari tema
local function label(owner, props, weight, colorSrc)
	props.BackgroundTransparency = 1
	props.FontFace = fontFace(owner, weight or "Medium")
	local inst = create("TextLabel", props)
	bind(owner, inst, "TextColor3", colorSrc or "Text")
	return inst
end

local function activeColor(t)
	return t.Element:Lerp(t.Accent, 0.14)
end

NX.Themable = Themable
NX.activeColor = activeColor
NX.bind = bind
NX.fontFace = fontFace
NX.initTheme = initTheme
NX.label = label
NX.stroke = stroke
end

----------------------------------------------------------------------
-- src/Core/Icons.lua
----------------------------------------------------------------------
MODULES["Core/Icons"] = function(...)
-- NexUI | Core/Icons | Icon set (Lucide dll), provider, glyph cadangan, makeIcon.
local NX = ...

local Library, bind, create, fontFace = NX.Library, NX.bind, NX.create, NX.fontFace
local hostScript = NX.hostScript

local iconSets = {}
local warnedSets = {}

-- Varian default dicoba otomatis kalau nama pendek tidak ketemu.
Library.IconVariants = { solar = "linear" }

-- Alias nama umum -> nama asli di set itu (best effort, sesuaikan dengan sheet-mu).
Library.IconAliases = {
	solar = {
		house = "home-2-linear",
		settings = "settings-linear",
		bell = "bell-linear",
		palette = "palette-linear",
		info = "info-circle-linear",
		x = "close-circle-linear",
		minus = "minus-circle-linear",
		ellipsis = "menu-dots-linear",
		["chevron-down"] = "alt-arrow-down-linear",
	},
	sf = {
		settings = "gearshape",
		palette = "paintpalette",
		info = "info-circle",
		x = "xmark",
	},
}

local function moduleNameFor(setName)
	return string.upper(string.sub(setName, 1, 1)) .. string.sub(setName, 2) .. "Icons"
end

local function buildProvider(setName, data)
	local set = (type(data.Icons) == "table" and data.Icons) or data
	return function(name)
		local v = set[name] or set[setName .. "-" .. name]
		if v == nil then
			local variant = Library.IconVariants[setName]
			if variant then
				v = set[name .. "-" .. variant]
			end
		end
		if v == nil then
			local aliases = Library.IconAliases[setName]
			local real = aliases and aliases[name]
			if real then
				v = set[real]
			end
		end
		return v
	end
end

local function loadSet(setName)
	local cached = iconSets[setName]
	if cached ~= nil then
		return cached or nil
	end
	local modName = moduleNameFor(setName)
	local mod = hostScript and (hostScript:FindFirstChild(modName) or (hostScript.Parent and hostScript.Parent:FindFirstChild(modName)))
	if not mod then
		iconSets[setName] = false
		return nil
	end
	local ok, data = pcall(require, mod)
	if not ok or type(data) ~= "table" then
		warn("[NexUI] gagal require " .. modName .. ": " .. tostring(data))
		iconSets[setName] = false
		return nil
	end
	local provider = buildProvider(setName, data)
	iconSets[setName] = provider
	return provider
end

-- Daftarkan set dari tabel data (format sama dengan ModuleScript <Set>Icons).
function Library:RegisterIconTable(setName, data)
	iconSets[string.lower(setName)] = buildProvider(string.lower(setName), data)
end

-- source: tabel | ModuleScript | URL string (executor, butuh HttpGet + loadstring).
function Library:LoadIconSet(setName, source)
	setName = string.lower(setName)
	local data = source
	if typeof(source) == "Instance" then
		local ok, d = pcall(require, source)
		data = ok and d or nil
	elseif type(source) == "string" then
		local ok, d = pcall(function()
			local body = game:HttpGet(source)
			return loadstring(body)()
		end)
		data = ok and d or nil
	end
	if type(data) ~= "table" then
		return false
	end
	Library:RegisterIconTable(setName, data)
	return true
end

function Library:RegisterIconSet(setName, provider)
	iconSets[string.lower(setName)] = provider
end

function Library:SetDefaultIconSet(setName)
	Library.DefaultIconSet = string.lower(setName)
end

-- Kompatibel dengan v1: mengganti provider set default.
function Library:SetIconProvider(fn)
	iconSets[Library.DefaultIconSet] = fn
end

local function lookupIcon(setName, iconName)
	local provider = loadSet(setName)
	if not provider then
		if Library.WarnIcons and not warnedSets[setName] then
			warnedSets[setName] = true
			warn(string.format(
				"[NexUI] Icon set '%s' belum ada. Tambahkan ModuleScript '%s' di dalam UILibrary atau panggil Library:RegisterIconSet('%s', fn).",
				setName, moduleNameFor(setName), setName
			))
		end
		return nil
	end
	return provider(iconName)
end

local function paintIcon(img, data)
	if type(data) == "string" then
		img.Image = data
		return true
	elseif type(data) == "table" then
		img.Image = data.Image or ""
		if data.ImageRectSize then
			img.ImageRectSize = data.ImageRectSize
		end
		img.ImageRectOffset = data.ImageRectOffset or data.ImageRectPosition or Vector2.zero
		return true
	end
	return false
end

-- Ubah data icon jadi properti ImageLabel. Return true kalau berhasil.
local function applyIcon(img, icon)
	img.ImageRectOffset = Vector2.zero
	img.ImageRectSize = Vector2.zero
	if type(icon) == "number" then
		img.Image = "rbxassetid://" .. icon
		return true
	end
	if type(icon) ~= "string" or icon == "" then
		return false
	end
	if string.find(icon, "^rbxasset") then
		img.Image = icon
		return true
	end

	local setName, iconName = string.match(icon, "^([%w_]+):(.+)$")
	local explicit = setName ~= nil
	if explicit then
		setName = string.lower(setName)
	else
		setName, iconName = Library.DefaultIconSet, icon
	end

	local data = lookupIcon(setName, iconName)
	if data == nil and not explicit and setName ~= "lucide" then
		data = lookupIcon("lucide", iconName) -- cadangan untuk icon internal (x, minus, dll)
	end
	if data == nil then
		return false
	end
	return paintIcon(img, data)
end

Library.GlyphIcons = {
	-- Hanya karakter ASCII: font Roblox (Gotham) tidak punya simbol seperti ⌂ ⚙ ☰ ▾ dan menampilkannya sebagai kotak.
	-- Untuk icon gambar muat set Lucide: Library:LoadIconSet("lucide", url LucideIcons.lua).
	x = "x", close = "x", minus = "-", plus = "+", check = "v",
	["chevron-down"] = "v", ["chevron-up"] = "^", ["chevron-right"] = ">", ["chevron-left"] = "<",
	ellipsis = "...", menu = "=", house = "H", home = "H", settings = "S", cog = "S",
	sliders = "=", ["sliders-horizontal"] = "=", palette = "P", info = "i", bell = "!",
	star = "*", heart = "+", user = "U", users = "U", search = "?", copy = "C", sword = "/",
}

local function glyphFor(icon)
	if type(icon) ~= "string" or string.find(icon, "^rbxasset") then
		return nil
	end
	local name = string.match(icon, ":(.+)$") or icon
	return Library.GlyphIcons[name] or string.upper(string.sub(name, 1, 1))
end

local function makeIcon(owner, parent, icon, size, colorSrc)
	if not icon then
		return nil
	end
	local img = create("ImageLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size),
	})
	if not applyIcon(img, icon) then
		local g = Library.GlyphFallback and glyphFor(icon)
		if not g then
			img:Destroy()
			return nil
		end
		-- Fallback tanpa spritesheet: glyph teks yang mengikuti ImageColor3/ImageTransparency
		local t = create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Text = g,
			TextSize = math.max(math.floor(size * 0.95), 10),
			FontFace = fontFace(owner, "Bold"),
			Parent = img,
		})
		bind(owner, t, "TextColor3", colorSrc or "Text")
		img:GetPropertyChangedSignal("ImageColor3"):Connect(function()
			t.TextColor3 = img.ImageColor3
		end)
		img:GetPropertyChangedSignal("ImageTransparency"):Connect(function()
			t.TextTransparency = img.ImageTransparency
		end)
		img.Parent = parent
		return img
	end
	bind(owner, img, "ImageColor3", colorSrc or "Text")
	img.Parent = parent
	return img
end

NX.applyIcon = applyIcon
NX.makeIcon = makeIcon
end

----------------------------------------------------------------------
-- src/Elements/Base.lua
----------------------------------------------------------------------
MODULES["Elements/Base"] = function(...)
-- NexUI | Elements/Base | Tabel Elements + pembantu baris (newRow, rowLabel).
local NX = ...

local R, bind, corner, create = NX.R, NX.bind, NX.corner, NX.create
local label, stroke = NX.label, NX.stroke

local Elements = {}

local function newRow(self, height)
	local W = self.Window
	self._order = (self._order or 0) + 1
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, height or W.Metrics.Row),
		LayoutOrder = self._order,
		Parent = self.Container,
	}, { corner(R.Row), stroke(W, "Stroke") })
	bind(W, row, "BackgroundColor3", "Element")
	if W._glass then
		row.BackgroundTransparency = W._glass
	end
	if W._rowReg then
		W._rowReg[row] = { owner = self }
	end
	self._lastRow = row
	return row
end

local function rowLabel(self, row, text, rightPad)
	local W = self.Window
	local reg = W._rowReg and W._rowReg[row]
	if reg then
		reg.text = tostring(text)
	end
	return label(W, {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -(14 + (rightPad or 14)), 1, 0),
		Text = text,
		TextSize = W.Metrics.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	}, "Medium", "Text")
end

NX.Elements = Elements
NX.newRow = newRow
NX.rowLabel = rowLabel
end

----------------------------------------------------------------------
-- src/Elements/Label.lua
----------------------------------------------------------------------
MODULES["Elements/Label"] = function(...)
-- NexUI | Elements/Label | AddLabel.
local NX = ...

local Elements, bind, fontFace, newRow = NX.Elements, NX.bind, NX.fontFace, NX.newRow
local rowLabel = NX.rowLabel

function Elements:AddLabel(text)
	local W = self.Window
	local row = newRow(self, 32)
	local lbl = rowLabel(self, row, text or "Label")
	bind(W, lbl, "TextColor3", "SubText")
	lbl.FontFace = fontFace(W, "Regular")
	local obj = {}
	function obj:Set(t)
		lbl.Text = t
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Paragraph.lua
----------------------------------------------------------------------
MODULES["Elements/Paragraph"] = function(...)
-- NexUI | Elements/Paragraph | AddParagraph.
local NX = ...

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, label, padding, stroke = NX.create, NX.label, NX.padding, NX.stroke

-- Teks panjang yang otomatis wrap (cocok untuk tab About).
function Elements:AddParagraph(o)
	if type(o) == "string" then
		o = { Content = o }
	end
	o = o or {}
	local W = self.Window
	self._order = (self._order or 0) + 1
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._order,
		Parent = self.Container,
	}, {
		corner(R.Row),
		stroke(W, "Stroke"),
		padding(12),
		create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	bind(W, row, "BackgroundColor3", "Element")
	if o.Title then
		label(W, {
			Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = 1,
			Text = o.Title,
			TextSize = W.Metrics.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		}, "Bold", "Text")
	end
	local body = label(W, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Text = o.Content or "",
		TextSize = W.Metrics.Text - 1,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = row,
	}, "Regular", "SubText")
	local obj = {}
	function obj:Set(t)
		body.Text = t
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Button.lua
----------------------------------------------------------------------
MODULES["Elements/Button"] = function(...)
-- NexUI | Elements/Button | AddButton.
local NX = ...

local pressable = NX.pressable

local Elements, create, fire, makeIcon = NX.Elements, NX.create, NX.fire, NX.makeIcon
local newRow, rowLabel, tween = NX.newRow, NX.rowLabel, NX.tween

function Elements:AddButton(o)
	o = o or {}
	local W = self.Window
	local row = newRow(self)
	local lbl = rowLabel(self, row, o.Name or "Button", o.Icon and 46 or 14)
	local btn = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = row,
	})
	pressable(btn, row, 0.97)
	local ic = makeIcon(W, row, o.Icon, W.Metrics.Icon, "SubText")
	if ic then
		ic.AnchorPoint = Vector2.new(1, 0.5)
		ic.Position = UDim2.new(1, -14, 0.5, 0)
	end
	btn.MouseEnter:Connect(function()
		tween(row, { BackgroundColor3 = W.Theme.Stroke })
	end)
	btn.MouseLeave:Connect(function()
		tween(row, { BackgroundColor3 = W.Theme.Element })
	end)
	btn.MouseButton1Down:Connect(function()
		tween(row, { BackgroundColor3 = W.Theme.Stroke:Lerp(W.Theme.Accent, 0.22) }, 0.08)
	end)
	local disabled = false
	btn.MouseButton1Click:Connect(function()
		if disabled then
			return
		end
		row.BackgroundColor3 = W.Theme.Accent
		tween(row, { BackgroundColor3 = W.Theme.Element }, 0.3)
		fire(o.Callback)
	end)

	local obj = {}
	function obj:SetText(t)
		lbl.Text = t
	end
	function obj:SetDisabled(v)
		disabled = v and true or false
		lbl.TextTransparency = disabled and 0.55 or 0
		if ic then
			ic.ImageTransparency = disabled and 0.55 or 0
		end
	end
	function obj:Fire()
		if not disabled then
			fire(o.Callback)
		end
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Toggle.lua
----------------------------------------------------------------------
MODULES["Elements/Toggle"] = function(...)
-- NexUI | Elements/Toggle | AddToggle.
local NX = ...

local pressable = NX.pressable

local Elements, bind, circle, create = NX.Elements, NX.bind, NX.circle, NX.create
local fire, newRow, rowLabel, tween = NX.fire, NX.newRow, NX.rowLabel, NX.tween

function Elements:AddToggle(o)
	o = o or {}
	local W = self.Window
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Toggle", 72)

	local state = false
	local track = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(44, 26),
		Parent = row,
	}, { circle() })
	bind(W, track, "BackgroundColor3", function(t)
		return state and t.Accent or t.Stroke
	end)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = Color3.fromRGB(245, 245, 250),
		Parent = track,
	}, { circle() })
	local hit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	pressable(hit, row, 0.985)

	-- Knob memanjang saat ditekan (efek "liquid"), lalu memantul ke posisi akhir.
	local function knobGoal(pressed)
		local w = pressed and 27 or 20
		local x = state and (41 - w) or 3
		return { Size = UDim2.fromOffset(w, 20), Position = UDim2.new(0, x, 0.5, 0) }
	end

	local obj = {}
	function obj:Set(v, silent)
		state = v and true or false
		tween(track, { BackgroundColor3 = state and W.Theme.Accent or W.Theme.Stroke }, 0.25)
		tween(knob, knobGoal(false), 0.4, Enum.EasingStyle.Back)
		if not silent then
			fire(o.Callback, state)
		end
	end
	function obj:Get()
		return state
	end
	hit.MouseButton1Down:Connect(function()
		tween(knob, knobGoal(true), 0.2, Enum.EasingStyle.Quint)
	end)
	hit.MouseButton1Up:Connect(function()
		tween(knob, knobGoal(false), 0.3, Enum.EasingStyle.Back)
	end)
	hit.MouseLeave:Connect(function()
		tween(knob, knobGoal(false), 0.3, Enum.EasingStyle.Back)
	end)
	hit.MouseButton1Click:Connect(function()
		obj:Set(not state)
	end)
	if o.Default then
		obj:Set(true, true)
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Slider.lua
----------------------------------------------------------------------
MODULES["Elements/Slider"] = function(...)
-- NexUI | Elements/Slider | AddSlider.
local NX = ...

local Elements, UserInputService, bind, circle = NX.Elements, NX.UserInputService, NX.bind, NX.circle
local create, fire, isMove, isPointer = NX.create, NX.fire, NX.isMove, NX.isPointer
local label, newRow, stroke, tween = NX.label, NX.newRow, NX.stroke, NX.tween

function Elements:AddSlider(o)
	o = o or {}
	local W = self.Window
	local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
	local row = newRow(self, W.Metrics.Row + 14)
	label(W, {
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(0.6, -14, 0, 20),
		Text = o.Name or "Slider",
		TextSize = W.Metrics.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	}, "Medium", "Text")
	local valueLabel = label(W, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 6),
		Size = UDim2.new(0.4, -14, 0, 20),
		Text = "",
		TextSize = W.Metrics.Text - 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	}, "Regular", "SubText")
	local bar = create("Frame", {
		Position = UDim2.new(0, 14, 1, -20),
		Size = UDim2.new(1, -28, 0, 8),
		Parent = row,
	}, { circle() })
	bind(W, bar, "BackgroundColor3", "Stroke")
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Parent = bar,
	}, { circle() })
	bind(W, fill, "BackgroundColor3", "Accent")
	local thumb = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(245, 245, 250),
		ZIndex = 3,
		Parent = fill,
	}, { circle(), stroke(W, "Stroke") })

	local value = min
	local obj = {}
	function obj:Set(v, silent)
		v = math.clamp(math.floor(v / inc + 0.5) * inc, min, max)
		value = v
		local frac = (max == min) and 0 or (v - min) / (max - min)
		tween(fill, { Size = UDim2.fromScale(frac, 1) }, 0.08)
		valueLabel.Text = tostring(math.floor(v * 1000 + 0.5) / 1000) .. (o.Suffix or "")
		if not silent then
			fire(o.Callback, v)
		end
	end
	function obj:Get()
		return value
	end

	local dragging = false
	local scroller
	local function update(input)
		local frac = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		obj:Set(min + (max - min) * frac)
	end
	local function stopDrag()
		dragging = false
		W._uiDrag = false
		tween(thumb, { Size = UDim2.fromOffset(14, 14) }, 0.3, Enum.EasingStyle.Back)
		if scroller then
			scroller.ScrollingEnabled = true
			scroller = nil
		end
	end
	row.InputBegan:Connect(function(input)
		if isPointer(input) then
			dragging = true
			W._uiDrag = true
			tween(thumb, { Size = UDim2.fromOffset(20, 20) }, 0.25, Enum.EasingStyle.Back)
			-- cegah halaman ikut scroll saat slider digeser (penting di HP)
			scroller = row:FindFirstAncestorWhichIsA("ScrollingFrame")
			if scroller then
				scroller.ScrollingEnabled = false
			end
			update(input)
		end
	end)
	table.insert(W._conns, UserInputService.InputChanged:Connect(function(input)
		if dragging and isMove(input) then
			update(input)
		end
	end))
	table.insert(W._conns, UserInputService.InputEnded:Connect(function(input)
		if isPointer(input) and dragging then
			stopDrag()
		end
	end))

	obj:Set(o.Default or min, true)
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/TextBox.lua
----------------------------------------------------------------------
MODULES["Elements/TextBox"] = function(...)
-- NexUI | Elements/TextBox | AddTextBox.
local NX = ...

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, newRow = NX.create, NX.fire, NX.fontFace, NX.newRow
local rowLabel, stroke = NX.rowLabel, NX.stroke

function Elements:AddTextBox(o)
	o = o or {}
	local W = self.Window
	local row = newRow(self)
	rowLabel(self, row, o.Name or "TextBox", 164)
	local box = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.new(0, 144, 1, -14),
		FontFace = fontFace(W, "Regular"),
		Text = o.Default or "",
		PlaceholderText = o.Placeholder or "...",
		TextSize = W.Metrics.Text - 1,
		ClearTextOnFocus = false,
		Parent = row,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, box, "BackgroundColor3", "Background")
	bind(W, box, "TextColor3", "Text")
	bind(W, box, "PlaceholderColor3", "SubText")
	box.FocusLost:Connect(function(enter)
		fire(o.Callback, box.Text, enter)
	end)
	local obj = {}
	function obj:Set(t)
		box.Text = t
	end
	function obj:Get()
		return box.Text
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Dropdown.lua
----------------------------------------------------------------------
MODULES["Elements/Dropdown"] = function(...)
-- NexUI | Elements/Dropdown | AddDropdown.
local NX = ...

local pressable = NX.pressable

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, label = NX.create, NX.fire, NX.fontFace, NX.label
local makeIcon, newRow, rowLabel, tween = NX.makeIcon, NX.newRow, NX.rowLabel, NX.tween

function Elements:AddDropdown(o)
	o = o or {}
	local W = self.Window
	local HEAD, ITEM, MAXVISIBLE = W.Metrics.Row, W.Metrics.Item, 5
	local row = newRow(self, HEAD)
	row.ClipsDescendants = true
	rowLabel(self, row, o.Name or "Dropdown", 170)

	local current = label(W, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -38, 0, 0),
		Size = UDim2.new(0, 120, 0, HEAD),
		Text = "Pilih...",
		TextSize = W.Metrics.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	}, "Bold", "SubText")
	local arrow = makeIcon(W, row, "chevron-down", 16, "SubText")
	if arrow then
		arrow.AnchorPoint = Vector2.new(0.5, 0.5)
		arrow.Position = UDim2.new(1, -20, 0, HEAD / 2)
	end
	local head = create("TextButton", {
		Size = UDim2.new(1, 0, 0, HEAD),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	pressable(head, row, 0.985)
	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, HEAD),
		Size = UDim2.new(1, 0, 1, -HEAD),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = row,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 2),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	bind(W, list, "ScrollBarImageColor3", "Stroke")

	local options = o.Options or {}
	local selected
	local open = false
	local buttons = {}
	local obj = {}

	local function openHeight()
		return HEAD + math.min(#options, MAXVISIBLE) * (ITEM + 2) + 6
	end

	local function setOpen(v)
		open = v
		tween(row, { Size = UDim2.new(1, 0, 0, open and openHeight() or HEAD) }, 0.18)
		if arrow then
			tween(arrow, { Rotation = open and 180 or 0 }, 0.18)
		end
	end

	local function paint()
		for opt, b in pairs(buttons) do
			b.TextColor3 = (opt == selected) and W.Theme.Accent or W.Theme.Text
		end
	end

	function obj:Set(v, silent)
		selected = v
		current.Text = tostring(v)
		paint()
		if not silent then
			fire(o.Callback, v)
		end
	end
	function obj:Get()
		return selected
	end
	function obj:Refresh(newOptions)
		options = newOptions or {}
		for _, b in pairs(buttons) do
			b:Destroy()
		end
		buttons = {}
		for i, opt in ipairs(options) do
			local b = create("TextButton", {
				Size = UDim2.new(1, -12, 0, ITEM),
				LayoutOrder = i,
				AutoButtonColor = false,
				FontFace = fontFace(W, "Medium"),
				Text = tostring(opt),
				TextSize = W.Metrics.Text - 1,
				Parent = list,
			}, { corner(R.Item - 2) })
			bind(W, b, "BackgroundColor3", "Background")
			bind(W, b, "TextColor3", function(t)
				return (opt == selected) and t.Accent or t.Text
			end)
			b.MouseButton1Click:Connect(function()
				obj:Set(opt)
				setOpen(false)
			end)
			buttons[opt] = b
		end
		paint()
		if open then
			setOpen(true)
		end
	end

	head.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)
	obj:Refresh(options)
	if o.Default ~= nil then
		obj:Set(o.Default, true)
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/ColorSwatches.lua
----------------------------------------------------------------------
MODULES["Elements/ColorSwatches"] = function(...)
-- NexUI | Elements/ColorSwatches | AddColorSwatches.
local NX = ...

local Elements, bind, circle, create = NX.Elements, NX.bind, NX.circle, NX.create
local fire, newRow, rowLabel, tween = NX.fire, NX.newRow, NX.rowLabel, NX.tween

-- Baris swatch warna bulat (seperti "Accent" di gambar).
-- Colors = { Color3, ... }, Default = Color3 atau index.
function Elements:AddColorSwatches(o)
	o = o or {}
	local W = self.Window
	local colors = o.Colors or {}
	local sw = W.Metrics.Touch and 32 or 28
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Color", #colors * (sw + 6) + 18)
	local holder = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(0, sw),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = row,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
	})

	local items = {}
	local obj = {}
	for i, c in ipairs(colors) do
		local btn = create("TextButton", {
			Size = UDim2.fromOffset(sw, sw),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = i,
			Parent = holder,
		}, { circle() })
		local ring = create("UIStroke", {
			Thickness = 2,
			Transparency = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = btn,
		})
		bind(W, ring, "Color", "Text")
		create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(sw - 10, sw - 10),
			BackgroundColor3 = c,
			Parent = btn,
		}, { circle() })
		items[i] = { ring = ring }
		btn.MouseButton1Click:Connect(function()
			obj:Set(i)
		end)
	end

	function obj:Set(i, silent)
		for j, it in ipairs(items) do
			tween(it.ring, { Transparency = (j == i) and 0 or 1 }, 0.15)
		end
		if not silent and colors[i] then
			fire(o.Callback, colors[i], i)
		end
	end
	function obj:SetColor(c, silent)
		for j, col in ipairs(colors) do
			if col == c then
				obj:Set(j, silent)
				return
			end
		end
		obj:Set(0, silent)
	end

	if typeof(o.Default) == "Color3" then
		obj:SetColor(o.Default, true)
	elseif type(o.Default) == "number" then
		obj:Set(o.Default, true)
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/AccentPicker.lua
----------------------------------------------------------------------
MODULES["Elements/AccentPicker"] = function(...)
-- NexUI | Elements/AccentPicker | AddAccentPicker.
local NX = ...

local Elements, Library, fire = NX.Elements, NX.Library, NX.fire

-- Swatch yang langsung mengganti Accent seluruh UI.
function Elements:AddAccentPicker(o)
	o = o or {}
	local W = self.Window
	local colors = {}
	for _, a in ipairs(o.Colors or Library.AccentPresets) do
		table.insert(colors, (typeof(a) == "table") and a.Color or a)
	end
	local picker = self:AddColorSwatches({
		Name = o.Name or "Accent",
		Colors = colors,
		Default = W.Theme.Accent,
		Callback = function(color, i)
			W:SetAccent(color)
			fire(o.Callback, color, i)
		end,
	})
	W:OnThemeChanged(function()
		picker:SetColor(W.Theme.Accent, true)
	end)
	return picker
end
end

----------------------------------------------------------------------
-- src/Elements/ThemeControls.lua
----------------------------------------------------------------------
MODULES["Elements/ThemeControls"] = function(...)
-- NexUI | Elements/ThemeControls | AddThemeControls.
local NX = ...

local Elements, Library = NX.Elements, NX.Library

-- Paket siap pakai untuk tab Theme: Accent + Mode (+ Style kalau ShowStyle = true).
function Elements:AddThemeControls(o)
	o = o or {}
	local W = self.Window
	local out = {}
	out.Accent = self:AddAccentPicker({ Name = o.AccentName or "Accent", Colors = o.Colors })
	out.Mode = self:AddDropdown({
		Name = o.ModeName or "Mode",
		Options = { "Dark", "Light" },
		Default = W._mode,
		Callback = function(v)
			W:SetMode(v)
		end,
	})
	if o.ShowStyle then
		local names = {}
		for name in pairs(Library.Presets) do
			table.insert(names, name)
		end
		table.sort(names)
		out.Style = self:AddDropdown({
			Name = o.StyleName or "Style",
			Options = names,
			Default = W._style,
			Callback = function(v)
				W:SetStyle(v)
			end,
		})
	end
	W:OnThemeChanged(function()
		out.Mode:Set(W._mode, true)
		if out.Style then
			out.Style:Set(W._style, true)
		end
	end)
	return out
end
end

----------------------------------------------------------------------
-- src/Core/Pointer.lua
----------------------------------------------------------------------
MODULES["Core/Pointer"] = function(...)
-- NexUI | Core/Pointer | Posisi pointer dan konversi warna hex.
local NX = ...

local GuiService = NX.GuiService

-- Posisi pointer dalam koordinat yang sama dengan AbsolutePosition.
-- InputObject.Position tidak memasukkan GuiInset, jadi ditambahkan di sini.
-- Kalau kursor ColorPicker meleset vertikal di perangkat tertentu, ubah baris ini.
local function pointerPos(input)
	return Vector2.new(input.Position.X, input.Position.Y) + GuiService:GetGuiInset()
end

local function toHex(c)
	return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local function parseHex(text)
	text = (string.gsub(text or "", "^%s*#?", ""))
	text = (string.gsub(text, "%s+$", ""))
	if #text == 3 then
		text = (string.gsub(text, ".", "%0%0"))
	end
	if not string.match(text, "^%x%x%x%x%x%x$") then
		return nil
	end
	return Color3.fromRGB(
		tonumber(string.sub(text, 1, 2), 16),
		tonumber(string.sub(text, 3, 4), 16),
		tonumber(string.sub(text, 5, 6), 16)
	)
end

NX.parseHex = parseHex
NX.pointerPos = pointerPos
NX.toHex = toHex
end

----------------------------------------------------------------------
-- src/Elements/Divider.lua
----------------------------------------------------------------------
MODULES["Elements/Divider"] = function(...)
-- NexUI | Elements/Divider | AddDivider.
local NX = ...

local Elements, bind, create, label = NX.Elements, NX.bind, NX.create, NX.label

-- Garis pemisah, opsional dengan teks di kiri.
function Elements:AddDivider(text)
	local W = self.Window
	self._order = (self._order or 0) + 1
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, text and 18 or 10),
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	})
	local line = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = row,
	})
	bind(W, line, "BackgroundColor3", "Stroke")
	if text then
		local lbl = label(W, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = text,
			TextSize = 12,
			Parent = row,
		}, "Bold", "SubText")
		-- label() membuat background transparan; di sini dipakai untuk menutup garis
		lbl.BackgroundTransparency = 0
		bind(W, lbl, "BackgroundColor3", "Background")
		create("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
			Parent = lbl,
		})
	end
end
end

----------------------------------------------------------------------
-- src/Elements/Keybind.lua
----------------------------------------------------------------------
MODULES["Elements/Keybind"] = function(...)
-- NexUI | Elements/Keybind | AddKeybind.
local NX = ...

local Elements, R, UserInputService, bind = NX.Elements, NX.R, NX.UserInputService, NX.bind
local corner, create, fire, fontFace = NX.corner, NX.create, NX.fire, NX.fontFace
local newRow, rowLabel, stroke, tween = NX.newRow, NX.rowLabel, NX.stroke, NX.tween

-- Pengikat tombol keyboard.
-- Klik tombol -> tekan key baru. Escape = batal, Backspace = kosongkan.
-- Callback(key) dipanggil saat bind berubah, Pressed(key) saat key ditekan.
function Elements:AddKeybind(o)
	o = o or {}
	local W = self.Window
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Keybind", 112)

	local key
	local listening = false

	local btn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(92, W.Metrics.Row - 14),
		AutoButtonColor = false,
		FontFace = fontFace(W, "Bold"),
		TextSize = W.Metrics.Text - 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, btn, "BackgroundColor3", "Background")
	bind(W, btn, "TextColor3", function(t)
		return listening and t.Accent or t.SubText
	end)

	local function repaint()
		btn.Text = listening and "..." or (key and key.Name or "None")
		tween(btn, { TextColor3 = listening and W.Theme.Accent or W.Theme.SubText }, 0.1)
	end

	local obj = {}
	function obj:Set(k, silent)
		if type(k) == "string" then
			local ok, e = pcall(function()
				return Enum.KeyCode[k]
			end)
			k = ok and e or nil
		end
		key = k
		repaint()
		if not silent then
			fire(o.Callback, key)
		end
	end
	function obj:Get()
		return key
	end

	btn.MouseButton1Click:Connect(function()
		listening = not listening
		repaint()
	end)

	table.insert(W._conns, UserInputService.InputBegan:Connect(function(input, processed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				if input.KeyCode == Enum.KeyCode.Escape then
					repaint()
				elseif input.KeyCode == Enum.KeyCode.Backspace then
					obj:Set(nil)
				else
					obj:Set(input.KeyCode)
				end
			end
			return
		end
		if not processed and key and input.KeyCode == key then
			fire(o.Pressed, key)
		end
	end))

	if o.Default then
		obj:Set(o.Default, true)
	else
		repaint()
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/MultiDropdown.lua
----------------------------------------------------------------------
MODULES["Elements/MultiDropdown"] = function(...)
-- NexUI | Elements/MultiDropdown | AddMultiDropdown.
local NX = ...

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, label = NX.create, NX.fire, NX.fontFace, NX.label
local makeIcon, newRow, rowLabel, stroke = NX.makeIcon, NX.newRow, NX.rowLabel, NX.stroke
local tween = NX.tween

-- Dropdown dengan banyak pilihan. Callback(list) menerima array opsi terpilih
-- (urutannya mengikuti Options). Default = { "A", "B" }.
function Elements:AddMultiDropdown(o)
	o = o or {}
	local W = self.Window
	local HEAD, ITEM, MAXVISIBLE = W.Metrics.Row, W.Metrics.Item, 5
	local row = newRow(self, HEAD)
	row.ClipsDescendants = true
	rowLabel(self, row, o.Name or "Multi Dropdown", 176)

	local current = label(W, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -38, 0, 0),
		Size = UDim2.new(0, 126, 0, HEAD),
		Text = "",
		TextSize = W.Metrics.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	}, "Bold", "SubText")
	local arrow = makeIcon(W, row, "chevron-down", 16, "SubText")
	if arrow then
		arrow.AnchorPoint = Vector2.new(0.5, 0.5)
		arrow.Position = UDim2.new(1, -20, 0, HEAD / 2)
	end
	local head = create("TextButton", {
		Size = UDim2.new(1, 0, 0, HEAD),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, HEAD),
		Size = UDim2.new(1, 0, 1, -HEAD),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = row,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 2),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	bind(W, list, "ScrollBarImageColor3", "Stroke")

	local options = o.Options or {}
	local selected = {} -- [opsi] = true
	local open = false
	local items = {} -- [opsi] = { btn, box, check }
	local obj = {}

	local function summary()
		local picked = {}
		for _, opt in ipairs(options) do
			if selected[opt] then
				table.insert(picked, tostring(opt))
			end
		end
		if #picked == 0 then
			return o.Placeholder or "Pilih..."
		elseif #picked <= 2 then
			return table.concat(picked, ", ")
		end
		return #picked .. " dipilih"
	end

	local function openHeight()
		return HEAD + math.min(#options, MAXVISIBLE) * (ITEM + 2) + 6
	end

	local function setOpen(v)
		open = v
		tween(row, { Size = UDim2.new(1, 0, 0, open and openHeight() or HEAD) }, 0.18)
		if arrow then
			tween(arrow, { Rotation = open and 180 or 0 }, 0.18)
		end
	end

	local function paint()
		current.Text = summary()
		for opt, it in pairs(items) do
			local on = selected[opt] == true
			tween(it.box, { BackgroundColor3 = on and W.Theme.Accent or W.Theme.Element }, 0.12)
			if it.check then
				it.check.Visible = on
			end
		end
	end

	function obj:Get()
		local out = {}
		for _, opt in ipairs(options) do
			if selected[opt] then
				table.insert(out, opt)
			end
		end
		return out
	end
	-- values boleh array { "A", "B" } atau map { A = true, B = false }
	function obj:Set(values, silent)
		selected = {}
		for k, val in pairs(values or {}) do
			if type(k) == "number" then
				selected[val] = true
			elseif val then
				selected[k] = true
			end
		end
		paint()
		if not silent then
			fire(o.Callback, obj:Get())
		end
	end
	function obj:Refresh(newOptions)
		options = newOptions or {}
		for _, it in pairs(items) do
			it.btn:Destroy()
		end
		items = {}
		local valid = {}
		for _, opt in ipairs(options) do
			valid[opt] = true
		end
		for opt in pairs(selected) do
			if not valid[opt] then
				selected[opt] = nil
			end
		end
		for i, opt in ipairs(options) do
			local b = create("TextButton", {
				Size = UDim2.new(1, -12, 0, ITEM),
				LayoutOrder = i,
				AutoButtonColor = false,
				FontFace = fontFace(W, "Medium"),
				Text = tostring(opt),
				TextSize = W.Metrics.Text - 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = list,
			}, {
				corner(R.Item - 2),
				create("UIPadding", { PaddingLeft = UDim.new(0, 10) }),
			})
			bind(W, b, "BackgroundColor3", "Background")
			bind(W, b, "TextColor3", "Text")
			local box = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				Parent = b,
			}, { corner(5), stroke(W, "Stroke") })
			bind(W, box, "BackgroundColor3", function(t)
				return selected[opt] and t.Accent or t.Element
			end)
			local check = makeIcon(W, box, "check", 12, function()
				return Color3.new(1, 1, 1)
			end)
			if check then
				check.AnchorPoint = Vector2.new(0.5, 0.5)
				check.Position = UDim2.fromScale(0.5, 0.5)
				check.Visible = false
			end
			b.MouseButton1Click:Connect(function()
				selected[opt] = (not selected[opt]) or nil
				paint()
				fire(o.Callback, obj:Get())
			end)
			items[opt] = { btn = b, box = box, check = check }
		end
		paint()
		if open then
			setOpen(true)
		end
	end

	head.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)
	obj:Refresh(options)
	if o.Default then
		obj:Set(o.Default, true)
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/ColorPicker.lua
----------------------------------------------------------------------
MODULES["Elements/ColorPicker"] = function(...)
-- NexUI | Elements/ColorPicker | AddColorPicker.
local NX = ...

local Elements, R, UserInputService, bind = NX.Elements, NX.R, NX.UserInputService, NX.bind
local circle, corner, create, fire = NX.circle, NX.corner, NX.create, NX.fire
local fontFace, isMove, isPointer, makeIcon = NX.fontFace, NX.isMove, NX.isPointer, NX.makeIcon
local newRow, parseHex, pointerPos, rowLabel = NX.newRow, NX.parseHex, NX.pointerPos, NX.rowLabel
local stroke, toHex, tween = NX.stroke, NX.toHex, NX.tween

-- Color picker penuh: kotak saturation/value, bar hue, dan input hex.
-- Klik baris untuk buka/tutup. Callback(color) dipanggil live saat digeser.
function Elements:AddColorPicker(o)
	o = o or {}
	local W = self.Window
	local HEAD = W.Metrics.Row
	local PAD, SV_H, HUE_H, HEX_H, GAP = 12, 96, 14, 28, 10
	local FULL = HEAD + PAD + SV_H + GAP + HUE_H + GAP + HEX_H + PAD

	local row = newRow(self, HEAD)
	row.ClipsDescendants = true
	rowLabel(self, row, o.Name or "Color", 90)

	local color = (typeof(o.Default) == "Color3") and o.Default or W.Theme.Accent
	local h, s, v = color:ToHSV()

	local preview = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -38, 0, HEAD / 2),
		Size = UDim2.fromOffset(32, 20),
		BackgroundColor3 = color,
		Parent = row,
	}, { corner(6), stroke(W, "Stroke") })
	local arrow = makeIcon(W, row, "chevron-down", 16, "SubText")
	if arrow then
		arrow.AnchorPoint = Vector2.new(0.5, 0.5)
		arrow.Position = UDim2.new(1, -20, 0, HEAD / 2)
	end
	local head = create("TextButton", {
		Size = UDim2.new(1, 0, 0, HEAD),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})

	local body = create("Frame", {
		Position = UDim2.fromOffset(0, HEAD),
		Size = UDim2.new(1, 0, 0, FULL - HEAD),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = row,
	})

	-- Kotak saturation (kiri -> kanan) x value (atas -> bawah)
	local sv = create("Frame", {
		Position = UDim2.fromOffset(PAD, PAD),
		Size = UDim2.new(1, -PAD * 2, 0, SV_H),
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		BorderSizePixel = 0,
		Parent = body,
	}, { corner(8) })
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = sv,
	}, {
		corner(8),
		create("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
	})
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Parent = sv,
	}, {
		corner(8),
		create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
	})
	local svCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = sv,
	}, {
		circle(),
		create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
	})

	-- Bar hue
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
	end
	local hue = create("Frame", {
		Position = UDim2.fromOffset(PAD, PAD + SV_H + GAP),
		Size = UDim2.new(1, -PAD * 2, 0, HUE_H),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = body,
	}, {
		circle(),
		create("UIGradient", { Color = ColorSequence.new(keys) }),
	})
	local hueCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(HUE_H + 6, HUE_H + 6),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = hue,
	}, {
		circle(),
		create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
	})

	-- Input hex
	local hex = create("TextBox", {
		Position = UDim2.fromOffset(PAD, PAD + SV_H + GAP + HUE_H + GAP),
		Size = UDim2.new(1, -PAD * 2, 0, HEX_H),
		FontFace = fontFace(W, "Regular"),
		Text = toHex(color),
		PlaceholderText = "#RRGGBB",
		TextSize = W.Metrics.Text - 1,
		ClearTextOnFocus = false,
		Parent = body,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, hex, "BackgroundColor3", "Background")
	bind(W, hex, "TextColor3", "Text")
	bind(W, hex, "PlaceholderColor3", "SubText")

	local function refresh(silent)
		color = Color3.fromHSV(h, s, v)
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.fromScale(s, 1 - v)
		hueCursor.Position = UDim2.fromScale(h, 0.5)
		preview.BackgroundColor3 = color
		if not hex:IsFocused() then
			hex.Text = toHex(color)
		end
		if not silent then
			fire(o.Callback, color)
		end
	end

	-- Drag (sv atau hue)
	local drag, scroller
	local function update(input)
		local p = pointerPos(input)
		if drag == "sv" then
			s = math.clamp((p.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
			v = 1 - math.clamp((p.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
		elseif drag == "hue" then
			h = math.clamp((p.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 1)
		end
		refresh()
	end
	local function begin(mode, input)
		W._uiDrag = true
		drag = mode
		-- cegah halaman ikut scroll saat digeser (penting di HP)
		scroller = row:FindFirstAncestorWhichIsA("ScrollingFrame")
		if scroller then
			scroller.ScrollingEnabled = false
		end
		update(input)
	end
	local function stop()
		W._uiDrag = false
		drag = nil
		if scroller then
			scroller.ScrollingEnabled = true
			scroller = nil
		end
	end
	sv.InputBegan:Connect(function(input)
		if isPointer(input) then
			begin("sv", input)
		end
	end)
	hue.InputBegan:Connect(function(input)
		if isPointer(input) then
			begin("hue", input)
		end
	end)
	table.insert(W._conns, UserInputService.InputChanged:Connect(function(input)
		if drag and isMove(input) then
			update(input)
		end
	end))
	table.insert(W._conns, UserInputService.InputEnded:Connect(function(input)
		if drag and isPointer(input) then
			stop()
		end
	end))

	hex.FocusLost:Connect(function()
		local c = parseHex(hex.Text)
		if c then
			h, s, v = c:ToHSV()
			refresh()
		end
		hex.Text = toHex(color)
	end)

	-- Buka / tutup
	local open = false
	local function setOpen(val)
		open = val
		if val then
			body.Visible = true
		end
		tween(row, { Size = UDim2.new(1, 0, 0, val and FULL or HEAD) }, 0.18)
		if arrow then
			tween(arrow, { Rotation = val and 180 or 0 }, 0.18)
		end
		if not val then
			task.delay(0.2, function()
				if not open then
					body.Visible = false
				end
			end)
		end
	end
	head.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)

	local obj = {}
	function obj:Set(c, silent)
		if typeof(c) ~= "Color3" then
			return
		end
		h, s, v = c:ToHSV()
		refresh(silent)
	end
	function obj:Get()
		return color
	end
	function obj:SetOpen(val)
		setOpen(val and true or false)
	end

	refresh(true)
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Stepper.lua
----------------------------------------------------------------------
MODULES["Elements/Stepper"] = function(...)
-- NexUI | Elements/Stepper | AddStepper.
local NX = ...

local pressable = NX.pressable

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, isPointer = NX.create, NX.fire, NX.fontFace, NX.isPointer
local label, newRow, rowLabel, stroke = NX.label, NX.newRow, NX.rowLabel, NX.stroke

-- Angka dengan tombol - / +. Tahan tombol untuk mengulang otomatis.
function Elements:AddStepper(o)
	o = o or {}
	local W = self.Window
	local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
	local S = W.Metrics.Touch and 30 or 26
	local VALUE_W = 56
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Stepper", S * 2 + VALUE_W + 20)

	local holder = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(S * 2 + VALUE_W, S),
		BackgroundTransparency = 1,
		Parent = row,
	})
	local function stepButton(text, anchorX)
		local b = create("TextButton", {
			AnchorPoint = Vector2.new(anchorX, 0),
			Position = UDim2.fromScale(anchorX, 0),
			Size = UDim2.fromOffset(S, S),
			AutoButtonColor = false,
			FontFace = fontFace(W, "Bold"),
			Text = text,
			TextSize = W.Metrics.Text + 3,
			Parent = holder,
		}, { corner(R.Row - 3), stroke(W, "Stroke") })
		bind(W, b, "BackgroundColor3", "Background")
		bind(W, b, "TextColor3", "Text")
		pressable(b, b, 0.86)
		return b
	end
	local minus = stepButton("-", 0)
	local plus = stepButton("+", 1)
	local valueLabel = label(W, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(VALUE_W, S),
		Text = "",
		TextSize = W.Metrics.Text,
		Parent = holder,
	}, "Bold", "Text")

	local value = min
	local obj = {}
	function obj:Set(val, silent)
		val = math.clamp(math.floor((val - min) / inc + 0.5) * inc + min, min, max)
		local changed = (val ~= value)
		value = val
		valueLabel.Text = tostring(math.floor(val * 1000 + 0.5) / 1000) .. (o.Suffix or "")
		if changed and not silent then
			fire(o.Callback, val)
		end
	end
	function obj:Get()
		return value
	end

	local function holdable(btn, dir)
		local token = 0
		btn.InputBegan:Connect(function(input)
			if not isPointer(input) then
				return
			end
			token = token + 1
			local my = token
			obj:Set(value + dir * inc)
			task.spawn(function()
				task.wait(0.4)
				while token == my and btn.Parent do
					obj:Set(value + dir * inc)
					task.wait(0.07)
				end
			end)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and token == my then
					token = token + 1
				end
			end)
		end)
		btn.MouseLeave:Connect(function()
			token = token + 1
		end)
	end
	holdable(minus, -1)
	holdable(plus, 1)

	obj:Set(o.Default or min, true)
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Progress.lua
----------------------------------------------------------------------
MODULES["Elements/Progress"] = function(...)
-- NexUI | Elements/Progress | AddProgress.
local NX = ...

local Elements, bind, circle, create = NX.Elements, NX.bind, NX.circle, NX.create
local label, newRow, tween = NX.label, NX.newRow, NX.tween

-- Progress bar hanya-tampil. Set(v) menganimasikan isi bar.
-- Tanpa Suffix teks kanan menampilkan persen; dengan Suffix menampilkan nilai.
function Elements:AddProgress(o)
	o = o or {}
	local W = self.Window
	local min, max = o.Min or 0, o.Max or 100
	local row = newRow(self, W.Metrics.Row + 14)
	label(W, {
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(0.6, -14, 0, 20),
		Text = o.Name or "Progress",
		TextSize = W.Metrics.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	}, "Medium", "Text")
	local valueLabel = label(W, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 6),
		Size = UDim2.new(0.4, -14, 0, 20),
		Text = "",
		TextSize = W.Metrics.Text - 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	}, "Regular", "SubText")
	local bar = create("Frame", {
		Position = UDim2.new(0, 14, 1, -20),
		Size = UDim2.new(1, -28, 0, 8),
		Parent = row,
	}, { circle() })
	bind(W, bar, "BackgroundColor3", "Stroke")
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Parent = bar,
	}, { circle() })
	bind(W, fill, "BackgroundColor3", "Accent")

	local value = min
	local obj = {}
	function obj:Set(val)
		value = math.clamp(val, min, max)
		local frac = (max == min) and 0 or (value - min) / (max - min)
		tween(fill, { Size = UDim2.fromScale(frac, 1) }, 0.2)
		if o.Suffix then
			valueLabel.Text = tostring(math.floor(value * 100 + 0.5) / 100) .. o.Suffix
		else
			valueLabel.Text = math.floor(frac * 100 + 0.5) .. "%"
		end
	end
	function obj:Get()
		return value
	end
	obj:Set(o.Default or min)
	return obj
end
end

----------------------------------------------------------------------
-- src/Core/Filesystem.lua
----------------------------------------------------------------------
MODULES["Core/Filesystem"] = function(...)
-- NexUI | Core/Filesystem | Cek dukungan writefile/readfile dan pembuat folder.
local NX = ...

local function fsOk()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function ensureFolder(path)
	if type(isfolder) == "function" and type(makefolder) == "function" then
		pcall(function()
			if not isfolder(path) then
				makefolder(path)
			end
		end)
	end
end

NX.ensureFolder = ensureFolder
NX.fsOk = fsOk
end

----------------------------------------------------------------------
-- src/Core/Registry.lua
----------------------------------------------------------------------
MODULES["Core/Registry"] = function(...)
-- NexUI | Core/Registry | Pendaftaran owner (Window/Dock) dan Library:Unload.
local NX = ...

local Library = NX.Library

-- Nama owner (Window/Dock) harus unik: eksekusi ulang script mengganti UI lama.
local function claim(name, owner)
	local old = Library._owners[name]
	if old and old ~= owner then
		pcall(function()
			old:Destroy()
		end)
	end
	Library._owners[name] = owner
end

function Library:Unload()
	for name, owner in pairs(Library._owners) do
		pcall(function()
			owner:Destroy()
		end)
		Library._owners[name] = nil
	end
	Library._flagObjs = {}
	Library.Flags = {}
end

NX.claim = claim
end

----------------------------------------------------------------------
-- src/Core/Images.lua
----------------------------------------------------------------------
MODULES["Core/Images"] = function(...)
-- NexUI | Core/Images | Library:ResolveImage, gambar dari URL (executor).
local NX = ...

local Library, ensureFolder, fsOk = NX.Library, NX.ensureFolder, NX.fsOk

function Library:ResolveImage(src)
	if type(src) == "number" then
		return "rbxassetid://" .. src
	end
	if type(src) ~= "string" then
		return ""
	end
	if not string.find(src, "^https?://") then
		return src
	end
	local req = request or http_request or (type(syn) == "table" and syn.request) or nil
	if type(req) ~= "function" or not fsOk() or type(getcustomasset) ~= "function" then
		return ""
	end
	local dir = Library.ConfigFolder .. "/cache"
	ensureFolder(Library.ConfigFolder)
	ensureFolder(dir)
	local key = string.gsub(string.sub(src, -28), "[^%w]", "_")
	local file = dir .. "/" .. #src .. "_" .. key .. ".png"
	if not isfile(file) then
		local ok, res = pcall(req, { Url = src, Method = "GET" })
		if not ok or type(res) ~= "table" or not res.Body then
			return ""
		end
		pcall(writefile, file, res.Body)
	end
	local ok, asset = pcall(getcustomasset, file)
	return ok and asset or ""
end
end

----------------------------------------------------------------------
-- src/Elements/Space.lua
----------------------------------------------------------------------
MODULES["Elements/Space"] = function(...)
-- NexUI | Elements/Space | AddSpace.
local NX = ...

local Elements, create = NX.Elements, NX.create

function Elements:AddSpace(h)
	self._order = (self._order or 0) + 1
	create("Frame", {
		Size = UDim2.new(1, 0, 0, h or 12),
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	})
end
end

----------------------------------------------------------------------
-- src/Elements/Code.lua
----------------------------------------------------------------------
MODULES["Elements/Code"] = function(...)
-- NexUI | Elements/Code | AddCode (blok kode dengan syntax highlight).
local NX = ...

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, label = NX.create, NX.fire, NX.fontFace, NX.label
local padding, stroke = NX.padding, NX.stroke

-- Syntax highlight Lua sederhana (RichText)
local LUA_KW = {}
for w in string.gmatch(
	"and break do else elseif end false for function if in local nil not or repeat return then true until while continue",
	"%a+"
) do
	LUA_KW[w] = true
end

local function esc(s)
	s = string.gsub(s, "&", "&amp;")
	s = string.gsub(s, "<", "&lt;")
	s = string.gsub(s, ">", "&gt;")
	return s
end

local function hexOf(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function highlight(code, theme)
	local cKw, cStr, cCom, cNum = hexOf(theme.Accent), "#22C55E", hexOf(theme.SubText), "#F59E0B"
	local out, i, n = {}, 1, #code
	local function put(txt, col)
		txt = esc(txt)
		if col then
			out[#out + 1] = '<font color="' .. col .. '">' .. txt .. "</font>"
		else
			out[#out + 1] = txt
		end
	end
	while i <= n do
		local c = string.sub(code, i, i)
		if string.sub(code, i, i + 1) == "--" then
			local e = string.find(code, "\n", i, true) or (n + 1)
			put(string.sub(code, i, e - 1), cCom)
			i = e
		elseif c == '"' or c == "'" then
			local j = i + 1
			while j <= n do
				local d = string.sub(code, j, j)
				if d == "\\" then
					j = j + 2
				elseif d == c then
					break
				else
					j = j + 1
				end
			end
			put(string.sub(code, i, j), cStr)
			i = j + 1
		elseif string.find(c, "[%a_]") then
			local w = string.match(code, "^[%w_]+", i)
			put(w, LUA_KW[w] and cKw or nil)
			i = i + #w
		elseif string.find(c, "%d") then
			local w = string.match(code, "^[%d%.]+", i)
			put(w, cNum)
			i = i + #w
		else
			put(c)
			i = i + 1
		end
	end
	return table.concat(out)
end

function Elements:AddCode(o)
	o = o or {}
	local W = self.Window
	local code = o.Code or ""
	self._order = (self._order or 0) + 1
	local box = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._order,
		ClipsDescendants = true,
		Parent = self.Container,
	}, {
		corner(R.Row),
		stroke(W, "Stroke"),
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	bind(W, box, "BackgroundColor3", "Background")

	local head = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		LayoutOrder = 1,
		BorderSizePixel = 0,
		Parent = box,
	})
	bind(W, head, "BackgroundColor3", "Surface")
	label(W, {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -90, 1, 0),
		Text = o.Title or "code",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = head,
	}, "Bold", "SubText")
	local copy = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(60, 22),
		AutoButtonColor = false,
		Text = "Copy",
		FontFace = fontFace(W, "Bold"),
		TextSize = 11,
		Parent = head,
	}, { corner(6) })
	bind(W, copy, "BackgroundColor3", "Element")
	bind(W, copy, "TextColor3", "Text")

	local scroll = create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, o.Height or 140),
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		CanvasSize = UDim2.new(),
		Parent = box,
	}, { padding(10) })
	bind(W, scroll, "ScrollBarImageColor3", "Stroke")
	local text = create("TextLabel", {
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		FontFace = Font.fromEnum(Enum.Font.Code),
		TextSize = 12,
		RichText = true,
		TextWrapped = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "",
		Parent = scroll,
	})
	bind(W, text, "TextColor3", "Text")

	local function render()
		text.Text = highlight(code, W.Theme)
	end
	render()
	W:OnThemeChanged(render)

	copy.MouseButton1Click:Connect(function()
		local fn = setclipboard or toclipboard
		local ok = type(fn) == "function" and pcall(fn, code)
		copy.Text = ok and "Copied!" or "Gagal"
		task.delay(1.2, function()
			if copy.Parent then
				copy.Text = "Copy"
			end
		end)
		fire(o.OnCopy, code)
	end)

	local obj = {}
	function obj:SetCode(c)
		code = c or ""
		render()
	end
	function obj:Get()
		return code
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Image.lua
----------------------------------------------------------------------
MODULES["Elements/Image"] = function(...)
-- NexUI | Elements/Image | AddImage.
local NX = ...

local Elements, Library, R, TweenService = NX.Elements, NX.Library, NX.R, NX.TweenService
local bind, corner, create, label = NX.bind, NX.corner, NX.create, NX.label
local stroke, tween = NX.stroke, NX.tween

function Elements:AddImage(o)
	o = o or {}
	local W = self.Window
	self._order = (self._order or 0) + 1
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, o.Height or 110),
		LayoutOrder = self._order,
		ClipsDescendants = true,
		Parent = self.Container,
	}, { corner(R.Row), stroke(W, "Stroke") })
	bind(W, frame, "BackgroundColor3", "Element")

	local img = create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ScaleType = o.ScaleType or Enum.ScaleType.Crop,
		Parent = frame,
	})
	local grad = create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.88),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Offset = Vector2.new(-1, 0),
	})
	local shimmer = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = frame,
	}, { grad })
	local shine = TweenService:Create(
		grad,
		TweenInfo.new(1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
		{ Offset = Vector2.new(1, 0) }
	)

	if o.Caption then
		label(W, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 10, 1, -8),
			Size = UDim2.new(1, -20, 0, 18),
			Text = o.Caption,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.new(1, 1, 1),
			TextStrokeTransparency = 0.6,
			ZIndex = 3,
			Parent = frame,
		}, "Bold", function()
			return Color3.new(1, 1, 1)
		end)
	end

	local obj = {}
	function obj:Set(src)
		img.Image = Library:ResolveImage(src)
		img.ImageTransparency = 1
		shimmer.Visible = true
		shine:Play()
		task.spawn(function()
			local t0 = os.clock()
			while img.Parent and not img.IsLoaded and os.clock() - t0 < 6 do
				task.wait(0.1)
			end
			if not img.Parent then
				return
			end
			shine:Cancel()
			shimmer.Visible = false
			tween(img, { ImageTransparency = 0 }, 0.4)
		end)
	end
	if o.Image or o.Src then
		obj:Set(o.Image or o.Src)
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Tag.lua
----------------------------------------------------------------------
MODULES["Elements/Tag"] = function(...)
-- NexUI | Elements/Tag | AddTag.
local NX = ...

local Elements, bind, circle, create = NX.Elements, NX.bind, NX.circle, NX.create
local fire, fontFace, label, tween = NX.fire, NX.fontFace, NX.label, NX.tween

-- Pill kecil. Items = { "New", { Text = "Beta", Color = Color3 | "Accent" } }
function Elements:AddTag(o)
	o = o or {}
	local W = self.Window
	self._order = (self._order or 0) + 1
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Wraps = true,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local n = 0
	local obj = {}
	function obj:Add(text, color)
		n = n + 1
		local function pick(t)
			if typeof(color) == "Color3" then
				return color
			end
			return t[color or "Accent"] or t.Accent
		end
		local scale = create("UIScale", { Scale = 0.6 })
		local pill = create("Frame", {
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0.82,
			LayoutOrder = n,
			Parent = holder,
		}, {
			circle(),
			scale,
			create("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, o.Closable and 6 or 10),
			}),
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		bind(W, pill, "BackgroundColor3", pick)
		local st = create("UIStroke", { Transparency = 0.6, Thickness = 1, Parent = pill })
		bind(W, st, "Color", pick)
		local lbl = label(W, {
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = text,
			TextSize = 12,
			LayoutOrder = 1,
			Parent = pill,
		}, "Bold", pick)
		if o.Closable then
			local x = create("TextButton", {
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				Text = "×",
				FontFace = fontFace(W, "Bold"),
				TextSize = 14,
				LayoutOrder = 2,
				Parent = pill,
			})
			bind(W, x, "TextColor3", pick)
			x.MouseButton1Click:Connect(function()
				tween(scale, { Scale = 0 }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
				pill:Destroy()
				fire(o.OnClose, text)
			end)
		end
		tween(scale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
		return lbl
	end
	function obj:Clear()
		for _, c in ipairs(holder:GetChildren()) do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
	end
	for _, it in ipairs(o.Items or {}) do
		if type(it) == "string" then
			obj:Add(it)
		else
			obj:Add(it.Text or it.Name or "", it.Color)
		end
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/Popup.lua
----------------------------------------------------------------------
MODULES["Elements/Popup"] = function(...)
-- NexUI | Elements/Popup | AddPopup.
local NX = ...

local Elements, R, availableSize, bind = NX.Elements, NX.R, NX.availableSize, NX.bind
local corner, create, fire, fontFace = NX.corner, NX.create, NX.fire, NX.fontFace
local guiOrigin, newRow, padding, rowLabel = NX.guiOrigin, NX.newRow, NX.padding, NX.rowLabel
local stroke, tween = NX.stroke, NX.tween

-- Menu aksi yang menempel di tombolnya. Items = { "A", "B" }
function Elements:AddPopup(o)
	o = o or {}
	local W = self.Window
	local items = o.Items or {}
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Menu", 124)
	local btn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(108, W.Metrics.Row - 14),
		AutoButtonColor = false,
		Text = o.Label or "Pilih...",
		FontFace = fontFace(W, "Bold"),
		TextSize = W.Metrics.Text - 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, btn, "BackgroundColor3", "Background")
	bind(W, btn, "TextColor3", "SubText")

	local current
	local function close()
		if not current then
			return
		end
		local m = current
		current = nil
		tween(m.group, { GroupTransparency = 1 }, 0.12)
		tween(m.scale, { Scale = 0.94 }, 0.12)
		task.delay(0.14, function()
			m.catcher:Destroy()
		end)
	end

	local obj = {}
	function obj:Close()
		close()
	end
	function obj:SetItems(list)
		items = list or {}
	end

	btn.MouseButton1Click:Connect(function()
		if current then
			close()
			return
		end
		local gui = W._gui
		local ih = W.Metrics.Item - 4
		local width = math.max(132, btn.AbsoluteSize.X)
		local mh = #items * (ih + 2) + 10
		local a = availableSize(gui)
		local origin = guiOrigin(gui)
		local bp = btn.AbsolutePosition - origin
		local x = math.clamp(bp.X + btn.AbsoluteSize.X - width, 8, math.max(8, a.X - width - 8))
		local y = bp.Y + btn.AbsoluteSize.Y + 6
		if y + mh > a.Y - 8 then
			y = bp.Y - mh - 6
		end

		local catcher = create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 60,
			Parent = gui,
		})
		local scale = create("UIScale", { Scale = 0.92 })
		local group = create("CanvasGroup", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(width, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			GroupTransparency = 1,
			ZIndex = 61,
			Active = true,
			Parent = catcher,
		}, {
			corner(R.Row + 2),
			stroke(W, "Stroke"),
			padding(4),
			scale,
			create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
		})
		bind(W, group, "BackgroundColor3", "Surface")
		current = { catcher = catcher, group = group, scale = scale }

		for i, it in ipairs(items) do
			local b = create("TextButton", {
				Size = UDim2.new(1, 0, 0, ih),
				LayoutOrder = i,
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Text = tostring(it),
				FontFace = fontFace(W, "Medium"),
				TextSize = W.Metrics.Text - 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = group,
			}, { corner(R.Item - 3), create("UIPadding", { PaddingLeft = UDim.new(0, 10) }) })
			bind(W, b, "TextColor3", "Text")
			b.MouseEnter:Connect(function()
				b.BackgroundColor3 = W.Theme.Element
				tween(b, { BackgroundTransparency = 0 }, 0.1)
			end)
			b.MouseLeave:Connect(function()
				tween(b, { BackgroundTransparency = 1 }, 0.1)
			end)
			b.MouseButton1Click:Connect(function()
				if o.ShowSelected then
					btn.Text = tostring(it)
				end
				close()
				fire(o.Callback, it)
			end)
		end
		catcher.MouseButton1Click:Connect(close)
		tween(group, { GroupTransparency = 0 }, 0.18)
		tween(scale, { Scale = 1 }, 0.28, Enum.EasingStyle.Back)
	end)
	return obj
end
end

----------------------------------------------------------------------
-- src/Elements/TabSection.lua
----------------------------------------------------------------------
MODULES["Elements/TabSection"] = function(...)
-- NexUI | Elements/TabSection | AddTabSection (sub-tab dalam satu halaman).
local NX = ...

local Elements, R, bind = NX.Elements, NX.R, NX.bind
local corner, create, fire, fontFace = NX.corner, NX.create, NX.fire, NX.fontFace
local padding, stroke, tween = NX.padding, NX.stroke, NX.tween

-- Sub-tab di dalam satu halaman.
--   local ts = tab:AddTabSection({ Tabs = { "Info", "Opsi" } })
--   ts.Tabs.Info:AddToggle{ ... }   ts:Select("Opsi")
function Elements:AddTabSection(o)
	o = o or {}
	local W = self.Window
	local names = o.Tabs or {}
	local n = math.max(#names, 1)
	self._order = (self._order or 0) + 1
	local wrap = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	}, { create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })

	local bar = create("Frame", {
		Size = UDim2.new(1, 0, 0, W.Metrics.Row - 4),
		LayoutOrder = 1,
		Parent = wrap,
	}, { corner(R.Row), stroke(W, "Stroke"), padding(3) })
	bind(W, bar, "BackgroundColor3", "Element")
	local ind = create("Frame", {
		Size = UDim2.new(1 / n, 0, 1, 0),
		ZIndex = 1,
		Parent = bar,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, ind, "BackgroundColor3", "Background")

	local obj = { Tabs = {} }
	local buttons, panes = {}, {}
	local selected

	function obj:Select(name)
		local idx
		for i, nm in ipairs(names) do
			if nm == name then
				idx = i
			end
		end
		if not idx or selected == name then
			return
		end
		selected = name
		tween(ind, { Position = UDim2.new((idx - 1) / n, 0, 0, 0) }, 0.32, Enum.EasingStyle.Quint)
		for i, nm in ipairs(names) do
			local active = (i == idx)
			tween(buttons[i], { TextColor3 = active and W.Theme.Text or W.Theme.SubText }, 0.2)
			local p = panes[i]
			if active then
				p.GroupTransparency = 1
				p.Visible = true
				tween(p, { GroupTransparency = 0 }, 0.3)
			else
				p.Visible = false
			end
		end
		fire(o.Callback, name)
	end
	function obj:Get()
		return selected
	end

	for i, nm in ipairs(names) do
		local b = create("TextButton", {
			Size = UDim2.new(1 / n, 0, 1, 0),
			Position = UDim2.new((i - 1) / n, 0, 0, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = nm,
			FontFace = fontFace(W, "Bold"),
			TextSize = W.Metrics.Text,
			ZIndex = 2,
			Parent = bar,
		})
		bind(W, b, "TextColor3", "SubText")
		b.MouseButton1Click:Connect(function()
			obj:Select(nm)
		end)
		buttons[i] = b

		local pane = create("CanvasGroup", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Visible = false,
			Parent = wrap,
		}, { create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
		panes[i] = pane
		obj.Tabs[nm] = setmetatable({ Window = W, Container = pane, _order = 0 }, { __index = Elements })
	end
	if names[1] then
		obj:Select(o.Default or names[1])
	end
	return obj
end
end

----------------------------------------------------------------------
-- src/Components/Dialog.lua
----------------------------------------------------------------------
MODULES["Components/Dialog"] = function(...)
-- NexUI | Components/Dialog | Dialog modal: Window:Dialog / Dock:Dialog / section:Dialog.
local NX = ...

local Elements, R, Themable, availableSize = NX.Elements, NX.R, NX.Themable, NX.availableSize
local bind, corner, create, fire = NX.bind, NX.corner, NX.create, NX.fire
local fontFace, label, padding, stroke = NX.fontFace, NX.label, NX.padding, NX.stroke
local tween = NX.tween

function Themable:Dialog(o)
	o = o or {}
	local gui = self._gui
	local owner = self
	local avail = availableSize(gui)
	local dim = create("TextButton", {
		Name = "NexDialog",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 80,
		Parent = gui,
	})
	local scale = create("UIScale", { Scale = 0.9 })
	local card = create("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.min(o.Width or 320, avail.X - 32), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		GroupTransparency = 1,
		Active = true,
		ZIndex = 81,
		Parent = dim,
	}, {
		corner(R.Panel),
		stroke(owner, "Stroke"),
		padding(16),
		scale,
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	bind(owner, card, "BackgroundColor3", "Surface")

	label(owner, {
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = 1,
		Text = o.Title or "Dialog",
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	}, "Bold", "Text")
	label(owner, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Text = o.Content or "",
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = card,
	}, "Regular", "SubText")

	local btnRow = create("Frame", {
		Size = UDim2.new(1, 0, 0, owner.Metrics.Row - 6),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Parent = card,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local closed = false
	local d = {}
	function d:Close()
		if closed then
			return
		end
		closed = true
		tween(dim, { BackgroundTransparency = 1 }, 0.18)
		tween(card, { GroupTransparency = 1 }, 0.15)
		tween(scale, { Scale = 0.94 }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.2, function()
			dim:Destroy()
		end)
	end

	local list = o.Buttons or { { Name = "OK" } }
	for i, b in ipairs(list) do
		local primary = (i == #list)
		local btn = create("TextButton", {
			Size = UDim2.fromOffset(0, owner.Metrics.Row - 8),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = i,
			AutoButtonColor = false,
			Text = b.Name or "OK",
			FontFace = fontFace(owner, "Bold"),
			TextSize = owner.Metrics.Text,
			Parent = btnRow,
		}, { corner(R.Item - 1), create("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }) })
		if primary then
			bind(owner, btn, "BackgroundColor3", "Accent")
			btn.TextColor3 = Color3.new(1, 1, 1)
		else
			bind(owner, btn, "BackgroundColor3", "Element")
			bind(owner, btn, "TextColor3", "Text")
		end
		btn.MouseButton1Down:Connect(function()
			tween(btn, { BackgroundTransparency = 0.25 }, 0.08)
		end)
		btn.MouseButton1Up:Connect(function()
			tween(btn, { BackgroundTransparency = 0 }, 0.2)
		end)
		btn.MouseButton1Click:Connect(function()
			d:Close()
			fire(b.Callback)
		end)
	end

	if o.CloseOnOutside ~= false then
		dim.MouseButton1Click:Connect(function()
			d:Close()
		end)
	end
	tween(dim, { BackgroundTransparency = 0.5 }, 0.2)
	tween(card, { GroupTransparency = 0 }, 0.2)
	tween(scale, { Scale = 1 }, 0.32, Enum.EasingStyle.Back)
	return d
end

function Elements:Dialog(o)
	return self.Window:Dialog(o)
end
end

----------------------------------------------------------------------
-- src/Core/Config.lua
----------------------------------------------------------------------
MODULES["Core/Config"] = function(...)
-- NexUI | Core/Config | Flags + config (simpan/muat/auto-load) dan pembungkus elemen yang punya Flag.
local NX = ...

local Elements, HttpService, Library, ensureFolder = NX.Elements, NX.HttpService, NX.Library, NX.ensureFolder
local fsOk, parseHex = NX.fsOk, NX.parseHex

local function encodeValue(v)
	local t = typeof(v)
	if t == "Color3" then
		return { __t = "Color3", v = string.format("%02X%02X%02X", math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5)) }
	elseif t == "EnumItem" then
		return { __t = "KeyCode", v = v.Name }
	elseif v == nil then
		return { __t = "None" }
	end
	return v
end

local function decodeValue(v)
	if type(v) == "table" then
		if v.__t == "Color3" then
			return parseHex(v.v)
		elseif v.__t == "KeyCode" then
			local ok, k = pcall(function()
				return Enum.KeyCode[v.v]
			end)
			return ok and k or nil
		elseif v.__t == "None" then
			return nil
		end
	end
	return v
end

local function cfgName(name)
	return (string.gsub(tostring(name or ""), "[^%w%-_ ]", ""))
end

local function cfgPath(name)
	return Library.ConfigFolder .. "/configs/" .. name .. ".json"
end

function Library:ConfigSupported()
	return fsOk()
end

function Library:GetFlag(flag)
	return Library.Flags[flag]
end

function Library:SetFlag(flag, value, silent)
	local f = Library._flagObjs[flag]
	if f then
		f.obj:Set(value, silent)
		return true
	end
	return false
end

function Library:SaveConfig(name)
	if not fsOk() then
		return false, "executor tidak mendukung writefile/readfile"
	end
	name = cfgName(name)
	if name == "" then
		return false, "nama config kosong"
	end
	ensureFolder(Library.ConfigFolder)
	ensureFolder(Library.ConfigFolder .. "/configs")
	local data = {}
	for flag, f in pairs(Library._flagObjs) do
		if f.save then
			data[flag] = encodeValue(f.obj:Get())
		end
	end
	local ok, json = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if not ok then
		return false, tostring(json)
	end
	local ok2, err = pcall(writefile, cfgPath(name), json)
	return ok2, ok2 and nil or tostring(err)
end

function Library:LoadConfig(name, silent)
	if not fsOk() then
		return false, "executor tidak mendukung writefile/readfile"
	end
	name = cfgName(name)
	local path = cfgPath(name)
	if name == "" or not isfile(path) then
		return false, "config tidak ditemukan"
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(path))
	end)
	if not ok or type(data) ~= "table" then
		return false, "file config rusak"
	end
	local count = 0
	for flag, raw in pairs(data) do
		local f = Library._flagObjs[flag]
		if f and f.save then
			if pcall(f.obj.Set, f.obj, decodeValue(raw), silent) then
				count = count + 1
			end
		end
	end
	return true, count
end

function Library:GetConfigs()
	local out = {}
	if fsOk() and type(listfiles) == "function" then
		local ok, files = pcall(listfiles, Library.ConfigFolder .. "/configs")
		if ok and type(files) == "table" then
			for _, p in ipairs(files) do
				local nm = string.match(p, "([^/\\]+)%.json$")
				if nm then
					table.insert(out, nm)
				end
			end
		end
	end
	table.sort(out)
	return out
end

function Library:DeleteConfig(name)
	if type(delfile) ~= "function" then
		return false, "delfile tidak tersedia"
	end
	return pcall(delfile, cfgPath(cfgName(name)))
end

function Library:SetAutoLoad(name)
	if not fsOk() then
		return false
	end
	ensureFolder(Library.ConfigFolder)
	return pcall(writefile, Library.ConfigFolder .. "/autoload.txt", cfgName(name))
end

function Library:GetAutoLoad()
	local p = Library.ConfigFolder .. "/autoload.txt"
	if fsOk() and isfile(p) then
		local ok, s = pcall(readfile, p)
		if ok and s ~= "" then
			return s
		end
	end
	return nil
end

-- Panggil setelah semua elemen dibuat.
function Library:AutoLoad(silent)
	local n = Library:GetAutoLoad()
	if n then
		return Library:LoadConfig(n, silent)
	end
	return false
end

-- Elemen yang mendukung Flag
local FLAGGED = {
	"AddToggle", "AddSlider", "AddTextBox", "AddDropdown",
	"AddMultiDropdown", "AddKeybind", "AddColorPicker", "AddStepper",
}
for _, fname in ipairs(FLAGGED) do
	local orig = Elements[fname]
	Elements[fname] = function(self, o)
		o = o or {}
		local flag = o.Flag
		if not flag then
			return orig(self, o)
		end
		local userCb = o.Callback
		o.Callback = function(...)
			Library.Flags[flag] = (...)
			if userCb then
				userCb(...)
			end
		end
		local obj = orig(self, o)
		local rawSet = obj.Set
		obj.Set = function(s, v, silent)
			rawSet(s, v, silent)
			Library.Flags[flag] = obj:Get()
		end
		obj.Flag = flag
		Library._flagObjs[flag] = { obj = obj, save = (o.NoSave ~= true) }
		Library.Flags[flag] = obj:Get()
		return obj
	end
end

-- Alias nama
Elements.AddInput = Elements.AddTextBox
Elements.AddProgressBar = Elements.AddProgress
Elements.AddColorpicker = Elements.AddColorPicker
end

----------------------------------------------------------------------
-- src/Elements/ConfigManager.lua
----------------------------------------------------------------------
MODULES["Elements/ConfigManager"] = function(...)
-- NexUI | Elements/ConfigManager | AddConfigManager (panel simpan/muat/hapus/auto-load).
local NX = ...

local Elements, Library, fsOk = NX.Elements, NX.Library, NX.fsOk

-- Panel Config siap pakai: nama, daftar, Simpan / Muat / Hapus / Auto-load
function Elements:AddConfigManager(o)
	o = o or {}
	local W = self.Window
	if not fsOk() then
		self:AddParagraph({
			Title = "Config",
			Content = "Executor ini tidak mendukung writefile/readfile, jadi config tidak bisa disimpan.",
		})
		return nil
	end
	local selected
	local nameBox = self:AddTextBox({ Name = "Nama config", Placeholder = "mis. legit" })
	local list = self:AddDropdown({
		Name = "Config tersimpan",
		Options = Library:GetConfigs(),
		Callback = function(v)
			selected = v
			nameBox:Set(v)
		end,
	})
	local function currentName()
		local n = nameBox:Get()
		if n == "" then
			n = selected or ""
		end
		return n
	end
	local function done(ok, msg)
		W:Notify({ Title = "Config", Content = msg, Type = ok and "Success" or "Error", Duration = 3 })
	end
	self:AddButton({
		Name = "Simpan",
		Callback = function()
			local n = currentName()
			local ok, err = Library:SaveConfig(n)
			done(ok, ok and ("Disimpan: " .. n) or tostring(err))
			if ok then
				list:Refresh(Library:GetConfigs())
			end
		end,
	})
	self:AddButton({
		Name = "Muat",
		Callback = function()
			local n = currentName()
			local ok, res = Library:LoadConfig(n)
			done(ok, ok and ("Dimuat: " .. n .. " (" .. tostring(res) .. " opsi)") or tostring(res))
		end,
	})
	self:AddButton({
		Name = "Hapus",
		Callback = function()
			local n = currentName()
			self.Window:Dialog({
				Title = "Hapus config?",
				Content = "Config \"" .. n .. "\" akan dihapus permanen.",
				Buttons = {
					{ Name = "Batal" },
					{
						Name = "Hapus",
						Callback = function()
							local ok, err = Library:DeleteConfig(n)
							done(ok, ok and ("Dihapus: " .. n) or tostring(err))
							list:Refresh(Library:GetConfigs())
						end,
					},
				},
			})
		end,
	})
	self:AddButton({
		Name = "Jadikan auto-load",
		Callback = function()
			local n = currentName()
			if n == "" then
				done(false, "pilih atau ketik nama config dulu")
				return
			end
			local ok = Library:SetAutoLoad(n)
			done(ok and true or false, ok and ("Auto-load: " .. n) or "gagal menyimpan")
		end,
	})
	return { Refresh = function()
		list:Refresh(Library:GetConfigs())
	end }
end
end

----------------------------------------------------------------------
-- src/Core/Hints.lua
----------------------------------------------------------------------
MODULES["Core/Hints"] = function(...)
-- NexUI | Core/Hints | Opsi Tooltip = "teks" untuk semua elemen Add*.
local NX = ...

local Elements = NX.Elements

local originals = {}
for name, fn in pairs(Elements) do
	if type(fn) == "function" and string.sub(name, 1, 3) == "Add" then
		originals[name] = fn
	end
end

for name, fn in pairs(originals) do
	Elements[name] = function(self, o, ...)
		self._lastRow = nil
		local obj = fn(self, o, ...)
		if type(o) == "table" and o.Tooltip then
			local W = self.Window
			if self._lastRow and W and W._attachTip then
				W._attachTip(self._lastRow, o.Tooltip)
			end
		end
		return obj
	end
end
end

----------------------------------------------------------------------
-- src/Components/Tab.lua
----------------------------------------------------------------------
MODULES["Components/Tab"] = function(...)
-- NexUI | Components/Tab | Tab dan Section (bisa di-collapse) + newPage.
local NX = ...

local Elements, bind, create = NX.Elements, NX.bind, NX.create
local label, makeIcon, padding, tween = NX.label, NX.makeIcon, NX.padding, NX.tween

local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section
for k, v in pairs(Elements) do
	Tab[k] = v
	Section[k] = v
end

function Tab:AddSection(name, opts)
	opts = opts or {}
	local W = self.Window
	self._order = (self._order or 0) + 1
	local collapsible = opts.Collapsible ~= false
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local head = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = 0,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = frame,
	})
	label(W, {
		Size = UDim2.new(1, -20, 1, 0),
		Text = name or "Section",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = head,
	}, "Bold", "SubText")
	local arrow = collapsible and makeIcon(W, head, "chevron-down", 14, "SubText") or nil
	if arrow then
		arrow.AnchorPoint = Vector2.new(1, 0.5)
		arrow.Position = UDim2.new(1, 0, 0.5, 0)
	end

	-- wrap = pembungkus yang tingginya di-tween; content = isi sebenarnya
	local wrap = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 1,
		Parent = frame,
	})
	local content = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = wrap,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local layout = content:FindFirstChildOfClass("UIListLayout")

	local collapsed = opts.Collapsed == true
	local function fit(animate)
		local h = collapsed and 0 or layout.AbsoluteContentSize.Y
		if animate then
			tween(wrap, { Size = UDim2.new(1, 0, 0, h) }, 0.3, Enum.EasingStyle.Quint)
		else
			wrap.Size = UDim2.new(1, 0, 0, h)
		end
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		fit(false)
	end)
	fit(false)

	local s = setmetatable({ Window = W, Container = content, _order = 0 }, Section)
	if W._secReg then
		W._secReg[frame] = s
	end
	function s:SetCollapsed(v)
		collapsed = v and true or false
		fit(true)
		if arrow then
			tween(arrow, { Rotation = collapsed and -90 or 0 }, 0.28, Enum.EasingStyle.Back)
		end
	end
	if collapsible then
		head.MouseButton1Click:Connect(function()
			s:SetCollapsed(not collapsed)
		end)
		if collapsed and arrow then
			arrow.Rotation = -90
		end
	end
	return s
end

local function newPage(owner, parent)
	local page = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Visible = false,
		Parent = parent,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
		padding(12),
	})
	bind(owner, page, "ScrollBarImageColor3", "Stroke")
	return page
end

NX.Tab = Tab
NX.newPage = newPage
end

----------------------------------------------------------------------
-- src/Components/Notify.lua
----------------------------------------------------------------------
MODULES["Components/Notify"] = function(...)
-- NexUI | Components/Notify | Notifikasi: slot bertumpuk, geser dan fade masuk/keluar.
local NX = ...

local R, bind, corner = NX.R, NX.bind, NX.corner
local create, label, makeIcon, padding = NX.create, NX.label, NX.makeIcon, NX.padding
local stroke, tween = NX.stroke, NX.tween

local TYPES = {
	Success = { "check", Color3.fromRGB(34, 197, 94) },
	Warning = { "info", Color3.fromRGB(245, 158, 11) },
	Error = { "x", Color3.fromRGB(239, 68, 68) },
	Info = { "info", nil },
}

local SLIDE = 36 -- jarak geser masuk / keluar (px)

-- Notifikasi. Tiap notifikasi punya "slot" (holder) yang tingginya di-tween, jadi
-- notifikasi lain bergeser halus saat yang baru masuk atau yang lama pergi, tidak melompat.
local function notify(self, o)
	o = o or {}
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = self._notifHolder,
	})
	local n = create("CanvasGroup", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.fromOffset(SLIDE, 0),
		GroupTransparency = 1,
		Parent = holder,
	}, { corner(R.Row + 2), stroke(self, "Stroke"), padding(12) })
	bind(self, n, "BackgroundColor3", "Surface")

	local ty = TYPES[o.Type or ""]
	local ic = makeIcon(self, n, o.Icon or (ty and ty[1]), 18, function(t)
		return (ty and ty[2]) or t.Accent
	end)
	local textX = ic and 28 or 0
	label(self, {
		Position = UDim2.fromOffset(textX, 0),
		Size = UDim2.new(1, -textX, 0, 18),
		Text = o.Title or "Notification",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = n,
	}, "Bold", "Text")
	label(self, {
		Position = UDim2.fromOffset(textX, 20),
		Size = UDim2.new(1, -textX, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = o.Content or "",
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = n,
	}, "Regular", "SubText")

	-- Masuk: tunggu layout selesai (tinggi otomatis), lalu buka slot + geser + fade.
	task.spawn(function()
		for _ = 1, 10 do
			if n.AbsoluteSize.Y > 0 then
				break
			end
			task.wait()
		end
		if not holder.Parent then
			return
		end
		local h = n.AbsoluteSize.Y
		if h <= 0 then
			h = 64
		end
		tween(holder, { Size = UDim2.new(1, 0, 0, h) }, 0.38, Enum.EasingStyle.Quint)
		tween(n, { Position = UDim2.fromOffset(0, 0) }, 0.55, Enum.EasingStyle.Quint)
		tween(n, { GroupTransparency = 0 }, 0.28, Enum.EasingStyle.Quad)
	end)

	-- Keluar: fade + geser keluar, lalu slot menutup supaya yang di bawah naik halus.
	task.delay(o.Duration or 4, function()
		if not holder.Parent then
			return
		end
		tween(n, { GroupTransparency = 1 }, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(n, { Position = UDim2.fromOffset(SLIDE, 0) }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.wait(0.2)
		if not holder.Parent then
			return
		end
		tween(holder, { Size = UDim2.new(1, 0, 0, 0) }, 0.32, Enum.EasingStyle.Quint).Completed:Wait()
		holder:Destroy()
	end)
end

NX.notify = notify
end

----------------------------------------------------------------------
-- src/Components/Dashes.lua
----------------------------------------------------------------------
MODULES["Components/Dashes"] = function(...)
-- NexUI | Components/Dashes | Garis putus-putus untuk ghost snap Dock.
local NX = ...

local bind, create = NX.bind, NX.create

----------------------------------------------------------------------
-- Dash outline (ghost snap). UIStroke tidak punya mode putus-putus,
-- jadi garisnya dibuat dari frame kecil sepanjang kontur rounded-rect.
----------------------------------------------------------------------

local function buildDashes(owner, parent, w, h, radius)
	local thick, dash, gap = 2, 7, 6
	local r = math.min(radius, w / 2, h / 2)
	local sx, sy = w - 2 * r, h - 2 * r
	local arc = math.pi * r / 2
	local segs = { sx, arc, sy, arc, sx, arc, sy, arc }
	local total = 0
	for _, l in ipairs(segs) do
		total = total + l
	end
	local count = math.max(math.floor(total / (dash + gap)), 8)
	local step = total / count

	local function pointAt(s)
		local i = 1
		while i < 8 and s > segs[i] do
			s = s - segs[i]
			i = i + 1
		end
		if i == 1 then
			return r + s, 0, 0
		elseif i == 3 then
			return w, r + s, 90
		elseif i == 5 then
			return w - r - s, h, 180
		elseif i == 7 then
			return 0, h - r - s, 270
		end
		-- busur sudut: i = 2, 4, 6, 8
		local cx, cy, start
		if i == 2 then
			cx, cy, start = w - r, r, -90
		elseif i == 4 then
			cx, cy, start = w - r, h - r, 0
		elseif i == 6 then
			cx, cy, start = r, h - r, 90
		else
			cx, cy, start = r, r, 180
		end
		local th = start + math.deg(s / r)
		local rad = math.rad(th)
		return cx + r * math.cos(rad), cy + r * math.sin(rad), th + 90
	end

	for i = 0, count - 1 do
		local x, y, rot = pointAt(i * step + dash / 2)
		local d = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(dash, thick),
			Rotation = rot,
			BorderSizePixel = 0,
			Parent = parent,
		})
		bind(owner, d, "BackgroundColor3", function(t)
			return t.Stroke:Lerp(t.SubText, 0.5)
		end)
	end
end

NX.buildDashes = buildDashes
end

----------------------------------------------------------------------
-- src/Components/DockExtras.lua
----------------------------------------------------------------------
MODULES["Components/DockExtras"] = function(...)
-- NexUI | Components/DockExtras | Tambahan Dock: kaca, simpan pengaturan, swipe tab, pencarian, tooltip.
local NX = ...

local Library, R, UserInputService, HttpService = NX.Library, NX.R, NX.UserInputService, NX.HttpService
local availableSize, bind, corner, create = NX.availableSize, NX.bind, NX.corner, NX.create
local ensureFolder, fontFace, fsOk, guiOrigin = NX.ensureFolder, NX.fontFace, NX.fsOk, NX.guiOrigin
local isMove, isPointer, label, makeIcon = NX.isMove, NX.isPointer, NX.label, NX.makeIcon
local padding, parseHex, pressable, stroke = NX.padding, NX.parseHex, NX.pressable, NX.stroke
local toHex, tween = NX.toHex, NX.tween

----------------------------------------------------------------------
-- Pengaturan tersimpan (Persist = true)
----------------------------------------------------------------------

local function settingsPath(name)
	local safe = string.gsub(tostring(name or "NexDock"), "[^%w%-_ ]", "")
	return Library.ConfigFolder .. "/dock_" .. safe .. ".json"
end

-- Dipanggil di awal CreateDock: nilai tersimpan menimpa opts (posisi, tema, background, ...).
local function loadDockSettings(opts)
	if not opts.Persist or not fsOk() then
		return opts
	end
	local path = settingsPath(opts.Name)
	local ok, data = pcall(function()
		if isfile(path) then
			return HttpService:JSONDecode(readfile(path))
		end
		return nil
	end)
	if not ok or type(data) ~= "table" then
		return opts
	end
	opts.Position = data.Position or opts.Position
	opts.Mode = data.Mode or opts.Mode
	opts.Style = data.Style or opts.Style
	if type(data.Accent) == "string" then
		opts.Accent = parseHex(data.Accent) or opts.Accent
	end
	if data.Glass ~= nil then
		opts.Glass = data.Glass
	end
	if data.ReduceMotion ~= nil then
		opts.ReduceMotion = data.ReduceMotion
	end
	if type(data.Background) == "table" and data.Background.Image then
		opts.Background = data.Background
	end
	return opts
end

----------------------------------------------------------------------

local function setupDockExtras(dock, ctx, opts)
	local gui, panel, header, pages = ctx.gui, ctx.panel, ctx.header, ctx.pages
	local HH, M, title = ctx.HH, ctx.M, ctx.title

	----------------------------------------------------------------
	-- Mode kaca: baris elemen semi-transparan supaya background terlihat
	----------------------------------------------------------------
	function dock:SetGlass(v)
		local g
		if v == true then
			g = 0.45
		elseif type(v) == "number" then
			g = math.clamp(v, 0, 1)
		end
		dock._glass = g
		for row in pairs(dock._rowReg) do
			if row.Parent then
				tween(row, { BackgroundTransparency = g or 0 }, 0.3, Enum.EasingStyle.Quad)
			end
		end
	end

	function dock:GetGlass()
		return dock._glass
	end

	function dock:SetReduceMotion(v)
		Library:SetReduceMotion(v)
	end

	if opts.ReduceMotion ~= nil then
		Library:SetReduceMotion(opts.ReduceMotion)
	end
	if opts.Glass ~= nil then
		dock._glass = (opts.Glass == true and 0.45) or (type(opts.Glass) == "number" and math.clamp(opts.Glass, 0, 1)) or nil
	end

	----------------------------------------------------------------
	-- Simpan pengaturan
	----------------------------------------------------------------
	local persist = opts.Persist and true or false
	local path = settingsPath(opts.Name)
	local saveToken = 0

	local function collect()
		local accent = dock._accent or dock.Theme.Accent
		return {
			Position = dock:GetPosition(),
			Mode = dock._mode,
			Style = dock._style,
			Accent = toHex(accent),
			Glass = dock._glass,
			ReduceMotion = Library.ReduceMotion,
			Background = dock._bg,
		}
	end

	local function write()
		if not fsOk() then
			return false
		end
		ensureFolder(Library.ConfigFolder)
		return (pcall(function()
			writefile(path, HttpService:JSONEncode(collect()))
		end))
	end

	local function save()
		if not persist then
			return
		end
		saveToken = saveToken + 1
		local my = saveToken
		task.delay(0.6, function()
			if my == saveToken then
				write()
			end
		end)
	end

	function dock:SaveSettings()
		return write()
	end

	function dock:ResetSettings()
		if fsOk() and type(delfile) == "function" then
			pcall(delfile, path)
		end
	end

	-- setiap perubahan yang relevan memicu simpan (ditunda 0.6 dtk supaya tidak menulis berkali-kali)
	for _, name in ipairs({ "SetAccent", "SetMode", "SetStyle", "SetTheme", "SetPosition", "SetGlass", "SetReduceMotion" }) do
		local base = dock[name]
		dock[name] = function(self, ...)
			local r = base(self, ...)
			save()
			return r
		end
	end
	local baseSetBg, baseClearBg = dock.SetBackground, dock.ClearBackground
	function dock:SetBackground(src, o)
		if type(src) == "table" then
			o, src = src, src.Image
		end
		o = o or {}
		dock._bg = (src ~= nil and src ~= "") and {
			Image = src,
			Transparency = o.Transparency,
			ScaleType = o.ScaleType,
			Target = o.Target,
		} or nil
		baseSetBg(self, src, o)
		save()
	end
	function dock:ClearBackground()
		dock._bg = nil
		baseClearBg(self)
		save()
	end
	local userMoved = opts.OnMoved
	opts.OnMoved = function(edge)
		save()
		if userMoved then
			userMoved(edge)
		end
	end

	-- background tersimpan (atau dari opts) dipasang sekarang, setelah SetBackground dibungkus
	if opts.Background then
		dock:SetBackground(opts.Background)
	end

	----------------------------------------------------------------
	-- Swipe antar tab (geser horizontal di area konten)
	----------------------------------------------------------------
	local function swipeTo(dir)
		local i = table.find(dock._tabs, dock._active)
		if not i then
			return
		end
		local nxt = dock._tabs[i + dir]
		if nxt then
			dock:Open(nxt)
			return
		end
		-- di ujung: konten "tertahan" lalu kembali
		local page = dock._active._page
		tween(page, { Position = UDim2.fromOffset(-dir * 14, 0) }, 0.12, Enum.EasingStyle.Quad)
		task.delay(0.12, function()
			tween(page, { Position = UDim2.fromOffset(0, 0) }, 0.45, Enum.EasingStyle.Back)
		end)
	end

	if opts.SwipeTabs ~= false then
		local sw
		pages.InputBegan:Connect(function(input)
			if isPointer(input) and dock._open then
				sw = { x = input.Position.X, y = input.Position.Y, fired = false }
			end
		end)
		table.insert(dock._conns, UserInputService.InputChanged:Connect(function(input)
			if not sw or sw.fired or not isMove(input) then
				return
			end
			if dock._uiDrag then
				sw = nil -- slider / color picker sedang digeser
				return
			end
			local dx, dy = input.Position.X - sw.x, input.Position.Y - sw.y
			if math.abs(dx) > 64 and math.abs(dx) > math.abs(dy) * 2 then
				sw.fired = true
				swipeTo(dx < 0 and 1 or -1)
			elseif math.abs(dy) > 24 and math.abs(dy) > math.abs(dx) then
				sw = nil -- scroll vertikal
			end
		end))
		table.insert(dock._conns, UserInputService.InputEnded:Connect(function(input)
			if isPointer(input) then
				sw = nil
			end
		end))
	end

	----------------------------------------------------------------
	-- Pencarian di panel (Search = true): tombol di header, kotak muncul di bawah header
	----------------------------------------------------------------
	if opts.Search then
		local B = M.Touch and 36 or 28
		local SH = 38
		title.Size = UDim2.new(1, -(64 + B + 4), 1, 0)

		local sbtn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -(8 + B + 4), 0.5, 0),
			Size = UDim2.fromOffset(B, B),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Parent = header,
		}, { corner(R.Item - 2) })
		bind(dock, sbtn, "BackgroundColor3", "Element")
		sbtn.MouseEnter:Connect(function()
			tween(sbtn, { BackgroundTransparency = 0 })
		end)
		sbtn.MouseLeave:Connect(function()
			tween(sbtn, { BackgroundTransparency = 1 })
		end)
		pressable(sbtn, sbtn, 0.86)
		local sicon = makeIcon(dock, sbtn, "search", 16, "SubText")
		if sicon then
			sicon.AnchorPoint = Vector2.new(0.5, 0.5)
			sicon.Position = UDim2.fromScale(0.5, 0.5)
		else
			sbtn.Text = "/"
			sbtn.FontFace = fontFace(dock, "Bold")
			sbtn.TextSize = 14
			bind(dock, sbtn, "TextColor3", "SubText")
		end

		local holder = create("Frame", {
			Position = UDim2.fromOffset(0, HH),
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = panel,
		})
		local box = create("TextBox", {
			Position = UDim2.fromOffset(12, 5),
			Size = UDim2.new(1, -24, 0, SH - 10),
			Text = "",
			PlaceholderText = "Cari...",
			ClearTextOnFocus = false,
			FontFace = fontFace(dock, "Medium"),
			TextSize = M.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = holder,
		}, { corner(R.Item), stroke(dock, "Stroke"), padding(0) })
		bind(dock, box, "BackgroundColor3", "Element")
		bind(dock, box, "TextColor3", "Text")
		bind(dock, box, "PlaceholderColor3", "SubText")
		local pad = box:FindFirstChildOfClass("UIPadding")
		if pad then
			pad.PaddingLeft = UDim.new(0, 10)
			pad.PaddingRight = UDim.new(0, 10)
		end

		-- teks yang dicari: nama dari rowLabel, atau (elemen yang membuat label sendiri, mis. Slider)
		-- TextLabel pertama yang berisi di dalam baris
		local function rowText(row, reg)
			if reg.text then
				return reg.text
			end
			for _, d in ipairs(row:GetDescendants()) do
				if d.ClassName == "TextLabel" and d.Text ~= "" then
					return d.Text
				end
			end
			return nil
		end

		local function applyFilter()
			local q = string.lower(box.Text)
			local seen = {}
			for row, reg in pairs(dock._rowReg) do
				if row.Parent then
					local text = (q ~= "") and rowText(row, reg) or nil
					local match = (q == "") or (text ~= nil and string.find(string.lower(text), q, 1, true) ~= nil)
					row.Visible = match
					if match then
						seen[reg.owner] = true
					end
				end
			end
			for frame, sec in pairs(dock._secReg) do
				if frame.Parent then
					frame.Visible = (q == "") or (seen[sec] == true)
				end
			end
		end
		box:GetPropertyChangedSignal("Text"):Connect(applyFilter)

		local open = false
		local function setOpen(v)
			open = v
			local h = v and SH or 0
			tween(holder, { Size = UDim2.new(1, 0, 0, h) }, 0.3, Enum.EasingStyle.Quint)
			tween(pages, { Position = UDim2.fromOffset(0, HH + h), Size = UDim2.new(1, 0, 1, -(HH + h)) }, 0.3, Enum.EasingStyle.Quint)
			if v then
				task.delay(0.15, function()
					if open then
						box:CaptureFocus()
					end
				end)
			else
				box.Text = ""
			end
		end
		sbtn.MouseButton1Click:Connect(function()
			setOpen(not open)
		end)
		function dock:Search(text)
			if text == nil or text == "" then
				setOpen(false)
			else
				if not open then
					setOpen(true)
				end
				box.Text = tostring(text)
			end
		end
	end

	----------------------------------------------------------------
	-- Tooltip: opsi Tooltip = "teks" di elemen; muncul setelah ditahan/di-hover 0.45 dtk
	----------------------------------------------------------------
	local tip = create("CanvasGroup", {
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 60,
		Parent = gui,
	}, { corner(8), stroke(dock, "Stroke"), padding(8) })
	bind(dock, tip, "BackgroundColor3", "Surface")
	local tipLabel = label(dock, {
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = M.Text - 1,
		TextWrapped = true,
		Parent = tip,
	}, "Medium", "Text")
	create("UISizeConstraint", { MaxSize = Vector2.new(220, 400), Parent = tipLabel })
	local tipToken = 0

	local function hideTip()
		tipToken = tipToken + 1
		local my = tipToken
		tween(tip, { GroupTransparency = 1 }, 0.12, Enum.EasingStyle.Quad).Completed:Connect(function()
			if my == tipToken then
				tip.Visible = false
			end
		end)
	end

	dock._attachTip = function(row, text)
		row.MouseEnter:Connect(function()
			tipToken = tipToken + 1
			local my = tipToken
			task.delay(0.45, function()
				if my ~= tipToken or not row.Parent then
					return
				end
				tipLabel.Text = tostring(text)
				local p = row.AbsolutePosition - guiOrigin(gui)
				local s = row.AbsoluteSize
				local a = availableSize(gui)
				local x = math.clamp(p.X + s.X / 2, 120, math.max(a.X - 120, 120))
				local y = p.Y - 6
				tip.AnchorPoint = Vector2.new(0.5, 1)
				if y < 48 then
					tip.AnchorPoint = Vector2.new(0.5, 0)
					y = p.Y + s.Y + 6
				end
				tip.Position = UDim2.fromOffset(x, y)
				tip.GroupTransparency = 1
				tip.Visible = true
				tween(tip, { GroupTransparency = 0 }, 0.16, Enum.EasingStyle.Quad)
			end)
		end)
		row.MouseLeave:Connect(hideTip)
	end
end

NX.loadDockSettings = loadDockSettings
NX.setupDockExtras = setupDockExtras
end

----------------------------------------------------------------------
-- src/Components/Dock.lua
----------------------------------------------------------------------
MODULES["Components/Dock"] = function(...)
-- NexUI | Components/Dock | Dock: bar tile di tepi layar, panel, menu titik tiga, drag + snap.
local NX = ...

local RunService = NX.RunService

local Library, R, Tab, Themable = NX.Library, NX.R, NX.Tab, NX.Themable
local UserInputService, notify, activeColor, applyIcon = NX.UserInputService, NX.notify, NX.activeColor, NX.applyIcon
local availableSize, bind, buildDashes, circle = NX.availableSize, NX.bind, NX.buildDashes, NX.circle
local claim, corner, create, fire = NX.claim, NX.corner, NX.create, NX.fire
local fontFace, getMetrics, guiOrigin, initTheme = NX.fontFace, NX.getMetrics, NX.guiOrigin, NX.initTheme
local isMove, isPointer, label, makeIcon = NX.isMove, NX.isPointer, NX.label, NX.makeIcon
local newPage, newScreenGui, padding, stroke = NX.newPage, NX.newScreenGui, NX.padding, NX.stroke
local tween = NX.tween
local loadDockSettings, pressable, setupDockExtras = NX.loadDockSettings, NX.pressable, NX.setupDockExtras

local Dock = {}
Dock.__index = Dock
Dock.Notify = notify
for k, v in pairs(Themable) do
	Dock[k] = v
end

function Dock:AddTab(name, icon)
	local page = newPage(self, self._pages)
	local tab = setmetatable({
		Window = self,
		Container = page,
		Name = name,
		_iconName = icon,
		_page = page,
		_order = 0,
	}, Tab)
	table.insert(self._tabs, tab)
	self._render()
	return tab
end

function Dock:Destroy()
	for _, c in ipairs(self._conns) do
		c:Disconnect()
	end
	for _, g in ipairs(self._extraGuis or {}) do
		g:Destroy()
	end
	self._gui:Destroy()
end

function Library:CreateDock(opts)
	opts = loadDockSettings(table.clone(opts or {}))

	local M = getMetrics()
	local position = opts.Position or "Right"
	if position ~= "Left" and position ~= "Right" and position ~= "Top" then
		position = "Bottom"
	end
	local vertical = (position == "Left" or position == "Right")
	-- Default: 3 tab tampil + titik tiga (desktop dan phone). Panel di touch dibuat
	-- lebih ringkas (290x240). MaxVisible / PanelSize yang diisi manual menimpa default.
	local maxVisible = math.max(opts.MaxVisible or 3, 1)
	local margin, gap, pad = (M.Touch and 12 or 10), 8, 6
	local T = M.Tile
	local reach = margin + T + pad * 2 + gap -- jarak panel dari tepi layar
	local HH = M.Touch and 42 or 40 -- tinggi header panel
	local panelSize = opts.PanelSize
		or (M.Touch and UDim2.fromOffset(290, 240) or UDim2.fromOffset(320, 320))

	local dock = setmetatable({
		Metrics = M,
		_tabs = {},
		_conns = {},
		_tiles = {},
		_open = false,
		_active = nil,
		_closeOnMore = opts.CloseOnMore or false,
		_draggable = (opts.Draggable ~= false),
		_rowReg = setmetatable({}, { __mode = "k" }),
		_secReg = setmetatable({}, { __mode = "k" }),
	}, Dock)
	initTheme(dock, opts)
	claim(opts.Name or "NexDock", dock)

	local gui = newScreenGui(opts.Name or "NexDock", opts.DisplayOrder)
	dock._gui = gui

	-- Bar dock
	local barLayout = create("UIListLayout", {
		FillDirection = vertical and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, pad),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})
	local bar = create("Frame", {
		Name = "Dock",
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
		ZIndex = 30,
		Parent = gui,
	}, { corner(R.Bar), stroke(dock, "Stroke"), padding(pad), barLayout })
	bind(dock, bar, "BackgroundColor3", "Surface")
	local barScale = create("UIScale", { Scale = 1, Parent = bar })

	-- Panel konten (CanvasGroup supaya bisa fade)
	local panel = create("CanvasGroup", {
		Name = "Panel",
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 10,
		Parent = gui,
	}, { corner(R.Panel), stroke(dock, "Stroke") })
	bind(dock, panel, "BackgroundColor3", "Background")
	local panelScale = create("UIScale", { Scale = 1, Parent = panel })

	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, HH),
		BorderSizePixel = 0,
		Parent = panel,
	})
	bind(dock, header, "BackgroundColor3", "Surface")
	local headerLine = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = header,
	})
	bind(dock, headerLine, "BackgroundColor3", "Stroke")
	local headerIcon = create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(M.Icon, M.Icon),
		BackgroundTransparency = 1,
		Parent = header,
	})
	bind(dock, headerIcon, "ImageColor3", "Accent")
	local title = label(dock, {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -64, 1, 0),
		Text = "",
		TextSize = M.Text + 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	}, "Bold", "Text")
	local closeBtn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(M.Touch and 36 or 28, M.Touch and 36 or 28),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = header,
	}, { corner(R.Item - 2) })
	bind(dock, closeBtn, "BackgroundColor3", "Element")
	pressable(closeBtn, closeBtn, 0.85)
	closeBtn.MouseEnter:Connect(function()
		tween(closeBtn, { BackgroundTransparency = 0 })
	end)
	closeBtn.MouseLeave:Connect(function()
		tween(closeBtn, { BackgroundTransparency = 1 })
	end)
	local closeIcon = makeIcon(dock, closeBtn, "x", 16, "SubText")
	if closeIcon then
		closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		closeIcon.Position = UDim2.fromScale(0.5, 0.5)
	else
		closeBtn.Text = "X"
		closeBtn.FontFace = fontFace(dock, "Bold")
		closeBtn.TextSize = 14
		bind(dock, closeBtn, "TextColor3", "SubText")
	end

	dock._pages = create("CanvasGroup", {
		Position = UDim2.fromOffset(0, HH),
		Size = UDim2.new(1, 0, 1, -HH),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	local pages = dock._pages
	local dim = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 50,
		Parent = panel,
	})

	-- Ghost snap (garis putus-putus)
	local ghostHolder = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 25,
		Parent = gui,
	})

	-- Popup overflow + penangkap klik di luar popup
	local catcher = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 20,
		Parent = gui,
	})
	local popup = create("CanvasGroup", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromOffset(M.Touch and 170 or 160, 0),
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 40,
		Parent = gui,
	}, {
		corner(R.Popup),
		stroke(dock, "Stroke"),
		padding(6),
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	bind(dock, popup, "BackgroundColor3", "Surface")
	local popupScale = create("UIScale", { Scale = 1, Parent = popup })

	-- Notifikasi (pojok kanan atas supaya tidak bentrok dengan dock)
	dock._notifHolder = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.fromOffset(280, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gui,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	----------------------------------------------------------------
	-- Penempatan (Left/Right/Top/Bottom)
	----------------------------------------------------------------

	local anchor, basePos, slide

	local function offsetPos(u, v)
		return UDim2.new(u.X.Scale, u.X.Offset + v.X, u.Y.Scale, u.Y.Offset + v.Y)
	end

	-- Variabel yang bergantung pada sisi: orientasi bar + titik awal panel.
	local function setPlacementVars(edge)
		position = edge
		vertical = (edge == "Left" or edge == "Right")
		barLayout.FillDirection = vertical and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
		if edge == "Right" then
			anchor, basePos, slide = Vector2.new(1, 0.5), UDim2.new(1, -reach, 0.5, 0), Vector2.new(16, 0)
		elseif edge == "Left" then
			anchor, basePos, slide = Vector2.new(0, 0.5), UDim2.new(0, reach, 0.5, 0), Vector2.new(-16, 0)
		elseif edge == "Top" then
			anchor, basePos, slide = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, reach), Vector2.new(0, -16)
		else
			anchor, basePos, slide = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -reach), Vector2.new(0, 16)
		end
		panel.AnchorPoint = anchor
	end

	-- Posisi akhir bar (pakai anchor + scale supaya ikut resize layar).
	local function placeBar(edge)
		if edge == "Right" then
			bar.AnchorPoint = Vector2.new(1, 0.5)
			bar.Position = UDim2.new(1, -margin, 0.5, 0)
		elseif edge == "Left" then
			bar.AnchorPoint = Vector2.new(0, 0.5)
			bar.Position = UDim2.new(0, margin, 0.5, 0)
		elseif edge == "Top" then
			bar.AnchorPoint = Vector2.new(0.5, 0)
			bar.Position = UDim2.new(0.5, 0, 0, margin)
		else
			bar.AnchorPoint = Vector2.new(0.5, 1)
			bar.Position = UDim2.new(0.5, 0, 1, -margin)
		end
	end

	setPlacementVars(position)
	placeBar(position)

	-- Ukuran bar dihitung manual supaya ghost tahu ukuran di orientasi lain.
	local function tileCount()
		local n = #dock._tabs
		if n > maxVisible then
			return maxVisible + 1
		end
		return math.max(n, 1)
	end

	local function barDims(isVertical)
		local n = tileCount()
		local len = n * T + (n - 1) * pad + 2 * pad
		local thick = T + 2 * pad
		if isVertical then
			return Vector2.new(thick, len)
		end
		return Vector2.new(len, thick)
	end

	local function snapCenter(edge, a)
		local d = barDims(edge == "Left" or edge == "Right")
		if edge == "Right" then
			return Vector2.new(a.X - margin - d.X / 2, a.Y / 2)
		elseif edge == "Left" then
			return Vector2.new(margin + d.X / 2, a.Y / 2)
		elseif edge == "Top" then
			return Vector2.new(a.X / 2, margin + d.Y / 2)
		end
		return Vector2.new(a.X / 2, a.Y - margin - d.Y / 2)
	end

	local function nearestEdge(c, a)
		local best, bestD = "Bottom", math.huge
		local cand = { Left = c.X, Right = a.X - c.X, Top = c.Y, Bottom = a.Y - c.Y }
		for edge, d in pairs(cand) do
			if d < bestD then
				best, bestD = edge, d
			end
		end
		return best
	end

	local ghosts = {}
	local function ghostFor(isVertical, dims)
		local g = ghosts[isVertical]
		if g and g.w == dims.X and g.h == dims.Y then
			return g.frame
		end
		if g then
			g.frame:Destroy()
		end
		local f = create("CanvasGroup", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(dims.X, dims.Y),
			BackgroundTransparency = 1,
			GroupTransparency = 1,
			Visible = false,
			Parent = ghostHolder,
		})
		buildDashes(dock, f, dims.X, dims.Y, R.Bar)
		ghosts[isVertical] = { frame = f, w = dims.X, h = dims.Y }
		return f
	end

	local function fadeOutGhost(f, t)
		tween(f, { GroupTransparency = 1 }, t, Enum.EasingStyle.Quad).Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed then
				f.Visible = false
			end
		end)
	end

	-- Ghost muncul dengan fade. Pindah ke sisi lain dengan orientasi sama = meluncur,
	-- orientasi beda = cross-fade.
	local function showGhost(edge)
		local a = availableSize(gui)
		local isV = (edge == "Left" or edge == "Right")
		local f = ghostFor(isV, barDims(isV))
		local c = snapCenter(edge, a)
		local goal = UDim2.fromOffset(c.X, c.Y)
		for _, g in pairs(ghosts) do
			if g.frame ~= f and g.frame.Visible then
				fadeOutGhost(g.frame, 0.12)
			end
		end
		ghostHolder.Visible = true
		if f.Visible and f.GroupTransparency < 0.5 then
			tween(f, { Position = goal }, 0.32, Enum.EasingStyle.Quint)
		else
			f.Position = goal
			f.GroupTransparency = 1
			f.Visible = true
			tween(f, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
		end
	end

	local function hideGhost()
		for _, g in pairs(ghosts) do
			if g.frame.Visible then
				fadeOutGhost(g.frame, 0.16)
			end
		end
	end

	-- Notifikasi ada di pojok kanan atas; kalau dock di Top, turunkan supaya tidak menimpa bar.
	local function placeNotifs(animate)
		local y = 16
		if position == "Top" then
			y = margin + barDims(false).Y + 10
		end
		local goal = UDim2.new(1, -16, 0, y)
		if animate then
			tween(dock._notifHolder, { Position = goal }, 0.4, Enum.EasingStyle.Quint)
		else
			dock._notifHolder.Position = goal
		end
	end
	placeNotifs(false)

	----------------------------------------------------------------
	-- Logika
	----------------------------------------------------------------

	local popupOpen = false
	local token = 0
	local render, closePopup, openPopup

	local function panelDims()
		local a = availableSize(gui)
		local maxW, maxH
		if vertical then
			maxW, maxH = a.X - reach - margin, a.Y - margin * 2
		else
			maxW, maxH = a.X - margin * 2, a.Y - reach - margin
		end
		local w = math.max(math.min(panelSize.X.Offset, maxW), 240)
		local h = math.max(math.min(panelSize.Y.Offset, maxH), 160)
		return w, h
	end

	local function showPanel()
		token = token + 1
		local w, h = panelDims()
		panel.Size = UDim2.fromOffset(w, h)
		panel.Position = offsetPos(basePos, slide)
		panel.GroupTransparency = 1
		panelScale.Scale = 0.9
		panel.Visible = true
		-- tumbuh dari sisi bar (anchor panel menempel ke bar), fade cepat, geser lebih lambat
		tween(panel, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
		tween(panel, { Position = basePos }, 0.45, Enum.EasingStyle.Quint)
		tween(panelScale, { Scale = 1 }, 0.5, Enum.EasingStyle.Back)
	end

	local function hidePanel()
		token = token + 1
		local my = token
		tween(panel, { GroupTransparency = 1 }, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(panel, { Position = offsetPos(panel.Position, slide) }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		local tw = tween(panelScale, { Scale = 0.94 }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tw.Completed:Connect(function()
			if token == my then
				panel.Visible = false
			end
		end)
	end

	local function setDim(on)
		if on and dock._open then
			dim.Visible = true
			tween(dim, { BackgroundTransparency = 0.55 }, 0.2)
		else
			local tw = tween(dim, { BackgroundTransparency = 1 }, 0.2)
			tw.Completed:Connect(function()
				if not popupOpen then
					dim.Visible = false
				end
			end)
		end
	end

	local function tileActive(tab)
		return dock._open and dock._active == tab
	end

	local popupToken = 0
	local swapToken = 0

	-- Menu titik tiga menutup dengan fade; klik di luar langsung tembus ke bawah.
	local function hidePopup()
		popupToken = popupToken + 1
		local my = popupToken
		popupOpen = false
		catcher.Visible = false
		setDim(false)
		tween(popup, { GroupTransparency = 1 }, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tw = tween(popupScale, { Scale = 0.92 }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tw.Completed:Connect(function()
			if popupToken == my then
				popup.Visible = false
			end
		end)
	end

	closePopup = function()
		if not popupOpen then
			return
		end
		hidePopup()
		render()
	end

	local function setHeader(tab)
		title.Text = tab.Name
		local hasIcon = applyIcon(headerIcon, tab._iconName)
		headerIcon.Visible = hasIcon
		title.Position = UDim2.fromOffset(hasIcon and (M.Icon + 26) or 14, 0)
	end

	local function openTab(tab)
		local wasOpen = dock._open
		local prev = dock._active
		if popupOpen then
			hidePopup()
		end
		dock._active = tab
		dock._open = true
		swapToken = swapToken + 1
		if not wasOpen or prev == nil or prev == tab then
			-- panel baru dibuka (atau tab sama): tanpa transisi isi, panel sendiri yang beranimasi
			pages.GroupTransparency = 0
			title.TextTransparency = 0
			headerIcon.ImageTransparency = 0
			for _, t in ipairs(dock._tabs) do
				t._page.Visible = (t == tab)
				t._page.Position = UDim2.fromOffset(0, 0)
			end
			setHeader(tab)
			if not wasOpen then
				showPanel()
			end
		else
			-- ganti tab saat panel terbuka: isi fade keluar, lalu halaman baru geser masuk
			-- dari arah tab-nya; judul + icon header cross-fade.
			local my = swapToken
			local dir = ((table.find(dock._tabs, tab) or 0) >= (table.find(dock._tabs, prev) or 0)) and 1 or -1
			tween(pages, { GroupTransparency = 1 }, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tween(title, { TextTransparency = 1 }, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tween(headerIcon, { ImageTransparency = 1 }, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.09, function()
				if swapToken ~= my then
					return
				end
				for _, t in ipairs(dock._tabs) do
					t._page.Visible = (t == tab)
				end
				tab._page.Position = UDim2.fromOffset(22 * dir, 0)
				setHeader(tab)
				tween(tab._page, { Position = UDim2.fromOffset(0, 0) }, 0.42, Enum.EasingStyle.Quint)
				tween(pages, { GroupTransparency = 0 }, 0.24, Enum.EasingStyle.Quad)
				tween(title, { TextTransparency = 0 }, 0.24, Enum.EasingStyle.Quad)
				tween(headerIcon, { ImageTransparency = 0 }, 0.24, Enum.EasingStyle.Quad)
			end)
		end
		render()
	end

	local function closePanel()
		if popupOpen then
			hidePopup()
		end
		if not dock._open then
			render()
			return
		end
		swapToken = swapToken + 1
		dock._open = false
		hidePanel()
		render()
	end

	local function buildPopup()
		for _, c in ipairs(popup:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
		for i = maxVisible + 1, #dock._tabs do
			local tab = dock._tabs[i]
			local active = tileActive(tab)
			local row = create("TextButton", {
				Size = UDim2.new(1, 0, 0, M.Item + 4),
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = i,
				Parent = popup,
			}, { corner(R.Item + 2) })
			bind(dock, row, "BackgroundColor3", function(t)
				return active and activeColor(t) or t.Element
			end)
			local ic = makeIcon(dock, row, tab._iconName, 18, function(t)
				return active and t.Accent or t.SubText
			end)
			if ic then
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 12, 0.5, 0)
			end
			label(dock, {
				Position = UDim2.fromOffset(ic and 40 or 12, 0),
				Size = UDim2.new(1, -(ic and 48 or 20), 1, 0),
				Text = tab.Name,
				TextSize = M.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = row,
			}, "Bold", "Text")
			row.MouseEnter:Connect(function()
				if not active then
					tween(row, { BackgroundColor3 = dock.Theme.Stroke })
				end
			end)
			row.MouseLeave:Connect(function()
				if not active then
					tween(row, { BackgroundColor3 = dock.Theme.Element })
				end
			end)
			row.MouseButton1Click:Connect(function()
				openTab(tab)
			end)
		end
	end

	openPopup = function()
		if dock._closeOnMore and dock._open then
			swapToken = swapToken + 1
			dock._open = false
			hidePanel()
		end
		popupToken = popupToken + 1
		popupOpen = true
		render()
		buildPopup()

		-- posisi popup menempel di sisi dock (tombol titik tiga = tile terakhir)
		local bp = bar.AbsolutePosition - guiOrigin(gui)
		local bs = bar.AbsoluteSize
		if position == "Bottom" then
			popup.AnchorPoint = Vector2.new(1, 1)
			popup.Position = UDim2.fromOffset(bp.X + bs.X - pad, bp.Y - 8)
		elseif position == "Top" then
			popup.AnchorPoint = Vector2.new(1, 0)
			popup.Position = UDim2.fromOffset(bp.X + bs.X - pad, bp.Y + bs.Y + 8)
		elseif position == "Right" then
			popup.AnchorPoint = Vector2.new(1, 1)
			popup.Position = UDim2.fromOffset(bp.X - 8, bp.Y + bs.Y - pad)
		else
			popup.AnchorPoint = Vector2.new(0, 1)
			popup.Position = UDim2.fromOffset(bp.X + bs.X + 8, bp.Y + bs.Y - pad)
		end
		-- muncul dari sudut yang menempel ke bar (anchor sudah di sisi bar)
		popup.GroupTransparency = 1
		popupScale.Scale = 0.9
		popup.Visible = true
		catcher.Visible = true
		setDim(true)
		tween(popup, { GroupTransparency = 0 }, 0.16, Enum.EasingStyle.Quad)
		tween(popupScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
	end

	----------------------------------------------------------------
	-- Geser dock + snap
	----------------------------------------------------------------

	local press, dragging = nil, false
	local lastDragEnd = 0
	local snapTween
	local targetEdge
	local reopenAfterDrag = false
	local dragTarget, dragPos, dragLoop
	local snapToken = 0

	local function blockedByDrag()
		return dragging or (os.clock() - lastDragEnd) < 0.25
	end

	local function barCenter()
		return (bar.AbsolutePosition - guiOrigin(gui)) + bar.AbsoluteSize / 2
	end

	local function beginPress(input)
		if not dock._draggable or press or not isPointer(input) then
			return
		end
		press = {
			start = Vector2.new(input.Position.X, input.Position.Y),
			center = barCenter(),
		}
	end

	local function stopFollow()
		if dragLoop then
			dragLoop:Disconnect()
			dragLoop = nil
		end
	end

	local function startDrag()
		dragging = true
		snapToken = snapToken + 1
		if snapTween then
			snapTween:Cancel()
			snapTween = nil
		end
		if popupOpen then
			closePopup()
		end
		reopenAfterDrag = dock._open
		if dock._open then
			hidePanel()
		end
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromOffset(press.center.X, press.center.Y)
		dragTarget, dragPos = press.center, press.center
		targetEdge = nil
		-- bar "terangkat" sedikit selama digeser
		tween(barScale, { Scale = 1.07 }, 0.3, Enum.EasingStyle.Back)
		-- bar mengejar jari/kursor dengan redaman eksponensial (tidak patah-patah walau input tersendat)
		stopFollow()
		dragLoop = RunService.RenderStepped:Connect(function(dt)
			dragPos = dragPos:Lerp(dragTarget, Library.ReduceMotion and 1 or (1 - math.exp(-dt * 26)))
			bar.Position = UDim2.fromOffset(dragPos.X, dragPos.Y)
		end)
	end

	local function moveDrag(c)
		local a = availableSize(gui)
		c = Vector2.new(math.clamp(c.X, 0, a.X), math.clamp(c.Y, 0, a.Y))
		dragTarget = c
		local edge = nearestEdge(c, a)
		if edge ~= targetEdge then
			targetEdge = edge
			showGhost(edge)
		end
	end

	local function snapTo(edge)
		local a = availableSize(gui)
		local changed = (edge ~= position)
		setPlacementVars(edge)
		placeNotifs(true)
		local c = snapCenter(edge, a)
		local tw = tween(bar, { Position = UDim2.fromOffset(c.X, c.Y) }, 0.45, Enum.EasingStyle.Quint)
		snapTween = tw
		tw.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed and snapTween == tw then
				snapTween = nil
				placeBar(edge)
			end
		end)
		-- panel muncul lagi setelah bar hampir sampai, bukan sebelum bar tiba di sisi barunya
		if reopenAfterDrag and dock._open then
			local my = snapToken
			task.delay(0.2, function()
				if my == snapToken and dock._open and not dragging then
					showPanel()
				end
			end)
		end
		reopenAfterDrag = false
		if changed then
			fire(opts.OnMoved, edge)
		end
	end

	local function endDrag()
		dragging = false
		lastDragEnd = os.clock()
		stopFollow()
		hideGhost()
		tween(barScale, { Scale = 1 }, 0.5, Enum.EasingStyle.Back)
		local edge = targetEdge or position
		targetEdge = nil
		snapTo(edge)
	end

	bar.InputBegan:Connect(beginPress)

	table.insert(dock._conns, UserInputService.InputChanged:Connect(function(input)
		if not press or not isMove(input) then
			return
		end
		local pos = Vector2.new(input.Position.X, input.Position.Y)
		local delta = pos - press.start
		if not dragging then
			if delta.Magnitude < (M.Touch and 12 or 6) then
				return
			end
			startDrag()
		end
		moveDrag(press.center + delta)
	end))

	table.insert(dock._conns, UserInputService.InputEnded:Connect(function(input)
		if not press or not isPointer(input) then
			return
		end
		press = nil
		if dragging then
			endDrag()
		end
	end))

	----------------------------------------------------------------
	-- Render tile
	----------------------------------------------------------------

	local tileMap = {} -- [tab | "more"] = { btn, icon, st, scale, ... }

	local function newTile(key, iconName, fallbackText, onClick)
		local st = { active = false }
		local b = create("TextButton", {
			Size = UDim2.fromOffset(T, T),
			Text = "",
			AutoButtonColor = false,
			Parent = bar,
		}, { corner(math.floor(T * 0.3)) })
		bind(dock, b, "BackgroundColor3", function(t)
			return st.active and activeColor(t) or t.Element
		end)
		local ic = makeIcon(dock, b, iconName, M.Icon, function(t)
			return st.active and t.Accent or t.SubText
		end)
		if ic then
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
		else
			b.Text = fallbackText
			b.FontFace = fontFace(dock, "Bold")
			b.TextSize = M.Text + 2
			bind(dock, b, "TextColor3", function(t)
				return st.active and t.Accent or t.SubText
			end)
		end

		-- tekan = mengecil, lepas = membal kembali; hover = warna menyala halus
		local sc = create("UIScale", { Scale = 1, Parent = b })
		local function release()
			tween(sc, { Scale = 1 }, 0.42, Enum.EasingStyle.Back)
		end
		b.MouseButton1Down:Connect(function()
			tween(sc, { Scale = 0.88 }, 0.1, Enum.EasingStyle.Quad)
		end)
		b.MouseButton1Up:Connect(release)
		b.MouseEnter:Connect(function()
			if not st.active then
				tween(b, { BackgroundColor3 = dock.Theme.Stroke })
			end
		end)
		b.MouseLeave:Connect(function()
			release()
			tween(b, { BackgroundColor3 = st.active and activeColor(dock.Theme) or dock.Theme.Element })
		end)
		b.InputBegan:Connect(beginPress)
		b.MouseButton1Click:Connect(function()
			if blockedByDrag() then
				return
			end
			onClick()
		end)
		return { key = key, btn = b, icon = ic, st = st, scale = sc, iconName = iconName }
	end

	local function setTileActive(e, active)
		if e.st.active == active then
			return
		end
		e.st.active = active
		local th = dock.Theme
		tween(e.btn, { BackgroundColor3 = active and activeColor(th) or th.Element }, 0.24)
		if e.icon then
			tween(e.icon, { ImageColor3 = active and th.Accent or th.SubText }, 0.24)
		else
			tween(e.btn, { TextColor3 = active and th.Accent or th.SubText }, 0.24)
		end
	end

	-- icon tile titik tiga berubah mengikuti tab di menu: cross-fade, bukan ganti mendadak
	local function setTileIcon(e, iconName)
		if e.iconName == iconName then
			return
		end
		e.iconName = iconName
		local old = e.icon
		local ic = makeIcon(dock, e.btn, iconName, M.Icon, function(t)
			return e.st.active and t.Accent or t.SubText
		end)
		if ic then
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
			ic.ImageTransparency = 1
			tween(ic, { ImageTransparency = 0 }, 0.22)
		end
		if old then
			tween(old, { ImageTransparency = 1 }, 0.16).Completed:Connect(function()
				old:Destroy()
			end)
		end
		e.icon = ic
	end

	-- badge titik tiga kecil: penanda tile ini masih membuka menu (muncul/hilang dengan pop)
	local function setBadge(e, on)
		if on and not e.badge then
			local bs = create("UIScale", { Scale = 0 })
			local badge = create("Frame", {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, 3, 1, 3),
				Size = UDim2.fromOffset(20, 11),
				ZIndex = 2,
				Parent = e.btn,
			}, {
				corner(6),
				stroke(dock, "Stroke"),
				bs,
				create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 2),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
			})
			bind(dock, badge, "BackgroundColor3", "Surface")
			for _ = 1, 3 do
				local dot = create("Frame", {
					Size = UDim2.fromOffset(3, 3),
					BorderSizePixel = 0,
					Parent = badge,
				}, { circle() })
				bind(dock, dot, "BackgroundColor3", "SubText")
			end
			tween(bs, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
			e.badge, e.badgeScale = badge, bs
		elseif not on and e.badge then
			local badge = e.badge
			tween(e.badgeScale, { Scale = 0 }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In).Completed:Connect(function()
				badge:Destroy()
			end)
			e.badge, e.badgeScale = nil, nil
		end
	end

	-- Sinkronkan tile dengan state. Tile dibuat sekali lalu dipakai terus; yang berubah cuma
	-- warna/icon (di-tween), jadi bar tidak berkedip tiap panel dibuka, ditutup atau diganti.
	render = function()
		local n = #dock._tabs
		local overflow = n > maxVisible
		local shown = overflow and maxVisible or n
		local wanted = {}

		for i = 1, shown do
			local tab = dock._tabs[i]
			wanted[tab] = true
			local e = tileMap[tab]
			if not e then
				e = newTile(tab, tab._iconName, string.upper(string.sub(tab.Name, 1, 1)), function()
					if tileActive(tab) then
						closePanel()
					else
						openTab(tab)
					end
				end)
				tileMap[tab] = e
				e.st.active = tileActive(tab)
				e.btn.BackgroundColor3 = e.st.active and activeColor(dock.Theme) or dock.Theme.Element
				if e.icon then
					e.icon.ImageColor3 = e.st.active and dock.Theme.Accent or dock.Theme.SubText
				end
			end
			e.btn.LayoutOrder = i
			setTileActive(e, tileActive(tab))
		end

		if overflow then
			wanted.more = true
			local activeIdx = dock._active and table.find(dock._tabs, dock._active)
			local inOverflow = dock._open and activeIdx and activeIdx > maxVisible
			local iconName = inOverflow and dock._active._iconName or (opts.MoreIcon or "ellipsis")
			local e = tileMap.more
			if not e then
				e = newTile("more", iconName, "...", function()
					if popupOpen then
						closePopup()
					else
						openPopup()
					end
				end)
				tileMap.more = e
			end
			e.btn.LayoutOrder = shown + 1
			setTileIcon(e, iconName)
			setTileActive(e, (inOverflow or popupOpen) and true or false)
			setBadge(e, inOverflow and true or false)
		end

		for key, e in pairs(tileMap) do
			if not wanted[key] then
				tileMap[key] = nil
				e.btn:Destroy()
			end
		end

		dock._tiles = {}
		for _, e in pairs(tileMap) do
			table.insert(dock._tiles, e.btn)
		end
	end
	dock._render = render

	catcher.MouseButton1Click:Connect(closePopup)
	closeBtn.MouseButton1Click:Connect(closePanel)

	function dock:Open(tab)
		openTab(tab)
	end
	function dock:Close()
		closePanel()
	end
	function dock:GetPosition()
		return position
	end
	function dock:SetPosition(edge)
		if edge ~= "Left" and edge ~= "Right" and edge ~= "Top" and edge ~= "Bottom" then
			return
		end
		closePopup()
		setPlacementVars(edge)
		placeBar(edge)
		placeNotifs(true)
		if dock._open then
			showPanel()
		end
	end
	function dock:Toggle(v)
		if v == nil then
			v = not gui.Enabled
		end
		gui.Enabled = v
	end

	-- Drag panel lewat header
	local pDragging, pDragStart, pStartPos = false, nil, nil
	header.InputBegan:Connect(function(input)
		if isPointer(input) then
			pDragging = true
			pDragStart = input.Position
			pStartPos = panel.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					pDragging = false
				end
			end)
		end
	end)
	table.insert(dock._conns, UserInputService.InputChanged:Connect(function(input)
		if pDragging and isMove(input) then
			local d = input.Position - pDragStart
			panel.Position = UDim2.new(
				pStartPos.X.Scale, pStartPos.X.Offset + d.X,
				pStartPos.Y.Scale, pStartPos.Y.Offset + d.Y
			)
		end
	end))

	-- Layar berubah (rotate, resize): refit panel, tutup popup
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if panel.Visible and not dragging then
			local w, h = panelDims()
			panel.Size = UDim2.fromOffset(w, h)
			panel.Position = basePos
		end
		closePopup()
	end)

	if opts.ToggleKey then
		table.insert(dock._conns, UserInputService.InputBegan:Connect(function(input, processed)
			if not processed and input.KeyCode == opts.ToggleKey then
				gui.Enabled = not gui.Enabled
			end
		end))
	end

	----------------------------------------------------------------
	-- Background gambar: rbxassetid://ID, angka ID, atau URL (executor)
	----------------------------------------------------------------

	local SCALE_TYPES = {
		Crop = Enum.ScaleType.Crop,
		Fit = Enum.ScaleType.Fit,
		Stretch = Enum.ScaleType.Stretch,
		Tile = Enum.ScaleType.Tile,
	}
	local bgImages, bgConns, bgToken = {}, {}, 0

	local function clearBgImages()
		for _, c in ipairs(bgConns) do
			c:Disconnect()
		end
		bgConns = {}
		for _, img in ipairs(bgImages) do
			tween(img, { ImageTransparency = 1 }, 0.25, Enum.EasingStyle.Quad).Completed:Connect(function()
				img:Destroy()
			end)
		end
		bgImages = {}
	end

	local function paintBg(img, id, o)
		img.Image = id
		img.ScaleType = SCALE_TYPES[o.ScaleType or "Crop"] or Enum.ScaleType.Crop
		if o.ScaleType == "Tile" then
			img.TileSize = UDim2.fromOffset(o.TileSize or 128, o.TileSize or 128)
		end
		if o.Color then
			img.ImageColor3 = o.Color
		end
		tween(img, { ImageTransparency = o.Transparency or 0.35 }, 0.45, Enum.EasingStyle.Quad)
	end

	-- dock:SetBackground("rbxassetid://123")  |  dock:SetBackground(123)  |  dock:SetBackground("https://.../a.png")
	-- dock:SetBackground({ Image = ..., Transparency = 0.3, ScaleType = "Crop"|"Fit"|"Stretch"|"Tile",
	--                      Target = "Panel"|"Bar"|"Both", Color = Color3 })
	-- Image harus Image asset (bukan Decal id). URL: png/jpg, butuh request + writefile + getcustomasset.
	function dock:SetBackground(src, o)
		if type(src) == "table" then
			o, src = src, src.Image
		end
		o = o or {}
		if src == nil or src == "" then
			return dock:ClearBackground()
		end
		bgToken = bgToken + 1
		local my = bgToken
		task.spawn(function()
			local id = Library:ResolveImage(src)
			if my ~= bgToken or not gui.Parent then
				return
			end
			if id == "" then
				warn("[NexUI] Background tidak bisa dimuat: " .. tostring(src)
					.. " (URL butuh executor dengan request + writefile + getcustomasset)")
				return
			end
			clearBgImages()
			local target = o.Target or "Panel"

			if target == "Panel" or target == "Both" then
				local img = create("ImageLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ImageTransparency = 1,
					ZIndex = 0,
					Parent = panel,
				}, { corner(R.Panel) })
				paintBg(img, id, o)
				table.insert(bgImages, img)
				tween(header, { BackgroundTransparency = 0.3 }, 0.3)
			end

			if target == "Bar" or target == "Both" then
				-- bar memakai UIListLayout, jadi gambar dibuat sebagai saudara yang mengikuti posisi/ukuran bar
				local img = create("ImageLabel", {
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 29,
					Parent = gui,
				}, { corner(R.Bar) })
				local function sync()
					local p = bar.AbsolutePosition - guiOrigin(gui)
					img.Position = UDim2.fromOffset(p.X, p.Y)
					img.Size = UDim2.fromOffset(bar.AbsoluteSize.X, bar.AbsoluteSize.Y)
				end
				sync()
				table.insert(bgConns, bar:GetPropertyChangedSignal("AbsolutePosition"):Connect(sync))
				table.insert(bgConns, bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync))
				paintBg(img, id, o)
				table.insert(bgImages, img)
				tween(bar, { BackgroundTransparency = 1 }, 0.3)
			end
		end)
	end

	function dock:ClearBackground()
		bgToken = bgToken + 1
		clearBgImages()
		tween(header, { BackgroundTransparency = 0 }, 0.3)
		tween(bar, { BackgroundTransparency = 0 }, 0.3)
	end

	setupDockExtras(dock, { gui = gui, panel = panel, header = header, pages = pages, HH = HH, M = M, title = title }, opts)

	render()
	return dock
end

-- Dock adalah UI utama NexUI. Library:Create dan Library:CreateWindow hanya nama lain:
-- skrip lama yang memakai CreateWindow({ Name, Title, Size, ... }) otomatis mendapat Dock.
function Library:Create(opts)
	return Library:CreateDock(opts)
end

function Library:CreateWindow(opts)
	opts = table.clone(opts or {})
	opts.PanelSize = opts.PanelSize or opts.Size
	return Library:CreateDock(opts)
end
end

local ORDER = { "Core/Services", "Core/State", "Core/Themes", "Core/Metrics", "Core/Util", "Core/Motion", "Core/Gui", "Core/Theme", "Core/Icons", "Elements/Base", "Elements/Label", "Elements/Paragraph", "Elements/Button", "Elements/Toggle", "Elements/Slider", "Elements/TextBox", "Elements/Dropdown", "Elements/ColorSwatches", "Elements/AccentPicker", "Elements/ThemeControls", "Core/Pointer", "Elements/Divider", "Elements/Keybind", "Elements/MultiDropdown", "Elements/ColorPicker", "Elements/Stepper", "Elements/Progress", "Core/Filesystem", "Core/Registry", "Core/Images", "Elements/Space", "Elements/Code", "Elements/Image", "Elements/Tag", "Elements/Popup", "Elements/TabSection", "Components/Dialog", "Core/Config", "Elements/ConfigManager", "Core/Hints", "Components/Tab", "Components/Notify", "Components/Dashes", "Components/DockExtras", "Components/Dock" }
local NX = {}
for _, name in ipairs(ORDER) do
	MODULES[name](NX)
end

pcall(function()
	getgenv().NexUI = NX.Library
end)

return NX.Library
