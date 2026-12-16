-- NexUI | Elements/MultiDropdown | AddMultiDropdown.
local NX = ...

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, label = NX.create, NX.fire, NX.fontFace, NX.label
local makeIcon, newRow, rowLabel, stroke = NX.makeIcon, NX.newRow, NX.rowLabel, NX.stroke
local tween = NX.tween

-- Dropdown dengan banyak pilihan. Callback(list) menerima array opsi terpilih
-- (urutannya mengikuti Options). Default = { "A", "B" }.
function Elements:AddMultiDropdown(o)
	o = o or {}
	local W = self.Window
	local HEAD, ITEM, MAXVISIBLE = W.Metrics.Row, W.Metrics.Item, 5
	local row = newRow(self, HEAD)
	row.ClipsDescendants = true
	rowLabel(self, row, o.Name or "Multi Dropdown", 176)

	local current = label(W, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -38, 0, 0),
		Size = UDim2.new(0, 126, 0, HEAD),
		Text = "",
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
	local selected = {} -- [opsi] = true
	local open = false
	local items = {} -- [opsi] = { btn, box, check }
	local obj = {}

	local function summary()
		local picked = {}
		for _, opt in ipairs(options) do
			if selected[opt] then
				table.insert(picked, tostring(opt))
			end
		end
		if #picked == 0 then
			return o.Placeholder or "Pilih..."
		elseif #picked <= 2 then
			return table.concat(picked, ", ")
		end
		return #picked .. " dipilih"
	end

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
		current.Text = summary()
		for opt, it in pairs(items) do
			local on = selected[opt] == true
			tween(it.box, { BackgroundColor3 = on and W.Theme.Accent or W.Theme.Element }, 0.12)
			if it.check then
				it.check.Visible = on
			end
		end
	end

	function obj:Get()
		local out = {}
		for _, opt in ipairs(options) do
			if selected[opt] then
				table.insert(out, opt)
			end
		end
		return out
	end
	-- values boleh array { "A", "B" } atau map { A = true, B = false }
	function obj:Set(values, silent)
		selected = {}
		for k, val in pairs(values or {}) do
			if type(k) == "number" then
				selected[val] = true
			elseif val then
				selected[k] = true
			end
		end
		paint()
		if not silent then
			fire(o.Callback, obj:Get())
		end
	end
	function obj:Refresh(newOptions)
		options = newOptions or {}
		for _, it in pairs(items) do
			it.btn:Destroy()
		end
		items = {}
		local valid = {}
		for _, opt in ipairs(options) do
			valid[opt] = true
		end
		for opt in pairs(selected) do
			if not valid[opt] then
				selected[opt] = nil
			end
		end
		for i, opt in ipairs(options) do
			local b = create("TextButton", {
				Size = UDim2.new(1, -12, 0, ITEM),
				LayoutOrder = i,
				AutoButtonColor = false,
				FontFace = fontFace(W, "Medium"),
				Text = tostring(opt),
				TextSize = W.Metrics.Text - 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = list,
			}, {
				corner(R.Item - 2),
				create("UIPadding", { PaddingLeft = UDim.new(0, 10) }),
			})
			bind(W, b, "BackgroundColor3", "Background")
			bind(W, b, "TextColor3", "Text")
			local box = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				Parent = b,
			}, { corner(5), stroke(W, "Stroke") })
			bind(W, box, "BackgroundColor3", function(t)
				return selected[opt] and t.Accent or t.Element
			end)
			local check = makeIcon(W, box, "check", 12, function()
				return Color3.new(1, 1, 1)
			end)
			if check then
				check.AnchorPoint = Vector2.new(0.5, 0.5)
				check.Position = UDim2.fromScale(0.5, 0.5)
				check.Visible = false
			end
			b.MouseButton1Click:Connect(function()
				selected[opt] = (not selected[opt]) or nil
				paint()
				fire(o.Callback, obj:Get())
			end)
			items[opt] = { btn = b, box = box, check = check }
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
	if o.Default then
		obj:Set(o.Default, true)
	end
	return obj
end
