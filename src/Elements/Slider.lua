-- NexUI | Elements/Slider | AddSlider.
local NX = ...

local Elements, UserInputService, bind, circle = NX.Elements, NX.UserInputService, NX.bind, NX.circle
local create, fire, isMove, isPointer = NX.create, NX.fire, NX.isMove, NX.isPointer
local label, newRow, stroke, tween = NX.label, NX.newRow, NX.stroke, NX.tween

function Elements:AddSlider(o)
	o = o or {}
	local W = self.Window
	local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
	local row = newRow(self, W.Metrics.Row + 14)
	label(W, {
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(0.6, -14, 0, 20),
		Text = o.Name or "Slider",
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
	local thumb = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(245, 245, 250),
		ZIndex = 3,
		Parent = fill,
	}, { circle(), stroke(W, "Stroke") })

	local value = min
	local obj = {}
	function obj:Set(v, silent)
		v = math.clamp(math.floor(v / inc + 0.5) * inc, min, max)
		value = v
		local frac = (max == min) and 0 or (v - min) / (max - min)
		tween(fill, { Size = UDim2.fromScale(frac, 1) }, 0.08)
		valueLabel.Text = tostring(math.floor(v * 1000 + 0.5) / 1000) .. (o.Suffix or "")
		if not silent then
			fire(o.Callback, v)
		end
	end
	function obj:Get()
		return value
	end

	local dragging = false
	local scroller
	local function update(input)
		local frac = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		obj:Set(min + (max - min) * frac)
	end
	local function stopDrag()
		dragging = false
		W._uiDrag = false
		tween(thumb, { Size = UDim2.fromOffset(14, 14) }, 0.3, Enum.EasingStyle.Back)
		if scroller then
			scroller.ScrollingEnabled = true
			scroller = nil
		end
	end
	row.InputBegan:Connect(function(input)
		if isPointer(input) then
			dragging = true
			W._uiDrag = true
			tween(thumb, { Size = UDim2.fromOffset(20, 20) }, 0.25, Enum.EasingStyle.Back)
			-- cegah halaman ikut scroll saat slider digeser (penting di HP)
			scroller = row:FindFirstAncestorWhichIsA("ScrollingFrame")
			if scroller then
				scroller.ScrollingEnabled = false
			end
			update(input)
		end
	end)
	table.insert(W._conns, UserInputService.InputChanged:Connect(function(input)
		if dragging and isMove(input) then
			update(input)
		end
	end))
	table.insert(W._conns, UserInputService.InputEnded:Connect(function(input)
		if isPointer(input) and dragging then
			stopDrag()
		end
	end))

	obj:Set(o.Default or min, true)
	return obj
end
