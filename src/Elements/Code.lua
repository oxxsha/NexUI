-- NexUI | Elements/Code | AddCode (blok kode dengan syntax highlight).
local NX = ...

local Elements, R, bind, corner = NX.Elements, NX.R, NX.bind, NX.corner
local create, fire, fontFace, label = NX.create, NX.fire, NX.fontFace, NX.label
local padding, stroke = NX.padding, NX.stroke

-- Syntax highlight Lua sederhana (RichText)
local LUA_KW = {}
for w in string.gmatch(
	"and break do else elseif end false for function if in local nil not or repeat return then true until while continue",
	"%a+"
) do
	LUA_KW[w] = true
end

local function esc(s)
	s = string.gsub(s, "&", "&amp;")
	s = string.gsub(s, "<", "&lt;")
	s = string.gsub(s, ">", "&gt;")
	return s
end

local function hexOf(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function highlight(code, theme)
	local cKw, cStr, cCom, cNum = hexOf(theme.Accent), "#22C55E", hexOf(theme.SubText), "#F59E0B"
	local out, i, n = {}, 1, #code
	local function put(txt, col)
		txt = esc(txt)
		if col then
			out[#out + 1] = '<font color="' .. col .. '">' .. txt .. "</font>"
		else
			out[#out + 1] = txt
		end
	end
	while i <= n do
		local c = string.sub(code, i, i)
		if string.sub(code, i, i + 1) == "--" then
			local e = string.find(code, "\n", i, true) or (n + 1)
			put(string.sub(code, i, e - 1), cCom)
			i = e
		elseif c == '"' or c == "'" then
			local j = i + 1
			while j <= n do
				local d = string.sub(code, j, j)
				if d == "\\" then
					j = j + 2
				elseif d == c then
					break
				else
					j = j + 1
				end
			end
			put(string.sub(code, i, j), cStr)
			i = j + 1
		elseif string.find(c, "[%a_]") then
			local w = string.match(code, "^[%w_]+", i)
			put(w, LUA_KW[w] and cKw or nil)
			i = i + #w
		elseif string.find(c, "%d") then
			local w = string.match(code, "^[%d%.]+", i)
			put(w, cNum)
			i = i + #w
		else
			put(c)
			i = i + 1
		end
	end
	return table.concat(out)
end

function Elements:AddCode(o)
	o = o or {}
	local W = self.Window
	local code = o.Code or ""
	self._order = (self._order or 0) + 1
	local box = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._order,
		ClipsDescendants = true,
		Parent = self.Container,
	}, {
		corner(R.Row),
		stroke(W, "Stroke"),
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	bind(W, box, "BackgroundColor3", "Background")

	local head = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		LayoutOrder = 1,
		BorderSizePixel = 0,
		Parent = box,
	})
	bind(W, head, "BackgroundColor3", "Surface")
	label(W, {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -90, 1, 0),
		Text = o.Title or "code",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = head,
	}, "Bold", "SubText")
	local copy = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(60, 22),
		AutoButtonColor = false,
		Text = "Copy",
		FontFace = fontFace(W, "Bold"),
		TextSize = 11,
		Parent = head,
	}, { corner(6) })
	bind(W, copy, "BackgroundColor3", "Element")
	bind(W, copy, "TextColor3", "Text")

	local scroll = create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, o.Height or 140),
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		CanvasSize = UDim2.new(),
		Parent = box,
	}, { padding(10) })
	bind(W, scroll, "ScrollBarImageColor3", "Stroke")
	local text = create("TextLabel", {
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		FontFace = Font.fromEnum(Enum.Font.Code),
		TextSize = 12,
		RichText = true,
		TextWrapped = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "",
		Parent = scroll,
	})
	bind(W, text, "TextColor3", "Text")

	local function render()
		text.Text = highlight(code, W.Theme)
	end
	render()
	W:OnThemeChanged(render)

	copy.MouseButton1Click:Connect(function()
		local fn = setclipboard or toclipboard
		local ok = type(fn) == "function" and pcall(fn, code)
		copy.Text = ok and "Copied!" or "Gagal"
		task.delay(1.2, function()
			if copy.Parent then
				copy.Text = "Copy"
			end
		end)
		fire(o.OnCopy, code)
	end)

	local obj = {}
	function obj:SetCode(c)
		code = c or ""
		render()
	end
	function obj:Get()
		return code
	end
	return obj
end
