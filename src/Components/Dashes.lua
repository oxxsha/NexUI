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
