-- NexUI | Elements/Divider | AddDivider.
local NX = ...

local Elements, bind, create, label = NX.Elements, NX.bind, NX.create, NX.label

-- Garis pemisah, opsional dengan teks di kiri.
function Elements:AddDivider(text)
	local W = self.Window
	self._order = (self._order or 0) + 1
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, text and 18 or 10),
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	})
	local line = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = row,
	})
	bind(W, line, "BackgroundColor3", "Stroke")
	if text then
		local lbl = label(W, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = text,
			TextSize = 12,
			Parent = row,
		}, "Bold", "SubText")
		-- label() membuat background transparan; di sini dipakai untuk menutup garis
		lbl.BackgroundTransparency = 0
		bind(W, lbl, "BackgroundColor3", "Background")
		create("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
			Parent = lbl,
		})
	end
end
