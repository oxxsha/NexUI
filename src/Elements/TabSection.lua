-- NexUI | Elements/TabSection | AddTabSection (sub-tab dalam satu halaman).
local NX = ...

local Elements, R, bind = NX.Elements, NX.R, NX.bind
local corner, create, fire, fontFace = NX.corner, NX.create, NX.fire, NX.fontFace
local padding, stroke, tween = NX.padding, NX.stroke, NX.tween

-- Sub-tab di dalam satu halaman.
--   local ts = tab:AddTabSection({ Tabs = { "Info", "Opsi" } })
--   ts.Tabs.Info:AddToggle{ ... }   ts:Select("Opsi")
function Elements:AddTabSection(o)
	o = o or {}
	local W = self.Window
	local names = o.Tabs or {}
	local n = math.max(#names, 1)
	self._order = (self._order or 0) + 1
	local wrap = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	}, { create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })

	local bar = create("Frame", {
		Size = UDim2.new(1, 0, 0, W.Metrics.Row - 4),
		LayoutOrder = 1,
		Parent = wrap,
	}, { corner(R.Row), stroke(W, "Stroke"), padding(3) })
	bind(W, bar, "BackgroundColor3", "Element")
	local ind = create("Frame", {
		Size = UDim2.new(1 / n, 0, 1, 0),
		ZIndex = 1,
		Parent = bar,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, ind, "BackgroundColor3", "Background")

	local obj = { Tabs = {} }
	local buttons, panes = {}, {}
	local selected

	function obj:Select(name)
		local idx
		for i, nm in ipairs(names) do
			if nm == name then
				idx = i
			end
		end
		if not idx or selected == name then
			return
		end
		selected = name
		tween(ind, { Position = UDim2.new((idx - 1) / n, 0, 0, 0) }, 0.32, Enum.EasingStyle.Quint)
		for i, nm in ipairs(names) do
			local active = (i == idx)
			tween(buttons[i], { TextColor3 = active and W.Theme.Text or W.Theme.SubText }, 0.2)
			local p = panes[i]
			if active then
				p.GroupTransparency = 1
				p.Visible = true
				tween(p, { GroupTransparency = 0 }, 0.3)
			else
				p.Visible = false
			end
		end
		fire(o.Callback, name)
	end
	function obj:Get()
		return selected
	end

	for i, nm in ipairs(names) do
		local b = create("TextButton", {
			Size = UDim2.new(1 / n, 0, 1, 0),
			Position = UDim2.new((i - 1) / n, 0, 0, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = nm,
			FontFace = fontFace(W, "Bold"),
			TextSize = W.Metrics.Text,
			ZIndex = 2,
			Parent = bar,
		})
		bind(W, b, "TextColor3", "SubText")
		b.MouseButton1Click:Connect(function()
			obj:Select(nm)
		end)
		buttons[i] = b

		local pane = create("CanvasGroup", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Visible = false,
			Parent = wrap,
		}, { create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
		panes[i] = pane
		obj.Tabs[nm] = setmetatable({ Window = W, Container = pane, _order = 0 }, { __index = Elements })
	end
	if names[1] then
		obj:Select(o.Default or names[1])
	end
	return obj
end
