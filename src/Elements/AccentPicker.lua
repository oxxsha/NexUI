-- NexUI | Elements/AccentPicker | AddAccentPicker.
local NX = ...

local Elements, Library, fire = NX.Elements, NX.Library, NX.fire

-- Swatch yang langsung mengganti Accent seluruh UI.
function Elements:AddAccentPicker(o)
	o = o or {}
	local W = self.Window
	local colors = {}
	for _, a in ipairs(o.Colors or Library.AccentPresets) do
		table.insert(colors, (typeof(a) == "table") and a.Color or a)
	end
	local picker = self:AddColorSwatches({
		Name = o.Name or "Accent",
		Colors = colors,
		Default = W.Theme.Accent,
		Callback = function(color, i)
			W:SetAccent(color)
			fire(o.Callback, color, i)
		end,
	})
	W:OnThemeChanged(function()
		picker:SetColor(W.Theme.Accent, true)
	end)
	return picker
end
