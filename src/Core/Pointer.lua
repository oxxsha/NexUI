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
