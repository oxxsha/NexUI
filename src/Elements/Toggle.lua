-- NexUI | Elements/Toggle | AddToggle.
local NX = ...

local pressable = NX.pressable

local Elements, bind, circle, create = NX.Elements, NX.bind, NX.circle, NX.create
local fire, newRow, rowLabel, tween = NX.fire, NX.newRow, NX.rowLabel, NX.tween

function Elements:AddToggle(o)
	o = o or {}
	local W = self.Window
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Toggle", 72)

	local state = false
	local track = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(44, 26),
		Parent = row,
	}, { circle() })
	bind(W, track, "BackgroundColor3", function(t)
		return state and t.Accent or t.Stroke
	end)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = Color3.fromRGB(245, 245, 250),
		Parent = track,
	}, { circle() })
	local hit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	pressable(hit, row, 0.985)

	-- Knob memanjang saat ditekan (efek "liquid"), lalu memantul ke posisi akhir.
	local function knobGoal(pressed)
		local w = pressed and 27 or 20
		local x = state and (41 - w) or 3
		return { Size = UDim2.fromOffset(w, 20), Position = UDim2.new(0, x, 0.5, 0) }
	end

	local obj = {}
	function obj:Set(v, silent)
		state = v and true or false
		tween(track, { BackgroundColor3 = state and W.Theme.Accent or W.Theme.Stroke }, 0.25)
		tween(knob, knobGoal(false), 0.4, Enum.EasingStyle.Back)
		if not silent then
			fire(o.Callback, state)
		end
	end
	function obj:Get()
		return state
	end
	hit.MouseButton1Down:Connect(function()
		tween(knob, knobGoal(true), 0.2, Enum.EasingStyle.Quint)
	end)
	hit.MouseButton1Up:Connect(function()
		tween(knob, knobGoal(false), 0.3, Enum.EasingStyle.Back)
	end)
	hit.MouseLeave:Connect(function()
		tween(knob, knobGoal(false), 0.3, Enum.EasingStyle.Back)
	end)
	hit.MouseButton1Click:Connect(function()
		obj:Set(not state)
	end)
	if o.Default then
		obj:Set(true, true)
	end
	return obj
end
