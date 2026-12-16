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
