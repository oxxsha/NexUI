-- NexUI | Elements/Popup | AddPopup.
local NX = ...

local Elements, R, availableSize, bind = NX.Elements, NX.R, NX.availableSize, NX.bind
local corner, create, fire, fontFace = NX.corner, NX.create, NX.fire, NX.fontFace
local guiOrigin, newRow, padding, rowLabel = NX.guiOrigin, NX.newRow, NX.padding, NX.rowLabel
local stroke, tween = NX.stroke, NX.tween

-- Menu aksi yang menempel di tombolnya. Items = { "A", "B" }
function Elements:AddPopup(o)
	o = o or {}
	local W = self.Window
	local items = o.Items or {}
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Menu", 124)
	local btn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(108, W.Metrics.Row - 14),
		AutoButtonColor = false,
		Text = o.Label or "Pilih...",
		FontFace = fontFace(W, "Bold"),
		TextSize = W.Metrics.Text - 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, btn, "BackgroundColor3", "Background")
	bind(W, btn, "TextColor3", "SubText")

	local current
	local function close()
		if not current then
			return
		end
		local m = current
		current = nil
		tween(m.group, { GroupTransparency = 1 }, 0.12)
		tween(m.scale, { Scale = 0.94 }, 0.12)
		task.delay(0.14, function()
			m.catcher:Destroy()
		end)
	end

	local obj = {}
	function obj:Close()
		close()
	end
	function obj:SetItems(list)
		items = list or {}
	end

	btn.MouseButton1Click:Connect(function()
		if current then
			close()
			return
		end
		local gui = W._gui
		local ih = W.Metrics.Item - 4
		local width = math.max(132, btn.AbsoluteSize.X)
		local mh = #items * (ih + 2) + 10
		local a = availableSize(gui)
		local origin = guiOrigin(gui)
		local bp = btn.AbsolutePosition - origin
		local x = math.clamp(bp.X + btn.AbsoluteSize.X - width, 8, math.max(8, a.X - width - 8))
		local y = bp.Y + btn.AbsoluteSize.Y + 6
		if y + mh > a.Y - 8 then
			y = bp.Y - mh - 6
		end

		local catcher = create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 60,
			Parent = gui,
		})
		local scale = create("UIScale", { Scale = 0.92 })
		local group = create("CanvasGroup", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(width, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			GroupTransparency = 1,
			ZIndex = 61,
			Active = true,
			Parent = catcher,
		}, {
			corner(R.Row + 2),
			stroke(W, "Stroke"),
			padding(4),
			scale,
			create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
		})
		bind(W, group, "BackgroundColor3", "Surface")
		current = { catcher = catcher, group = group, scale = scale }

		for i, it in ipairs(items) do
			local b = create("TextButton", {
				Size = UDim2.new(1, 0, 0, ih),
				LayoutOrder = i,
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Text = tostring(it),
				FontFace = fontFace(W, "Medium"),
				TextSize = W.Metrics.Text - 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = group,
			}, { corner(R.Item - 3), create("UIPadding", { PaddingLeft = UDim.new(0, 10) }) })
			bind(W, b, "TextColor3", "Text")
			b.MouseEnter:Connect(function()
				b.BackgroundColor3 = W.Theme.Element
				tween(b, { BackgroundTransparency = 0 }, 0.1)
			end)
			b.MouseLeave:Connect(function()
				tween(b, { BackgroundTransparency = 1 }, 0.1)
			end)
			b.MouseButton1Click:Connect(function()
				if o.ShowSelected then
					btn.Text = tostring(it)
				end
				close()
				fire(o.Callback, it)
			end)
		end
		catcher.MouseButton1Click:Connect(close)
		tween(group, { GroupTransparency = 0 }, 0.18)
		tween(scale, { Scale = 1 }, 0.28, Enum.EasingStyle.Back)
	end)
	return obj
end
