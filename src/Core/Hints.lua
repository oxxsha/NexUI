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
