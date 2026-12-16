-- NexUI | Core/Gui | ScreenGui: pilih parent (gethui/CoreGui/PlayerGui) dan ukuran layar tersedia.
local NX = ...

local CoreGui, Library, Players, create = NX.CoreGui, NX.Library, NX.Players, NX.create

local function pickParent()
	if Library.Parent then
		return Library.Parent
	end
	if Library.ParentMode ~= "PlayerGui" then
		if type(gethui) == "function" then
			local ok, ui = pcall(gethui)
			if ok and typeof(ui) == "Instance" then
				return ui
			end
		end
		if CoreGui then
			-- Di Studio parenting ke CoreGui gagal (tanpa izin), di executor berhasil.
			local ok = pcall(function()
				local f = Instance.new("Folder")
				f.Parent = CoreGui
				f:Destroy()
			end)
			if ok then
				return CoreGui
			end
		end
	end
	local lp = Players.LocalPlayer
	if not lp then
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		lp = Players.LocalPlayer
	end
	return lp:WaitForChild("PlayerGui")
end

local function newScreenGui(name, displayOrder)
	local gui = create("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = displayOrder or 100,
	})
	if type(syn) == "table" and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, gui)
	end
	gui.Parent = pickParent()
	pcall(function()
		gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	end)
	return gui
end

local function availableSize(gui)
	local a = gui.AbsoluteSize
	if a.X < 10 or a.Y < 10 then
		local cam = workspace.CurrentCamera
		a = cam and cam.ViewportSize or Vector2.new(1280, 720)
	end
	return a
end

local function guiOrigin(gui)
	local o = Vector2.zero
	pcall(function()
		o = gui.AbsolutePosition
	end)
	return o
end

NX.availableSize = availableSize
NX.guiOrigin = guiOrigin
NX.newScreenGui = newScreenGui
