return function(vorelis)
	vorelis.Theme = {
		Background = Color3.fromRGB(19, 19, 20),
		Sidebar = Color3.fromRGB(20, 20, 20),
		Section = Color3.fromRGB(23, 23, 26),
		Element = Color3.fromRGB(30, 30, 36),
		ElementAlt = Color3.fromRGB(27, 27, 32),
		Selected = Color3.fromRGB(25, 24, 26),
		Line = Color3.fromRGB(29, 29, 37),
		Text = Color3.fromRGB(255, 255, 255),
		DimText = Color3.fromRGB(134, 136, 153),
		Accent = Color3.fromRGB(134, 134, 255),
		Ripple = Color3.fromRGB(146, 146, 255)
	}
	vorelis.Presets = {
		Vorelis = {
			Background = Color3.fromRGB(19, 19, 20),
			Sidebar = Color3.fromRGB(20, 20, 20),
			Section = Color3.fromRGB(23, 23, 26),
			Element = Color3.fromRGB(30, 30, 36),
			ElementAlt = Color3.fromRGB(27, 27, 32),
			Selected = Color3.fromRGB(25, 24, 26),
			Line = Color3.fromRGB(29, 29, 37),
			Text = Color3.fromRGB(255, 255, 255),
			DimText = Color3.fromRGB(134, 136, 153),
			Accent = Color3.fromRGB(134, 134, 255),
			Ripple = Color3.fromRGB(146, 146, 255)
		},
		Crimson = {
			Background = Color3.fromRGB(20, 17, 18),
			Sidebar = Color3.fromRGB(21, 18, 19),
			Section = Color3.fromRGB(26, 22, 24),
			Element = Color3.fromRGB(36, 29, 32),
			ElementAlt = Color3.fromRGB(32, 26, 29),
			Selected = Color3.fromRGB(28, 23, 25),
			Line = Color3.fromRGB(37, 29, 33),
			Text = Color3.fromRGB(255, 245, 247),
			DimText = Color3.fromRGB(168, 140, 148),
			Accent = Color3.fromRGB(245, 93, 97),
			Ripple = Color3.fromRGB(255, 120, 124)
		},
		Ocean = {
			Background = Color3.fromRGB(15, 18, 23),
			Sidebar = Color3.fromRGB(16, 19, 24),
			Section = Color3.fromRGB(19, 24, 31),
			Element = Color3.fromRGB(26, 33, 43),
			ElementAlt = Color3.fromRGB(23, 29, 38),
			Selected = Color3.fromRGB(21, 26, 34),
			Line = Color3.fromRGB(28, 35, 46),
			Text = Color3.fromRGB(235, 242, 255),
			DimText = Color3.fromRGB(136, 150, 172),
			Accent = Color3.fromRGB(64, 156, 255),
			Ripple = Color3.fromRGB(96, 176, 255)
		},
		Emerald = {
			Background = Color3.fromRGB(15, 20, 17),
			Sidebar = Color3.fromRGB(16, 21, 18),
			Section = Color3.fromRGB(19, 26, 22),
			Element = Color3.fromRGB(26, 36, 30),
			ElementAlt = Color3.fromRGB(23, 32, 27),
			Selected = Color3.fromRGB(21, 28, 24),
			Line = Color3.fromRGB(28, 40, 34),
			Text = Color3.fromRGB(236, 248, 242),
			DimText = Color3.fromRGB(134, 162, 147),
			Accent = Color3.fromRGB(60, 220, 140),
			Ripple = Color3.fromRGB(100, 235, 165)
		},
		Gold = {
			Background = Color3.fromRGB(21, 19, 15),
			Sidebar = Color3.fromRGB(22, 20, 16),
			Section = Color3.fromRGB(27, 24, 19),
			Element = Color3.fromRGB(37, 33, 25),
			ElementAlt = Color3.fromRGB(33, 29, 22),
			Selected = Color3.fromRGB(29, 26, 20),
			Line = Color3.fromRGB(43, 38, 29),
			Text = Color3.fromRGB(255, 248, 235),
			DimText = Color3.fromRGB(164, 152, 128),
			Accent = Color3.fromRGB(240, 180, 60),
			Ripple = Color3.fromRGB(250, 200, 95)
		}
	}
	vorelis.PresetList = {
		"Vorelis",
		"Crimson",
		"Ocean",
		"Emerald",
		"Gold"
	}
	vorelis.ThemeKeys = {
		"Background",
		"Sidebar",
		"Section",
		"Element",
		"ElementAlt",
		"Selected",
		"Line",
		"Text",
		"DimText"
	}

	vorelis.ThemingStuff = {}
	vorelis.ThemeMap = {}
	vorelis.AccentGradients = {}
	vorelis.ThemeDirty = false

	vorelis.UpdateThemeDerived = function()
		local Theme = vorelis.Theme

		Theme.AccentDark = Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.35)
		Theme.CheckColor = Color3.new(0, 0, 0)
	end

	vorelis:UpdateThemeDerived()

	vorelis.AddToTheme = function(self, properties)
		local Instance_ = self.Instance
		local entry = {
			Item = Instance_,
			Properties = properties
		}

		for k, v in properties, nil, nil do
			if type(v) == "string" then
				Instance_[k] = vorelis.Theme[v]
			else
				Instance_[k] = v()
			end
		end

		table.insert(vorelis.ThemingStuff, entry)
		vorelis.ThemeMap[Instance_] = entry

		return self
	end
	vorelis.ChangeItemTheme = function(self, properties)
		local Instance_ = self.Instance

		if not vorelis.ThemeMap[Instance_] then
			return
		end

		vorelis.ThemeMap[Instance_].Properties = properties
	end
	vorelis.RegisterGradient = function(self, gradient)
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, vorelis.Theme.Accent),
			ColorSequenceKeypoint.new(1, vorelis.Theme.AccentDark)
		})
		table.insert(vorelis.AccentGradients, gradient)
	end
	vorelis.ApplyThemeInstant = function()
		for _, v in vorelis.ThemingStuff, nil, nil do
			for k, themeKey in v.Properties, nil, nil do
				if type(themeKey) == "string" then
					v.Item[k] = vorelis.Theme[themeKey]
				elseif type(themeKey) == "function" then
					v.Item[k] = themeKey()
				end
			end
		end

		for _, v in vorelis.AccentGradients, nil, nil do
			v.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, vorelis.Theme.Accent),
				ColorSequenceKeypoint.new(1, vorelis.Theme.AccentDark)
			})
		end
	end
	vorelis.SetAccent = function(self, color)
		vorelis.Theme.Accent = color
		vorelis.Theme.Ripple = color:Lerp(Color3.new(1, 1, 1), 0.1)
		vorelis:UpdateThemeDerived()
		vorelis.ThemeDirty = true
	end
	vorelis.PresetName = "Vorelis"
	vorelis.PresetListeners = {}

	vorelis.OnPresetChanged = function(self, listener)
		table.insert(vorelis.PresetListeners, listener)
	end

	vorelis.SetPreset = function(self, presetName)
		local preset = vorelis.Presets[presetName]

		if not preset then
			return
		end

		for k, v in preset, nil, nil do
			vorelis.Theme[k] = v
		end

		vorelis:UpdateThemeDerived()
		vorelis.ThemeDirty = true
		vorelis.PresetName = presetName

		for _, listener in vorelis.PresetListeners do
			vorelis:SafeCall(listener, presetName)
		end
	end
	vorelis.SetThemeColor = function(self, key, color)
		vorelis.Theme[key] = color
		vorelis:UpdateThemeDerived()
		vorelis.ThemeDirty = true
	end

	vorelis.StartThemeWatcher = function()
		vorelis:Connect(cloneref(game:GetService("RunService")).Heartbeat, function()
			if vorelis.ThemeDirty then
				vorelis.ThemeDirty = false
				vorelis:ApplyThemeInstant()
			end
		end)
	end
end
