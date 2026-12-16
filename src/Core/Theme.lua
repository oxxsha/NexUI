-- NexUI | Core/Theme | Font, binding warna ke tema (bind/refreshTheme), mixin Themable, stroke dan label.
local NX = ...

local Library, create, fire, tween = NX.Library, NX.create, NX.fire, NX.tween

local FONT_ENUM = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
}

local function fontFace(owner, weight)
	local family = owner.FontFamily
	if family then
		return Font.new(family, Enum.FontWeight[weight] or Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	end
	return Font.fromEnum(FONT_ENUM[weight] or Enum.Font.Gotham)
end

----------------------------------------------------------------------
-- Theme binding: warna dihitung dari tema, jadi bisa diganti saat runtime
----------------------------------------------------------------------

local function resolverFor(src)
	if type(src) == "function" then
		return src
	end
	return function(t)
		return t[src]
	end
end

-- src = nama key tema ("Accent") atau function(theme) -> nilai
local function bind(owner, inst, prop, src)
	local fn = resolverFor(src)
	local props = owner._binds[inst]
	if not props then
		props = {}
		owner._binds[inst] = props
	end
	props[prop] = fn
	inst[prop] = fn(owner.Theme)
	return inst
end

local function refreshTheme(owner)
	for inst, props in pairs(owner._binds) do
		if inst.Parent then
			local goal = {}
			for prop, fn in pairs(props) do
				goal[prop] = fn(owner.Theme)
			end
			tween(inst, goal, 0.2)
		end
	end
	for _, cb in ipairs(owner._themeCbs) do
		fire(cb, owner.Theme)
	end
end

local function initTheme(owner, opts)
	local style = Library.DefaultStyle
	if opts.Style and Library.Presets[opts.Style] then
		style = opts.Style
	end
	local mode = Library.DefaultMode
	if opts.Mode and Library.Presets[style][opts.Mode] then
		mode = opts.Mode
	end
	owner._style = style
	owner._mode = mode
	owner._binds = setmetatable({}, { __mode = "k" })
	owner._themeCbs = {}
	owner.FontFamily = opts.FontFamily or Library.FontFamily

	local theme = table.clone(Library.Presets[style][mode])
	for k, v in pairs(opts.Theme or {}) do
		theme[k] = v
	end
	if opts.Accent then
		theme.Accent = opts.Accent
	end
	owner._accent = opts.Accent or (opts.Theme and opts.Theme.Accent) or nil
	owner.Theme = theme
end

-- Mixin untuk Window dan Dock
local Themable = {}

function Themable:GetTheme()
	return self.Theme
end

function Themable:_applyPreset()
	local base = Library.Presets[self._style][self._mode]
	for k, v in pairs(base) do
		self.Theme[k] = v
	end
	if self._accent then
		self.Theme.Accent = self._accent
	end
	refreshTheme(self)
end

function Themable:SetAccent(color)
	self._accent = color
	self.Theme.Accent = color
	refreshTheme(self)
end

function Themable:SetMode(mode)
	if not Library.Presets[self._style][mode] then
		return
	end
	self._mode = mode
	self:_applyPreset()
end

function Themable:SetStyle(style)
	local preset = Library.Presets[style]
	if not preset then
		return
	end
	self._style = style
	if not preset[self._mode] then
		self._mode = "Dark"
	end
	self:_applyPreset()
end

function Themable:SetTheme(tbl)
	for k, v in pairs(tbl or {}) do
		self.Theme[k] = v
	end
	if tbl and tbl.Accent then
		self._accent = tbl.Accent
	end
	refreshTheme(self)
end

function Themable:OnThemeChanged(fn)
	table.insert(self._themeCbs, fn)
end

local function stroke(owner, src, thickness)
	local s = create("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	bind(owner, s, "Color", src or "Stroke")
	return s
end

-- TextLabel dengan font + warna dari tema
local function label(owner, props, weight, colorSrc)
	props.BackgroundTransparency = 1
	props.FontFace = fontFace(owner, weight or "Medium")
	local inst = create("TextLabel", props)
	bind(owner, inst, "TextColor3", colorSrc or "Text")
	return inst
end

local function activeColor(t)
	return t.Element:Lerp(t.Accent, 0.14)
end

NX.Themable = Themable
NX.activeColor = activeColor
NX.bind = bind
NX.fontFace = fontFace
NX.initTheme = initTheme
NX.label = label
NX.stroke = stroke
