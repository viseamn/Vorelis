if getgenv().Vorelis and getgenv().Vorelis.Unload then
	getgenv().Vorelis:Unload()
end

local vorelis = {}
local Players = cloneref(game:GetService("Players"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local RunService = cloneref(game:GetService("RunService"))
local HttpService = cloneref(game:GetService("HttpService"))
local TweenService = cloneref(game:GetService("TweenService"))
local GuiService = cloneref(game:GetService("GuiService"))
local MarketplaceService = cloneref(game:GetService("MarketplaceService"))
local ContentProvider = cloneref(game:GetService("ContentProvider"))
local Stats = cloneref(game:GetService("Stats"))
local TextService = cloneref(game:GetService("TextService"))
local LocalPlayer = Players.LocalPlayer
local Y = GuiService:GetGuiInset().Y
local isTouchOnly = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
local lib

pcall(function()
	lib = loadstring(game:HttpGetAsync("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"))()
	lib.SetIconsType("lucide")
end)

local function toAssetId(value)
	if type(value) == "number" then
		return "rbxassetid://" .. value
	end

	if type(value) == "string" then
		if string.match(value, "^rbx%a+://") or string.match(value, "^https?://") then
			return value
		end

		if string.match(value, "^%d+$") then
			return "rbxassetid://" .. value
		end

		if lib then
			local ok, icon = pcall(function()
				return lib.GetIcon(value)
			end)

			if ok and icon and icon ~= "rbxassetid://0" then
				return icon
			end
		end
	end

	return "rbxassetid://0"
end
local function toVector2(value)
	if typeof(value) == "Vector2" then
		return value
	end

	if type(value) == "table" then
		return Vector2.new(value[1] or value.X or 0, value[2] or value.Y or 0)
	end

	return Vector2.new(0, 0)
end
local function setIcon(imageObject, iconName)
	if not iconName then
		return
	end

	local image, rectOffset, rectSize = toAssetId(iconName)

	imageObject.Image = image
	imageObject.ImageRectOffset = toVector2(rectOffset)
	imageObject.ImageRectSize = toVector2(rectSize)
end
local function getTextBounds(text, textSize, maxWidth, font)
	local ok, bounds = pcall(function()
		local params = Instance.new("GetTextBoundsParams")
		params.Text = text
		params.Font = font
		params.Size = textSize
		params.Width = maxWidth

		return TextService:GetTextBoundsAsync(params)
	end)

	if ok and bounds then
		return bounds
	end

	return Vector2.new(maxWidth, textSize * 1.2)
end

vorelis.__index = vorelis
vorelis.WindowWidth = 800
vorelis.WindowHeight = 500
vorelis.SidebarWidth = 210
vorelis.Directory = "Vorelis"

if isfolder and not isfolder(vorelis.Directory) then
	makefolder(vorelis.Directory)
end

local function loadModule(name)
	local baseUrl = getgenv().VorelisBaseUrl
	local source = baseUrl and game:HttpGet(baseUrl .. name .. ".lua") or readfile(vorelis.Directory .. "/" .. name .. ".lua")

	loadstring(source, "=" .. name)()(vorelis)
end

loadModule("ThemeManager")
loadModule("SaveManager")

vorelis.Flags = {}
vorelis.Toggles = {}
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
vorelis.UsernameHidden = false
vorelis.AssetsFolder = "Vorelis/Assets"

if isfolder and not isfolder(vorelis.AssetsFolder) then
	makefolder(vorelis.AssetsFolder)
end

vorelis.Animation = {
	Time = 0.25,
	Style = Enum.EasingStyle.Quart,
	Direction = Enum.EasingDirection.Out
}
vorelis.Create = function(self, className, properties)
	local wrapper = {
		Class = className,
		Instance = Instance.new(className)
	}

	for k, v in properties, nil, nil do
		if k == "FontFace" then
			wrapper.Instance.FontFace = vorelis.Font
		elseif k == "Name" then
			wrapper.Instance.Name = "\0"
		else
			wrapper.Instance[k] = v
		end
	end

	return setmetatable(wrapper, vorelis)
end
vorelis.Connect = function(self, signal, callback)
	local connection

	if type(signal) ~= "string" or not self.Instance then
		connection = signal:Connect(callback)
	elseif isTouchOnly and (signal == "MouseButton1Down" or signal == "MouseButton1Click") then
		if self.Instance:IsA("GuiButton") then
			local lastTapTime = 0

			local function onTap(inputObject)
				local now = os.clock()

				if now - lastTapTime < 0.25 then
					return
				end

				lastTapTime = now
				callback(inputObject)
			end

			table.insert(vorelis.TouchButtons, {
				Instance = self.Instance,
				Fire = onTap
			})
			connection = self.Instance.Activated:Connect(function(inputObject)
				onTap(inputObject)
			end)
		else
			connection = self.Instance[signal]:Connect(callback)
		end
	else
		connection = self.Instance[signal]:Connect(callback)
		table.insert(vorelis.Connections, connection)

		return connection
	end

	table.insert(vorelis.Connections, connection)

	return connection
end
vorelis.Thread = function(self, func)
	local thread = coroutine.create(func)

	coroutine.resume(thread)
	table.insert(vorelis.Threads, thread)

	return thread
end
vorelis.SafeCall = function(self, func, ...)
	if type(func) ~= "function" then
		return
	end

	local ok, result = pcall(func, ...)

	if not ok then
		warn(result)
	end

	return ok, result
end
vorelis.Round = function(self, value, increment)
	local step = increment or 1
	local rounded = math.floor(value / step + 0.5) * step

	return tonumber(string.format("%." .. math.max(0, math.ceil(-math.log(step, 10))) .. "f", rounded))
end
vorelis.Tween = function(self, goal, tweenInfo, target)
	local tween = TweenService:Create(target or self.Instance, tweenInfo or TweenInfo.new(vorelis.Animation.Time, vorelis.Animation.Style, vorelis.Animation.Direction), goal)

	tween:Play()

	return tween
end
vorelis.GetTweenProperty = function(self, target)
	local Instance_ = target or self.Instance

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
vorelis.CaptureResting = function(self, instance, property)
	local resting = vorelis.RestingValues[instance]

	if not resting then
		resting = {}
		vorelis.RestingValues[instance] = resting
	end

	if resting[property] == nil then
		resting[property] = instance[property]
	end

	return resting[property]
end
vorelis.ReleaseResting = function(self, instance, property)
	local resting = vorelis.RestingValues[instance]

	if resting then
		local value = resting[property]

		resting[property] = nil

		return value
	end

	return nil
end
vorelis.StampResting = function(self, instance, property, value)
	local resting = vorelis.RestingValues[instance]

	if not resting then
		resting = {}
		vorelis.RestingValues[instance] = resting
	end

	resting[property] = value
end
vorelis.Fade = function(self, property, visible, target)
	local Instance_ = target or self.Instance
	local restingValue = vorelis:CaptureResting(Instance_, property)

	if visible then
		Instance_[property] = 1

		return vorelis:Tween({
			[property] = restingValue
		}, nil, Instance_)
	end

	return vorelis:Tween({
		[property] = 1
	}, nil, Instance_)
end
vorelis.FadeDescendants = function(self, visible, onComplete)
	local Instance_ = self.Instance

	vorelis.FadeTokens[Instance_] = (vorelis.FadeTokens[Instance_] or 0) + 1

	local token = vorelis.FadeTokens[Instance_]

	if visible then
		Instance_.Visible = true
	end

	local descendants = Instance_:GetDescendants()

	table.insert(descendants, Instance_)

	for _, v in descendants, nil, nil do
		local tweenProperty = vorelis:GetTweenProperty(v)

		if tweenProperty then
			for _, propertyName in tweenProperty, nil, nil do
				vorelis:Fade(propertyName, visible, v)
			end
		end
	end

	task.delay(vorelis.Animation.Time + 0.03, function()
		if vorelis.FadeTokens[Instance_] == token then
			Instance_.Visible = visible

			for _, v in descendants, nil, nil do
				local tweenProperty = vorelis:GetTweenProperty(v)

				if tweenProperty then
					for _, propertyName in tweenProperty, nil, nil do
						local restingValue = vorelis:ReleaseResting(v, propertyName)

						if restingValue ~= nil then
							v[propertyName] = restingValue
						end
					end
				end
			end
		end

		if onComplete then
			onComplete()
		end
	end)
end
vorelis.CancelFade = function(self)
	local Instance_ = self.Instance

	vorelis.FadeTokens[Instance_] = (vorelis.FadeTokens[Instance_] or 0) + 1
end
vorelis.ResetFade = function(self)
	local Instance_ = self.Instance

	vorelis.FadeTokens[Instance_] = (vorelis.FadeTokens[Instance_] or 0) + 1

	local descendants = Instance_:GetDescendants()

	table.insert(descendants, Instance_)

	for _, v in descendants, nil, nil do
		local tweenProperty = vorelis:GetTweenProperty(v)

		if tweenProperty then
			for _, propertyName in tweenProperty, nil, nil do
				local restingValue = vorelis:ReleaseResting(v, propertyName)

				if restingValue ~= nil then
					v[propertyName] = restingValue
				end
			end
		end
	end
end
vorelis.OnHover = function(self, onEnter, onLeave)
	vorelis:Connect(self.Instance.MouseEnter, onEnter)
	vorelis:Connect(self.Instance.MouseLeave, onLeave)
end
vorelis.GetScreenScale = function()
	return vorelis.UIScale and vorelis.UIScale.Instance and vorelis.UIScale.Instance.Scale or 1
end

local function isMouseInside(guiObject)
	local mousePosition = UserInputService:GetMouseLocation() - Vector2.new(0, Y)

	return mousePosition.X >= guiObject.AbsolutePosition.X and mousePosition.X <= guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X and mousePosition.Y >= guiObject.AbsolutePosition.Y and mousePosition.Y <= guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
end

vorelis.IsMouseOverFrame = function(self)
	return isMouseInside(self.Instance)
end

local function isPopupUnderMouse()
	for _, v in vorelis.OpenFrames, nil, nil do
		if v.IsOpen and v.Frame and v.Frame.Instance and isMouseInside(v.Frame.Instance) then
			return true
		end
	end

	return false
end

vorelis.MakeDraggable = function(self, frame, handle)
	local dragHandle = handle or frame

	dragHandle.Active = true

	local dragging = false
	local Position
	local dragStartPosition
	local connection

	local function updateDrag(input)
		local screenScale = vorelis:GetScreenScale()
		local delta = (input.Position - Position) / screenScale
		local targetY = dragStartPosition.Y + delta.Y
		local parentSize = frame.Parent.AbsoluteSize / screenScale
		local frameSize = frame.AbsoluteSize / screenScale
		local AnchorPoint = frame.AnchorPoint
		local clampedX = math.clamp(dragStartPosition.X + delta.X, frameSize.X * AnchorPoint.X, parentSize.X - frameSize.X * (1 - AnchorPoint.X))
		local clampedY = math.clamp(targetY, frameSize.Y * AnchorPoint.Y, parentSize.Y - frameSize.Y * (1 - AnchorPoint.Y))

		vorelis:Tween({
			Position = UDim2.fromOffset(clampedX, clampedY)
		}, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), frame)
	end

	vorelis:Connect(dragHandle.InputBegan, function(input)
		local parentExtent

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if isPopupUnderMouse() then
				return
			end

			dragging = true
			Position = input.Position
			parentExtent = frame.Parent.AbsoluteSize / vorelis:GetScreenScale()
			dragStartPosition = Vector2.new(frame.Position.X.Scale * parentExtent.X + frame.Position.X.Offset, frame.Position.Y.Scale * parentExtent.Y + frame.Position.Y.Offset)

			if connection then
				return
			end

			connection = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					connection:Disconnect()
					connection = nil
				end
			end)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			if isPopupUnderMouse() then
				return
			end

			dragging = true
			Position = input.Position
			parentExtent = frame.Parent.AbsoluteSize / vorelis:GetScreenScale()
			dragStartPosition = Vector2.new(frame.Position.X.Scale * parentExtent.X + frame.Position.X.Offset, frame.Position.Y.Scale * parentExtent.Y + frame.Position.Y.Offset)

			if connection then
				return
			end

			connection = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					connection:Disconnect()
					connection = nil
				end
			end)
		end
	end)
	vorelis:Connect(UserInputService.InputChanged, function(input)
		if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and dragging then
			updateDrag(input)
		end
	end)
end
vorelis.Unload = function()
	vorelis.Silent = true

	for _, toggle in vorelis.Toggles or {} do
		if toggle.Value then
			pcall(toggle.Set, toggle, false, true)
		end
	end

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

local FontLoader = {
	New = function(self, fontName, fontWeight, fontStyle, fontFile)
		if not isfile(fontFile.Id) then
			writefile(fontFile.Id, game:HttpGet(fontFile.Url))
		end

		writefile(vorelis.AssetsFolder .. "/" .. fontName .. ".font", HttpService:JSONEncode({
			name = fontName,
			faces = { {
				name = fontName,
				weight = fontWeight,
				style = fontStyle,
				assetId = getcustomasset(fontFile.Id)
			} }
		}))

		return Font.new(getcustomasset(vorelis.AssetsFolder .. "/" .. fontName .. ".font"))
	end
}
local ok, result = pcall(function()
	return FontLoader:New("figtree-Semibold", 400, "Regular", {
		Id = "Figtree-Semibold",
		Url = "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/Figtree-SemiBold.ttf"
	})
end)
local titleOk, titleResult = pcall(function()
	return FontLoader:New("ActayWide-Bold", 700, "Regular", {
		Id = "ActayWide-Bold",
		Url = "https://github.com/Da7mu/font/raw/refs/heads/main/ActayWide-Bold.ttf"
	})
end)

if not ok then
	warn(result)
end

if not titleOk then
	warn(titleResult)
end

vorelis.Font = ok and result or Font.fromEnum(Enum.Font.ArimoBold)
vorelis.TitleFont = titleOk and titleResult or vorelis.Font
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
vorelis.PanelDim = vorelis.Dim.Instance:Clone()
vorelis.PanelDim.ZIndex = 44
vorelis.PanelDim.Parent = vorelis.UnusedHolder.Instance

local function showDim(dim, parent)
	vorelis:StampResting(dim, "BackgroundTransparency", 0.6)
	dim.Parent = parent
	dim.Visible = true
	vorelis:Tween({
		BackgroundTransparency = 0.6
	}, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), dim)
end

local function hideDim(dim)
	vorelis:StampResting(dim, "BackgroundTransparency", 1)
	vorelis:Tween({
		BackgroundTransparency = 1
	}, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), dim)
	task.delay(0.3, function()
		if vorelis.DimCount == 0 then
			dim.Visible = false
			dim.Parent = vorelis.UnusedHolder.Instance
		end
	end)
end

vorelis.SetDim = function(self, enabled)
	vorelis.DimCount = math.max(0, vorelis.DimCount + (enabled and 1 or -1))

	local window = vorelis.Windows[1]

	if not window then
		return
	end

	if vorelis.DimCount > 0 then
		showDim(vorelis.Dim.Instance, window.Items.MainFrame.Instance)

		if window.SidePanel then
			showDim(vorelis.PanelDim, window.SidePanel.Frame.Instance)
		end
	else
		hideDim(vorelis.Dim.Instance)
		hideDim(vorelis.PanelDim)
	end
end

local Position

vorelis:Connect(UserInputService.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		Position = input.Position
	end
end)
vorelis:Connect(UserInputService.InputEnded, function(input)
	if not isTouchOnly then
		return
	end

	if input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end

	if not Position then
		return
	end

	local delta = input.Position - Position

	if math.abs(delta.X) > 12 or math.abs(delta.Y) > 12 then
		return
	end

	local Position2 = input.Position

	local function isUnderTouch(guiObject)
		local AbsolutePosition = guiObject.AbsolutePosition
		local AbsoluteSize = guiObject.AbsoluteSize

		return Position2.X >= AbsolutePosition.X and Position2.X <= AbsolutePosition.X + AbsoluteSize.X and Position2.Y >= AbsolutePosition.Y and Position2.Y <= AbsolutePosition.Y + AbsoluteSize.Y
	end
	local function isShown(guiObject)
		if not guiObject:IsDescendantOf(vorelis.Holder.Instance) then
			return false
		end

		local Parent = guiObject

		while Parent and Parent ~= vorelis.Holder.Instance do
			if Parent:IsA("GuiObject") and not Parent.Visible then
				return false
			end

			Parent = Parent.Parent
		end

		return true
	end

	local highestZIndex = 0

	for k, v in vorelis.TouchShields, nil, nil do
		if k:IsDescendantOf(vorelis.Holder.Instance) and isUnderTouch(k) then
			highestZIndex = math.max(highestZIndex, v)
		end
	end

	local topShield

	for _, v in vorelis.TouchButtons, nil, nil do
		local Instance_ = v.Instance

		if Instance_ and isShown(Instance_) and isUnderTouch(Instance_) and highestZIndex <= Instance_.ZIndex then
			if topShield and not (topShield.Instance.ZIndex < Instance_.ZIndex) then
				if Instance_.ZIndex ~= topShield.Instance.ZIndex then
					continue
				end

				if not (Instance_.AbsoluteSize.X * Instance_.AbsoluteSize.Y < topShield.Instance.AbsoluteSize.X * topShield.Instance.AbsoluteSize.Y) then
					continue
				end
			end

			topShield = v
		end
	end

	if topShield then
		topShield.Fire(input)
	end
end)

local function getWindowWidth(window)
	return vorelis.WindowWidth + (window.SidePanelExpanded and vorelis.SidePanelWidth or 0)
end

local function getFittedScale()
	local scale = vorelis.UserScale
	local camera = workspace.CurrentCamera

	if not camera then
		return scale
	end

	local ViewportSize = camera.ViewportSize

	if isTouchOnly then
		scale *= math.clamp(math.min(ViewportSize.X * 0.7 / vorelis.WindowWidth, ViewportSize.Y * 0.7 / vorelis.WindowHeight), 0.3, 0.72)
	end

	for _, window in vorelis.Windows, nil, nil do
		scale = math.min(scale, ViewportSize.X * 0.98 / getWindowWidth(window), ViewportSize.Y * 0.95 / vorelis.WindowHeight)
	end

	return math.max(scale, 0.3)
end

local function getScreenCenter(frame)
	return frame.AbsolutePosition + frame.AbsoluteSize / 2 - frame.Parent.AbsolutePosition
end

local function getClampedPosition(frame, center, width, scale)
	local size = Vector2.new(width, vorelis.WindowHeight) * scale
	local parentSize = frame.Parent.AbsoluteSize
	local x = math.clamp(center.X, size.X / 2, math.max(size.X / 2, parentSize.X - size.X / 2))
	local y = math.clamp(center.Y, size.Y / 2, math.max(size.Y / 2, parentSize.Y - size.Y / 2))

	return UDim2.fromOffset(x / scale, y / scale)
end

local function updateScale(keepPosition)
	local scale = getFittedScale()
	local centers = {}

	if keepPosition then
		for _, window in vorelis.Windows, nil, nil do
			centers[window] = getScreenCenter(window.Items.MainFrame.Instance)
		end
	end

	vorelis.UIScale.Instance.Scale = scale

	for _, window in vorelis.Windows, nil, nil do
		if centers[window] then
			local frame = window.Items.MainFrame.Instance

			frame.Position = getClampedPosition(frame, centers[window], getWindowWidth(window), scale)
		elseif window.Center then
			window:Center()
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
vorelis.SetUIScale = function(self, scale)
	local closing = {}

	for popup in vorelis.OpenFrames, nil, nil do
		table.insert(closing, popup)
	end

	vorelis.UserScale = scale
	vorelis:CloseAllPopups()

	for _, popup in closing do
		if popup.Frame then
			popup.Frame.Instance.Visible = false
		end
	end

	updateScale(true)
end
updateScale()
vorelis:Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
	task.wait()
	updateScale()
end)

local function addCorner(wrapper, radius)
	vorelis:Create("UICorner", {
		Parent = wrapper.Instance,
		CornerRadius = radius and UDim.new(0, radius) or UDim.new(1, 0)
	})
end
local function createFrame(options)
	local frame = vorelis:Create("Frame", {
		Parent = options.Parent,
		Name = "\0",
		BackgroundTransparency = options.Transparency or 0,
		Position = options.Pos or UDim2.fromOffset(0, 0),
		Size = options.Size or UDim2.new(0, 0, 0, 0),
		AnchorPoint = options.Anchor or Vector2.new(0, 0),
		Visible = options.Visible ~= false,
		ClipsDescendants = options.Clips or false,
		ZIndex = options.Z or 1,
		BorderSizePixel = 0,
		BackgroundColor3 = options.Color and vorelis.Theme[options.Color] or options.RawColor or Color3.new(1, 1, 1)
	})

	if options.Color then
		frame:AddToTheme({
			BackgroundColor3 = options.Color
		})
	end

	if options.Round then
		addCorner(frame, options.Round ~= true and options.Round or nil)
	end

	return frame
end
local function createText(options)
	local library = vorelis
	local Create = vorelis.Create

	return Create(library, "TextLabel", {
		Parent = options.Parent,
		Name = "\0",
		FontFace = vorelis.Font,
		Text = options.Text or "",
		TextSize = options.TextSize or 14,
		BackgroundTransparency = 1,
		Position = options.Pos or UDim2.fromOffset(0, 0),
		Size = options.Size,
		TextXAlignment = options.Align or Enum.TextXAlignment.Left,
		TextYAlignment = options.YAlign or Enum.TextYAlignment.Center,
		TextWrapped = options.Wrapped or false,
		TextTruncate = options.Truncate and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None,
		TextTransparency = options.Transparency or 0,
		ZIndex = options.Z or 1,
		BorderSizePixel = 0,
		TextColor3 = vorelis.Theme[options.Color or "Text"]
	}):AddToTheme({
		TextColor3 = options.Color or "Text"
	})
end
local function createImage(options)
	local image = vorelis:Create("ImageLabel", {
		Parent = options.Parent,
		Name = "\0",
		BackgroundTransparency = 1,
		Position = options.Pos or UDim2.fromOffset(0, 0),
		Size = options.Size,
		AnchorPoint = options.Anchor or Vector2.new(0, 0),
		Rotation = options.Rotation or 0,
		ImageTransparency = options.Transparency or 0,
		ZIndex = options.Z or 1,
		BorderSizePixel = 0,
		ImageColor3 = options.Color and vorelis.Theme[options.Color] or Color3.new(1, 1, 1)
	})

	if options.Color then
		image:AddToTheme({
			ImageColor3 = options.Color
		})
	end

	setIcon(image.Instance, options.Icon)

	return image
end
local function createHitbox(parent, zIndex)
	return vorelis:Create("TextButton", {
		Parent = parent,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = zIndex,
		BorderSizePixel = 0
	})
end
local function createTextBox(options)
	local textBox = vorelis:Create("TextBox", {
		Parent = options.Parent,
		Name = "\0",
		FontFace = vorelis.Font,
		Text = options.Text or "",
		PlaceholderText = options.Placeholder or "",
		TextSize = options.TextSize or 14,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		Position = options.Pos,
		Size = options.Size,
		TextXAlignment = options.Align or Enum.TextXAlignment.Left,
		ZIndex = options.Z or 1,
		BorderSizePixel = 0,
		TextColor3 = vorelis.Theme.Text,
		PlaceholderColor3 = vorelis.Theme.DimText
	}):AddToTheme({
		TextColor3 = "Text",
		PlaceholderColor3 = "DimText"
	})

	if isTouchOnly then
		createHitbox(options.Parent, (options.Z or 1) + 2):Connect("MouseButton1Down", function()
			textBox.Instance:CaptureFocus()
		end)
	end

	return textBox
end
local function createScroll(options)
	local library = vorelis
	local Create = vorelis.Create
	local className = "ScrollingFrame"

	return Create(library, className, {
		Parent = options.Parent,
		Name = "\0",
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		Selectable = false,
		Active = true,
		AutomaticCanvasSize = options.AutoCanvas and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Position = options.Pos or UDim2.fromOffset(0, 0),
		Size = options.Size,
		ZIndex = options.Z or 1,
		BorderSizePixel = 0
	})
end
local function ripple(target)
	target.ClipsDescendants = true

	local screenScale = vorelis:GetScreenScale()
	local AbsolutePosition = target.AbsolutePosition
	local AbsoluteSize = target.AbsoluteSize
	local mousePosition = UserInputService:GetMouseLocation() - Vector2.new(0, Y)
	local localX = math.clamp((mousePosition.X - AbsolutePosition.X) / screenScale, 0, AbsoluteSize.X / screenScale)
	local localY = math.clamp((mousePosition.Y - AbsolutePosition.Y) / screenScale, 0, AbsoluteSize.Y / screenScale)
	local circle = vorelis:Create("Frame", {
		Parent = target,
		Name = "\0",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(localX, localY),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = vorelis.Theme.Ripple,
		BackgroundTransparency = 0.5,
		ZIndex = target.ZIndex + 1,
		BorderSizePixel = 0
	})

	addCorner(circle)

	local diameter = math.max(AbsoluteSize.X, AbsoluteSize.Y) / screenScale * 1.35

	vorelis:Tween({
		Size = UDim2.fromOffset(diameter, diameter),
		BackgroundTransparency = 1
	}, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), circle.Instance)
	task.delay(0.5, function()
		circle.Instance:Destroy()
	end)
end

vorelis.Ripple = ripple

local function createCheckbox(parent, position, zIndex)
	local box = createFrame({
		Parent = parent,
		Pos = position,
		Size = UDim2.fromOffset(17, 17),
		Color = "Element",
		Round = 3,
		Clips = true,
		Z = zIndex
	})
	local check = createImage({
		Parent = box.Instance,
		Icon = "10709790644",
		Pos = UDim2.fromOffset(2, 10),
		Size = UDim2.fromOffset(14, 14),
		Transparency = 1,
		Z = zIndex + 1
	})

	check.Instance.ImageColor3 = vorelis.Theme.CheckColor

	local checkbox

	checkbox = {
		Box = box,
		Check = check,
		State = nil,
		SetVisual = function(self, checked, instant)
			local isChecked = checked and true
			local state = isChecked or false

			if checkbox.State == state then
				return
			end

			checkbox.State = state

			local tweenInfo = instant and TweenInfo.new(0) or TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

			vorelis:StampResting(check.Instance, "ImageTransparency", state and 0 or 1)

			if state then
				box:ChangeItemTheme({
					BackgroundColor3 = "Accent"
				})
				vorelis:Tween({
					BackgroundColor3 = vorelis.Theme.Accent
				}, tweenInfo, box.Instance)

				if not instant then
					check.Instance.Position = UDim2.fromOffset(2, 10)
				end

				vorelis:Tween({
					ImageTransparency = 0,
					Position = UDim2.fromOffset(2, 2)
				}, tweenInfo, check.Instance)
			else
				box:ChangeItemTheme({
					BackgroundColor3 = "Element"
				})
				vorelis:Tween({
					BackgroundColor3 = vorelis.Theme.Element
				}, tweenInfo, box.Instance)
				vorelis:Tween({
					ImageTransparency = 1,
					Position = UDim2.fromOffset(2, 10)
				}, tweenInfo, check.Instance)
			end
		end
	}

	return checkbox
end
local function hasOpenChild(popup)
	for _, v in vorelis.OpenFrames, nil, nil do
		if v.Host == popup and v.IsOpen then
			return true
		end
	end

	return false
end
vorelis.PageScrolls = {}

local panelTween = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local function updateScrollLock()
	local locked = next(vorelis.OpenFrames) ~= nil

	for scroll in vorelis.PageScrolls do
		scroll.ScrollingEnabled = not locked
	end
end

local function createPopup(frame, zIndex, getPosition, getAnchor)
	local popup
	local generation = 0
	local openedAt = 0
	local wrapper = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Transparency = 1,
		Z = zIndex
	})
	local group = wrapper.Instance
	local groupScale = vorelis:Create("UIScale", {
		Parent = group
	}).Instance
	local popupTween = TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	local function fitGroup()
		local size = frame.Instance.Size

		group.Size = UDim2.fromOffset(size.X.Offset + 4, size.Y.Offset + 4)
	end

	local function groupPosition(offsetY)
		local position = getPosition(8)

		local x = position.X.Offset - 2

		if popup.Emerge and popup.Emerge() == 1 then
			group.AnchorPoint = Vector2.new(1, 0)
			x += group.Size.X.Offset
		else
			group.AnchorPoint = Vector2.new(0, 0)
		end

		return UDim2.new(position.X.Scale, x, position.Y.Scale, position.Y.Offset - 2 + offsetY)
	end

	vorelis:Connect(frame.Instance:GetPropertyChangedSignal("Size"), function()
		if frame.Instance.Parent == group then
			fitGroup()
		end
	end)
	vorelis:Create("TextButton", {
		Parent = frame.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = zIndex,
		BorderSizePixel = 0
	})

	popup = {
		IsOpen = false,
		Host = nil,
		Frame = frame,
		SetOpen = function(self, open)
			if popup.IsOpen == open then
				return
			end

			popup.IsOpen = open
			generation += 1

			local current = generation
			local duration = vorelis.Animation.Time

			if popup.OnState then
				popup.OnState(open)
			end

			if open then
				popup.Attached = popup.IsAttached and popup.IsAttached()

				local currentHeight = frame.Instance.Parent == vorelis.Holder.Instance and frame.Instance.Visible and frame.Instance.Size.Y.Offset or 0

				if popup.FullSize then
					frame.Instance.Size = popup.FullSize
					popup.FullSize = nil
				end

				if popup.OnOpen then
					popup.OnOpen()
				end

				local size = frame.Instance.Size

				popup.OpenSize = size
				openedAt = os.clock()
				frame.Instance.Visible = true

				if popup.Attached then
					frame.Instance.Parent = vorelis.Holder.Instance
					frame.Instance.Position = getPosition(-1)
					frame.Instance.Size = UDim2.new(size.X.Scale, size.X.Offset, 0, currentHeight)
					vorelis:Tween({
						Size = size
					}, popupTween, frame.Instance)
				else
					local reopening = group.Parent == vorelis.Holder.Instance
					local emerge = popup.Emerge and popup.Emerge()

					frame.Instance.Parent = group

					frame.Instance.Position = UDim2.fromOffset(2, 2)

					fitGroup()

					if not reopening then
						group.Position = groupPosition(emerge and 0 or -6)
						groupScale.Scale = emerge and 0.9 or 1
					end

					group.Parent = vorelis.Holder.Instance
					vorelis:Tween({
						Position = groupPosition(0)
					}, popupTween, group)
					vorelis:Tween({
						Scale = 1
					}, panelTween, groupScale)
					wrapper:FadeDescendants(true)
				end

				vorelis.TouchShields[frame.Instance] = zIndex
				popup.DidDim = not popup.NoDim and not popup.Attached

				if popup.DidDim then
					vorelis:SetDim(true)
				end

				for _, v in vorelis.OpenFrames, nil, nil do
					if v ~= popup and v ~= popup.Host and v.Host ~= popup then
						v:SetOpen(false)
					end
				end

				vorelis.OpenFrames[popup] = popup
				updateScrollLock()

				if popup.Host and popup.Host.OnChildState then
					popup.Host.OnChildState()
				end
			else
				for _, v in vorelis.OpenFrames, nil, nil do
					if v.Host == popup then
						v:SetOpen(false)
					end
				end

				vorelis.OpenFrames[popup] = nil
				updateScrollLock()

				if popup.Host and popup.Host.OnChildState then
					popup.Host.OnChildState()
				end

				if popup.DidDim then
					vorelis:SetDim(false)
				end

				if not popup.Attached then
					popup.FullSize = nil

					local emerge = popup.Emerge and popup.Emerge()

					if emerge then
						vorelis:Tween({
							Scale = 0.9
						}, panelTween, groupScale)
					else
						vorelis:Tween({
							Position = UDim2.new(group.Position.X.Scale, group.Position.X.Offset, group.Position.Y.Scale, group.Position.Y.Offset - 4)
						}, popupTween, group)
					end
					wrapper:FadeDescendants(false, function()
						if generation ~= current then
							return
						end

						frame.Instance.Visible = false
						vorelis.TouchShields[frame.Instance] = nil
						frame.Instance.Parent = vorelis.UnusedHolder.Instance
						group.Parent = vorelis.UnusedHolder.Instance

						if popup.OnClosed then
							popup.OnClosed()
						end
					end)

					return
				end

				local size = frame.Instance.Size

				popup.FullSize = os.clock() - openedAt < duration and popup.OpenSize or size

				local closing = vorelis:Tween({
					Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 0)
				}, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), frame.Instance)

				local watcher

				watcher = frame.Instance:GetPropertyChangedSignal("Size"):Connect(function()
					if generation ~= current then
						watcher:Disconnect()
					elseif frame.Instance.Size.Y.Offset < 8 then
						frame.Instance.Visible = false
						watcher:Disconnect()
					end
				end)

				closing.Completed:Once(function()
					if generation ~= current then
						return
					end

					frame.Instance.Visible = false
					vorelis.TouchShields[frame.Instance] = nil
					frame.Instance.Parent = vorelis.UnusedHolder.Instance

					if popup.OnClosed then
						popup.OnClosed()
					end
				end)
			end
		end
	}
	vorelis:Connect(UserInputService.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local anchor = getAnchor and getAnchor()

			if popup.IsOpen and not frame:IsMouseOverFrame() and not (not not anchor and isMouseInside(anchor) or hasOpenChild(popup)) then
				popup:SetOpen(false)
			end
		end
	end)

	return popup
end
local function getPositionBelow(getAnchor, offsetY, alignRight, width)
	local anchor = getAnchor()
	local screenScale = vorelis:GetScreenScale()
	local x = anchor.AbsolutePosition.X / screenScale

	if alignRight then
		x = (anchor.AbsolutePosition.X + anchor.AbsoluteSize.X) / screenScale - width
	end

	return UDim2.fromOffset(x, (anchor.AbsolutePosition.Y + anchor.AbsoluteSize.Y + Y) / screenScale + (offsetY or 0))
end
local function getPositionRight(getAnchor, offsetX, width, height)
	local anchor = getAnchor()
	local screenScale = vorelis:GetScreenScale()
	local x = (anchor.AbsolutePosition.X + anchor.AbsoluteSize.X) / screenScale + 6 + (offsetX or 0)

	if width and x + width > vorelis.Holder.Instance.AbsoluteSize.X / screenScale then
		x = anchor.AbsolutePosition.X / screenScale - 6 - (offsetX or 0) - width
	end

	local y = (anchor.AbsolutePosition.Y + Y) / screenScale

	if height then
		y = math.max(8, math.min(y, vorelis.Holder.Instance.AbsoluteSize.Y / screenScale - height - 8))
	end

	return UDim2.fromOffset(x, y)
end
local function createOptionList(getAnchor, zIndex, getOutsideAnchor)
	local layer = zIndex or 40
	local list = {
		Frame = createFrame({
			Parent = vorelis.UnusedHolder.Instance,
			Visible = false,
			Clips = true,
			Size = UDim2.fromOffset(140, 0),
			Color = "Section",
			Round = 6,
			Z = layer
		})
	}

	list.SearchContainer = createFrame({
		Parent = list.Frame.Instance,
		Visible = false,
		Size = UDim2.new(1, 0, 0, 32),
		Color = "Section",
		Z = layer + 5
	})
	createImage({
		Parent = list.SearchContainer.Instance,
		Icon = "10734943674",
		Pos = UDim2.fromOffset(10, 9),
		Size = UDim2.fromOffset(14, 14),
		Color = "DimText",
		Z = layer + 6
	})
	list.Search = createTextBox({
		Parent = list.SearchContainer.Instance,
		Placeholder = "Search...",
		Pos = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Z = layer + 6
	})
	createFrame({
		Parent = list.SearchContainer.Instance,
		Pos = UDim2.new(0, 6, 1, -1),
		Size = UDim2.new(1, -12, 0, 1),
		Color = "Line",
		Z = layer + 6
	})
	list.Scroll = createScroll({
		Parent = list.Frame.Instance,
		AutoCanvas = true,
		Size = UDim2.new(1, 0, 1, 0),
		Z = layer + 4
	})
	local emptyLabel = createText({
		Parent = list.Frame.Instance,
		Text = "No options",
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Color = "DimText",
		Z = layer + 4
	})
	local topJoin = createFrame({
		Parent = list.Frame.Instance,
		Visible = false,
		Size = UDim2.new(1, 0, 0, 6),
		Color = "Element",
		Z = layer
	})
	local divider = createFrame({
		Parent = list.Frame.Instance,
		Visible = false,
		Pos = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 0, 1),
		Color = "Line",
		Z = layer + 7
	})

	vorelis:Create("UIListLayout", {
		Parent = list.Scroll.Instance,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 0)
	})
	vorelis:Create("UIPadding", {
		Parent = list.Scroll.Instance,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6)
	})

	local popup

	local function getPosition()
		return popup and popup.AnchorOverride or getAnchor()
	end

	popup = createPopup(list.Frame, layer, getOutsideAnchor or function(offsetY)
		return getPositionBelow(getPosition, offsetY)
	end, getPosition)
	popup.Items = list
	popup.Order = {}
	popup.OnPick = function()
	end

	local function joinRows(instant)
		local above = false
		local tweenInfo = instant and TweenInfo.new(0) or nil

		for _, v in popup.Order, nil, nil do
			if v.Row.Instance.Visible then
				local transparency = (above and v.Selected) and 0 or 1

				vorelis:StampResting(v.Join.Instance, "BackgroundTransparency", transparency)
				vorelis:Tween({
					BackgroundTransparency = transparency
				}, tweenInfo, v.Join.Instance)
				above = v.Selected
			end
		end
	end

	local function filterRows(query)
		local lowered = string.lower(query)

		for _, v in popup.Order, nil, nil do
			v.Row.Instance.Visible = lowered == "" or string.find(string.lower(v.Name), lowered, 1, true) ~= nil
		end

		joinRows(true)
	end

	vorelis:Connect(list.Search.Instance:GetPropertyChangedSignal("Text"), function()
		filterRows(list.Search.Instance.Text)
	end)
	popup.AddRow = function(self, label)
		local row = createFrame({
			Parent = list.Scroll.Instance,
			Transparency = 1,
			Size = UDim2.new(1, -8, 0, 30),
			Color = "ElementAlt",
			Round = 4,
			Z = layer + 1
		})

		row.Instance.BackgroundTransparency = 1

		local join = createFrame({
			Parent = row.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(0, -6),
			Size = UDim2.new(1, 0, 0, 12),
			Color = "ElementAlt",
			Z = layer + 1
		})

		join.Instance.BackgroundTransparency = 1

		local checkIcon = createImage({
			Parent = row.Instance,
			Icon = "10709790644",
			Pos = UDim2.fromOffset(9, 8),
			Size = UDim2.fromOffset(14, 14),
			Color = "Accent",
			Transparency = 1,
			Z = layer + 2
		})
		local rowLabel = createText({
			Parent = row.Instance,
			Text = label,
			Pos = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -42, 1, 0),
			Color = "DimText",
			Truncate = true,
			Z = layer + 2
		})
		local rowHitbox = createHitbox(row.Instance, layer + 3)
		local option

		option = {
			Name = label,
			Selected = false,
			Row = row,
			Join = join,
			Set = function(self, selected, instant)
				option.Selected = selected

				local tweenInfo = instant and TweenInfo.new(0) or nil

				vorelis:StampResting(row.Instance, "BackgroundTransparency", selected and 0 or 1)
				vorelis:StampResting(checkIcon.Instance, "ImageTransparency", selected and 0 or 1)
				rowLabel:ChangeItemTheme({
					TextColor3 = selected and "Text" or "DimText"
				})
				vorelis:Tween({
					BackgroundTransparency = selected and 0 or 1
				}, tweenInfo, row.Instance)
				vorelis:Tween({
					ImageTransparency = selected and 0 or 1
				}, tweenInfo, checkIcon.Instance)
				vorelis:Tween({
					TextColor3 = selected and vorelis.Theme.Text or vorelis.Theme.DimText,
					Position = selected and UDim2.fromOffset(30, 0) or UDim2.fromOffset(12, 0)
				}, tweenInfo, rowLabel.Instance)

				if table.find(popup.Order, option) then
					joinRows(instant)
				end
			end
		}
		rowHitbox:OnHover(function()
			if option.Selected then
				return
			end

			vorelis:Tween({
				TextColor3 = vorelis.Theme.Text
			}, nil, rowLabel.Instance)
		end, function()
			if option.Selected then
				return
			end

			vorelis:Tween({
				TextColor3 = vorelis.Theme.DimText
			}, nil, rowLabel.Instance)
		end)
		rowHitbox:Connect("MouseButton1Down", function()
			popup.OnPick(option)
		end)
		table.insert(popup.Order, option)
		joinRows(true)

		return option
	end
	popup.Clear = function()
		for _, v in popup.Order, nil, nil do
			v.Row.Instance:Destroy()
		end

		popup.Order = {}
	end
	popup.OnOpen = function()
		local anchor = getPosition()
		local screenScale = vorelis:GetScreenScale()
		local hasSearch = #popup.Order > 10

		list.Search.Instance.Text = ""
		filterRows("")

		local FixedWidth = popup.FixedWidth or anchor.AbsoluteSize.X / screenScale
		local height = #popup.Order == 0 and 34 or math.min(#popup.Order * 30, 150) + 12
		local color = popup.Attached and "Element" or "Section"

		emptyLabel.Instance.Visible = #popup.Order == 0
		topJoin.Instance.Visible = popup.Attached
		divider.Instance.Visible = popup.Attached

		for _, wrapper in { list.Frame, list.SearchContainer } do
			wrapper.Instance.BackgroundColor3 = vorelis.Theme[color]
			wrapper:ChangeItemTheme({
				BackgroundColor3 = color
			})
		end

		if popup.OnJoin then
			popup.OnJoin()
		end

		if hasSearch then
			list.SearchContainer.Instance.Visible = true
			list.Scroll.Instance.Position = UDim2.fromOffset(0, 32)
			list.Scroll.Instance.Size = UDim2.new(1, 0, 1, -32)
			list.Frame.Instance.Size = UDim2.fromOffset(FixedWidth, height + 32)
		else
			list.SearchContainer.Instance.Visible = false
			list.Scroll.Instance.Position = UDim2.fromOffset(0, 0)
			list.Scroll.Instance.Size = UDim2.new(1, 0, 1, 0)
			list.Frame.Instance.Size = UDim2.fromOffset(FixedWidth, height)
		end
	end

	return popup
end
local function createContextMenu(entries, zIndex)
	local layer = zIndex or 55
	local menuFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(170, #entries * 32),
		Color = "Section",
		Round = 6,
		Z = layer
	})
	local menu

	for k, v in entries, nil, nil do
		local entryRow = createFrame({
			Parent = menuFrame.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(0, (k - 1) * 32),
			Size = UDim2.new(1, 0, 0, 32),
			Z = layer + 1
		})

		if k > 1 then
			createFrame({
				Parent = menuFrame.Instance,
				Pos = UDim2.fromOffset(10, (k - 1) * 32),
				Size = UDim2.new(1, -20, 0, 1),
				Color = "Line",
				Z = layer + 2
			})
		end

		local entryIcon = createImage({
			Parent = entryRow.Instance,
			Icon = v.Icon,
			Pos = UDim2.fromOffset(12, 9),
			Size = UDim2.fromOffset(14, 14),
			Color = not v.Red and "Text" or nil,
			Z = layer + 2
		})
		local entryLabel = createText({
			Parent = entryRow.Instance,
			Text = v.Text,
			Pos = UDim2.fromOffset(34, 0),
			Size = UDim2.new(1, -40, 1, 0),
			Color = not v.Red and "Text" or nil,
			Z = layer + 2
		})

		if v.Red then
			entryIcon.Instance.ImageColor3 = Color3.fromRGB(255, 80, 80)
			entryLabel.Instance.TextColor3 = Color3.fromRGB(255, 80, 80)
		end

		createHitbox(entryRow.Instance, layer + 3):Connect("MouseButton1Down", function()
			menu:SetOpen(false)
			vorelis:SafeCall(v.Callback)
		end)
	end

	menu = createPopup(menuFrame, layer, function(offsetY)
		return getPositionRight(function()
			return menu.Anchor
		end, offsetY, 170, menuFrame.Instance.Size.Y.Offset)
	end, function()
		return menu.Anchor
	end)

	return menu
end
local function createSwatch(parent, position, zIndex)
	local checker = createFrame({
		Parent = parent,
		Visible = false,
		Pos = position + UDim2.fromOffset(3, 2),
		Size = UDim2.fromOffset(17, 17),
		RawColor = Color3.fromRGB(90, 90, 90),
		Round = 3,
		Z = zIndex - 1
	})

	for column = 0, 2 do
		for line = 0, 2 do
			if (column + line) % 2 == 0 then
				createFrame({
					Parent = checker.Instance,
					Pos = UDim2.fromOffset(1 + column * 5, 1 + line * 5),
					Size = UDim2.fromOffset(5, 5),
					RawColor = Color3.fromRGB(170, 170, 170),
					Round = 2,
					Z = zIndex
				})
			end
		end
	end

	local box = createFrame({
		Parent = parent,
		Pos = position + UDim2.fromOffset(3, 2),
		Size = UDim2.fromOffset(17, 17),
		Round = 3,
		Z = zIndex + 1
	})

	return {
		Halo = box,
		Core = box,
		SetColor = function(self, color, transparency)
			local boxTransparency = transparency or 0

			checker.Instance.Visible = boxTransparency > 0
			vorelis:StampResting(box.Instance, "BackgroundTransparency", boxTransparency)
			vorelis:Tween({
				BackgroundColor3 = color,
				BackgroundTransparency = boxTransparency
			}, nil, box.Instance)
		end
	}
end
local function createColorPicker(getAnchor, zIndex)
	local layer = zIndex or 50
	local hue = 0
	local saturation = 0
	local brightness = 1
	local format = "Hex"
	local height = 218
	local parts = {
		Frame = createFrame({
			Parent = vorelis.UnusedHolder.Instance,
			Visible = false,
			Size = UDim2.fromOffset(220, height),
			Color = "Section",
			Round = 6,
			Z = layer
		})
	}

	vorelis:Create("UIStroke", {
		Parent = parts.Frame.Instance,
		Color = vorelis.Theme.Line,
		Thickness = 1
	}):AddToTheme({
		Color = "Line"
	})

	local function createMarker(parent, size, markerZ)
		local marker = createFrame({
			Parent = parent,
			Anchor = Vector2.new(0.5, 0.5),
			Size = size,
			RawColor = Color3.new(1, 1, 1),
			Round = 2,
			Z = markerZ
		})

		vorelis:Create("UIStroke", {
			Parent = marker.Instance,
			Color = Color3.new(0, 0, 0),
			Thickness = 1,
			Transparency = 0.4
		})

		return marker
	end

	parts.SVBox = createFrame({
		Parent = parts.Frame.Instance,
		Pos = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(176, 150),
		Round = 4,
		Z = layer + 1
	})
	parts.SVBox.Instance.BackgroundColor3 = Color3.fromHSV(0, 1, 1)
	vorelis:Create("UIGradient", {
		Parent = createFrame({
			Parent = parts.SVBox.Instance,
			Size = UDim2.new(1, 0, 1, 0),
			RawColor = Color3.new(1, 1, 1),
			Round = 4,
			Z = layer + 2
		}).Instance,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
	})
	vorelis:Create("UIGradient", {
		Parent = createFrame({
			Parent = parts.SVBox.Instance,
			Pos = UDim2.fromOffset(-1, -1),
			Size = UDim2.new(1, 2, 1, 2),
			RawColor = Color3.new(0, 0, 0),
			Round = 4,
			Z = layer + 3
		}).Instance,
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0)
		})
	})
	parts.SVCursor = createMarker(parts.SVBox.Instance, UDim2.fromOffset(8, 8), layer + 4)
	vorelis:Create("UICorner", {
		Parent = parts.SVCursor.Instance,
		CornerRadius = UDim.new(1, 0)
	})
	parts.HueBar = createFrame({
		Parent = parts.Frame.Instance,
		Pos = UDim2.fromOffset(198, 12),
		Size = UDim2.fromOffset(10, 150),
		RawColor = Color3.new(1, 1, 1),
		Round = 3,
		Z = layer + 1
	})
	vorelis:Create("UIGradient", {
		Parent = parts.HueBar.Instance,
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
	parts.HueCursor = createMarker(parts.HueBar.Instance, UDim2.new(1, 0, 0, 4), layer + 2)
	parts.AlphaBar = createFrame({
		Parent = parts.Frame.Instance,
		Pos = UDim2.fromOffset(12, 172),
		Size = UDim2.fromOffset(196, 12),
		RawColor = Color3.fromRGB(90, 90, 90),
		Round = 3,
		Clips = true,
		Z = layer + 1
	})

	for column = 1, 26 do
		createFrame({
			Parent = parts.AlphaBar.Instance,
			Pos = UDim2.fromOffset(column * 7, column % 2 * 6),
			Size = UDim2.fromOffset(7, 6),
			RawColor = Color3.fromRGB(150, 150, 150),
			Z = layer + 2
		})
	end

	local alphaFill = createFrame({
		Parent = parts.AlphaBar.Instance,
		Size = UDim2.new(1, 0, 1, 0),
		Round = 3,
		Z = layer + 3
	})

	vorelis:Create("UIGradient", {
		Parent = alphaFill.Instance,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0)
		})
	})
	parts.AlphaCursor = createMarker(parts.AlphaBar.Instance, UDim2.new(0, 4, 1, 0), layer + 4)
	parts.HexInput = createTextBox({
		Parent = parts.Frame.Instance,
		Text = "#FFFFFFFF",
		Pos = UDim2.fromOffset(12, 191),
		Size = UDim2.fromOffset(140, 20),
		Z = layer + 2
	})

	local formatLabel = createText({
		Parent = parts.Frame.Instance,
		Text = format,
		TextSize = 13,
		Pos = UDim2.fromOffset(158, 191),
		Size = UDim2.fromOffset(50, 20),
		Align = Enum.TextXAlignment.Right,
		Color = "DimText",
		Z = layer + 1
	})
	local picker

	local function getAnchorFrame()
		return picker and picker.AnchorOverride or getAnchor()
	end

	picker = createPopup(parts.Frame, layer, function(offsetX)
		local position = getPositionRight(getAnchorFrame, offsetX, 220)
		local lowest = workspace.CurrentCamera.ViewportSize.Y / vorelis:GetScreenScale() - height - 8

		return UDim2.fromOffset(position.X.Offset, math.clamp(position.Y.Offset, 8, math.max(8, lowest)))
	end, getAnchorFrame)
	picker.Color = Color3.new(1, 1, 1)
	picker.Alpha = 0
	picker.Callback = function()
	end

	local function formatValue()
		local color = picker.Color

		if format == "RGB" then
			return string.format("%d, %d, %d, %.2f", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255), 1 - picker.Alpha)
		end

		return string.format("#%s%02X", color:ToHex():upper(), math.round((1 - picker.Alpha) * 255))
	end

	local function parseValue(text)
		if format == "RGB" then
			local red, green, blue, opacity = string.match(text, "^%s*(%d+)%D+(%d+)%D+(%d+)[,%s]*([%d%.]*)%s*$")

			if not red then
				return nil
			end

			local color = Color3.fromRGB(math.min(tonumber(red), 255), math.min(tonumber(green), 255), math.min(tonumber(blue), 255))

			return color, tonumber(opacity)
		end

		local digits = string.match(text, "^%s*#?(%x+)%s*$")

		if not digits or (#digits ~= 6 and #digits ~= 8) then
			return nil
		end

		return Color3.fromHex(string.sub(digits, 1, 6)), #digits == 8 and tonumber(string.sub(digits, 7), 16) / 255 or nil
	end

	local function refresh(silent, instant)
		picker.Color = Color3.fromHSV(hue, saturation, brightness)
		parts.SVBox.Instance.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		alphaFill.Instance.BackgroundColor3 = picker.Color

		local tweenInfo = instant and TweenInfo.new(0) or TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		vorelis:Tween({
			Position = UDim2.new(saturation, 4 - saturation * 8, 1 - brightness, 4 - (1 - brightness) * 8)
		}, tweenInfo, parts.SVCursor.Instance)
		vorelis:Tween({
			Position = UDim2.new(0.5, 0, hue, 2 - hue * 4)
		}, tweenInfo, parts.HueCursor.Instance)
		vorelis:Tween({
			Position = UDim2.new(1 - picker.Alpha, 2 - (1 - picker.Alpha) * 4, 0.5, 0)
		}, tweenInfo, parts.AlphaCursor.Instance)
		parts.HexInput.Instance.Text = formatValue()

		if not silent then
			picker.Callback(picker.Color, picker.Alpha)
		end
	end

	picker.Set = function(self, color, alpha, silent)
		local newHue, newSaturation, newBrightness = color:ToHSV()

		hue = newHue
		saturation = newSaturation
		brightness = newBrightness
		picker.Alpha = alpha or 0
		refresh(silent, true)
	end

	createHitbox(formatLabel.Instance, layer + 3):Connect("MouseButton1Down", function()
		format = format == "Hex" and "RGB" or "Hex"
		formatLabel.Instance.Text = format
		parts.HexInput.Instance.Text = formatValue()
	end)

	local dragTarget

	local function updateFromMouse()
		local mousePosition = UserInputService:GetMouseLocation() - Vector2.new(0, Y)

		local function fraction(guiObject, axis)
			return math.clamp((mousePosition[axis] - guiObject.AbsolutePosition[axis]) / guiObject.AbsoluteSize[axis], 0, 1)
		end

		if dragTarget == "SV" then
			saturation = fraction(parts.SVBox.Instance, "X")
			brightness = 1 - fraction(parts.SVBox.Instance, "Y")
		elseif dragTarget == "Hue" then
			hue = math.min(fraction(parts.HueBar.Instance, "Y"), 0.999)
		elseif dragTarget == "Alpha" then
			picker.Alpha = 1 - fraction(parts.AlphaBar.Instance, "X")
		else
			return
		end

		refresh()
	end
	local function bindDrag(guiObject, targetName)
		vorelis:Connect(guiObject.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragTarget = targetName
				updateFromMouse()
			end
		end)
	end

	bindDrag(parts.SVBox.Instance, "SV")
	bindDrag(parts.HueBar.Instance, "Hue")
	bindDrag(parts.AlphaBar.Instance, "Alpha")
	vorelis:Connect(UserInputService.InputChanged, function(input)
		if dragTarget and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromMouse()
		end
	end)
	vorelis:Connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragTarget = nil
		end
	end)
	vorelis:Connect(parts.HexInput.Instance.FocusLost, function()
		local color, opacity = parseValue(parts.HexInput.Instance.Text)

		if color then
			picker:Set(color, opacity and 1 - math.clamp(opacity, 0, 1) or picker.Alpha, true)
			picker.Callback(picker.Color, picker.Alpha)
		else
			refresh(true, true)
		end
	end)
	refresh(true, true)

	return picker
end

vorelis.Notification = function(self, options)
	if vorelis.Silent or vorelis.NotifsHidden then
		return
	end

	local config = options or {}
	local Name = config.Name or config.Title or "Message"
	local Description = config.Description or config.Content or ""
	local Duration = config.Duration or 5
	local descriptionSize = Description ~= "" and getTextBounds(Description, 13, 276, vorelis.Font) or Vector2.new(0, 0)
	local titleSize = getTextBounds(Name, 14, 276, vorelis.Font)
	local width = math.clamp(math.ceil(math.max(titleSize.X, descriptionSize.X)) + 26, 200, 300)
	local height = 26 + (Description ~= "" and descriptionSize.Y + 3 or 0) + 19
	local card = createFrame({
		Parent = vorelis.Holder.Instance,
		Anchor = Vector2.new(1, 0),
		Pos = UDim2.new(1, width + 30, 0, 15),
		Size = UDim2.fromOffset(width, height),
		Color = "Background",
		Round = 6,
		Z = 80
	})

	createText({
		Parent = card.Instance,
		Text = Name,
		TextSize = 14,
		Pos = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 18),
		Truncate = true,
		Z = 81
	})

	if Description ~= "" then
		createText({
			Parent = card.Instance,
			Text = Description,
			TextSize = 13,
			Wrapped = true,
			Pos = UDim2.fromOffset(12, 29),
			Size = UDim2.new(1, -24, 0, descriptionSize.Y),
			Color = "DimText",
			YAlign = Enum.TextYAlignment.Top,
			Z = 81
		})
	end

	local progressBar = createFrame({
		Parent = card.Instance,
		Pos = UDim2.new(0, 12, 1, -9),
		Size = UDim2.new(1, -24, 0, 2),
		Color = "Accent",
		Round = true,
		Z = 81
	})

	local notification = {
		Card = card,
		Dead = false,
		Height = height
	}

	table.insert(vorelis.Notifs, notification)

	local function restack()
		local offsetY = 15

		for _, v in vorelis.Notifs, nil, nil do
			if not v.Dead then
				vorelis:Tween({
					Position = UDim2.new(1, -15, 0, offsetY)
				}, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v.Card.Instance)
				offsetY += v.Height + 6
			end
		end
	end

	local finalY = 15

	for _, v in vorelis.Notifs, nil, nil do
		if v ~= notification and not v.Dead then
			finalY += v.Height + 6
		end
	end

	card.Instance.Position = UDim2.new(1, width + 30, 0, finalY)
	card:Tween({
		Position = UDim2.new(1, -15, 0, finalY)
	}, TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))

	local function dismiss()
		if notification.Dead then
			return
		end

		notification.Dead = true
		vorelis:Tween({
			Position = UDim2.new(1, -15, 0, card.Instance.Position.Y.Offset - 14)
		}, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), card.Instance)
		card:FadeDescendants(false)
		task.delay(0.3, function()
			local index = table.find(vorelis.Notifs, notification)

			if index then
				table.remove(vorelis.Notifs, index)
			end

			card.Instance:Destroy()
			restack()
		end)
	end

	createHitbox(card.Instance, 83):Connect("MouseButton1Down", dismiss)
	vorelis:Tween({
		Size = UDim2.fromOffset(0, 2)
	}, TweenInfo.new(Duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), progressBar.Instance)
	task.delay(Duration, dismiss)
end

local function attachRows(section, container, width, onResize)
	section.Width = width
	section.Frame = container
	section.Rows = {}
	section.Dividers = {}
	section.NextY = 4
	section.Height = 8
	section.RowCount = 0
	section.PrevNoDivider = false
	section.AddRow = function(self, height, noDivider)
		local ZIndex = container.Instance.ZIndex

		if section.RowCount > 0 and not section.PrevNoDivider then
			local divider = createFrame({
				Parent = container.Instance,
				Pos = UDim2.fromOffset(15, section.NextY),
				Size = UDim2.fromOffset(width - 30, 1),
				Color = "Line",
				Z = ZIndex + 2
			})

			table.insert(section.Dividers, divider)
		end

		local row = createFrame({
			Parent = container.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(0, section.NextY),
			Size = UDim2.new(1, 0, 0, height),
			Z = ZIndex + 1
		})

		table.insert(section.Rows, {
			Object = row,
			Y = section.NextY
		})
		section.NextY += height
		section.RowCount += 1
		section.PrevNoDivider = noDivider or false
		section.Height = section.NextY + 4
		onResize(section.Height)

		return row
	end
end
local function registerSearch(section, kind, label, element)
	if not section.NoSearch and section.SubSection then
		table.insert(vorelis.SearchIndex, {
			Name = label,
			SectionName = section.NameText,
			SubSection = section.SubSection,
			Kind = kind,
			Ref = element
		})

		return
	end
end
local function createSubPopup(section, row, arrowY, arrowOffset)
	local rightOffset = arrowOffset or 27
	local ZIndex = row.Instance.ZIndex
	local arrow = vorelis:Create("ImageButton", {
		Parent = row.Instance,
		Name = "\0",
		AutoButtonColor = false,
		ImageColor3 = vorelis.Theme.DimText,
		Rotation = 270,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -rightOffset - 3, 0, arrowY),
		Size = UDim2.fromOffset(13, 9),
		ZIndex = ZIndex + 5,
		BorderSizePixel = 0
	}):AddToTheme({
		ImageColor3 = "DimText"
	})

	setIcon(arrow.Instance, "115907894584787")

	local layer = math.max(45, ZIndex + 16)
	local popupFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(240, 20),
		Color = "Section",
		Round = 10,
		Z = layer
	})
	local popup = createPopup(popupFrame, layer, function(offsetX)
		return getPositionRight(function()
			return arrow.Instance
		end, offsetX)
	end, function()
		return arrow.Instance
	end)

	popup.Host = section.HostPopup
	popup.OnState = function(open)
		vorelis:Tween({
			Rotation = open and 90 or 270
		}, nil, arrow.Instance)
	end
	arrow:Connect("MouseButton1Down", function()
		popup:SetOpen(not popup.IsOpen)
	end)

	local subSection = setmetatable({
		SubSection = nil,
		NameText = section.NameText,
		HostPopup = popup,
		NoSearch = true
	}, vorelis)

	attachRows(subSection, popupFrame, 240, function(height)
		popupFrame.Instance.Size = UDim2.fromOffset(240, math.max(height, 20))
	end)
	subSection.Popup = popup

	return subSection
end

vorelis.SidePanelWidth = 280
vorelis.SidePanelGap = 8

local function placeSidePanel(frame, visible, onHidden)
	local scale = frame.Instance:FindFirstChildOfClass("UIScale")

	if visible then
		scale.Scale = 0.9
	end

	vorelis:Tween({
		Scale = visible and 1 or 0.9
	}, panelTween, scale)
	frame:FadeDescendants(visible, onHidden)
end

vorelis.ResizeForSidePanel = function(_, window, open)
	if (window.SidePanelExpanded or false) == open then
		return
	end

	local frame = window.Items.MainFrame.Instance

	window.SidePanelExpanded = open

	local scale = getFittedScale()
	local center = getScreenCenter(frame)

	if open then
		local right = center.X - frame.AbsoluteSize.X / 2 + getWindowWidth(window) * scale

		local roomLeft = center.X - frame.AbsoluteSize.X / 2 >= vorelis.SidePanelWidth * scale

		window.PanelShift = roomLeft and 0 or math.max(0, right - frame.Parent.AbsoluteSize.X)
		center -= Vector2.new(window.PanelShift, 0)
	else
		center += Vector2.new(window.PanelShift or 0, 0)
		window.PanelShift = 0
	end

	vorelis:Tween({
		Scale = scale
	}, panelTween, vorelis.UIScale.Instance)

	if open and window.PanelShift > 0 or not open then
		vorelis:Tween({
			Position = getClampedPosition(frame, center, vorelis.WindowWidth, scale)
		}, panelTween, frame)
	end
end

vorelis.CloseSidePanel = function(_, window, keepWidth)
	local panel = window.SidePanel

	if panel then
		window.SidePanel = nil
		vorelis:CloseAllPopups()
		panel.Gear.ImageColor3 = vorelis.Theme.DimText
		panel.GearItem:ChangeItemTheme({
			ImageColor3 = "DimText"
		})

		local function hide()
			if window.SidePanel ~= panel then
				panel.Frame.Instance.Visible = false
				panel.Clip.Instance.Parent = vorelis.UnusedHolder.Instance
			end

			if not window.SidePanel then
				window.Items.MainFrame.Instance.ClipsDescendants = true
			end
		end

		if keepWidth then
			panel.Frame:ResetFade()
			hide()
		else
			placeSidePanel(panel.Frame, false, hide)
		end
	end

	if not keepWidth then
		vorelis:ResizeForSidePanel(window, false)
	end
end

local function getPanelSide(window)
	local main = window.Items.MainFrame.Instance
	local need = vorelis.SidePanelWidth * main.AbsoluteSize.X / vorelis.WindowWidth - 1
	local left = main.AbsolutePosition.X - main.Parent.AbsolutePosition.X
	local right = main.Parent.AbsoluteSize.X - left - main.AbsoluteSize.X

	return (right < need and left >= need) and -1 or 1
end

local function dockSidePanel(panel, side)
	local gap = vorelis.SidePanelGap
	local card = panel.Frame.Instance

	panel.Side = side
	panel.Clip.Instance.Position = UDim2.fromOffset(side == 1 and vorelis.WindowWidth or -vorelis.SidePanelWidth, 0)
	card.AnchorPoint = Vector2.new(side == 1 and 0 or 1, 0.5)
	card.Position = UDim2.new(0, side == 1 and gap or vorelis.SidePanelWidth - gap, 0.5, 0)
end

local function watchPanelSide(window)
	if window.WatchingPanelSide then
		return
	end

	window.WatchingPanelSide = true

	local main = window.Items.MainFrame.Instance

	vorelis:Connect(main:GetPropertyChangedSignal("AbsolutePosition"), function()
		local panel = window.SidePanel

		if not panel then
			return
		end

		local side = getPanelSide(window)

		if side ~= panel.Side then
			vorelis:CloseAllPopups()
			dockSidePanel(panel, side)
			placeSidePanel(panel.Frame, true)
		end
	end)
end

vorelis.AttachSidePanel = function(section, row, gearOffset, options)
	local config = options or {}
	local window = section.SubSection.Window
	local panelWidth = vorelis.SidePanelWidth
	local cardWidth = panelWidth - vorelis.SidePanelGap - 30
	local ZIndex = row.Instance.ZIndex

	local gearItem = vorelis:Create("ImageButton", {
		Parent = row.Instance,
		Name = "\0",
		AutoButtonColor = false,
		ImageColor3 = vorelis.Theme.DimText,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -gearOffset - 4, 0, 11),
		Size = UDim2.fromOffset(15, 15),
		ZIndex = ZIndex + 5,
		BorderSizePixel = 0
	}):AddToTheme({
		ImageColor3 = "DimText"
	})

	setIcon(gearItem.Instance, "10734950309")

	local clip = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Transparency = 1,
		Pos = UDim2.fromOffset(vorelis.WindowWidth, 0),
		Size = UDim2.new(0, panelWidth, 1, 0),
		Z = 2
	})
	local frame = createFrame({
		Parent = clip.Instance,
		Visible = false,
		Transparency = 1,
		Anchor = Vector2.new(0, 0.5),
		Pos = UDim2.new(0, vorelis.SidePanelGap, 0.5, 0),
		Size = UDim2.new(0, panelWidth - vorelis.SidePanelGap, 1, 0),
		Z = 2
	})

	vorelis:Create("UIScale", {
		Parent = frame.Instance
	})
	createFrame({
		Parent = frame.Instance,
		Size = UDim2.new(1, 0, 1, 0),
		Color = "Background",
		Round = 15,
		Z = 2
	})
	createText({
		Parent = frame.Instance,
		Text = config.Name or section.NameText,
		TextSize = 18,
		Pos = UDim2.fromOffset(15, 15),
		Size = UDim2.new(1, -30, 0, 20),
		Truncate = true,
		Z = 3
	})
	createText({
		Parent = frame.Instance,
		Text = config.Description or "",
		TextSize = 12,
		Pos = UDim2.fromOffset(15, 38),
		Size = UDim2.new(1, -30, 0, 16),
		Color = "DimText",
		Truncate = true,
		Z = 3
	})

	local scroll = createScroll({
		Parent = frame.Instance,
		Pos = UDim2.fromOffset(0, 64),
		Size = UDim2.new(1, 0, 1, -70),
		Z = 2
	})

	vorelis.PageScrolls[scroll.Instance] = true

	local panel = {
		Frame = frame,
		Clip = clip,
		Gear = gearItem.Instance,
		GearItem = gearItem,
		Sections = {}
	}

	local function layout()
		local y = 0

		for _, card in panel.Sections do
			card.Label.Instance.Position = UDim2.fromOffset(17, y)
			card.Card.Instance.Position = UDim2.fromOffset(15, y + 25)
			y += 25 + card.Height + 8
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
		window.Items.MainFrame.Instance.ClipsDescendants = false
		clip.Instance.Parent = window.Items.MainFrame.Instance
		frame.Instance.Visible = true
		watchPanelSide(window)
		dockSidePanel(panel, getPanelSide(window))
		placeSidePanel(frame, true)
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

		card.Label = createText({
			Parent = scroll.Instance,
			Text = name,
			TextSize = 15,
			Size = UDim2.fromOffset(cardWidth - 4, 19),
			Color = "DimText",
			Truncate = true,
			Z = 3
		})
		card.Card = createFrame({
			Parent = scroll.Instance,
			Size = UDim2.fromOffset(cardWidth, 0),
			Color = "Section",
			Round = 10,
			Z = 3
		})

		attachRows(card, card.Card, cardWidth, function(height)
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
	return panel
end

local keybindList

local function getKeybindList()
	if keybindList then
		return keybindList
	end

	local keybindListObj = {
		Rows = {}
	}
	local listFrame = createFrame({
		Parent = vorelis.Holder.Instance,
		Visible = false,
		Pos = UDim2.new(0, 15, 0.4, 0),
		Size = UDim2.fromOffset(270, 52),
		Color = "Background",
		Round = 12,
		Z = 20
	})

	vorelis:Create("UIStroke", {
		Parent = listFrame.Instance,
		Color = vorelis.Theme.Line,
		Thickness = 1
	}):AddToTheme({
		Color = "Line"
	})
	createImage({
		Parent = listFrame.Instance,
		Icon = "10723433811",
		Pos = UDim2.fromOffset(16, 13),
		Size = UDim2.fromOffset(18, 18),
		Color = "Accent",
		Z = 21
	})
	createText({
		Parent = listFrame.Instance,
		Text = "Keybind list",
		TextSize = 16,
		Pos = UDim2.fromOffset(44, 11),
		Size = UDim2.fromOffset(200, 22),
		Align = Enum.TextXAlignment.Left,
		Z = 21
	})

	createFrame({
		Parent = listFrame.Instance,
		Pos = UDim2.fromOffset(14, 43),
		Size = UDim2.new(1, -28, 0, 1),
		Color = "Line",
		Z = 21
	})
	keybindListObj.Frame = listFrame

	local function shouldShowList()
		if isTouchOnly then
			return false
		end

		if vorelis.KeybindsHidden then
			return false
		end

		return true
	end

	local function measureWidth()
		local width = 220

		for _, v in keybindListObj.Rows, nil, nil do
			if v.ShouldShow then
				local name = getTextBounds(v.NameLabel.Instance.Text, 14, 600, vorelis.Font).X
				local mode = getTextBounds(v.ModeLabel.Instance.Text, 12, 200, vorelis.Font).X
				local key = v.KeyBadge.Instance.Size.X.Offset

				width = math.max(width, math.ceil(name + mode + key) + 76)
			end
		end

		return math.min(width, 380)
	end

	keybindListObj.Reflow = function(self, instant)
		local rowY = 49
		local hasRows = false

		for _, v in keybindListObj.Rows, nil, nil do
			if v.ShouldShow then
				hasRows = true
				v.Frame.Instance.Visible = true
				vorelis:Tween({
					Position = UDim2.fromOffset(6, rowY)
				}, instant and TweenInfo.new(0) or TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v.Frame.Instance)
				rowY += 36
			end
		end

		local listHeight = rowY + 4
		local visible = hasRows and shouldShowList()
		local listWidth = measureWidth()

		if instant then
			listFrame.Instance.Size = UDim2.fromOffset(listWidth, listHeight)
			listFrame.Instance.Visible = visible
		else
			if visible then
				listFrame.Instance.Visible = true
			end

			vorelis:Tween({
				Size = UDim2.fromOffset(listWidth, listHeight)
			}, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), listFrame.Instance)

			if not visible then
				task.delay(0.28, function()
					listFrame.Instance.Visible = hasRows and shouldShowList()
				end)
			end
		end
	end
	keybindListObj.ApplyState = function()
		if shouldShowList() then
			keybindListObj:Reflow()

			if listFrame.Instance.Visible then
				listFrame:FadeDescendants(true)
			end
		else
			listFrame:FadeDescendants(false)
		end
	end

	keybindListObj.AddRow = function(self, keybind)
		local entry = {
			ShouldShow = false,
			Frame = createFrame({
				Parent = listFrame.Instance,
				Visible = false,
				Pos = UDim2.fromOffset(6, 49),
				Size = UDim2.new(1, -12, 0, 34),
				Color = "ElementAlt",
				Round = 8,
				Z = 21
			})
		}

		entry.Frame.Instance.BackgroundTransparency = 1
		vorelis:StampResting(entry.Frame.Instance, "BackgroundTransparency", 1)
		local dot = createFrame({
			Parent = entry.Frame.Instance,
			Anchor = Vector2.new(0, 0.5),
			Pos = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			Color = "DimText",
			Round = true,
			Z = 22
		})

		entry.NameLabel = createText({
			Parent = entry.Frame.Instance,
			Text = "",
			TextSize = 14,
			Pos = UDim2.fromOffset(24, 0),
			Size = UDim2.new(1, -120, 1, 0),
			Truncate = true,
			Z = 22
		})
		entry.ModeLabel = createText({
			Parent = entry.Frame.Instance,
			Text = "",
			TextSize = 12,
			Pos = UDim2.new(1, -96, 0, 0),
			Size = UDim2.new(0, 40, 1, 0),
			Align = Enum.TextXAlignment.Right,
			Color = "DimText",
			Z = 22
		})

		local keyBadge = createFrame({
			Parent = entry.Frame.Instance,
			Anchor = Vector2.new(1, 0.5),
			Pos = UDim2.new(1, -6, 0.5, 0),
			Size = UDim2.fromOffset(28, 22),
			Color = "Element",
			Round = 6,
			Z = 22
		})

		entry.KeyLabel = createText({
			Parent = keyBadge.Instance,
			Text = "",
			TextSize = 13,
			Size = UDim2.new(1, 0, 1, 0),
			Align = Enum.TextXAlignment.Center,
			Truncate = true,
			Z = 23
		})

		createHitbox(entry.Frame.Instance, 24):Connect("MouseButton1Down", function()
			keybind:OpenEditor(entry.Frame.Instance, true)
		end)
		entry.KeyBadge = keyBadge
		entry.Update = function()
			entry.NameLabel.Instance.Text = keybind.Name
			entry.KeyLabel.Instance.Text = keybind:KeyName()
			entry.ModeLabel.Instance.Text = keybind.Mode

			local keyWidth = math.clamp(math.ceil(getTextBounds(entry.KeyLabel.Instance.Text, 13, 200, vorelis.Font).X) + 16, 28, 72)

			keyBadge.Instance.Size = UDim2.fromOffset(keyWidth, 22)
			entry.ModeLabel.Instance.Position = UDim2.new(1, -keyWidth - 54, 0, 0)
			entry.NameLabel.Instance.Size = UDim2.new(1, -keyWidth - 84, 1, 0)

			local dotColor = keybind.Toggle and keybind.Toggle.Value and "Accent" or "DimText"

			dot:ChangeItemTheme({
				BackgroundColor3 = dotColor
			})
			vorelis:Tween({
				BackgroundColor3 = vorelis.Theme[dotColor]
			}, nil, dot.Instance)

			if entry.ShouldShow then
				keybindListObj:Reflow()
			end

			local stateTransparency = keybind.Toggle and keybind.Toggle.Value and 0 or 1

			vorelis:StampResting(entry.Frame.Instance, "BackgroundTransparency", stateTransparency)
			vorelis:Tween({
				BackgroundTransparency = stateTransparency
			}, nil, entry.Frame.Instance)
		end
		entry.SetVisible = function(self, visible)
			if entry.ShouldShow == visible then
				return
			end

			entry.ShouldShow = visible

			if visible then
				entry.Frame.Instance.Visible = true
				entry.Frame:FadeDescendants(true)
				keybindListObj:Reflow()
			else
				entry.Frame:FadeDescendants(false)
				keybindListObj:Reflow()
			end
		end
		table.insert(keybindListObj.Rows, entry)
		keybindListObj:Reflow(true)

		return entry
	end
	vorelis:MakeDraggable(listFrame.Instance)
	keybindList = keybindListObj
	vorelis.KeybindListObj = keybindListObj

	return keybindListObj
end
local function createKeybind(section, toggle, row, options, rightOffset)
	local config = options or {}
	local ZIndex = row.Instance.ZIndex
	local keybindButton = vorelis:Create("ImageButton", {
		Parent = row.Instance,
		Name = "\0",
		AutoButtonColor = false,
		ImageColor3 = vorelis.Theme.DimText,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -rightOffset - 4, 0, 11),
		Size = UDim2.fromOffset(15, 15),
		ZIndex = ZIndex + 5,
		BorderSizePixel = 0
	}):AddToTheme({
		ImageColor3 = "DimText"
	})

	setIcon(keybindButton.Instance, "keyboard")

	local keybind = {
		Name = config.Name or toggle.Name or "Keybind",
		Key = nil,
		Mode = "Toggle",
		ShowInBinds = config.ShowInBinds ~= false,
		Listening = false,
		ListenStamp = 0,
		Toggle = toggle,
		FromList = false,
		AnchorInstance = keybindButton.Instance
	}
	local editorFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(200, 160),
		Color = "Section",
		Round = 10,
		Z = 70
	})
	local keyBox = createFrame({
		Parent = editorFrame.Instance,
		Pos = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(180, 32),
		Color = "Element",
		Round = 6,
		Clips = true,
		Z = 71
	})

	createImage({
		Parent = keyBox.Instance,
		Icon = "circle-plus",
		Pos = UDim2.fromOffset(10, 9),
		Size = UDim2.fromOffset(14, 14),
		Color = "Text",
		Z = 72
	})

	local keyLabel = createText({
		Parent = keyBox.Instance,
		Text = "None",
		Pos = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Truncate = true,
		Z = 72
	})
	local keyHitbox = createHitbox(keyBox.Instance, 73)
	local modeBox = createFrame({
		Parent = editorFrame.Instance,
		Pos = UDim2.fromOffset(10, 50),
		Size = UDim2.fromOffset(180, 28),
		Color = "Element",
		Round = 6,
		Z = 71
	})
	local modeHighlight = createFrame({
		Parent = modeBox.Instance,
		Pos = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(86, 24),
		Color = "Accent",
		Round = 5,
		Z = 72
	})
	local toggleLabel = createText({
		Parent = modeBox.Instance,
		Text = "Toggle",
		Pos = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(90, 28),
		Align = Enum.TextXAlignment.Center,
		Z = 73
	})
	local holdLabel = createText({
		Parent = modeBox.Instance,
		Text = "Hold",
		Pos = UDim2.fromOffset(90, 0),
		Size = UDim2.fromOffset(90, 28),
		Align = Enum.TextXAlignment.Center,
		Z = 73
	})
	local toggleModeButton = vorelis:Create("TextButton", {
		Parent = modeBox.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(90, 28),
		ZIndex = 74,
		BorderSizePixel = 0
	})
	local holdModeButton = vorelis:Create("TextButton", {
		Parent = modeBox.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(90, 0),
		Size = UDim2.fromOffset(90, 28),
		ZIndex = 74,
		BorderSizePixel = 0
	})

	createFrame({
		Parent = editorFrame.Instance,
		Pos = UDim2.fromOffset(10, 86),
		Size = UDim2.fromOffset(180, 1),
		Color = "Line",
		Z = 71
	})

	local valueRow = createFrame({
		Parent = editorFrame.Instance,
		Transparency = 1,
		Pos = UDim2.fromOffset(10, 92),
		Size = UDim2.fromOffset(180, 28),
		Z = 71
	})
	local valueLabel = createText({
		Parent = valueRow.Instance,
		Text = "Value",
		Pos = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(120, 28),
		Color = "DimText",
		Z = 72
	})
	local valueCheckbox = createCheckbox(valueRow.Instance, UDim2.fromOffset(161, 5), 72)
	local valueHitbox = createHitbox(valueRow.Instance, 73)
	local bindsRow = createFrame({
		Parent = editorFrame.Instance,
		Transparency = 1,
		Pos = UDim2.fromOffset(10, 124),
		Size = UDim2.fromOffset(180, 28),
		Z = 71
	})
	local bindsLabel = createText({
		Parent = bindsRow.Instance,
		Text = "Show in binds",
		Pos = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(140, 28),
		Color = "DimText",
		Z = 72
	})
	local bindsCheckbox = createCheckbox(bindsRow.Instance, UDim2.fromOffset(161, 5), 72)
	local bindsHitbox = createHitbox(bindsRow.Instance, 73)
	local editor = createPopup(editorFrame, 70, function(offsetX)
		return getPositionRight(function()
			return keybind.AnchorInstance
		end, offsetX, editorFrame.Instance.Size.X.Offset, editorFrame.Instance.Size.Y.Offset)
	end, function()
		return keybind.AnchorInstance
	end)

	editor.Host = section.HostPopup
	keybind.KeyName = function()
		if not keybind.Key then
			return "None"
		end

		if keybind.Key.EnumType == Enum.UserInputType then
			return string.gsub(keybind.Key.Name, "MouseButton", "Mouse")
		end

		return keybind.Key.Name
	end

	local listEntry = getKeybindList():AddRow(keybind)

	local function updateBindsLabel()
		if config.Flag then
			vorelis.Flags[config.Flag] = {
				Key = keybind.Key and keybind.Key.Name or "None",
				KeyType = keybind.Key and tostring(keybind.Key.EnumType) or "None",
				Mode = keybind.Mode,
				Binds = keybind.ShowInBinds
			}
		end
	end
	local function setLabelActive(label, active, tweenInfo)
		if active then
			label:ChangeItemTheme({
				TextColor3 = function()
					return Color3.new(0, 0, 0)
				end
			})
			vorelis:Tween({
				TextColor3 = Color3.new(0, 0, 0)
			}, tweenInfo, label.Instance)
		else
			label:ChangeItemTheme({
				TextColor3 = "Text"
			})
			vorelis:Tween({
				TextColor3 = vorelis.Theme.Text
			}, tweenInfo, label.Instance)
		end
	end

	local shownMode

	local function updateMode(instant)
		local isToggleMode = keybind.Mode == "Toggle"

		if shownMode == isToggleMode then
			return
		end

		shownMode = isToggleMode

		local tweenInfo = instant and TweenInfo.new(0)

		tweenInfo = tweenInfo or nil
		vorelis:Tween({
			Position = UDim2.fromOffset(isToggleMode and 2 or 92, 2)
		}, tweenInfo, modeHighlight.Instance)
		setLabelActive(toggleLabel, isToggleMode, tweenInfo)
		setLabelActive(holdLabel, not isToggleMode, tweenInfo)
	end
	local function sync(self, instant)
		keyLabel.Instance.Text = keybind.Listening and "..." or keybind:KeyName()
		updateMode(instant)
		valueCheckbox:SetVisual(toggle.Value, instant)
		valueLabel:ChangeItemTheme({
			TextColor3 = toggle.Value and "Text" or "DimText"
		})
		vorelis:Tween({
			TextColor3 = toggle.Value and vorelis.Theme.Text or vorelis.Theme.DimText
		}, instant and TweenInfo.new(0) or nil, valueLabel.Instance)
		bindsCheckbox:SetVisual(keybind.ShowInBinds, instant)
		bindsLabel:ChangeItemTheme({
			TextColor3 = keybind.ShowInBinds and "Text" or "DimText"
		})
		vorelis:Tween({
			TextColor3 = keybind.ShowInBinds and vorelis.Theme.Text or vorelis.Theme.DimText
		}, instant and TweenInfo.new(0) or nil, bindsLabel.Instance)
		listEntry:Update()
	end

	keybind.Sync = sync
	keybind.SetKey = function(self, key)
		keybind.Key = key
		updateBindsLabel()
		keybind:Sync(true)
	end
	keybind.SetMode = function(self, mode)
		keybind.Mode = mode
		updateBindsLabel()
		keybind:Sync()
	end
	keybind.OpenEditor = function(self, anchor, fromList)
		keybind.AnchorInstance = anchor or keybindButton.Instance
		keybind.FromList = fromList or false
		editor.NoDim = keybind.FromList
		editor:SetOpen(true)
	end
	keybindButton:Connect("MouseButton1Down", function()
		if editor.IsOpen then
			editor:SetOpen(false)

			return
		end

		keybind.AnchorInstance = keybindButton.Instance
		keybind.FromList = false
		editor.NoDim = false
		editor:SetOpen(true)
	end)
	keyHitbox:Connect("MouseButton1Down", function()
		keybind.Listening = true
		keybind.ListenStamp = os.clock()
		keyLabel.Instance.Text = "..."
	end)
	toggleModeButton:Connect("MouseButton1Down", function()
		keybind:SetMode("Toggle")
	end)
	holdModeButton:Connect("MouseButton1Down", function()
		keybind:SetMode("Hold")
	end)
	valueHitbox:Connect("MouseButton1Down", function()
		toggle:Set(not toggle.Value)
	end)
	bindsHitbox:Connect("MouseButton1Down", function()
		keybind.ShowInBinds = not keybind.ShowInBinds
		updateBindsLabel()
		keybind:Sync()
		listEntry:SetVisible(keybind.ShowInBinds)
	end)
	vorelis:Connect(UserInputService.InputBegan, function(input, processed)
		if keybind.Listening then
			if os.clock() - keybind.ListenStamp < 0.1 then
				return
			end

			keybind.Listening = false

			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
					keybind:SetKey(input.UserInputType)
				else
					keybind:Sync(true)
				end
			elseif input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
				keybind:SetKey(nil)
			else
				keybind:SetKey(input.KeyCode)
			end

			return
		end

		if processed then
			return
		end

		if not keybind.Key then
			return
		end

		if UserInputService:GetFocusedTextBox() then
			return
		end

		if (keybind.Key.EnumType ~= Enum.KeyCode or input.KeyCode ~= keybind.Key) and (keybind.Key.EnumType ~= Enum.UserInputType or input.UserInputType ~= keybind.Key) then
			return
		end

		if keybind.Mode == "Toggle" then
			toggle:Set(not toggle.Value)
		else
			toggle:Set(true)
		end
	end)
	vorelis:Connect(UserInputService.InputEnded, function(input)
		if not keybind.Key or keybind.Mode ~= "Hold" then
			return
		end

		if keybind.Key.EnumType == Enum.KeyCode and input.KeyCode == keybind.Key or keybind.Key.EnumType == Enum.UserInputType and input.UserInputType == keybind.Key then
			toggle:Set(false)
		end
	end)

	local Set = toggle.Set

	toggle.Set = function(self, value, instant)
		Set(self, value, instant)
		keybind:Sync(instant)
	end

	if config.Flag then
		vorelis.SetFlags[config.Flag] = function(saved)
			if type(saved) ~= "table" then
				return
			end

			local savedKey

			if saved.KeyType == "KeyCode" then
				pcall(function()
					savedKey = Enum.KeyCode[saved.Key]
				end)
			elseif saved.KeyType == "UserInputType" then
				pcall(function()
					savedKey = Enum.UserInputType[saved.Key]
				end)
			end

			keybind.Key = savedKey
			keybind.Mode = saved.Mode or "Toggle"

			if saved.Binds ~= nil then
				keybind.ShowInBinds = saved.Binds
				listEntry:SetVisible(keybind.ShowInBinds)
			end

			updateBindsLabel()
			keybind:Sync(true)
		end
	end

	if config.Default then
		keybind.Key = config.Default
	end

	if config.Mode then
		keybind.Mode = config.Mode
	end

	listEntry:SetVisible(keybind.ShowInBinds)
	updateBindsLabel()
	keybind:Sync(true)
	table.insert(vorelis.Keybinds, keybind)

	return keybind
end

vorelis.Toggle = function(self, options)
	local config = options or {}
	local row = self:AddRow(37, config.NoDivider)
	local ZIndex = row.Instance.ZIndex
	local checkbox = createCheckbox(row.Instance, UDim2.fromOffset(15, 10), ZIndex + 1)
	local label = createText({
		Parent = row.Instance,
		Text = config.Name or "Toggle",
		Pos = UDim2.fromOffset(41, 0),
		Size = UDim2.new(1, -100, 1, 0),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})
	local hitbox = createHitbox(row.Instance, ZIndex + 3)
	local toggle = {
		Value = config.Default or false,
		Name = config.Name or "Toggle"
	}
	local extraOffset = 5

	local function nextExtraOffset()
		extraOffset += 22

		return extraOffset
	end

	toggle.Set = function(self, value, instant)
		local value = value and true

		toggle.Value = value or false

		if config.Flag then
			vorelis.Flags[config.Flag] = toggle.Value
		end

		checkbox:SetVisual(toggle.Value, instant)
		label:ChangeItemTheme({
			TextColor3 = toggle.Value and "Text" or "DimText"
		})
		vorelis:Tween({
			TextColor3 = toggle.Value and vorelis.Theme.Text or vorelis.Theme.DimText
		}, instant and TweenInfo.new(0) or nil, label.Instance)
		vorelis:SafeCall(config.Callback, toggle.Value)
	end
	hitbox:Connect("MouseButton1Down", function()
		toggle:Set(not toggle.Value)
	end)

	if config.Flag then
		vorelis.SetFlags[config.Flag] = function(value)
			toggle:Set(value)
		end
	end

	registerSearch(self, "Toggle", config.Name or "Toggle", toggle)
	toggle.Extra = function()
		return createSubPopup(self, row, 14, nextExtraOffset())
	end
	toggle.Settings = function(_, options)
		return vorelis.AttachSidePanel(self, row, nextExtraOffset(), options)
	end
	toggle.Keybind = function(_, options)
		return createKeybind(self, toggle, row, options, nextExtraOffset())
	end
	toggle:Set(toggle.Value, true)
	table.insert(vorelis.Toggles, toggle)

	return toggle
end

local function createSliderTrack(row, zIndex, width)
	local track = createFrame({
		Parent = row.Instance,
		Pos = UDim2.fromOffset(15, 31),
		Size = UDim2.fromOffset(width - 30, 7),
		Color = "Element",
		Round = true,
		Z = zIndex + 1
	})
	local fill = createFrame({
		Parent = track.Instance,
		Size = UDim2.fromOffset(6, 7),
		Round = true,
		Z = zIndex + 2
	})

	vorelis:RegisterGradient(vorelis:Create("UIGradient", {
		Parent = fill.Instance
	}).Instance)

	return track, fill
end
local function createSliderKnob(parent, position, zIndex, hideValue)
	local knob = createFrame({
		Parent = parent,
		Anchor = Vector2.new(0.5, 0.5),
		Pos = position,
		Size = UDim2.fromOffset(11, 11),
		Transparency = 1,
		Round = true,
		Z = zIndex + 4
	})
	local bubble = createFrame({
		Parent = knob.Instance,
		Anchor = Vector2.new(0.5, 1),
		Pos = UDim2.new(0.5, 0, 0, -8),
		Size = UDim2.fromOffset(48, 21),
		Color = "ElementAlt",
		Transparency = 1,
		Round = 50,
		Z = zIndex + 5
	})
	local bubbleLabel = createText({
		Parent = bubble.Instance,
		Text = "0",
		TextSize = 13,
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Transparency = 1,
		Z = zIndex + 6
	})

	if hideValue then
		bubble.Instance.Visible = false
	end

	return knob, bubbleLabel, function(visible)
		local library = vorelis
		local StampResting = vorelis.StampResting
		local Instance_ = knob.Instance
		local fadeProperty = "BackgroundTransparency"

		StampResting(library, Instance_, fadeProperty, visible and 0 or 1)
		vorelis:StampResting(bubble.Instance, fadeProperty, visible and 0 or 1)
		vorelis:StampResting(bubbleLabel.Instance, "TextTransparency", visible and 0 or 1)

		local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		vorelis:Tween({
			BackgroundTransparency = visible and 0 or 1
		}, tweenInfo, knob.Instance)
		vorelis:Tween({
			BackgroundTransparency = visible and 0 or 1
		}, tweenInfo, bubble.Instance)
		vorelis:Tween({
			TextTransparency = visible and 0 or 1
		}, tweenInfo, bubbleLabel.Instance)
	end
end

local function createOdometer(label)
	local size = label.Instance.TextSize
	local height = label.Instance.Size.Y.Offset
	local zIndex = label.Instance.ZIndex
	local roll = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local cells = {}
	local text = ""
	local lastValue

	local function measure(part)
		return part == "" and 0 or getTextBounds(part, size, 1000, vorelis.Font).X
	end

	local function createCell()
		local frame = createFrame({
			Parent = label.Instance,
			Transparency = 1,
			Clips = true,
			Z = zIndex
		})
		local cell = {
			Frame = frame.Instance,
			Labels = {},
			Active = 1,
			Char = ""
		}

		for index = 1, 2 do
			cell.Labels[index] = createText({
				Parent = frame.Instance,
				Text = "",
				TextSize = size,
				Size = UDim2.new(1, 2, 1, 0),
				Z = zIndex
			}).Instance
		end

		cell.Labels[2].Visible = false

		return cell
	end

	local function setChar(cell, char, direction, instant)
		if cell.Char == char then
			return
		end

		local outgoing = cell.Labels[cell.Active]

		cell.Active = 3 - cell.Active
		cell.Char = char

		local incoming = cell.Labels[cell.Active]

		incoming.Text = char
		incoming.Visible = true

		if instant then
			incoming.Position = UDim2.fromOffset(0, 0)
			outgoing.Visible = false

			return
		end

		outgoing.Position = UDim2.fromOffset(0, 0)
		incoming.Position = UDim2.fromOffset(0, direction * height)
		vorelis:Tween({
			Position = UDim2.fromOffset(0, -direction * height)
		}, roll, outgoing)
		vorelis:Tween({
			Position = UDim2.fromOffset(0, 0)
		}, roll, incoming)
	end

	return function(newText, value, instant)
		if newText == text then
			return
		end

		local direction = (lastValue and value < lastValue) and -1 or 1
		local length = #newText
		local labelWidth = label.Instance.Size.X.Offset

		text = newText
		lastValue = value

		for fromRight = 1, math.max(length, #cells) do
			local cell = cells[fromRight]

			if fromRight > length then
				cell.Frame.Visible = false
				cell.Char = ""
			else
				if not cell then
					cell = createCell()
					cells[fromRight] = cell
				end

				local index = length - fromRight + 1
				local right = measure(string.sub(newText, index))
				local rest = measure(string.sub(newText, index + 1))
				local appearing = not cell.Frame.Visible or cell.Char == ""

				cell.Frame.Visible = true
				cell.Frame.Position = UDim2.fromOffset(labelWidth - right, 0)
				cell.Frame.Size = UDim2.fromOffset(right - rest, height)
				setChar(cell, string.sub(newText, index, index), direction, instant or appearing)
			end
		end
	end
end

vorelis.Slider = function(self, options)
	local config = options or {}
	local Min = config.Min or 0
	local Max = config.Max or 100
	local Float = config.Float or 1
	local Suffix = config.Suffix or ""
	local row = self:AddRow(48, config.NoDivider)
	local ZIndex = row.Instance.ZIndex
	local Width = self.Width

	createText({
		Parent = row.Instance,
		Text = config.Name or "Slider",
		Pos = UDim2.fromOffset(15, 4),
		Size = UDim2.new(1, -130, 0, 17),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})

	local valueLabel = createText({
		Parent = row.Instance,
		Text = "",
		Pos = UDim2.new(1, -115, 0, 4),
		Size = UDim2.fromOffset(100, 17),
		Align = Enum.TextXAlignment.Right,
		Z = ZIndex + 1
	})
	local track, fill = createSliderTrack(row, ZIndex, Width)
	local _, knobLabel, showBubble = createSliderKnob(fill.Instance, UDim2.new(1, 0, 0.5, 0), ZIndex, true)
	local dragButton = vorelis:Create("TextButton", {
		Parent = row.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(15, 22),
		Size = UDim2.fromOffset(Width - 30, 22),
		ZIndex = ZIndex + 3,
		BorderSizePixel = 0
	})
	local slider = {
		Value = config.Default or Min,
		MinValue = Min,
		MaxValue = Max
	}
	local dragging = false
	local showValue = createOdometer(valueLabel)

	slider.Set = function(self, value, instant)
		local rounded = vorelis:Round(math.clamp(value, Min, Max), Float)

		slider.Value = rounded

		if config.Flag then
			vorelis.Flags[config.Flag] = rounded
		end

		local fraction = (rounded - Min) / math.max(Max - Min, 0.0001)
		local tweenInfo = instant and TweenInfo.new(0) or nil

		vorelis:Tween({
			Size = UDim2.fromOffset(math.max(fraction * (Width - 30), 6), 7)
		}, tweenInfo, fill.Instance)
		showValue(tostring(rounded) .. Suffix, rounded, instant)
		knobLabel.Instance.Text = tostring(rounded)
		vorelis:SafeCall(config.Callback, rounded)
	end

	local function updateFromMouse()
		slider:Set(Min + (Max - Min) * math.clamp(((UserInputService:GetMouseLocation() - Vector2.new(0, Y)).X - track.Instance.AbsolutePosition.X) / track.Instance.AbsoluteSize.X, 0, 1))
	end

	vorelis:Connect(dragButton.Instance.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			showBubble(true)
			updateFromMouse()

			return
		elseif input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			showBubble(true)
			updateFromMouse()
		end
	end)
	vorelis:Connect(UserInputService.InputChanged, function(input)
		if dragging then
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				updateFromMouse()
			end
		end
	end)
	vorelis:Connect(UserInputService.InputEnded, function(input)
		if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and dragging then
			dragging = false
			showBubble(false)
		end
	end)

	if config.Flag then
		vorelis.SetFlags[config.Flag] = function(value)
			slider:Set(value, true)
		end
	end

	registerSearch(self, "Slider", config.Name or "Slider", slider)
	slider.Extra = function()
		valueLabel.Instance.Position = UDim2.new(1, -135, 0, 4)

		return createSubPopup(self, row, 8)
	end
	slider:Set(slider.Value, true)

	return slider
end
vorelis.RangeSlider = function(self, options)
	local config = options or {}
	local Min = config.Min or 0
	local Max = config.Max or 100
	local Float = config.Float or 1
	local Suffix = config.Suffix or ""
	local MinGap = config.MinGap or 0
	local row = self:AddRow(48, config.NoDivider)
	local ZIndex = row.Instance.ZIndex
	local Width = self.Width

	createText({
		Parent = row.Instance,
		Text = config.Name or "Range",
		Pos = UDim2.fromOffset(15, 4),
		Size = UDim2.new(1, -160, 0, 17),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})

	local valueLabel = createText({
		Parent = row.Instance,
		Text = "",
		Pos = UDim2.new(1, -145, 0, 4),
		Size = UDim2.fromOffset(130, 17),
		Align = Enum.TextXAlignment.Right,
		Z = ZIndex + 1
	})
	local track, fill = createSliderTrack(row, ZIndex, Width)

	fill.Instance.Position = UDim2.fromOffset(0, 0)

	local _, minKnobLabel, showMinBubble = createSliderKnob(fill.Instance, UDim2.new(0, 0, 0.5, 0), ZIndex, true)
	local _, maxKnobLabel, showMaxBubble = createSliderKnob(fill.Instance, UDim2.new(1, 0, 0.5, 0), ZIndex, true)
	local dragButton = vorelis:Create("TextButton", {
		Parent = row.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(15, 22),
		Size = UDim2.fromOffset(Width - 30, 22),
		ZIndex = ZIndex + 3,
		BorderSizePixel = 0
	})
	local slider = {
		Min = config.DefaultMin or Min,
		Max = config.DefaultMax or Max,
		MinValue = Min,
		MaxValue = Max
	}
	local dragging = false
	local activeHandle = "Max"
	local showValues = createOdometer(valueLabel)

	slider.Set = function(self, minValue, maxValue, instant, movedHandle)
		local min = vorelis:Round(math.clamp(minValue, Min, Max), Float)
		local max = vorelis:Round(math.clamp(maxValue, Min, Max), Float)

		if max - min < MinGap then
			if movedHandle == "Min" then
				min = math.max(Min, max - MinGap)
			else
				max = math.min(Max, min + MinGap)
			end

			if max - min < MinGap then
				min = math.max(Min, max - MinGap)
			end
		end

		if max < min then
			local oldMin = min

			min = max
			max = oldMin
		end

		slider.Min = min
		slider.Max = max

		if config.Flag then
			vorelis.Flags[config.Flag] = {
				Min = min,
				Max = max
			}
		end

		local trackWidth = Width - 30
		local minFraction = (min - Min) / math.max(Max - Min, 0.0001)
		local maxFraction = (max - Min) / math.max(Max - Min, 0.0001)
		local tweenInfo = instant and TweenInfo.new(0) or nil

		vorelis:Tween({
			Position = UDim2.fromOffset(minFraction * trackWidth, 0),
			Size = UDim2.fromOffset(math.max((maxFraction - minFraction) * trackWidth, 2), 7)
		}, tweenInfo, fill.Instance)

		showValues(tostring(min) .. Suffix .. " - " .. tostring(max) .. Suffix, min + max, instant)
		minKnobLabel.Instance.Text = tostring(min)
		maxKnobLabel.Instance.Text = tostring(max)
		vorelis:SafeCall(config.Callback, min, max)
	end

	local function updateFromMouse()
		local value = Min + (Max - Min) * math.clamp(((UserInputService:GetMouseLocation() - Vector2.new(0, Y)).X - track.Instance.AbsolutePosition.X) / track.Instance.AbsoluteSize.X, 0, 1)

		if activeHandle == "Min" then
			slider:Set(value, slider.Max, false, "Min")
		else
			slider:Set(slider.Min, value, false, "Max")
		end
	end

	vorelis:Connect(dragButton.Instance.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local mousePosition = UserInputService:GetMouseLocation() - Vector2.new(0, Y)
			local AbsolutePosition = fill.Instance.AbsolutePosition
			local AbsoluteSize = fill.Instance.AbsoluteSize

			activeHandle = math.abs(mousePosition.X - AbsolutePosition.X) < math.abs(mousePosition.X - (AbsolutePosition.X + AbsoluteSize.X)) and "Min" or "Max"
			dragging = true

			if activeHandle == "Min" then
				showMinBubble(true)
			else
				showMaxBubble(true)
			end

			updateFromMouse()
		end
	end)
	vorelis:Connect(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromMouse()
		end
	end)
	vorelis:Connect(UserInputService.InputEnded, function(input)
		if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and dragging then
			dragging = false
			showMinBubble(false)
			showMaxBubble(false)
		end
	end)

	if config.Flag then
		vorelis.SetFlags[config.Flag] = function(saved)
			if type(saved) == "table" and saved.Min ~= nil then
				slider:Set(saved.Min, saved.Max, true)
			end
		end
	end

	registerSearch(self, "RangeSlider", config.Name or "Range", slider)
	slider.Extra = function()
		valueLabel.Instance.Position = UDim2.new(1, -165, 0, 4)

		return createSubPopup(self, row, 8)
	end
	slider:Set(slider.Min, slider.Max, true)

	return slider
end
vorelis.Dropdown = function(self, options)
	local config = options or {}
	local Options = config.Options or {}
	local Multi = config.Multi or config.MultiSelect or false
	local row = self:AddRow(64, config.NoDivider)
	local ZIndex = row.Instance.ZIndex
	local Width = self.Width

	createText({
		Parent = row.Instance,
		Text = config.Name or "Dropdown",
		Pos = UDim2.fromOffset(15, 4),
		Size = UDim2.new(1, -60, 0, 17),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})

	local box = createFrame({
		Parent = row.Instance,
		Pos = UDim2.fromOffset(15, 27),
		Size = UDim2.fromOffset(Width - 30, 30),
		Color = "Element",
		Round = 6,
		Clips = true,
		Z = ZIndex + 1
	})
	local valueLabel = createText({
		Parent = box.Instance,
		Text = "None",
		Pos = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -44, 1, 0),
		Truncate = true,
		Z = ZIndex + 2
	})
	local arrow = createImage({
		Parent = box.Instance,
		Icon = "115907894584787",
		Pos = UDim2.new(1, -25, 0, 11),
		Size = UDim2.fromOffset(13, 9),
		Color = "DimText",
		Z = ZIndex + 2
	})
	local hitbox = createHitbox(box.Instance, ZIndex + 3)
	local popup = createOptionList(function()
		return box.Instance
	end, math.max(72, ZIndex + 12))

	popup.Host = self.HostPopup

	local bottomJoin = createFrame({
		Parent = box.Instance,
		Visible = false,
		Pos = UDim2.new(0, 0, 1, -6),
		Size = UDim2.new(1, 0, 0, 6),
		Color = "Element",
		Z = ZIndex + 1
	})

	popup.IsAttached = function()
		return popup.AnchorOverride == nil
	end
	popup.OnJoin = function()
		bottomJoin.Instance.Visible = popup.Attached
	end
	popup.OnClosed = function()
		bottomJoin.Instance.Visible = false
	end
	popup.OnState = function(open)
		local library = vorelis
		local Tween = vorelis.Tween
		local isOpen = open
		local arrowTween = {
			Rotation = isOpen and 180 or 0
		}

		Tween(library, arrowTween, nil, arrow.Instance)
	end

	local dropdown = {
		Value = Multi and {} or nil,
		Multi = Multi,
		Popup = popup
	}

	local function updateValue(silent)
		if Multi then
			local value = {}

			for _, v in popup.Order, nil, nil do
				if v.Selected then
					table.insert(value, v.Option)
				end
			end

			dropdown.Value = value
			valueLabel.Instance.Text = #value > 0 and table.concat(value, ", ") or "None"

			if config.Flag then
				vorelis.Flags[config.Flag] = value
			end
		else
			valueLabel.Instance.Text = dropdown.Value ~= nil and tostring(dropdown.Value) or "None"

			if config.Flag then
				vorelis.Flags[config.Flag] = dropdown.Value
			end
		end

		if dropdown.SearchMini then
			dropdown.SearchMini.Text = valueLabel.Instance.Text
		end

		if not silent then
			vorelis:SafeCall(config.Callback, dropdown.Value)
		end
	end

	for _, v in Options, nil, nil do
		popup:AddRow(tostring(v)).Option = v
	end

	popup.OnPick = function(row)
		if Multi then
			row:Set(not row.Selected)
		else
			for _, v in popup.Order, nil, nil do
				v:Set(v == row)
			end

			dropdown.Value = row.Option
		end

		updateValue()
	end
	dropdown.Set = function(self, value, instant)
		if Multi then
			local wanted = {}

			if type(value) == "table" then
				for _, v in value, nil, nil do
					wanted[tostring(v)] = true
				end
			end

			for _, v in popup.Order, nil, nil do
				v:Set(wanted[tostring(v.Option)] == true, instant)
			end
		else
			dropdown.Value = nil

			for _, v in popup.Order, nil, nil do
				local matches = tostring(v.Option) == tostring(value)

				v:Set(matches, instant)

				if matches then
					dropdown.Value = v.Option
				end
			end
		end

		updateValue(instant)
	end
	dropdown.Refresh = function(self, values)
		local previous = dropdown.Value

		popup:Clear()

		for _, v in values, nil, nil do
			popup:AddRow(tostring(v)).Option = v
		end

		dropdown:Set(previous, true)

		local dropped = if Multi then #dropdown.Value ~= #(previous or {}) else previous ~= nil and dropdown.Value == nil

		if dropped then
			vorelis:SafeCall(config.Callback, dropdown.Value)
		end
	end
	hitbox:Connect("MouseButton1Down", function()
		popup.AnchorOverride = nil
		popup.Host = self.HostPopup
		popup:SetOpen(not popup.IsOpen)
	end)

	if config.Flag then
		vorelis.SetFlags[config.Flag] = function(value)
			dropdown:Set(value, true)
		end
	end

	registerSearch(self, "Dropdown", config.Name or "Dropdown", dropdown)
	dropdown.Extra = function()
		return createSubPopup(self, row, 8)
	end

	if config.Default == nil then
		updateValue(true)
	else
		dropdown:Set(config.Default, true)
	end

	return dropdown
end
vorelis.Textbox = function(self, options)
	local config = options or {}
	local Inputs = config.Inputs or { {
		Placeholder = config.Placeholder,
		Default = config.Default,
		Flag = config.Flag
	} }
	local hasName = config.Name ~= nil
	local row = self:AddRow(hasName and 64 or 40, config.NoDivider)
	local ZIndex = row.Instance.ZIndex
	local Width = self.Width
	local boxY = hasName and 27 or 5

	if hasName then
		createText({
			Parent = row.Instance,
			Text = config.Name,
			Pos = UDim2.fromOffset(15, 4),
			Size = UDim2.new(1, -60, 0, 17),
			Color = "DimText",
			Truncate = true,
			Z = ZIndex + 1
		})
	end

	local inputCount = #Inputs
	local inputWidth = math.floor((Width - 30 - (inputCount - 1) * 8) / inputCount)
	local textbox = {
		Values = {}
	}
	local boxes = {}

	local function fireCallback()
		vorelis:SafeCall(config.Callback, table.unpack(textbox.Values, 1, inputCount))
	end

	for k, v in Inputs, nil, nil do
		local input = createTextBox({
			Parent = createFrame({
				Parent = row.Instance,
				Pos = UDim2.fromOffset(15 + (k - 1) * (inputWidth + 8), boxY),
				Size = UDim2.fromOffset(inputWidth, 30),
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

		boxes[k] = input
		textbox.Values[k] = v.Default and tostring(v.Default) or ""

		local function setFocused(focused)
			textbox.Values[k] = input.Instance.Text

			if v.Flag then
				vorelis.Flags[v.Flag] = input.Instance.Text
			end

			if focused then
				fireCallback()
			end
		end

		vorelis:Connect(input.Instance.FocusLost, function()
			setFocused(true)
		end)
		vorelis:Connect(input.Instance:GetPropertyChangedSignal("Text"), function()
			setFocused(false)
		end)

		if v.Flag then
			vorelis.SetFlags[v.Flag] = function(text)
				input.Instance.Text = tostring(text)
				setFocused(false)
			end
		end
	end

	textbox.Set = function(self, index, text)
		if boxes[index] then
			boxes[index].Instance.Text = tostring(text)
			textbox.Values[index] = tostring(text)
		end
	end
	textbox.Get = function(self, index)
		return textbox.Values[index]
	end
	registerSearch(self, "Textbox", config.Name or Inputs[1] and Inputs[1].Placeholder or "Textbox", textbox)
	textbox.Extra = function()
		return createSubPopup(self, row, hasName and 8 or 15)
	end

	return textbox
end
vorelis.Button = function(self, options)
	local config = options or {}
	local row = self:AddRow(46, config.NoDivider)
	local ZIndex = row.Instance.ZIndex
	local Width = self.Width
	local box = createFrame({
		Parent = row.Instance,
		Pos = UDim2.fromOffset(15, 8),
		Size = UDim2.fromOffset(Width - 30, 30),
		Clips = true,
		Color = "Element",
		Round = 6,
		Z = ZIndex + 1
	})
	local createLabel = createText
	local labelOptions = {
		Parent = box.Instance,
		Text = config.Name or "Button",
		Size = UDim2.new(1, 0, 1, 0)
	}

	labelOptions.Align = Enum.TextXAlignment.Center
	labelOptions.Z = ZIndex + 3

	local label = createLabel(labelOptions)
	local button = {
		Press = function()
			ripple(box.Instance)
			vorelis:SafeCall(config.Callback)
		end,
		SetText = function(self, text)
			label.Instance.Text = text
		end
	}

	createHitbox(box.Instance, ZIndex + 4):Connect("MouseButton1Down", function()
		button:Press()
	end)
	registerSearch(self, "Button", config.Name or "Button", button)
	button.Extra = function()
		box.Instance.Size = UDim2.fromOffset(Width - 52, 30)

		return createSubPopup(self, row, 18)
	end

	return button
end
vorelis.Colorpicker = function(self, options)
	local config = options or {}
	local row = self:AddRow(37, config.NoDivider)
	local ZIndex = row.Instance.ZIndex

	createText({
		Parent = row.Instance,
		Text = config.Name or "Color",
		Pos = UDim2.fromOffset(15, 0),
		Size = UDim2.new(1, -80, 1, 0),
		Truncate = true,
		Z = ZIndex + 1
	})

	local swatch = createSwatch(row.Instance, UDim2.new(1, -35, 0, 8), ZIndex + 2)
	local swatchButton = vorelis:Create("TextButton", {
		Parent = row.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -45, 0, 0),
		Size = UDim2.new(0, 45, 1, 0),
		ZIndex = ZIndex + 4,
		BorderSizePixel = 0
	})
	local popup = createColorPicker(function()
		return swatch.Halo.Instance
	end, math.max(73, ZIndex + 14))

	popup.Host = self.HostPopup

	local colorpicker = {
		Value = config.Default or vorelis.Theme.Accent,
		Alpha = config.Alpha or 0,
		Popup = popup
	}

	local function applyColor(color, alpha, silent)
		colorpicker.Value = color
		colorpicker.Alpha = alpha or 0
		swatch:SetColor(color, colorpicker.Alpha)

		if config.Flag then
			vorelis.Flags[config.Flag] = {
				__color = color:ToHex(),
				__alpha = colorpicker.Alpha
			}
		end

		if not silent then
			vorelis:SafeCall(config.Callback, color, colorpicker.Alpha)
		end
	end

	popup.Callback = function(color, alpha)
		applyColor(color, alpha, false)
	end
	colorpicker.Set = function(self, color, alpha, silent)
		popup:Set(color, alpha or 0, true)
		applyColor(color, alpha, silent)
	end
	swatchButton:Connect("MouseButton1Down", function()
		popup.AnchorOverride = nil
		popup.Host = self.HostPopup
		popup:SetOpen(not popup.IsOpen)
	end)

	if config.Flag then
		vorelis.SetFlags[config.Flag] = function(color, alpha)
			colorpicker:Set(color, alpha, true)
		end
	end

	registerSearch(self, "Colorpicker", config.Name or "Color", colorpicker)
	colorpicker:Set(colorpicker.Value, colorpicker.Alpha, true)

	return colorpicker
end
vorelis.Paragraph = function(self, options)
	local config = options or {}
	local Width = self.Width
	local Content = config.Content or ""
	local contentSize = Content ~= "" and getTextBounds(Content, 13, Width - 30, vorelis.Font) or Vector2.new(0, 0)
	local row = self:AddRow(28 + (Content ~= "" and contentSize.Y + 8 or 4), config.NoDivider)
	local ZIndex = row.Instance.ZIndex
	local titleLabel = createText({
		Parent = row.Instance,
		Text = config.Title or "Paragraph",
		Pos = UDim2.fromOffset(15, 6),
		Size = UDim2.new(1, -30, 0, 17),
		Z = ZIndex + 1
	})
	local contentLabel

	if Content ~= "" then
		contentLabel = createText({
			Parent = row.Instance,
			Text = Content,
			TextSize = 13,
			Wrapped = true,
			Pos = UDim2.fromOffset(15, 27),
			Size = UDim2.new(1, -30, 0, contentSize.Y),
			Color = "DimText",
			YAlign = Enum.TextYAlignment.Top,
			Z = ZIndex + 1
		})
	end

	return {
		SetTitle = function(self, title)
			titleLabel.Instance.Text = title
		end,
		SetContent = function(self, content)
			if contentLabel then
				contentLabel.Instance.Text = content
			end
		end
	}
end
vorelis.UseFallbackIcon = function(_, image, icon)
	local id = tonumber(icon) or type(icon) == "string" and tonumber(string.match(icon, "^rbxassetid://(%d+)$"))
	local source = toAssetId(icon)

	if id then
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(id)
		end)

		if ok and info.AssetTypeId ~= Enum.AssetType.Image.Value then
			source = "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150"

			if image.Instance.Parent then
				image.Instance.Image = source
			end
		end
	end

	local loaded = false

	pcall(function()
		ContentProvider:PreloadAsync({ source }, function(_, status)
			loaded = status == Enum.AssetFetchStatus.Success
		end)
	end)

	if not loaded and image.Instance.Parent then
		setIcon(image.Instance, "hexagon")
	end
end
vorelis.Window = function(self, options)
	local config = options or {}
	local window = {
		Name = config.Name or "Vorelis",
		Icon = config.Icon or "105446948869784",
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

	local contentWidth = vorelis.WindowWidth - vorelis.SidebarWidth
	local contentHeight = vorelis.WindowHeight - 84

	items.MainFrame = createFrame({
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
	items.TabsHolder = createFrame({
		Parent = items.MainFrame.Instance,
		Size = UDim2.new(0, vorelis.SidebarWidth, 1, 0),
		Transparency = 1,
		Clips = true,
		Color = "Sidebar",
		Round = 15,
		Z = 2
	})
	items.HolderPatch = createFrame({
		Parent = items.TabsHolder.Instance,
		Pos = UDim2.new(1, -15, 0, 0),
		Size = UDim2.new(0, 15, 1, 0),
		Transparency = 1,
		Color = "Sidebar",
		Z = 2
	})
	items.HubIcon = createImage({
		Parent = items.TabsHolder.Instance,
		Icon = window.Icon,
		Pos = UDim2.fromOffset(15, 12),
		Size = UDim2.fromOffset(26, 26),
		Transparency = 1,
		Z = 3
	})
	items.HubName = createText({
		Parent = items.TabsHolder.Instance,
		Text = window.Name,
		TextSize = 21,
		Pos = UDim2.fromOffset(51, 13),
		Size = UDim2.fromOffset(144, 26),
		Transparency = 1,
		Z = 3
	})
	items.HubName.Instance.FontFace = vorelis.TitleFont
	vorelis:Thread(function()
		vorelis:UseFallbackIcon(items.HubIcon, window.Icon)
	end)
	items.SearchBar = createFrame({
		Parent = items.TabsHolder.Instance,
		Visible = false,
		Pos = UDim2.fromOffset(8, 50),
		Size = UDim2.new(1, -16, 0, 34),
		Color = "Element",
		Transparency = 0.45,
		Round = 12,
		Z = 3
	})
	createImage({
		Parent = items.SearchBar.Instance,
		Icon = "10734943674",
		Pos = UDim2.fromOffset(12, 9),
		Size = UDim2.fromOffset(16, 16),
		Color = "DimText",
		Z = 4
	})
	items.SearchInput = createTextBox({
		Parent = items.SearchBar.Instance,
		Placeholder = "Search",
		Pos = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -48, 1, 0),
		Z = 4
	})
	table.insert(window.SidebarOrder, {
		Object = items.SearchBar,
		X = 8,
		Y = 50
	})
	local function createHeaderButton(positionX, iconName)
		local button = createFrame({
			Parent = items.MainFrame.Instance,
			Visible = false,
			Pos = UDim2.fromOffset(positionX, 15),
			Size = UDim2.fromOffset(35, 35),
			Color = "Selected",
			Round = 12,
			Z = 3
		})

		createImage({
			Parent = button.Instance,
			Icon = iconName,
			Anchor = Vector2.new(0.5, 0.5),
			Pos = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			Color = "DimText",
			Z = 4
		})

		return button, createHitbox(button.Instance, 5)
	end

	local configsButton, configsHitbox = createHeaderButton(225, "99910508437174")

	items.ConfigsButton = configsButton
	items.ConfigsHit = configsHitbox

	local settingsButton, settingsHitbox = createHeaderButton(vorelis.WindowWidth - 50, "10734950309")

	items.SettingsButton = settingsButton
	items.SettingsHit = settingsHitbox

	if isTouchOnly then
		items.SettingsButton.Instance.Position = UDim2.fromOffset(vorelis.WindowWidth - 90, 15)

		local closeButton, closeHitbox = createHeaderButton(vorelis.WindowWidth - 50, "10747384394")

		items.CloseButton = closeButton
		items.CloseHit = closeHitbox
		items.CloseHit:Connect("MouseButton1Down", function()
			window:SetOpen(false)
		end)
	end

	items.Changer = createFrame({
		Parent = items.MainFrame.Instance,
		Visible = false,
		Pos = UDim2.fromOffset(270, 15),
		Size = UDim2.fromOffset(190, 35),
		Color = "Selected",
		Round = 12,
		Z = 3
	})
	items.ChangerName = createText({
		Parent = items.Changer.Instance,
		Text = "...",
		Pos = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -46, 1, 0),
		Color = "DimText",
		Truncate = true,
		Z = 4
	})
	items.ChangerArrow = createImage({
		Parent = items.Changer.Instance,
		Icon = "115907894584787",
		Pos = UDim2.new(1, -26, 0, 13),
		Size = UDim2.fromOffset(13, 9),
		Color = "DimText",
		Z = 4
	})
	items.ChangerHit = createHitbox(items.Changer.Instance, 5)
	items.TabInfo = createText({
		Parent = items.MainFrame.Instance,
		Text = "",
		TextSize = 15,
		Pos = UDim2.fromOffset(225, 60),
		Size = UDim2.fromOffset(240, 18),
		Z = 3
	})
	items.HeaderArrow = createImage({
		Parent = items.MainFrame.Instance,
		Icon = "115907894584787",
		Rotation = 270,
		Pos = UDim2.fromOffset(280, 65),
		Size = UDim2.fromOffset(11, 8),
		Color = "DimText",
		Z = 3
	})
	items.SubInfo = createText({
		Parent = items.MainFrame.Instance,
		Text = "",
		TextSize = 15,
		Pos = UDim2.fromOffset(300, 60),
		Size = UDim2.fromOffset(240, 18),
		Color = "DimText",
		Z = 3
	})
	items.ContentArea = createFrame({
		Parent = items.MainFrame.Instance,
		Transparency = 1,
		Clips = true,
		Pos = UDim2.fromOffset(vorelis.SidebarWidth, 84),
		Size = UDim2.fromOffset(contentWidth, contentHeight),
		Z = 2
	})
	vorelis:MakeDraggable(items.MainFrame.Instance)
	table.insert(vorelis.Windows, window)

	local introTime = 0

	local function layoutBreadcrumb()
		local X = items.TabInfo.Instance.TextBounds.X / vorelis:GetScreenScale()

		items.HeaderArrow.Instance.Position = UDim2.fromOffset(225 + X + 12, 65)
		items.SubInfo.Instance.Position = UDim2.fromOffset(225 + X + 32, 60)
	end

	vorelis:Connect(items.TabInfo.Instance:GetPropertyChangedSignal("TextBounds"), function()
		if os.clock() - introTime > 0.6 then
			layoutBreadcrumb()
		end
	end)
	window.UpdateHeader = function(self, animate)
		items.TabInfo.Instance.Text = window.SelectedTab and window.SelectedTab.Name or ""
		items.SubInfo.Instance.Text = window.CurrentSub and window.CurrentSub.Name or ""
		items.ChangerName.Instance.Text = window.CurrentSub and window.CurrentSub.Name or "..."

		if not animate then
			layoutBreadcrumb()

			return
		end

		introTime = os.clock()
		vorelis:StampResting(items.TabInfo.Instance, "TextTransparency", 0)
		vorelis:StampResting(items.SubInfo.Instance, "TextTransparency", 0)
		vorelis:StampResting(items.HeaderArrow.Instance, "ImageTransparency", 0)
		items.TabInfo.Instance.TextTransparency = 1
		items.SubInfo.Instance.TextTransparency = 1
		items.HeaderArrow.Instance.ImageTransparency = 1
		task.delay(0.05, function()
			layoutBreadcrumb()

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
	local openInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local closeInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local ghost

	local function createGhost()
		local main = items.MainFrame.Instance
		local holder = vorelis.Holder.Instance
		local screenScale = vorelis:GetScreenScale()
		local minimum = main.AbsolutePosition
		local maximum = minimum + main.AbsoluteSize

		for _, child in main:GetChildren() do
			for _, object in { child, table.unpack(child:GetChildren()) } do
				if object:IsA("GuiObject") and object.Visible then
					minimum = minimum:Min(object.AbsolutePosition)
					maximum = maximum:Max(object.AbsolutePosition + object.AbsoluteSize)
				end
			end
		end

		local size = maximum - minimum
		local corner = minimum - holder.AbsolutePosition - Vector2.new(2, 2)

		corner = Vector2.new(math.floor(corner.X), math.floor(corner.Y))
		size += Vector2.new(5, 5)

		local gui = Instance.new("ScreenGui")

		gui.Name = "\0"
		gui.IgnoreGuiInset = holder.IgnoreGuiInset
		gui.DisplayOrder = holder.DisplayOrder
		gui.ResetOnSpawn = false
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

		local group = Instance.new("CanvasGroup")

		group.BackgroundTransparency = 1
		group.BorderSizePixel = 0
		group.Position = UDim2.fromOffset(corner.X, corner.Y)
		group.Size = UDim2.fromOffset(size.X, size.Y)
		group.Parent = gui

		local content = Instance.new("Frame")

		content.BackgroundTransparency = 1
		content.Position = UDim2.fromOffset(-corner.X, -corner.Y)
		content.Size = UDim2.fromOffset(holder.AbsoluteSize.X, holder.AbsoluteSize.Y)
		content.Parent = group

		if screenScale ~= 1 then
			local contentScale = Instance.new("UIScale")

			contentScale.Scale = screenScale
			contentScale.Parent = content
		end

		local copy = main:Clone()

		copy.Visible = true
		copy.Parent = content
		gui.Parent = holder.Parent

		return { Gui = gui, Group = group }
	end

	window.SetOpen = function(self, open)
		if window.IsOpen == open then
			return
		end

		window.IsOpen = open

		if not ghost then
			ghost = createGhost()
			ghost.Group.GroupTransparency = open and 1 or 0
		end

		if not open then
			vorelis:CloseAllPopups()
			items.MainFrame.Instance.Visible = false
		end

		local current = ghost
		local tweenInfo = open and openInfo or closeInfo
		local tween = TweenService:Create(current.Group, tweenInfo, {
			GroupTransparency = open and 0 or 1
		})

		tween.Completed:Connect(function(state)
			if state ~= Enum.PlaybackState.Completed or ghost ~= current or window.IsOpen ~= open then
				return
			end

			items.MainFrame.Instance.Visible = open
			current.Gui:Destroy()
			ghost = nil
		end)
		tween:Play()
	end
	vorelis:Connect(UserInputService.InputBegan, function(input, processed)
		if processed then
			return
		end

		if UserInputService:GetFocusedTextBox() then
			return
		end

		if input.KeyCode == vorelis.MenuKeybind and not vorelis.ListeningMenuKey then
			window:SetOpen(not window.IsOpen)
		end
	end)

	if isTouchOnly then
		local function getTogglePosition()
			local viewport = workspace.CurrentCamera.ViewportSize / vorelis:GetScreenScale()
			local x = math.clamp(viewport.X * 0.62 - 22, 0, viewport.X - 44)
			local y = math.clamp(viewport.Y * 0.46 - 22, 0, viewport.Y - 44)

			return UDim2.fromOffset(x, y)
		end

		local toggleButton = vorelis:Create("ImageButton", {
			Parent = vorelis.Holder.Instance,
			Name = "\0",
			AutoButtonColor = false,
			Position = getTogglePosition(),
			Size = UDim2.fromOffset(44, 44),
			ZIndex = 95,
			BorderSizePixel = 0,
			BackgroundColor3 = vorelis.Theme.Background
		}):AddToTheme({
			BackgroundColor3 = "Background"
		})

		addCorner(toggleButton)
		vorelis:Create("UIStroke", {
			Parent = toggleButton.Instance,
			Color = vorelis.Theme.Line,
			Thickness = 1
		}):AddToTheme({
			Color = "Line"
		})
		createImage({
			Parent = toggleButton.Instance,
			Icon = "menu",
			Anchor = Vector2.new(0.5, 0.5),
			Pos = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			Color = "Accent",
			Z = 96
		})
		toggleButton:Connect("MouseButton1Click", function()
			window:SetOpen(not window.IsOpen)
		end)
		vorelis:MakeDraggable(toggleButton.Instance)
	end

	local resultsFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(380, 45),
		Color = "Section",
		Round = 8,
		Z = 60
	})
	local resultsScroll = createScroll({
		Parent = resultsFrame.Instance,
		AutoCanvas = true,
		Bar = 4,
		Pos = UDim2.fromOffset(0, 4),
		Size = UDim2.new(1, -6, 1, -8),
		Z = 61
	})

	vorelis:Create("UIListLayout", {
		Parent = resultsScroll.Instance,
		SortOrder = Enum.SortOrder.LayoutOrder
	})

	local searchPopup = createPopup(resultsFrame, 60, function(offsetY)
		local screenScale = vorelis:GetScreenScale()
		local Instance_ = items.SearchBar.Instance

		return UDim2.fromOffset((Instance_.AbsolutePosition.X + Instance_.AbsoluteSize.X) / screenScale + (offsetY or 0) + 2, (Instance_.AbsolutePosition.Y + Y) / screenScale)
	end, function()
		return items.SearchBar.Instance
	end)
	local dimOverlay = createFrame({
		Parent = resultsFrame.Instance,
		RawColor = Color3.new(0, 0, 0),
		Transparency = 1,
		Visible = false,
		Size = UDim2.new(1, 0, 1, 0),
		Round = 8,
		Z = 69
	})

	vorelis:StampResting(dimOverlay.Instance, "BackgroundTransparency", 1)
	searchPopup.OnChildState = function()
		if hasOpenChild(searchPopup) then
			vorelis:StampResting(dimOverlay.Instance, "BackgroundTransparency", 0.5)
			dimOverlay.Instance.Visible = true
			vorelis:Tween({
				BackgroundTransparency = 0.5
			}, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), dimOverlay.Instance)
		else
			vorelis:StampResting(dimOverlay.Instance, "BackgroundTransparency", 1)
			vorelis:Tween({
				BackgroundTransparency = 1
			}, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), dimOverlay.Instance)
			task.delay(0.28, function()
				if not hasOpenChild(searchPopup) then
					dimOverlay.Instance.Visible = false
				end
			end)
		end
	end

	local resultRows = {}

	local function updateResults(query)
		for _, v in resultRows, nil, nil do
			v.Instance:Destroy()
		end

		resultRows = {}

		local matches = {}

		for _, v in vorelis.SearchIndex, nil, nil do
			if string.find(string.lower(v.Name), query, 1, true) or v.SectionName and string.find(string.lower(v.SectionName), query, 1, true) then
				table.insert(matches, v)
			end
		end

		local totalHeight = 0

		for k, v in matches, nil, nil do
			local rowHeight = (v.Kind == "Slider" or v.Kind == "RangeSlider") and 48 or 37

			totalHeight += rowHeight

			local resultRow = createFrame({
				Parent = resultsScroll.Instance,
				Transparency = 1,
				Size = UDim2.new(1, 0, 0, rowHeight),
				Z = 62
			})

			resultRow.Instance.LayoutOrder = k

			if k > 1 then
				createFrame({
					Parent = resultRow.Instance,
					Pos = UDim2.fromOffset(15, 0),
					Size = UDim2.new(1, -30, 0, 1),
					Color = "Line",
					Z = 63
				})
			end

			createText({
				Parent = resultRow.Instance,
				Text = v.Name,
				Pos = UDim2.fromOffset(15, 0),
				Size = UDim2.new(1, -150, 1, 0),
				Truncate = true,
				Z = 63
			})

			local checkbox
			local minBox
			local maxBox

			if v.Kind == "Toggle" then
				checkbox = createCheckbox(resultRow.Instance, UDim2.new(1, -32, 0, 10), 63)
				checkbox:SetVisual(v.Ref.Value, true)
			elseif v.Kind == "Slider" or v.Kind == "RangeSlider" then
				local isRange = v.Kind == "RangeSlider"
				local trackHolder = createFrame({
					Parent = resultRow.Instance,
					Pos = UDim2.new(1, -125, 0, 30),
					Size = UDim2.fromOffset(110, 7),
					Color = "Element",
					Round = true,
					Z = 63
				})
				local fill = createFrame({
					Parent = trackHolder.Instance,
					Size = UDim2.fromOffset(4, 7),
					Round = true,
					Z = 64
				})

				vorelis:RegisterGradient(vorelis:Create("UIGradient", {
					Parent = fill.Instance
				}).Instance)

				if isRange then
					fill.Instance.Position = UDim2.fromOffset(0, 0)
				end

				local _, minKnobLabel, showMinBubble = createSliderKnob(fill.Instance, UDim2.new(0, 0, 0.5, 0), 63)
				local _, maxKnobLabel, showMaxBubble = createSliderKnob(fill.Instance, UDim2.new(1, 0, 0.5, 0), 63)

				local function refreshSlider(instant)
					local span = math.max(v.Ref.MaxValue - v.Ref.MinValue, 0.0001)
					local tweenInfo = instant and TweenInfo.new(0) or nil

					if isRange then
						local minFraction = (v.Ref.Min - v.Ref.MinValue) / span
						local maxFraction = (v.Ref.Max - v.Ref.MinValue) / span

						vorelis:Tween({
							Position = UDim2.fromOffset(minFraction * 110, 0),
							Size = UDim2.fromOffset(math.max((maxFraction - minFraction) * 110, 2), 7)
						}, tweenInfo, fill.Instance)
						minKnobLabel.Instance.Text = tostring(v.Ref.Min)
						maxKnobLabel.Instance.Text = tostring(v.Ref.Max)
					else
						vorelis:Tween({
							Size = UDim2.fromOffset(math.max((v.Ref.Value - v.Ref.MinValue) / span * 110, 4), 7)
						}, tweenInfo, fill.Instance)
						maxKnobLabel.Instance.Text = tostring(v.Ref.Value)
					end
				end

				refreshSlider(true)

				local dragging = false
				local activeHandle = "Max"

				local function dragSlider()
					if not trackHolder.Instance.Parent then
						return
					end

					local value = v.Ref.MinValue + (v.Ref.MaxValue - v.Ref.MinValue) * math.clamp(((UserInputService:GetMouseLocation() - Vector2.new(0, Y)).X - trackHolder.Instance.AbsolutePosition.X) / trackHolder.Instance.AbsoluteSize.X, 0, 1)

					if isRange then
						if activeHandle == "Min" then
							v.Ref:Set(value, v.Ref.Max, false, "Min")
						else
							v.Ref:Set(v.Ref.Min, value, false, "Max")
						end
					else
						v.Ref:Set(value)
					end

					refreshSlider()
				end

				vorelis:Connect(vorelis:Create("TextButton", {
					Parent = resultRow.Instance,
					Name = "\0",
					Text = "",
					AutoButtonColor = false,
					BackgroundTransparency = 1,
					Position = UDim2.new(1, -130, 0, 24),
					Size = UDim2.fromOffset(120, 20),
					ZIndex = 70,
					BorderSizePixel = 0
				}).Instance.InputBegan, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						if isRange then
							local fraction = math.clamp(((UserInputService:GetMouseLocation() - Vector2.new(0, Y)).X - trackHolder.Instance.AbsolutePosition.X) / trackHolder.Instance.AbsoluteSize.X, 0, 1)
							local valueSpan = math.max(v.Ref.MaxValue - v.Ref.MinValue, 0.0001)
							local maxPosition = (v.Ref.Max - v.Ref.MinValue) / valueSpan

							activeHandle = math.abs(fraction - (v.Ref.Min - v.Ref.MinValue) / valueSpan) < math.abs(fraction - maxPosition) and "Min" or "Max"

							if activeHandle == "Min" then
								showMinBubble(true)
							else
								showMaxBubble(true)
							end
						else
							activeHandle = "Max"
							showMaxBubble(true)
						end

						dragging = true
						dragSlider()
					end
				end)
				vorelis:Connect(UserInputService.InputChanged, function(input)
					if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
						dragSlider()
					end
				end)
				vorelis:Connect(UserInputService.InputEnded, function(input)
					if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and dragging then
						dragging = false
						showMinBubble(false)
						showMaxBubble(false)
					end
				end)
			elseif v.Kind == "Textbox" then
				local valueInput = createTextBox({
					Parent = createFrame({
						Parent = resultRow.Instance,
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

				vorelis:Connect(valueInput.Instance.FocusLost, function()
					v.Ref:Set(1, valueInput.Instance.Text)
				end)
			elseif v.Kind == "Button" then
				minBox = createFrame({
					Parent = resultRow.Instance,
					Pos = UDim2.new(1, -130, 0, 6),
					Size = UDim2.fromOffset(115, 26),
					Clips = true,
					Color = "Element",
					Round = 5,
					Z = 63
				})
				createText({
					Parent = minBox.Instance,
					Text = "Press",
					TextSize = 13,
					Size = UDim2.new(1, 0, 1, 0),
					Align = Enum.TextXAlignment.Center,
					Z = 64
				})
			elseif v.Kind == "Dropdown" then
				maxBox = createFrame({
					Parent = resultRow.Instance,
					Pos = UDim2.new(1, -145, 0, 6),
					Size = UDim2.fromOffset(130, 26),
					Color = "Element",
					Round = 5,
					Clips = true,
					Z = 63
				})

				local valueText = createText({
					Parent = maxBox.Instance,
					Text = "None",
					TextSize = 13,
					Pos = UDim2.fromOffset(8, 0),
					Size = UDim2.new(1, -28, 1, 0),
					Truncate = true,
					Z = 64
				})

				createImage({
					Parent = maxBox.Instance,
					Icon = "115907894584787",
					Pos = UDim2.new(1, -19, 0, 9),
					Size = UDim2.fromOffset(11, 8),
					Color = "DimText",
					Z = 64
				})

				if v.Ref.Multi then
					valueText.Instance.Text = #v.Ref.Value > 0 and table.concat(v.Ref.Value, ", ") or "None"
				else
					valueText.Instance.Text = v.Ref.Value ~= nil and tostring(v.Ref.Value) or "None"
				end

				v.Ref.SearchMini = valueText.Instance
			elseif v.Kind == "Colorpicker" then
				createSwatch(resultRow.Instance, UDim2.new(1, -35, 0, 9), 63):SetColor(v.Ref.Value, v.Ref.Alpha)
			else
				createText({
					Parent = resultRow.Instance,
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

			createHitbox(resultRow.Instance, 65):Connect("MouseButton1Down", function()
				if v.Kind == "Toggle" then
					v.Ref:Set(not v.Ref.Value)
					checkbox:SetVisual(v.Ref.Value)
				elseif v.Kind == "Button" then
					ripple(minBox.Instance)
					v.Ref:Press()
				else
					if v.Kind == "Slider" or v.Kind == "RangeSlider" or v.Kind == "Textbox" then
						return
					end

					if v.Kind == "Dropdown" then
						v.Ref.Popup.Host = searchPopup
						v.Ref.Popup.AnchorOverride = maxBox.Instance
						v.Ref.Popup:SetOpen(not v.Ref.Popup.IsOpen)
					elseif v.Kind == "Colorpicker" then
						v.Ref.Popup.Host = searchPopup
						v.Ref.Popup.AnchorOverride = resultRow.Instance
						v.Ref.Popup:SetOpen(not v.Ref.Popup.IsOpen)
					else
						v.SubSection.Tab:Select()
						v.SubSection.Tab:ShowSub(v.SubSection)
						searchPopup:SetOpen(false)
						items.SearchInput.Instance.Text = ""
					end
				end
			end)
			table.insert(resultRows, resultRow)
		end

		if #matches == 0 then
			totalHeight = 37

			local emptyLabel = createText({
				Parent = resultsScroll.Instance,
				Text = "No results",
				Size = UDim2.new(1, 0, 0, 37),
				Align = Enum.TextXAlignment.Center,
				Color = "DimText",
				Z = 62
			})

			table.insert(resultRows, emptyLabel)
		end

		vorelis:Tween({
			Size = UDim2.fromOffset(380, math.clamp(totalHeight, 37, 260) + 8)
		}, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), resultsFrame.Instance)
	end

	vorelis:Connect(items.SearchInput.Instance:GetPropertyChangedSignal("Text"), function()
		local query = string.lower(items.SearchInput.Instance.Text)

		if query ~= "" then
			updateResults(query)
			searchPopup:SetOpen(true)

			return
		end

		searchPopup:SetOpen(false)
	end)

	local configsFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(230, 153),
		Color = "Section",
		Round = 10,
		Z = 45
	})
	local configsPopup = createPopup(configsFrame, 45, function(offsetY)
		return getPositionBelow(function()
			return items.ConfigsButton.Instance
		end, offsetY)
	end, function()
		return items.ConfigsButton.Instance
	end)
	local configRows = {}
	local presetsButton = createFrame({
		Parent = configsFrame.Instance,
		Pos = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(90, 30),
		Color = "Element",
		Round = 5,
		Z = 46
	})

	createImage({
		Parent = presetsButton.Instance,
		Icon = "88303705242749",
		Pos = UDim2.fromOffset(7, 9),
		Size = UDim2.fromOffset(16, 12),
		Color = "DimText",
		Z = 47
	})
	createText({
		Parent = presetsButton.Instance,
		Text = "Presets",
		TextSize = 13,
		Pos = UDim2.fromOffset(28, 0),
		Size = UDim2.fromOffset(58, 30),
		Z = 47
	})

	local presetsHitbox = createHitbox(presetsButton.Instance, 48)
	local addButton = createFrame({
		Parent = configsFrame.Instance,
		Clips = true,
		Pos = UDim2.fromOffset(190, 10),
		Size = UDim2.fromOffset(30, 30),
		Color = "Element",
		Round = 5,
		Z = 46
	})

	createImage({
		Parent = addButton.Instance,
		Icon = "10734924532",
		Anchor = Vector2.new(0.5, 0.5),
		Pos = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		Color = "Text",
		Z = 48
	})

	local addHitbox = createHitbox(addButton.Instance, 49)

	createFrame({
		Parent = configsFrame.Instance,
		Pos = UDim2.fromOffset(10, 50),
		Size = UDim2.fromOffset(210, 1),
		Color = "Line",
		Z = 46
	})

	local searchBox = createFrame({
		Parent = configsFrame.Instance,
		Pos = UDim2.fromOffset(10, 60),
		Size = UDim2.fromOffset(175, 35),
		Color = "Element",
		Round = 6,
		Clips = true,
		Z = 46
	})

	createImage({
		Parent = searchBox.Instance,
		Icon = "10734943674",
		Pos = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(14, 14),
		Color = "DimText",
		Z = 47
	})

	local searchInput = createTextBox({
		Parent = searchBox.Instance,
		Placeholder = "Search",
		Pos = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Z = 47
	})

	createImage({
		Parent = configsFrame.Instance,
		Icon = "10734965287",
		Pos = UDim2.fromOffset(193, 68),
		Size = UDim2.fromOffset(20, 20),
		Color = "DimText",
		Z = 46
	})

	local configScroll = createScroll({
		Parent = configsFrame.Instance,
		AutoCanvas = true,
		Pos = UDim2.fromOffset(0, 105),
		Size = UDim2.new(1, 0, 1, -113),
		Z = 46
	})

	vorelis:Create("UIListLayout", {
		Parent = configScroll.Instance,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8)
	})
	vorelis:Create("UIPadding", {
		Parent = configScroll.Instance,
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 6)
	})

	local function resizeConfigs()
		local size = UDim2.fromOffset(230, 105 + math.clamp(#configRows * 38 + 8, 46, 202))

		if configsPopup.IsOpen then
			vorelis:Tween({
				Size = size
			}, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), configsFrame.Instance)
		else
			configsFrame.Instance.Size = size
		end
	end
	local function highlightSelected()
		for _, v in configRows, nil, nil do
			local transparency = v.Name == vorelis.SelectedConfig and 0 or 1

			vorelis:StampResting(v.Stroke.Instance, "Transparency", transparency)
			vorelis:Tween({
				Transparency = transparency
			}, nil, v.Stroke.Instance)
		end
	end
	local function filterConfigs()
		local query = string.lower(searchInput.Instance.Text)

		for _, v in configRows, nil, nil do
			v.Row.Instance.Visible = query == "" or string.find(string.lower(v.Name), query, 1, true) ~= nil
		end
	end

	vorelis:Connect(searchInput.Instance:GetPropertyChangedSignal("Text"), filterConfigs)

	local menuTarget
	local reloadConfigs
	local configMenu = createContextMenu({
		{
			Icon = "10734933222",
			Text = "Reset all values",
			Callback = function()
				if not menuTarget then
					return
				end

				if vorelis:ConfigExists(menuTarget) then
					vorelis:ApplyConfig(menuTarget)
					vorelis:Notification({
						Name = "Configs",
						Description = "All values reset to \"" .. menuTarget .. "\".",
						Icon = "rotate-ccw"
					})
				end
			end
		},
		{
			Icon = "10723344270",
			Text = "Download",
			Callback = function()
				if not menuTarget then
					return
				end

				vorelis:SaveConfig(menuTarget)
				vorelis:Notification({
					Name = "Configs",
					Description = "Saved current values into \"" .. menuTarget .. "\".",
					Icon = "download"
				})
			end
		},
		{
			Icon = "10747362241",
			Text = "Delete config",
			Red = true,
			Callback = function()
				if not menuTarget then
					return
				end

				vorelis:DeleteConfig(menuTarget)

				vorelis:Notification({
					Name = "Configs",
					Description = "Deleted \"" .. menuTarget .. "\".",
					Icon = "trash-2"
				})
				reloadConfigs()
			end
		}
	}, 55)

	configMenu.Host = configsPopup

	local createFrameBox = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(220, 98),
		Color = "Section",
		Round = 10,
		Z = 55
	})
	local createPopupMenu = createPopup(createFrameBox, 55, function(offsetX)
		local function getAnchorFrame()
			return addButton.Instance
		end

		return getPositionRight(getAnchorFrame, offsetX)
	end, function()
		return addButton.Instance
	end)

	createPopupMenu.Host = configsPopup

	local nameBox = createFrame({
		Parent = createFrameBox.Instance,
		Pos = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(200, 32),
		Color = "Element",
		Round = 6,
		Clips = true,
		Z = 56
	})

	createImage({
		Parent = nameBox.Instance,
		Icon = "circle-plus",
		Pos = UDim2.fromOffset(10, 9),
		Size = UDim2.fromOffset(14, 14),
		Color = "DimText",
		Z = 57
	})

	local nameInput = createTextBox({
		Parent = nameBox.Instance,
		Placeholder = "Create a new config...",
		Pos = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -38, 1, 0),
		Z = 57
	})

	createFrame({
		Parent = createFrameBox.Instance,
		Pos = UDim2.fromOffset(10, 50),
		Size = UDim2.fromOffset(200, 1),
		Color = "Line",
		Z = 56
	})

	local createButtonBox = createFrame({
		Parent = createFrameBox.Instance,
		Pos = UDim2.fromOffset(10, 58),
		Size = UDim2.fromOffset(200, 30),
		Color = "Accent",
		Round = 6,
		Clips = true,
		Z = 56
	})
	local createLabelText = createText({
		Parent = createButtonBox.Instance,
		Text = "Create",
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Z = 57
	})

	createLabelText:ChangeItemTheme({
		TextColor3 = function()
			return Color3.new(0, 0, 0)
		end
	})
	createLabelText.Instance.TextColor3 = Color3.new(0, 0, 0)
	createHitbox(createButtonBox.Instance, 58):Connect("MouseButton1Down", function()
		ripple(createButtonBox.Instance)

		local configName = string.gsub(nameInput.Instance.Text, "[^%w _%-]", "")

		if configName == "" then
			vorelis:Notification({
				Name = "Configs",
				Description = "Enter a config name first.",
				Icon = "alert-triangle"
			})

			return
		end

		if vorelis:ConfigExists(configName) then
			vorelis:Notification({
				Name = "Configs",
				Description = "\"" .. configName .. "\" already exists.",
				Icon = "alert-triangle"
			})

			return
		end

		writefile(vorelis:ConfigPath(configName), vorelis:GetConfig())
		nameInput.Instance.Text = ""
		reloadConfigs()
		vorelis:Notification({
			Name = "Configs",
			Description = "Created \"" .. configName .. "\".",
			Icon = "plus"
		})
	end)
	addHitbox:Connect("MouseButton1Down", function()
		createPopupMenu:SetOpen(not createPopupMenu.IsOpen)
	end)

	local function addConfigRow(configName)
		local configRow = createFrame({
			Parent = configScroll.Instance,
			Size = UDim2.fromOffset(210, 30),
			Color = "Element",
			Round = 5,
			Z = 47
		})
		local rowStroke = vorelis:Create("UIStroke", {
			Parent = configRow.Instance,
			Color = vorelis.Theme.Accent,
			Thickness = 1,
			Transparency = 1
		}):AddToTheme({
			Color = "Accent"
		})

		vorelis:StampResting(rowStroke.Instance, "Transparency", 1)
		createText({
			Parent = configRow.Instance,
			Text = configName,
			Pos = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -44, 1, 0),
			Truncate = true,
			Z = 48
		})

		local rowHitbox = createHitbox(configRow.Instance, 49)
		local moreButton = vorelis:Create("TextButton", {
			Parent = configRow.Instance,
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

		rowHitbox:Connect("MouseButton1Down", function()
			if not vorelis:ConfigExists(configName) then
				return
			end

			vorelis.SelectedConfig = configName
			highlightSelected()
			vorelis:ApplyConfig(configName)
			vorelis:Notification({
				Name = "Configs",
				Description = "Loaded \"" .. configName .. "\".",
				Icon = "check"
			})
		end)
		moreButton:Connect("MouseButton1Down", function()
			menuTarget = configName
			configMenu.Anchor = moreButton.Instance
			configMenu:SetOpen(true)
		end)
		table.insert(configRows, {
			Name = configName,
			Row = configRow,
			Stroke = rowStroke
		})
	end

	reloadConfigs = function()
		for _, v in configRows, nil, nil do
			v.Row.Instance:Destroy()
		end

		configRows = {}

		for _, name in vorelis:ListConfigs() do
			addConfigRow(name)
		end

		highlightSelected()
		filterConfigs()
		resizeConfigs()
	end

	local presetList = createOptionList(function()
		return presetsButton.Instance
	end, 55, function(offsetX)
		local screenScale = vorelis:GetScreenScale()
		local Instance_ = configsFrame.Instance

		return UDim2.fromOffset((Instance_.AbsolutePosition.X + Instance_.AbsoluteSize.X) / screenScale + 6 + (offsetX or 0), (presetsButton.Instance.AbsolutePosition.Y + Y) / screenScale)
	end)

	presetList.Host = configsPopup
	presetList.FixedWidth = 140

	for _, v in vorelis.PresetList, nil, nil do
		local presetRow = presetList:AddRow(v)

		presetRow.Preset = v
		presetRow:Set(v == vorelis.PresetName, true)
	end

	vorelis:OnPresetChanged(function(name)
		for _, row in presetList.Order, nil, nil do
			row:Set(row.Preset == name)
		end
	end)

	presetList.OnPick = function(row)
		vorelis:SetPreset(row.Preset)
	end
	presetsHitbox:Connect("MouseButton1Down", function()
		presetList:SetOpen(not presetList.IsOpen)
	end)
	items.ConfigsHit:Connect("MouseButton1Down", function()
		if not configsPopup.IsOpen then
			reloadConfigs()
		end

		configsPopup:SetOpen(not configsPopup.IsOpen)
	end)

	local subList = createOptionList(function()
		return items.Changer.Instance
	end, 40)

	subList.OnState = function(open)
		vorelis:Tween({
			Rotation = open and 180 or 0
		}, nil, items.ChangerArrow.Instance)
	end
	subList.OnPick = function(row)
		subList:SetOpen(false)

		if window.SelectedTab and row.Sub then
			window.SelectedTab:ShowSub(row.Sub)
		end
	end
	items.ChangerHit:Connect("MouseButton1Down", function()
		if not subList.IsOpen then
			if window.SelectedTab then
				subList:Clear()

				for _, v in window.SelectedTab.SubSections, nil, nil do
					local subRow = subList:AddRow(v.Name)

					subRow.Sub = v
					subRow:Set(v == window.CurrentSub, true)
				end
			end
		end

		subList:SetOpen(not subList.IsOpen)
	end)

	local settingsFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(220, 240),
		Color = "Section",
		Round = 10,
		Z = 45
	})
	local settingsFlipped = false

	local function getSettingsSubPlacement(height)
		local screenScale = vorelis:GetScreenScale()
		local menu = settingsFrame.Instance
		local top = (menu.AbsolutePosition.Y + Y) / screenScale
		local bottom = top + menu.AbsoluteSize.Y / screenScale + 6
		local above = bottom + height > vorelis.Holder.Instance.AbsoluteSize.Y / screenScale

		if above then
			bottom = top - 6 - height
		end

		return UDim2.fromOffset(menu.AbsolutePosition.X / screenScale, bottom), above
	end

	local function createArrowState(arrow, getHeight)
		return function(open)
			local rotation = 270

			if open then
				local _, above = getSettingsSubPlacement(getHeight())

				rotation = above and 180 or 360
			end

			vorelis:Tween({
				Rotation = rotation
			}, nil, arrow.Instance)
		end
	end
	local settingsPopup = createPopup(settingsFrame, 45, function()
		local screenScale = vorelis:GetScreenScale()
		local main = items.MainFrame.Instance
		local gap = vorelis.SidePanelGap
		local left = main.AbsolutePosition.X / screenScale
		local panel = window.SidePanel
		local panelSpace = panel and vorelis.SidePanelWidth * main.AbsoluteSize.X / vorelis.WindowWidth / screenScale or 0
		local x = left + main.AbsoluteSize.X / screenScale + gap

		if panel and panel.Side == 1 then
			x += panelSpace
		end

		local screenWidth = vorelis.Holder.Instance.AbsoluteSize.X / screenScale
		local leftRoom = left - gap - (panel and panel.Side == -1 and panelSpace or 0)

		settingsFlipped = x + 220 > screenWidth

		if settingsFlipped then
			x = left - gap - 220

			if panel and panel.Side == -1 then
				x -= panelSpace
			end

			x = math.max(0, x)
		end

		return UDim2.fromOffset(x, (main.AbsolutePosition.Y + Y) / screenScale)
	end, function()
		return items.SettingsButton.Instance
	end)

	settingsPopup.Emerge = function()
		return settingsFlipped and 1 or -1
	end

	local avatar = vorelis:Create("ImageLabel", {
		Parent = settingsFrame.Instance,
		Name = "\0",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(35, 35),
		ZIndex = 46,
		BorderSizePixel = 0,
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=48&h=48"
	})

	addCorner(avatar)
	vorelis:Thread(function()
		pcall(function()
			ContentProvider:PreloadAsync({ avatar.Instance })
		end)
	end)
	local displayNameLabel = createText({
		Parent = settingsFrame.Instance,
		Text = LocalPlayer.DisplayName,
		Pos = UDim2.fromOffset(58, 13),
		Size = UDim2.fromOffset(150, 16),
		Truncate = true,
		Z = 46
	})
	local userNameLabel = createText({
		Parent = settingsFrame.Instance,
		Text = "@" .. LocalPlayer.Name,
		TextSize = 12,
		Pos = UDim2.fromOffset(58, 31),
		Size = UDim2.fromOffset(150, 14),
		Color = "DimText",
		Truncate = true,
		Z = 46
	})
	createFrame({
		Parent = settingsFrame.Instance,
		Pos = UDim2.fromOffset(10, 58),
		Size = UDim2.fromOffset(200, 1),
		Color = "Line",
		Z = 46
	})

	createText({
		Parent = settingsFrame.Instance,
		Text = "Settings",
		Pos = UDim2.fromOffset(12, 66),
		Size = UDim2.fromOffset(196, 18),
		Color = "DimText",
		Z = 46
	})

	local function createSettingRow(positionY, iconName, label)
		local settingRow = createFrame({
			Parent = settingsFrame.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(10, positionY),
			Size = UDim2.fromOffset(200, 34),
			Z = 46
		})

		createImage({
			Parent = settingRow.Instance,
			Icon = iconName,
			Pos = UDim2.fromOffset(2, 9),
			Size = UDim2.fromOffset(16, 16),
			Color = "Text",
			Z = 47
		})
		createText({
			Parent = settingRow.Instance,
			Text = label,
			Pos = UDim2.fromOffset(30, 0),
			Size = UDim2.fromOffset(140, 34),
			Z = 47
		})

		local arrow = createImage({
			Parent = settingRow.Instance,
			Icon = "115907894584787",
			Rotation = 270,
			Pos = UDim2.new(1, -18, 0, 13),
			Size = UDim2.fromOffset(13, 9),
			Color = "Text",
			Z = 47
		})

		return settingRow, arrow
	end

	local scaleRow, scaleArrow = createSettingRow(88, "move", "Scale")
	local scaleHitbox = createHitbox(scaleRow.Instance, 48)
	local scaleList

	scaleList = createOptionList(function()
		return scaleRow.Instance
	end, 55, function()
		return (getSettingsSubPlacement(math.min(#scaleList.Order * 30, 150) + 12))
	end)

	scaleList.Host = settingsPopup
	scaleList.FixedWidth = 220
	scaleList.OnState = createArrowState(scaleArrow, function()
		return math.min(#scaleList.Order * 30, 150) + 12
	end)

	local scaleValues = {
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
		scaleList:AddRow(v):Set(v == "100%", true)
	end

	scaleList.OnPick = function(row)
		for _, v in scaleList.Order, nil, nil do
			v:Set(v == row, true)
		end

		vorelis:SetUIScale(scaleValues[row.Name] or 1)
	end
	scaleHitbox:Connect("MouseButton1Down", function()
		scaleList:SetOpen(not scaleList.IsOpen)
	end)

	local styleRow, styleArrow = createSettingRow(124, "sliders-horizontal", "Menu style")
	local styleHitbox = createHitbox(styleRow.Instance, 48)
	local styleList

	styleList = createOptionList(function()
		return styleRow.Instance
	end, 55, function()
		return (getSettingsSubPlacement(math.min(#styleList.Order * 30, 150) + 12))
	end)

	styleList.Host = settingsPopup
	styleList.FixedWidth = 220
	styleList.OnState = createArrowState(styleArrow, function()
		return math.min(#styleList.Order * 30, 150) + 12
	end)

	for _, v in vorelis.PresetList, nil, nil do
		local row = styleList:AddRow(v)

		row.Preset = v
		row:Set(v == vorelis.PresetName, true)
	end

	vorelis:OnPresetChanged(function(name)
		for _, row in styleList.Order, nil, nil do
			row:Set(row.Preset == name)
		end
	end)

	styleList.OnPick = function(row)
		vorelis:SetPreset(row.Preset)
	end
	styleHitbox:Connect("MouseButton1Down", function()
		styleList:SetOpen(not styleList.IsOpen)
	end)

	local menuKeyRow, menuKeyArrow = createSettingRow(160, "keyboard", "Menu keybind")

	menuKeyArrow.Instance.Visible = false

	local menuKeyBadge = createFrame({
		Parent = menuKeyRow.Instance,
		Anchor = Vector2.new(1, 0.5),
		Pos = UDim2.new(1, -2, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		Color = "Element",
		Round = 6,
		Z = 47
	})
	local menuKeyLabel = createText({
		Parent = menuKeyBadge.Instance,
		Text = "",
		TextSize = 12,
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Truncate = true,
		Z = 48
	})

	local function updateMenuKey()
		local name = vorelis.ListeningMenuKey and "..." or vorelis.MenuKeybind.Name
		local width = math.clamp(math.ceil(getTextBounds(name, 12, 200, vorelis.Font).X) + 16, 32, 90)

		menuKeyLabel.Instance.Text = name
		menuKeyBadge.Instance.Size = UDim2.fromOffset(width, 22)
	end

	updateMenuKey()
	createHitbox(menuKeyRow.Instance, 49):Connect("MouseButton1Down", function()
		vorelis.ListeningMenuKey = true
		updateMenuKey()
	end)
	vorelis:Connect(UserInputService.InputBegan, function(input)
		if not vorelis.ListeningMenuKey or input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end

		if input.KeyCode ~= Enum.KeyCode.Escape then
			vorelis.MenuKeybind = input.KeyCode
		end

		task.defer(function()
			vorelis.ListeningMenuKey = false
			updateMenuKey()
		end)
	end)
	settingsPopup.OnState = function(open)
		if not open then
			vorelis.ListeningMenuKey = false
		end

		updateMenuKey()
	end

	local displayRow, displayArrow = createSettingRow(196, "eye", "Display")
	local displayFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(220, 130),
		Color = "Section",
		Round = 10,
		Z = 55
	})
	local displayPopup = createPopup(displayFrame, 55, function()
		return (getSettingsSubPlacement(130))
	end, function()
		return displayRow.Instance
	end)

	displayPopup.Host = settingsPopup
	displayPopup.OnState = createArrowState(displayArrow, function()
		return 130
	end)
	createHitbox(displayRow.Instance, 48):Connect("MouseButton1Down", function()
		displayPopup:SetOpen(not displayPopup.IsOpen)
	end)

	local function createHideRow(positionY, label, value, onClick)
		local hideRow = createFrame({
			Parent = displayFrame.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(10, positionY),
			Size = UDim2.fromOffset(200, 30),
			Z = 56
		})

		createText({
			Parent = hideRow.Instance,
			Text = label,
			Pos = UDim2.fromOffset(2, 0),
			Size = UDim2.fromOffset(170, 30),
			Z = 57
		})

		local checkbox = createCheckbox(hideRow.Instance, UDim2.new(1, -18, 0, 6), 57)

		checkbox:SetVisual(value, true)
		createHitbox(hideRow.Instance, 58):Connect("MouseButton1Down", function()
			checkbox:SetVisual(onClick())
		end)
	end

	createHideRow(5, "Hide Watermark", vorelis.WatermarkHidden, function()
		vorelis.WatermarkHidden = not vorelis.WatermarkHidden

		if vorelis.WatermarkBar then
			vorelis.WatermarkBar:FadeDescendants(not vorelis.WatermarkHidden)
		end

		return vorelis.WatermarkHidden
	end)
	createHideRow(35, "Hide Notifications", vorelis.NotifsHidden, function()
		vorelis.NotifsHidden = not vorelis.NotifsHidden

		return vorelis.NotifsHidden
	end)
	createHideRow(65, "Hide Keybind List", vorelis.KeybindsHidden, function()
		vorelis.KeybindsHidden = not vorelis.KeybindsHidden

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

		return vorelis.KeybindsHidden
	end)
	createHideRow(95, "Hide Username", vorelis.UsernameHidden, function()
		vorelis.UsernameHidden = not vorelis.UsernameHidden

		local hidden = vorelis.UsernameHidden

		displayNameLabel.Instance.Text = hidden and "Hidden" or LocalPlayer.DisplayName
		userNameLabel.Instance.Text = hidden and "@hidden" or "@" .. LocalPlayer.Name
		avatar.Instance.Image = hidden and "" or "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=48&h=48"
		avatar.Instance.BackgroundTransparency = hidden and 0 or 1
		avatar.Instance.BackgroundColor3 = vorelis.Theme.Element

		return hidden
	end)
	items.SettingsHit:Connect("MouseButton1Down", function()
		settingsPopup:SetOpen(not settingsPopup.IsOpen)
	end)
	window.Watermark = function()
		local bar = createFrame({
			Parent = vorelis.Holder.Instance,
			Anchor = Vector2.new(0.5, 0),
			Pos = UDim2.new(0.5, 0, 0, 12),
			Size = UDim2.fromOffset(0, isTouchOnly and 28 or 34),
			Color = "Background",
			Round = 8,
			Z = 25
		})

		bar.Instance.AutomaticSize = Enum.AutomaticSize.X
		vorelis:Create("UIStroke", {
			Parent = bar.Instance,
			Color = vorelis.Theme.Line,
			Thickness = 1
		}):AddToTheme({
			Color = "Line"
		})
		vorelis:Create("UIPadding", {
			Parent = bar.Instance,
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12)
		})
		vorelis:Create("UIListLayout", {
			Parent = bar.Instance,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10)
		})

		local layoutOrder = 0

		local function nextLayoutOrder()
			layoutOrder += 1

			return layoutOrder
		end

		local barIcon = createImage({
			Parent = bar.Instance,
			Icon = window.Icon,
			Size = UDim2.fromOffset(24, 24),
			Z = 26
		})

		barIcon.Instance.LayoutOrder = nextLayoutOrder()
		vorelis:Thread(function()
			vorelis:UseFallbackIcon(barIcon, window.Icon)
		end)

		local barTitle = createText({
			Parent = bar.Instance,
			Text = window.Name,
			Size = UDim2.new(0, 0, 1, 0),
			Z = 26
		})

		barTitle.Instance.FontFace = vorelis.TitleFont
		barTitle.Instance.AutomaticSize = Enum.AutomaticSize.X
		barTitle.Instance.LayoutOrder = nextLayoutOrder()
		vorelis:Create("UIPadding", {
			Parent = barTitle.Instance,
			PaddingTop = UDim.new(0, 5)
		})
		local function addSeparator()
			createFrame({
				Parent = bar.Instance,
				Size = UDim2.fromOffset(1, 14),
				Color = "Line",
				Z = 26
			}).Instance.LayoutOrder = nextLayoutOrder()
		end
		local function addStat(text)
			local stat = createText({
				Parent = bar.Instance,
				Text = text,
				TextSize = 13,
				Size = UDim2.fromOffset(0, 16),
				Color = "DimText",
				Z = 26
			})

			stat.Instance.AutomaticSize = Enum.AutomaticSize.X
			stat.Instance.LayoutOrder = nextLayoutOrder()

			return stat
		end

		addSeparator()

		local gameLabel = addStat("...")

		addSeparator()

		local fpsLabel = addStat("0 fps")

		addSeparator()

		local pingLabel = addStat("0 ms")

		addSeparator()

		local clockLabel = addStat(os.date("%H:%M:%S"))

		vorelis:Thread(function()
			local productOk, productInfo = pcall(function()
				return MarketplaceService:GetProductInfo(game.PlaceId)
			end)
			local Instance_ = gameLabel.Instance
			local Name = productOk and productInfo.Name

			Instance_.Text = Name or "Unknown"
		end)

		local frameCount = 0

		vorelis:Connect(RunService.RenderStepped, function()
			frameCount += 1
		end)
		vorelis:Thread(function()
			while task.wait(0.5) do
				fpsLabel.Instance.Text = tostring(frameCount * 2) .. " fps"
				frameCount = 0

				local ping = 0

				pcall(function()
					ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
				end)
				pingLabel.Instance.Text = tostring(ping) .. " ms"
				clockLabel.Instance.Text = os.date("%H:%M:%S")
			end
		end)
		bar.Instance.Visible = not vorelis.WatermarkHidden
		vorelis.WatermarkBar = bar
		vorelis:MakeDraggable(bar.Instance)

		return {
			Instance = bar.Instance,
			SetIcon = function(self, icon)
				setIcon(barIcon.Instance, icon)
			end,
			SetName = function(self, name)
				barTitle.Instance.Text = name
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
	window.Tab = function(self, options)
		local config = options or {}
		local selectedTab = {
			Name = config.Name or "Tab",
			Window = window,
			SubSections = {},
			Current = nil,
			Selected = false
		}
		local tabY = 96 + window.TabCount * 38

		window.TabCount += 1

		local tabFrame = createFrame({
			Parent = items.TabsHolder.Instance,
			Visible = window.IntroPlayed,
			Transparency = 1,
			Pos = UDim2.fromOffset(8, tabY),
			Size = UDim2.new(1, -16, 0, 34),
			Color = "Element",
			Round = 12,
			Z = 3
		})

		tabFrame.Instance.BackgroundTransparency = 1

		local tabIcon = createImage({
			Parent = tabFrame.Instance,
			Icon = config.Icon or "box",
			Pos = UDim2.fromOffset(12, 9),
			Size = UDim2.fromOffset(16, 16),
			Color = "DimText",
			Z = 4
		})
		local tabLabel = createText({
			Parent = tabFrame.Instance,
			Text = selectedTab.Name,
			Pos = UDim2.fromOffset(40, 0),
			Size = UDim2.new(1, -48, 1, 0),
			Color = "DimText",
			Truncate = true,
			Z = 4
		})
		local tabHitbox = createHitbox(tabFrame.Instance, 5)

		table.insert(window.SidebarOrder, {
			Object = tabFrame,
			X = 8,
			Y = tabY
		})

		local function setVisuals(selected, instant)
			selectedTab.Selected = selected

			local tweenInfo = instant and TweenInfo.new(0) or nil
			local library = vorelis
			local StampResting = vorelis.StampResting
			local Instance_ = tabFrame.Instance
			local fadeProperty = "BackgroundTransparency"

			local transparency = selected and 0.45 or 1

			StampResting(library, Instance_, fadeProperty, transparency)
			vorelis:Tween({
				BackgroundTransparency = transparency
			}, tweenInfo, tabFrame.Instance)
			tabIcon:ChangeItemTheme({
				ImageColor3 = selected and "Accent" or "DimText"
			})
			tabLabel:ChangeItemTheme({
				TextColor3 = selected and "Text" or "DimText"
			})
			vorelis:Tween({
				TextColor3 = selected and vorelis.Theme.Text or vorelis.Theme.DimText
			}, tweenInfo, tabLabel.Instance)
			vorelis:Tween({
				ImageColor3 = selected and vorelis.Theme.Accent or vorelis.Theme.DimText
			}, tweenInfo, tabIcon.Instance)
		end

		selectedTab.SetVisuals = setVisuals
		selectedTab.ShowSub = function(self, subSection, force)
			if not subSection then
				if window.IntroPlayed then
					window:UpdateHeader(true)
				end

				return
			end

			if not (window.CurrentSub ~= subSection or force) then
				return
			end

			local CurrentSub = window.CurrentSub

			if CurrentSub ~= subSection then
				vorelis:CloseSidePanel(window)
			end

			selectedTab.Current = subSection
			window.CurrentSub = subSection

			if not window.IntroPlayed then
				window:UpdateHeader(false)

				return
			end

			if CurrentSub and CurrentSub ~= subSection then
				CurrentSub:Hide()
			end

			subSection:Show()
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
		tabHitbox:Connect("MouseButton1Down", function()
			selectedTab:Select()
		end)
		selectedTab.SubSection = function(self, options)
			local config = options or {}
			local Name = config.Name
			local subSection = {
				Name = Name or "Main",
				Tab = selectedTab,
				Window = window,
				Active = false,
				ShowToken = 0,
				OneColumn = config.OneColumn
			}
			local page = createFrame({
				Parent = vorelis.UnusedHolder.Instance,
				Transparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				Z = 2
			})

			subSection.Content = page

			local halfWidth = math.floor(contentWidth / 2)
			local sectionWidth = subSection.OneColumn and contentWidth - 30 or halfWidth - 20
						local columns = {}

			local function createColumn(columnX, columnWidth, cardX)
				local scroll = createScroll({
					Parent = page.Instance,
					Pos = UDim2.fromOffset(columnX, 0),
					Size = UDim2.fromOffset(columnWidth, contentHeight),
					Z = 2
				})

				vorelis.PageScrolls[scroll.Instance] = true

				return {
					CardX = cardX,
					Scroll = scroll,
					Sections = {}
				}
			end

			if subSection.OneColumn then
				columns[1] = createColumn(0, contentWidth, 15)
			else
				columns[1] = createColumn(0, halfWidth, 15)
				columns[2] = createColumn(halfWidth, halfWidth, 5)
			end

			subSection.Columns = columns

			local function layoutColumn(column)
				local offsetY = 0

				for _, v in column.Sections, nil, nil do
					v.Label.Instance.Position = UDim2.fromOffset(column.CardX, offsetY)
					v.Frame.Instance.Position = UDim2.fromOffset(column.CardX, offsetY + 25)
					offsetY += 25 + v.Height + 8
				end

				column.Scroll.Instance.CanvasSize = UDim2.fromOffset(0, offsetY + 10)
			end

			local showKey = "Show"

			local function showPage()
				subSection.ShowToken += 1

				local ShowToken = subSection.ShowToken

				subSection.Active = true
				page:CancelFade()
				page.Instance.Parent = items.ContentArea.Instance
				page.Instance.Visible = true

				page.Instance.Position = UDim2.fromOffset(0, 10)
				vorelis:Tween({
					Position = UDim2.fromOffset(0, 0)
				}, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), page.Instance)
				page:FadeDescendants(true)
			end

			subSection[showKey] = showPage
			subSection.Hide = function()
				subSection.Active = false
				subSection.ShowToken += 1
				page:CancelFade()
				page:ResetFade()

				for _, v in columns, nil, nil do
					for _, section in v.Sections, nil, nil do
						for _, row in section.Rows, nil, nil do
							row.Object:CancelFade()
						end
					end
				end

				for _, v in columns, nil, nil do
					for _, section in v.Sections, nil, nil do
						section.Label.Instance.TextTransparency = 0
						section.Frame.Instance.BackgroundTransparency = 0

						for _, divider in section.Dividers, nil, nil do
							divider.Instance.BackgroundTransparency = 0
						end

						for _, row in section.Rows, nil, nil do
							row.Object.Instance.Visible = true
							row.Object.Instance.Position = UDim2.fromOffset(0, row.Y)
						end
					end
				end

				page.Instance.Parent = vorelis.UnusedHolder.Instance
			end
			subSection.Section = function(self, options)
				local config = options or {}
				local column = not subSection.OneColumn and config.Side == "Right" and columns[2] or columns[1]
				local section = setmetatable({
					SubSection = subSection,
					NameText = config.Name or "Section",
					HostPopup = nil
				}, vorelis)

				section.Label = createText({
					Parent = column.Scroll.Instance,
					Text = section.NameText,
					TextSize = 15,
					Size = UDim2.fromOffset(sectionWidth - 4, 19),
					Color = "DimText",
					Truncate = true,
					Z = 3
				})

				local card = createFrame({
					Parent = column.Scroll.Instance,
					Pos = UDim2.fromOffset(column.CardX, 25),
					Size = UDim2.fromOffset(sectionWidth, 0),
					Color = "Section",
					Round = 10,
					Z = 3
				})

				attachRows(section, card, sectionWidth, function()
					card.Instance.Size = UDim2.fromOffset(sectionWidth, section.Height)
					layoutColumn(column)
				end)
				table.insert(column.Sections, section)
				layoutColumn(column)

				return section
			end
			table.insert(selectedTab.SubSections, subSection)

			if window.SelectedTab == selectedTab and (config.Default or not window.CurrentSub) then
				selectedTab:ShowSub(subSection, true)
			end

			return subSection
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