-- NexUI | Elements/ColorSwatches | AddColorSwatches.
local NX = ...

local Elements, bind, circle, create = NX.Elements, NX.bind, NX.circle, NX.create
local fire, newRow, rowLabel, tween = NX.fire, NX.newRow, NX.rowLabel, NX.tween

-- Baris swatch warna bulat (seperti "Accent" di gambar).
-- Colors = { Color3, ... }, Default = Color3 atau index.
function Elements:AddColorSwatches(o)
	o = o or {}
	local W = self.Window
	local colors = o.Colors or {}
	local sw = W.Metrics.Touch and 32 or 28
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Color", #colors * (sw + 6) + 18)
	local holder = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(0, sw),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = row,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
	})

	local items = {}
	local obj = {}
	for i, c in ipairs(colors) do
		local btn = create("TextButton", {
			Size = UDim2.fromOffset(sw, sw),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = i,
			Parent = holder,
		}, { circle() })
		local ring = create("UIStroke", {
			Thickness = 2,
			Transparency = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = btn,
		})
		bind(W, ring, "Color", "Text")
		create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(sw - 10, sw - 10),
			BackgroundColor3 = c,
			Parent = btn,
		}, { circle() })
		items[i] = { ring = ring }
		btn.MouseButton1Click:Connect(function()
			obj:Set(i)
		end)
	end

	function obj:Set(i, silent)
		for j, it in ipairs(items) do
			tween(it.ring, { Transparency = (j == i) and 0 or 1 }, 0.15)
		end
		if not silent and colors[i] then
			fire(o.Callback, colors[i], i)
		end
	end
	function obj:SetColor(c, silent)
		for j, col in ipairs(colors) do
			if col == c then
				obj:Set(j, silent)
				return
			end
		end
		obj:Set(0, silent)
	end

	if typeof(o.Default) == "Color3" then
		obj:SetColor(o.Default, true)
	elseif type(o.Default) == "number" then
		obj:Set(o.Default, true)
	end
	return obj
end
