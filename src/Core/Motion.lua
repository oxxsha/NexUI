-- NexUI | Core/Motion | Feedback tekan dan mode hemat animasi (Library:SetReduceMotion).
local NX = ...

local Library = NX.Library
local create, tween = NX.create, NX.tween

-- Tekan = target mengecil sedikit, lepas = membal kembali. Satu gaya untuk semua tombol.
local function pressable(button, target, depth)
	target = target or button
	local sc = create("UIScale", { Scale = 1, Parent = target })
	local function release()
		tween(sc, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
	end
	button.MouseButton1Down:Connect(function()
		tween(sc, { Scale = depth or 0.95 }, 0.09, Enum.EasingStyle.Quad)
	end)
	button.MouseButton1Up:Connect(release)
	button.MouseLeave:Connect(release)
	return sc
end

-- true = semua animasi selesai seketika (HP lemah, atau preferensi pengguna).
function Library:SetReduceMotion(v)
	Library.ReduceMotion = v and true or false
end

NX.pressable = pressable
