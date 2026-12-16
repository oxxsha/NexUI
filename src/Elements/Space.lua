-- NexUI | Elements/Space | AddSpace.
local NX = ...

local Elements, create = NX.Elements, NX.create

function Elements:AddSpace(h)
	self._order = (self._order or 0) + 1
	create("Frame", {
		Size = UDim2.new(1, 0, 0, h or 12),
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Container,
	})
end
