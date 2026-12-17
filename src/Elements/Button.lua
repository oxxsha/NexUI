-- NexUI | Elements/Button | AddButton.
local NX = ...

local pressable = NX.pressable

local Elements, create, fire, makeIcon = NX.Elements, NX.create, NX.fire, NX.makeIcon
local newRow, rowLabel, tween = NX.newRow, NX.rowLabel, NX.tween

function Elements:AddButton(o)
	o = o or {}
	local W = self.Window
	local row = newRow(self)
	local lbl = rowLabel(self, row, o.Name or "Button", o.Icon and 46 or 14)
	local btn = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = row,
	})
	pressable(btn, row, 0.97)
	local ic = makeIcon(W, row, o.Icon, W.Metrics.Icon, "SubText")
	if ic then
		ic.AnchorPoint = Vector2.new(1, 0.5)
		ic.Position = UDim2.new(1, -14, 0.5, 0)
	end
	btn.MouseEnter:Connect(function()
		tween(row, { BackgroundColor3 = W.Theme.Stroke })
	end)
	btn.MouseLeave:Connect(function()
		tween(row, { BackgroundColor3 = W.Theme.Element })
	end)
	btn.MouseButton1Down:Connect(function()
		tween(row, { BackgroundColor3 = W.Theme.Stroke:Lerp(W.Theme.Accent, 0.22) }, 0.08)
	end)
	local disabled = false
	btn.MouseButton1Click:Connect(function()
		if disabled then
			return
		end
		row.BackgroundColor3 = W.Theme.Accent
		tween(row, { BackgroundColor3 = W.Theme.Element }, 0.3)
		fire(o.Callback)
	end)

	local obj = {}
	function obj:SetText(t)
		lbl.Text = t
	end
	function obj:SetDisabled(v)
		disabled = v and true or false
		lbl.TextTransparency = disabled and 0.55 or 0
		if ic then
			ic.ImageTransparency = disabled and 0.55 or 0
		end
	end
	function obj:Fire()
		if not disabled then
			fire(o.Callback)
		end
	end
	return obj
end
