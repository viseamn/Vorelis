return function(vorelis)
	local HttpService = cloneref(game:GetService("HttpService"))

	vorelis.SelectedConfig = nil
	vorelis.ConfigFolder = "Vorelis/Configs"

	if isfolder and not isfolder(vorelis.ConfigFolder) then
		makefolder(vorelis.ConfigFolder)
	end

	vorelis.GetConfig = function(p149, p150)
		local t9 = {}

		for k, v in vorelis.Flags, nil, nil do
			if typeof(v) == "Color3" then
				t9[k] = {
					__color = v:ToHex()
				}
			else
				t9[k] = v
			end
		end

		local t10 = {}

		for _, v in vorelis.ThemeKeys, nil, nil do
			t10[v] = vorelis.Theme[v]:ToHex()
		end

		t10.Accent = vorelis.Theme.Accent:ToHex()
		t9.__theme = t10
		t9.__created = p150 or os.date("%d.%m.%Y")

		return HttpService:JSONEncode(t9)
	end
	vorelis.LoadConfig = function(p151, p152)
		local data = HttpService:JSONDecode(p152)

		vorelis.Silent = true

		for k, v in data, nil, nil do
			local v259 = vorelis.SetFlags[k]

			if v259 then
				if type(v) == "table" and v.__color then
					v259(Color3.fromHex(v.__color), v.__alpha)
				else
					v259(v)
				end
			end
		end

		if type(data.__theme) == "table" then
			for k, v in data.__theme, nil, nil do
				local ok3, result3 = pcall(Color3.fromHex, v)

				if ok3 then
					vorelis.Theme[k] = result3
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

	-- Overwrites an existing config and keeps its creation date.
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
