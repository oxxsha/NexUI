-- NexUI | Elements/Stepper | AddStepper.
local NX = ...

local pressable = NX.pressable

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, isPointer = NX.create, NX.fire, NX.fontFace, NX.isPointer
local label, newRow, rowLabel, stroke = NX.label, NX.newRow, NX.rowLabel, NX.stroke

-- Angka dengan tombol - / +. Tahan tombol untuk mengulang otomatis.
function Elements:AddStepper(o)
	o = o or {}
	local W = self.Window
	local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
	local S = W.Metrics.Touch and 30 or 26
	local VALUE_W = 56
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Stepper", S * 2 + VALUE_W + 20)

	local holder = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(S * 2 + VALUE_W, S),
		BackgroundTransparency = 1,
		Parent = row,
	})
	local function stepButton(text, anchorX)
		local b = create("TextButton", {
			AnchorPoint = Vector2.new(anchorX, 0),
			Position = UDim2.fromScale(anchorX, 0),
			Size = UDim2.fromOffset(S, S),
			AutoButtonColor = false,
			FontFace = fontFace(W, "Bold"),
			Text = text,
			TextSize = W.Metrics.Text + 3,
			Parent = holder,
		}, { corner(R.Row - 3), stroke(W, "Stroke") })
		bind(W, b, "BackgroundColor3", "Background")
		bind(W, b, "TextColor3", "Text")
		pressable(b, b, 0.86)
		return b
	end
	local minus = stepButton("-", 0)
	local plus = stepButton("+", 1)
	local valueLabel = label(W, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(VALUE_W, S),
		Text = "",
		TextSize = W.Metrics.Text,
		Parent = holder,
	}, "Bold", "Text")

	local value = min
	local obj = {}
	function obj:Set(val, silent)
		val = math.clamp(math.floor((val - min) / inc + 0.5) * inc + min, min, max)
		local changed = (val ~= value)
		value = val
		valueLabel.Text = tostring(math.floor(val * 1000 + 0.5) / 1000) .. (o.Suffix or "")
		if changed and not silent then
			fire(o.Callback, val)
		end
	end
	function obj:Get()
		return value
	end

	local function holdable(btn, dir)
		local token = 0
		btn.InputBegan:Connect(function(input)
			if not isPointer(input) then
				return
			end
			token = token + 1
			local my = token
			obj:Set(value + dir * inc)
			task.spawn(function()
				task.wait(0.4)
				while token == my and btn.Parent do
					obj:Set(value + dir * inc)
					task.wait(0.07)
				end
			end)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and token == my then
					token = token + 1
				end
			end)
		end)
		btn.MouseLeave:Connect(function()
			token = token + 1
		end)
	end
	holdable(minus, -1)
	holdable(plus, 1)

	obj:Set(o.Default or min, true)
	return obj
end
