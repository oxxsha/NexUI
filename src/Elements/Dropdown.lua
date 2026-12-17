-- NexUI | Elements/Dropdown | AddDropdown.
local NX = ...

local pressable = NX.pressable

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, label = NX.create, NX.fire, NX.fontFace, NX.label
local makeIcon, newRow, rowLabel, tween = NX.makeIcon, NX.newRow, NX.rowLabel, NX.tween

function Elements:AddDropdown(o)
	o = o or {}
	local W = self.Window
	local HEAD, ITEM, MAXVISIBLE = W.Metrics.Row, W.Metrics.Item, 5
	local row = newRow(self, HEAD)
	row.ClipsDescendants = true
	rowLabel(self, row, o.Name or "Dropdown", 170)

	local current = label(W, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -38, 0, 0),
		Size = UDim2.new(0, 120, 0, HEAD),
		Text = "Pilih...",
		TextSize = W.Metrics.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	}, "Bold", "SubText")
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
	pressable(head, row, 0.985)
	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, HEAD),
		Size = UDim2.new(1, 0, 1, -HEAD),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = row,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 2),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	bind(W, list, "ScrollBarImageColor3", "Stroke")

	local options = o.Options or {}
	local selected
	local open = false
	local buttons = {}
	local obj = {}

	local function openHeight()
		return HEAD + math.min(#options, MAXVISIBLE) * (ITEM + 2) + 6
	end

	local function setOpen(v)
		open = v
		tween(row, { Size = UDim2.new(1, 0, 0, open and openHeight() or HEAD) }, 0.18)
		if arrow then
			tween(arrow, { Rotation = open and 180 or 0 }, 0.18)
		end
	end

	local function paint()
		for opt, b in pairs(buttons) do
			b.TextColor3 = (opt == selected) and W.Theme.Accent or W.Theme.Text
		end
	end

	function obj:Set(v, silent)
		selected = v
		current.Text = tostring(v)
		paint()
		if not silent then
			fire(o.Callback, v)
		end
	end
	function obj:Get()
		return selected
	end
	function obj:Refresh(newOptions)
		options = newOptions or {}
		for _, b in pairs(buttons) do
			b:Destroy()
		end
		buttons = {}
		for i, opt in ipairs(options) do
			local b = create("TextButton", {
				Size = UDim2.new(1, -12, 0, ITEM),
				LayoutOrder = i,
				AutoButtonColor = false,
				FontFace = fontFace(W, "Medium"),
				Text = tostring(opt),
				TextSize = W.Metrics.Text - 1,
				Parent = list,
			}, { corner(R.Item - 2) })
			bind(W, b, "BackgroundColor3", "Background")
			bind(W, b, "TextColor3", function(t)
				return (opt == selected) and t.Accent or t.Text
			end)
			b.MouseButton1Click:Connect(function()
				obj:Set(opt)
				setOpen(false)
			end)
			buttons[opt] = b
		end
		paint()
		if open then
			setOpen(true)
		end
	end

	head.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)
	obj:Refresh(options)
	if o.Default ~= nil then
		obj:Set(o.Default, true)
	end
	return obj
end
