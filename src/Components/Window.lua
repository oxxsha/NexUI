-- NexUI | Components/Window | Window: sidebar tab + panel.
local NX = ...

local Library, R, Tab, Themable = NX.Library, NX.R, NX.Tab, NX.Themable
local UserInputService, availableSize, bind, claim = NX.UserInputService, NX.availableSize, NX.bind, NX.claim
local corner, create, fontFace, getMetrics = NX.corner, NX.create, NX.fontFace, NX.getMetrics
local initTheme, isMove, isPointer, label = NX.initTheme, NX.isMove, NX.isPointer, NX.label
local makeIcon, newPage, newScreenGui, padding = NX.makeIcon, NX.newPage, NX.newScreenGui, NX.padding
local stroke, tween = NX.stroke, NX.tween

local Window = {}
Window.__index = Window
for k, v in pairs(Themable) do
	Window[k] = v
end
Window.Notify = NX.notify

function Window:_relayout()
	if not self._size then
		return
	end
	local compact = self._size.X < 420
	local sw = compact and 60 or self._sidebarWidth
	self._sidebar.Size = UDim2.new(0, sw, 1, 0)
	self._pages.Position = UDim2.fromOffset(sw, 0)
	self._pages.Size = UDim2.new(1, -sw, 1, 0)
	for _, t in ipairs(self._tabs) do
		t._label.Visible = (not compact) or (t._icon == nil)
		if t._icon then
			t._icon.AnchorPoint = compact and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5)
			t._icon.Position = compact and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 10, 0.5, 0)
		end
	end
end

function Window:_select(tab)
	local theme = self.Theme
	self._active = tab
	for _, t in ipairs(self._tabs) do
		local active = (t == tab)
		if active then
			if not t._page.Visible then
				t._page.Position = UDim2.fromOffset(0, 12)
				t._page.Visible = true
				tween(t._page, { Position = UDim2.fromOffset(0, 0) }, 0.4, Enum.EasingStyle.Quint)
			end
		else
			t._page.Visible = false
		end
		tween(t._btn, { BackgroundTransparency = active and 0 or 1 })
		tween(t._label, { TextColor3 = active and theme.Text or theme.SubText })
		if t._icon then
			tween(t._icon, { ImageColor3 = active and theme.Accent or theme.SubText })
		end
	end
end

function Window:AddTab(name, icon)
	local M = self.Metrics
	local tab = setmetatable({
		Window = self,
		Name = name,
		_order = 0,
	}, Tab)

	local btn = create("TextButton", {
		Size = UDim2.new(1, 0, 0, M.Tab),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = #self._tabs + 1,
		Parent = self._sidebar,
	}, { corner(R.Item) })
	bind(self, btn, "BackgroundColor3", "Element")

	local ic = makeIcon(self, btn, icon, M.Icon, function(t)
		return (self._active == tab) and t.Accent or t.SubText
	end)
	if ic then
		ic.AnchorPoint = Vector2.new(0, 0.5)
		ic.Position = UDim2.new(0, 10, 0.5, 0)
	end
	local lbl = label(self, {
		Position = UDim2.fromOffset(ic and 40 or 12, 0),
		Size = UDim2.new(1, -(ic and 44 or 16), 1, 0),
		Text = name,
		TextSize = M.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = btn,
	}, "Medium", function(t)
		return (self._active == tab) and t.Text or t.SubText
	end)
	local page = newPage(self, self._pages)

	tab._btn = btn
	tab._label = lbl
	tab._icon = ic
	tab._page = page
	tab.Container = page

	table.insert(self._tabs, tab)
	btn.MouseButton1Click:Connect(function()
		self:_select(tab)
	end)
	if #self._tabs == 1 then
		self:_select(tab)
	end
	self:_relayout()
	return tab
end

function Window:Toggle(v)
	local gui = self._gui
	if v == nil then
		v = not gui.Enabled
	end
	local sc = self._scale
	if not sc then
		gui.Enabled = v
		return
	end
	self._visible = v
	if v then
		gui.Enabled = true
		sc.Scale = 0.92
		tween(sc, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
	else
		tween(sc, { Scale = 0.92 }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.16, function()
			if not self._visible and gui.Parent then
				gui.Enabled = false
			end
		end)
	end
end

function Window:Destroy()
	for _, c in ipairs(self._conns) do
		c:Disconnect()
	end
	for _, g in ipairs(self._extraGuis or {}) do
		g:Destroy()
	end
	self._gui:Destroy()
end

function Library:CreateWindow(opts)
	opts = opts or {}

	local M = getMetrics()
	local baseSize = opts.Size or UDim2.fromOffset(560, 380)
	local baseW, baseH = baseSize.X.Offset, baseSize.Y.Offset
	local TOP = M.Touch and 46 or 42

	local win = setmetatable({
		Metrics = M,
		_tabs = {},
		_conns = {},
		_sidebarWidth = opts.SidebarWidth or 160,
	}, Window)
	initTheme(win, opts)
	claim(opts.Name or "NexUI", win)

	local gui = newScreenGui(opts.Name or "NexUI", opts.DisplayOrder)
	win._gui = gui

	local main = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(baseW, baseH),
		ClipsDescendants = true,
		Parent = gui,
	}, { corner(R.Window), stroke(win, "Stroke") })
	bind(win, main, "BackgroundColor3", "Background")
	win._main = main
	win._visible = true
	win._scale = create("UIScale", { Scale = 1, Parent = main })

	-- Top bar
	local top = create("Frame", {
		Size = UDim2.new(1, 0, 0, TOP),
		BorderSizePixel = 0,
		Parent = main,
	})
	bind(win, top, "BackgroundColor3", "Surface")
	local topLine = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = top,
	})
	bind(win, topLine, "BackgroundColor3", "Stroke")

	local titleIcon = makeIcon(win, top, opts.Icon, 20, "Accent")
	if titleIcon then
		titleIcon.AnchorPoint = Vector2.new(0, 0.5)
		titleIcon.Position = UDim2.new(0, 14, 0.5, 0)
	end
	label(win, {
		Position = UDim2.fromOffset(titleIcon and 44 or 16, 0),
		Size = UDim2.new(1, -(titleIcon and 44 or 16) - 56, 1, 0),
		Text = opts.Title or "NexUI",
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = top,
	}, "Bold", "Text")

	local function topButton(iconName, fallback, xOffset, cb)
		local size = M.Touch and 36 or 28
		local b = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, xOffset, 0.5, 0),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Parent = top,
		}, { corner(R.Item - 2) })
		bind(win, b, "BackgroundColor3", "Element")
		local ic = makeIcon(win, b, iconName, 16, "SubText")
		if ic then
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
		else
			b.Text = fallback
			b.FontFace = fontFace(win, "Bold")
			b.TextSize = 14
			bind(win, b, "TextColor3", "SubText")
		end
		b.MouseEnter:Connect(function()
			tween(b, { BackgroundTransparency = 0 })
		end)
		b.MouseLeave:Connect(function()
			tween(b, { BackgroundTransparency = 1 })
		end)
		b.MouseButton1Click:Connect(cb)
	end

	local body = create("Frame", {
		Position = UDim2.fromOffset(0, TOP),
		Size = UDim2.new(1, 0, 1, -TOP),
		BackgroundTransparency = 1,
		Parent = main,
	})

	topButton("x", "X", -8, function()
		win:Destroy()
	end)

	-- Sidebar + pages
	win._sidebar = create("ScrollingFrame", {
		Size = UDim2.new(0, win._sidebarWidth, 1, 0),
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = body,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
		padding(8),
	})
	bind(win, win._sidebar, "BackgroundColor3", "Surface")
	win._pages = create("Frame", {
		Position = UDim2.fromOffset(win._sidebarWidth, 0),
		Size = UDim2.new(1, -win._sidebarWidth, 1, 0),
		BackgroundTransparency = 1,
		Parent = body,
	})

	-- Notifikasi
	win._notifHolder = create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(280, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gui,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 8),
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	-- Auto-fit ke layar
	local function applySize()
		local a = availableSize(gui)
		local w = math.max(math.min(baseW, a.X - 24), 280)
		local h = math.max(math.min(baseH, a.Y - 24), 200)
		win._size = Vector2.new(w, h)
		main.Size = UDim2.fromOffset(w, h)
		win:_relayout()
	end
	applySize()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(applySize)

	-- Dragging
	local dragging, dragStart, startPos = false, nil, nil
	top.InputBegan:Connect(function(input)
		if isPointer(input) then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	table.insert(win._conns, UserInputService.InputChanged:Connect(function(input)
		if dragging and isMove(input) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end))

	-- Toggle key (PC)
	local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
	if type(toggleKey) == "string" then
		toggleKey = Enum.KeyCode[toggleKey]
	end
	table.insert(win._conns, UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == toggleKey then
			win:Toggle()
		end
	end))

	return win
end

NX.Window = Window
