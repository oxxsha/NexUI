-- NexUI | Components/Dialog | Dialog modal: Window:Dialog / Dock:Dialog / section:Dialog.
local NX = ...

local Elements, R, Themable, availableSize = NX.Elements, NX.R, NX.Themable, NX.availableSize
local bind, corner, create, fire = NX.bind, NX.corner, NX.create, NX.fire
local fontFace, label, padding, stroke = NX.fontFace, NX.label, NX.padding, NX.stroke
local tween = NX.tween

function Themable:Dialog(o)
	o = o or {}
	local gui = self._gui
	local owner = self
	local avail = availableSize(gui)
	local dim = create("TextButton", {
		Name = "NexDialog",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 80,
		Parent = gui,
	})
	local scale = create("UIScale", { Scale = 0.9 })
	local card = create("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.min(o.Width or 320, avail.X - 32), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		GroupTransparency = 1,
		Active = true,
		ZIndex = 81,
		Parent = dim,
	}, {
		corner(R.Panel),
		stroke(owner, "Stroke"),
		padding(16),
		scale,
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	bind(owner, card, "BackgroundColor3", "Surface")

	label(owner, {
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = 1,
		Text = o.Title or "Dialog",
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	}, "Bold", "Text")
	label(owner, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Text = o.Content or "",
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = card,
	}, "Regular", "SubText")

	local btnRow = create("Frame", {
		Size = UDim2.new(1, 0, 0, owner.Metrics.Row - 6),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Parent = card,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local closed = false
	local d = {}
	function d:Close()
		if closed then
			return
		end
		closed = true
		tween(dim, { BackgroundTransparency = 1 }, 0.18)
		tween(card, { GroupTransparency = 1 }, 0.15)
		tween(scale, { Scale = 0.94 }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.2, function()
			dim:Destroy()
		end)
	end

	local list = o.Buttons or { { Name = "OK" } }
	for i, b in ipairs(list) do
		local primary = (i == #list)
		local btn = create("TextButton", {
			Size = UDim2.fromOffset(0, owner.Metrics.Row - 8),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = i,
			AutoButtonColor = false,
			Text = b.Name or "OK",
			FontFace = fontFace(owner, "Bold"),
			TextSize = owner.Metrics.Text,
			Parent = btnRow,
		}, { corner(R.Item - 1), create("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }) })
		if primary then
			bind(owner, btn, "BackgroundColor3", "Accent")
			btn.TextColor3 = Color3.new(1, 1, 1)
		else
			bind(owner, btn, "BackgroundColor3", "Element")
			bind(owner, btn, "TextColor3", "Text")
		end
		btn.MouseButton1Down:Connect(function()
			tween(btn, { BackgroundTransparency = 0.25 }, 0.08)
		end)
		btn.MouseButton1Up:Connect(function()
			tween(btn, { BackgroundTransparency = 0 }, 0.2)
		end)
		btn.MouseButton1Click:Connect(function()
			d:Close()
			fire(b.Callback)
		end)
	end

	if o.CloseOnOutside ~= false then
		dim.MouseButton1Click:Connect(function()
			d:Close()
		end)
	end
	tween(dim, { BackgroundTransparency = 0.5 }, 0.2)
	tween(card, { GroupTransparency = 0 }, 0.2)
	tween(scale, { Scale = 1 }, 0.32, Enum.EasingStyle.Back)
	return d
end

function Elements:Dialog(o)
	return self.Window:Dialog(o)
end
