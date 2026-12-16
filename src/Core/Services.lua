-- NexUI | Core/Services | Service Roblox (cloneref bila ada) dan referensi script host.
local NX = ...

-- Executor: cloneref (kalau ada) dipakai untuk semua service.
local cloneref = cloneref or function(x)
	return x
end
local function getService(name)
	local ok, s = pcall(game.GetService, game, name)
	if ok and s then
		local ok2, c = pcall(cloneref, s)
		return ok2 and c or s
	end
	return nil
end

pcall(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
end)

local TweenService = getService("TweenService")
local UserInputService = getService("UserInputService")
local Players = getService("Players")
local GuiService = getService("GuiService")
local HttpService = getService("HttpService")
local CoreGui = getService("CoreGui")
local RunService = getService("RunService")

-- `script` hanya ada di Studio; di executor nilnya.
local hostScript
do
	local ok, s = pcall(function()
		return script
	end)
	if ok and typeof(s) == "Instance" then
		hostScript = s
	end
end

NX.CoreGui = CoreGui
NX.GuiService = GuiService
NX.HttpService = HttpService
NX.Players = Players
NX.TweenService = TweenService
NX.UserInputService = UserInputService
NX.hostScript = hostScript
NX.RunService = RunService
