-- NexUI | Components/Dock | Dock: bar tile di tepi layar, panel, menu titik tiga, drag + snap.
local NX = ...

local RunService = NX.RunService

local Library, R, Tab, Themable = NX.Library, NX.R, NX.Tab, NX.Themable
local UserInputService, notify, activeColor, applyIcon = NX.UserInputService, NX.notify, NX.activeColor, NX.applyIcon
local availableSize, bind, buildDashes, circle = NX.availableSize, NX.bind, NX.buildDashes, NX.circle
local claim, corner, create, fire = NX.claim, NX.corner, NX.create, NX.fire
local fontFace, getMetrics, guiOrigin, initTheme = NX.fontFace, NX.getMetrics, NX.guiOrigin, NX.initTheme
local isMove, isPointer, label, makeIcon = NX.isMove, NX.isPointer, NX.label, NX.makeIcon
local newPage, newScreenGui, padding, stroke = NX.newPage, NX.newScreenGui, NX.padding, NX.stroke
local tween = NX.tween
local loadDockSettings, pressable, setupDockExtras = NX.loadDockSettings, NX.pressable, NX.setupDockExtras

local Dock = {}
Dock.__index = Dock
Dock.Notify = notify
for k, v in pairs(Themable) do
	Dock[k] = v
end

function Dock:AddTab(name, icon)
	local page = newPage(self, self._pages)
	local tab = setmetatable({
		Window = self,
		Container = page,
		Name = name,
		_iconName = icon,
		_page = page,
		_order = 0,
	}, Tab)
	table.insert(self._tabs, tab)
	self._render()
	return tab
end

function Dock:Destroy()
	for _, c in ipairs(self._conns) do
		c:Disconnect()
	end
	for _, g in ipairs(self._extraGuis or {}) do
		g:Destroy()
	end
	self._gui:Destroy()
end

function Library:CreateDock(opts)
	opts = loadDockSettings(table.clone(opts or {}))

	local M = getMetrics()
	local position = opts.Position or "Right"
	if position ~= "Left" and position ~= "Right" and position ~= "Top" then
		position = "Bottom"
	end
	local vertical = (position == "Left" or position == "Right")
	-- Default: 3 tab tampil + titik tiga (desktop dan phone). Panel di touch dibuat
	-- lebih ringkas (290x240). MaxVisible / PanelSize yang diisi manual menimpa default.
	local maxVisible = math.max(opts.MaxVisible or 3, 1)
	local margin, gap, pad = (M.Touch and 12 or 10), 8, 6
	local T = M.Tile
	local reach = margin + T + pad * 2 + gap -- jarak panel dari tepi layar
	local HH = M.Touch and 42 or 40 -- tinggi header panel
	local panelSize = opts.PanelSize
		or (M.Touch and UDim2.fromOffset(290, 240) or UDim2.fromOffset(320, 320))

	local dock = setmetatable({
		Metrics = M,
		_tabs = {},
		_conns = {},
		_tiles = {},
		_open = false,
		_active = nil,
		_closeOnMore = opts.CloseOnMore or false,
		_draggable = (opts.Draggable ~= false),
		_rowReg = setmetatable({}, { __mode = "k" }),
		_secReg = setmetatable({}, { __mode = "k" }),
	}, Dock)
	initTheme(dock, opts)
	claim(opts.Name or "NexDock", dock)

	local gui = newScreenGui(opts.Name or "NexDock", opts.DisplayOrder)
	dock._gui = gui

	-- Bar dock
	local barLayout = create("UIListLayout", {
		FillDirection = vertical and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, pad),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})
	local bar = create("Frame", {
		Name = "Dock",
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
		ZIndex = 30,
		Parent = gui,
	}, { corner(R.Bar), stroke(dock, "Stroke"), padding(pad), barLayout })
	bind(dock, bar, "BackgroundColor3", "Surface")
	local barScale = create("UIScale", { Scale = 1, Parent = bar })

	-- Panel konten (CanvasGroup supaya bisa fade)
	local panel = create("CanvasGroup", {
		Name = "Panel",
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 10,
		Parent = gui,
	}, { corner(R.Panel), stroke(dock, "Stroke") })
	bind(dock, panel, "BackgroundColor3", "Background")
	local panelScale = create("UIScale", { Scale = 1, Parent = panel })

	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, HH),
		BorderSizePixel = 0,
		Parent = panel,
	})
	bind(dock, header, "BackgroundColor3", "Surface")
	local headerLine = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = header,
	})
	bind(dock, headerLine, "BackgroundColor3", "Stroke")
	local headerIcon = create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(M.Icon, M.Icon),
		BackgroundTransparency = 1,
		Parent = header,
	})
	bind(dock, headerIcon, "ImageColor3", "Accent")
	local title = label(dock, {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -64, 1, 0),
		Text = "",
		TextSize = M.Text + 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	}, "Bold", "Text")
	local closeBtn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(M.Touch and 36 or 28, M.Touch and 36 or 28),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = header,
	}, { corner(R.Item - 2) })
	bind(dock, closeBtn, "BackgroundColor3", "Element")
	pressable(closeBtn, closeBtn, 0.85)
	closeBtn.MouseEnter:Connect(function()
		tween(closeBtn, { BackgroundTransparency = 0 })
	end)
	closeBtn.MouseLeave:Connect(function()
		tween(closeBtn, { BackgroundTransparency = 1 })
	end)
	local closeIcon = makeIcon(dock, closeBtn, "x", 16, "SubText")
	if closeIcon then
		closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		closeIcon.Position = UDim2.fromScale(0.5, 0.5)
	else
		closeBtn.Text = "X"
		closeBtn.FontFace = fontFace(dock, "Bold")
		closeBtn.TextSize = 14
		bind(dock, closeBtn, "TextColor3", "SubText")
	end

	dock._pages = create("CanvasGroup", {
		Position = UDim2.fromOffset(0, HH),
		Size = UDim2.new(1, 0, 1, -HH),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	local pages = dock._pages
	local dim = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 50,
		Parent = panel,
	})

	-- Ghost snap (garis putus-putus)
	local ghostHolder = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 25,
		Parent = gui,
	})

	-- Popup overflow + penangkap klik di luar popup
	local catcher = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 20,
		Parent = gui,
	})
	local popup = create("CanvasGroup", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromOffset(M.Touch and 170 or 160, 0),
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 40,
		Parent = gui,
	}, {
		corner(R.Popup),
		stroke(dock, "Stroke"),
		padding(6),
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	bind(dock, popup, "BackgroundColor3", "Surface")
	local popupScale = create("UIScale", { Scale = 1, Parent = popup })

	-- Notifikasi (pojok kanan atas supaya tidak bentrok dengan dock)
	dock._notifHolder = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.fromOffset(280, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gui,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	----------------------------------------------------------------
	-- Penempatan (Left/Right/Top/Bottom)
	----------------------------------------------------------------

	local anchor, basePos, slide

	local function offsetPos(u, v)
		return UDim2.new(u.X.Scale, u.X.Offset + v.X, u.Y.Scale, u.Y.Offset + v.Y)
	end

	-- Variabel yang bergantung pada sisi: orientasi bar + titik awal panel.
	local function setPlacementVars(edge)
		position = edge
		vertical = (edge == "Left" or edge == "Right")
		barLayout.FillDirection = vertical and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
		if edge == "Right" then
			anchor, basePos, slide = Vector2.new(1, 0.5), UDim2.new(1, -reach, 0.5, 0), Vector2.new(16, 0)
		elseif edge == "Left" then
			anchor, basePos, slide = Vector2.new(0, 0.5), UDim2.new(0, reach, 0.5, 0), Vector2.new(-16, 0)
		elseif edge == "Top" then
			anchor, basePos, slide = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, reach), Vector2.new(0, -16)
		else
			anchor, basePos, slide = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -reach), Vector2.new(0, 16)
		end
		panel.AnchorPoint = anchor
	end

	-- Posisi akhir bar (pakai anchor + scale supaya ikut resize layar).
	local function placeBar(edge)
		if edge == "Right" then
			bar.AnchorPoint = Vector2.new(1, 0.5)
			bar.Position = UDim2.new(1, -margin, 0.5, 0)
		elseif edge == "Left" then
			bar.AnchorPoint = Vector2.new(0, 0.5)
			bar.Position = UDim2.new(0, margin, 0.5, 0)
		elseif edge == "Top" then
			bar.AnchorPoint = Vector2.new(0.5, 0)
			bar.Position = UDim2.new(0.5, 0, 0, margin)
		else
			bar.AnchorPoint = Vector2.new(0.5, 1)
			bar.Position = UDim2.new(0.5, 0, 1, -margin)
		end
	end

	setPlacementVars(position)
	placeBar(position)

	-- Ukuran bar dihitung manual supaya ghost tahu ukuran di orientasi lain.
	local function tileCount()
		local n = #dock._tabs
		if n > maxVisible then
			return maxVisible + 1
		end
		return math.max(n, 1)
	end

	local function barDims(isVertical)
		local n = tileCount()
		local len = n * T + (n - 1) * pad + 2 * pad
		local thick = T + 2 * pad
		if isVertical then
			return Vector2.new(thick, len)
		end
		return Vector2.new(len, thick)
	end

	local function snapCenter(edge, a)
		local d = barDims(edge == "Left" or edge == "Right")
		if edge == "Right" then
			return Vector2.new(a.X - margin - d.X / 2, a.Y / 2)
		elseif edge == "Left" then
			return Vector2.new(margin + d.X / 2, a.Y / 2)
		elseif edge == "Top" then
			return Vector2.new(a.X / 2, margin + d.Y / 2)
		end
		return Vector2.new(a.X / 2, a.Y - margin - d.Y / 2)
	end

	local function nearestEdge(c, a)
		local best, bestD = "Bottom", math.huge
		local cand = { Left = c.X, Right = a.X - c.X, Top = c.Y, Bottom = a.Y - c.Y }
		for edge, d in pairs(cand) do
			if d < bestD then
				best, bestD = edge, d
			end
		end
		return best
	end

	local ghosts = {}
	local function ghostFor(isVertical, dims)
		local g = ghosts[isVertical]
		if g and g.w == dims.X and g.h == dims.Y then
			return g.frame
		end
		if g then
			g.frame:Destroy()
		end
		local f = create("CanvasGroup", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(dims.X, dims.Y),
			BackgroundTransparency = 1,
			GroupTransparency = 1,
			Visible = false,
			Parent = ghostHolder,
		})
		buildDashes(dock, f, dims.X, dims.Y, R.Bar)
		ghosts[isVertical] = { frame = f, w = dims.X, h = dims.Y }
		return f
	end

	local function fadeOutGhost(f, t)
		tween(f, { GroupTransparency = 1 }, t, Enum.EasingStyle.Quad).Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed then
				f.Visible = false
			end
		end)
	end

	-- Ghost muncul dengan fade. Pindah ke sisi lain dengan orientasi sama = meluncur,
	-- orientasi beda = cross-fade.
	local function showGhost(edge)
		local a = availableSize(gui)
		local isV = (edge == "Left" or edge == "Right")
		local f = ghostFor(isV, barDims(isV))
		local c = snapCenter(edge, a)
		local goal = UDim2.fromOffset(c.X, c.Y)
		for _, g in pairs(ghosts) do
			if g.frame ~= f and g.frame.Visible then
				fadeOutGhost(g.frame, 0.12)
			end
		end
		ghostHolder.Visible = true
		if f.Visible and f.GroupTransparency < 0.5 then
			tween(f, { Position = goal }, 0.32, Enum.EasingStyle.Quint)
		else
			f.Position = goal
			f.GroupTransparency = 1
			f.Visible = true
			tween(f, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
		end
	end

	local function hideGhost()
		for _, g in pairs(ghosts) do
			if g.frame.Visible then
				fadeOutGhost(g.frame, 0.16)
			end
		end
	end

	-- Notifikasi ada di pojok kanan atas; kalau dock di Top, turunkan supaya tidak menimpa bar.
	local function placeNotifs(animate)
		local y = 16
		if position == "Top" then
			y = margin + barDims(false).Y + 10
		end
		local goal = UDim2.new(1, -16, 0, y)
		if animate then
			tween(dock._notifHolder, { Position = goal }, 0.4, Enum.EasingStyle.Quint)
		else
			dock._notifHolder.Position = goal
		end
	end
	placeNotifs(false)

	----------------------------------------------------------------
	-- Logika
	----------------------------------------------------------------

	local popupOpen = false
	local token = 0
	local render, closePopup, openPopup

	local function panelDims()
		local a = availableSize(gui)
		local maxW, maxH
		if vertical then
			maxW, maxH = a.X - reach - margin, a.Y - margin * 2
		else
			maxW, maxH = a.X - margin * 2, a.Y - reach - margin
		end
		local w = math.max(math.min(panelSize.X.Offset, maxW), 240)
		local h = math.max(math.min(panelSize.Y.Offset, maxH), 160)
		return w, h
	end

	local function showPanel()
		token = token + 1
		local w, h = panelDims()
		panel.Size = UDim2.fromOffset(w, h)
		panel.Position = offsetPos(basePos, slide)
		panel.GroupTransparency = 1
		panelScale.Scale = 0.9
		panel.Visible = true
		-- tumbuh dari sisi bar (anchor panel menempel ke bar), fade cepat, geser lebih lambat
		tween(panel, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
		tween(panel, { Position = basePos }, 0.45, Enum.EasingStyle.Quint)
		tween(panelScale, { Scale = 1 }, 0.5, Enum.EasingStyle.Back)
	end

	local function hidePanel()
		token = token + 1
		local my = token
		tween(panel, { GroupTransparency = 1 }, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(panel, { Position = offsetPos(panel.Position, slide) }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		local tw = tween(panelScale, { Scale = 0.94 }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tw.Completed:Connect(function()
			if token == my then
				panel.Visible = false
			end
		end)
	end

	local function setDim(on)
		if on and dock._open then
			dim.Visible = true
			tween(dim, { BackgroundTransparency = 0.55 }, 0.2)
		else
			local tw = tween(dim, { BackgroundTransparency = 1 }, 0.2)
			tw.Completed:Connect(function()
				if not popupOpen then
					dim.Visible = false
				end
			end)
		end
	end

	local function tileActive(tab)
		return dock._open and dock._active == tab
	end

	local popupToken = 0
	local swapToken = 0

	-- Menu titik tiga menutup dengan fade; klik di luar langsung tembus ke bawah.
	local function hidePopup()
		popupToken = popupToken + 1
		local my = popupToken
		popupOpen = false
		catcher.Visible = false
		setDim(false)
		tween(popup, { GroupTransparency = 1 }, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tw = tween(popupScale, { Scale = 0.92 }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tw.Completed:Connect(function()
			if popupToken == my then
				popup.Visible = false
			end
		end)
	end

	closePopup = function()
		if not popupOpen then
			return
		end
		hidePopup()
		render()
	end

	local function setHeader(tab)
		title.Text = tab.Name
		local hasIcon = applyIcon(headerIcon, tab._iconName)
		headerIcon.Visible = hasIcon
		title.Position = UDim2.fromOffset(hasIcon and (M.Icon + 26) or 14, 0)
	end

	local function openTab(tab)
		local wasOpen = dock._open
		local prev = dock._active
		if popupOpen then
			hidePopup()
		end
		dock._active = tab
		dock._open = true
		swapToken = swapToken + 1
		if not wasOpen or prev == nil or prev == tab then
			-- panel baru dibuka (atau tab sama): tanpa transisi isi, panel sendiri yang beranimasi
			pages.GroupTransparency = 0
			title.TextTransparency = 0
			headerIcon.ImageTransparency = 0
			for _, t in ipairs(dock._tabs) do
				t._page.Visible = (t == tab)
				t._page.Position = UDim2.fromOffset(0, 0)
			end
			setHeader(tab)
			if not wasOpen then
				showPanel()
			end
		else
			-- ganti tab saat panel terbuka: isi fade keluar, lalu halaman baru geser masuk
			-- dari arah tab-nya; judul + icon header cross-fade.
			local my = swapToken
			local dir = ((table.find(dock._tabs, tab) or 0) >= (table.find(dock._tabs, prev) or 0)) and 1 or -1
			tween(pages, { GroupTransparency = 1 }, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tween(title, { TextTransparency = 1 }, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tween(headerIcon, { ImageTransparency = 1 }, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.09, function()
				if swapToken ~= my then
					return
				end
				for _, t in ipairs(dock._tabs) do
					t._page.Visible = (t == tab)
				end
				tab._page.Position = UDim2.fromOffset(22 * dir, 0)
				setHeader(tab)
				tween(tab._page, { Position = UDim2.fromOffset(0, 0) }, 0.42, Enum.EasingStyle.Quint)
				tween(pages, { GroupTransparency = 0 }, 0.24, Enum.EasingStyle.Quad)
				tween(title, { TextTransparency = 0 }, 0.24, Enum.EasingStyle.Quad)
				tween(headerIcon, { ImageTransparency = 0 }, 0.24, Enum.EasingStyle.Quad)
			end)
		end
		render()
	end

	local function closePanel()
		if popupOpen then
			hidePopup()
		end
		if not dock._open then
			render()
			return
		end
		swapToken = swapToken + 1
		dock._open = false
		hidePanel()
		render()
	end

	local function buildPopup()
		for _, c in ipairs(popup:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
		for i = maxVisible + 1, #dock._tabs do
			local tab = dock._tabs[i]
			local active = tileActive(tab)
			local row = create("TextButton", {
				Size = UDim2.new(1, 0, 0, M.Item + 4),
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = i,
				Parent = popup,
			}, { corner(R.Item + 2) })
			bind(dock, row, "BackgroundColor3", function(t)
				return active and activeColor(t) or t.Element
			end)
			local ic = makeIcon(dock, row, tab._iconName, 18, function(t)
				return active and t.Accent or t.SubText
			end)
			if ic then
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 12, 0.5, 0)
			end
			label(dock, {
				Position = UDim2.fromOffset(ic and 40 or 12, 0),
				Size = UDim2.new(1, -(ic and 48 or 20), 1, 0),
				Text = tab.Name,
				TextSize = M.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = row,
			}, "Bold", "Text")
			row.MouseEnter:Connect(function()
				if not active then
					tween(row, { BackgroundColor3 = dock.Theme.Stroke })
				end
			end)
			row.MouseLeave:Connect(function()
				if not active then
					tween(row, { BackgroundColor3 = dock.Theme.Element })
				end
			end)
			row.MouseButton1Click:Connect(function()
				openTab(tab)
			end)
		end
	end

	openPopup = function()
		if dock._closeOnMore and dock._open then
			swapToken = swapToken + 1
			dock._open = false
			hidePanel()
		end
		popupToken = popupToken + 1
		popupOpen = true
		render()
		buildPopup()

		-- posisi popup menempel di sisi dock (tombol titik tiga = tile terakhir)
		local bp = bar.AbsolutePosition - guiOrigin(gui)
		local bs = bar.AbsoluteSize
		if position == "Bottom" then
			popup.AnchorPoint = Vector2.new(1, 1)
			popup.Position = UDim2.fromOffset(bp.X + bs.X - pad, bp.Y - 8)
		elseif position == "Top" then
			popup.AnchorPoint = Vector2.new(1, 0)
			popup.Position = UDim2.fromOffset(bp.X + bs.X - pad, bp.Y + bs.Y + 8)
		elseif position == "Right" then
			popup.AnchorPoint = Vector2.new(1, 1)
			popup.Position = UDim2.fromOffset(bp.X - 8, bp.Y + bs.Y - pad)
		else
			popup.AnchorPoint = Vector2.new(0, 1)
			popup.Position = UDim2.fromOffset(bp.X + bs.X + 8, bp.Y + bs.Y - pad)
		end
		-- muncul dari sudut yang menempel ke bar (anchor sudah di sisi bar)
		popup.GroupTransparency = 1
		popupScale.Scale = 0.9
		popup.Visible = true
		catcher.Visible = true
		setDim(true)
		tween(popup, { GroupTransparency = 0 }, 0.16, Enum.EasingStyle.Quad)
		tween(popupScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
	end

	----------------------------------------------------------------
	-- Geser dock + snap
	----------------------------------------------------------------

	local press, dragging = nil, false
	local lastDragEnd = 0
	local snapTween
	local targetEdge
	local reopenAfterDrag = false
	local dragTarget, dragPos, dragLoop
	local snapToken = 0

	local function blockedByDrag()
		return dragging or (os.clock() - lastDragEnd) < 0.25
	end

	local function barCenter()
		return (bar.AbsolutePosition - guiOrigin(gui)) + bar.AbsoluteSize / 2
	end

	local function beginPress(input)
		if not dock._draggable or press or not isPointer(input) then
			return
		end
		press = {
			start = Vector2.new(input.Position.X, input.Position.Y),
			center = barCenter(),
		}
	end

	local function stopFollow()
		if dragLoop then
			dragLoop:Disconnect()
			dragLoop = nil
		end
	end

	local function startDrag()
		dragging = true
		snapToken = snapToken + 1
		if snapTween then
			snapTween:Cancel()
			snapTween = nil
		end
		if popupOpen then
			closePopup()
		end
		reopenAfterDrag = dock._open
		if dock._open then
			hidePanel()
		end
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromOffset(press.center.X, press.center.Y)
		dragTarget, dragPos = press.center, press.center
		targetEdge = nil
		-- bar "terangkat" sedikit selama digeser
		tween(barScale, { Scale = 1.07 }, 0.3, Enum.EasingStyle.Back)
		-- bar mengejar jari/kursor dengan redaman eksponensial (tidak patah-patah walau input tersendat)
		stopFollow()
		dragLoop = RunService.RenderStepped:Connect(function(dt)
			dragPos = dragPos:Lerp(dragTarget, Library.ReduceMotion and 1 or (1 - math.exp(-dt * 26)))
			bar.Position = UDim2.fromOffset(dragPos.X, dragPos.Y)
		end)
	end

	local function moveDrag(c)
		local a = availableSize(gui)
		c = Vector2.new(math.clamp(c.X, 0, a.X), math.clamp(c.Y, 0, a.Y))
		dragTarget = c
		local edge = nearestEdge(c, a)
		if edge ~= targetEdge then
			targetEdge = edge
			showGhost(edge)
		end
	end

	local function snapTo(edge)
		local a = availableSize(gui)
		local changed = (edge ~= position)
		setPlacementVars(edge)
		placeNotifs(true)
		local c = snapCenter(edge, a)
		local tw = tween(bar, { Position = UDim2.fromOffset(c.X, c.Y) }, 0.45, Enum.EasingStyle.Quint)
		snapTween = tw
		tw.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed and snapTween == tw then
				snapTween = nil
				placeBar(edge)
			end
		end)
		-- panel muncul lagi setelah bar hampir sampai, bukan sebelum bar tiba di sisi barunya
		if reopenAfterDrag and dock._open then
			local my = snapToken
			task.delay(0.2, function()
				if my == snapToken and dock._open and not dragging then
					showPanel()
				end
			end)
		end
		reopenAfterDrag = false
		if changed then
			fire(opts.OnMoved, edge)
		end
	end

	local function endDrag()
		dragging = false
		lastDragEnd = os.clock()
		stopFollow()
		hideGhost()
		tween(barScale, { Scale = 1 }, 0.5, Enum.EasingStyle.Back)
		local edge = targetEdge or position
		targetEdge = nil
		snapTo(edge)
	end

	bar.InputBegan:Connect(beginPress)

	table.insert(dock._conns, UserInputService.InputChanged:Connect(function(input)
		if not press or not isMove(input) then
			return
		end
		local pos = Vector2.new(input.Position.X, input.Position.Y)
		local delta = pos - press.start
		if not dragging then
			if delta.Magnitude < (M.Touch and 12 or 6) then
				return
			end
			startDrag()
		end
		moveDrag(press.center + delta)
	end))

	table.insert(dock._conns, UserInputService.InputEnded:Connect(function(input)
		if not press or not isPointer(input) then
			return
		end
		press = nil
		if dragging then
			endDrag()
		end
	end))

	----------------------------------------------------------------
	-- Render tile
	----------------------------------------------------------------

	local tileMap = {} -- [tab | "more"] = { btn, icon, st, scale, ... }

	local function newTile(key, iconName, fallbackText, onClick)
		local st = { active = false }
		local b = create("TextButton", {
			Size = UDim2.fromOffset(T, T),
			Text = "",
			AutoButtonColor = false,
			Parent = bar,
		}, { corner(math.floor(T * 0.3)) })
		bind(dock, b, "BackgroundColor3", function(t)
			return st.active and activeColor(t) or t.Element
		end)
		local ic = makeIcon(dock, b, iconName, M.Icon, function(t)
			return st.active and t.Accent or t.SubText
		end)
		if ic then
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
		else
			b.Text = fallbackText
			b.FontFace = fontFace(dock, "Bold")
			b.TextSize = M.Text + 2
			bind(dock, b, "TextColor3", function(t)
				return st.active and t.Accent or t.SubText
			end)
		end

		-- tekan = mengecil, lepas = membal kembali; hover = warna menyala halus
		local sc = create("UIScale", { Scale = 1, Parent = b })
		local function release()
			tween(sc, { Scale = 1 }, 0.42, Enum.EasingStyle.Back)
		end
		b.MouseButton1Down:Connect(function()
			tween(sc, { Scale = 0.88 }, 0.1, Enum.EasingStyle.Quad)
		end)
		b.MouseButton1Up:Connect(release)
		b.MouseEnter:Connect(function()
			if not st.active then
				tween(b, { BackgroundColor3 = dock.Theme.Stroke })
			end
		end)
		b.MouseLeave:Connect(function()
			release()
			tween(b, { BackgroundColor3 = st.active and activeColor(dock.Theme) or dock.Theme.Element })
		end)
		b.InputBegan:Connect(beginPress)
		b.MouseButton1Click:Connect(function()
			if blockedByDrag() then
				return
			end
			onClick()
		end)
		return { key = key, btn = b, icon = ic, st = st, scale = sc, iconName = iconName }
	end

	local function setTileActive(e, active)
		if e.st.active == active then
			return
		end
		e.st.active = active
		local th = dock.Theme
		tween(e.btn, { BackgroundColor3 = active and activeColor(th) or th.Element }, 0.24)
		if e.icon then
			tween(e.icon, { ImageColor3 = active and th.Accent or th.SubText }, 0.24)
		else
			tween(e.btn, { TextColor3 = active and th.Accent or th.SubText }, 0.24)
		end
	end

	-- icon tile titik tiga berubah mengikuti tab di menu: cross-fade, bukan ganti mendadak
	local function setTileIcon(e, iconName)
		if e.iconName == iconName then
			return
		end
		e.iconName = iconName
		local old = e.icon
		local ic = makeIcon(dock, e.btn, iconName, M.Icon, function(t)
			return e.st.active and t.Accent or t.SubText
		end)
		if ic then
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
			ic.ImageTransparency = 1
			tween(ic, { ImageTransparency = 0 }, 0.22)
		end
		if old then
			tween(old, { ImageTransparency = 1 }, 0.16).Completed:Connect(function()
				old:Destroy()
			end)
		end
		e.icon = ic
	end

	-- badge titik tiga kecil: penanda tile ini masih membuka menu (muncul/hilang dengan pop)
	local function setBadge(e, on)
		if on and not e.badge then
			local bs = create("UIScale", { Scale = 0 })
			local badge = create("Frame", {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, 3, 1, 3),
				Size = UDim2.fromOffset(20, 11),
				ZIndex = 2,
				Parent = e.btn,
			}, {
				corner(6),
				stroke(dock, "Stroke"),
				bs,
				create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 2),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
			})
			bind(dock, badge, "BackgroundColor3", "Surface")
			for _ = 1, 3 do
				local dot = create("Frame", {
					Size = UDim2.fromOffset(3, 3),
					BorderSizePixel = 0,
					Parent = badge,
				}, { circle() })
				bind(dock, dot, "BackgroundColor3", "SubText")
			end
			tween(bs, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
			e.badge, e.badgeScale = badge, bs
		elseif not on and e.badge then
			local badge = e.badge
			tween(e.badgeScale, { Scale = 0 }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In).Completed:Connect(function()
				badge:Destroy()
			end)
			e.badge, e.badgeScale = nil, nil
		end
	end

	-- Sinkronkan tile dengan state. Tile dibuat sekali lalu dipakai terus; yang berubah cuma
	-- warna/icon (di-tween), jadi bar tidak berkedip tiap panel dibuka, ditutup atau diganti.
	render = function()
		local n = #dock._tabs
		local overflow = n > maxVisible
		local shown = overflow and maxVisible or n
		local wanted = {}

		for i = 1, shown do
			local tab = dock._tabs[i]
			wanted[tab] = true
			local e = tileMap[tab]
			if not e then
				e = newTile(tab, tab._iconName, string.upper(string.sub(tab.Name, 1, 1)), function()
					if tileActive(tab) then
						closePanel()
					else
						openTab(tab)
					end
				end)
				tileMap[tab] = e
				e.st.active = tileActive(tab)
				e.btn.BackgroundColor3 = e.st.active and activeColor(dock.Theme) or dock.Theme.Element
				if e.icon then
					e.icon.ImageColor3 = e.st.active and dock.Theme.Accent or dock.Theme.SubText
				end
			end
			e.btn.LayoutOrder = i
			setTileActive(e, tileActive(tab))
		end

		if overflow then
			wanted.more = true
			local activeIdx = dock._active and table.find(dock._tabs, dock._active)
			local inOverflow = dock._open and activeIdx and activeIdx > maxVisible
			local iconName = inOverflow and dock._active._iconName or (opts.MoreIcon or "ellipsis")
			local e = tileMap.more
			if not e then
				e = newTile("more", iconName, "...", function()
					if popupOpen then
						closePopup()
					else
						openPopup()
					end
				end)
				tileMap.more = e
			end
			e.btn.LayoutOrder = shown + 1
			setTileIcon(e, iconName)
			setTileActive(e, (inOverflow or popupOpen) and true or false)
			setBadge(e, inOverflow and true or false)
		end

		for key, e in pairs(tileMap) do
			if not wanted[key] then
				tileMap[key] = nil
				e.btn:Destroy()
			end
		end

		dock._tiles = {}
		for _, e in pairs(tileMap) do
			table.insert(dock._tiles, e.btn)
		end
	end
	dock._render = render

	catcher.MouseButton1Click:Connect(closePopup)
	closeBtn.MouseButton1Click:Connect(closePanel)

	function dock:Open(tab)
		openTab(tab)
	end
	function dock:Close()
		closePanel()
	end
	function dock:GetPosition()
		return position
	end
	function dock:SetPosition(edge)
		if edge ~= "Left" and edge ~= "Right" and edge ~= "Top" and edge ~= "Bottom" then
			return
		end
		closePopup()
		setPlacementVars(edge)
		placeBar(edge)
		placeNotifs(true)
		if dock._open then
			showPanel()
		end
	end
	function dock:Toggle(v)
		if v == nil then
			v = not gui.Enabled
		end
		gui.Enabled = v
	end

	-- Drag panel lewat header
	local pDragging, pDragStart, pStartPos = false, nil, nil
	header.InputBegan:Connect(function(input)
		if isPointer(input) then
			pDragging = true
			pDragStart = input.Position
			pStartPos = panel.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					pDragging = false
				end
			end)
		end
	end)
	table.insert(dock._conns, UserInputService.InputChanged:Connect(function(input)
		if pDragging and isMove(input) then
			local d = input.Position - pDragStart
			panel.Position = UDim2.new(
				pStartPos.X.Scale, pStartPos.X.Offset + d.X,
				pStartPos.Y.Scale, pStartPos.Y.Offset + d.Y
			)
		end
	end))

	-- Layar berubah (rotate, resize): refit panel, tutup popup
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if panel.Visible and not dragging then
			local w, h = panelDims()
			panel.Size = UDim2.fromOffset(w, h)
			panel.Position = basePos
		end
		closePopup()
	end)

	if opts.ToggleKey then
		table.insert(dock._conns, UserInputService.InputBegan:Connect(function(input, processed)
			if not processed and input.KeyCode == opts.ToggleKey then
				gui.Enabled = not gui.Enabled
			end
		end))
	end

	----------------------------------------------------------------
	-- Background gambar: rbxassetid://ID, angka ID, atau URL (executor)
	----------------------------------------------------------------

	local SCALE_TYPES = {
		Crop = Enum.ScaleType.Crop,
		Fit = Enum.ScaleType.Fit,
		Stretch = Enum.ScaleType.Stretch,
		Tile = Enum.ScaleType.Tile,
	}
	local bgImages, bgConns, bgToken = {}, {}, 0

	local function clearBgImages()
		for _, c in ipairs(bgConns) do
			c:Disconnect()
		end
		bgConns = {}
		for _, img in ipairs(bgImages) do
			tween(img, { ImageTransparency = 1 }, 0.25, Enum.EasingStyle.Quad).Completed:Connect(function()
				img:Destroy()
			end)
		end
		bgImages = {}
	end

	local function paintBg(img, id, o)
		img.Image = id
		img.ScaleType = SCALE_TYPES[o.ScaleType or "Crop"] or Enum.ScaleType.Crop
		if o.ScaleType == "Tile" then
			img.TileSize = UDim2.fromOffset(o.TileSize or 128, o.TileSize or 128)
		end
		if o.Color then
			img.ImageColor3 = o.Color
		end
		tween(img, { ImageTransparency = o.Transparency or 0.35 }, 0.45, Enum.EasingStyle.Quad)
	end

	-- dock:SetBackground("rbxassetid://123")  |  dock:SetBackground(123)  |  dock:SetBackground("https://.../a.png")
	-- dock:SetBackground({ Image = ..., Transparency = 0.3, ScaleType = "Crop"|"Fit"|"Stretch"|"Tile",
	--                      Target = "Panel"|"Bar"|"Both", Color = Color3 })
	-- Image harus Image asset (bukan Decal id). URL: png/jpg, butuh request + writefile + getcustomasset.
	function dock:SetBackground(src, o)
		if type(src) == "table" then
			o, src = src, src.Image
		end
		o = o or {}
		if src == nil or src == "" then
			return dock:ClearBackground()
		end
		bgToken = bgToken + 1
		local my = bgToken
		task.spawn(function()
			local id = Library:ResolveImage(src)
			if my ~= bgToken or not gui.Parent then
				return
			end
			if id == "" then
				warn("[NexUI] Background tidak bisa dimuat: " .. tostring(src)
					.. " (URL butuh executor dengan request + writefile + getcustomasset)")
				return
			end
			clearBgImages()
			local target = o.Target or "Panel"

			if target == "Panel" or target == "Both" then
				local img = create("ImageLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ImageTransparency = 1,
					ZIndex = 0,
					Parent = panel,
				}, { corner(R.Panel) })
				paintBg(img, id, o)
				table.insert(bgImages, img)
				tween(header, { BackgroundTransparency = 0.3 }, 0.3)
			end

			if target == "Bar" or target == "Both" then
				-- bar memakai UIListLayout, jadi gambar dibuat sebagai saudara yang mengikuti posisi/ukuran bar
				local img = create("ImageLabel", {
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 29,
					Parent = gui,
				}, { corner(R.Bar) })
				local function sync()
					local p = bar.AbsolutePosition - guiOrigin(gui)
					img.Position = UDim2.fromOffset(p.X, p.Y)
					img.Size = UDim2.fromOffset(bar.AbsoluteSize.X, bar.AbsoluteSize.Y)
				end
				sync()
				table.insert(bgConns, bar:GetPropertyChangedSignal("AbsolutePosition"):Connect(sync))
				table.insert(bgConns, bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync))
				paintBg(img, id, o)
				table.insert(bgImages, img)
				tween(bar, { BackgroundTransparency = 1 }, 0.3)
			end
		end)
	end

	function dock:ClearBackground()
		bgToken = bgToken + 1
		clearBgImages()
		tween(header, { BackgroundTransparency = 0 }, 0.3)
		tween(bar, { BackgroundTransparency = 0 }, 0.3)
	end

	setupDockExtras(dock, { gui = gui, panel = panel, header = header, pages = pages, HH = HH, M = M, title = title }, opts)

	render()
	return dock
end

-- Dock adalah UI utama NexUI. Library:Create dan Library:CreateWindow hanya nama lain:
-- skrip lama yang memakai CreateWindow({ Name, Title, Size, ... }) otomatis mendapat Dock.
function Library:Create(opts)
	return Library:CreateDock(opts)
end

function Library:CreateWindow(opts)
	opts = table.clone(opts or {})
	opts.PanelSize = opts.PanelSize or opts.Size
	return Library:CreateDock(opts)
end
