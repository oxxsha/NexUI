-- NexUI | Elements/Image | AddImage.
local NX = ...

local Elements, Library, R, TweenService = NX.Elements, NX.Library, NX.R, NX.TweenService
local bind, corner, create, label = NX.bind, NX.corner, NX.create, NX.label
local stroke, tween = NX.stroke, NX.tween

function Elements:AddImage(o)
	o = o or {}
	local W = self.Window
	self._order = (self._order or 0) + 1
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, o.Height or 110),
		LayoutOrder = self._order,
		ClipsDescendants = true,
		Parent = self.Container,
	}, { corner(R.Row), stroke(W, "Stroke") })
	bind(W, frame, "BackgroundColor3", "Element")

	local img = create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ScaleType = o.ScaleType or Enum.ScaleType.Crop,
		Parent = frame,
	})
	local grad = create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.88),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Offset = Vector2.new(-1, 0),
	})
	local shimmer = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = frame,
	}, { grad })
	local shine = TweenService:Create(
		grad,
		TweenInfo.new(1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
		{ Offset = Vector2.new(1, 0) }
	)

	if o.Caption then
		label(W, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 10, 1, -8),
			Size = UDim2.new(1, -20, 0, 18),
			Text = o.Caption,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.new(1, 1, 1),
			TextStrokeTransparency = 0.6,
			ZIndex = 3,
			Parent = frame,
		}, "Bold", function()
			return Color3.new(1, 1, 1)
		end)
	end

	local obj = {}
	function obj:Set(src)
		img.Image = Library:ResolveImage(src)
		img.ImageTransparency = 1
		shimmer.Visible = true
		shine:Play()
		task.spawn(function()
			local t0 = os.clock()
			while img.Parent and not img.IsLoaded and os.clock() - t0 < 6 do
				task.wait(0.1)
			end
			if not img.Parent then
				return
			end
			shine:Cancel()
			shimmer.Visible = false
			tween(img, { ImageTransparency = 0 }, 0.4)
		end)
	end
	if o.Image or o.Src then
		obj:Set(o.Image or o.Src)
	end
	return obj
end
