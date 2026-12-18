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

	vorelis.GetAutoload = function()
		local path = "Vorelis/autoload.txt"
		local name = isfile(path) and readfile(path) or ""

		if name ~= "" and vorelis:ConfigExists(name) then
			return name
		end

		return nil
	end

	vorelis.SetAutoload = function(_, name)
		writefile("Vorelis/autoload.txt", name or "")
	end

	vorelis.LoadAutoload = function()
		local name = vorelis:GetAutoload()

		if not name then
			return false
		end

		local ok = pcall(vorelis.ApplyConfig, vorelis, name)

		vorelis.Silent = false

		if ok then
			vorelis.SelectedConfig = name
		end

		return ok, name
	end

	vorelis.ExportConfig = function(_, name)
		if not setclipboard or not vorelis:ConfigExists(name) then
			return false
		end

		setclipboard(readfile(vorelis:ConfigPath(name)))

		return true
	end

	vorelis.ImportConfig = function(_, name, json)
		local ok, data = pcall(HttpService.JSONDecode, HttpService, json)

		if not ok or type(data) ~= "table" or not data.__preset then
			return nil
		end

		name = string.gsub(name or "", "[^%w _%-]", "")

		if name == "" then
			name = "Imported"
		end

		local unique = name
		local index = 1

		while vorelis:ConfigExists(unique) do
			index += 1
			unique = name .. " " .. index
		end

		writefile(vorelis:ConfigPath(unique), json)

		return unique
	end

	vorelis.DeleteConfig = function(_, name)
		if vorelis:GetAutoload() == name then
			vorelis:SetAutoload(nil)
		end

		if vorelis:ConfigExists(name) then
			delfile(vorelis:ConfigPath(name))
		end

		if vorelis.SelectedConfig == name then
			vorelis.SelectedConfig = nil
		end
	end
end
