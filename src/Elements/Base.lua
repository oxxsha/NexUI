-- NexUI | Elements/Base | Tabel Elements + pembantu baris (newRow, rowLabel).
local NX = ...

local R, bind, corner, create = NX.R, NX.bind, NX.corner, NX.create
local label, stroke = NX.label, NX.stroke

local Elements = {}

local function newRow(self, height)
	local W = self.Window
	self._order = (self._order or 0) + 1
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, height or W.Metrics.Row),
		LayoutOrder = self._order,
		Parent = self.Container,
	}, { corner(R.Row), stroke(W, "Stroke") })
	bind(W, row, "BackgroundColor3", "Element")
	if W._glass then
		row.BackgroundTransparency = W._glass
	end
	if W._rowReg then
		W._rowReg[row] = { owner = self }
	end
	self._lastRow = row
	return row
end

local function rowLabel(self, row, text, rightPad)
	local W = self.Window
	local reg = W._rowReg and W._rowReg[row]
	if reg then
		reg.text = tostring(text)
	end
	return label(W, {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -(14 + (rightPad or 14)), 1, 0),
		Text = text,
		TextSize = W.Metrics.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	}, "Medium", "Text")
end

NX.Elements = Elements
NX.newRow = newRow
NX.rowLabel = rowLabel
