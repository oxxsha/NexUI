-- NexUI | Components/Notify | Notifikasi: slot bertumpuk, geser dan fade masuk/keluar.
local NX = ...

local R, bind, corner = NX.R, NX.bind, NX.corner
local create, label, makeIcon, padding = NX.create, NX.label, NX.makeIcon, NX.padding
local stroke, tween = NX.stroke, NX.tween

local TYPES = {
	Success = { "check", Color3.fromRGB(34, 197, 94) },
	Warning = { "info", Color3.fromRGB(245, 158, 11) },
	Error = { "x", Color3.fromRGB(239, 68, 68) },
	Info = { "info", nil },
}

local SLIDE = 36 -- jarak geser masuk / keluar (px)

-- Notifikasi. Tiap notifikasi punya "slot" (holder) yang tingginya di-tween, jadi
-- notifikasi lain bergeser halus saat yang baru masuk atau yang lama pergi, tidak melompat.
local function notify(self, o)
	o = o or {}
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = self._notifHolder,
	})
	local n = create("CanvasGroup", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.fromOffset(SLIDE, 0),
		GroupTransparency = 1,
		Parent = holder,
	}, { corner(R.Row + 2), stroke(self, "Stroke"), padding(12) })
	bind(self, n, "BackgroundColor3", "Surface")

	local ty = TYPES[o.Type or ""]
	local ic = makeIcon(self, n, o.Icon or (ty and ty[1]), 18, function(t)
		return (ty and ty[2]) or t.Accent
	end)
	local textX = ic and 28 or 0
	label(self, {
		Position = UDim2.fromOffset(textX, 0),
		Size = UDim2.new(1, -textX, 0, 18),
		Text = o.Title or "Notification",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = n,
	}, "Bold", "Text")
	label(self, {
		Position = UDim2.fromOffset(textX, 20),
		Size = UDim2.new(1, -textX, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = o.Content or "",
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = n,
	}, "Regular", "SubText")

	-- Masuk: tunggu layout selesai (tinggi otomatis), lalu buka slot + geser + fade.
	task.spawn(function()
		for _ = 1, 10 do
			if n.AbsoluteSize.Y > 0 then
				break
			end
			task.wait()
		end
		if not holder.Parent then
			return
		end
		local h = n.AbsoluteSize.Y
		if h <= 0 then
			h = 64
		end
		tween(holder, { Size = UDim2.new(1, 0, 0, h) }, 0.38, Enum.EasingStyle.Quint)
		tween(n, { Position = UDim2.fromOffset(0, 0) }, 0.55, Enum.EasingStyle.Quint)
		tween(n, { GroupTransparency = 0 }, 0.28, Enum.EasingStyle.Quad)
	end)

	-- Keluar: fade + geser keluar, lalu slot menutup supaya yang di bawah naik halus.
	task.delay(o.Duration or 4, function()
		if not holder.Parent then
			return
		end
		tween(n, { GroupTransparency = 1 }, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(n, { Position = UDim2.fromOffset(SLIDE, 0) }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.wait(0.2)
		if not holder.Parent then
			return
		end
		tween(holder, { Size = UDim2.new(1, 0, 0, 0) }, 0.32, Enum.EasingStyle.Quint).Completed:Wait()
		holder:Destroy()
	end)
end

NX.notify = notify
