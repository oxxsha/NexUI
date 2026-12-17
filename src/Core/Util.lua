-- NexUI | Core/Util | Pembantu dasar: create, corner, padding, tween, fire, deteksi pointer.
local NX = ...

local Library, TweenService = NX.Library, NX.TweenService

local function create(class, props, children)
	local inst = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			inst[k] = v
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	inst.Parent = parent
	return inst
end

local function corner(r)
	return create("UICorner", { CornerRadius = UDim.new(0, r or 6) })
end

local function circle()
	return create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

local function padding(p)
	local u = UDim.new(0, p)
	return create("UIPadding", { PaddingTop = u, PaddingBottom = u, PaddingLeft = u, PaddingRight = u })
end

local function tween(inst, props, t, style, dir)
	local tw = TweenService:Create(
		inst,
		TweenInfo.new(Library.ReduceMotion and 0 or (t or 0.15), style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end

local function fire(cb, ...)
	if not cb then
		return
	end
	task.spawn(function(...)
		local ok, err = pcall(cb, ...)
		if not ok then
			warn("[NexUI] callback error: " .. tostring(err))
		end
	end, ...)
end

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

NX.circle = circle
NX.corner = corner
NX.create = create
NX.fire = fire
NX.isMove = isMove
NX.isPointer = isPointer
NX.padding = padding
NX.tween = tween
