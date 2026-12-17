-- NexUI | Components/DockExtras | Tambahan Dock: kaca, simpan pengaturan, swipe tab, pencarian, tooltip.
local NX = ...

local Library, R, UserInputService, HttpService = NX.Library, NX.R, NX.UserInputService, NX.HttpService
local availableSize, bind, corner, create = NX.availableSize, NX.bind, NX.corner, NX.create
local ensureFolder, fontFace, fsOk, guiOrigin = NX.ensureFolder, NX.fontFace, NX.fsOk, NX.guiOrigin
local isMove, isPointer, label, makeIcon = NX.isMove, NX.isPointer, NX.label, NX.makeIcon
local padding, parseHex, pressable, stroke = NX.padding, NX.parseHex, NX.pressable, NX.stroke
local toHex, tween = NX.toHex, NX.tween

----------------------------------------------------------------------
-- Pengaturan tersimpan (Persist = true)
----------------------------------------------------------------------

local function settingsPath(name)
	local safe = string.gsub(tostring(name or "NexDock"), "[^%w%-_ ]", "")
	return Library.ConfigFolder .. "/dock_" .. safe .. ".json"
end

-- Dipanggil di awal CreateDock: nilai tersimpan menimpa opts (posisi, tema, background, ...).
local function loadDockSettings(opts)
	if not opts.Persist or not fsOk() then
		return opts
	end
	local path = settingsPath(opts.Name)
	local ok, data = pcall(function()
		if isfile(path) then
			return HttpService:JSONDecode(readfile(path))
		end
		return nil
	end)
	if not ok or type(data) ~= "table" then
		return opts
	end
	opts.Position = data.Position or opts.Position
	opts.Mode = data.Mode or opts.Mode
	opts.Style = data.Style or opts.Style
	if type(data.Accent) == "string" then
		opts.Accent = parseHex(data.Accent) or opts.Accent
	end
	if data.Glass ~= nil then
		opts.Glass = data.Glass
	end
	if data.ReduceMotion ~= nil then
		opts.ReduceMotion = data.ReduceMotion
	end
	if type(data.Background) == "table" and data.Background.Image then
		opts.Background = data.Background
	end
	return opts
end

----------------------------------------------------------------------

local function setupDockExtras(dock, ctx, opts)
	local gui, panel, header, pages = ctx.gui, ctx.panel, ctx.header, ctx.pages
	local HH, M, title = ctx.HH, ctx.M, ctx.title

	----------------------------------------------------------------
	-- Mode kaca: baris elemen semi-transparan supaya background terlihat
	----------------------------------------------------------------
	function dock:SetGlass(v)
		local g
		if v == true then
			g = 0.45
		elseif type(v) == "number" then
			g = math.clamp(v, 0, 1)
		end
		dock._glass = g
		for row in pairs(dock._rowReg) do
			if row.Parent then
				tween(row, { BackgroundTransparency = g or 0 }, 0.3, Enum.EasingStyle.Quad)
			end
		end
	end

	function dock:GetGlass()
		return dock._glass
	end

	function dock:SetReduceMotion(v)
		Library:SetReduceMotion(v)
	end

	if opts.ReduceMotion ~= nil then
		Library:SetReduceMotion(opts.ReduceMotion)
	end
	if opts.Glass ~= nil then
		dock._glass = (opts.Glass == true and 0.45) or (type(opts.Glass) == "number" and math.clamp(opts.Glass, 0, 1)) or nil
	end

	----------------------------------------------------------------
	-- Simpan pengaturan
	----------------------------------------------------------------
	local persist = opts.Persist and true or false
	local path = settingsPath(opts.Name)
	local saveToken = 0

	local function collect()
		local accent = dock._accent or dock.Theme.Accent
		return {
			Position = dock:GetPosition(),
			Mode = dock._mode,
			Style = dock._style,
			Accent = toHex(accent),
			Glass = dock._glass,
			ReduceMotion = Library.ReduceMotion,
			Background = dock._bg,
		}
	end

	local function write()
		if not fsOk() then
			return false
		end
		ensureFolder(Library.ConfigFolder)
		return (pcall(function()
			writefile(path, HttpService:JSONEncode(collect()))
		end))
	end

	local function save()
		if not persist then
			return
		end
		saveToken = saveToken + 1
		local my = saveToken
		task.delay(0.6, function()
			if my == saveToken then
				write()
			end
		end)
	end

	function dock:SaveSettings()
		return write()
	end

	function dock:ResetSettings()
		if fsOk() and type(delfile) == "function" then
			pcall(delfile, path)
		end
	end

	-- setiap perubahan yang relevan memicu simpan (ditunda 0.6 dtk supaya tidak menulis berkali-kali)
	for _, name in ipairs({ "SetAccent", "SetMode", "SetStyle", "SetTheme", "SetPosition", "SetGlass", "SetReduceMotion" }) do
		local base = dock[name]
		dock[name] = function(self, ...)
			local r = base(self, ...)
			save()
			return r
		end
	end
	local baseSetBg, baseClearBg = dock.SetBackground, dock.ClearBackground
	function dock:SetBackground(src, o)
		if type(src) == "table" then
			o, src = src, src.Image
		end
		o = o or {}
		dock._bg = (src ~= nil and src ~= "") and {
			Image = src,
			Transparency = o.Transparency,
			ScaleType = o.ScaleType,
			Target = o.Target,
		} or nil
		baseSetBg(self, src, o)
		save()
	end
	function dock:ClearBackground()
		dock._bg = nil
		baseClearBg(self)
		save()
	end
	local userMoved = opts.OnMoved
	opts.OnMoved = function(edge)
		save()
		if userMoved then
			userMoved(edge)
		end
	end

	-- background tersimpan (atau dari opts) dipasang sekarang, setelah SetBackground dibungkus
	if opts.Background then
		dock:SetBackground(opts.Background)
	end

	----------------------------------------------------------------
	-- Swipe antar tab (geser horizontal di area konten)
	----------------------------------------------------------------
	local function swipeTo(dir)
		local i = table.find(dock._tabs, dock._active)
		if not i then
			return
		end
		local nxt = dock._tabs[i + dir]
		if nxt then
			dock:Open(nxt)
			return
		end
		-- di ujung: konten "tertahan" lalu kembali
		local page = dock._active._page
		tween(page, { Position = UDim2.fromOffset(-dir * 14, 0) }, 0.12, Enum.EasingStyle.Quad)
		task.delay(0.12, function()
			tween(page, { Position = UDim2.fromOffset(0, 0) }, 0.45, Enum.EasingStyle.Back)
		end)
	end

	if opts.SwipeTabs ~= false then
		local sw
		pages.InputBegan:Connect(function(input)
			if isPointer(input) and dock._open then
				sw = { x = input.Position.X, y = input.Position.Y, fired = false }
			end
		end)
		table.insert(dock._conns, UserInputService.InputChanged:Connect(function(input)
			if not sw or sw.fired or not isMove(input) then
				return
			end
			if dock._uiDrag then
				sw = nil -- slider / color picker sedang digeser
				return
			end
			local dx, dy = input.Position.X - sw.x, input.Position.Y - sw.y
			if math.abs(dx) > 64 and math.abs(dx) > math.abs(dy) * 2 then
				sw.fired = true
				swipeTo(dx < 0 and 1 or -1)
			elseif math.abs(dy) > 24 and math.abs(dy) > math.abs(dx) then
				sw = nil -- scroll vertikal
			end
		end))
		table.insert(dock._conns, UserInputService.InputEnded:Connect(function(input)
			if isPointer(input) then
				sw = nil
			end
		end))
	end

	----------------------------------------------------------------
	-- Pencarian di panel (Search = true): tombol di header, kotak muncul di bawah header
	----------------------------------------------------------------
	if opts.Search then
		local B = M.Touch and 36 or 28
		local SH = 38
		title.Size = UDim2.new(1, -(64 + B + 4), 1, 0)

		local sbtn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -(8 + B + 4), 0.5, 0),
			Size = UDim2.fromOffset(B, B),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Parent = header,
		}, { corner(R.Item - 2) })
		bind(dock, sbtn, "BackgroundColor3", "Element")
		sbtn.MouseEnter:Connect(function()
			tween(sbtn, { BackgroundTransparency = 0 })
		end)
		sbtn.MouseLeave:Connect(function()
			tween(sbtn, { BackgroundTransparency = 1 })
		end)
		pressable(sbtn, sbtn, 0.86)
		local sicon = makeIcon(dock, sbtn, "search", 16, "SubText")
		if sicon then
			sicon.AnchorPoint = Vector2.new(0.5, 0.5)
			sicon.Position = UDim2.fromScale(0.5, 0.5)
		else
			sbtn.Text = "/"
			sbtn.FontFace = fontFace(dock, "Bold")
			sbtn.TextSize = 14
			bind(dock, sbtn, "TextColor3", "SubText")
		end

		local holder = create("Frame", {
			Position = UDim2.fromOffset(0, HH),
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = panel,
		})
		local box = create("TextBox", {
			Position = UDim2.fromOffset(12, 5),
			Size = UDim2.new(1, -24, 0, SH - 10),
			Text = "",
			PlaceholderText = "Cari...",
			ClearTextOnFocus = false,
			FontFace = fontFace(dock, "Medium"),
			TextSize = M.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = holder,
		}, { corner(R.Item), stroke(dock, "Stroke"), padding(0) })
		bind(dock, box, "BackgroundColor3", "Element")
		bind(dock, box, "TextColor3", "Text")
		bind(dock, box, "PlaceholderColor3", "SubText")
		local pad = box:FindFirstChildOfClass("UIPadding")
		if pad then
			pad.PaddingLeft = UDim.new(0, 10)
			pad.PaddingRight = UDim.new(0, 10)
		end

		-- teks yang dicari: nama dari rowLabel, atau (elemen yang membuat label sendiri, mis. Slider)
		-- TextLabel pertama yang berisi di dalam baris
		local function rowText(row, reg)
			if reg.text then
				return reg.text
			end
			for _, d in ipairs(row:GetDescendants()) do
				if d.ClassName == "TextLabel" and d.Text ~= "" then
					return d.Text
				end
			end
			return nil
		end

		local function applyFilter()
			local q = string.lower(box.Text)
			local seen = {}
			for row, reg in pairs(dock._rowReg) do
				if row.Parent then
					local text = (q ~= "") and rowText(row, reg) or nil
					local match = (q == "") or (text ~= nil and string.find(string.lower(text), q, 1, true) ~= nil)
					row.Visible = match
					if match then
						seen[reg.owner] = true
					end
				end
			end
			for frame, sec in pairs(dock._secReg) do
				if frame.Parent then
					frame.Visible = (q == "") or (seen[sec] == true)
				end
			end
		end
		box:GetPropertyChangedSignal("Text"):Connect(applyFilter)

		local open = false
		local function setOpen(v)
			open = v
			local h = v and SH or 0
			tween(holder, { Size = UDim2.new(1, 0, 0, h) }, 0.3, Enum.EasingStyle.Quint)
			tween(pages, { Position = UDim2.fromOffset(0, HH + h), Size = UDim2.new(1, 0, 1, -(HH + h)) }, 0.3, Enum.EasingStyle.Quint)
			if v then
				task.delay(0.15, function()
					if open then
						box:CaptureFocus()
					end
				end)
			else
				box.Text = ""
			end
		end
		sbtn.MouseButton1Click:Connect(function()
			setOpen(not open)
		end)
		function dock:Search(text)
			if text == nil or text == "" then
				setOpen(false)
			else
				if not open then
					setOpen(true)
				end
				box.Text = tostring(text)
			end
		end
	end

	----------------------------------------------------------------
	-- Tooltip: opsi Tooltip = "teks" di elemen; muncul setelah ditahan/di-hover 0.45 dtk
	----------------------------------------------------------------
	local tip = create("CanvasGroup", {
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 60,
		Parent = gui,
	}, { corner(8), stroke(dock, "Stroke"), padding(8) })
	bind(dock, tip, "BackgroundColor3", "Surface")
	local tipLabel = label(dock, {
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = M.Text - 1,
		TextWrapped = true,
		Parent = tip,
	}, "Medium", "Text")
	create("UISizeConstraint", { MaxSize = Vector2.new(220, 400), Parent = tipLabel })
	local tipToken = 0

	local function hideTip()
		tipToken = tipToken + 1
		local my = tipToken
		tween(tip, { GroupTransparency = 1 }, 0.12, Enum.EasingStyle.Quad).Completed:Connect(function()
			if my == tipToken then
				tip.Visible = false
			end
		end)
	end

	dock._attachTip = function(row, text)
		row.MouseEnter:Connect(function()
			tipToken = tipToken + 1
			local my = tipToken
			task.delay(0.45, function()
				if my ~= tipToken or not row.Parent then
					return
				end
				tipLabel.Text = tostring(text)
				local p = row.AbsolutePosition - guiOrigin(gui)
				local s = row.AbsoluteSize
				local a = availableSize(gui)
				local x = math.clamp(p.X + s.X / 2, 120, math.max(a.X - 120, 120))
				local y = p.Y - 6
				tip.AnchorPoint = Vector2.new(0.5, 1)
				if y < 48 then
					tip.AnchorPoint = Vector2.new(0.5, 0)
					y = p.Y + s.Y + 6
				end
				tip.Position = UDim2.fromOffset(x, y)
				tip.GroupTransparency = 1
				tip.Visible = true
				tween(tip, { GroupTransparency = 0 }, 0.16, Enum.EasingStyle.Quad)
			end)
		end)
		row.MouseLeave:Connect(hideTip)
	end
end

NX.loadDockSettings = loadDockSettings
NX.setupDockExtras = setupDockExtras
