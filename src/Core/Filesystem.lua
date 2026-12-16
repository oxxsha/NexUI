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
