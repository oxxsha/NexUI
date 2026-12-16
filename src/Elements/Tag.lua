-- NexUI | Elements/Tag | AddTag.
local NX = ...

local Elements, bind, circle, create = NX.Elements, NX.bind, NX.circle, NX.create
local fire, fontFace, label, tween = NX.fire, NX.fontFace, NX.label, NX.tween

-- Pill kecil. Items = { "New", { Text = "Beta", Color = Color3 | "Accent" } }
function Elements:AddTag(o)
	o = o or {}
	local W = self.Window
	self._order = (self._order or 0) + 1
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Wraps = true,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local n = 0
	local obj = {}
	function obj:Add(text, color)
		n = n + 1
		local function pick(t)
			if typeof(color) == "Color3" then
				return color
			end
			return t[color or "Accent"] or t.Accent
		end
		local scale = create("UIScale", { Scale = 0.6 })
		local pill = create("Frame", {
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0.82,
			LayoutOrder = n,
			Parent = holder,
		}, {
			circle(),
			scale,
			create("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, o.Closable and 6 or 10),
			}),
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		bind(W, pill, "BackgroundColor3", pick)
		local st = create("UIStroke", { Transparency = 0.6, Thickness = 1, Parent = pill })
		bind(W, st, "Color", pick)
		local lbl = label(W, {
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = text,
			TextSize = 12,
			LayoutOrder = 1,
			Parent = pill,
		}, "Bold", pick)
		if o.Closable then
			local x = create("TextButton", {
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				Text = "×",
				FontFace = fontFace(W, "Bold"),
				TextSize = 14,
				LayoutOrder = 2,
				Parent = pill,
			})
			bind(W, x, "TextColor3", pick)
			x.MouseButton1Click:Connect(function()
				tween(scale, { Scale = 0 }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
				pill:Destroy()
				fire(o.OnClose, text)
			end)
		end
		tween(scale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
		return lbl
	end
	function obj:Clear()
		for _, c in ipairs(holder:GetChildren()) do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
	end
	for _, it in ipairs(o.Items or {}) do
		if type(it) == "string" then
			obj:Add(it)
		else
			obj:Add(it.Text or it.Name or "", it.Color)
		end
	end
	return obj
end
