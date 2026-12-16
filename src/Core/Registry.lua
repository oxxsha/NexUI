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
