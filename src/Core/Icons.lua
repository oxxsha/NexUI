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
