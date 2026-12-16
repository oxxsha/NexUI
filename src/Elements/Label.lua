-- NexUI | Elements/Label | AddLabel.
local NX = ...

local Elements, bind, fontFace, newRow = NX.Elements, NX.bind, NX.fontFace, NX.newRow
local rowLabel = NX.rowLabel

function Elements:AddLabel(text)
	local W = self.Window
	local row = newRow(self, 32)
	local lbl = rowLabel(self, row, text or "Label")
	bind(W, lbl, "TextColor3", "SubText")
	lbl.FontFace = fontFace(W, "Regular")
	local obj = {}
	function obj:Set(t)
		lbl.Text = t
	end
	return obj
end
