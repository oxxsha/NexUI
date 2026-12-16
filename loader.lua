--[[
	NexUI loader (mode pengembangan): mengambil src/ per-file langsung dari GitHub,
	tanpa perlu build. Lebih lambat dari nexui.lua (satu request per modul),
	tapi selalu memuat source terbaru.

	local NexUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/oxxsha/NexUI/main/loader.lua"))()
]]

local BASE = "https://raw.githubusercontent.com/oxxsha/NexUI/main/src/"

local function get(path)
	return game:HttpGet(BASE .. path)
end

local NX = {}
for name in string.gmatch(get("modules.txt"), "[^\r\n]+") do
	if name ~= "" and string.sub(name, 1, 1) ~= "#" then
		local chunk, err = loadstring(get(name .. ".lua"), "=NexUI/" .. name)
		assert(chunk, err)
		chunk(NX)
	end
end

return NX.Library
