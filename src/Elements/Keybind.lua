-- NexUI | Elements/Keybind | AddKeybind.
local NX = ...

local Elements, R, UserInputService, bind = NX.Elements, NX.R, NX.UserInputService, NX.bind
local corner, create, fire, fontFace = NX.corner, NX.create, NX.fire, NX.fontFace
local newRow, rowLabel, stroke, tween = NX.newRow, NX.rowLabel, NX.stroke, NX.tween

-- Pengikat tombol keyboard.
-- Klik tombol -> tekan key baru. Escape = batal, Backspace = kosongkan.
-- Callback(key) dipanggil saat bind berubah, Pressed(key) saat key ditekan.
function Elements:AddKeybind(o)
	o = o or {}
	local W = self.Window
	local row = newRow(self)
	rowLabel(self, row, o.Name or "Keybind", 112)

	local key
	local listening = false

	local btn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(92, W.Metrics.Row - 14),
		AutoButtonColor = false,
		FontFace = fontFace(W, "Bold"),
		TextSize = W.Metrics.Text - 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, btn, "BackgroundColor3", "Background")
	bind(W, btn, "TextColor3", function(t)
		return listening and t.Accent or t.SubText
	end)

	local function repaint()
		btn.Text = listening and "..." or (key and key.Name or "None")
		tween(btn, { TextColor3 = listening and W.Theme.Accent or W.Theme.SubText }, 0.1)
	end

	local obj = {}
	function obj:Set(k, silent)
		if type(k) == "string" then
			local ok, e = pcall(function()
				return Enum.KeyCode[k]
			end)
			k = ok and e or nil
		end
		key = k
		repaint()
		if not silent then
			fire(o.Callback, key)
		end
	end
	function obj:Get()
		return key
	end

	btn.MouseButton1Click:Connect(function()
		listening = not listening
		repaint()
	end)

	table.insert(W._conns, UserInputService.InputBegan:Connect(function(input, processed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				if input.KeyCode == Enum.KeyCode.Escape then
					repaint()
				elseif input.KeyCode == Enum.KeyCode.Backspace then
					obj:Set(nil)
				else
					obj:Set(input.KeyCode)
				end
			end
			return
		end
		if not processed and key and input.KeyCode == key then
			fire(o.Pressed, key)
		end
	end))

	if o.Default then
		obj:Set(o.Default, true)
	else
		repaint()
	end
	return obj
end
