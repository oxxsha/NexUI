-- NexUI | Core/Themes | Preset tema Nex dan Geist (Dark/Light) serta swatch aksen bawaan.
local NX = ...

local Library = NX.Library

Library.Presets = {
	-- Gaya default, sama dengan mockup.
	Nex = {
		Dark = {
			Background = Color3.fromRGB(24, 24, 29),
			Surface = Color3.fromRGB(31, 31, 38),
			Element = Color3.fromRGB(40, 40, 49),
			Stroke = Color3.fromRGB(58, 58, 70),
			Text = Color3.fromRGB(235, 235, 240),
			SubText = Color3.fromRGB(150, 150, 165),
			Accent = Color3.fromRGB(99, 102, 241),
		},
		Light = {
			Background = Color3.fromRGB(243, 243, 247),
			Surface = Color3.fromRGB(255, 255, 255),
			Element = Color3.fromRGB(236, 236, 242),
			Stroke = Color3.fromRGB(214, 214, 224),
			Text = Color3.fromRGB(24, 24, 32),
			SubText = Color3.fromRGB(110, 110, 128),
			Accent = Color3.fromRGB(99, 102, 241),
		},
	},
	-- Skala abu-abu Vercel Geist. Dark memakai nilai resmi (#1a1a1a, #2e2e2e,
	-- #ededed, #a0a0a0, biru #006efe). Light adalah pendekatan dari skala Geist.
	Geist = {
		Dark = {
			Background = Color3.fromRGB(0, 0, 0),
			Surface = Color3.fromRGB(10, 10, 10),
			Element = Color3.fromRGB(26, 26, 26),
			Stroke = Color3.fromRGB(46, 46, 46),
			Text = Color3.fromRGB(237, 237, 237),
			SubText = Color3.fromRGB(160, 160, 160),
			Accent = Color3.fromRGB(0, 110, 254),
		},
		Light = {
			Background = Color3.fromRGB(255, 255, 255),
			Surface = Color3.fromRGB(250, 250, 250),
			Element = Color3.fromRGB(242, 242, 242),
			Stroke = Color3.fromRGB(235, 235, 235),
			Text = Color3.fromRGB(23, 23, 23),
			SubText = Color3.fromRGB(102, 102, 102),
			Accent = Color3.fromRGB(0, 114, 245),
		},
	},
}

-- Kompatibel dengan v1/v2 (dulu Library.Theme dipakai sebagai tema default).
Library.Theme = Library.Presets.Nex.Dark

-- Warna swatch default untuk AddAccentPicker (sama dengan gambar).
Library.AccentPresets = {
	{ Name = "Indigo", Color = Color3.fromRGB(99, 102, 241) },
	{ Name = "Pink", Color = Color3.fromRGB(236, 72, 153) },
	{ Name = "Green", Color = Color3.fromRGB(34, 197, 94) },
	{ Name = "Amber", Color = Color3.fromRGB(245, 158, 11) },
}
