-- NexUI | Elements/Paragraph | AddParagraph.
local NX = ...

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, label, padding, stroke = NX.create, NX.label, NX.padding, NX.stroke

-- Teks panjang yang otomatis wrap (cocok untuk tab About).
function Elements:AddParagraph(o)
	if type(o) == "string" then
		o = { Content = o }
	end
	o = o or {}
	local W = self.Window
	self._order = (self._order or 0) + 1
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._order,
		Parent = self.Container,
	}, {
		corner(R.Row),
		stroke(W, "Stroke"),
		padding(12),
		create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	bind(W, row, "BackgroundColor3", "Element")
	if o.Title then
		label(W, {
			Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = 1,
			Text = o.Title,
			TextSize = W.Metrics.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		}, "Bold", "Text")
	end
	local body = label(W, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Text = o.Content or "",
		TextSize = W.Metrics.Text - 1,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = row,
	}, "Regular", "SubText")
	local obj = {}
	function obj:Set(t)
		body.Text = t
	end
	return obj
end
