-- NexUI | Elements/ColorPicker | AddColorPicker.
local NX = ...

local Elements, R, UserInputService, bind = NX.Elements, NX.R, NX.UserInputService, NX.bind
local circle, corner, create, fire = NX.circle, NX.corner, NX.create, NX.fire
local fontFace, isMove, isPointer, makeIcon = NX.fontFace, NX.isMove, NX.isPointer, NX.makeIcon
local newRow, parseHex, pointerPos, rowLabel = NX.newRow, NX.parseHex, NX.pointerPos, NX.rowLabel
local stroke, toHex, tween = NX.stroke, NX.toHex, NX.tween

-- Color picker penuh: kotak saturation/value, bar hue, dan input hex.
-- Klik baris untuk buka/tutup. Callback(color) dipanggil live saat digeser.
function Elements:AddColorPicker(o)
	o = o or {}
	local W = self.Window
	local HEAD = W.Metrics.Row
	local PAD, SV_H, HUE_H, HEX_H, GAP = 12, 96, 14, 28, 10
	local FULL = HEAD + PAD + SV_H + GAP + HUE_H + GAP + HEX_H + PAD

	local row = newRow(self, HEAD)
	row.ClipsDescendants = true
	rowLabel(self, row, o.Name or "Color", 90)

	local color = (typeof(o.Default) == "Color3") and o.Default or W.Theme.Accent
	local h, s, v = color:ToHSV()

	local preview = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -38, 0, HEAD / 2),
		Size = UDim2.fromOffset(32, 20),
		BackgroundColor3 = color,
		Parent = row,
	}, { corner(6), stroke(W, "Stroke") })
	local arrow = makeIcon(W, row, "chevron-down", 16, "SubText")
	if arrow then
		arrow.AnchorPoint = Vector2.new(0.5, 0.5)
		arrow.Position = UDim2.new(1, -20, 0, HEAD / 2)
	end
	local head = create("TextButton", {
		Size = UDim2.new(1, 0, 0, HEAD),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})

	local body = create("Frame", {
		Position = UDim2.fromOffset(0, HEAD),
		Size = UDim2.new(1, 0, 0, FULL - HEAD),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = row,
	})

	-- Kotak saturation (kiri -> kanan) x value (atas -> bawah)
	local sv = create("Frame", {
		Position = UDim2.fromOffset(PAD, PAD),
		Size = UDim2.new(1, -PAD * 2, 0, SV_H),
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		BorderSizePixel = 0,
		Parent = body,
	}, { corner(8) })
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = sv,
	}, {
		corner(8),
		create("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
	})
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Parent = sv,
	}, {
		corner(8),
		create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
	})
	local svCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = sv,
	}, {
		circle(),
		create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
	})

	-- Bar hue
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
	end
	local hue = create("Frame", {
		Position = UDim2.fromOffset(PAD, PAD + SV_H + GAP),
		Size = UDim2.new(1, -PAD * 2, 0, HUE_H),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = body,
	}, {
		circle(),
		create("UIGradient", { Color = ColorSequence.new(keys) }),
	})
	local hueCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(HUE_H + 6, HUE_H + 6),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = hue,
	}, {
		circle(),
		create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
	})

	-- Input hex
	local hex = create("TextBox", {
		Position = UDim2.fromOffset(PAD, PAD + SV_H + GAP + HUE_H + GAP),
		Size = UDim2.new(1, -PAD * 2, 0, HEX_H),
		FontFace = fontFace(W, "Regular"),
		Text = toHex(color),
		PlaceholderText = "#RRGGBB",
		TextSize = W.Metrics.Text - 1,
		ClearTextOnFocus = false,
		Parent = body,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, hex, "BackgroundColor3", "Background")
	bind(W, hex, "TextColor3", "Text")
	bind(W, hex, "PlaceholderColor3", "SubText")

	local function refresh(silent)
		color = Color3.fromHSV(h, s, v)
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.fromScale(s, 1 - v)
		hueCursor.Position = UDim2.fromScale(h, 0.5)
		preview.BackgroundColor3 = color
		if not hex:IsFocused() then
			hex.Text = toHex(color)
		end
		if not silent then
			fire(o.Callback, color)
		end
	end

	-- Drag (sv atau hue)
	local drag, scroller
	local function update(input)
		local p = pointerPos(input)
		if drag == "sv" then
			s = math.clamp((p.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
			v = 1 - math.clamp((p.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
		elseif drag == "hue" then
			h = math.clamp((p.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 1)
		end
		refresh()
	end
	local function begin(mode, input)
		W._uiDrag = true
		drag = mode
		-- cegah halaman ikut scroll saat digeser (penting di HP)
		scroller = row:FindFirstAncestorWhichIsA("ScrollingFrame")
		if scroller then
			scroller.ScrollingEnabled = false
		end
		update(input)
	end
	local function stop()
		W._uiDrag = false
		drag = nil
		if scroller then
			scroller.ScrollingEnabled = true
			scroller = nil
		end
	end
	sv.InputBegan:Connect(function(input)
		if isPointer(input) then
			begin("sv", input)
		end
	end)
	hue.InputBegan:Connect(function(input)
		if isPointer(input) then
			begin("hue", input)
		end
	end)
	table.insert(W._conns, UserInputService.InputChanged:Connect(function(input)
		if drag and isMove(input) then
			update(input)
		end
	end))
	table.insert(W._conns, UserInputService.InputEnded:Connect(function(input)
		if drag and isPointer(input) then
			stop()
		end
	end))

	hex.FocusLost:Connect(function()
		local c = parseHex(hex.Text)
		if c then
			h, s, v = c:ToHSV()
			refresh()
		end
		hex.Text = toHex(color)
	end)

	-- Buka / tutup
	local open = false
	local function setOpen(val)
		open = val
		if val then
			body.Visible = true
		end
		tween(row, { Size = UDim2.new(1, 0, 0, val and FULL or HEAD) }, 0.18)
		if arrow then
			tween(arrow, { Rotation = val and 180 or 0 }, 0.18)
		end
		if not val then
			task.delay(0.2, function()
				if not open then
					body.Visible = false
				end
			end)
		end
	end
	head.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)

	local obj = {}
	function obj:Set(c, silent)
		if typeof(c) ~= "Color3" then
			return
		end
		h, s, v = c:ToHSV()
		refresh(silent)
	end
	function obj:Get()
		return color
	end
	function obj:SetOpen(val)
		setOpen(val and true or false)
	end

	refresh(true)
	return obj
end
