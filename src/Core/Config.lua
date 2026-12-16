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
