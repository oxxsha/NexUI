-- NexUI | Components/Tab | Tab dan Section (bisa di-collapse) + newPage.
local NX = ...

local Elements, bind, create = NX.Elements, NX.bind, NX.create
local label, makeIcon, padding, tween = NX.label, NX.makeIcon, NX.padding, NX.tween

local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section
for k, v in pairs(Elements) do
	Tab[k] = v
	Section[k] = v
end

function Tab:AddSection(name, opts)
	opts = opts or {}
	local W = self.Window
	self._order = (self._order or 0) + 1
	local collapsible = opts.Collapsible ~= false
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local head = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = 0,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = frame,
	})
	label(W, {
		Size = UDim2.new(1, -20, 1, 0),
		Text = name or "Section",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = head,
	}, "Bold", "SubText")
	local arrow = collapsible and makeIcon(W, head, "chevron-down", 14, "SubText") or nil
	if arrow then
		arrow.AnchorPoint = Vector2.new(1, 0.5)
		arrow.Position = UDim2.new(1, 0, 0.5, 0)
	end

	-- wrap = pembungkus yang tingginya di-tween; content = isi sebenarnya
	local wrap = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 1,
		Parent = frame,
	})
	local content = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = wrap,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local layout = content:FindFirstChildOfClass("UIListLayout")

	local collapsed = opts.Collapsed == true
	local function fit(animate)
		local h = collapsed and 0 or layout.AbsoluteContentSize.Y
		if animate then
			tween(wrap, { Size = UDim2.new(1, 0, 0, h) }, 0.3, Enum.EasingStyle.Quint)
		else
			wrap.Size = UDim2.new(1, 0, 0, h)
		end
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		fit(false)
	end)
	fit(false)

	local s = setmetatable({ Window = W, Container = content, _order = 0 }, Section)
	if W._secReg then
		W._secReg[frame] = s
	end
	function s:SetCollapsed(v)
		collapsed = v and true or false
		fit(true)
		if arrow then
			tween(arrow, { Rotation = collapsed and -90 or 0 }, 0.28, Enum.EasingStyle.Back)
		end
	end
	if collapsible then
		head.MouseButton1Click:Connect(function()
			s:SetCollapsed(not collapsed)
		end)
		if collapsed and arrow then
			arrow.Rotation = -90
		end
	end
	return s
end

local function newPage(owner, parent)
	local page = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Visible = false,
		Parent = parent,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
		padding(12),
	})
	bind(owner, page, "ScrollBarImageColor3", "Stroke")
	return page
end

NX.Tab = Tab
NX.newPage = newPage
