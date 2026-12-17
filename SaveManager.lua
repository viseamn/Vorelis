return function(vorelis)
	local HttpService = cloneref(game:GetService("HttpService"))

	vorelis.SelectedConfig = nil
	vorelis.ConfigFolder = "Vorelis/Configs"

	if isfolder and not isfolder(vorelis.ConfigFolder) then
		makefolder(vorelis.ConfigFolder)
	end

	vorelis.GetConfig = function(self, created)
		local config = {}

		for k, v in vorelis.Flags, nil, nil do
			if typeof(v) == "Color3" then
				config[k] = {
					__color = v:ToHex()
				}
			else
				config[k] = v
			end
		end

		local themeColors = {}

		for _, v in vorelis.ThemeKeys, nil, nil do
			themeColors[v] = vorelis.Theme[v]:ToHex()
		end

		themeColors.Accent = vorelis.Theme.Accent:ToHex()
		themeColors.Ripple = vorelis.Theme.Ripple:ToHex()
		config.__preset = vorelis.PresetName
		config.__theme = themeColors
		config.__created = created or os.date("%d.%m.%Y")

		return HttpService:JSONEncode(config)
	end
	vorelis.LoadConfig = function(self, json)
		local data = HttpService:JSONDecode(json)

		vorelis.Silent = true

		if data.__preset then
			vorelis:SetPreset(data.__preset)
		end

		for k, v in data, nil, nil do
			local setFlag = vorelis.SetFlags[k]

			if setFlag then
				if type(v) == "table" and v.__color then
					pcall(function()
						setFlag(Color3.fromHex(v.__color), v.__alpha)
					end)
				else
					pcall(setFlag, v)
				end
			end
		end

		if type(data.__theme) == "table" then
			for k, v in data.__theme, nil, nil do
				local ok, color = pcall(Color3.fromHex, v)

				if ok then
					vorelis.Theme[k] = color
				end
			end

			vorelis:UpdateThemeDerived()
			vorelis.ThemeDirty = true
		end

		vorelis.Silent = false
	end
	vorelis.ConfigPath = function(_, name)
		return vorelis.ConfigFolder .. "/" .. name .. ".json"
	end

	vorelis.ConfigExists = function(_, name)
		return isfile(vorelis:ConfigPath(name))
	end

	vorelis.ListConfigs = function()
		local names = {}

		if listfiles then
			for _, path in listfiles(vorelis.ConfigFolder) do
				local name = string.match(path, "([^/\\]+)%.json$")

				if name then
					table.insert(names, name)
				end
			end
		end

		return names
	end

	vorelis.SaveConfig = function(_, name)
		local path = vorelis:ConfigPath(name)
		local created

		pcall(function()
			created = HttpService:JSONDecode(readfile(path)).__created
		end)
		writefile(path, vorelis:GetConfig(created))
	end

	vorelis.ApplyConfig = function(_, name)
		vorelis:LoadConfig(readfile(vorelis:ConfigPath(name)))
	end

	vorelis.DeleteConfig = function(_, name)
		if vorelis:ConfigExists(name) then
			delfile(vorelis:ConfigPath(name))
		end

		if vorelis.SelectedConfig == name then
			vorelis.SelectedConfig = nil
		end
	end
end
