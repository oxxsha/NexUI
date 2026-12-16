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
