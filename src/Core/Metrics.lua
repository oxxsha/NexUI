-- NexUI | Core/Metrics | Radius sudut dan ukuran komponen (touch vs desktop).
local NX = ...

local UserInputService = NX.UserInputService

-- Radius sudut.
local R = { Window = 14, Bar = 22, Panel = 16, Popup = 16, Row = 10, Item = 10 }

----------------------------------------------------------------------
-- Metrics (touch vs desktop)
----------------------------------------------------------------------

local function getMetrics()
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	return {
		Touch = touch,
		Row = touch and 42 or 40,
		Tab = touch and 40 or 36,
		Tile = touch and 42 or 40,
		Item = touch and 38 or 34,
		Text = touch and 13 or 13,
		Icon = touch and 20 or 18,
	}
end

NX.R = R
NX.getMetrics = getMetrics
