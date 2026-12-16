-- NexUI | Elements/TextBox | AddTextBox.
local NX = ...

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, newRow = NX.create, NX.fire, NX.fontFace, NX.newRow
local rowLabel, stroke = NX.rowLabel, NX.stroke

function Elements:AddTextBox(o)
	o = o or {}
	local W = self.Window
	local row = newRow(self)
	rowLabel(self, row, o.Name or "TextBox", 164)
	local box = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.new(0, 144, 1, -14),
		FontFace = fontFace(W, "Regular"),
		Text = o.Default or "",
		PlaceholderText = o.Placeholder or "...",
		TextSize = W.Metrics.Text - 1,
		ClearTextOnFocus = false,
		Parent = row,
	}, { corner(R.Row - 3), stroke(W, "Stroke") })
	bind(W, box, "BackgroundColor3", "Background")
	bind(W, box, "TextColor3", "Text")
	bind(W, box, "PlaceholderColor3", "SubText")
	box.FocusLost:Connect(function(enter)
		fire(o.Callback, box.Text, enter)
	end)
	local obj = {}
	function obj:Set(t)
		box.Text = t
	end
	function obj:Get()
		return box.Text
	end
	return obj
end
