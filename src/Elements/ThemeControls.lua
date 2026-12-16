-- NexUI | Elements/ThemeControls | AddThemeControls.
local NX = ...

local Elements, Library = NX.Elements, NX.Library

-- Paket siap pakai untuk tab Theme: Accent + Mode (+ Style kalau ShowStyle = true).
function Elements:AddThemeControls(o)
	o = o or {}
	local W = self.Window
	local out = {}
	out.Accent = self:AddAccentPicker({ Name = o.AccentName or "Accent", Colors = o.Colors })
	out.Mode = self:AddDropdown({
		Name = o.ModeName or "Mode",
		Options = { "Dark", "Light" },
		Default = W._mode,
		Callback = function(v)
			W:SetMode(v)
		end,
	})
	if o.ShowStyle then
		local names = {}
		for name in pairs(Library.Presets) do
			table.insert(names, name)
		end
		table.sort(names)
		out.Style = self:AddDropdown({
			Name = o.StyleName or "Style",
			Options = names,
			Default = W._style,
			Callback = function(v)
				W:SetStyle(v)
			end,
		})
	end
	W:OnThemeChanged(function()
		out.Mode:Set(W._mode, true)
		if out.Style then
			out.Style:Set(W._style, true)
		end
	end)
	return out
end
