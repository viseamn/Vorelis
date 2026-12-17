if getgenv().Vorelis and getgenv().Vorelis.Unload then
	getgenv().Vorelis:Unload()
end

local vorelis = {}
local v2 = cloneref(game:GetService("Players"))
local v3 = cloneref(game:GetService("UserInputService"))
local v4 = cloneref(game:GetService("RunService"))
local v5 = cloneref(game:GetService("HttpService"))
local v6 = cloneref(game:GetService("TweenService"))
local v7 = cloneref(game:GetService("GuiService"))
local v8 = cloneref(game:GetService("MarketplaceService"))
local v9 = cloneref(game:GetService("ContentProvider"))
local v10 = cloneref(game:GetService("Stats"))
local v11 = cloneref(game:GetService("TextService"))
local LocalPlayer = v2.LocalPlayer
local Y = v7:GetGuiInset().Y
local v14 = v3.TouchEnabled and not v3.MouseEnabled
local lib

pcall(function()
	lib = loadstring(game:HttpGetAsync("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"))()
	lib.SetIconsType("lucide")
end)

local function v16(p1)
	if type(p1) == "number" then
		return "rbxassetid://" .. p1
	end

	if type(p1) == "string" then
		if string.match(p1, "^rbxassetid://") then
			return p1
		end

		if string.match(p1, "^%d+$") then
			return "rbxassetid://" .. p1
		end

		if lib then
			local ok, result = pcall(function()
				return lib.GetIcon(p1)
			end)

			if ok and result and result ~= "rbxassetid://0" then
				return result
			end
		end
	end

	return "rbxassetid://0"
end
local function v19(p2)
	if typeof(p2) == "Vector2" then
		return p2
	end

	if type(p2) == "table" then
		return Vector2.new(p2[1] or p2.X or 0, p2[2] or p2.Y or 0)
	end

	return Vector2.new(0, 0)
end
local function v20(p3, p4)
	if not p4 then
		return
	end

	local v21, v22, v23 = v16(p4)

	p3.Image = v21
	p3.ImageRectOffset = v19(v22)
	p3.ImageRectSize = v19(v23)
end
local function v24(p5, p6, p7, p8)
	local ok, result = pcall(function()
		return v11:GetTextBoundsAsync({
			Text = p5,
			Font = p8,
			Size = p6,
			Width = p7
		})
	end)

	if ok and result then
		return result
	end

	return Vector2.new(p7, p6 * 1.2)
end

vorelis.__index = vorelis
vorelis.WindowWidth = 800
vorelis.WindowHeight = 500
vorelis.SidebarWidth = 210
vorelis.Directory = "Vorelis"

if isfolder and not isfolder(vorelis.Directory) then
	makefolder(vorelis.Directory)
end

-- Modules are read from the executor workspace, or over HTTP when VorelisBaseUrl is set.
local function loadModule(name)
	local baseUrl = getgenv().VorelisBaseUrl
	local source = baseUrl and game:HttpGet(baseUrl .. name .. ".lua") or readfile(vorelis.Directory .. "/" .. name .. ".lua")

	loadstring(source, "=" .. name)()(vorelis)
end

loadModule("ThemeManager")
loadModule("SaveManager")

vorelis.Flags = {}
vorelis.SetFlags = {}
vorelis.Connections = {}
vorelis.Threads = {}
vorelis.OpenFrames = {}
vorelis.Windows = {}
vorelis.Notifs = {}
vorelis.TouchButtons = {}
vorelis.TouchShields = {}
vorelis.SearchIndex = {}
vorelis.Keybinds = {}
vorelis.MenuKeybind = Enum.KeyCode.RightControl
vorelis.UserScale = 1
vorelis.Silent = false
vorelis.NotifsHidden = false
vorelis.WatermarkHidden = false
vorelis.KeybindsHidden = false
vorelis.KeybindPinned = true
vorelis.AssetsFolder = "Vorelis/Assets"


if isfolder and not isfolder(vorelis.AssetsFolder) then
	makefolder(vorelis.AssetsFolder)
end

vorelis.Animation = {
	Time = 0.25,
	Style = Enum.EasingStyle.Quart,
	Direction = Enum.EasingDirection.Out
}
vorelis.Create = function(p9, p10, p11)
	local t1 = {
		Class = p10,
		Instance = Instance.new(p10)
	}

	for k, v in p11, nil, nil do
		if k == "FontFace" then
			t1.Instance.FontFace = vorelis.Font
		elseif k == "Name" then
			t1.Instance.Name = "\0"
		else
			t1.Instance[k] = v
		end
	end

	return setmetatable(t1, vorelis)
end
vorelis.Connect = function(p12, p13, p14)
	local connection

	if type(p13) ~= "string" or not p12.Instance then
		connection = p13:Connect(p14)
	elseif v14 and (p13 == "MouseButton1Down" or p13 == "MouseButton1Click") then
		if p12.Instance:IsA("GuiButton") then
			local n1 = 0

			local function v34(p15)
				local now = os.clock()

				if now - n1 < 0.25 then
					return
				end

				n1 = now
				p14(p15)
			end

			table.insert(vorelis.TouchButtons, {
				Instance = p12.Instance,
				Fire = v34
			})
			connection = p12.Instance.Activated:Connect(function(inputObject)
				v34(inputObject)
			end)
		else
			connection = p12.Instance[p13]:Connect(p14)
		end
	else
		connection = p12.Instance[p13]:Connect(p14)
		table.insert(vorelis.Connections, connection)

		return connection
	end

	table.insert(vorelis.Connections, connection)

	return connection
end
vorelis.Thread = function(p16, p17)
	local thread = coroutine.create(p17)

	coroutine.resume(thread)
	table.insert(vorelis.Threads, thread)

	return thread
end
vorelis.SafeCall = function(p18, p19, ...)
	if type(p19) ~= "function" then
		return
	end

	local ok, result = pcall(p19, ...)

	if not ok then
		warn(result)
	end

	return ok, result
end
vorelis.Round = function(p20, p21, p22)
	local v39 = p22 or 1
	local v40 = math.floor(p21 / v39 + 0.5) * v39

	return tonumber(string.format("%." .. math.max(0, math.ceil(-math.log(v39, 10))) .. "f", v40))
end
vorelis.Tween = function(p23, p24, p25, p26)
	local tween = v6:Create(p26 or p23.Instance, p25 or TweenInfo.new(vorelis.Animation.Time, vorelis.Animation.Style, vorelis.Animation.Direction), p24)

	tween:Play()

	return tween
end
vorelis.GetTweenProperty = function(p27, p28)
	local Instance_ = p28 or p27.Instance

	if Instance_:IsA("Frame") then
		return { "BackgroundTransparency" }
	end

	if Instance_:IsA("TextLabel") or Instance_:IsA("TextButton") then
		return {
			"TextTransparency",
			"BackgroundTransparency"
		}
	end

	if Instance_:IsA("ImageLabel") or Instance_:IsA("ImageButton") then
		return {
			"BackgroundTransparency",
			"ImageTransparency"
		}
	end

	if Instance_:IsA("ScrollingFrame") then
		return { "BackgroundTransparency" }
	end

	if Instance_:IsA("TextBox") then
		return {
			"TextTransparency",
			"BackgroundTransparency"
		}
	end

	if Instance_:IsA("UIStroke") then
		return { "Transparency" }
	end
end
vorelis.RestingValues = setmetatable({}, {
	__mode = "k"
})
vorelis.FadeTokens = setmetatable({}, {
	__mode = "k"
})
vorelis.CaptureResting = function(p29, p30, p31)
	local v43 = vorelis.RestingValues[p30]

	if not v43 then
		v43 = {}
		vorelis.RestingValues[p30] = v43
	end

	if v43[p31] == nil then
		v43[p31] = p30[p31]
	end

	return v43[p31]
end
vorelis.ReleaseResting = function(p32, p33, p34)
	local v44 = vorelis.RestingValues[p33]

	if v44 then
		local v45 = v44[p34]

		v44[p34] = nil

		return v45
	end

	return nil
end
vorelis.StampResting = function(p35, p36, p37, p38)
	local v46 = vorelis.RestingValues[p36]

	if not v46 then
		v46 = {}
		vorelis.RestingValues[p36] = v46
	end

	v46[p37] = p38
end
vorelis.Fade = function(p39, p40, p41, p42)
	local Instance_ = p42 or p39.Instance
	local v48 = vorelis:CaptureResting(Instance_, p40)

	if p41 then
		Instance_[p40] = 1

		return vorelis:Tween({
			[p40] = v48
		}, nil, Instance_)
	end

	return vorelis:Tween({
		[p40] = 1
	}, nil, Instance_)
end
vorelis.FadeDescendants = function(p43, p44, p45)
	local Instance_ = p43.Instance

	vorelis.FadeTokens[Instance_] = (vorelis.FadeTokens[Instance_] or 0) + 1

	local v50 = vorelis.FadeTokens[Instance_]

	if p44 then
		Instance_.Visible = true
	end

	local descendants = Instance_:GetDescendants()

	table.insert(descendants, Instance_)

	for _, v in descendants, nil, nil do
		local tweenProperty = vorelis:GetTweenProperty(v)

		if tweenProperty then
			for _, v12 in tweenProperty, nil, nil do
				vorelis:Fade(v12, p44, v)
			end
		end
	end

	task.delay(vorelis.Animation.Time + 0.03, function()
		if vorelis.FadeTokens[Instance_] == v50 then
			Instance_.Visible = p44

			for _, v in descendants, nil, nil do
				local tweenProperty = vorelis:GetTweenProperty(v)

				if tweenProperty then
					for _, v12 in tweenProperty, nil, nil do
						local v62 = vorelis:ReleaseResting(v, v12)

						if v62 ~= nil then
							v[v12] = v62
						end
					end
				end
			end
		end

		if p45 then
			p45()
		end
	end)
end
vorelis.CancelFade = function(p46)
	local Instance_ = p46.Instance

	vorelis.FadeTokens[Instance_] = (vorelis.FadeTokens[Instance_] or 0) + 1
end
vorelis.ResetFade = function(p47)
	local Instance_ = p47.Instance

	vorelis.FadeTokens[Instance_] = (vorelis.FadeTokens[Instance_] or 0) + 1

	local descendants = Instance_:GetDescendants()

	table.insert(descendants, Instance_)

	for _, v in descendants, nil, nil do
		local tweenProperty = vorelis:GetTweenProperty(v)

		if tweenProperty then
			for _, v12 in tweenProperty, nil, nil do
				local v71 = vorelis:ReleaseResting(v, v12)

				if v71 ~= nil then
					v[v12] = v71
				end
			end
		end
	end
end
vorelis.OnHover = function(p61, p62, p63)
	vorelis:Connect(p61.Instance.MouseEnter, p62)
	vorelis:Connect(p61.Instance.MouseLeave, p63)
end
vorelis.GetScreenScale = function()
	return vorelis.UIScale and vorelis.UIScale.Instance and vorelis.UIScale.Instance.Scale or 1
end

local function v86(p64)
	local v87 = v3:GetMouseLocation() - Vector2.new(0, Y)

	return v87.X >= p64.AbsolutePosition.X and v87.X <= p64.AbsolutePosition.X + p64.AbsoluteSize.X and v87.Y >= p64.AbsolutePosition.Y and v87.Y <= p64.AbsolutePosition.Y + p64.AbsoluteSize.Y
end

vorelis.IsMouseOverFrame = function(p65)
	return v86(p65.Instance)
end

local function v88()
	for _, v in vorelis.OpenFrames, nil, nil do
		if v.IsOpen and v.Frame and v.Frame.Instance and v86(v.Frame.Instance) then
			return true
		end
	end

	return false
end

vorelis.MakeDraggable = function(p66, p67, p68)
	local v91 = p68 or p67

	v91.Active = true

	local u92 = false
	local Position
	local vector2
	local connection

	local function v96(p69)
		local screenScale = vorelis:GetScreenScale()
		local v98 = (p69.Position - Position) / screenScale
		local v99 = vector2.Y + v98.Y
		local v100 = p67.Parent.AbsoluteSize / screenScale
		local v101 = p67.AbsoluteSize / screenScale
		local AnchorPoint = p67.AnchorPoint
		local v103 = math.clamp(vector2.X + v98.X, v101.X * AnchorPoint.X, v100.X - v101.X * (1 - AnchorPoint.X))
		local v104 = math.clamp(v99, v101.Y * AnchorPoint.Y, v100.Y - v101.Y * (1 - AnchorPoint.Y))

		vorelis:Tween({
			Position = UDim2.fromOffset(v103, v104)
		}, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), p67)
	end

	vorelis:Connect(v91.InputBegan, function(p70)
		local v105

		if p70.UserInputType == Enum.UserInputType.MouseButton1 then
			if v88() then
				return
			end

			u92 = true
			Position = p70.Position
			v105 = p67.Parent.AbsoluteSize / vorelis:GetScreenScale()
			vector2 = Vector2.new(p67.Position.X.Scale * v105.X + p67.Position.X.Offset, p67.Position.Y.Scale * v105.Y + p67.Position.Y.Offset)

			if connection then
				return
			end

			connection = p70.Changed:Connect(function()
				if p70.UserInputState == Enum.UserInputState.End then
					u92 = false
					connection:Disconnect()
					connection = nil
				end
			end)
		elseif p70.UserInputType == Enum.UserInputType.Touch then
			if v88() then
				return
			end

			u92 = true
			Position = p70.Position
			v105 = p67.Parent.AbsoluteSize / vorelis:GetScreenScale()
			vector2 = Vector2.new(p67.Position.X.Scale * v105.X + p67.Position.X.Offset, p67.Position.Y.Scale * v105.Y + p67.Position.Y.Offset)

			if connection then
				return
			end

			connection = p70.Changed:Connect(function()
				if p70.UserInputState == Enum.UserInputState.End then
					u92 = false
					connection:Disconnect()
					connection = nil
				end
			end)
		end
	end)
	vorelis:Connect(v3.InputChanged, function(p71)
		if (p71.UserInputType == Enum.UserInputType.MouseMovement or p71.UserInputType == Enum.UserInputType.Touch) and u92 then
			v96(p71)
		end
	end)
end
vorelis.Unload = function()
	for _, v in vorelis.Connections, nil, nil do
		v:Disconnect()
	end

	for _, v in vorelis.Threads, nil, nil do
		pcall(coroutine.close, v)
	end

	if vorelis.Holder then
		vorelis.Holder.Instance:Destroy()
	end

	if vorelis.UnusedHolder then
		vorelis.UnusedHolder.Instance:Destroy()
	end

	getgenv().Vorelis = nil
end

local t3 = {
	New = function(p72, p73, p74, p75, p76)
		if not isfile(p76.Id) then
			writefile(p76.Id, game:HttpGet(p76.Url))
		end

		writefile(vorelis.AssetsFolder .. "/" .. p73 .. ".font", v5:JSONEncode({
			name = p73,
			faces = { {
				name = p73,
				weight = p74,
				style = p75,
				assetId = getcustomasset(p76.Id)
			} }
		}))

		return Font.new(getcustomasset(vorelis.AssetsFolder .. "/" .. p73 .. ".font"))
	end
}
local ok, result = pcall(function()
	return t3:New("figtree-Semibold", 400, "Regular", {
		Id = "Figtree-Semibold",
		Url = "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/Figtree-SemiBold.ttf"
	})
end)
local ok2, result2 = pcall(function()
	return t3:New("ActayWide-Bold", 700, "Regular", {
		Id = "ActayWide-Bold",
		Url = "https://github.com/Da7mu/font/raw/refs/heads/main/ActayWide-Bold.ttf"
	})
end)

if not ok then
	warn(result)
end

if not ok2 then
	warn(result2)
end

vorelis.Font = ok and result or Font.fromEnum(Enum.Font.ArimoBold)
vorelis.TitleFont = ok2 and result2 or vorelis.Font
vorelis.Holder = vorelis:Create("ScreenGui", {
	Parent = gethui(),
	Name = "\0",
	ZIndexBehavior = Enum.ZIndexBehavior.Global,
	ResetOnSpawn = false,
	IgnoreGuiInset = true
})
vorelis.UnusedHolder = vorelis:Create("ScreenGui", {
	Parent = gethui(),
	Name = "\0",
	Enabled = false,
	ResetOnSpawn = false
})

local tween = vorelis:Create("Frame", {
	Parent = vorelis.Holder.Instance,
	Name = "\0",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(0, 1, 0, 1),
	BorderSizePixel = 0
})

task.defer(function()
	Y = -tween.Instance.AbsolutePosition.Y
	tween.Instance:Destroy()
end)
vorelis.UIScale = vorelis:Create("UIScale", {
	Parent = vorelis.Holder.Instance,
	Scale = 1
})
vorelis.DimCount = 0
vorelis.Dim = vorelis:Create("Frame", {
	Parent = vorelis.UnusedHolder.Instance,
	Name = "\0",
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 1,
	Visible = false,
	Size = UDim2.new(1, 0, 1, 0),
	ZIndex = 30,
	BorderSizePixel = 0
})
vorelis:Create("UICorner", {
	Parent = vorelis.Dim.Instance,
	CornerRadius = UDim.new(0, 15)
})
vorelis.SetDim = function(p77, p78)
	vorelis.DimCount = math.max(0, vorelis.DimCount + (p78 and 1 or -1))

	local v116 = vorelis.Windows[1]

	if not v116 then
		return
	end

	if vorelis.DimCount > 0 then
		vorelis:StampResting(vorelis.Dim.Instance, "BackgroundTransparency", 0.65)
		vorelis.Dim.Instance.Parent = v116.Items.MainFrame.Instance
		vorelis.Dim.Instance.Visible = true
		vorelis:Tween({
			BackgroundTransparency = 0.65
		}, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), vorelis.Dim.Instance)
	else
		vorelis:StampResting(vorelis.Dim.Instance, "BackgroundTransparency", 1)
		vorelis:Tween({
			BackgroundTransparency = 1
		}, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), vorelis.Dim.Instance)
		task.delay(0.3, function()
			if vorelis.DimCount == 0 then
				vorelis.Dim.Instance.Visible = false
				vorelis.Dim.Instance.Parent = vorelis.UnusedHolder.Instance
			end
		end)
	end
end

local Position

vorelis:Connect(v3.InputBegan, function(p79)
	if p79.UserInputType == Enum.UserInputType.Touch then
		Position = p79.Position
	end
end)
vorelis:Connect(v3.InputEnded, function(p80)
	if not v14 then
		return
	end

	if p80.UserInputType ~= Enum.UserInputType.Touch then
		return
	end

	if not Position then
		return
	end

	local v118 = p80.Position - Position

	if math.abs(v118.X) > 12 or math.abs(v118.Y) > 12 then
		return
	end

	local Position2 = p80.Position

	local function v120(p81)
		local AbsolutePosition = p81.AbsolutePosition
		local AbsoluteSize = p81.AbsoluteSize

		return Position2.X >= AbsolutePosition.X and Position2.X <= AbsolutePosition.X + AbsoluteSize.X and Position2.Y >= AbsolutePosition.Y and Position2.Y <= AbsolutePosition.Y + AbsoluteSize.Y
	end
	local function v123(p82)
		if not p82:IsDescendantOf(vorelis.Holder.Instance) then
			return false
		end

		local Parent = p82

		while Parent and Parent ~= vorelis.Holder.Instance do
			if Parent:IsA("GuiObject") and not Parent.Visible then
				return false
			end

			Parent = Parent.Parent
		end

		return true
	end

	local n2 = 0

	for k, v in vorelis.TouchShields, nil, nil do
		if k:IsDescendantOf(vorelis.Holder.Instance) and v120(k) then
			n2 = math.max(n2, v)
		end
	end

	local v128

	for _, v in vorelis.TouchButtons, nil, nil do
		local Instance_ = v.Instance

		if Instance_ and v123(Instance_) and v120(Instance_) and n2 <= Instance_.ZIndex then
			if v128 and not (v128.Instance.ZIndex < Instance_.ZIndex) then
				if Instance_.ZIndex ~= v128.Instance.ZIndex then
					continue
				end

				if not (Instance_.AbsoluteSize.X * Instance_.AbsoluteSize.Y < v128.Instance.AbsoluteSize.X * v128.Instance.AbsoluteSize.Y) then
					continue
				end
			end

			v128 = v
		end
	end

	if v128 then
		v128.Fire(p80)
	end
end)

local function v132()
	local UserScale = vorelis.UserScale

	if v14 and workspace.CurrentCamera then
		local ViewportSize = workspace.CurrentCamera.ViewportSize

		UserScale *= math.clamp(math.min(ViewportSize.X * 0.7 / vorelis.WindowWidth, ViewportSize.Y * 0.7 / vorelis.WindowHeight), 0.3, 0.72)
	end

	vorelis.UIScale.Instance.Scale = UserScale

	for _, v in vorelis.Windows, nil, nil do
		if v.Center then
			v:Center()
		end
	end
end

vorelis.CloseAllPopups = function()
	for _, v in vorelis.OpenFrames, nil, nil do
		if v.SetOpen then
			v:SetOpen(false)
		end
	end
end
vorelis.SetUIScale = function(p83, p84)
	vorelis.UserScale = p84
	vorelis:CloseAllPopups()
	v132()
end
v132()
vorelis:Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
	task.wait()
	v132()
end)

local function v139(p85, p86)
	vorelis:Create("UICorner", {
		Parent = p85.Instance,
		CornerRadius = p86 and UDim.new(0, p86) or UDim.new(1, 0)
	})
end
local function v140(p87)
	local tween2 = vorelis:Create("Frame", {
		Parent = p87.Parent,
		Name = "\0",
		BackgroundTransparency = p87.Transparency or 0,
		Position = p87.Pos or UDim2.fromOffset(0, 0),
		Size = p87.Size or UDim2.new(0, 0, 0, 0),
		AnchorPoint = p87.Anchor or Vector2.new(0, 0),
		Visible = p87.Visible ~= false,
		ClipsDescendants = p87.Clips or false,
		ZIndex = p87.Z or 1,
		BorderSizePixel = 0,
		BackgroundColor3 = p87.Color and vorelis.Theme[p87.Color] or p87.RawColor or Color3.new(1, 1, 1)
	})

	if p87.Color then
		tween2:AddToTheme({
			BackgroundColor3 = p87.Color
		})
	end

	if p87.Round then
		v139(tween2, p87.Round ~= true and p87.Round or nil)
	end

	return tween2
end
local function v142(p88)
	local v143 = vorelis
	local Create = vorelis.Create

	return Create(v143, "TextLabel", {
		Parent = p88.Parent,
		Name = "\0",
		FontFace = vorelis.Font,
		Text = p88.Text or "",
		TextSize = p88.TextSize or 14,
		BackgroundTransparency = 1,
		Position = p88.Pos or UDim2.fromOffset(0, 0),
		Size = p88.Size,
		TextXAlignment = p88.Align or Enum.TextXAlignment.Left,
		TextYAlignment = p88.YAlign or Enum.TextYAlignment.Center,
		TextWrapped = p88.Wrapped or false,
		TextTruncate = p88.Truncate and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None,
		TextTransparency = p88.Transparency or 0,
		ZIndex = p88.Z or 1,
		BorderSizePixel = 0,
		TextColor3 = vorelis.Theme[p88.Color or "Text"]
	}):AddToTheme({
		TextColor3 = p88.Color or "Text"
	})
end
local function v145(p89)
	local tween2 = vorelis:Create("ImageLabel", {
		Parent = p89.Parent,
		Name = "\0",
		BackgroundTransparency = 1,
		Position = p89.Pos or UDim2.fromOffset(0, 0),
		Size = p89.Size,
		AnchorPoint = p89.Anchor or Vector2.new(0, 0),
		Rotation = p89.Rotation or 0,
		ImageTransparency = p89.Transparency or 0,
		ZIndex = p89.Z or 1,
		BorderSizePixel = 0,
		ImageColor3 = p89.Color and vorelis.Theme[p89.Color] or Color3.new(1, 1, 1)
	})

	if p89.Color then
		tween2:AddToTheme({
			ImageColor3 = p89.Color
		})
	end

	v20(tween2.Instance, p89.Icon)

	return tween2
end
local function v147(p90, p91)
	return vorelis:Create("TextButton", {
		Parent = p90,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = p91,
		BorderSizePixel = 0
	})
end
local function v148(p92)
	local v149 = vorelis:Create("TextBox", {
		Parent = p92.Parent,
		Name = "\0",
		FontFace = vorelis.Font,
		Text = p92.Text or "",
		PlaceholderText = p92.Placeholder or "",
		TextSize = p92.TextSize or 14,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		Position = p92.Pos,
		Size = p92.Size,
		TextXAlignment = p92.Align or Enum.TextXAlignment.Left,
		ZIndex = p92.Z or 1,
		BorderSizePixel = 0,
		TextColor3 = vorelis.Theme.Text,
		PlaceholderColor3 = vorelis.Theme.DimText
	}):AddToTheme({
		TextColor3 = "Text",
		PlaceholderColor3 = "DimText"
	})

	if v14 then
		v147(p92.Parent, (p92.Z or 1) + 2):Connect("MouseButton1Down", function()
			v149.Instance:CaptureFocus()
		end)
	end

	return v149
end
local function v150(p93)
	local v151 = vorelis
	local Create = vorelis.Create
	local s1 = "ScrollingFrame"

	return Create(v151, s1, {
		Parent = p93.Parent,
		Name = "\0",
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		Selectable = false,
		Active = true,
		AutomaticCanvasSize = p93.AutoCanvas and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Position = p93.Pos or UDim2.fromOffset(0, 0),
		Size = p93.Size,
		ZIndex = p93.Z or 1,
		BorderSizePixel = 0
	})
end
local function ripple(p94)
	p94.ClipsDescendants = true

	local screenScale = vorelis:GetScreenScale()
	local AbsolutePosition = p94.AbsolutePosition
	local AbsoluteSize = p94.AbsoluteSize
	local v158 = v3:GetMouseLocation() - Vector2.new(0, Y)
	local v159 = math.clamp((v158.X - AbsolutePosition.X) / screenScale, 0, AbsoluteSize.X / screenScale)
	local v160 = math.clamp((v158.Y - AbsolutePosition.Y) / screenScale, 0, AbsoluteSize.Y / screenScale)
	local tween2 = vorelis:Create("Frame", {
		Parent = p94,
		Name = "\0",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v159, v160),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = vorelis.Theme.Ripple,
		BackgroundTransparency = 0.5,
		ZIndex = p94.ZIndex + 1,
		BorderSizePixel = 0
	})

	v139(tween2)

	local v162 = math.max(AbsoluteSize.X, AbsoluteSize.Y) / screenScale * 1.35

	vorelis:Tween({
		Size = UDim2.fromOffset(v162, v162),
		BackgroundTransparency = 1
	}, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), tween2.Instance)
	task.delay(0.5, function()
		tween2.Instance:Destroy()
	end)
end

vorelis.Ripple = ripple

local function v163(p95, p96, p97)
	local v164 = v140({
		Parent = p95,
		Pos = p96,
		Size = UDim2.fromOffset(17, 17),
		Color = "Element",
		Round = 3,
		Clips = true,
		Z = p97
	})
	local v165 = v145({
		Parent = v164.Instance,
		Icon = "10709790644",
		Pos = UDim2.fromOffset(2, 10),
		Size = UDim2.fromOffset(14, 14),
		Transparency = 1,
		Z = p97 + 1
	})

	v165.Instance.ImageColor3 = vorelis.Theme.CheckColor

	local t4

	t4 = {
		Box = v164,
		Check = v165,
		State = nil,
		SetVisual = function(p98, p99, p100)
			local v167 = p99 and true
			local state = v167 or false

			if t4.State == state then
				return
			end

			t4.State = state

			local tweenInfo = p100 and TweenInfo.new(0) or TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

			vorelis:StampResting(v165.Instance, "ImageTransparency", state and 0 or 1)

			if state then
				v164:ChangeItemTheme({
					BackgroundColor3 = "Accent"
				})
				vorelis:Tween({
					BackgroundColor3 = vorelis.Theme.Accent
				}, tweenInfo, v164.Instance)

				if not p100 then
					v165.Instance.Position = UDim2.fromOffset(2, 10)
				end

				vorelis:Tween({
					ImageTransparency = 0,
					Position = UDim2.fromOffset(2, 2)
				}, tweenInfo, v165.Instance)
			else
				v164:ChangeItemTheme({
					BackgroundColor3 = "Element"
				})
				vorelis:Tween({
					BackgroundColor3 = vorelis.Theme.Element
				}, tweenInfo, v164.Instance)
				vorelis:Tween({
					ImageTransparency = 1,
					Position = UDim2.fromOffset(2, 10)
				}, tweenInfo, v165.Instance)
			end
		end
	}

	return t4
end
local function v170(p101)
	for _, v in vorelis.OpenFrames, nil, nil do
		if v.Host == p101 and v.IsOpen then
			return true
		end
	end

	return false
end
local function v173(p102, p103, p104, p105)
	local t5

	t5 = {
		IsOpen = false,
		Debounce = false,
		Host = nil,
		Frame = p102,
		SetOpen = function(p106, p107)
			if not t5.Debounce then
				if t5.IsOpen ~= p107 then
					t5.IsOpen = p107
					t5.Debounce = true

					if t5.OnState then
						t5.OnState(p107)
					end

					if p107 then
						if t5.OnOpen then
							t5.OnOpen()
						end

						p102.Instance.Parent = vorelis.Holder.Instance
						p102.Instance.Position = p104(-6)
						p102.Instance.Visible = true
						vorelis.TouchShields[p102.Instance] = p103
						t5.DidDim = not t5.NoDim

						if t5.DidDim then
							vorelis:SetDim(true)
						end

						p102:Tween({
							Position = p104(8)
						})

						for _, v in vorelis.OpenFrames, nil, nil do
							if v ~= t5 and v ~= t5.Host and v.Host ~= t5 then
								v:SetOpen(false)
							end
						end

						vorelis.OpenFrames[t5] = t5

						if t5.Host and t5.Host.OnChildState then
							t5.Host.OnChildState()
						end

						p102:FadeDescendants(true, function()
							t5.Debounce = false
						end)
					else
						for _, v in vorelis.OpenFrames, nil, nil do
							if v.Host == t5 then
								v:SetOpen(false)
							end
						end

						vorelis.OpenFrames[t5] = nil

						if t5.Host and t5.Host.OnChildState then
							t5.Host.OnChildState()
						end

						if t5.DidDim then
							vorelis:SetDim(false)
						end

						local Position2 = p102.Instance.Position

						p102:Tween({
							Position = UDim2.fromOffset(Position2.X.Offset, Position2.Y.Offset - 8)
						})
						p102:FadeDescendants(false, function()
							t5.Debounce = false
							vorelis.TouchShields[p102.Instance] = nil
							p102.Instance.Parent = vorelis.UnusedHolder.Instance
						end)
					end

					return
				end
			end
		end
	}
	vorelis:Connect(v3.InputBegan, function(p108)
		if p108.UserInputType == Enum.UserInputType.MouseButton1 or p108.UserInputType == Enum.UserInputType.Touch then
			local v180 = p105 and p105()

			if t5.IsOpen and not p102:IsMouseOverFrame() and not (not not v180 and v86(v180) or v170(t5)) then
				t5:SetOpen(false)
			end
		end
	end)

	return t5
end
local function v181(p109, p110, p111, p112)
	local v182 = p109()
	local screenScale = vorelis:GetScreenScale()
	local v184 = v182.AbsolutePosition.X / screenScale

	if p111 then
		v184 = (v182.AbsolutePosition.X + v182.AbsoluteSize.X) / screenScale - p112
	end

	return UDim2.fromOffset(v184, (v182.AbsolutePosition.Y + v182.AbsoluteSize.Y + Y) / screenScale + (p110 or 0))
end
local function v185(p113, p114)
	local v186 = p113()
	local screenScale = vorelis:GetScreenScale()

	return UDim2.fromOffset((v186.AbsolutePosition.X + v186.AbsoluteSize.X) / screenScale + 6 + (p114 or 0), (v186.AbsolutePosition.Y + Y) / screenScale)
end
local function v188(p115, p116, p117)
	local v189 = p116 or 40
	local items = {
		Frame = v140({
			Parent = vorelis.UnusedHolder.Instance,
			Visible = false,
			Clips = true,
			Size = UDim2.fromOffset(140, 0),
			Color = "Section",
			Round = 6,
			Z = v189
		})
	}

	items.SearchContainer = v140({
		Parent = items.Frame.Instance,
		Visible = false,
		Size = UDim2.new(1, 0, 0, 32),
		Color = "Section",
		Z = v189 + 5
	})
	v145({
		Parent = items.SearchContainer.Instance,
		Icon = "10734943674",
		Pos = UDim2.fromOffset(10, 9),
		Size = UDim2.fromOffset(14, 14),
		Color = "DimText",
		Z = v189 + 6
	})
	items.Search = v148({
		Parent = items.SearchContainer.Instance,
		Placeholder = "Search...",
		Pos = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Z = v189 + 6
	})
	v140({
		Parent = items.SearchContainer.Instance,
		Pos = UDim2.new(0, 6, 1, -1),
		Size = UDim2.new(1, -12, 0, 1),
		Color = "Line",
		Z = v189 + 6
	})
	items.Scroll = v150({
		Parent = items.Frame.Instance,
		AutoCanvas = true,
		Size = UDim2.new(1, 0, 1, 0),
		Z = v189 + 4
	})
	vorelis:Create("UIListLayout", {
		Parent = items.Scroll.Instance,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 4)
	})
	vorelis:Create("UIPadding", {
		Parent = items.Scroll.Instance,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6)
	})

	local v191

	local function v192()
		return v191 and v191.AnchorOverride or p115()
	end

	v191 = v173(items.Frame, v189, p117 or function(p118)
		return v181(v192, p118)
	end, v192)
	v191.Items = items
	v191.Order = {}
	v191.OnPick = function()
	end

	local function v193(p119)
		local v194 = string.lower(p119)

		for _, v in v191.Order, nil, nil do
			v.Row.Instance.Visible = v194 == "" or string.find(string.lower(v.Name), v194, 1, true) ~= nil
		end
	end

	vorelis:Connect(items.Search.Instance:GetPropertyChangedSignal("Text"), function()
		v193(items.Search.Instance.Text)
	end)
	v191.AddRow = function(p120, p121)
		local v197 = v140({
			Parent = items.Scroll.Instance,
			Transparency = 1,
			Size = UDim2.new(1, -8, 0, 30),
			Color = "ElementAlt",
			Round = 4,
			Z = v189 + 1
		})

		v197.Instance.BackgroundTransparency = 1

		local v198 = v145({
			Parent = v197.Instance,
			Icon = "10709790644",
			Pos = UDim2.fromOffset(9, 8),
			Size = UDim2.fromOffset(14, 14),
			Color = "Accent",
			Transparency = 1,
			Z = v189 + 2
		})
		local v199 = v142({
			Parent = v197.Instance,
			Text = p121,
			Pos = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -42, 1, 0),
			Color = "DimText",
			Truncate = true,
			Z = v189 + 2
		})
		local v200 = v147(v197.Instance, v189 + 3)
		local t6

		t6 = {
			Name = p121,
			Selected = false,
			Row = v197,
			Set = function(p122, p123, p124)
				t6.Selected = p123

				local tweenInfo = p124 and TweenInfo.new(0) or nil

				vorelis:StampResting(v197.Instance, "BackgroundTransparency", p123 and 0 or 1)
				vorelis:StampResting(v198.Instance, "ImageTransparency", p123 and 0 or 1)
				v199:ChangeItemTheme({
					TextColor3 = p123 and "Text" or "DimText"
				})
				vorelis:Tween({
					BackgroundTransparency = p123 and 0 or 1
				}, tweenInfo, v197.Instance)
				vorelis:Tween({
					ImageTransparency = p123 and 0 or 1
				}, tweenInfo, v198.Instance)
				vorelis:Tween({
					TextColor3 = p123 and vorelis.Theme.Text or vorelis.Theme.DimText,
					Position = p123 and UDim2.fromOffset(30, 0) or UDim2.fromOffset(12, 0)
				}, tweenInfo, v199.Instance)
			end
		}
		v200:OnHover(function()
			if t6.Selected then
				return
			end

			vorelis:Tween({
				TextColor3 = vorelis.Theme.Text
			}, nil, v199.Instance)
		end, function()
			if t6.Selected then
				return
			end

			vorelis:Tween({
				TextColor3 = vorelis.Theme.DimText
			}, nil, v199.Instance)
		end)
		v200:Connect("MouseButton1Down", function()
			v191.OnPick(t6)
		end)
		table.insert(v191.Order, t6)

		return t6
	end
	v191.Clear = function()
		for _, v in v191.Order, nil, nil do
			v.Row.Instance:Destroy()
		end

		v191.Order = {}
	end
	v191.OnOpen = function()
		local v205 = v192()
		local screenScale = vorelis:GetScreenScale()
		local v207 = #v191.Order > 10

		items.Search.Instance.Text = ""
		v193("")

		local FixedWidth = v191.FixedWidth or v205.AbsoluteSize.X / screenScale
		local v209 = math.min(#v191.Order * 34 - 4, 166) + 12

		if v207 then
			items.SearchContainer.Instance.Visible = true
			items.Scroll.Instance.Position = UDim2.fromOffset(0, 32)
			items.Scroll.Instance.Size = UDim2.new(1, 0, 1, -32)
			items.Frame.Instance.Size = UDim2.fromOffset(FixedWidth, v209 + 32)
		else
			items.SearchContainer.Instance.Visible = false
			items.Scroll.Instance.Position = UDim2.fromOffset(0, 0)
			items.Scroll.Instance.Size = UDim2.new(1, 0, 1, 0)
			items.Frame.Instance.Size = UDim2.fromOffset(FixedWidth, v209)
		end
	end

	return v191
end
local function v210(p125, p126)
	local v211 = p126 or 55
	local v212 = v140({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(170, #p125 * 32),
		Color = "Section",
		Round = 6,
		Z = v211
	})
	local v213

	for k, v in p125, nil, nil do
		local v216 = v140({
			Parent = v212.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(0, (k - 1) * 32),
			Size = UDim2.new(1, 0, 0, 32),
			Z = v211 + 1
		})

		if k > 1 then
			v140({
				Parent = v212.Instance,
				Pos = UDim2.fromOffset(10, (k - 1) * 32),
				Size = UDim2.new(1, -20, 0, 1),
				Color = "Line",
				Z = v211 + 2
			})
		end

		local v217 = v145({
			Parent = v216.Instance,
			Icon = v.Icon,
			Pos = UDim2.fromOffset(12, 9),
			Size = UDim2.fromOffset(14, 14),
			Color = not v.Red and "Text" or nil,
			Z = v211 + 2
		})
		local v218 = v142({
			Parent = v216.Instance,
			Text = v.Text,
			Pos = UDim2.fromOffset(34, 0),
			Size = UDim2.new(1, -40, 1, 0),
			Color = not v.Red and "Text" or nil,
			Z = v211 + 2
		})

		if v.Red then
			v217.Instance.ImageColor3 = Color3.fromRGB(255, 80, 80)
			v218.Instance.TextColor3 = Color3.fromRGB(255, 80, 80)
		end

		v147(v216.Instance, v211 + 3):Connect("MouseButton1Down", function()
			v213:SetOpen(false)
			vorelis:SafeCall(v.Callback)
		end)
	end

	v213 = v173(v212, v211, function(p127)
		return v185(function()
			return v213.Anchor
		end, p127)
	end, function()
		return v213.Anchor
	end)

	return v213
end
local function v219(p128, p129, p130)
	local v220 = v140({
		Parent = p128,
		Pos = p129,
		Size = UDim2.fromOffset(20, 20),
		Transparency = 0.7,
		Round = true,
		Z = p130
	})
	local v221 = v140({
		Parent = v220.Instance,
		Anchor = Vector2.new(0.5, 0.5),
		Pos = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		Round = true,
		Z = p130 + 1
	})

	return {
		Halo = v220,
		Core = v221,
		SetColor = function(p131, p132, p133)
			local v222 = p133 or 0

			vorelis:StampResting(v221.Instance, "BackgroundTransparency", v222)
			vorelis:Tween({
				BackgroundColor3 = p132
			}, nil, v220.Instance)
			vorelis:Tween({
				BackgroundColor3 = p132,
				BackgroundTransparency = v222
			}, nil, v221.Instance)
		end
	}
end
local function v223(p134, p135, p136)
	local v224 = p136 or 50
	local n3 = 0
	local n4 = 0
	local n5 = 1
	local t7 = {
		Frame = v140({
			Parent = vorelis.UnusedHolder.Instance,
			Visible = false,
			Size = UDim2.fromOffset(186, 242),
			Color = "Section",
			Round = 8,
			Z = v224
		})
	}

	t7.Preview = v140({
		Parent = t7.Frame.Instance,
		Pos = UDim2.fromOffset(12, 9),
		Size = UDim2.fromOffset(15, 15),
		Round = true,
		Z = v224 + 1
	})
	vorelis:Create("UIStroke", {
		Parent = t7.Preview.Instance,
		Color = Color3.new(0, 0, 0),
		Thickness = 1,
		Transparency = 0.55
	})

	local v229 = v142
	local t8 = {
		Parent = t7.Frame.Instance
	}
	local v231 = p135

	if v231 then
		t8.Text = v231
	else
		t8.Text = "Color"
	end

	t8.TextSize = 13
	t8.Pos = UDim2.fromOffset(34, 6)
	t8.Size = UDim2.new(1, -46, 0, 18)
	t8.Truncate = true
	t8.Z = v224 + 1
	v229(t8)
	t7.SVBox = v140({
		Parent = t7.Frame.Instance,
		Pos = UDim2.fromOffset(12, 34),
		Size = UDim2.fromOffset(140, 140),
		Round = 6,
		Z = v224 + 1
	})
	t7.SVBox.Instance.BackgroundColor3 = Color3.fromHSV(0, 1, 1)
	vorelis:Create("UIGradient", {
		Parent = v140({
			Parent = t7.SVBox.Instance,
			Size = UDim2.new(1, 0, 1, 0),
			Round = 6,
			Z = v224 + 2
		}).Instance,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
	})
	vorelis:Create("UIGradient", {
		Parent = v140({
			Parent = t7.SVBox.Instance,
			Size = UDim2.new(1, 0, 1, 0),
			RawColor = Color3.new(0, 0, 0),
			Round = 6,
			Z = v224 + 3
		}).Instance,
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0)
		})
	})
	t7.SVCursor = v140({
		Parent = t7.SVBox.Instance,
		Anchor = Vector2.new(0.5, 0.5),
		Pos = UDim2.fromOffset(140, 0),
		Size = UDim2.fromOffset(12, 12),
		Round = true,
		Z = v224 + 4
	})
	vorelis:Create("UIStroke", {
		Parent = t7.SVCursor.Instance,
		Color = Color3.new(0, 0, 0),
		Thickness = 1
	})
	t7.HueBar = v140({
		Parent = t7.Frame.Instance,
		Pos = UDim2.fromOffset(160, 34),
		Size = UDim2.fromOffset(14, 140),
		Round = 6,
		Z = v224 + 1
	})
	vorelis:Create("UIGradient", {
		Parent = t7.HueBar.Instance,
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
			ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
			ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
			ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
			ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
			ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1))
		})
	})
	t7.HueCursor = v140({
		Parent = t7.HueBar.Instance,
		Anchor = Vector2.new(0.5, 0.5),
		Pos = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(10, 10),
		Round = true,
		Z = v224 + 2
	})
	vorelis:Create("UIStroke", {
		Parent = t7.HueCursor.Instance,
		Color = Color3.new(0, 0, 0),
		Thickness = 1
	})
	t7.AlphaBar = v140({
		Parent = t7.Frame.Instance,
		Pos = UDim2.fromOffset(12, 182),
		Size = UDim2.fromOffset(162, 12),
		Round = true,
		Z = v224 + 1
	})

	local tween2 = vorelis:Create("UIGradient", {
		Parent = t7.AlphaBar.Instance,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
	})

	t7.AlphaCursor = v140({
		Parent = t7.AlphaBar.Instance,
		Anchor = Vector2.new(0.5, 0.5),
		Pos = UDim2.new(0, 5, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		Round = true,
		Z = v224 + 2
	})
	vorelis:Create("UIStroke", {
		Parent = t7.AlphaCursor.Instance,
		Color = Color3.new(0, 0, 0),
		Thickness = 1
	})
	t7.HexBox = v140({
		Parent = t7.Frame.Instance,
		Pos = UDim2.fromOffset(12, 204),
		Size = UDim2.fromOffset(162, 28),
		Color = "Element",
		Round = 5,
		Clips = true,
		Z = v224 + 1
	})
	t7.HexInput = v148({
		Parent = t7.HexBox.Instance,
		Text = "#FFFFFF",
		Pos = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Z = v224 + 2
	})
	v145({
		Parent = t7.HexBox.Instance,
		Icon = "10734919691",
		Pos = UDim2.new(1, -22, 0, 7),
		Size = UDim2.fromOffset(14, 14),
		Color = "DimText",
		Z = v224 + 2
	})

	local v233

	local function v234()
		return v233 and v233.AnchorOverride or p134()
	end

	v233 = v173(t7.Frame, v224, function(p137)
		return v185(v234, p137)
	end, v234)
	v233.Color = Color3.new(1, 1, 1)
	v233.Alpha = 0
	v233.Callback = function()
	end

	local function v235(p138, p139)
		v233.Color = Color3.fromHSV(n3, n4, n5)
		t7.SVBox.Instance.BackgroundColor3 = Color3.fromHSV(n3, 1, 1)
		t7.Preview.Instance.BackgroundColor3 = v233.Color

		local tweenInfo = p139 and TweenInfo.new(0) or TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

		vorelis:Tween({
			Position = UDim2.fromOffset(n4 * 140, (1 - n5) * 140)
		}, tweenInfo, t7.SVCursor.Instance)
		vorelis:Tween({
			Position = UDim2.new(0.5, 0, 0, n3 * 140)
		}, tweenInfo, t7.HueCursor.Instance)
		vorelis:Tween({
			Position = UDim2.new(0, math.clamp(v233.Alpha * 162, 5, 157), 0.5, 0)
		}, tweenInfo, t7.AlphaCursor.Instance)
		tween2.Instance.Color = ColorSequence.new(v233.Color)
		t7.HexInput.Instance.Text = "#" .. v233.Color:ToHex():upper()

		if not p138 then
			v233.Callback(v233.Color, v233.Alpha)
		end
	end

	v233.Set = function(p140, p141, p142, p143)
		local v237, v238, v239 = p141:ToHSV()

		n3 = v237
		n4 = v238
		n5 = v239
		v233.Alpha = p142 or 0
		v235(p143, true)
	end

	local u240

	local function v241()
		local v242 = v3:GetMouseLocation() - Vector2.new(0, Y)

		if u240 == "SV" then
			local Instance_ = t7.SVBox.Instance

			n4 = math.clamp((v242.X - Instance_.AbsolutePosition.X) / Instance_.AbsoluteSize.X, 0, 1)
			n5 = 1 - math.clamp((v242.Y - Instance_.AbsolutePosition.Y) / Instance_.AbsoluteSize.Y, 0, 1)
		elseif u240 == "Hue" then
			local Instance_ = t7.HueBar.Instance

			n3 = math.clamp((v242.Y - Instance_.AbsolutePosition.Y) / Instance_.AbsoluteSize.Y, 0, 0.999)
		else
			if u240 ~= "Alpha" then
				return
			end

			local Instance_ = t7.AlphaBar.Instance

			v233.Alpha = math.clamp((v242.X - Instance_.AbsolutePosition.X) / Instance_.AbsoluteSize.X, 0, 1)
		end

		v235()
	end
	local function v246(p144, p145)
		vorelis:Connect(p144.InputBegan, function(p146)
			if p146.UserInputType == Enum.UserInputType.MouseButton1 or p146.UserInputType == Enum.UserInputType.Touch then
				u240 = p145
				v241()
			end
		end)
	end

	v246(t7.SVBox.Instance, "SV")
	v246(t7.HueBar.Instance, "Hue")
	v246(t7.AlphaBar.Instance, "Alpha")
	vorelis:Connect(v3.InputChanged, function(p147)
		if u240 and (p147.UserInputType == Enum.UserInputType.MouseMovement or p147.UserInputType == Enum.UserInputType.Touch) then
			v241()
		end
	end)
	vorelis:Connect(v3.InputEnded, function(p148)
		if p148.UserInputType == Enum.UserInputType.MouseButton1 then
			u240 = nil

			return
		elseif p148.UserInputType == Enum.UserInputType.Touch then
			u240 = nil
		end
	end)
	vorelis:Connect(t7.HexInput.Instance.FocusLost, function()
		local v247 = string.gsub(t7.HexInput.Instance.Text, "#", "")
		local ok3, result3 = pcall(Color3.fromHex, v247)

		if ok3 then
			v233:Set(result3, v233.Alpha)
			v233.Callback(v233.Color, v233.Alpha)
		else
			v235(true, true)
		end
	end)
	v235(true, true)

	return v233
end

vorelis.Notification = function(p153, p154)
	if vorelis.Silent or vorelis.NotifsHidden then
		return
	end

	local v264 = p154 or {}
	local Name = v264.Name or v264.Title or "Message"
	local Description = v264.Description or v264.Content or ""
	local Duration = v264.Duration or 5
	local vector2 = Description ~= "" and v24(Description, 14, 302, vorelis.Font) or Vector2.new(0, 0)
	local v269 = 38 + (Description ~= "" and vector2.Y + 6 or 0) + 20
	local v270 = v140({
		Parent = vorelis.Holder.Instance,
		Anchor = Vector2.new(1, 0),
		Pos = UDim2.new(1, 360, 0, 15),
		Size = UDim2.fromOffset(330, v269),
		Color = "Background",
		Round = 10,
		Z = 80
	})

	v145({
		Parent = v270.Instance,
		Icon = v264.Icon or "message-square",
		Pos = UDim2.fromOffset(14, 11),
		Size = UDim2.fromOffset(18, 18),
		Color = "Accent",
		Z = 81
	})
	v142({
		Parent = v270.Instance,
		Text = Name,
		TextSize = 16,
		Pos = UDim2.fromOffset(42, 10),
		Size = UDim2.new(1, -70, 0, 20),
		Z = 81
	})

	local v271 = vorelis:Create("ImageButton", {
		Parent = v270.Instance,
		Name = "\0",
		AutoButtonColor = false,
		ImageColor3 = vorelis.Theme.DimText,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -26, 0, 12),
		Size = UDim2.fromOffset(14, 14),
		ZIndex = 82,
		BorderSizePixel = 0
	}):AddToTheme({
		ImageColor3 = "DimText"
	})

	v20(v271.Instance, "10747384394")

	if Description ~= "" then
		v142({
			Parent = v270.Instance,
			Text = Description,
			Wrapped = true,
			Pos = UDim2.fromOffset(14, 36),
			Size = UDim2.new(1, -28, 0, vector2.Y),
			Color = "DimText",
			YAlign = Enum.TextYAlignment.Top,
			Z = 81
		})
	end

	local v272 = v140({
		Parent = v140({
			Parent = v270.Instance,
			Pos = UDim2.new(0, 14, 1, -13),
			Size = UDim2.new(1, -28, 0, 6),
			Color = "Element",
			Round = true,
			Z = 81
		}).Instance,
		Size = UDim2.new(1, 0, 1, 0),
		Round = true,
		Z = 82
	})

	vorelis:RegisterGradient(vorelis:Create("UIGradient", {
		Parent = v272.Instance
	}).Instance)

	local t11 = {
		Card = v270,
		Dead = false,
		Height = v269
	}

	table.insert(vorelis.Notifs, t11)

	local function v274()
		local n6 = 15

		for _, v in vorelis.Notifs, nil, nil do
			if not v.Dead then
				vorelis:Tween({
					Position = UDim2.new(1, -15, 0, n6)
				}, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v.Card.Instance)
				n6 += v.Height + 10
			end
		end
	end

	local n7 = 15

	for _, v in vorelis.Notifs, nil, nil do
		if v ~= t11 and not v.Dead then
			n7 += v.Height + 10
		end
	end

	v270.Instance.Position = UDim2.new(1, 360, 0, n7)
	v270:Tween({
		Position = UDim2.new(1, -15, 0, n7)
	}, TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))

	local function v281()
		if t11.Dead then
			return
		end

		t11.Dead = true
		vorelis:Tween({
			Position = UDim2.new(1, -15, 0, v270.Instance.Position.Y.Offset - 14)
		}, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v270.Instance)
		v270:FadeDescendants(false)
		task.delay(0.3, function()
			local v282 = table.find(vorelis.Notifs, t11)

			if v282 then
				table.remove(vorelis.Notifs, v282)
			end

			v270.Instance:Destroy()
			v274()
		end)
	end

	v271:Connect("MouseButton1Down", v281)
	vorelis:Tween({
		Size = UDim2.new(0, 0, 1, 0)
	}, TweenInfo.new(Duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), v272.Instance)
	task.delay(Duration, v281)
end

local function v283(p155, p156, p157, p158)
	p155.Width = p157
	p155.Frame = p156
	p155.Rows = {}
	p155.Dividers = {}
	p155.NextY = 0
	p155.RowCount = 0
	p155.PrevNoDivider = false
	p155.AddRow = function(p159, p160, p161)
		local ZIndex = p156.Instance.ZIndex

		if p155.RowCount > 0 and not p155.PrevNoDivider then
			local v285 = v140({
				Parent = p156.Instance,
				Pos = UDim2.fromOffset(15, p155.NextY),
				Size = UDim2.fromOffset(p157 - 30, 1),
				Color = "Line",
				Z = ZIndex + 2
			})

			table.insert(p155.Dividers, v285)
		end

		local v286 = v140({
			Parent = p156.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(0, p155.NextY),
			Size = UDim2.new(1, 0, 0, p160),
			Z = ZIndex + 1
		})

		table.insert(p155.Rows, {
			Object = v286,
			Y = p155.NextY
		})
		p155.NextY += p160
		p155.RowCount += 1
		p155.PrevNoDivider = p161 or false
		p158(p155.NextY)

		return v286
	end
end
local function v287(p162, p163, p164, p165)
	if not p162.NoSearch and p162.SubSection then
		table.insert(vorelis.SearchIndex, {
			Name = p164,
			SectionName = p162.NameText,
			SubSection = p162.SubSection,
			Kind = p163,
			Ref = p165
		})

		return
	end
end
local function v288(p166, p167, p168, p169)
	local v289 = p169 or 27
	local ZIndex = p167.Instance.ZIndex
	local v291 = vorelis:Create("ImageButton", {
		Parent = p167.Instance,
		Name = "\0",
		AutoButtonColor = false,
		ImageColor3 = vorelis.Theme.DimText,
		Rotation = 270,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -v289, 0, p168),
		Size = UDim2.fromOffset(13, 9),
		ZIndex = ZIndex + 5,
		BorderSizePixel = 0
	}):AddToTheme({
		ImageColor3 = "DimText"
	})

	v20(v291.Instance, "115907894584787")

	local v292 = math.max(45, ZIndex + 16)
	local v293 = v140({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(240, 20),
		Color = "Section",
		Round = 10,
		Z = v292
	})
	local v294 = v173(v293, v292, function(p170)
		return v185(function()
			return v291.Instance
		end, p170)
	end, function()
		return v291.Instance
	end)

	v294.Host = p166.HostPopup
	v294.OnState = function(p171)
		vorelis:Tween({
			Rotation = p171 and 90 or 270
		}, nil, v291.Instance)
	end
	v291:Connect("MouseButton1Down", function()
		v294:SetOpen(not v294.IsOpen)
	end)

	local obj = setmetatable({
		SubSection = nil,
		NameText = p166.NameText,
		HostPopup = v294,
		NoSearch = true
	}, vorelis)

	v283(obj, v293, 240, function(p172)
		v293.Instance.Size = UDim2.fromOffset(240, math.max(p172, 20))
	end)
	obj.Popup = v294

	return obj
end

vorelis.SidePanelWidth = 280

-- Widens the window to the right while keeping its left edge in place.
vorelis.ResizeForSidePanel = function(_, window, open)
	if (window.SidePanelExpanded or false) == open then
		return
	end

	window.SidePanelExpanded = open

	local frame = window.Items.MainFrame.Instance
	local delta = open and vorelis.SidePanelWidth or -vorelis.SidePanelWidth

	vorelis:Tween({
		Size = UDim2.fromOffset(vorelis.WindowWidth + (open and vorelis.SidePanelWidth or 0), vorelis.WindowHeight),
		Position = frame.Position + UDim2.fromOffset(delta / 2, 0)
	}, nil, frame)
end

vorelis.CloseSidePanel = function(_, window, keepWidth)
	local panel = window.SidePanel

	if panel then
		window.SidePanel = nil
		vorelis:CloseAllPopups()
		panel.Frame.Instance.Visible = false
		panel.Frame.Instance.Parent = vorelis.UnusedHolder.Instance
		panel.Gear.ImageColor3 = vorelis.Theme.DimText
		panel.GearItem:ChangeItemTheme({
			ImageColor3 = "DimText"
		})
	end

	if not keepWidth then
		vorelis:ResizeForSidePanel(window, false)
	end
end

vorelis.AttachSidePanel = function(section, row, gearOffset, options)
	local config = options or {}
	local window = section.SubSection.Window
	local panelWidth = vorelis.SidePanelWidth
	local cardWidth = panelWidth - 20
	local ZIndex = row.Instance.ZIndex

	local gearItem = vorelis:Create("ImageButton", {
		Parent = row.Instance,
		Name = "\0",
		AutoButtonColor = false,
		ImageColor3 = vorelis.Theme.DimText,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -gearOffset - 2, 0, 11),
		Size = UDim2.fromOffset(15, 15),
		ZIndex = ZIndex + 5,
		BorderSizePixel = 0
	}):AddToTheme({
		ImageColor3 = "DimText"
	})

	v20(gearItem.Instance, "10734950309")

	local frame = v140({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Transparency = 1,
		Pos = UDim2.fromOffset(vorelis.WindowWidth, 0),
		Size = UDim2.new(0, panelWidth, 1, 0),
		Z = 2
	})

	v140({
		Parent = frame.Instance,
		Size = UDim2.new(0, 1, 1, 0),
		Color = "Line",
		Z = 3
	})
	v142({
		Parent = frame.Instance,
		Text = config.Name or section.NameText,
		TextSize = 18,
		Pos = UDim2.fromOffset(14, 15),
		Size = UDim2.new(1, -90, 0, 20),
		Truncate = true,
		Z = 3
	})
	v142({
		Parent = frame.Instance,
		Text = config.Description or "",
		TextSize = 12,
		Pos = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -24, 0, 16),
		Color = "DimText",
		Truncate = true,
		Z = 3
	})

	local done = v140({
		Parent = frame.Instance,
		Pos = UDim2.new(1, -68, 0, 12),
		Size = UDim2.fromOffset(56, 26),
		Color = "Accent",
		Round = 6,
		Z = 3
	})
	local doneLabel = v142({
		Parent = done.Instance,
		Text = "Done",
		TextSize = 13,
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Z = 4
	})

	doneLabel:ChangeItemTheme({
		TextColor3 = function()
			return Color3.new(0, 0, 0)
		end
	})
	doneLabel.Instance.TextColor3 = Color3.new(0, 0, 0)

	local scroll = v150({
		Parent = frame.Instance,
		Pos = UDim2.fromOffset(0, 64),
		Size = UDim2.new(1, 0, 1, -70),
		Z = 2
	})

	local panel = {
		Frame = frame,
		Gear = gearItem.Instance,
		GearItem = gearItem,
		Sections = {}
	}

	local function layout()
		local y = 0

		for _, card in panel.Sections do
			card.Label.Instance.Position = UDim2.fromOffset(12, y)
			card.Card.Instance.Position = UDim2.fromOffset(10, y + 25)
			y += 25 + card.NextY + 16
		end

		scroll.Instance.CanvasSize = UDim2.fromOffset(0, y)
	end

	panel.SetOpen = function(_, open)
		if not open then
			if window.SidePanel == panel then
				vorelis:CloseSidePanel(window)
			end

			return
		end

		if window.SidePanel == panel then
			return
		end

		vorelis:CloseSidePanel(window, true)
		window.SidePanel = panel
		frame.Instance.Parent = window.Items.MainFrame.Instance
		frame.Instance.Visible = true
		gearItem:ChangeItemTheme({
			ImageColor3 = "Accent"
		})
		gearItem.Instance.ImageColor3 = vorelis.Theme.Accent
		vorelis:ResizeForSidePanel(window, true)
	end

	panel.Section = function(_, sectionOptions)
		local name = sectionOptions and sectionOptions.Name or "Section"
		local card = setmetatable({
			SubSection = nil,
			NameText = name,
			HostPopup = nil,
			NoSearch = true
		}, vorelis)

		card.Label = v142({
			Parent = scroll.Instance,
			Text = name,
			TextSize = 15,
			Size = UDim2.fromOffset(cardWidth - 4, 19),
			Color = "DimText",
			Truncate = true,
			Z = 3
		})
		card.Card = v140({
			Parent = scroll.Instance,
			Size = UDim2.fromOffset(cardWidth, 0),
			Color = "Section",
			Round = 10,
			Z = 3
		})

		v283(card, card.Card, cardWidth, function(height)
			card.Card.Instance.Size = UDim2.fromOffset(cardWidth, height)
			layout()
		end)
		table.insert(panel.Sections, card)
		layout()

		return card
	end

	gearItem:Connect("MouseButton1Down", function()
		panel:SetOpen(window.SidePanel ~= panel)
	end)
	v147(done.Instance, 5):Connect("MouseButton1Down", function()
		panel:SetOpen(false)
	end)

	return panel
end

local u296

local function v297()
	if u296 then
		return u296
	end

	local keybindListObj = {
		Rows = {}
	}
	local v299 = v140({
		Parent = vorelis.Holder.Instance,
		Visible = false,
		Pos = UDim2.new(0, 15, 0.4, 0),
		Size = UDim2.fromOffset(360, 90),
		Color = "Background",
		Round = 10,
		Z = 20
	})

	vorelis:Create("UIStroke", {
		Parent = v299.Instance,
		Color = vorelis.Theme.Line,
		Thickness = 1
	}):AddToTheme({
		Color = "Line"
	})
	v145({
		Parent = v299.Instance,
		Icon = "10723433811",
		Pos = UDim2.fromOffset(13, 13),
		Size = UDim2.fromOffset(18, 18),
		Color = "Accent",
		Z = 21
	})
	v142({
		Parent = v299.Instance,
		Text = "Keybind list",
		TextSize = 16,
		Pos = UDim2.fromOffset(39, 11),
		Size = UDim2.fromOffset(220, 22),
		Align = Enum.TextXAlignment.Left,
		Z = 21
	})

	local v300 = vorelis:Create("ImageButton", {
		Parent = v299.Instance,
		Name = "\0",
		AutoButtonColor = false,
		ImageColor3 = vorelis.Theme.Text,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(330, 13),
		Size = UDim2.fromOffset(18, 18),
		ZIndex = 21,
		BorderSizePixel = 0
	}):AddToTheme({
		ImageColor3 = "Text"
	})

	v20(v300.Instance, "125910158111031")
	v140({
		Parent = v299.Instance,
		Pos = UDim2.fromOffset(10, 44),
		Size = UDim2.fromOffset(340, 1),
		Color = "Line",
		Z = 21
	})
	v142({
		Parent = v299.Instance,
		Text = "Function",
		Pos = UDim2.fromOffset(10, 52),
		Size = UDim2.fromOffset(100, 24),
		Align = Enum.TextXAlignment.Left,
		Color = "DimText",
		Z = 21
	})
	v142({
		Parent = v299.Instance,
		Text = "Hotkey",
		Pos = UDim2.fromOffset(115, 52),
		Size = UDim2.fromOffset(90, 24),
		Align = Enum.TextXAlignment.Center,
		Color = "DimText",
		Z = 21
	})
	v142({
		Parent = v299.Instance,
		Text = "Status",
		Pos = UDim2.fromOffset(250, 52),
		Size = UDim2.fromOffset(65, 24),
		Align = Enum.TextXAlignment.Center,
		Color = "DimText",
		Z = 21
	})
	keybindListObj.Frame = v299

	local function v301()
		if v14 then
			return false
		end

		if vorelis.KeybindsHidden then
			return false
		end

		if not vorelis.KeybindPinned then
			local v302 = vorelis.Windows[1]

			if v302 and not v302.IsOpen then
				return false
			end
		end

		return true
	end

	keybindListObj.Reflow = function(p173, p174)
		local n8 = 80
		local v304 = false

		for _, v in keybindListObj.Rows, nil, nil do
			if v.ShouldShow then
				v304 = true
				v.Frame.Instance.Visible = true
				vorelis:Tween({
					Position = UDim2.fromOffset(0, n8)
				}, p174 and TweenInfo.new(0) or TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v.Frame.Instance)
				n8 += 34
			end
		end

		local v307 = n8 + 2
		local v308 = v304 and v301()

		if p174 then
			v299.Instance.Size = UDim2.fromOffset(360, v307)
			v299.Instance.Visible = v308
		else
			if v308 then
				v299.Instance.Visible = true
			end

			vorelis:Tween({
				Size = UDim2.fromOffset(360, v307)
			}, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v299.Instance)

			if not v308 then
				task.delay(0.28, function()
					v299.Instance.Visible = v304 and v301()
				end)
			end
		end
	end
	keybindListObj.ApplyState = function()
		if v301() then
			keybindListObj:Reflow()

			if v299.Instance.Visible then
				v299:FadeDescendants(true)
			end
		else
			v299:FadeDescendants(false)
		end
	end

	local function v309(p175)
		local tweenInfo = p175 and TweenInfo.new(0) or TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

		if vorelis.KeybindPinned then
			v300:ChangeItemTheme({
				ImageColor3 = "Text"
			})
			vorelis:Tween({
				ImageColor3 = vorelis.Theme.Text
			}, tweenInfo, v300.Instance)
		else
			v300:ChangeItemTheme({
				ImageColor3 = "DimText"
			})
			vorelis:Tween({
				ImageColor3 = vorelis.Theme.DimText
			}, tweenInfo, v300.Instance)
		end
	end

	v309(true)
	v300:Connect("MouseButton1Down", function()
		vorelis.KeybindPinned = not vorelis.KeybindPinned
		v309()

		local v311 = vorelis.Windows[1]

		if v311 and not v311.IsOpen then
			keybindListObj:ApplyState()
		end
	end)
	keybindListObj.AddRow = function(p176, p177)
		local t12 = {
			ShouldShow = false,
			Frame = v140({
				Parent = v299.Instance,
				Visible = false,
				Pos = UDim2.fromOffset(0, 80),
				Size = UDim2.new(1, 0, 0, 30),
				Color = "ElementAlt",
				Z = 21
			})
		}

		t12.Frame.Instance.BackgroundTransparency = 1
		vorelis:StampResting(t12.Frame.Instance, "BackgroundTransparency", 1)
		t12.NameLabel = v142({
			Parent = t12.Frame.Instance,
			Text = "",
			Pos = UDim2.fromOffset(10, 0),
			Size = UDim2.fromOffset(100, 30),
			Align = Enum.TextXAlignment.Left,
			Truncate = true,
			Z = 22
		})
		t12.KeyLabel = v142({
			Parent = t12.Frame.Instance,
			Text = "",
			Pos = UDim2.fromOffset(115, 0),
			Size = UDim2.fromOffset(90, 30),
			Align = Enum.TextXAlignment.Center,
			Truncate = true,
			Z = 22
		})
		t12.ModeLabel = v142({
			Parent = t12.Frame.Instance,
			Text = "",
			Pos = UDim2.fromOffset(250, 0),
			Size = UDim2.fromOffset(65, 30),
			Align = Enum.TextXAlignment.Center,
			Truncate = true,
			Z = 22
		})

		local v313 = vorelis:Create("TextButton", {
			Parent = t12.Frame.Instance,
			Name = "\0",
			FontFace = vorelis.Font,
			TextColor3 = vorelis.Theme.Text,
			Text = "...",
			TextSize = 24,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -44, 0, -6),
			Size = UDim2.fromOffset(42, 34),
			ZIndex = 23,
			BorderSizePixel = 0
		}):AddToTheme({
			TextColor3 = "Text"
		})

		v313:Connect("MouseButton1Down", function()
			p177:OpenEditor(v313.Instance, true)
		end)
		t12.Update = function()
			t12.NameLabel.Instance.Text = p177.Name
			t12.KeyLabel.Instance.Text = p177:KeyName()
			t12.ModeLabel.Instance.Text = p177.Mode

			local v314 = p177.Toggle and p177.Toggle.Value and 0 or 1

			vorelis:StampResting(t12.Frame.Instance, "BackgroundTransparency", v314)
			vorelis:Tween({
				BackgroundTransparency = v314
			}, nil, t12.Frame.Instance)
		end
		t12.SetVisible = function(p178, p179)
			if t12.ShouldShow == p179 then
				return
			end

			t12.ShouldShow = p179

			if p179 then
				t12.Frame.Instance.Visible = true
				t12.Frame:FadeDescendants(true)
				keybindListObj:Reflow()
			else
				t12.Frame:FadeDescendants(false)
				keybindListObj:Reflow()
			end
		end
		table.insert(keybindListObj.Rows, t12)
		keybindListObj:Reflow(true)

		return t12
	end
	vorelis:MakeDraggable(v299.Instance)
	u296 = keybindListObj
	vorelis.KeybindListObj = keybindListObj

	return keybindListObj
end
local function v315(p180, p181, p182, p183, p184)
	local v316 = p183 or {}
	local ZIndex = p182.Instance.ZIndex
	local v318 = vorelis:Create("ImageButton", {
		Parent = p182.Instance,
		Name = "\0",
		AutoButtonColor = false,
		ImageColor3 = vorelis.Theme.DimText,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -p184 - 2, 0, 11),
		Size = UDim2.fromOffset(15, 15),
		ZIndex = ZIndex + 5,
		BorderSizePixel = 0
	}):AddToTheme({
		ImageColor3 = "DimText"
	})

	v20(v318.Instance, "keyboard")

	local t13 = {
		Name = v316.Name or p181.Name or "Keybind",
		Key = nil,
		Mode = "Toggle",
		ShowInBinds = v316.ShowInBinds ~= false,
		Listening = false,
		ListenStamp = 0,
		Toggle = p181,
		FromList = false,
		AnchorInstance = v318.Instance
	}
	local v320 = v140({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(200, 160),
		Color = "Section",
		Round = 10,
		Z = 70
	})
	local v321 = v140({
		Parent = v320.Instance,
		Pos = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(180, 32),
		Color = "Element",
		Round = 6,
		Clips = true,
		Z = 71
	})

	v145({
		Parent = v321.Instance,
		Icon = "circle-plus",
		Pos = UDim2.fromOffset(10, 9),
		Size = UDim2.fromOffset(14, 14),
		Color = "Text",
		Z = 72
	})

	local v322 = v142({
		Parent = v321.Instance,
		Text = "None",
		Pos = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Truncate = true,
		Z = 72
	})
	local v323 = v147(v321.Instance, 73)
	local v324 = v140({
		Parent = v320.Instance,
		Pos = UDim2.fromOffset(10, 50),
		Size = UDim2.fromOffset(180, 28),
		Color = "Element",
		Round = 6,
		Z = 71
	})
	local v325 = v140({
		Parent = v324.Instance,
		Pos = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(86, 24),
		Color = "Accent",
		Round = 5,
		Z = 72
	})
	local v326 = v142({
		Parent = v324.Instance,
		Text = "Toggle",
		Pos = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(90, 28),
		Align = Enum.TextXAlignment.Center,
		Z = 73
	})
	local v327 = v142({
		Parent = v324.Instance,
		Text = "Hold",
		Pos = UDim2.fromOffset(90, 0),
		Size = UDim2.fromOffset(90, 28),
		Align = Enum.TextXAlignment.Center,
		Z = 73
	})
	local tween2 = vorelis:Create("TextButton", {
		Parent = v324.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(90, 28),
		ZIndex = 74,
		BorderSizePixel = 0
	})
	local tween3 = vorelis:Create("TextButton", {
		Parent = v324.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(90, 0),
		Size = UDim2.fromOffset(90, 28),
		ZIndex = 74,
		BorderSizePixel = 0
	})

	v140({
		Parent = v320.Instance,
		Pos = UDim2.fromOffset(10, 86),
		Size = UDim2.fromOffset(180, 1),
		Color = "Line",
		Z = 71
	})

	local v330 = v140({
		Parent = v320.Instance,
		Transparency = 1,
		Pos = UDim2.fromOffset(10, 92),
		Size = UDim2.fromOffset(180, 28),
		Z = 71
	})
	local v331 = v142({
		Parent = v330.Instance,
		Text = "Value",
		Pos = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(120, 28),
		Color = "DimText",
		Z = 72
	})
	local v332 = v163(v330.Instance, UDim2.fromOffset(161, 5), 72)
	local v333 = v147(v330.Instance, 73)
	local v334 = v140({
		Parent = v320.Instance,
		Transparency = 1,
		Pos = UDim2.fromOffset(10, 124),
		Size = UDim2.fromOffset(180, 28),
		Z = 71
	})
	local v335 = v142({
		Parent = v334.Instance,
		Text = "Show in binds",
		Pos = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(140, 28),
		Color = "DimText",
		Z = 72
	})
	local v336 = v163(v334.Instance, UDim2.fromOffset(161, 5), 72)
	local v337 = v147(v334.Instance, 73)
	local v338 = v173(v320, 70, function(p185)
		return v185(function()
			return t13.AnchorInstance
		end, p185)
	end, function()
		return t13.AnchorInstance
	end)

	v338.Host = p180.HostPopup
	t13.KeyName = function()
		if not t13.Key then
			return "None"
		end

		if t13.Key.EnumType == Enum.UserInputType then
			return string.gsub(t13.Key.Name, "MouseButton", "Mouse")
		end

		return t13.Key.Name
	end

	local v339 = v297():AddRow(t13)

	local function v340()
		if v316.Flag then
			vorelis.Flags[v316.Flag] = {
				Key = t13.Key and t13.Key.Name or "None",
				KeyType = t13.Key and tostring(t13.Key.EnumType) or "None",
				Mode = t13.Mode,
				Binds = t13.ShowInBinds
			}
		end
	end
	local function v341(p186, p187, p188)
		if p187 then
			p186:ChangeItemTheme({
				TextColor3 = function()
					return Color3.new(0, 0, 0)
				end
			})
			vorelis:Tween({
				TextColor3 = Color3.new(0, 0, 0)
			}, p188, p186.Instance)
		else
			p186:ChangeItemTheme({
				TextColor3 = "Text"
			})
			vorelis:Tween({
				TextColor3 = vorelis.Theme.Text
			}, p188, p186.Instance)
		end
	end

	local u342

	local function v343(p189)
		local v344 = t13.Mode == "Toggle"

		if u342 == v344 then
			return
		end

		u342 = v344

		local tweenInfo = p189 and TweenInfo.new(0)

		tweenInfo = tweenInfo or nil
		vorelis:Tween({
			Position = UDim2.fromOffset(v344 and 2 or 92, 2)
		}, tweenInfo, v325.Instance)
		v341(v326, v344, tweenInfo)
		v341(v327, not v344, tweenInfo)
	end
	local function sync(p190, p191)
		v322.Instance.Text = t13.Listening and "..." or t13:KeyName()
		v343(p191)
		v332:SetVisual(p181.Value, p191)
		v331:ChangeItemTheme({
			TextColor3 = p181.Value and "Text" or "DimText"
		})
		vorelis:Tween({
			TextColor3 = p181.Value and vorelis.Theme.Text or vorelis.Theme.DimText
		}, p191 and TweenInfo.new(0) or nil, v331.Instance)
		v336:SetVisual(t13.ShowInBinds, p191)
		v335:ChangeItemTheme({
			TextColor3 = t13.ShowInBinds and "Text" or "DimText"
		})
		vorelis:Tween({
			TextColor3 = t13.ShowInBinds and vorelis.Theme.Text or vorelis.Theme.DimText
		}, p191 and TweenInfo.new(0) or nil, v335.Instance)
		v339:Update()
	end

	t13.Sync = sync
	t13.SetKey = function(p192, p193)
		t13.Key = p193
		v340()
		t13:Sync(true)
	end
	t13.SetMode = function(p194, p195)
		t13.Mode = p195
		v340()
		t13:Sync()
	end
	t13.OpenEditor = function(p196, p197, p198)
		t13.AnchorInstance = p197 or v318.Instance
		t13.FromList = p198 or false
		v338.NoDim = t13.FromList
		v338:SetOpen(true)
	end
	v318:Connect("MouseButton1Down", function()
		if v338.IsOpen then
			v338:SetOpen(false)

			return
		end

		t13.AnchorInstance = v318.Instance
		t13.FromList = false
		v338.NoDim = false
		v338:SetOpen(true)
	end)
	v323:Connect("MouseButton1Down", function()
		t13.Listening = true
		t13.ListenStamp = os.clock()
		v322.Instance.Text = "..."
	end)
	tween2:Connect("MouseButton1Down", function()
		t13:SetMode("Toggle")
	end)
	tween3:Connect("MouseButton1Down", function()
		t13:SetMode("Hold")
	end)
	v333:Connect("MouseButton1Down", function()
		p181:Set(not p181.Value)
	end)
	v337:Connect("MouseButton1Down", function()
		t13.ShowInBinds = not t13.ShowInBinds
		v340()
		t13:Sync()
		v339:SetVisible(t13.ShowInBinds)
	end)
	vorelis:Connect(v3.InputBegan, function(p199, p200)
		if t13.Listening then
			if os.clock() - t13.ListenStamp < 0.1 then
				return
			end

			t13.Listening = false

			if p199.UserInputType ~= Enum.UserInputType.Keyboard then
				if p199.UserInputType == Enum.UserInputType.MouseButton2 or p199.UserInputType == Enum.UserInputType.MouseButton3 then
					t13:SetKey(p199.UserInputType)
				else
					t13:Sync(true)
				end
			elseif p199.KeyCode == Enum.KeyCode.Escape or p199.KeyCode == Enum.KeyCode.Backspace then
				t13:SetKey(nil)
			else
				t13:SetKey(p199.KeyCode)
			end

			return
		end

		if p200 then
			return
		end

		if not t13.Key then
			return
		end

		if v3:GetFocusedTextBox() then
			return
		end

		if (t13.Key.EnumType ~= Enum.KeyCode or p199.KeyCode ~= t13.Key) and (t13.Key.EnumType ~= Enum.UserInputType or p199.UserInputType ~= t13.Key) then
			return
		end

		if t13.Mode == "Toggle" then
			p181:Set(not p181.Value)
		else
			p181:Set(true)
		end
	end)
	vorelis:Connect(v3.InputEnded, function(p201)
		if not t13.Key or t13.Mode ~= "Hold" then
			return
		end

		if t13.Key.EnumType == Enum.KeyCode and p201.KeyCode == t13.Key or t13.Key.EnumType == Enum.UserInputType and p201.UserInputType == t13.Key then
			p181:Set(false)
		end
	end)

	local Set = p181.Set

	p181.Set = function(p202, p203, p204)
		Set(p202, p203, p204)
		t13:Sync(p204)
	end

	if v316.Flag then
		vorelis.SetFlags[v316.Flag] = function(p205)
			if type(p205) ~= "table" then
				return
			end

			local u348

			if p205.KeyType == "KeyCode" then
				pcall(function()
					u348 = Enum.KeyCode[p205.Key]
				end)
			elseif p205.KeyType == "UserInputType" then
				pcall(function()
					u348 = Enum.UserInputType[p205.Key]
				end)
			end

			t13.Key = u348
			t13.Mode = p205.Mode or "Toggle"

			if p205.Binds ~= nil then
				t13.ShowInBinds = p205.Binds
				v339:SetVisible(t13.ShowInBinds)
			end

			v340()
			t13:Sync(true)
		end
	end

	if v316.Default then
		t13.Key = v316.Default
	end

	if v316.Mode then
		t13.Mode = v316.Mode
	end

	v339:SetVisible(t13.ShowInBinds)
	v340()
	t13:Sync(true)
	table.insert(vorelis.Keybinds, t13)

	return t13
end

vorelis.Toggle = function(p206, p207)
	local v349 = p207 or {}
	local v350 = p206:AddRow(37, v349.NoDivider)
	local ZIndex = v350.Instance.ZIndex
	local v352 = v163(v350.Instance, UDim2.fromOffset(15, 10), ZIndex + 1)
	local v353 = v142({
		Parent = v350.Instance,
		Text = v349.Name or "Toggle",
		Pos = UDim2.fromOffset(41, 0),
		Size = UDim2.new(1, -100, 1, 0),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})
	local v354 = v147(v350.Instance, ZIndex + 3)
	local t14 = {
		Value = v349.Default or false,
		Name = v349.Name or "Toggle"
	}
	local n9 = 27

	local function v357()
		n9 += 22

		return n9
	end

	t14.Set = function(p208, p209, p210)
		local value = p209 and true

		t14.Value = value or false

		if v349.Flag then
			vorelis.Flags[v349.Flag] = t14.Value
		end

		v352:SetVisual(t14.Value, p210)
		v353:ChangeItemTheme({
			TextColor3 = t14.Value and "Text" or "DimText"
		})
		vorelis:Tween({
			TextColor3 = t14.Value and vorelis.Theme.Text or vorelis.Theme.DimText
		}, p210 and TweenInfo.new(0) or nil, v353.Instance)
		vorelis:SafeCall(v349.Callback, t14.Value)
	end
	v354:Connect("MouseButton1Down", function()
		t14:Set(not t14.Value)
	end)

	if v349.Flag then
		vorelis.SetFlags[v349.Flag] = function(p211)
			t14:Set(p211)
		end
	end

	v287(p206, "Toggle", v349.Name or "Toggle", t14)
	t14.Extra = function()
		return v288(p206, v350, 14, v357())
	end
	t14.Settings = function(_, options)
		return vorelis.AttachSidePanel(p206, v350, v357(), options)
	end
	t14.Keybind = function(p212, p213)
		return v315(p206, t14, v350, p213, v357())
	end
	t14:Set(t14.Value, true)

	return t14
end

local function v359(p214, p215, p216)
	local v360 = v140({
		Parent = p214.Instance,
		Pos = UDim2.fromOffset(15, 31),
		Size = UDim2.fromOffset(p216 - 30, 7),
		Color = "Element",
		Round = true,
		Z = p215 + 1
	})
	local v361 = v140({
		Parent = v360.Instance,
		Size = UDim2.fromOffset(6, 7),
		Round = true,
		Z = p215 + 2
	})

	vorelis:RegisterGradient(vorelis:Create("UIGradient", {
		Parent = v361.Instance
	}).Instance)

	return v360, v361
end
local function v362(p217, p218, p219)
	local v363 = v140({
		Parent = p217,
		Anchor = Vector2.new(0.5, 0.5),
		Pos = p218,
		Size = UDim2.fromOffset(11, 11),
		Transparency = 1,
		Round = true,
		Z = p219 + 4
	})
	local v364 = v140({
		Parent = v363.Instance,
		Anchor = Vector2.new(0.5, 1),
		Pos = UDim2.new(0.5, 0, 0, -8),
		Size = UDim2.fromOffset(48, 21),
		Color = "ElementAlt",
		Transparency = 1,
		Round = 50,
		Z = p219 + 5
	})
	local v365 = v142({
		Parent = v364.Instance,
		Text = "0",
		TextSize = 13,
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Transparency = 1,
		Z = p219 + 6
	})

	return v363, v365, function(p220)
		local v366 = vorelis
		local StampResting = vorelis.StampResting
		local Instance_ = v363.Instance
		local s2 = "BackgroundTransparency"

		StampResting(v366, Instance_, s2, p220 and 0 or 1)
		vorelis:StampResting(v364.Instance, s2, p220 and 0 or 1)
		vorelis:StampResting(v365.Instance, "TextTransparency", p220 and 0 or 1)

		local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		vorelis:Tween({
			BackgroundTransparency = p220 and 0 or 1
		}, tweenInfo, v363.Instance)
		vorelis:Tween({
			BackgroundTransparency = p220 and 0 or 1
		}, tweenInfo, v364.Instance)
		vorelis:Tween({
			TextTransparency = p220 and 0 or 1
		}, tweenInfo, v365.Instance)
	end
end

vorelis.Slider = function(p221, p222)
	local v371 = p222 or {}
	local Min = v371.Min or 0
	local Max = v371.Max or 100
	local Float = v371.Float or 1
	local Suffix = v371.Suffix or ""
	local v376 = p221:AddRow(48, v371.NoDivider)
	local ZIndex = v376.Instance.ZIndex
	local Width = p221.Width

	v142({
		Parent = v376.Instance,
		Text = v371.Name or "Slider",
		Pos = UDim2.fromOffset(15, 4),
		Size = UDim2.new(1, -130, 0, 17),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})

	local v379 = v142({
		Parent = v376.Instance,
		Text = "",
		Pos = UDim2.new(1, -115, 0, 4),
		Size = UDim2.fromOffset(100, 17),
		Align = Enum.TextXAlignment.Right,
		Z = ZIndex + 1
	})
	local v380, v381 = v359(v376, ZIndex, Width)
	local _, v383, v384 = v362(v381.Instance, UDim2.new(1, 0, 0.5, 0), ZIndex)
	local tween2 = vorelis:Create("TextButton", {
		Parent = v376.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(15, 22),
		Size = UDim2.fromOffset(Width - 30, 22),
		ZIndex = ZIndex + 3,
		BorderSizePixel = 0
	})
	local t15 = {
		Value = v371.Default or Min,
		MinValue = Min,
		MaxValue = Max
	}
	local u387 = false

	t15.Set = function(p223, p224, p225)
		local v388 = vorelis:Round(math.clamp(p224, Min, Max), Float)

		t15.Value = v388

		if v371.Flag then
			vorelis.Flags[v371.Flag] = v388
		end

		local v389 = (v388 - Min) / math.max(Max - Min, 0.0001)
		local tweenInfo = p225 and TweenInfo.new(0) or nil

		vorelis:Tween({
			Size = UDim2.fromOffset(math.max(v389 * (Width - 30), 6), 7)
		}, tweenInfo, v381.Instance)
		v379.Instance.Text = tostring(v388) .. Suffix
		v383.Instance.Text = tostring(v388)
		vorelis:SafeCall(v371.Callback, v388)
	end

	local function v391()
		t15:Set(Min + (Max - Min) * math.clamp(((v3:GetMouseLocation() - Vector2.new(0, Y)).X - v380.Instance.AbsolutePosition.X) / v380.Instance.AbsoluteSize.X, 0, 1))
	end

	vorelis:Connect(tween2.Instance.InputBegan, function(p226)
		if p226.UserInputType == Enum.UserInputType.MouseButton1 then
			u387 = true
			v384(true)
			v391()

			return
		elseif p226.UserInputType == Enum.UserInputType.Touch then
			u387 = true
			v384(true)
			v391()
		end
	end)
	vorelis:Connect(v3.InputChanged, function(p227)
		if u387 then
			if p227.UserInputType == Enum.UserInputType.MouseMovement or p227.UserInputType == Enum.UserInputType.Touch then
				v391()
			end
		end
	end)
	vorelis:Connect(v3.InputEnded, function(p228)
		if (p228.UserInputType == Enum.UserInputType.MouseButton1 or p228.UserInputType == Enum.UserInputType.Touch) and u387 then
			u387 = false
			v384(false)
		end
	end)

	if v371.Flag then
		vorelis.SetFlags[v371.Flag] = function(p229)
			t15:Set(p229, true)
		end
	end

	v287(p221, "Slider", v371.Name or "Slider", t15)
	t15.Extra = function()
		v379.Instance.Position = UDim2.new(1, -135, 0, 4)

		return v288(p221, v376, 8)
	end
	t15:Set(t15.Value, true)

	return t15
end
vorelis.RangeSlider = function(p230, p231)
	local v392 = p231 or {}
	local Min = v392.Min or 0
	local Max = v392.Max or 100
	local Float = v392.Float or 1
	local Suffix = v392.Suffix or ""
	local MinGap = v392.MinGap or 0
	local v398 = p230:AddRow(48, v392.NoDivider)
	local ZIndex = v398.Instance.ZIndex
	local Width = p230.Width

	v142({
		Parent = v398.Instance,
		Text = v392.Name or "Range",
		Pos = UDim2.fromOffset(15, 4),
		Size = UDim2.new(1, -160, 0, 17),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})

	local v401 = v142({
		Parent = v398.Instance,
		Text = "",
		Pos = UDim2.new(1, -145, 0, 4),
		Size = UDim2.fromOffset(130, 17),
		Align = Enum.TextXAlignment.Right,
		Z = ZIndex + 1
	})
	local v402, v403 = v359(v398, ZIndex, Width)

	v403.Instance.Position = UDim2.fromOffset(0, 0)

	local _, v405, v406 = v362(v403.Instance, UDim2.new(0, 0, 0.5, 0), ZIndex)
	local _, v408, v409 = v362(v403.Instance, UDim2.new(1, 0, 0.5, 0), ZIndex)
	local tween2 = vorelis:Create("TextButton", {
		Parent = v398.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(15, 22),
		Size = UDim2.fromOffset(Width - 30, 22),
		ZIndex = ZIndex + 3,
		BorderSizePixel = 0
	})
	local t16 = {
		Min = v392.DefaultMin or Min,
		Max = v392.DefaultMax or Max,
		MinValue = Min,
		MaxValue = Max
	}
	local u412 = false
	local s3 = "Max"

	t16.Set = function(p232, p233, p234, p235, p236)
		local min = vorelis:Round(math.clamp(p233, Min, Max), Float)
		local max = vorelis:Round(math.clamp(p234, Min, Max), Float)

		if max - min < MinGap then
			if p236 == "Min" then
				min = math.max(Min, max - MinGap)
			else
				max = math.min(Max, min + MinGap)
			end

			if max - min < MinGap then
				min = math.max(Min, max - MinGap)
			end
		end

		if max < min then
			local v416 = min

			min = max
			max = v416
		end

		t16.Min = min
		t16.Max = max

		if v392.Flag then
			vorelis.Flags[v392.Flag] = {
				Min = min,
				Max = max
			}
		end

		local v417 = Width - 30
		local v418 = (min - Min) / math.max(Max - Min, 0.0001)
		local v419 = (max - Min) / math.max(Max - Min, 0.0001)
		local tweenInfo = p235 and TweenInfo.new(0) or nil

		vorelis:Tween({
			Position = UDim2.fromOffset(v418 * v417, 0),
			Size = UDim2.fromOffset(math.max((v419 - v418) * v417, 2), 7)
		}, tweenInfo, v403.Instance)

		local v421 = Suffix

		v401.Instance.Text = tostring(min) .. v421 .. " - " .. tostring(max) .. Suffix
		v405.Instance.Text = tostring(min)
		v408.Instance.Text = tostring(max)
		vorelis:SafeCall(v392.Callback, min, max)
	end

	local function v422()
		local v423 = Min + (Max - Min) * math.clamp(((v3:GetMouseLocation() - Vector2.new(0, Y)).X - v402.Instance.AbsolutePosition.X) / v402.Instance.AbsoluteSize.X, 0, 1)

		if s3 == "Min" then
			t16:Set(v423, t16.Max, false, "Min")
		else
			t16:Set(t16.Min, v423, false, "Max")
		end
	end

	vorelis:Connect(tween2.Instance.InputBegan, function(p237)
		if p237.UserInputType == Enum.UserInputType.MouseButton1 or p237.UserInputType == Enum.UserInputType.Touch then
			local v424 = v3:GetMouseLocation() - Vector2.new(0, Y)
			local AbsolutePosition = v403.Instance.AbsolutePosition
			local AbsoluteSize = v403.Instance.AbsoluteSize

			s3 = math.abs(v424.X - AbsolutePosition.X) < math.abs(v424.X - (AbsolutePosition.X + AbsoluteSize.X)) and "Min" or "Max"
			u412 = true

			if s3 == "Min" then
				v406(true)
			else
				v409(true)
			end

			v422()
		end
	end)
	vorelis:Connect(v3.InputChanged, function(p238)
		if u412 and (p238.UserInputType == Enum.UserInputType.MouseMovement or p238.UserInputType == Enum.UserInputType.Touch) then
			v422()
		end
	end)
	vorelis:Connect(v3.InputEnded, function(p239)
		if (p239.UserInputType == Enum.UserInputType.MouseButton1 or p239.UserInputType == Enum.UserInputType.Touch) and u412 then
			u412 = false
			v406(false)
			v409(false)
		end
	end)

	if v392.Flag then
		vorelis.SetFlags[v392.Flag] = function(p240)
			if type(p240) == "table" and p240.Min ~= nil then
				t16:Set(p240.Min, p240.Max, true)
			end
		end
	end

	v287(p230, "RangeSlider", v392.Name or "Range", t16)
	t16.Extra = function()
		v401.Instance.Position = UDim2.new(1, -165, 0, 4)

		return v288(p230, v398, 8)
	end
	t16:Set(t16.Min, t16.Max, true)

	return t16
end
vorelis.Dropdown = function(p241, p242)
	local v427 = p242 or {}
	local Options = v427.Options or {}
	local Multi = v427.Multi or v427.MultiSelect or false
	local v430 = p241:AddRow(64, v427.NoDivider)
	local ZIndex = v430.Instance.ZIndex
	local Width = p241.Width

	v142({
		Parent = v430.Instance,
		Text = v427.Name or "Dropdown",
		Pos = UDim2.fromOffset(15, 4),
		Size = UDim2.new(1, -60, 0, 17),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})

	local v433 = v140({
		Parent = v430.Instance,
		Pos = UDim2.fromOffset(15, 27),
		Size = UDim2.fromOffset(Width - 30, 30),
		Color = "Element",
		Round = 6,
		Clips = true,
		Z = ZIndex + 1
	})
	local v434 = v142({
		Parent = v433.Instance,
		Text = "None",
		Pos = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -44, 1, 0),
		Truncate = true,
		Z = ZIndex + 2
	})
	local v435 = v145({
		Parent = v433.Instance,
		Icon = "115907894584787",
		Pos = UDim2.new(1, -25, 0, 11),
		Size = UDim2.fromOffset(13, 9),
		Color = "DimText",
		Z = ZIndex + 2
	})
	local v436 = v147(v433.Instance, ZIndex + 3)
	local v437 = v188(function()
		return v433.Instance
	end, math.max(72, ZIndex + 12))

	v437.Host = p241.HostPopup
	v437.OnState = function(p243)
		local v438 = vorelis
		local Tween = vorelis.Tween
		local v441 = p243
		local t17 = {
			Rotation = v441 and 180 or 0
		}

		Tween(v438, t17, nil, v435.Instance)
	end

	local t18 = {
		Value = Multi and {} or nil,
		Multi = Multi,
		Popup = v437
	}

	local function v443(p244)
		if Multi then
			local value = {}

			for _, v in v437.Order, nil, nil do
				if v.Selected then
					table.insert(value, v.Option)
				end
			end

			t18.Value = value
			v434.Instance.Text = #value > 0 and table.concat(value, ", ") or "None"

			if v427.Flag then
				vorelis.Flags[v427.Flag] = value
			end
		else
			v434.Instance.Text = t18.Value ~= nil and tostring(t18.Value) or "None"

			if v427.Flag then
				vorelis.Flags[v427.Flag] = t18.Value
			end
		end

		if t18.SearchMini then
			t18.SearchMini.Text = v434.Instance.Text
		end

		if not p244 then
			vorelis:SafeCall(v427.Callback, t18.Value)
		end
	end

	for _, v in Options, nil, nil do
		v437:AddRow(tostring(v)).Option = v
	end

	v437.OnPick = function(p245)
		if Multi then
			p245:Set(not p245.Selected)
		else
			for _, v in v437.Order, nil, nil do
				v:Set(v == p245)
			end

			t18.Value = p245.Option
		end

		v443()
	end
	t18.Set = function(p246, p247, p248)
		if Multi then
			local t19 = {}

			if type(p247) == "table" then
				for _, v in p247, nil, nil do
					t19[tostring(v)] = true
				end
			end

			for _, v in v437.Order, nil, nil do
				v:Set(t19[tostring(v.Option)] == true, p248)
			end
		else
			t18.Value = nil

			for _, v in v437.Order, nil, nil do
				local v458 = tostring(v.Option) == tostring(p247)

				v:Set(v458, p248)

				if v458 then
					t18.Value = v.Option
				end
			end
		end

		v443(p248)
	end
	t18.Refresh = function(p249, p250)
		v437:Clear()

		for _, v in p250, nil, nil do
			v437:AddRow(tostring(v)).Option = v
		end

		t18.Value = Multi and {} or nil
		v443(true)
	end
	v436:Connect("MouseButton1Down", function()
		v437.AnchorOverride = nil
		v437.Host = p241.HostPopup
		v437:SetOpen(not v437.IsOpen)
	end)

	if v427.Flag then
		vorelis.SetFlags[v427.Flag] = function(p251)
			t18:Set(p251, true)
		end
	end

	v287(p241, "Dropdown", v427.Name or "Dropdown", t18)
	t18.Extra = function()
		return v288(p241, v430, 8)
	end

	if v427.Default == nil then
		v443(true)
	else
		t18:Set(v427.Default, true)
	end

	return t18
end
vorelis.Textbox = function(p252, p253)
	local v461 = p253 or {}
	local Inputs = v461.Inputs or { {
		Placeholder = v461.Placeholder,
		Default = v461.Default,
		Flag = v461.Flag
	} }
	local v463 = v461.Name ~= nil
	local v464 = p252:AddRow(v463 and 58 or 40, v461.NoDivider)
	local ZIndex = v464.Instance.ZIndex
	local Width = p252.Width
	local v467 = v463 and 27 or 5

	if v463 then
		v142({
			Parent = v464.Instance,
			Text = v461.Name,
			Pos = UDim2.fromOffset(15, 4),
			Size = UDim2.new(1, -60, 0, 17),
			Color = "DimText",
			Truncate = true,
			Z = ZIndex + 1
		})
	end

	local v468 = #Inputs
	local v469 = math.floor((Width - 30 - (v468 - 1) * 8) / v468)
	local t20 = {
		Values = {}
	}
	local t21 = {}

	local function v472()
		vorelis:SafeCall(v461.Callback, table.unpack(t20.Values, 1, v468))
	end

	for k, v in Inputs, nil, nil do
		local v475 = v148({
			Parent = v140({
				Parent = v464.Instance,
				Pos = UDim2.fromOffset(15 + (k - 1) * (v469 + 8), v467),
				Size = UDim2.fromOffset(v469, 30),
				Color = "Element",
				Round = 6,
				Clips = true,
				Z = ZIndex + 1
			}).Instance,
			Text = v.Default and tostring(v.Default) or "",
			Placeholder = v.Placeholder or "",
			Pos = UDim2.fromOffset(6, 0),
			Size = UDim2.new(1, -12, 1, 0),
			Align = Enum.TextXAlignment.Center,
			Z = ZIndex + 2
		})

		t21[k] = v475
		t20.Values[k] = v.Default and tostring(v.Default) or ""

		local function v476(p254)
			t20.Values[k] = v475.Instance.Text

			if v.Flag then
				vorelis.Flags[v.Flag] = v475.Instance.Text
			end

			if p254 then
				v472()
			end
		end

		vorelis:Connect(v475.Instance.FocusLost, function()
			v476(true)
		end)
		vorelis:Connect(v475.Instance:GetPropertyChangedSignal("Text"), function()
			v476(false)
		end)

		if v.Flag then
			vorelis.SetFlags[v.Flag] = function(p255)
				v475.Instance.Text = tostring(p255)
				v476(false)
			end
		end
	end

	t20.Set = function(p256, p257, p258)
		if t21[p257] then
			t21[p257].Instance.Text = tostring(p258)
			t20.Values[p257] = tostring(p258)
		end
	end
	t20.Get = function(p259, p260)
		return t20.Values[p260]
	end
	v287(p252, "Textbox", v461.Name or Inputs[1] and Inputs[1].Placeholder or "Textbox", t20)
	t20.Extra = function()
		return v288(p252, v464, v463 and 8 or 15)
	end

	return t20
end
vorelis.Button = function(p261, p262)
	local v477 = p262 or {}
	local v478 = p261:AddRow(46, v477.NoDivider)
	local ZIndex = v478.Instance.ZIndex
	local Width = p261.Width
	local v481 = v140({
		Parent = v478.Instance,
		Pos = UDim2.fromOffset(15, 8),
		Size = UDim2.fromOffset(Width - 30, 30),
		Clips = true,
		Color = "Element",
		Round = 6,
		Z = ZIndex + 1
	})
	local v482 = v142
	local t22 = {
		Parent = v481.Instance,
		Text = v477.Name or "Button",
		Size = UDim2.new(1, 0, 1, 0)
	}

	t22.Align = Enum.TextXAlignment.Center
	t22.Z = ZIndex + 3

	local v484 = v482(t22)
	local t23 = {
		Press = function()
			ripple(v481.Instance)
			vorelis:SafeCall(v477.Callback)
		end,
		SetText = function(p263, p264)
			v484.Instance.Text = p264
		end
	}

	v147(v481.Instance, ZIndex + 4):Connect("MouseButton1Down", function()
		t23:Press()
	end)
	v287(p261, "Button", v477.Name or "Button", t23)
	t23.Extra = function()
		v481.Instance.Size = UDim2.fromOffset(Width - 52, 30)

		return v288(p261, v478, 18)
	end

	return t23
end
vorelis.Colorpicker = function(p265, p266)
	local v486 = p266 or {}
	local v487 = p265:AddRow(37, v486.NoDivider)
	local ZIndex = v487.Instance.ZIndex

	v142({
		Parent = v487.Instance,
		Text = v486.Name or "Color",
		Pos = UDim2.fromOffset(15, 0),
		Size = UDim2.new(1, -80, 1, 0),
		Truncate = true,
		Z = ZIndex + 1
	})

	local v489 = v219(v487.Instance, UDim2.new(1, -35, 0, 8), ZIndex + 2)
	local tween2 = vorelis:Create("TextButton", {
		Parent = v487.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -45, 0, 0),
		Size = UDim2.new(0, 45, 1, 0),
		ZIndex = ZIndex + 4,
		BorderSizePixel = 0
	})
	local v491 = v223(function()
		return v489.Halo.Instance
	end, v486.Name, math.max(73, ZIndex + 14))

	v491.Host = p265.HostPopup

	local t24 = {
		Value = v486.Default or vorelis.Theme.Accent,
		Alpha = v486.Alpha or 0,
		Popup = v491
	}

	local function v493(p267, p268, p269)
		t24.Value = p267
		t24.Alpha = p268 or 0
		v489:SetColor(p267, t24.Alpha)

		if v486.Flag then
			vorelis.Flags[v486.Flag] = {
				__color = p267:ToHex(),
				__alpha = t24.Alpha
			}
		end

		if not p269 then
			vorelis:SafeCall(v486.Callback, p267, t24.Alpha)
		end
	end

	v491.Callback = function(p270, p271)
		v493(p270, p271, false)
	end
	t24.Set = function(p272, p273, p274, p275)
		v491:Set(p273, p274 or 0, true)
		v493(p273, p274, p275)
	end
	tween2:Connect("MouseButton1Down", function()
		v491.AnchorOverride = nil
		v491.Host = p265.HostPopup
		v491:SetOpen(not v491.IsOpen)
	end)

	if v486.Flag then
		vorelis.SetFlags[v486.Flag] = function(p276, p277)
			t24:Set(p276, p277, true)
		end
	end

	v287(p265, "Colorpicker", v486.Name or "Color", t24)
	t24:Set(t24.Value, t24.Alpha, true)

	return t24
end
vorelis.Paragraph = function(p278, p279)
	local v494 = p279 or {}
	local Width = p278.Width
	local Content = v494.Content or ""
	local vector2 = Content ~= "" and v24(Content, 13, Width - 30, vorelis.Font) or Vector2.new(0, 0)
	local v498 = p278:AddRow(28 + (Content ~= "" and vector2.Y + 8 or 4), v494.NoDivider)
	local ZIndex = v498.Instance.ZIndex
	local v500 = v142({
		Parent = v498.Instance,
		Text = v494.Title or "Paragraph",
		Pos = UDim2.fromOffset(15, 6),
		Size = UDim2.new(1, -30, 0, 17),
		Z = ZIndex + 1
	})
	local v501

	if Content ~= "" then
		v501 = v142({
			Parent = v498.Instance,
			Text = Content,
			TextSize = 13,
			Wrapped = true,
			Pos = UDim2.fromOffset(15, 27),
			Size = UDim2.new(1, -30, 0, vector2.Y),
			Color = "DimText",
			YAlign = Enum.TextYAlignment.Top,
			Z = ZIndex + 1
		})
	end

	return {
		SetTitle = function(p280, p281)
			v500.Instance.Text = p281
		end,
		SetContent = function(p282, p283)
			if v501 then
				v501.Instance.Text = p283
			end
		end
	}
end
vorelis.Window = function(p284, p285)
	local v502 = p285 or {}
	local window = {
		Name = v502.Name or "Vorelis",
		Icon = v502.Icon or "98995001413005",
		Tabs = {},
		SelectedTab = nil,
		CurrentSub = nil,
		SidebarOrder = {},
		TabCount = 0,
		IsOpen = true,
		Debounce = false,
		IntroPlayed = false
	}
	local items = {}

	window.Items = items

	local v505 = vorelis.WindowWidth - vorelis.SidebarWidth
	local v506 = vorelis.WindowHeight - 90

	items.MainFrame = v140({
		Parent = vorelis.Holder.Instance,
		Anchor = Vector2.new(0.5, 0.5),
		Pos = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(vorelis.WindowWidth, vorelis.WindowHeight),
		Visible = false,
		Transparency = 1,
		Clips = true,
		Color = "Background",
		Round = 15,
		Z = 1
	})
	items.TabsHolder = v140({
		Parent = items.MainFrame.Instance,
		Size = UDim2.new(0, vorelis.SidebarWidth, 1, 0),
		Transparency = 1,
		Clips = true,
		Color = "Sidebar",
		Round = 15,
		Z = 2
	})
	items.HolderPatch = v140({
		Parent = items.TabsHolder.Instance,
		Pos = UDim2.new(1, -15, 0, 0),
		Size = UDim2.new(0, 15, 1, 0),
		Transparency = 1,
		Color = "Sidebar",
		Z = 2
	})
	items.HubIcon = v145({
		Parent = items.TabsHolder.Instance,
		Icon = window.Icon,
		Pos = UDim2.fromOffset(15, 12),
		Size = UDim2.fromOffset(26, 26),
		Transparency = 1,
		Z = 3
	})
	items.HubName = v142({
		Parent = items.TabsHolder.Instance,
		Text = window.Name,
		TextSize = 21,
		Pos = UDim2.fromOffset(51, 15),
		Size = UDim2.fromOffset(144, 26),
		Transparency = 1,
		Z = 3
	})
	items.HubName.Instance.FontFace = vorelis.TitleFont
	vorelis:Create("UIPadding", {
		Parent = items.HubName.Instance,
		PaddingTop = UDim.new(0, 6)
	})
	items.SearchBar = v140({
		Parent = items.TabsHolder.Instance,
		Visible = false,
		Pos = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 0, 31),
		Color = "Selected",
		Z = 3
	})
	v145({
		Parent = items.SearchBar.Instance,
		Icon = "10734943674",
		Pos = UDim2.fromOffset(15, 8),
		Size = UDim2.fromOffset(14, 14),
		Color = "DimText",
		Z = 4
	})
	items.SearchInput = v148({
		Parent = items.SearchBar.Instance,
		Placeholder = "Search",
		Pos = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Z = 4
	})
	items.SidebarDivider = v140({
		Parent = items.TabsHolder.Instance,
		Visible = false,
		Pos = UDim2.fromOffset(0, 97),
		Size = UDim2.new(1, 0, 0, 1),
		Color = "Line",
		Z = 3
	})
	table.insert(window.SidebarOrder, {
		Object = items.SearchBar,
		X = 0,
		Y = 52
	})
	table.insert(window.SidebarOrder, {
		Object = items.SidebarDivider,
		X = 0,
		Y = 97
	})

	local function v507(p286, p287)
		local v508 = v140({
			Parent = items.MainFrame.Instance,
			Visible = false,
			Pos = UDim2.fromOffset(p286, 15),
			Size = UDim2.fromOffset(35, 35),
			Color = "Selected",
			Round = 8,
			Z = 3
		})

		v145({
			Parent = v508.Instance,
			Icon = p287,
			Anchor = Vector2.new(0.5, 0.5),
			Pos = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			Color = "DimText",
			Z = 4
		})

		return v508, v147(v508.Instance, 5)
	end

	local v509, v510 = v507(225, "99910508437174")

	items.ConfigsButton = v509
	items.ConfigsHit = v510

	local v511, v512 = v507(vorelis.WindowWidth - 50, "10734950309")

	items.SettingsButton = v511
	items.SettingsHit = v512

	if v14 then
		items.SettingsButton.Instance.Position = UDim2.fromOffset(vorelis.WindowWidth - 90, 15)

		local v513, v514 = v507(vorelis.WindowWidth - 50, "10747384394")

		items.CloseButton = v513
		items.CloseHit = v514
		items.CloseHit:Connect("MouseButton1Down", function()
			window:SetOpen(false)
		end)
	end

	items.Changer = v140({
		Parent = items.MainFrame.Instance,
		Visible = false,
		Pos = UDim2.fromOffset(270, 15),
		Size = UDim2.fromOffset(190, 35),
		Color = "Selected",
		Round = 8,
		Z = 3
	})
	items.ChangerName = v142({
		Parent = items.Changer.Instance,
		Text = "...",
		Pos = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -46, 1, 0),
		Color = "DimText",
		Truncate = true,
		Z = 4
	})
	items.ChangerArrow = v145({
		Parent = items.Changer.Instance,
		Icon = "115907894584787",
		Pos = UDim2.new(1, -26, 0, 13),
		Size = UDim2.fromOffset(13, 9),
		Color = "DimText",
		Z = 4
	})
	items.ChangerHit = v147(items.Changer.Instance, 5)
	items.TabInfo = v142({
		Parent = items.MainFrame.Instance,
		Text = "",
		TextSize = 15,
		Pos = UDim2.fromOffset(225, 60),
		Size = UDim2.fromOffset(240, 18),
		Z = 3
	})
	items.HeaderArrow = v145({
		Parent = items.MainFrame.Instance,
		Icon = "115907894584787",
		Rotation = 270,
		Pos = UDim2.fromOffset(280, 65),
		Size = UDim2.fromOffset(11, 8),
		Color = "DimText",
		Z = 3
	})
	items.SubInfo = v142({
		Parent = items.MainFrame.Instance,
		Text = "",
		TextSize = 15,
		Pos = UDim2.fromOffset(300, 60),
		Size = UDim2.fromOffset(240, 18),
		Color = "DimText",
		Z = 3
	})
	items.ContentArea = v140({
		Parent = items.MainFrame.Instance,
		Transparency = 1,
		Clips = true,
		Pos = UDim2.fromOffset(vorelis.SidebarWidth, 90),
		Size = UDim2.fromOffset(v505, v506),
		Z = 2
	})
	vorelis:MakeDraggable(items.MainFrame.Instance)
	table.insert(vorelis.Windows, window)

	local n10 = 0

	local function v516()
		local X = items.TabInfo.Instance.TextBounds.X

		items.HeaderArrow.Instance.Position = UDim2.fromOffset(225 + X + 12, 65)
		items.SubInfo.Instance.Position = UDim2.fromOffset(225 + X + 32, 60)
	end

	vorelis:Connect(items.TabInfo.Instance:GetPropertyChangedSignal("TextBounds"), function()
		if os.clock() - n10 > 0.6 then
			v516()
		end
	end)
	window.UpdateHeader = function(p288, p289)
		items.TabInfo.Instance.Text = window.SelectedTab and window.SelectedTab.Name or ""
		items.SubInfo.Instance.Text = window.CurrentSub and window.CurrentSub.Name or ""
		items.ChangerName.Instance.Text = window.CurrentSub and window.CurrentSub.Name or "..."

		if not p289 then
			v516()

			return
		end

		n10 = os.clock()
		vorelis:StampResting(items.TabInfo.Instance, "TextTransparency", 0)
		vorelis:StampResting(items.SubInfo.Instance, "TextTransparency", 0)
		vorelis:StampResting(items.HeaderArrow.Instance, "ImageTransparency", 0)
		items.TabInfo.Instance.TextTransparency = 1
		items.SubInfo.Instance.TextTransparency = 1
		items.HeaderArrow.Instance.ImageTransparency = 1
		task.delay(0.05, function()
			v516()

			local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

			items.TabInfo.Instance.Position = UDim2.fromOffset(210, 60)
			vorelis:Tween({
				Position = UDim2.fromOffset(225, 60),
				TextTransparency = 0
			}, tweenInfo, items.TabInfo.Instance)

			local Position2 = items.HeaderArrow.Instance.Position

			items.HeaderArrow.Instance.Position = Position2 - UDim2.fromOffset(15, 0)
			vorelis:Tween({
				Position = Position2,
				ImageTransparency = 0
			}, tweenInfo, items.HeaderArrow.Instance)

			local Position3 = items.SubInfo.Instance.Position

			items.SubInfo.Instance.Position = Position3 - UDim2.fromOffset(15, 0)
			vorelis:Tween({
				Position = Position3,
				TextTransparency = 0
			}, tweenInfo, items.SubInfo.Instance)
		end)
	end
	window.Center = function()
		items.MainFrame.Instance.Position = UDim2.new(0.5, 0, 0.5, 0)
	end
	window.SetOpen = function(p290, p291)
		if window.Debounce or window.IsOpen == p291 then
			return
		end

		window.Debounce = true
		window.IsOpen = p291

		if not p291 then
			vorelis:CloseAllPopups()
		end

		items.MainFrame:FadeDescendants(p291, function()
			window.Debounce = false
		end)

		if vorelis.KeybindListObj and not vorelis.KeybindPinned then
			vorelis.KeybindListObj:ApplyState()
		end
	end
	vorelis:Connect(v3.InputBegan, function(p292, p293)
		if p293 then
			return
		end

		if v3:GetFocusedTextBox() then
			return
		end

		if p292.KeyCode == vorelis.MenuKeybind then
			window:SetOpen(not window.IsOpen)
		end
	end)

	if v14 then
		local function v521()
			local v522 = workspace.CurrentCamera.ViewportSize / vorelis:GetScreenScale()
			local v523 = math.clamp(v522.X * 0.62 - 22, 0, v522.X - 44)
			local v524 = math.clamp(v522.Y * 0.46 - 22, 0, v522.Y - 44)

			return UDim2.fromOffset(v523, v524)
		end

		local v525 = vorelis:Create("ImageButton", {
			Parent = vorelis.Holder.Instance,
			Name = "\0",
			AutoButtonColor = false,
			Position = v521(),
			Size = UDim2.fromOffset(44, 44),
			ZIndex = 95,
			BorderSizePixel = 0,
			BackgroundColor3 = vorelis.Theme.Background
		}):AddToTheme({
			BackgroundColor3 = "Background"
		})

		v139(v525)
		vorelis:Create("UIStroke", {
			Parent = v525.Instance,
			Color = vorelis.Theme.Line,
			Thickness = 1
		}):AddToTheme({
			Color = "Line"
		})
		v145({
			Parent = v525.Instance,
			Icon = "menu",
			Anchor = Vector2.new(0.5, 0.5),
			Pos = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			Color = "Accent",
			Z = 96
		})
		v525:Connect("MouseButton1Click", function()
			window:SetOpen(not window.IsOpen)
		end)
		vorelis:MakeDraggable(v525.Instance)
	end

	local v526 = v140({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(380, 45),
		Color = "Section",
		Round = 8,
		Z = 60
	})
	local v527 = v150({
		Parent = v526.Instance,
		AutoCanvas = true,
		Bar = 4,
		Pos = UDim2.fromOffset(0, 4),
		Size = UDim2.new(1, -6, 1, -8),
		Z = 61
	})

	vorelis:Create("UIListLayout", {
		Parent = v527.Instance,
		SortOrder = Enum.SortOrder.LayoutOrder
	})

	local v528 = v173(v526, 60, function(p294)
		local screenScale = vorelis:GetScreenScale()
		local Instance_ = items.SearchBar.Instance

		return UDim2.fromOffset((Instance_.AbsolutePosition.X + Instance_.AbsoluteSize.X) / screenScale + (p294 or 0) + 2, (Instance_.AbsolutePosition.Y + Y) / screenScale)
	end, function()
		return items.SearchBar.Instance
	end)
	local v531 = v140({
		Parent = v526.Instance,
		RawColor = Color3.new(0, 0, 0),
		Transparency = 1,
		Visible = false,
		Size = UDim2.new(1, 0, 1, 0),
		Round = 8,
		Z = 69
	})

	vorelis:StampResting(v531.Instance, "BackgroundTransparency", 1)
	v528.OnChildState = function()
		if v170(v528) then
			vorelis:StampResting(v531.Instance, "BackgroundTransparency", 0.5)
			v531.Instance.Visible = true
			vorelis:Tween({
				BackgroundTransparency = 0.5
			}, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), v531.Instance)
		else
			vorelis:StampResting(v531.Instance, "BackgroundTransparency", 1)
			vorelis:Tween({
				BackgroundTransparency = 1
			}, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), v531.Instance)
			task.delay(0.28, function()
				if not v170(v528) then
					v531.Instance.Visible = false
				end
			end)
		end
	end

	local t25 = {}

	local function v533(p295)
		for _, v in t25, nil, nil do
			v.Instance:Destroy()
		end

		t25 = {}

		local t26 = {}

		for _, v in vorelis.SearchIndex, nil, nil do
			if string.find(string.lower(v.Name), p295, 1, true) or v.SectionName and string.find(string.lower(v.SectionName), p295, 1, true) then
				table.insert(t26, v)
			end
		end

		local n11 = 0

		for k, v in t26, nil, nil do
			local v542 = (v.Kind == "Slider" or v.Kind == "RangeSlider") and 48 or 37

			n11 += v542

			local v543 = v140({
				Parent = v527.Instance,
				Transparency = 1,
				Size = UDim2.new(1, 0, 0, v542),
				Z = 62
			})

			v543.Instance.LayoutOrder = k

			if k > 1 then
				v140({
					Parent = v543.Instance,
					Pos = UDim2.fromOffset(15, 0),
					Size = UDim2.new(1, -30, 0, 1),
					Color = "Line",
					Z = 63
				})
			end

			v142({
				Parent = v543.Instance,
				Text = v.Name,
				Pos = UDim2.fromOffset(15, 0),
				Size = UDim2.new(1, -150, 1, 0),
				Truncate = true,
				Z = 63
			})

			local v544
			local v545
			local v546

			if v.Kind == "Toggle" then
				v544 = v163(v543.Instance, UDim2.new(1, -32, 0, 10), 63)
				v544:SetVisual(v.Ref.Value, true)
			elseif v.Kind == "Slider" or v.Kind == "RangeSlider" then
				local v547 = v.Kind == "RangeSlider"
				local v548 = v140({
					Parent = v543.Instance,
					Pos = UDim2.new(1, -125, 0, 30),
					Size = UDim2.fromOffset(110, 7),
					Color = "Element",
					Round = true,
					Z = 63
				})
				local v549 = v140({
					Parent = v548.Instance,
					Size = UDim2.fromOffset(4, 7),
					Round = true,
					Z = 64
				})

				vorelis:RegisterGradient(vorelis:Create("UIGradient", {
					Parent = v549.Instance
				}).Instance)

				if v547 then
					v549.Instance.Position = UDim2.fromOffset(0, 0)
				end

				local _, v551, v552 = v362(v549.Instance, UDim2.new(0, 0, 0.5, 0), 63)
				local _, v554, v555 = v362(v549.Instance, UDim2.new(1, 0, 0.5, 0), 63)

				local function v556(p296)
					local v557 = math.max(v.Ref.MaxValue - v.Ref.MinValue, 0.0001)
					local tweenInfo = p296 and TweenInfo.new(0) or nil

					if v547 then
						local v559 = (v.Ref.Min - v.Ref.MinValue) / v557
						local v560 = (v.Ref.Max - v.Ref.MinValue) / v557

						vorelis:Tween({
							Position = UDim2.fromOffset(v559 * 110, 0),
							Size = UDim2.fromOffset(math.max((v560 - v559) * 110, 2), 7)
						}, tweenInfo, v549.Instance)
						v551.Instance.Text = tostring(v.Ref.Min)
						v554.Instance.Text = tostring(v.Ref.Max)
					else
						vorelis:Tween({
							Size = UDim2.fromOffset(math.max((v.Ref.Value - v.Ref.MinValue) / v557 * 110, 4), 7)
						}, tweenInfo, v549.Instance)
						v554.Instance.Text = tostring(v.Ref.Value)
					end
				end

				v556(true)

				local u561 = false
				local s4 = "Max"

				local function v563()
					if not v548.Instance.Parent then
						return
					end

					local v564 = v.Ref.MinValue + (v.Ref.MaxValue - v.Ref.MinValue) * math.clamp(((v3:GetMouseLocation() - Vector2.new(0, Y)).X - v548.Instance.AbsolutePosition.X) / v548.Instance.AbsoluteSize.X, 0, 1)

					if v547 then
						if s4 == "Min" then
							v.Ref:Set(v564, v.Ref.Max, false, "Min")
						else
							v.Ref:Set(v.Ref.Min, v564, false, "Max")
						end
					else
						v.Ref:Set(v564)
					end

					v556()
				end

				vorelis:Connect(vorelis:Create("TextButton", {
					Parent = v543.Instance,
					Name = "\0",
					Text = "",
					AutoButtonColor = false,
					BackgroundTransparency = 1,
					Position = UDim2.new(1, -130, 0, 24),
					Size = UDim2.fromOffset(120, 20),
					ZIndex = 70,
					BorderSizePixel = 0
				}).Instance.InputBegan, function(p297)
					if p297.UserInputType == Enum.UserInputType.MouseButton1 or p297.UserInputType == Enum.UserInputType.Touch then
						if v547 then
							local v565 = math.clamp(((v3:GetMouseLocation() - Vector2.new(0, Y)).X - v548.Instance.AbsolutePosition.X) / v548.Instance.AbsoluteSize.X, 0, 1)
							local v566 = math.max(v.Ref.MaxValue - v.Ref.MinValue, 0.0001)
							local v567 = (v.Ref.Max - v.Ref.MinValue) / v566

							s4 = math.abs(v565 - (v.Ref.Min - v.Ref.MinValue) / v566) < math.abs(v565 - v567) and "Min" or "Max"

							if s4 == "Min" then
								v552(true)
							else
								v555(true)
							end
						else
							s4 = "Max"
							v555(true)
						end

						u561 = true
						v563()
					end
				end)
				vorelis:Connect(v3.InputChanged, function(p298)
					if u561 and (p298.UserInputType == Enum.UserInputType.MouseMovement or p298.UserInputType == Enum.UserInputType.Touch) then
						v563()
					end
				end)
				vorelis:Connect(v3.InputEnded, function(p299)
					if (p299.UserInputType == Enum.UserInputType.MouseButton1 or p299.UserInputType == Enum.UserInputType.Touch) and u561 then
						u561 = false
						v552(false)
						v555(false)
					end
				end)
			elseif v.Kind == "Textbox" then
				local v568 = v148({
					Parent = v140({
						Parent = v543.Instance,
						Pos = UDim2.new(1, -130, 0, 6),
						Size = UDim2.fromOffset(115, 26),
						Color = "Element",
						Round = 5,
						Clips = true,
						Z = 66
					}).Instance,
					Text = tostring(v.Ref.Values[1] or ""),
					TextSize = 13,
					Pos = UDim2.fromOffset(6, 0),
					Size = UDim2.new(1, -12, 1, 0),
					Align = Enum.TextXAlignment.Center,
					Z = 67
				})

				vorelis:Connect(v568.Instance.FocusLost, function()
					v.Ref:Set(1, v568.Instance.Text)
				end)
			elseif v.Kind == "Button" then
				v545 = v140({
					Parent = v543.Instance,
					Pos = UDim2.new(1, -130, 0, 6),
					Size = UDim2.fromOffset(115, 26),
					Clips = true,
					Color = "Element",
					Round = 5,
					Z = 63
				})
				v142({
					Parent = v545.Instance,
					Text = "Press",
					TextSize = 13,
					Size = UDim2.new(1, 0, 1, 0),
					Align = Enum.TextXAlignment.Center,
					Z = 64
				})
			elseif v.Kind == "Dropdown" then
				v546 = v140({
					Parent = v543.Instance,
					Pos = UDim2.new(1, -145, 0, 6),
					Size = UDim2.fromOffset(130, 26),
					Color = "Element",
					Round = 5,
					Clips = true,
					Z = 63
				})

				local v569 = v142({
					Parent = v546.Instance,
					Text = "None",
					TextSize = 13,
					Pos = UDim2.fromOffset(8, 0),
					Size = UDim2.new(1, -28, 1, 0),
					Truncate = true,
					Z = 64
				})

				v145({
					Parent = v546.Instance,
					Icon = "115907894584787",
					Pos = UDim2.new(1, -19, 0, 9),
					Size = UDim2.fromOffset(11, 8),
					Color = "DimText",
					Z = 64
				})

				if v.Ref.Multi then
					v569.Instance.Text = #v.Ref.Value > 0 and table.concat(v.Ref.Value, ", ") or "None"
				else
					v569.Instance.Text = v.Ref.Value ~= nil and tostring(v.Ref.Value) or "None"
				end

				v.Ref.SearchMini = v569.Instance
			elseif v.Kind == "Colorpicker" then
				v219(v543.Instance, UDim2.new(1, -35, 0, 9), 63):SetColor(v.Ref.Value, v.Ref.Alpha)
			else
				v142({
					Parent = v543.Instance,
					Text = v.SectionName or "",
					TextSize = 12,
					Pos = UDim2.new(1, -125, 0, 0),
					Size = UDim2.new(0, 110, 1, 0),
					Align = Enum.TextXAlignment.Right,
					Color = "DimText",
					Truncate = true,
					Z = 63
				})
			end

			v147(v543.Instance, 65):Connect("MouseButton1Down", function()
				if v.Kind == "Toggle" then
					v.Ref:Set(not v.Ref.Value)
					v544:SetVisual(v.Ref.Value)
				elseif v.Kind == "Button" then
					ripple(v545.Instance)
					v.Ref:Press()
				else
					if v.Kind == "Slider" or v.Kind == "RangeSlider" or v.Kind == "Textbox" then
						return
					end

					if v.Kind == "Dropdown" then
						v.Ref.Popup.Host = v528
						v.Ref.Popup.AnchorOverride = v546.Instance
						v.Ref.Popup:SetOpen(not v.Ref.Popup.IsOpen)
					elseif v.Kind == "Colorpicker" then
						v.Ref.Popup.Host = v528
						v.Ref.Popup.AnchorOverride = v543.Instance
						v.Ref.Popup:SetOpen(not v.Ref.Popup.IsOpen)
					else
						v.SubSection.Tab:Select()
						v.SubSection.Tab:ShowSub(v.SubSection)
						v528:SetOpen(false)
						items.SearchInput.Instance.Text = ""
					end
				end
			end)
			table.insert(t25, v543)
		end

		if #t26 == 0 then
			n11 = 37

			local v570 = v142({
				Parent = v527.Instance,
				Text = "No results",
				Size = UDim2.new(1, 0, 0, 37),
				Align = Enum.TextXAlignment.Center,
				Color = "DimText",
				Z = 62
			})

			table.insert(t25, v570)
		end

		vorelis:Tween({
			Size = UDim2.fromOffset(380, math.clamp(n11, 37, 260) + 8)
		}, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v526.Instance)
	end

	vorelis:Connect(items.SearchInput.Instance:GetPropertyChangedSignal("Text"), function()
		local v571 = string.lower(items.SearchInput.Instance.Text)

		if v571 ~= "" then
			v533(v571)
			v528:SetOpen(true)

			return
		end

		v528:SetOpen(false)
	end)

	local v572 = v140({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(230, 153),
		Color = "Section",
		Round = 10,
		Z = 45
	})
	local v573 = v173(v572, 45, function(p300)
		return v181(function()
			return items.ConfigsButton.Instance
		end, p300)
	end, function()
		return items.ConfigsButton.Instance
	end)
	local t27 = {}
	local v575 = v140({
		Parent = v572.Instance,
		Pos = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(90, 30),
		Color = "Element",
		Round = 5,
		Z = 46
	})

	v145({
		Parent = v575.Instance,
		Icon = "88303705242749",
		Pos = UDim2.fromOffset(7, 9),
		Size = UDim2.fromOffset(16, 12),
		Color = "DimText",
		Z = 47
	})
	v142({
		Parent = v575.Instance,
		Text = "Presets",
		TextSize = 13,
		Pos = UDim2.fromOffset(28, 0),
		Size = UDim2.fromOffset(58, 30),
		Z = 47
	})

	local v576 = v147(v575.Instance, 48)
	local v577 = v140({
		Parent = v572.Instance,
		Clips = true,
		Pos = UDim2.fromOffset(190, 10),
		Size = UDim2.fromOffset(30, 30),
		Color = "Element",
		Round = 5,
		Z = 46
	})

	v145({
		Parent = v577.Instance,
		Icon = "10734924532",
		Anchor = Vector2.new(0.5, 0.5),
		Pos = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		Color = "Text",
		Z = 48
	})

	local v578 = v147(v577.Instance, 49)

	v140({
		Parent = v572.Instance,
		Pos = UDim2.fromOffset(10, 50),
		Size = UDim2.fromOffset(210, 1),
		Color = "Line",
		Z = 46
	})

	local v579 = v140({
		Parent = v572.Instance,
		Pos = UDim2.fromOffset(10, 60),
		Size = UDim2.fromOffset(175, 35),
		Color = "Element",
		Round = 6,
		Clips = true,
		Z = 46
	})

	v145({
		Parent = v579.Instance,
		Icon = "10734943674",
		Pos = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(14, 14),
		Color = "DimText",
		Z = 47
	})

	local v580 = v148({
		Parent = v579.Instance,
		Placeholder = "Search",
		Pos = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Z = 47
	})

	v145({
		Parent = v572.Instance,
		Icon = "10734965287",
		Pos = UDim2.fromOffset(193, 68),
		Size = UDim2.fromOffset(20, 20),
		Color = "DimText",
		Z = 46
	})

	local v581 = v150({
		Parent = v572.Instance,
		AutoCanvas = true,
		Pos = UDim2.fromOffset(0, 105),
		Size = UDim2.new(1, 0, 1, -113),
		Z = 46
	})

	vorelis:Create("UIListLayout", {
		Parent = v581.Instance,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8)
	})
	vorelis:Create("UIPadding", {
		Parent = v581.Instance,
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 6)
	})

	local function v583()
		local uDim2 = UDim2.fromOffset(230, 105 + math.clamp(#t27 * 38 + 8, 46, 202))

		if v573.IsOpen then
			vorelis:Tween({
				Size = uDim2
			}, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v572.Instance)
		else
			v572.Instance.Size = uDim2
		end
	end
	local function v585()
		for _, v in t27, nil, nil do
			local v588 = v.Name == vorelis.SelectedConfig and 0 or 1

			vorelis:StampResting(v.Stroke.Instance, "Transparency", v588)
			vorelis:Tween({
				Transparency = v588
			}, nil, v.Stroke.Instance)
		end
	end
	local function v589()
		local v590 = string.lower(v580.Instance.Text)

		for _, v in t27, nil, nil do
			v.Row.Instance.Visible = v590 == "" or string.find(string.lower(v.Name), v590, 1, true) ~= nil
		end
	end

	vorelis:Connect(v580.Instance:GetPropertyChangedSignal("Text"), v589)

	local u593
	local v594
	local v595 = v210({
		{
			Icon = "10734933222",
			Text = "Reset all values",
			Callback = function()
				if not u593 then
					return
				end

				if vorelis:ConfigExists(u593) then
					vorelis:ApplyConfig(u593)
					vorelis:Notification({
						Name = "Configs",
						Description = "All values reset to \"" .. u593 .. "\".",
						Icon = "rotate-ccw"
					})
				end
			end
		},
		{
			Icon = "10723344270",
			Text = "Download",
			Callback = function()
				if not u593 then
					return
				end

				vorelis:SaveConfig(u593)
				vorelis:Notification({
					Name = "Configs",
					Description = "Saved current values into \"" .. u593 .. "\".",
					Icon = "download"
				})
			end
		},
		{
			Icon = "10747362241",
			Text = "Delete config",
			Red = true,
			Callback = function()
				if not u593 then
					return
				end

				vorelis:DeleteConfig(u593)

				vorelis:Notification({
					Name = "Configs",
					Description = "Deleted \"" .. u593 .. "\".",
					Icon = "trash-2"
				})
				v594()
			end
		}
	}, 55)

	v595.Host = v573

	local v600 = v140({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(220, 98),
		Color = "Section",
		Round = 10,
		Z = 55
	})
	local v601 = v173(v600, 55, function(p302)
		local function v602()
			return v577.Instance
		end

		return v185(v602, p302)
	end, function()
		return v577.Instance
	end)

	v601.Host = v573

	local v603 = v140({
		Parent = v600.Instance,
		Pos = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(200, 32),
		Color = "Element",
		Round = 6,
		Clips = true,
		Z = 56
	})

	v145({
		Parent = v603.Instance,
		Icon = "circle-plus",
		Pos = UDim2.fromOffset(10, 9),
		Size = UDim2.fromOffset(14, 14),
		Color = "DimText",
		Z = 57
	})

	local v604 = v148({
		Parent = v603.Instance,
		Placeholder = "Create a new config...",
		Pos = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -38, 1, 0),
		Z = 57
	})

	v140({
		Parent = v600.Instance,
		Pos = UDim2.fromOffset(10, 50),
		Size = UDim2.fromOffset(200, 1),
		Color = "Line",
		Z = 56
	})

	local v605 = v140({
		Parent = v600.Instance,
		Pos = UDim2.fromOffset(10, 58),
		Size = UDim2.fromOffset(200, 30),
		Color = "Accent",
		Round = 6,
		Clips = true,
		Z = 56
	})
	local v606 = v142({
		Parent = v605.Instance,
		Text = "Create",
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Z = 57
	})

	v606:ChangeItemTheme({
		TextColor3 = function()
			return Color3.new(0, 0, 0)
		end
	})
	v606.Instance.TextColor3 = Color3.new(0, 0, 0)
	v147(v605.Instance, 58):Connect("MouseButton1Down", function()
		ripple(v605.Instance)

		local v607 = string.gsub(v604.Instance.Text, "[^%w _%-]", "")

		if v607 == "" then
			vorelis:Notification({
				Name = "Configs",
				Description = "Enter a config name first.",
				Icon = "alert-triangle"
			})

			return
		end

		if vorelis:ConfigExists(v607) then
			vorelis:Notification({
				Name = "Configs",
				Description = "\"" .. v607 .. "\" already exists.",
				Icon = "alert-triangle"
			})

			return
		end

		writefile(vorelis:ConfigPath(v607), vorelis:GetConfig())
		v604.Instance.Text = ""
		v594()
		vorelis:Notification({
			Name = "Configs",
			Description = "Created \"" .. v607 .. "\".",
			Icon = "plus"
		})
	end)
	v578:Connect("MouseButton1Down", function()
		v601:SetOpen(not v601.IsOpen)
	end)

	local function v609(p303)
		local v610 = v140({
			Parent = v581.Instance,
			Size = UDim2.fromOffset(210, 30),
			Color = "Element",
			Round = 5,
			Z = 47
		})
		local v611 = vorelis:Create("UIStroke", {
			Parent = v610.Instance,
			Color = vorelis.Theme.Accent,
			Thickness = 1,
			Transparency = 1
		}):AddToTheme({
			Color = "Accent"
		})

		vorelis:StampResting(v611.Instance, "Transparency", 1)
		v142({
			Parent = v610.Instance,
			Text = p303,
			Pos = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -44, 1, 0),
			Truncate = true,
			Z = 48
		})

		local v612 = v147(v610.Instance, 49)
		local v613 = vorelis:Create("TextButton", {
			Parent = v610.Instance,
			Name = "\0",
			FontFace = vorelis.Font,
			TextColor3 = vorelis.Theme.DimText,
			Text = "...",
			TextSize = 16,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -28, 0, -3),
			Size = UDim2.fromOffset(28, 30),
			ZIndex = 50,
			BorderSizePixel = 0
		}):AddToTheme({
			TextColor3 = "DimText"
		})

		v612:Connect("MouseButton1Down", function()
			if not vorelis:ConfigExists(p303) then
				return
			end

			vorelis.SelectedConfig = p303
			v585()
			vorelis:ApplyConfig(p303)
			vorelis:Notification({
				Name = "Configs",
				Description = "Loaded \"" .. p303 .. "\".",
				Icon = "check"
			})
		end)
		v613:Connect("MouseButton1Down", function()
			u593 = p303
			v595.Anchor = v613.Instance
			v595:SetOpen(true)
		end)
		table.insert(t27, {
			Name = p303,
			Row = v610,
			Stroke = v611
		})
	end

	v594 = function()
		for _, v in t27, nil, nil do
			v.Row.Instance:Destroy()
		end

		t27 = {}

		for _, name in vorelis:ListConfigs() do
			v609(name)
		end

		v585()
		v589()
		v583()
	end

	local v620 = v188(function()
		return v575.Instance
	end, 55, function(p304)
		local screenScale = vorelis:GetScreenScale()
		local Instance_ = v572.Instance

		return UDim2.fromOffset((Instance_.AbsolutePosition.X + Instance_.AbsoluteSize.X) / screenScale + 6 + (p304 or 0), (v575.Instance.AbsolutePosition.Y + Y) / screenScale)
	end)

	v620.Host = v573
	v620.FixedWidth = 140

	for _, v in vorelis.PresetList, nil, nil do
		local v625 = v620:AddRow(v)

		v625.Preset = v
		v625:Set(v == "Vorelis", true)
	end

	v620.OnPick = function(p305)
		vorelis:SetPreset(p305.Preset)

		for _, v in v620.Order, nil, nil do
			v:Set(v == p305)
		end
	end
	v576:Connect("MouseButton1Down", function()
		v620:SetOpen(not v620.IsOpen)
	end)
	items.ConfigsHit:Connect("MouseButton1Down", function()
		if not v573.IsOpen then
			v594()
		end

		v573:SetOpen(not v573.IsOpen)
	end)

	local v628 = v188(function()
		return items.Changer.Instance
	end, 40)

	v628.OnState = function(p306)
		vorelis:Tween({
			Rotation = p306 and 180 or 0
		}, nil, items.ChangerArrow.Instance)
	end
	v628.OnPick = function(p307)
		v628:SetOpen(false)

		if window.SelectedTab and p307.Sub then
			window.SelectedTab:ShowSub(p307.Sub)
		end
	end
	items.ChangerHit:Connect("MouseButton1Down", function()
		if not v628.IsOpen then
			if window.SelectedTab then
				v628:Clear()

				for _, v in window.SelectedTab.SubSections, nil, nil do
					local v631 = v628:AddRow(v.Name)

					v631.Sub = v
					v631:Set(v == window.CurrentSub, true)
				end
			end
		end

		v628:SetOpen(not v628.IsOpen)
	end)

	local v632 = v140({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(220, 232),
		Color = "Section",
		Round = 10,
		Z = 45
	})
	local v633 = v173(v632, 45, function(p308)
		return v181(function()
			return items.SettingsButton.Instance
		end, p308, true, 220)
	end, function()
		return items.SettingsButton.Instance
	end)
	local tween2 = vorelis:Create("ImageLabel", {
		Parent = v632.Instance,
		Name = "\0",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(35, 35),
		ZIndex = 46,
		BorderSizePixel = 0,
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=48&h=48"
	})

	v139(tween2)
	vorelis:Thread(function()
		pcall(function()
			v9:PreloadAsync({ tween2.Instance })
		end)
	end)
	v142({
		Parent = v632.Instance,
		Text = LocalPlayer.DisplayName,
		Pos = UDim2.fromOffset(58, 13),
		Size = UDim2.fromOffset(150, 16),
		Truncate = true,
		Z = 46
	})
	v142({
		Parent = v632.Instance,
		Text = "@" .. LocalPlayer.Name,
		TextSize = 12,
		Pos = UDim2.fromOffset(58, 31),
		Size = UDim2.fromOffset(150, 14),
		Color = "DimText",
		Truncate = true,
		Z = 46
	})
	v140({
		Parent = v632.Instance,
		Pos = UDim2.fromOffset(10, 58),
		Size = UDim2.fromOffset(200, 1),
		Color = "Line",
		Z = 46
	})

	local function v635(p309, p310, p311)
		local v636 = v140({
			Parent = v632.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(10, p309),
			Size = UDim2.fromOffset(200, 30),
			Z = 46
		})

		v145({
			Parent = v636.Instance,
			Icon = p310,
			Pos = UDim2.fromOffset(2, 8),
			Size = UDim2.fromOffset(14, 14),
			Color = "DimText",
			Z = 47
		})
		v142({
			Parent = v636.Instance,
			Text = p311,
			Pos = UDim2.fromOffset(26, 0),
			Size = UDim2.fromOffset(140, 30),
			Z = 47
		})

		return v636
	end

	local v637 = v635(66, "10734951038", "Menu Scale")
	local v638 = v145({
		Parent = v637.Instance,
		Icon = "115907894584787",
		Rotation = 270,
		Pos = UDim2.new(1, -20, 0, 11),
		Size = UDim2.fromOffset(13, 9),
		Color = "DimText",
		Z = 47
	})
	local v639 = v147(v637.Instance, 48)
	local v640 = v188(function()
		return v637.Instance
	end, 55, function(p312)
		local screenScale = vorelis:GetScreenScale()
		local Instance_ = v632.Instance

		return UDim2.fromOffset((Instance_.AbsolutePosition.X + Instance_.AbsoluteSize.X) / screenScale + 6 + (p312 or 0), (v637.Instance.AbsolutePosition.Y + Y) / screenScale)
	end)

	v640.Host = v633
	v640.FixedWidth = 130
	v640.OnState = function(p313)
		vorelis:Tween({
			Rotation = p313 and 90 or 270
		}, nil, v638.Instance)
	end

	local t28 = {
		["50%"] = 0.5,
		["70%"] = 0.7,
		["100%"] = 1,
		["125%"] = 1.25,
		["150%"] = 1.5
	}

	for _, v in {
		"50%",
		"70%",
		"100%",
		"125%",
		"150%"
	}, nil, nil do
		v640:AddRow(v):Set(v == "100%", true)
	end

	v640.OnPick = function(p314)
		for _, v in v640.Order, nil, nil do
			v:Set(v == p314, true)
		end

		vorelis:SetUIScale(t28[p314.Name] or 1)
	end
	v639:Connect("MouseButton1Down", function()
		v640:SetOpen(not v640.IsOpen)
	end)

	local v648 = v635(98, "10734898756", "Style")
	local v649 = v145({
		Parent = v648.Instance,
		Icon = "115907894584787",
		Rotation = 270,
		Pos = UDim2.new(1, -20, 0, 11),
		Size = UDim2.fromOffset(13, 9),
		Color = "DimText",
		Z = 47
	})
	local v650 = v147(v648.Instance, 48)
	local v651 = v188(function()
		return v648.Instance
	end, 55, function(p315)
		local screenScale = vorelis:GetScreenScale()
		local Instance_ = v632.Instance

		return UDim2.fromOffset((Instance_.AbsolutePosition.X + Instance_.AbsoluteSize.X) / screenScale + 6 + (p315 or 0), (v648.Instance.AbsolutePosition.Y + Y) / screenScale)
	end)

	v651.Host = v633
	v651.FixedWidth = 130
	v651.OnState = function(p316)
		local v654 = vorelis
		local Tween = vorelis.Tween

		Tween(v654, {
			Rotation = p316 and 90 or 270
		}, nil, v649.Instance)
	end

	for _, v in vorelis.PresetList, nil, nil do
		v651:AddRow(v):Set(v == "Vorelis", true)
	end

	v651.OnPick = function(p317)
		for _, v in v651.Order, nil, nil do
			v:Set(v == p317)
		end

		vorelis:SetPreset(p317.Name)
	end
	v650:Connect("MouseButton1Down", function()
		v651:SetOpen(not v651.IsOpen)
	end)

	local v660 = v635(130, "10723433811", "Hide Watermark")
	local v661 = v163(v660.Instance, UDim2.new(1, -22, 0, 6), 47)

	v661:SetVisual(vorelis.WatermarkHidden, true)
	v147(v660.Instance, 48):Connect("MouseButton1Down", function()
		vorelis.WatermarkHidden = not vorelis.WatermarkHidden
		v661:SetVisual(vorelis.WatermarkHidden)

		if vorelis.WatermarkBar then
			vorelis.WatermarkBar:FadeDescendants(not vorelis.WatermarkHidden)
		end
	end)

	local v662 = v635(162, "bell-off", "Hide Notifications")
	local v663 = v163(v662.Instance, UDim2.new(1, -22, 0, 6), 47)

	v663:SetVisual(vorelis.NotifsHidden, true)
	v147(v662.Instance, 48):Connect("MouseButton1Down", function()
		vorelis.NotifsHidden = not vorelis.NotifsHidden
		v663:SetVisual(vorelis.NotifsHidden)
	end)

	local v664 = v635(194, "keyboard", "Hide Keybind List")
	local v665 = v163(v664.Instance, UDim2.new(1, -22, 0, 6), 47)

	v665:SetVisual(vorelis.KeybindsHidden, true)
	v147(v664.Instance, 48):Connect("MouseButton1Down", function()
		vorelis.KeybindsHidden = not vorelis.KeybindsHidden
		v665:SetVisual(vorelis.KeybindsHidden)

		if vorelis.KeybindListObj then
			if vorelis.KeybindsHidden then
				vorelis.KeybindListObj.Frame:FadeDescendants(false)
			else
				vorelis.KeybindListObj:Reflow()

				if vorelis.KeybindListObj.Frame.Instance.Visible then
					vorelis.KeybindListObj.Frame:FadeDescendants(true)
				end
			end
		end
	end)
	items.SettingsHit:Connect("MouseButton1Down", function()
		v633:SetOpen(not v633.IsOpen)
	end)
	window.Watermark = function()
		local v666 = v140({
			Parent = vorelis.Holder.Instance,
			Anchor = Vector2.new(0.5, 0),
			Pos = UDim2.new(0.5, 0, 0, 12),
			Size = UDim2.fromOffset(0, v14 and 28 or 34),
			Color = "Background",
			Round = 8,
			Z = 25
		})

		v666.Instance.AutomaticSize = Enum.AutomaticSize.X
		vorelis:Create("UIStroke", {
			Parent = v666.Instance,
			Color = vorelis.Theme.Line,
			Thickness = 1
		}):AddToTheme({
			Color = "Line"
		})
		vorelis:Create("UIPadding", {
			Parent = v666.Instance,
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12)
		})
		vorelis:Create("UIListLayout", {
			Parent = v666.Instance,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10)
		})

		local n12 = 0

		local function v668()
			n12 += 1

			return n12
		end

		local v669 = v145({
			Parent = v666.Instance,
			Icon = window.Icon,
			Size = UDim2.fromOffset(16, 16),
			Z = 26
		})

		v669.Instance.LayoutOrder = v668()

		local v670 = v142({
			Parent = v666.Instance,
			Text = window.Name,
			Size = UDim2.new(0, 0, 1, 0),
			Z = 26
		})

		v670.Instance.FontFace = vorelis.TitleFont
		v670.Instance.AutomaticSize = Enum.AutomaticSize.X
		v670.Instance.LayoutOrder = v668()
		vorelis:Create("UIPadding", {
			Parent = v670.Instance,
			PaddingTop = UDim.new(0, 5)
		})

		local function v671()
			v140({
				Parent = v666.Instance,
				Size = UDim2.fromOffset(1, 14),
				Color = "Line",
				Z = 26
			}).Instance.LayoutOrder = v668()
		end
		local function v672(p318)
			local v673 = v142({
				Parent = v666.Instance,
				Text = p318,
				TextSize = 13,
				Size = UDim2.fromOffset(0, 16),
				Color = "DimText",
				Z = 26
			})

			v673.Instance.AutomaticSize = Enum.AutomaticSize.X
			v673.Instance.LayoutOrder = v668()

			return v673
		end

		v671()

		local v674 = v672("...")

		v671()

		local v675 = v672("0 fps")

		v671()

		local v676 = v672("0 ms")

		v671()

		local v677 = v672(os.date("%H:%M:%S"))

		vorelis:Thread(function()
			local ok3, result3 = pcall(function()
				return v8:GetProductInfo(game.PlaceId)
			end)
			local Instance_ = v674.Instance
			local Name = ok3 and result3.Name

			Instance_.Text = Name or "Unknown"
		end)

		local n13 = 0

		vorelis:Connect(v4.RenderStepped, function()
			n13 += 1
		end)
		vorelis:Thread(function()
			while task.wait(0.5) do
				v675.Instance.Text = tostring(n13 * 2) .. " fps"
				n13 = 0

				local n14 = 0

				pcall(function()
					n14 = math.floor(v10.Network.ServerStatsItem["Data Ping"]:GetValue())
				end)
				v676.Instance.Text = tostring(n14) .. " ms"
				v677.Instance.Text = os.date("%H:%M:%S")
			end
		end)
		v666.Instance.Visible = not vorelis.WatermarkHidden
		vorelis.WatermarkBar = v666
		vorelis:MakeDraggable(v666.Instance)

		return {
			Instance = v666.Instance,
			SetIcon = function(p319, p320)
				v20(v669.Instance, p320)
			end,
			SetName = function(p321, p322)
				v670.Instance.Text = p322
			end
		}
	end
	window.PlayIntro = function()
		if window.IntroPlayed then
			return
		end

		window.IntroPlayed = true
		items.MainFrame.Instance.Visible = true

		local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

		vorelis:Tween({
			BackgroundTransparency = 0
		}, tweenInfo, items.MainFrame.Instance)
		vorelis:Tween({
			BackgroundTransparency = 0
		}, tweenInfo, items.TabsHolder.Instance)
		vorelis:Tween({
			BackgroundTransparency = 0
		}, tweenInfo, items.HolderPatch.Instance)
		vorelis:StampResting(items.HubIcon.Instance, "ImageTransparency", 0)
		vorelis:StampResting(items.HubName.Instance, "TextTransparency", 0)
		items.HubIcon.Instance.Position = UDim2.fromOffset(-8, 12)
		vorelis:Tween({
			Position = UDim2.fromOffset(15, 12),
			ImageTransparency = 0
		}, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), items.HubIcon.Instance)
		task.delay(0.06, function()
			items.HubName.Instance.Position = UDim2.fromOffset(31, 15)
			vorelis:Tween({
				Position = UDim2.fromOffset(51, 15),
				TextTransparency = 0
			}, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), items.HubName.Instance)
		end)

		for k, v in window.SidebarOrder, nil, nil do
			task.delay(0.15 + k * 0.055, function()
				v.Object.Instance.Position = UDim2.fromOffset(v.X - 20, v.Y)
				vorelis:Tween({
					Position = UDim2.fromOffset(v.X, v.Y)
				}, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v.Object.Instance)
				v.Object:FadeDescendants(true)
			end)
		end

		task.delay(0.25, function()
			for _, v in {
				items.ConfigsButton,
				items.Changer,
				items.SettingsButton
			}, nil, nil do
				v:FadeDescendants(true)
			end

			if items.CloseButton then
				items.CloseButton:FadeDescendants(true)
			end
		end)
		task.delay(0.1, function()
			window:UpdateHeader(true)

			if window.CurrentSub then
				window.CurrentSub:Show()
			end
		end)
	end
	vorelis:Thread(function()
		task.wait(0.1)
		window:PlayIntro()
	end)
	window.Tab = function(p323, p324)
		local v689 = p324 or {}
		local selectedTab = {
			Name = v689.Name or "Tab",
			Window = window,
			SubSections = {},
			Current = nil,
			Selected = false
		}
		local v691 = 112 + window.TabCount * 36

		window.TabCount += 1

		local v692 = v140({
			Parent = items.TabsHolder.Instance,
			Visible = window.IntroPlayed,
			Transparency = 1,
			Pos = UDim2.fromOffset(0, v691),
			Size = UDim2.new(1, 0, 0, 31),
			Color = "Selected",
			Z = 3
		})

		v692.Instance.BackgroundTransparency = 1

		local v693 = v140({
			Parent = v692.Instance,
			Pos = UDim2.fromOffset(0, 7),
			Size = UDim2.fromOffset(3, 17),
			Color = "Accent",
			Transparency = 1,
			Round = true,
			Z = 4
		})
		local v694 = v145({
			Parent = v692.Instance,
			Icon = v689.Icon or "box",
			Pos = UDim2.fromOffset(12, 8),
			Size = UDim2.fromOffset(15, 15),
			Color = "DimText",
			Z = 4
		})
		local v695 = v142({
			Parent = v692.Instance,
			Text = selectedTab.Name,
			Pos = UDim2.fromOffset(42, 0),
			Size = UDim2.new(1, -55, 1, 0),
			Color = "DimText",
			Truncate = true,
			Z = 4
		})
		local v696 = v147(v692.Instance, 5)

		table.insert(window.SidebarOrder, {
			Object = v692,
			X = 0,
			Y = v691
		})

		local function setVisuals(p325, p326)
			selectedTab.Selected = p325

			local tweenInfo = p326 and TweenInfo.new(0) or nil
			local v699 = vorelis
			local StampResting = vorelis.StampResting
			local Instance_ = v692.Instance
			local s5 = "BackgroundTransparency"

			StampResting(v699, Instance_, s5, p325 and 0 or 1)
			vorelis:StampResting(v693.Instance, s5, p325 and 0 or 1)
			vorelis:Tween({
				BackgroundTransparency = p325 and 0 or 1
			}, tweenInfo, v692.Instance)
			vorelis:Tween({
				BackgroundTransparency = p325 and 0 or 1
			}, tweenInfo, v693.Instance)
			v694:ChangeItemTheme({
				ImageColor3 = p325 and "Text" or "DimText"
			})
			v695:ChangeItemTheme({
				TextColor3 = p325 and "Text" or "DimText"
			})
			vorelis:Tween({
				ImageColor3 = p325 and vorelis.Theme.Text or vorelis.Theme.DimText
			}, tweenInfo, v694.Instance)
			vorelis:Tween({
				TextColor3 = p325 and vorelis.Theme.Text or vorelis.Theme.DimText
			}, tweenInfo, v695.Instance)
			vorelis:Tween({
				Position = UDim2.fromOffset(p325 and 18 or 12, 8)
			}, tweenInfo, v694.Instance)
			vorelis:Tween({
				Position = UDim2.fromOffset(p325 and 48 or 42, 0)
			}, tweenInfo, v695.Instance)
		end

		selectedTab.SetVisuals = setVisuals
		selectedTab.ShowSub = function(p327, p328, p329)
			if not p328 then
				if window.IntroPlayed then
					window:UpdateHeader(true)
				end

				return
			end

			if not (window.CurrentSub ~= p328 or p329) then
				return
			end

			local CurrentSub = window.CurrentSub

			if CurrentSub ~= p328 then
				vorelis:CloseSidePanel(window)
			end

			selectedTab.Current = p328
			window.CurrentSub = p328

			if not window.IntroPlayed then
				window:UpdateHeader(false)

				return
			end

			if CurrentSub and CurrentSub ~= p328 then
				CurrentSub:Hide()
			end

			p328:Show()
			window:UpdateHeader(true)
		end
		selectedTab.Select = function()
			if window.SelectedTab == selectedTab then
				return
			end

			if window.SelectedTab then
				window.SelectedTab.SetVisuals(false)
			end

			window.SelectedTab = selectedTab
			setVisuals(true)
			selectedTab:ShowSub(selectedTab.Current or selectedTab.SubSections[1], true)
		end
		v696:Connect("MouseButton1Down", function()
			selectedTab:Select()
		end)
		selectedTab.SubSection = function(p330, p331)
			local v704 = p331 or {}
			local Name = v704.Name
			local t29 = {
				Name = Name or "Main",
				Tab = selectedTab,
				Window = window,
				Active = false,
				ShowToken = 0,
				OneColumn = v704.OneColumn
			}
			local v707 = v140({
				Parent = vorelis.UnusedHolder.Instance,
				Transparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				Z = 2
			})

			t29.Content = v707

			local v708 = math.floor(v505 / 2)
			local v709 = t29.OneColumn and v505 - 30 or v708 - 22
			local v710 = t29.OneColumn and 15 or 11
			local columns = {}

			local function v712(p332, p333)
				return {
					Scroll = v150({
						Parent = v707.Instance,
						Pos = UDim2.fromOffset(p332, 0),
						Size = UDim2.fromOffset(p333, v506),
						Z = 2
					}),
					Sections = {}
				}
			end

			if t29.OneColumn then
				columns[1] = v712(0, v505)
			else
				columns[1] = v712(0, v708)
				columns[2] = v712(v708, v708)
			end

			t29.Columns = columns

			local function v713(p334)
				local n15 = 6

				for _, v in p334.Sections, nil, nil do
					v.Label.Instance.Position = UDim2.fromOffset(v710 + 2, n15)
					v.Frame.Instance.Position = UDim2.fromOffset(v710, n15 + 25)
					n15 += 25 + v.NextY + 16
				end

				p334.Scroll.Instance.CanvasSize = UDim2.fromOffset(0, n15 + 10)
			end

			local s6 = "Show"

			local function v718()
				t29.ShowToken += 1

				local ShowToken = t29.ShowToken

				t29.Active = true
				v707:CancelFade()
				v707.Instance.Parent = items.ContentArea.Instance
				v707.Instance.Visible = true

				local n16 = 0

				for _, v in columns, nil, nil do
					for _, v12 in v.Sections, nil, nil do
						n16 += 1
						vorelis:StampResting(v12.Label.Instance, "TextTransparency", 0)
						vorelis:StampResting(v12.Frame.Instance, "BackgroundTransparency", 0)
						v12.Label.Instance.TextTransparency = 1
						v12.Frame.Instance.BackgroundTransparency = 1

						for _, v13 in v12.Dividers, nil, nil do
							vorelis:StampResting(v13.Instance, "BackgroundTransparency", 0)
							v13.Instance.BackgroundTransparency = 1
						end

						for _, v13 in v12.Rows, nil, nil do
							v13.Object:CancelFade()
							v13.Object.Instance.Visible = false
						end

						task.delay((n16 - 1) * 0.07, function()
							if t29.ShowToken ~= ShowToken or not t29.Active then
								return
							end

							vorelis:Tween({
								TextTransparency = 0
							}, nil, v12.Label.Instance)
							vorelis:Tween({
								BackgroundTransparency = 0
							}, nil, v12.Frame.Instance)

							for _, v13 in v12.Dividers, nil, nil do
								vorelis:Tween({
									BackgroundTransparency = 0
								}, nil, v13.Instance)
							end

							for k, v13 in v12.Rows, nil, nil do
								task.delay(k * 0.045, function()
									if t29.ShowToken ~= ShowToken or not t29.Active then
										v13.Object.Instance.Visible = true
										v13.Object.Instance.Position = UDim2.fromOffset(0, v13.Y)

										return
									end

									v13.Object.Instance.Visible = true
									v13.Object.Instance.Position = UDim2.fromOffset(-18, v13.Y)
									vorelis:Tween({
										Position = UDim2.fromOffset(0, v13.Y)
									}, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v13.Object.Instance)
									v13.Object:FadeDescendants(true)
								end)
							end
						end)
					end
				end
			end

			t29[s6] = v718
			t29.Hide = function()
				t29.Active = false
				t29.ShowToken += 1

				for _, v in columns, nil, nil do
					for _, v12 in v.Sections, nil, nil do
						for _, v13 in v12.Rows, nil, nil do
							v13.Object:CancelFade()
						end
					end
				end

				v707:FadeDescendants(false, function()
					if t29.Active then
						return
					end

					v707:ResetFade()

					for _, v in columns, nil, nil do
						for _, v12 in v.Sections, nil, nil do
							v12.Label.Instance.TextTransparency = 0
							v12.Frame.Instance.BackgroundTransparency = 0

							for _, v13 in v12.Dividers, nil, nil do
								v13.Instance.BackgroundTransparency = 0
							end

							for _, v13 in v12.Rows, nil, nil do
								v13.Object.Instance.Visible = true
								v13.Object.Instance.Position = UDim2.fromOffset(0, v13.Y)
							end
						end
					end

					v707.Instance.Parent = vorelis.UnusedHolder.Instance
				end)
			end
			t29.Section = function(p335, p336)
				local v747 = p336 or {}
				local v748 = not t29.OneColumn and v747.Side == "Right" and columns[2] or columns[1]
				local obj = setmetatable({
					SubSection = t29,
					NameText = v747.Name or "Section",
					HostPopup = nil
				}, vorelis)

				obj.Label = v142({
					Parent = v748.Scroll.Instance,
					Text = obj.NameText,
					TextSize = 15,
					Size = UDim2.fromOffset(v709 - 4, 19),
					Color = "DimText",
					Truncate = true,
					Z = 3
				})

				local v750 = v140({
					Parent = v748.Scroll.Instance,
					Pos = UDim2.fromOffset(v710, 25),
					Size = UDim2.fromOffset(v709, 0),
					Color = "Section",
					Round = 10,
					Z = 3
				})

				v283(obj, v750, v709, function()
					v750.Instance.Size = UDim2.fromOffset(v709, obj.NextY)
					v713(v748)
				end)
				table.insert(v748.Sections, obj)
				v713(v748)

				return obj
			end
			table.insert(selectedTab.SubSections, t29)

			if window.SelectedTab == selectedTab and (v704.Default or not window.CurrentSub) then
				selectedTab:ShowSub(t29, true)
			end

			return t29
		end
		table.insert(window.Tabs, selectedTab)

		if not window.SelectedTab then
			selectedTab:Select()
		end

		return selectedTab
	end
	window:UpdateHeader(false)

	return window
end
vorelis:StartThemeWatcher()
getgenv().Vorelis = vorelis

return getgenv().Vorelis