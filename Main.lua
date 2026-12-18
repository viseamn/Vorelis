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
vorelis.CollapsedSidebarWidth = 58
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
vorelis.Floating = {}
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
	Time = 0.18,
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

	if Instance_:IsA("ViewportFrame") then
		return { "ImageTransparency" }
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

local DragMargin = 40

local function isUnderFloating(frame)
	for _, floating in vorelis.Floating do
		if floating ~= frame and floating.Visible and isMouseInside(floating) then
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
		local clampedX = math.clamp(dragStartPosition.X + delta.X, DragMargin - frameSize.X * (1 - AnchorPoint.X), parentSize.X - DragMargin + frameSize.X * AnchorPoint.X)
		local clampedY = math.clamp(targetY, DragMargin - frameSize.Y * (1 - AnchorPoint.Y), parentSize.Y - DragMargin + frameSize.Y * AnchorPoint.Y)

		vorelis:Tween({
			Position = UDim2.fromOffset(clampedX, clampedY)
		}, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), frame)
	end

	vorelis:Connect(dragHandle.InputBegan, function(input)
		local parentExtent

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if isPopupUnderMouse() or isUnderFloating(frame) then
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
			if isPopupUnderMouse() or isUnderFloating(frame) then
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
		if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and dragging and not vorelis.Resizing then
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
	local background = vorelis.Theme.Background
	local transparency = background.R + background.G + background.B > 1.5 and 0.84 or 0.6

	vorelis:StampResting(dim, "BackgroundTransparency", transparency)
	dim.Parent = parent
	dim.Visible = true
	vorelis:Tween({
		BackgroundTransparency = transparency
	}, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), dim)
end

local function hideDim(dim)
	vorelis:StampResting(dim, "BackgroundTransparency", 1)
	vorelis:Tween({
		BackgroundTransparency = 1
	}, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), dim)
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
		scale = math.min(scale, ViewportSize.X * 0.9 / getWindowWidth(window), ViewportSize.Y * 0.85 / vorelis.WindowHeight)
	end

	return math.max(scale, 0.3)
end

local function getScreenCenter(frame)
	return frame.AbsolutePosition + frame.AbsoluteSize / 2 - frame.Parent.AbsolutePosition
end

local function getClampedPosition(frame, center, width, scale)
	local size = Vector2.new(width, vorelis.WindowHeight) * scale
	local parentSize = frame.Parent.AbsoluteSize
	local margin = 40 * scale
	local x = math.clamp(center.X, margin - size.X / 2, parentSize.X - margin + size.X / 2)
	local y = math.clamp(center.Y, margin - size.Y / 2, parentSize.Y - margin + size.Y / 2)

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
local function followsWindow(popup)
	while popup do
		if popup.Follow then
			return true
		end

		popup = popup.Host
	end

	return false
end

vorelis.SetUIScale = function(self, scale)
	local closing = {}

	for popup in vorelis.OpenFrames, nil, nil do
		if not followsWindow(popup) then
			table.insert(closing, popup)
		end
	end

	vorelis.UserScale = scale

	for _, popup in closing do
		if popup.SetOpen then
			popup:SetOpen(false)
		end

		if popup.Frame then
			popup.Frame.Instance.Visible = false
		end
	end

	updateScale(true)
end
updateScale()
vorelis:Connect(RunService.RenderStepped, function()
	for popup in vorelis.OpenFrames, nil, nil do
		if popup.Reposition and followsWindow(popup) then
			popup.Reposition()
		end
	end
end)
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

	check:AddToTheme({
		ImageColor3 = "CheckColor"
	})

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

			local tweenInfo = instant and TweenInfo.new(0) or TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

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

local panelTween = TweenInfo.new(0.21, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local function hasPageChild(host)
	for _, v in vorelis.OpenFrames, nil, nil do
		local parent = v.HidesHost and v.IsOpen and v.Host

		while parent do
			if parent == host then
				return true
			end

			parent = parent.Host
		end
	end

	return false
end

local function refreshHosts(popup)
	local host = popup.HidesHost and popup.Host

	while host do
		if host.IsOpen then
			local hidden = hasPageChild(host)

			if (host.PageHidden or false) ~= hidden then
				host.PageHidden = hidden
				host.Frame:FadeDescendants(not hidden)
			end
		end

		host = host.Host
	end
end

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
	local popupTween = TweenInfo.new(0.17, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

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
		Reposition = function()
			if not popup.IsOpen or popup.Attached or os.clock() - openedAt <= popupTween.Time then
				return
			end

			local position = groupPosition(0)
			local side = popup.Emerge and popup.Emerge()

			if side and popup.Side and side ~= popup.Side then
				popup.SwitchedAt = os.clock()
				groupScale.Scale = 0.9
				vorelis:Tween({
					Scale = 1
				}, panelTween, groupScale)
			end

			popup.Side = side

			local progress = math.min((os.clock() - (popup.SwitchedAt or 0)) / 0.3, 1)

			if side and progress < 1 then
				position += UDim2.fromOffset(side * 48 * (1 - progress) ^ 3, 0)
			end

			group.Position = position
		end,
		SetOpen = function(self, open)
			if popup.IsOpen == open then
				return
			end

			if open and popup.Host and not popup.Host.IsOpen then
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

				popup.Side = nil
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
						groupScale.Scale = (emerge and 0.9) or (popup.HidesHost and 0.95) or 1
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
				popup.DidDim = not popup.NoDim and not popup.Attached and not (popup.Host and popup.Host.DimsChildren)

				if popup.DidDim then
					vorelis:SetDim(true)
				end

				if popup.OnToggle then
					popup.OnToggle(true)
				end

				local ancestors = {}
				local host = popup.Host

				while host do
					ancestors[host] = true
					host = host.Host
				end

				for _, v in vorelis.OpenFrames, nil, nil do
					if v ~= popup and not ancestors[v] and v.Host ~= popup then
						v:SetOpen(false)
					end
				end

				vorelis.OpenFrames[popup] = popup
				updateScrollLock()
				refreshHosts(popup)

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
				refreshHosts(popup)

				if popup.Host and popup.Host.OnChildState then
					popup.Host.OnChildState()
				end

				if popup.DidDim then
					vorelis:SetDim(false)
				end

				if popup.OnToggle then
					popup.OnToggle(false)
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
				}, TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), frame.Instance)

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

			if popup.IsOpen and not frame:IsMouseOverFrame() and not (not not anchor and isMouseInside(anchor) or hasOpenChild(popup)) and not (popup.KeepOver and isMouseInside(popup.KeepOver)) then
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
local function createBackHeader(parent, title, zIndex, onBack)
	local header = createFrame({
		Parent = parent,
		Transparency = 1,
		Size = UDim2.new(1, 0, 0, 48),
		Z = zIndex
	})

	createImage({
		Parent = header.Instance,
		Icon = "115907894584787",
		Rotation = 90,
		Pos = UDim2.fromOffset(16, 21),
		Size = UDim2.fromOffset(11, 8),
		Color = "DimText",
		Z = zIndex + 1
	})
	createText({
		Parent = header.Instance,
		Text = title,
		Pos = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -48, 1, 0),
		Z = zIndex + 1
	}).Instance.FontFace = Font.new(vorelis.Font.Family, Enum.FontWeight.Bold)
	createHitbox(header.Instance, zIndex + 2):Connect("MouseButton1Down", onBack)

	return header
end

local buildTabbox

local function createOptionList(getAnchor, zIndex, getOutsideAnchor)
	local layer = zIndex or 40
	local list = {
		Frame = createFrame({
			Parent = vorelis.UnusedHolder.Instance,
			Visible = false,
			Clips = true,
			Size = UDim2.fromOffset(140, 0),
			Color = "Section",
			Round = 10,
			Z = layer
		})
	}

	list.SearchContainer = createFrame({
		Parent = list.Frame.Instance,
		Visible = false,
		Size = UDim2.new(1, 0, 0, 32),
		Color = "Section",
		Round = 10,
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
		local height = #popup.Order == 0 and 34 or math.min(#popup.Order * 30, popup.PageHeight and 330 or 150) + 12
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

		if popup.PageHeight then
			list.Scroll.Instance.CanvasPosition = Vector2.zero

			local top = hasSearch and 80 or 48
			local pageHeight = math.min(top + height, popup.PageHeight)

			list.SearchContainer.Instance.Visible = hasSearch
			list.SearchContainer.Instance.Position = UDim2.fromOffset(0, 48)
			list.Scroll.Instance.Position = UDim2.fromOffset(0, top)
			list.Scroll.Instance.Size = UDim2.new(1, 0, 1, -top)
			list.Frame.Instance.Size = UDim2.fromOffset(FixedWidth, pageHeight)
		elseif hasSearch then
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
	local height = 264
	local parts = {
		Frame = createFrame({
			Parent = vorelis.UnusedHolder.Instance,
			Visible = false,
			Size = UDim2.fromOffset(244, height),
			Color = "Section",
			Round = 10,
			Z = layer
		})
	}

	local function createMarker(parent, diameter, markerZ)
		local marker = createFrame({
			Parent = parent,
			Anchor = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(diameter, diameter),
			RawColor = Color3.new(1, 1, 1),
			Round = true,
			Z = markerZ
		})

		vorelis:Create("UIStroke", {
			Parent = marker.Instance,
			Color = Color3.new(0, 0, 0),
			Thickness = 1,
			Transparency = 0.6
		})

		return marker
	end

	parts.SVBox = createFrame({
		Parent = parts.Frame.Instance,
		Pos = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(220, 126),
		Round = 8,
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
	parts.SVCursor = createMarker(parts.SVBox.Instance, 12, layer + 4)
	parts.HueBar = createFrame({
		Parent = parts.Frame.Instance,
		Pos = UDim2.fromOffset(12, 148),
		Size = UDim2.fromOffset(220, 10),
		RawColor = Color3.new(1, 1, 1),
		Round = true,
		Z = layer + 1
	})
	vorelis:Create("UIGradient", {
		Parent = parts.HueBar.Instance,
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
	parts.HueCursor = createMarker(parts.HueBar.Instance, 14, layer + 2)
	parts.AlphaBar = createFrame({
		Parent = parts.Frame.Instance,
		Pos = UDim2.fromOffset(12, 168),
		Size = UDim2.fromOffset(220, 10),
		RawColor = Color3.fromRGB(110, 110, 110),
		Round = true,
		Z = layer + 1
	})

	local alphaFill = createFrame({
		Parent = parts.AlphaBar.Instance,
		Size = UDim2.new(1, 0, 1, 0),
		Round = true,
		Z = layer + 3
	})

	vorelis:Create("UIGradient", {
		Parent = alphaFill.Instance,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0)
		})
	})
	parts.AlphaCursor = createMarker(parts.AlphaBar.Instance, 14, layer + 4)

	local function createChip(x, y, width, chipHeight)
		return createFrame({
			Parent = parts.Frame.Instance,
			Pos = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(width, chipHeight),
			Color = "Element",
			Round = 6,
			Clips = true,
			Z = layer + 1
		})
	end

	local function createChipLabel(chip, text)
		return createText({
			Parent = chip.Instance,
			Text = text,
			TextSize = 12,
			Size = UDim2.new(1, 0, 1, 0),
			Align = Enum.TextXAlignment.Center,
			Z = layer + 2
		})
	end

	local formatChip = createChip(12, 190, 52, 28)
	local formatLabel = createChipLabel(formatChip, format)
	local inputChip = createChip(70, 190, 128, 28)

	parts.HexInput = createTextBox({
		Parent = inputChip.Instance,
		Text = "#FFFFFFFF",
		TextSize = 13,
		Pos = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -12, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Z = layer + 2
	})

	local copyChip = createChip(204, 190, 28, 28)

	createImage({
		Parent = copyChip.Instance,
		Icon = "copy",
		Pos = UDim2.fromOffset(7, 7),
		Size = UDim2.fromOffset(14, 14),
		Color = "Text",
		Z = layer + 2
	})

	local rainbowChip = createChip(12, 226, 220, 26)
	local rainbowLabel = createChipLabel(rainbowChip, "Rainbow")

	local picker

	local function getAnchorFrame()
		return picker and picker.AnchorOverride or getAnchor()
	end

	picker = createPopup(parts.Frame, layer, function(offsetX)
		local position = getPositionRight(getAnchorFrame, offsetX, 244)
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

		if format == "HSV" then
			return string.format("%d, %d, %d, %.2f", math.round(hue * 360), math.round(saturation * 100), math.round(brightness * 100), 1 - picker.Alpha)
		end

		return string.format("#%s%02X", color:ToHex():upper(), math.round((1 - picker.Alpha) * 255))
	end

	local function parseValue(text)
		if format == "HSV" then
			local h, sat, val, opacity = string.match(text, "^%s*(%d+)%D+(%d+)%D+(%d+)[,%s]*([%d%.]*)%s*$")

			if not h then
				return nil
			end

			return Color3.fromHSV(math.min(tonumber(h), 359) / 360, math.min(tonumber(sat), 100) / 100, math.min(tonumber(val), 100) / 100), tonumber(opacity)
		end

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
			Position = UDim2.new(saturation, 6 - saturation * 12, 1 - brightness, 6 - (1 - brightness) * 12)
		}, tweenInfo, parts.SVCursor.Instance)
		vorelis:Tween({
			Position = UDim2.new(hue, 7 - hue * 14, 0.5, 0)
		}, tweenInfo, parts.HueCursor.Instance)
		vorelis:Tween({
			Position = UDim2.new(1 - picker.Alpha, 7 - (1 - picker.Alpha) * 14, 0.5, 0)
		}, tweenInfo, parts.AlphaCursor.Instance)
		if not parts.HexInput.Instance:IsFocused() then
			parts.HexInput.Instance.Text = formatValue()
		end

		if not silent then
			picker.Callback(picker.Color, picker.Alpha)
		end
	end

	local rainbow = false

	local function setRainbow(enabled)
		rainbow = enabled
		rainbowChip:ChangeItemTheme({
			BackgroundColor3 = enabled and "Accent" or "Element"
		})
		vorelis:Tween({
			BackgroundColor3 = vorelis.Theme[enabled and "Accent" or "Element"]
		}, nil, rainbowChip.Instance)
		rainbowLabel.Instance.Text = enabled and "Stop" or "Rainbow"
		rainbowLabel:ChangeItemTheme({
			TextColor3 = enabled and "CheckColor" or "Text"
		})
		vorelis:Tween({
			TextColor3 = vorelis.Theme[enabled and "CheckColor" or "Text"]
		}, nil, rainbowLabel.Instance)
	end

	local function apply(color, alpha, silent)
		local newHue, newSaturation, newBrightness = color:ToHSV()

		hue = newHue
		saturation = newSaturation
		brightness = newBrightness
		picker.Alpha = alpha or 0
		refresh(silent, true)
	end

	picker.Set = function(self, color, alpha, silent)
		setRainbow(false)
		apply(color, alpha, silent)
	end

	local lastStep = 0

	vorelis:Connect(RunService.RenderStepped, function()
		if not rainbow or os.clock() - lastStep < 1 / 30 then
			return
		end

		lastStep = os.clock()
		hue = os.clock() * 0.15 % 0.999
		saturation = math.max(saturation, 0.6)
		brightness = math.max(brightness, 0.8)
		refresh(false, true)
	end)

	createHitbox(rainbowChip.Instance, layer + 3):Connect("MouseButton1Down", function()
		setRainbow(not rainbow)
	end)
	createHitbox(formatChip.Instance, layer + 3):Connect("MouseButton1Down", function()
		format = format == "Hex" and "RGB" or (format == "RGB" and "HSV" or "Hex")
		formatLabel.Instance.Text = format
		parts.HexInput.Instance.Text = formatValue()
	end)
	createHitbox(copyChip.Instance, layer + 3):Connect("MouseButton1Down", function()
		ripple(copyChip.Instance)

		local copy = setclipboard or toclipboard
		local text = formatValue()

		if copy and pcall(copy, text) then
			vorelis:Notification({ Name = "Color", Description = "Copied " .. text, Duration = 2 })
		else
			vorelis:Notification({ Name = "Color", Description = "Clipboard is not available.", Duration = 3 })
		end
	end)
	local dragTarget

	local function updateFromMouse()
		if rainbow then
			setRainbow(false)
		end

		local mousePosition = UserInputService:GetMouseLocation() - Vector2.new(0, Y)

		local function fraction(guiObject, axis)
			return math.clamp((mousePosition[axis] - guiObject.AbsolutePosition[axis]) / guiObject.AbsoluteSize[axis], 0, 1)
		end

		if dragTarget == "SV" then
			saturation = fraction(parts.SVBox.Instance, "X")
			brightness = 1 - fraction(parts.SVBox.Instance, "Y")
		elseif dragTarget == "Hue" then
			hue = math.min(fraction(parts.HueBar.Instance, "X"), 0.999)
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
		if dragTarget and input.UserInputType == Enum.UserInputType.MouseMovement and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			dragTarget = nil
		end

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
	local boldFont = Font.new(vorelis.Font.Family, Enum.FontWeight.Bold)
	local titleWidth = math.ceil(getTextBounds(Name, 13, 400, boldFont).X) + 2
	local descriptionWidth = Description ~= "" and math.ceil(getTextBounds(Description, 13, 2000, vorelis.Font).X) + 2 or 0
	local singleLine = titleWidth + descriptionWidth + 38 <= 440 and not string.find(Description, "\n", 1, true)
	local descriptionSize = singleLine and Vector2.new(0, 0) or getTextBounds(Description, 13, 416, vorelis.Font)
	local width = singleLine and math.clamp(titleWidth + descriptionWidth + 38, 300, 440) or 440
	local height = singleLine and 34 or 40 + math.ceil(descriptionSize.Y)
	local card = createFrame({
		Parent = vorelis.Holder.Instance,
		Anchor = Vector2.new(1, 0),
		Pos = UDim2.new(1, width + 30, 0, 15),
		Size = UDim2.fromOffset(width, height),
		Color = "Background",
		Round = 8,
		Z = 80
	})
	local titleLabel = createText({
		Parent = card.Instance,
		Text = Name,
		TextSize = 13,
		Pos = UDim2.fromOffset(12, singleLine and 0 or 7),
		Size = UDim2.new(0, math.min(titleWidth, 416), 0, singleLine and 32 or 18),
		Truncate = true,
		Z = 81
	})

	titleLabel.Instance.FontFace = boldFont

	if Description ~= "" then
		createText({
			Parent = card.Instance,
			Text = Description,
			TextSize = 13,
			Wrapped = not singleLine,
			Truncate = singleLine,
			Pos = singleLine and UDim2.fromOffset(titleWidth + 24, 0) or UDim2.fromOffset(12, 28),
			Size = singleLine and UDim2.new(1, -titleWidth - 36, 0, 32) or UDim2.new(1, -24, 0, descriptionSize.Y),
			Color = "DimText",
			YAlign = singleLine and Enum.TextYAlignment.Center or Enum.TextYAlignment.Top,
			Z = 81
		})
	end

	local progressBar = createFrame({
		Parent = card.Instance,
		Pos = UDim2.new(0, 12, 1, -3),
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
				}, TweenInfo.new(0.21, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v.Card.Instance)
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
		}, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), card.Instance)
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
	section.Relayout = function()
		local nextY = 4
		local previous

		for _, v in section.Rows, nil, nil do
			if v.Hidden then
				continue
			end

			if v.IsButton and previous and previous.IsButton then
				nextY -= 8
			end

			previous = v

			if v.Measure and not v.Animating then
				v.Height = v.Measure()
				v.Object.Instance.Size = UDim2.new(1, 0, 0, v.Height)
			end

			v.Y = nextY - v.TrimTop
			v.Object.Instance.Position = UDim2.fromOffset(0, v.Y)

			nextY += v.Height - v.TrimTop - v.TrimBottom
		end

		section.NextY = nextY
		section.Height = nextY + 4
		onResize(section.Height)
	end
	section.AddRow = function(self, height, trimTop, trimBottom)
		trimTop = trimTop or 0
		trimBottom = trimBottom or 0

		local ZIndex = container.Instance.ZIndex
		local row = createFrame({
			Parent = container.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(0, section.NextY - trimTop),
			Size = UDim2.new(1, 0, 0, height),
			Z = ZIndex + 1
		})

		table.insert(section.Rows, {
			Object = row,
			Y = section.NextY - trimTop,
			Height = height,
			TrimTop = trimTop,
			TrimBottom = trimBottom
		})
		section.NextY += height - trimTop - trimBottom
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
			Page = section.PageRef,
			Reveal = section.Reveal,
			Kind = kind,
			Ref = element
		})

		return
	end
end
local function getPositionCentered(row, offset, width, height)
	local screenScale = vorelis:GetScreenScale()
	local window = vorelis.Windows[1]

	for _, candidate in vorelis.Windows do
		if row.Instance:IsDescendantOf(candidate.Items.MainFrame.Instance) then
			window = candidate
		end
	end

	local main = window.Items.MainFrame.Instance
	local center = (main.AbsolutePosition + main.AbsoluteSize / 2) / screenScale
	local screen = vorelis.Holder.Instance.AbsoluteSize / screenScale
	local x = math.clamp(center.X - width / 2, 8, math.max(8, screen.X - width - 8))
	local y = math.clamp(center.Y + Y / screenScale - height / 2, 8, math.max(8, screen.Y - height - 8))

	return UDim2.fromOffset(math.round(x), math.round(y) + (offset or 0))
end

vorelis.Confirm = function(_, options)
	local window = vorelis.Windows[1]
	local state = vorelis.ConfirmState

	if not state then
		local frame = createFrame({
			Parent = vorelis.UnusedHolder.Instance,
			Visible = false,
			Size = UDim2.fromOffset(300, 140),
			Color = "Section",
			Round = 10,
			Z = 100
		})

		state = {}
		state.Title = createText({
			Parent = frame.Instance,
			Text = "",
			Pos = UDim2.fromOffset(16, 14),
			Size = UDim2.fromOffset(268, 18),
			Truncate = true,
			Z = 101
		})
		state.Title.Instance.FontFace = Font.new(vorelis.Font.Family, Enum.FontWeight.Bold)
		state.Description = createText({
			Parent = frame.Instance,
			Text = "",
			TextSize = 13,
			Pos = UDim2.fromOffset(16, 40),
			Size = UDim2.fromOffset(268, 36),
			Color = "DimText",
			Z = 101
		})
		state.Description.Instance.TextWrapped = true
		state.Description.Instance.TextYAlignment = Enum.TextYAlignment.Top

		local function createAction(x, text, color, rawColor)
			local box = createFrame({
				Parent = frame.Instance,
				Pos = UDim2.fromOffset(x, 92),
				Size = UDim2.fromOffset(130, 32),
				Color = color,
				RawColor = rawColor,
				Round = 7,
				Z = 101
			})
			local label = createText({
				Parent = box.Instance,
				Text = text,
				TextSize = 13,
				Size = UDim2.new(1, 0, 1, 0),
				Align = Enum.TextXAlignment.Center,
				Z = 102
			})

			return createHitbox(box.Instance, 103), label
		end

		local cancel = createAction(16, "Cancel", "Element")
		local accept, acceptLabel = createAction(154, "Confirm", nil, Color3.fromRGB(215, 65, 70))

		acceptLabel.Instance.TextColor3 = Color3.new(1, 1, 1)
		acceptLabel:ChangeItemTheme({
			TextColor3 = function()
				return Color3.new(1, 1, 1)
			end
		})
		state.AcceptLabel = acceptLabel
		state.Popup = createPopup(frame, 100, function(offsetY)
			return getPositionCentered(state.Window.Items.MainFrame, offsetY, 300, 140)
		end, function()
			return state.Anchor
		end)
		state.Popup.Follow = true
		state.Popup.HidesHost = true
		cancel:Connect("MouseButton1Down", function()
			state.Popup:SetOpen(false)
		end)
		accept:Connect("MouseButton1Down", function()
			local callback = state.Callback

			state.Callback = nil
			state.Popup:SetOpen(false)
			vorelis:SafeCall(callback)
		end)
		vorelis.ConfirmState = state
	end

	state.Window = window
	state.Anchor = options.Anchor
	state.Callback = options.Callback
	state.Title.Instance.Text = options.Title or "Are you sure?"
	state.Description.Instance.Text = options.Description or ""
	state.AcceptLabel.Instance.Text = options.Confirm or "Confirm"
	state.Popup.Host = options.Host
	state.Popup:SetOpen(true)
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
		Size = UDim2.fromOffset(300, 20),
		Color = "Section",
		Round = 10,
		Z = layer
	})
	local popup = createPopup(popupFrame, layer, function(offsetX)
		return getPositionCentered(row, offsetX, 300, popupFrame.Instance.Size.Y.Offset)
	end, function()
		return arrow.Instance
	end)

	popup.Host = section.HostPopup
	arrow:Connect("MouseButton1Down", function()
		popup:SetOpen(not popup.IsOpen)
	end)

	local subSection = setmetatable({
		SubSection = nil,
		NameText = section.NameText,
		Owner = section,
		HostPopup = popup,
		NoSearch = true
	}, vorelis)

	attachRows(subSection, popupFrame, 300, function(height)
		popupFrame.Instance.Size = UDim2.fromOffset(300, math.max(height, 20))
	end)
	subSection.Popup = popup

	local ownerLabel = row.Instance:FindFirstChildWhichIsA("TextLabel")
	local header = subSection:AddRow(44)
	local headerZ = header.Instance.ZIndex + 1

	createText({
		Parent = header.Instance,
		Text = ownerLabel and ownerLabel.Text or "Options",
		Pos = UDim2.fromOffset(15, 6),
		Size = UDim2.new(1, -30, 0, 18),
		Truncate = true,
		Z = headerZ
	}).Instance.FontFace = Font.new(vorelis.Font.Family, Enum.FontWeight.Bold)
	createText({
		Parent = header.Instance,
		Text = "Options",
		TextSize = 12,
		Pos = UDim2.fromOffset(15, 24),
		Size = UDim2.new(1, -30, 0, 14),
		Color = "DimText",
		Z = headerZ
	})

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

	vorelis:Connect(RunService.RenderStepped, function()
		local panel = window.SidePanel

		if not panel then
			return
		end

		local side = getPanelSide(window)

		if side ~= panel.Side then
			for popup in vorelis.OpenFrames, nil, nil do
				if not popup.Follow and not (popup.Host and popup.Host.Follow) then
					popup:SetOpen(false)
				end
			end

			dockSidePanel(panel, side)

			local card = panel.Frame.Instance
			local target = card.Position
			local scale = card:FindFirstChildOfClass("UIScale")

			card.Position = target - UDim2.fromOffset(side * 48, 0)
			scale.Scale = 0.9
			vorelis:Tween({
				Position = target
			}, panelTween, card)
			vorelis:Tween({
				Scale = 1
			}, panelTween, scale)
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
			Owner = section,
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
		Z = 220
	})

	table.insert(vorelis.Floating, listFrame.Instance)
	local listHandle = createHitbox(listFrame.Instance, 220)

	createImage({
		Parent = listFrame.Instance,
		Icon = "keyboard",
		Pos = UDim2.fromOffset(14, 13),
		Size = UDim2.fromOffset(16, 16),
		Color = "Accent",
		Z = 221
	})
	createText({
		Parent = listFrame.Instance,
		Text = "Keybinds",
		TextSize = 15,
		Pos = UDim2.fromOffset(38, 10),
		Size = UDim2.fromOffset(120, 22),
		Z = 221
	})
	keybindListObj.Frame = listFrame

	local groups = {}
	local moveInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

	local function shouldShowList()
		return not isTouchOnly and not vorelis.KeybindsHidden
	end

	local function measure(text, size)
		return math.ceil(getTextBounds(text, size, 1000, vorelis.Font).X)
	end

	local function getGroup(name, icon)
		for _, group in groups do
			if group.Name == name then
				return group
			end
		end

		local frame = createFrame({
			Parent = listFrame.Instance,
			Visible = false,
			Transparency = 1,
			Size = UDim2.new(1, 0, 0, 22),
			Z = 221
		})

		createImage({
			Parent = frame.Instance,
			Icon = icon,
			Pos = UDim2.fromOffset(15, 4),
			Size = UDim2.fromOffset(14, 14),
			Color = "DimText",
			Z = 222
		})
		createText({
			Parent = frame.Instance,
			Text = name,
			TextSize = 14,
			Pos = UDim2.fromOffset(38, 0),
			Size = UDim2.new(1, -48, 1, 0),
			Truncate = true,
			Z = 222
		})

		local group = { Name = name, Frame = frame }

		table.insert(groups, group)

		return group
	end

	keybindListObj.Reflow = function(self, instant)
		local tweenInfo = instant and TweenInfo.new(0) or moveInfo
		local rowY = 38
		local width = 180
		local hasRows = false

		local function place(object, y)
			vorelis:Tween({
				Position = UDim2.fromOffset(0, y)
			}, tweenInfo, object)
		end

		for _, group in groups do
			local shown = false

			for _, v in keybindListObj.Rows do
				if v.Group == group and v.ShouldShow then
					if not shown then
						shown = true
						place(group.Frame.Instance, rowY)
						rowY += 27
					end

					hasRows = true
					width = math.max(width, v.Width)
					v.Frame.Instance.Visible = true
					place(v.Frame.Instance, rowY)
					rowY += 24
				end
			end

			group.Frame.Instance.Visible = shown

			if shown then
				rowY += 6
			end
		end

		local visible = hasRows and shouldShowList()
		local size = UDim2.fromOffset(math.min(width, 380), rowY + 4)

		if visible then
			listFrame.Instance.Visible = true
		end

		if instant then
			listFrame.Instance.Size = size
			listFrame.Instance.Visible = visible
		else
			vorelis:Tween({
				Size = size
			}, moveInfo, listFrame.Instance)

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
			Width = 180,
			Group = getGroup(keybind.GroupName, keybind.GroupIcon),
			Frame = createFrame({
				Parent = listFrame.Instance,
				Visible = false,
				Transparency = 1,
				Size = UDim2.new(1, 0, 0, 22),
				Z = 221
			})
		}

		local function createPart(color)
			return createText({
				Parent = entry.Frame.Instance,
				Text = "",
				TextSize = 13,
				Size = UDim2.new(0, 0, 1, 0),
				Color = color,
				Z = 222
			})
		end

		local pathLabel = createPart("DimText")
		local nameLabel = createPart("Text")
		local keyLabel = createPart("Accent")

		local holding = false

		createHitbox(entry.Frame.Instance, 224):Connect("MouseButton1Down", function()
			local toggle = keybind.Toggle

			if not toggle then
				return
			end

			if keybind.Mode == "Hold" then
				holding = true
				toggle:Set(true)
			else
				toggle:Set(not toggle.Value)
			end
		end)
		vorelis:Connect(UserInputService.InputEnded, function(input)
			if holding and input.UserInputType == Enum.UserInputType.MouseButton1 then
				holding = false
				keybind.Toggle:Set(false)
			end
		end)
		entry.Update = function()
			pathLabel.Instance.Text = keybind.GroupPath
			nameLabel.Instance.Text = keybind.Name
			keyLabel.Instance.Text = "[" .. keybind:KeyName() .. "]"

			local x = 38

			for _, label in { pathLabel, nameLabel, keyLabel } do
				local size = measure(label.Instance.Text, 13)

				label.Instance.Position = UDim2.fromOffset(x, 0)
				label.Instance.Size = UDim2.new(0, size, 1, 0)
				x += size > 0 and size + 6 or 0
			end

			entry.Width = x + 8

			local active = keybind.Toggle and keybind.Toggle.Value

			for label, color in { [nameLabel] = active and "Text" or "DimText", [keyLabel] = active and "Accent" or "DimText" } do
				label:ChangeItemTheme({
					TextColor3 = color
				})
				vorelis:Tween({
					TextColor3 = vorelis.Theme[color]
				}, nil, label.Instance)
			end

			if entry.ShouldShow then
				keybindListObj:Reflow()
			end
		end
		entry.SetVisible = function(self, visible)
			if entry.ShouldShow == visible then
				return
			end

			entry.ShouldShow = visible

			if visible then
				entry.Frame.Instance.Visible = true
				entry.Frame:FadeDescendants(true)
			else
				entry.Frame:FadeDescendants(false)
			end

			keybindListObj:Reflow()
		end
		table.insert(keybindListObj.Rows, entry)
		keybindListObj:Reflow(true)

		return entry
	end
	vorelis:MakeDraggable(listFrame.Instance, listHandle.Instance)
	keybindList = keybindListObj
	vorelis.KeybindListObj = keybindListObj

	return keybindListObj
end
local function createSwitch(parent, position, zIndex)
	local offColor = Color3.fromRGB(140, 140, 150)
	local box = createFrame({
		Parent = parent,
		Pos = position,
		Size = UDim2.fromOffset(32, 18),
		Color = "Element",
		Round = true,
		Z = zIndex
	})
	local knob = createFrame({
		Parent = box.Instance,
		Pos = UDim2.fromOffset(3, 3),
		Size = UDim2.fromOffset(12, 12),
		RawColor = offColor,
		Round = true,
		Z = zIndex + 1
	})
	local switch

	switch = {
		Box = box,
		State = nil,
		SetVisual = function(self, checked, instant)
			local state = checked and true or false

			if switch.State == state then
				return
			end

			switch.State = state

			local tweenInfo = instant and TweenInfo.new(0) or TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			local key = state and "Accent" or "Element"

			box:ChangeItemTheme({
				BackgroundColor3 = key
			})
			vorelis:Tween({
				BackgroundColor3 = vorelis.Theme[key]
			}, tweenInfo, box.Instance)
			vorelis:Tween({
				Position = UDim2.fromOffset(state and 17 or 3, 3),
				BackgroundColor3 = state and Color3.new(1, 1, 1) or offColor
			}, tweenInfo, knob.Instance)
		end
	}

	return switch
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
		Toggle = toggle
	}
	local editorFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(300, 214),
		Color = "Section",
		Round = 10,
		Z = 70
	})
	createText({
		Parent = editorFrame.Instance,
		Text = keybind.Name,
		Pos = UDim2.fromOffset(14, 10),
		Size = UDim2.fromOffset(240, 18),
		Truncate = true,
		Z = 71
	}).Instance.FontFace = Font.new(vorelis.Font.Family, Enum.FontWeight.Bold)
	createText({
		Parent = editorFrame.Instance,
		Text = "Keybind settings",
		TextSize = 12,
		Pos = UDim2.fromOffset(14, 28),
		Size = UDim2.fromOffset(240, 14),
		Color = "DimText",
		Z = 71
	})

	for y, text in { [52] = "Key", [92] = "Mode" } do
		createText({
			Parent = editorFrame.Instance,
			Text = text,
			Pos = UDim2.fromOffset(14, y),
			Size = UDim2.fromOffset(80, 32),
			Z = 71
		})
	end

	local keyBox = createFrame({
		Parent = editorFrame.Instance,
		Pos = UDim2.fromOffset(98, 52),
		Size = UDim2.fromOffset(190, 32),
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
		Pos = UDim2.fromOffset(98, 92),
		Size = UDim2.fromOffset(190, 32),
		Color = "Element",
		Round = 6,
		Z = 71
	})
	local modeHighlight = createFrame({
		Parent = modeBox.Instance,
		Pos = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(92, 28),
		Color = "Accent",
		Round = 5,
		Z = 72
	})
	local toggleLabel = createText({
		Parent = modeBox.Instance,
		Text = "Toggle",
		Pos = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(95, 32),
		Align = Enum.TextXAlignment.Center,
		Z = 73
	})
	local holdLabel = createText({
		Parent = modeBox.Instance,
		Text = "Hold",
		Pos = UDim2.fromOffset(95, 0),
		Size = UDim2.fromOffset(95, 32),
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
		Size = UDim2.fromOffset(95, 32),
		ZIndex = 74,
		BorderSizePixel = 0
	})
	local holdModeButton = vorelis:Create("TextButton", {
		Parent = modeBox.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(95, 0),
		Size = UDim2.fromOffset(95, 32),
		ZIndex = 74,
		BorderSizePixel = 0
	})

	createFrame({
		Parent = editorFrame.Instance,
		Pos = UDim2.fromOffset(14, 134),
		Size = UDim2.fromOffset(272, 1),
		Color = "Line",
		Z = 71
	})

	local valueRow = createFrame({
		Parent = editorFrame.Instance,
		Transparency = 1,
		Pos = UDim2.fromOffset(12, 140),
		Size = UDim2.fromOffset(276, 32),
		Z = 71
	})
	local valueLabel = createText({
		Parent = valueRow.Instance,
		Text = "Enabled",
		Pos = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(180, 32),
		Color = "DimText",
		Z = 72
	})
	local valueCheckbox = createSwitch(valueRow.Instance, UDim2.fromOffset(242, 7), 72)
	local valueHitbox = createHitbox(valueRow.Instance, 73)
	local bindsRow = createFrame({
		Parent = editorFrame.Instance,
		Transparency = 1,
		Pos = UDim2.fromOffset(12, 174),
		Size = UDim2.fromOffset(276, 32),
		Z = 71
	})
	local bindsLabel = createText({
		Parent = bindsRow.Instance,
		Text = "Show in keybind list",
		Pos = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(180, 32),
		Color = "DimText",
		Z = 72
	})
	local bindsCheckbox = createSwitch(bindsRow.Instance, UDim2.fromOffset(242, 7), 72)
	local bindsHitbox = createHitbox(bindsRow.Instance, 73)
	local editor = createPopup(editorFrame, 70, function(offsetX)
		return getPositionCentered(row, offsetX, editorFrame.Instance.Size.X.Offset, editorFrame.Instance.Size.Y.Offset)
	end, function()
		return keybindButton.Instance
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

	local owner = section

	while owner and not owner.SubSection do
		owner = owner.Owner
	end

	local ownerTab = owner and owner.SubSection.Tab

	keybind.GroupName = ownerTab and ownerTab.Name or "Other"
	keybind.GroupIcon = ownerTab and ownerTab.IconName or "box"
	keybind.GroupPath = ownerTab and (owner.PageRef or owner.SubSection).Name .. "  ›" or ""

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
					return vorelis.Theme.CheckColor
				end
			})
			vorelis:Tween({
				TextColor3 = vorelis.Theme.CheckColor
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

		local tweenInfo = instant and TweenInfo.new(0) or nil
		vorelis:Tween({
			Position = UDim2.fromOffset(isToggleMode and 2 or 96, 2)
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
	keybindButton:Connect("MouseButton1Down", function()
		if editor.IsOpen then
			editor:SetOpen(false)

			return
		end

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
	local row = self:AddRow(37, 2, 2)
	local ZIndex = row.Instance.ZIndex
	local isSwitch = config.Style == "Switch"
	local checkbox = isSwitch and createSwitch(row.Instance, UDim2.new(1, -47, 0, 10), ZIndex + 1) or createCheckbox(row.Instance, UDim2.fromOffset(15, 10), ZIndex + 1)
	local label = createText({
		Parent = row.Instance,
		Text = config.Name or "Toggle",
		Pos = UDim2.fromOffset(isSwitch and 15 or 41, 0),
		Size = UDim2.new(1, isSwitch and -125 or -100, 1, 0),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})
	local hitbox = createHitbox(row.Instance, ZIndex + 3)
	local toggle = {
		Value = config.Default or false,
		Name = config.Name or "Toggle",
		IsSwitch = isSwitch,
		Listeners = {}
	}
	local extraOffset = isSwitch and 41 or 5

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
		for _, listener in toggle.Listeners do
			listener(toggle.Value)
		end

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
		Size = UDim2.new(1, -30, 0, 7),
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

		local tweenInfo = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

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

local function createOdometer(label, color)
	local size = label.Instance.TextSize
	local height = label.Instance.Size.Y.Offset
	local zIndex = label.Instance.ZIndex
	local roll = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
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
				Color = color,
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
	local row = self:AddRow(48, -3, 2)
	local ZIndex = row.Instance.ZIndex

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
	local track, fill = createSliderTrack(row, ZIndex)
	local _, knobLabel, showBubble = createSliderKnob(fill.Instance, UDim2.new(1, 0, 0.5, 0), ZIndex, true)
	local dragButton = vorelis:Create("TextButton", {
		Parent = row.Instance,
		Name = "\0",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(15, 22),
		Size = UDim2.new(1, -30, 0, 22),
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
			Size = UDim2.new(fraction, 6 * (1 - fraction), 0, 7)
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
	local row = self:AddRow(48, -3, 2)
	local ZIndex = row.Instance.ZIndex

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
	local track, fill = createSliderTrack(row, ZIndex)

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
		Size = UDim2.new(1, -30, 0, 22),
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

		local minFraction = (min - Min) / math.max(Max - Min, 0.0001)
		local maxFraction = (max - Min) / math.max(Max - Min, 0.0001)
		local tweenInfo = instant and TweenInfo.new(0) or nil

		vorelis:Tween({
			Position = UDim2.fromScale(minFraction, 0),
			Size = UDim2.new(maxFraction - minFraction, 2 * (1 - maxFraction + minFraction), 0, 7)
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
	local inline = config.Style == "Inline"
	local row = self:AddRow(inline and 44 or 64, inline and -1 or -2, -1)
	local ZIndex = row.Instance.ZIndex

	local nameLabel = createText({
		Parent = row.Instance,
		Text = config.Name or "Dropdown",
		Pos = UDim2.fromOffset(15, inline and 0 or 4),
		Size = inline and UDim2.new(1, -168, 1, 0) or UDim2.new(1, -60, 0, 17),
		Color = "DimText",
		Truncate = true,
		Z = ZIndex + 1
	})

	local box = createFrame({
		Parent = row.Instance,
		Pos = inline and UDim2.new(1, -145, 0, 7) or UDim2.fromOffset(15, 27),
		Size = inline and UDim2.fromOffset(130, 30) or UDim2.new(1, -30, 0, 30),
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
		if inline then
			box.Instance.Position = UDim2.new(1, -172, 0, 7)
			nameLabel.Instance.Size = UDim2.new(1, -195, 1, 0)
		end

		return createSubPopup(self, row, inline and 17 or 8)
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
	local row = self:AddRow(hasName and 64 or 40, hasName and -2 or 0, hasName and -1 or 0)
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
				Pos = UDim2.new((k - 1) / inputCount, 15 - (k - 1) * 22 / inputCount, 0, boxY),
				Size = UDim2.new(1 / inputCount, -(30 + (inputCount - 1) * 8) / inputCount, 0, 30),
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
	local row = self:AddRow(46)

	self.Rows[#self.Rows].IsButton = true
	self.Relayout()

	local ZIndex = row.Instance.ZIndex
	local Width = self.Width
	local box = createFrame({
		Parent = row.Instance,
		Pos = UDim2.fromOffset(15, 8),
		Size = UDim2.new(1, -30, 0, 30),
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
		box.Instance.Size = UDim2.new(1, -52, 0, 30)

		return createSubPopup(self, row, 18)
	end

	return button
end
vorelis.Colorpicker = function(self, options)
	local config = options or {}
	local row = self:AddRow(37, 2, 2)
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
vorelis.Preview = function(self, options)
	local config = options or {}
	local height = config.Height or 300
	local row = self:AddRow(height)
	local ZIndex = row.Instance.ZIndex
	local section = self
	local interactive = config.Interactive ~= false
	local autoFocus = config.AutoFocus ~= false
	local object
	local owned = false
	local focus = Vector3.zero
	local distance = 10
	local yaw = 0
	local pitch = 0
	local drag
	local request = 0
	local followed = 0

	local viewport = vorelis:Create("ViewportFrame", {
		Parent = row.Instance,
		Name = "\0",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = ZIndex + 1,
		Ambient = Color3.fromRGB(180, 180, 180),
		LightColor = Color3.new(1, 1, 1)
	}).Instance
	local world = Instance.new("WorldModel")

	world.Parent = viewport

	local camera = config.Camera or Instance.new("Camera")

	if not config.Camera then
		camera.FieldOfView = 30
	end

	camera.Parent = viewport
	viewport.CurrentCamera = camera

	local preview = { Row = row, Instance = viewport }
	local connections = {}
	local destroyed = false

	local function bind(signal, callback)
		table.insert(connections, vorelis:Connect(signal, callback))
	end

	local function syncOrbit()
		local offset = camera.CFrame.Position - focus

		if offset.Magnitude < 0.01 then
			return
		end

		local direction = offset.Unit

		distance = offset.Magnitude
		pitch = math.asin(math.clamp(direction.Y, -1, 1))
		yaw = math.atan2(-direction.X, -direction.Z)
	end

	local function updateCamera()
		local rotation = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)

		camera.CFrame = CFrame.lookAt(focus + rotation:VectorToWorldSpace(Vector3.new(0, 0, -distance)), focus)
	end

	local function resetPose(model)
		local root = model:FindFirstChild("HumanoidRootPart")

		if not root then
			return
		end

		local posed = { [root] = true }
		local joints = {}

		for _, v in model:GetDescendants() do
			if v:IsA("Motor6D") and v.Part0 and v.Part1 then
				table.insert(joints, v)
			end
		end

		local moved = true

		while moved do
			moved = false

			for _, joint in joints do
				if posed[joint.Part0] and not posed[joint.Part1] then
					joint.Part1.CFrame = joint.Part0.CFrame * joint.C0 * joint.C1:Inverse()
					posed[joint.Part1] = true
					moved = true
				end
			end
		end

		for _, v in model:GetChildren() do
			local handle = v:IsA("Accessory") and v:FindFirstChild("Handle")
			local weld = handle and handle:FindFirstChildWhichIsA("JointInstance")

			if weld and weld.Part0 == handle and weld.Part1 then
				handle.CFrame = weld.Part1.CFrame * weld.C1 * weld.C0:Inverse()
			elseif weld and weld.Part0 then
				handle.CFrame = weld.Part0.CFrame * weld.C0 * weld.C1:Inverse()
			end
		end
	end

	local function copy(target)
		local archivable = target.Archivable

		target.Archivable = true

		local clone = target:Clone()

		target.Archivable = archivable

		return clone
	end

	preview.Focus = function()
		if not object then
			return
		end

		local boxCFrame, size

		if object:IsA("Model") then
			boxCFrame, size = object:GetBoundingBox()
		else
			boxCFrame, size = object.CFrame, object.Size
		end

		focus = boxCFrame.Position
		distance = math.max(size.X, size.Y, size.Z) / 2 / math.tan(math.rad(camera.FieldOfView) / 2) * 1.3
		updateCamera()
	end

	preview.SetObject = function(_, target, clone)
		if destroyed then
			return
		end

		request += 1

		local added = target and (clone == false and target or copy(target))

		if object and owned then
			object:Destroy()
		end

		object = added
		owned = clone ~= false

		if not object then
			return
		end

		for _, v in object:GetDescendants() do
			if v:IsA("LuaSourceContainer") or v:IsA("Sound") or v:IsA("ForceField") then
				v:Destroy()
			elseif v:IsA("BasePart") then
				v.Anchored = true
			end
		end

		if object:IsA("Model") then
			resetPose(object)
			object:PivotTo(CFrame.identity)
		elseif object:IsA("BasePart") then
			object.Anchored = true
			object.CFrame = CFrame.identity
		end

		object.Parent = world

		if autoFocus then
			preview.Focus()
		end
	end

	preview.SetCamera = function(_, newCamera)
		newCamera.Parent = viewport
		viewport.CurrentCamera = newCamera
		camera = newCamera
		syncOrbit()
	end

	preview.SetCameraCFrame = function(_, cframe)
		camera.CFrame = cframe
		syncOrbit()
	end

	preview.LookAt = function(_, position)
		position = position or object and (object:IsA("Model") and object:GetPivot().Position or object.Position) or Vector3.zero

		if (position - camera.CFrame.Position).Magnitude < 0.01 then
			return
		end

		focus = position
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, focus)
		syncOrbit()
	end

	preview.GetCameraCFrame = function()
		return camera.CFrame
	end

	preview.SetFieldOfView = function(_, fieldOfView)
		camera.FieldOfView = math.clamp(fieldOfView, 1, 120)
	end

	preview.Rotate = function(_, degrees, upDegrees)
		yaw += math.rad(degrees or 0)
		pitch = math.clamp(pitch + math.rad(upDegrees or 0), -1.4, 1.4)
		updateCamera()
	end

	preview.SetDistance = function(_, value)
		distance = math.max(value, 0.5)
		updateCamera()
	end

	preview.GetDistance = function()
		return object and distance or 0
	end

	preview.Zoom = function(_, studs)
		preview:SetDistance(distance - studs)
	end

	preview.SetInteractive = function(_, value)
		interactive = value and true or false
		drag = nil
	end

	preview.SetHeight = function(_, value)
		for _, v in section.Rows do
			if v.Object == row then
				v.Height = value
			end
		end

		row.Instance.Size = UDim2.new(1, 0, 0, value)
		section.Relayout()
	end

	local hitbox = createHitbox(row.Instance, ZIndex + 2)
	local scroll = row.Instance:FindFirstAncestorOfClass("ScrollingFrame")

	bind(hitbox.Instance.MouseEnter, function()
		if interactive and scroll then
			scroll.ScrollingEnabled = false
		end
	end)
	bind(hitbox.Instance.MouseLeave, function()
		scroll = row.Instance:FindFirstAncestorOfClass("ScrollingFrame") or scroll

		if scroll then
			scroll.ScrollingEnabled = next(vorelis.OpenFrames) == nil
		end
	end)
	bind(hitbox.Instance.InputChanged, function(input)
		if interactive and input.UserInputType == Enum.UserInputType.MouseWheel then
			preview:Zoom(input.Position.Z * distance * 0.1)
		end
	end)
	bind(hitbox.Instance.InputBegan, function(input)
		if interactive and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			drag = { Last = input.Position, Type = input.UserInputType, Input = input }
		end
	end)
	bind(UserInputService.InputChanged, function(input)
		if drag and (input == drag.Input or drag.Type == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - drag.Last

			drag.Last = input.Position
			preview:Rotate(-delta.X * 0.6, delta.Y * 0.4)
		end
	end)
	bind(UserInputService.InputEnded, function(input)
		if drag and input.UserInputType == drag.Type then
			drag = nil
		end
	end)

	local function loadCharacter(character)
		local started = request

		if not character or not character:WaitForChild("HumanoidRootPart", 5) then
			return
		end

		task.wait(1)

		if request == started then
			preview:SetObject(character)
			followed = request
		end
	end

	preview.Destroy = function()
		if destroyed then
			return
		end

		destroyed = true
		request += 1

		for _, connection in connections do
			connection:Disconnect()
		end

		local current = row.Instance:FindFirstAncestorOfClass("ScrollingFrame")

		if current then
			current.ScrollingEnabled = next(vorelis.OpenFrames) == nil
		end

		if object and owned then
			object:Destroy()
		end

		object = nil

		for index, v in section.Rows do
			if v.Object == row then
				table.remove(section.Rows, index)

				break
			end
		end

		row.Instance:Destroy()
		section.Relayout()
	end

	if config.Object then
		preview:SetObject(config.Object, config.Clone)
	else
		vorelis:Thread(function()
			loadCharacter(LocalPlayer.Character)
		end)
		bind(LocalPlayer.CharacterAdded, function(character)
			if request == followed then
				loadCharacter(character)
			end
		end)
	end

	return preview
end
vorelis.Divider = function(self)
	local row = self:AddRow(9)
	local line = createFrame({
		Parent = row.Instance,
		Pos = UDim2.fromOffset(15, 4),
		Size = UDim2.new(1, -30, 0, 1),
		Color = "Line",
		Z = row.Instance.ZIndex + 1
	})

	table.insert(self.Dividers, line)

	return line
end
vorelis.Paragraph = function(self, options)
	local config = options or {}
	local Width = self.Width
	local Content = config.Content or ""
	local contentSize = Content ~= "" and getTextBounds(Content, 13, Width - 30, vorelis.Font) or Vector2.new(0, 0)
	local row = self:AddRow(28 + (Content ~= "" and contentSize.Y + 8 or 4), 0, 1)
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

	if contentLabel then
		local entry = self.Rows[#self.Rows]

		entry.Measure = function()
			contentLabel.Instance.Size = UDim2.fromOffset(self.Width - 30, 1000)

			local height = math.ceil(contentLabel.Instance.TextBounds.Y / vorelis:GetScreenScale())

			contentLabel.Instance.Size = UDim2.new(1, -30, 0, height)

			return 36 + height
		end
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
local tooltipStamp = 0
local tooltipFrame, tooltipLabel

local tooltipShown = false

local function placeTooltip()
	local scale = vorelis:GetScreenScale()
	local mouse = UserInputService:GetMouseLocation() / scale
	local screen = vorelis.Holder.Instance.AbsoluteSize / scale
	local size = tooltipFrame.Instance.Size

	tooltipFrame.Instance.Position = UDim2.fromOffset(math.min(mouse.X + 12, screen.X - size.X.Offset - 8), math.min(mouse.Y + 18, screen.Y - size.Y.Offset - 8))
end

local function hideTooltip()
	tooltipStamp += 1

	if tooltipShown then
		tooltipShown = false
		tooltipFrame:FadeDescendants(false)
	end
end

local function showTooltip(text)
	if not tooltipFrame then
		tooltipFrame = createFrame({
			Parent = vorelis.Holder.Instance,
			Visible = false,
			Color = "ElementAlt",
			Round = 6,
			Z = 240
		})
		tooltipLabel = createText({
			Parent = tooltipFrame.Instance,
			Text = "",
			TextSize = 12,
			Wrapped = true,
			Pos = UDim2.fromOffset(9, 6),
			Size = UDim2.new(1, -18, 1, -12),
			Z = 241
		})
		vorelis:Connect(RunService.RenderStepped, function()
			if tooltipShown then
				placeTooltip()
			end
		end)
	end

	local bounds = getTextBounds(text, 12, 220, vorelis.Font)

	tooltipLabel.Instance.Text = text
	tooltipFrame.Instance.Size = UDim2.fromOffset(math.ceil(bounds.X) + 20, math.ceil(bounds.Y) + 12)
	placeTooltip()
	tooltipShown = true
	tooltipFrame:FadeDescendants(true)
end

local function extendElement(section, element, entry)
	local row = entry.Object.Instance
	local tooltip
	local connected = false

	element.Tooltip = function(self, text)
		tooltip = text

		if connected then
			return self
		end

		connected = true
		vorelis:Connect(row.MouseEnter, function()
			tooltipStamp += 1

			local stamp = tooltipStamp

			task.delay(0.25, function()
				local covered = not section.HostPopup and next(vorelis.OpenFrames) ~= nil

				if stamp == tooltipStamp and tooltip and not covered and row.Parent then
					showTooltip(tooltip)
				end
			end)
		end)
		vorelis:Connect(row.MouseLeave, hideTooltip)
		vorelis:Connect(UserInputService.InputBegan, function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseMovement then
				hideTooltip()
			end
		end)

		return self
	end

	element.DependsOn = function(self, toggle, expected)
		local wanted = expected ~= false
		local token = 0
		local full, trimTop, trimBottom

		local function finish(hidden)
			entry.Animating = false
			entry.Height, entry.TrimTop, entry.TrimBottom = full, trimTop, trimBottom
			entry.Hidden = hidden
			row.Size = UDim2.new(1, 0, 0, full)
			row.ClipsDescendants = false
			row.Visible = not hidden
			section.Relayout()
		end

		local function apply(value, instant)
			local hidden = value ~= wanted

			if (entry.Target or false) == hidden then
				return
			end

			entry.Target = hidden
			token += 1

			if not entry.Animating then
				full, trimTop, trimBottom = entry.Height, entry.TrimTop, entry.TrimBottom
			end

			if instant then
				finish(hidden)

				return
			end

			local current = token
			local start = entry.Animating and entry.Height / full or (hidden and 1 or 0)
			local goal = hidden and 0 or 1
			local began = os.clock()
			local connection

			entry.Animating = true
			entry.Hidden = false
			row.ClipsDescendants = true
			row.Visible = true

			local function step()
				local progress = math.min((os.clock() - began) / 0.18, 1)
				local alpha = start + (goal - start) * (1 - (1 - progress) ^ 3)

				entry.Height = math.round(full * alpha)
				entry.TrimTop = math.round(trimTop * alpha)
				entry.TrimBottom = math.round(trimBottom * alpha)
				row.Size = UDim2.new(1, 0, 0, entry.Height)
				section.Relayout()

				return progress >= 1
			end

			step()
			connection = vorelis:Connect(RunService.RenderStepped, function()
				if current ~= token then
					connection:Disconnect()
				elseif step() then
					connection:Disconnect()
					finish(hidden)
				end
			end)
		end

		table.insert(toggle.Listeners, apply)
		apply(toggle.Value, true)

		return self
	end
end

for _, kind in { "Toggle", "Slider", "RangeSlider", "Dropdown", "Textbox", "Button", "Colorpicker", "Paragraph" } do
	local make = vorelis[kind]

	vorelis[kind] = function(self, options, ...)
		local element = make(self, options, ...)
		local entry = self.Rows and self.Rows[#self.Rows]

		if type(element) == "table" and entry then
			extendElement(self, element, entry)

			if options and options.Tooltip then
				element:Tooltip(options.Tooltip)
			end
		end

		return element
	end
end

buildTabbox = function(box, options, context)
	local card = box.Frame
	local subSection = context.SubSection
	local tabs = {}
	local activeTab
	local token = 0
	local relayouting = false

	box.MaxHeight = options.MaxHeight

	local bar = createFrame({
		Parent = card.Instance,
		Transparency = 1,
		Size = UDim2.new(1, 0, 0, 34),
		Z = card.Instance.ZIndex + 1
	})
	local barZ = bar.Instance.ZIndex

	bar.Instance.BackgroundTransparency = 1
	createFrame({
		Parent = bar.Instance,
		Pos = UDim2.fromOffset(15, 33),
		Size = UDim2.new(1, -30, 0, 1),
		Color = "Line",
		Z = barZ
	})

	local underline = createFrame({
		Parent = bar.Instance,
		Pos = UDim2.fromOffset(15, 32),
		Size = UDim2.fromOffset(0, 2),
		Color = "Accent",
		Round = true,
		Z = barZ + 1
	})

	local function visibleHeight()
		if not activeTab then
			return 0
		end

		local limit = activeTab.MaxHeight or box.MaxHeight

		return math.min(activeTab.Height, limit or math.huge)
	end

	local function fitBody(tab)
		local scroll = tab.Body.Instance
		local height = tab == activeTab and visibleHeight() or tab.Height

		scroll.Size = UDim2.fromOffset(box.Width, height)
		scroll.CanvasSize = UDim2.fromOffset(0, tab.Height)
		scroll.ScrollingEnabled = tab.Height > height
	end

	local function resize()
		card.Instance.Size = UDim2.fromOffset(box.Width, box.Height)
		context.OnResize()
	end

	local function update()
		if activeTab then
			fitBody(activeTab)
		end

		box.Height = 34 + visibleHeight()
		resize()
	end

	local function layoutBar(instant)
		local width = (box.Width - 30) / math.max(#tabs, 1)
		local tweenInfo = instant and TweenInfo.new(0) or TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

		for index, tab in tabs do
			local x = math.round(15 + (index - 1) * width)
			local active = tab == activeTab
			local color = active and "Text" or "DimText"
			local iconWidth = tab.Icon and 15 or 0
			local gap = (tab.Icon and tab.Title) and 6 or 0
			local textWidth = math.max(0, math.min(tab.TextWidth, width - iconWidth - gap - 8))
			local start = math.max(0, math.round((width - iconWidth - gap - textWidth) / 2))

			tab.Button.Instance.Position = UDim2.fromOffset(x, 0)
			tab.Button.Instance.Size = UDim2.fromOffset(math.round(width), 32)

			if tab.Icon then
				tab.Icon.Instance.Position = UDim2.fromOffset(start, 9)
				tab.Icon:ChangeItemTheme({
					ImageColor3 = color
				})
				vorelis:Tween({
					ImageColor3 = vorelis.Theme[color]
				}, tweenInfo, tab.Icon.Instance)
			end

			if tab.Title then
				tab.Title.Instance.Position = UDim2.fromOffset(start + iconWidth + gap, 0)
				tab.Title.Instance.Size = UDim2.fromOffset(textWidth, 32)
				tab.Title:ChangeItemTheme({
					TextColor3 = color
				})
				vorelis:Tween({
					TextColor3 = vorelis.Theme[color]
				}, tweenInfo, tab.Title.Instance)
			end

			if active then
				vorelis:Tween({
					Position = UDim2.fromOffset(x, 32),
					Size = UDim2.fromOffset(math.round(width), 2)
				}, tweenInfo, underline.Instance)
			end
		end
	end

	local function select(tab)
		if activeTab == tab then
			return
		end

		vorelis:CloseAllPopups()

		local from = box.Height

		activeTab.Body.Instance.Visible = false
		activeTab = tab
		tab.Body.Instance.Visible = true
		fitBody(tab)
		tab.Body:FadeDescendants(true)
		layoutBar()

		token += 1

		local current = token
		local began = os.clock()
		local connection

		local function step()
			local progress = math.min((os.clock() - began) / 0.16, 1)
			local goal = 34 + visibleHeight()

			box.Height = math.round(from + (goal - from) * (1 - (1 - progress) ^ 3))
			resize()

			return progress >= 1
		end

		card.Instance.ClipsDescendants = true
		step()
		connection = vorelis:Connect(RunService.RenderStepped, function()
			if current ~= token then
				connection:Disconnect()
			elseif step() then
				connection:Disconnect()
				card.Instance.ClipsDescendants = false
			end
		end)
	end

	box.Relayout = function()
		if relayouting then
			return
		end

		relayouting = true

		for _, tab in tabs do
			tab.Section.Width = box.Width
			tab.Section.Relayout()
			fitBody(tab)
		end

		update()
		layoutBar(true)
		relayouting = false
	end

	box.SetMaxHeight = function(_, height)
		box.MaxHeight = height
		update()
	end

	box.Tab = function(_, tabOptions)
		local config = tabOptions or {}
		local tab = {
			Height = 8,
			MaxHeight = config.MaxHeight,
			TextWidth = config.Name and math.ceil(getTextBounds(config.Name, 13, 300, vorelis.Font).X) + 2 or 0
		}
		local section = setmetatable({
			SubSection = subSection,
			PageRef = context.PageRef,
			NameText = config.Name and box.NameText .. " · " .. config.Name or box.NameText,
			HostPopup = context.HostPopup
		}, vorelis)

		tab.Section = section
		tab.Body = createScroll({
			Parent = card.Instance,
			Pos = UDim2.fromOffset(0, 34),
			Size = UDim2.fromOffset(box.Width, 8),
			Z = card.Instance.ZIndex
		})
		tab.Body.Instance.Visible = false
		tab.Button = createFrame({
			Parent = bar.Instance,
			Transparency = 1,
			Size = UDim2.fromOffset(0, 32),
			Clips = true,
			Z = barZ
		})
		tab.Button.Instance.BackgroundTransparency = 1

		if config.Icon then
			tab.Icon = createImage({
				Parent = tab.Button.Instance,
				Icon = config.Icon,
				Size = UDim2.fromOffset(15, 15),
				Color = "DimText",
				Z = barZ + 1
			})
		end

		if config.Name then
			tab.Title = createText({
				Parent = tab.Button.Instance,
				Text = config.Name,
				TextSize = 13,
				Color = "DimText",
				Truncate = true,
				Z = barZ + 1
			})
		end

		createHitbox(tab.Button.Instance, barZ + 2):Connect("MouseButton1Down", function()
			select(tab)
		end)
		attachRows(section, tab.Body, box.Width, function(height)
			tab.Height = height

			if activeTab == tab and not relayouting then
				update()
			end
		end)
		section.Reveal = function()
			if context.Reveal then
				context.Reveal()
			end

			select(tab)
		end
		section.SetMaxHeight = function(_, height)
			tab.MaxHeight = height

			if activeTab == tab then
				update()
			end
		end
		table.insert(tabs, tab)

		if not activeTab then
			activeTab = tab
			tab.Body.Instance.Visible = true
		end

		update()
		layoutBar(true)

		return section
	end

	box.Height = 34
	resize()

	return box
end

vorelis.Tabbox = function(self, options)
	local config = options or {}
	local row = self:AddRow(42)
	local entry = self.Rows[#self.Rows]
	local card = createFrame({
		Parent = row.Instance,
		Pos = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(self.Width, 34),
		Transparency = 1,
		Z = row.Instance.ZIndex
	})

	card.Instance.BackgroundTransparency = 1

	local box = {
		Frame = card,
		Width = self.Width,
		Height = 34,
		NameText = self.NameText
	}
	local measuring = false

	buildTabbox(box, config, {
		Nested = true,
		SubSection = self.SubSection,
		PageRef = self.PageRef,
		HostPopup = self.HostPopup,
		Reveal = self.Reveal,
		OnResize = function()
			if entry.Height == box.Height then
				return
			end

			entry.Height = box.Height
			row.Instance.Size = UDim2.new(1, 0, 0, box.Height)

			if not measuring then
				self.Relayout()
			end
		end
	})
	entry.Measure = function()
		measuring = true

		if box.Width ~= self.Width then
			box.Width = self.Width
			box.Relayout()
		end

		measuring = false

		return box.Height
	end

	return box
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

	window.SidebarWidth = vorelis.SidebarWidth

	local contentWidth = vorelis.WindowWidth - window.SidebarWidth
	local contentHeight = vorelis.WindowHeight - 54
	local subSections = {}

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
		Color = "Text",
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
	items.SearchIcon = createImage({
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

	items.TabInfo = createText({
		Parent = items.MainFrame.Instance,
		Text = "",
		TextSize = 22,
		Pos = UDim2.fromOffset(225, 21),
		Size = UDim2.fromOffset(240, 22),
		Color = "DimText",
		Z = 3
	})
	items.HeaderArrow = createImage({
		Parent = items.MainFrame.Instance,
		Icon = "115907894584787",
		Rotation = 270,
		Pos = UDim2.fromOffset(280, 27),
		Size = UDim2.fromOffset(14, 10),
		Color = "DimText",
		Z = 3
	})
	items.SubInfo = createText({
		Parent = items.MainFrame.Instance,
		Text = "",
		TextSize = 22,
		Pos = UDim2.fromOffset(300, 21),
		Size = UDim2.fromOffset(240, 22),
		Z = 3
	})

	items.TabInfo.Instance.FontFace = Font.new(vorelis.Font.Family, Enum.FontWeight.Bold)
	items.SubInfo.Instance.FontFace = Font.new(vorelis.Font.Family, Enum.FontWeight.Bold)
	items.ContentArea = createFrame({
		Parent = items.MainFrame.Instance,
		Transparency = 1,
		Clips = true,
		Pos = UDim2.fromOffset(vorelis.SidebarWidth, 54),
		Size = UDim2.fromOffset(contentWidth, contentHeight),
		Z = 2
	})
	vorelis:MakeDraggable(items.MainFrame.Instance)
	table.insert(vorelis.Windows, window)

	local searchExpand = createHitbox(items.SearchBar.Instance, 8)

	searchExpand.Instance.Visible = false

	local function floatSearch(floating)
		if (window.SearchFloating or false) == floating then
			searchExpand.Instance.Visible = window.Collapsed and not floating or false
			items.SearchInput.Instance.Visible = floating or not window.Collapsed
			items.SearchIcon.Instance.Position = UDim2.fromOffset(window.Collapsed and not floating and 13 or 12, 9)

			return
		end

		local bar = items.SearchBar.Instance
		local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

		window.SearchFloating = floating
		window.SearchOffset = floating and 44 or 0
		searchExpand.Instance.Visible = window.Collapsed and not floating or false
		items.SearchInput.Instance.Visible = floating or not window.Collapsed
		items.SearchIcon.Instance.Position = UDim2.fromOffset(window.Collapsed and not floating and 13 or 12, 9)

		if floating then
			bar.Parent = items.MainFrame.Instance
			bar.Position = UDim2.fromOffset(8, 50)
			bar.Size = UDim2.fromOffset(window.SidebarWidth - 16, 34)
			vorelis:Tween({
				Position = UDim2.fromOffset(window.SidebarWidth + 15, 15),
				Size = UDim2.new(1, -(window.SidebarWidth + (isTouchOnly and 115 or 75)), 0, 35)
			}, tweenInfo, bar)
		else
			bar.Parent = items.TabsHolder.Instance
			bar.Size = UDim2.new(1, -16, 0, 34)
			bar.Position = UDim2.fromOffset(8, 24)
			vorelis:Tween({
				Position = UDim2.fromOffset(8, 50)
			}, tweenInfo, bar)
		end

		contentHeight = vorelis.WindowHeight - 54 - window.SearchOffset
		items.ContentArea.Instance.Size = UDim2.fromOffset(contentWidth, contentHeight)
		vorelis:Tween({
			Position = UDim2.fromOffset(window.SidebarWidth, 54 + window.SearchOffset)
		}, tweenInfo, items.ContentArea.Instance)
		window:PlaceHeader(tweenInfo)
		window:LayoutTabs()

		for _, subSection in subSections do
			if subSection.Active then
				subSection.Relayout()
			end
		end
	end

	local function setCollapsed(collapsed)
		if window.Collapsed == collapsed then
			return
		end

		window.Collapsed = collapsed
		window.SidebarWidth = collapsed and vorelis.CollapsedSidebarWidth or vorelis.SidebarWidth

		local tweenInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

		if collapsed then
			items.SearchInput.Instance.Text = ""
		end

		vorelis:Tween({
			Size = UDim2.new(0, window.SidebarWidth, 1, 0)
		}, tweenInfo, items.TabsHolder.Instance)
		vorelis:Tween({
			Position = UDim2.fromOffset(window.SidebarWidth, 54 + (window.SearchOffset or 0))
		}, tweenInfo, items.ContentArea.Instance)
		items.HubName.Instance.Visible = not collapsed
		floatSearch(false)

		for _, tab in window.Tabs do
			tab.Label.Instance.Visible = not collapsed
			tab.Icon.Instance.Position = UDim2.fromOffset(collapsed and 13 or 12, 9)

			for _, v in tab.SubSections do
				v.Nav.Label.Instance.Visible = not collapsed
				v.Nav.Icon.Instance.Position = UDim2.fromOffset(collapsed and 14 or 30, 8)
			end
		end

		window:PlaceHeader()
		window:LayoutTabs(true)
	end

	local function dockSearch()
		if window.SearchFloating and items.SearchInput.Instance.Text == "" and not items.SearchInput.Instance:IsFocused() then
			floatSearch(false)
		end
	end

	searchExpand:Connect("MouseButton1Down", function()
		vorelis:CloseAllPopups()
		floatSearch(true)
		task.defer(function()
			items.SearchInput.Instance:CaptureFocus()
		end)
	end)
	vorelis:Connect(items.SearchInput.Instance.FocusLost, function()
		task.defer(dockSearch)
	end)
	vorelis:Connect(items.SearchInput.Instance:GetPropertyChangedSignal("Text"), function()
		task.defer(dockSearch)
	end)

	window.Resize = function(_, width, height)
		vorelis.WindowWidth = width
		vorelis.WindowHeight = height
		setCollapsed(window.SidebarMode == "Minimal" or window.SidebarMode ~= "Full" and width < (window.Collapsed and 640 or 610))
		contentWidth = width - window.SidebarWidth
		contentHeight = height - 54 - (window.SearchOffset or 0)
		items.MainFrame.Instance.Size = UDim2.fromOffset(width, height)
		items.ContentArea.Instance.Size = UDim2.fromOffset(contentWidth, contentHeight)
		items.SettingsButton.Instance.Position = UDim2.fromOffset(width - (isTouchOnly and 90 or 50), 15)

		if items.CloseButton then
			items.CloseButton.Instance.Position = UDim2.fromOffset(width - 50, 15)
		end

		for _, subSection in subSections do
			if subSection.Active or not vorelis.Resizing then
				subSection.Relayout()
			end
		end
	end

	window.SetTabBar = function(_, mode)
		window.SidebarMode = mode

		local width = vorelis.WindowWidth

		if mode == "Full" and width < 620 then
			vorelis:CloseAllPopups()
			width = 660
		end

		window:Resize(width, vorelis.WindowHeight)
	end

	local grip = createFrame({
		Parent = items.MainFrame.Instance,
		Anchor = Vector2.new(1, 1),
		Pos = UDim2.new(1, -5, 1, -5),
		Size = UDim2.fromOffset(11, 11),
		Transparency = 1,
		Clips = true,
		Z = 8
	})
	local arc = createFrame({
		Parent = grip.Instance,
		Pos = UDim2.fromOffset(-9, -9),
		Size = UDim2.fromOffset(18, 18),
		Transparency = 1,
		Round = true,
		Z = 8
	})

	vorelis:Create("UIStroke", {
		Parent = arc.Instance,
		Color = vorelis.Theme.DimText,
		Thickness = 2
	}):AddToTheme({
		Color = "DimText"
	})
	local gripHitbox = createHitbox(items.MainFrame.Instance, 9)

	gripHitbox.Instance.AnchorPoint = Vector2.new(1, 1)
	gripHitbox.Instance.Position = UDim2.new(1, 0, 1, 0)
	gripHitbox.Instance.Size = UDim2.fromOffset(22, 22)

	local resizeStart
	local resizeTarget

	vorelis:Connect(gripHitbox.Instance.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		local main = items.MainFrame.Instance
		local screenScale = vorelis:GetScreenScale()
		local parentSize = main.Parent.AbsoluteSize / screenScale
		local center = Vector2.new(main.Position.X.Scale * parentSize.X + main.Position.X.Offset, main.Position.Y.Scale * parentSize.Y + main.Position.Y.Offset)
		local size = Vector2.new(vorelis.WindowWidth, vorelis.WindowHeight)

		vorelis:CloseAllPopups()
		vorelis:CloseSidePanel(window)
		vorelis.Resizing = true
		resizeTarget = size
		resizeStart = {
			Mouse = input.Position,
			IsMouse = input.UserInputType == Enum.UserInputType.MouseButton1,
			Size = size,
			Min = window.SidebarMode == "Full" and 620 or 430,
			Current = size,
			Corner = center - size / 2,
			Limit = parentSize
		}
	end)
	vorelis:Connect(UserInputService.InputChanged, function(input)
		if not resizeStart or resizeStart.Released or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then
			return
		end

		local delta = (input.Position - resizeStart.Mouse) / vorelis:GetScreenScale()
		local limit = resizeStart.Limit

		resizeTarget = Vector2.new(math.clamp(resizeStart.Size.X + delta.X, resizeStart.Min, math.max(resizeStart.Min, limit.X)), math.clamp(resizeStart.Size.Y + delta.Y, 420, math.max(420, limit.Y)))
	end)
	vorelis:Connect(RunService.RenderStepped, function(deltaTime)
		if not resizeStart then
			return
		end

		if resizeStart.IsMouse and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			resizeStart.Released = true
		end

		local current = resizeStart.Current:Lerp(resizeTarget, 1 - math.exp(-deltaTime * 20))
		local done = resizeStart.Released and (current - resizeTarget).Magnitude < 0.5

		if done then
			current = resizeTarget
		end

		resizeStart.Current = current

		local width, height = math.round(current.X / 2) * 2, math.round(current.Y / 2) * 2

		if width ~= vorelis.WindowWidth or height ~= vorelis.WindowHeight then
			local center = resizeStart.Corner + Vector2.new(width, height) / 2

			items.MainFrame.Instance.Position = UDim2.fromOffset(center.X, center.Y)
			window:Resize(width, height)
		end

		if done then
			resizeStart = nil
			vorelis.Resizing = false
			window:Resize(width, height)
		end
	end)
	vorelis:Connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if resizeStart then
				resizeStart.Released = true
			end
		end
	end)

	vorelis:Connect(UserInputService.WindowFocusReleased, function()
		if resizeStart then
			resizeStart.Released = true
		end
	end)

	local introTime = 0

	local function layoutBreadcrumb(tweenInfo)
		local X = items.TabInfo.Instance.TextBounds.X / vorelis:GetScreenScale()
		local left = window.SidebarWidth + 15
		local offset = window.SearchOffset or 0
		local targets = {
			[items.TabInfo.Instance] = UDim2.fromOffset(left, 21 + offset),
			[items.HeaderArrow.Instance] = UDim2.fromOffset(left + X + 10, 27 + offset),
			[items.SubInfo.Instance] = UDim2.fromOffset(left + X + 34, 21 + offset)
		}

		for object, position in targets do
			if tweenInfo then
				vorelis:Tween({
					Position = position
				}, tweenInfo, object)
			else
				object.Position = position
			end
		end
	end

	window.PlaceHeader = function(_, tweenInfo)
		layoutBreadcrumb(tweenInfo)

		if tweenInfo then
			task.delay(tweenInfo.Time + 0.02, layoutBreadcrumb)
		end
	end

	vorelis:Connect(items.TabInfo.Instance:GetPropertyChangedSignal("TextBounds"), function()
		if os.clock() - introTime > 0.6 then
			layoutBreadcrumb()
		end
	end)
	window.UpdateHeader = function(self, animate)
		items.TabInfo.Instance.Text = window.SelectedTab and window.SelectedTab.Name or ""
		items.SubInfo.Instance.Text = window.CurrentSub and window.CurrentSub.Name or ""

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

			local tweenInfo = TweenInfo.new(0.21, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

			items.TabInfo.Instance.Position = UDim2.fromOffset(window.SidebarWidth, 21 + (window.SearchOffset or 0))
			vorelis:Tween({
				Position = UDim2.fromOffset(window.SidebarWidth + 15, 21 + (window.SearchOffset or 0)),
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
	local openInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local closeInfo = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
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

		local copies = copy:GetDescendants()

		for index, object in main:GetDescendants() do
			if object:IsA("ScrollingFrame") then
				copies[index].CanvasPosition = object.CanvasPosition
			end
		end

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
		Size = UDim2.fromOffset(contentWidth - 30, 45),
		Transparency = 1,
		Round = 10,
		Z = 60
	})

	resultsFrame.Instance.BackgroundTransparency = 1

	local resultsScroll = createScroll({
		Parent = resultsFrame.Instance,
		AutoCanvas = true,
		Bar = 4,
		Pos = UDim2.fromOffset(0, 8),
		Size = UDim2.new(1, -2, 1, -16),
		Z = 61
	})

	vorelis:Create("UIListLayout", {
		Parent = resultsScroll.Instance,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 4)
	})

	local searchPopup = createPopup(resultsFrame, 60, function(offsetY)
		local screenScale = vorelis:GetScreenScale()
		local Instance_ = items.ContentArea.Instance

		return UDim2.fromOffset(Instance_.AbsolutePosition.X / screenScale + 15, (Instance_.AbsolutePosition.Y + Y) / screenScale - 8 + (offsetY or 0))
	end, function()
		return items.SearchBar.Instance
	end)
	searchPopup.NoDim = true
	searchPopup.DimsChildren = true
	searchPopup.OnToggle = function(open)
		items.ContentArea.Instance.Visible = not open

		if not open then
			window:UpdateHeader(false)
		end
	end

	local dimOverlay = createFrame({
		Parent = resultsFrame.Instance,
		RawColor = Color3.new(0, 0, 0),
		Transparency = 1,
		Visible = false,
		Size = UDim2.new(1, 0, 1, 0),
		Round = 15,
		Z = 69
	})

	vorelis:StampResting(dimOverlay.Instance, "BackgroundTransparency", 1)
	searchPopup.OnChildState = function()
		if hasOpenChild(searchPopup) then
			local main = items.MainFrame.Instance
			local screenScale = vorelis:GetScreenScale()
			local offset = (main.AbsolutePosition - resultsFrame.Instance.AbsolutePosition) / screenScale
			local size = main.AbsoluteSize / screenScale

			dimOverlay.Instance.Position = UDim2.fromOffset(math.round(offset.X), math.round(offset.Y))
			dimOverlay.Instance.Size = UDim2.fromOffset(math.round(size.X), math.round(size.Y))
			vorelis:StampResting(dimOverlay.Instance, "BackgroundTransparency", 0.6)
			dimOverlay.Instance.Visible = true
			vorelis:Tween({
				BackgroundTransparency = 0.6
			}, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), dimOverlay.Instance)
		else
			vorelis:StampResting(dimOverlay.Instance, "BackgroundTransparency", 1)
			vorelis:Tween({
				BackgroundTransparency = 1
			}, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), dimOverlay.Instance)
			task.delay(0.28, function()
				if not hasOpenChild(searchPopup) then
					dimOverlay.Instance.Visible = false
				end
			end)
		end
	end

	local resultRows = {}

	local function jumpTo(entry)
		entry.SubSection.Tab:Select()
		entry.SubSection.Tab:ShowSub(entry.SubSection)

		if entry.Page then
			entry.SubSection.SelectPage(entry.Page)
		end

		if entry.Reveal then
			entry.Reveal()
		end

		searchPopup:SetOpen(false)
		items.SearchInput.Instance.Text = ""
	end

	local function escapeRichText(text)
		return (string.gsub(text, "[<>&\"']", {
			["<"] = "&lt;",
			[">"] = "&gt;",
			["&"] = "&amp;",
			["\""] = "&quot;",
			["'"] = "&apos;"
		}))
	end

	local function highlight(text, query)
		local first, last = string.find(string.lower(text), query, 1, true)

		if not first then
			return escapeRichText(text)
		end

		return string.format('%s<font color="#%s">%s</font>%s', escapeRichText(string.sub(text, 1, first - 1)), vorelis.Theme.Accent:ToHex(), escapeRichText(string.sub(text, first, last)), escapeRichText(string.sub(text, last + 1)))
	end

	local function resultPath(entry)
		local parts = { entry.SubSection.Tab.Name, entry.SubSection.Name }

		if entry.Page then
			table.insert(parts, entry.Page.Name)
		end

		table.insert(parts, entry.SectionName)

		return table.concat(parts, "  ›  ")
	end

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

		local groups = {}
		local groupsByPath = {}

		for _, v in matches do
			local path = resultPath(v)

			if not groupsByPath[path] then
				groupsByPath[path] = { Path = path }
				table.insert(groups, groupsByPath[path])
			end

			table.insert(groupsByPath[path], v)
		end

		local ordered = {}

		for _, group in groups do
			for index, v in ipairs(group) do
				table.insert(ordered, { Entry = v, Header = index == 1 and group.Path or nil })
			end
		end

		local totalHeight = 0
		local order = 0

		for _, item in ordered do
			local v = item.Entry

			if item.Header then
				order += 1
				totalHeight += 24

				local header = createFrame({
					Parent = resultsScroll.Instance,
					Transparency = 1,
					Size = UDim2.new(1, -8, 0, 20),
					Z = 62
				})

				header.Instance.LayoutOrder = order
				createText({
					Parent = header.Instance,
					Text = item.Header,
					TextSize = 12,
					Size = UDim2.new(1, -24, 1, 0),
					Color = "DimText",
					Truncate = true,
					Z = 63
				})
				createImage({
					Parent = header.Instance,
					Icon = "arrow-up-right",
					Pos = UDim2.new(1, -14, 0, 3),
					Size = UDim2.fromOffset(13, 13),
					Color = "DimText",
					Z = 63
				})
				createHitbox(header.Instance, 65):Connect("MouseButton1Down", function()
					jumpTo(v)
				end)
				table.insert(resultRows, header)
			end

			order += 1
			totalHeight += 44

			local resultRow = createFrame({
				Parent = resultsScroll.Instance,
				Size = UDim2.new(1, -2, 0, 40),
				Color = "Section",
				Round = 8,
				Z = 62
			})

			resultRow.Instance.LayoutOrder = order

			local nameText = createText({
				Parent = resultRow.Instance,
				Text = "",
				Pos = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, v.Kind == "RangeSlider" and -212 or (v.Kind == "Slider" and -196 or -156), 1, 0),
				Truncate = true,
				Z = 63
			})

			nameText.Instance.RichText = true
			nameText.Instance.Text = highlight(v.Name, query)

			local checkbox
			local minBox
			local maxBox

			if v.Kind == "Toggle" then
				checkbox = v.Ref.IsSwitch and createSwitch(resultRow.Instance, UDim2.new(1, -44, 0, 11), 63) or createCheckbox(resultRow.Instance, UDim2.new(1, -28, 0, 12), 63)
				checkbox:SetVisual(v.Ref.Value, true)
			elseif v.Kind == "Slider" or v.Kind == "RangeSlider" then
				local isRange = v.Kind == "RangeSlider"
				local trackHolder = createFrame({
					Parent = resultRow.Instance,
					Pos = UDim2.new(1, -122, 0, 17),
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

				local valueLabel = createText({
					Parent = resultRow.Instance,
					Text = "",
					TextSize = 13,
					Pos = UDim2.new(1, isRange and -200 or -184, 0, 0),
					Size = UDim2.fromOffset(isRange and 68 or 52, 40),
					Align = Enum.TextXAlignment.Right,
					Color = "DimText",
					Z = 63
				})
				local showValue = createOdometer(valueLabel, "DimText")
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
						showValue(tostring(v.Ref.Min) .. " - " .. tostring(v.Ref.Max), v.Ref.Min + v.Ref.Max, instant)
					else
						vorelis:Tween({
							Size = UDim2.fromOffset(math.max((v.Ref.Value - v.Ref.MinValue) / span * 110, 4), 7)
						}, tweenInfo, fill.Instance)
						maxKnobLabel.Instance.Text = tostring(v.Ref.Value)
						showValue(tostring(v.Ref.Value), v.Ref.Value, instant)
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
					Position = UDim2.new(1, -127, 0, 10),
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
						Pos = UDim2.new(1, -123, 0, 7),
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
					Pos = UDim2.new(1, -123, 0, 7),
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
					Pos = UDim2.new(1, -138, 0, 7),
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
				createSwatch(resultRow.Instance, UDim2.new(1, -30, 0, 11), 63):SetColor(v.Ref.Value, v.Ref.Alpha)
			else
				createImage({
					Parent = resultRow.Instance,
					Icon = "chevron-right",
					Pos = UDim2.new(1, -26, 0, 13),
					Size = UDim2.fromOffset(14, 14),
					Color = "DimText",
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
						jumpTo(v)
					end
				end
			end)
			table.insert(resultRows, resultRow)
		end

		if #matches == 0 then
			totalHeight = 40

			local emptyLabel = createText({
				Parent = resultsScroll.Instance,
				Text = "No results",
				Size = UDim2.new(1, 0, 0, 40),
				Align = Enum.TextXAlignment.Center,
				Color = "DimText",
				Z = 62
			})

			table.insert(resultRows, emptyLabel)
		end

		vorelis:Tween({
			Size = UDim2.fromOffset(contentWidth - 30, math.clamp(totalHeight, 40, contentHeight - 28) + 16)
		}, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), resultsFrame.Instance)
	end

	vorelis:Connect(items.SearchInput.Instance:GetPropertyChangedSignal("Text"), function()
		local query = string.lower(items.SearchInput.Instance.Text)

		if query ~= "" then
			updateResults(query)
			searchPopup:SetOpen(true)
			items.TabInfo.Instance.Text = "Search"
			items.SubInfo.Instance.Text = items.SearchInput.Instance.Text

			return
		end

		searchPopup:SetOpen(false)
	end)

	local configsAnchor = {}
	local configsFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(300, 392),
		Color = "Section",
		Round = 10,
		Z = 57
	})
	local configsPopup = createPopup(configsFrame, 57, function()
		return configsAnchor.Position()
	end, function()
		return configsAnchor.Row.Instance
	end)
	local configRows = {}
	local boldFont = Font.new(vorelis.Font.Family, Enum.FontWeight.Bold)

	createBackHeader(configsFrame.Instance, "Configs", 58, function()
		configsPopup:SetOpen(false)
	end)

	local countLabel = createText({
		Parent = configsFrame.Instance,
		Text = "",
		TextSize = 12,
		Pos = UDim2.new(1, -116, 0, 15),
		Size = UDim2.fromOffset(100, 18),
		Align = Enum.TextXAlignment.Right,
		Color = "DimText",
		Z = 58
	})

	local function createField(y, iconName, placeholder, width)
		local box = createFrame({
			Parent = configsFrame.Instance,
			Pos = UDim2.fromOffset(16, y),
			Size = UDim2.fromOffset(width, 30),
			Color = "Element",
			Round = 7,
			Clips = true,
			Z = 58
		})

		createImage({
			Parent = box.Instance,
			Icon = iconName,
			Pos = UDim2.fromOffset(9, 8),
			Size = UDim2.fromOffset(14, 14),
			Color = "DimText",
			Z = 59
		})

		return createTextBox({
			Parent = box.Instance,
			Placeholder = placeholder,
			TextSize = 13,
			Pos = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -36, 1, 0),
			Z = 59
		})
	end

	local searchInput = createField(48, "search", "Search configs", 268)
	local configScroll = createScroll({
		Parent = configsFrame.Instance,
		AutoCanvas = true,
		Pos = UDim2.fromOffset(0, 88),
		Size = UDim2.new(1, 0, 1, -183),
		Z = 58
	})

	vorelis:Create("UIPadding", {
		Parent = configScroll.Instance,
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2)
	})
	vorelis:Create("UIListLayout", {
		Parent = configScroll.Instance,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 6)
	})

	local emptyLabel = createText({
		Parent = configsFrame.Instance,
		Text = "",
		TextSize = 13,
		Pos = UDim2.fromOffset(0, 88),
		Size = UDim2.new(1, 0, 0, 40),
		Align = Enum.TextXAlignment.Center,
		Color = "DimText",
		Z = 58
	})

	createFrame({
		Parent = configsFrame.Instance,
		Pos = UDim2.new(0, 16, 1, -94),
		Size = UDim2.new(1, -32, 0, 1),
		Color = "Line",
		Z = 58
	})
	local nameInput = createField(0, "plus", "New config name", 194)

	nameInput.Instance.Parent.Position = UDim2.new(0, 16, 1, -44)

	local createButtonBox = createFrame({
		Parent = configsFrame.Instance,
		Pos = UDim2.new(1, -82, 1, -44),
		Size = UDim2.fromOffset(66, 30),
		Color = "Accent",
		Round = 7,
		Clips = true,
		Z = 58
	})
	local createLabelText = createText({
		Parent = createButtonBox.Instance,
		Text = "Create",
		TextSize = 13,
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Z = 59
	})

	createLabelText:ChangeItemTheme({
		TextColor3 = function()
			return vorelis.Theme.CheckColor
		end
	})
	createLabelText.Instance.TextColor3 = vorelis.Theme.CheckColor

	local importInput = createField(0, "clipboard", "Paste config to import", 194)

	importInput.Instance.Parent.Position = UDim2.new(0, 16, 1, -82)

	local importButtonBox = createFrame({
		Parent = configsFrame.Instance,
		Pos = UDim2.new(1, -82, 1, -82),
		Size = UDim2.fromOffset(66, 30),
		Color = "Element",
		Round = 7,
		Clips = true,
		Z = 58
	})

	createText({
		Parent = importButtonBox.Instance,
		Text = "Import",
		TextSize = 13,
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Z = 59
	})

	local function visibleRows()
		local count = 0

		for _, v in configRows do
			if v.Row.Instance.Visible then
				count += 1
			end
		end

		return count
	end

	local function resizeConfigs()
		local shown = visibleRows()
		local size = UDim2.fromOffset(300, 183 + math.clamp(shown * 54, 48, 209))

		countLabel.Instance.Text = #configRows == 1 and "1 config" or #configRows .. " configs"
		emptyLabel.Instance.Text = shown > 0 and "" or (#configRows == 0 and "No configs yet" or "No matches")

		if configsPopup.IsOpen then
			vorelis:Tween({
				Size = size
			}, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), configsFrame.Instance)
		else
			configsFrame.Instance.Size = size
		end
	end

	local function highlightSelected()
		for _, v in configRows do
			local selected = v.Name == vorelis.SelectedConfig
			local auto = v.Name == vorelis:GetAutoload()
			local autoColor = auto and "Accent" or "DimText"

			v.AutoIcon:ChangeItemTheme({
				ImageColor3 = autoColor
			})
			v.AutoIcon.Instance.ImageColor3 = vorelis.Theme[autoColor]
			v.Status.Instance.Text = (selected and "Loaded" or "Click to load") .. (auto and " · Auto" or "")
			v.Status:ChangeItemTheme({
				TextColor3 = selected and "Accent" or "DimText"
			})
			v.Status.Instance.TextColor3 = vorelis.Theme[selected and "Accent" or "DimText"]
			vorelis:StampResting(v.Stroke.Instance, "Transparency", selected and 0 or 1)
			vorelis:Tween({
				Transparency = selected and 0 or 1
			}, nil, v.Stroke.Instance)
		end
	end

	local function filterConfigs()
		local query = string.lower(searchInput.Instance.Text)

		for _, v in configRows do
			v.Row.Instance.Visible = query == "" or string.find(string.lower(v.Name), query, 1, true) ~= nil
		end

		resizeConfigs()
	end

	vorelis:Connect(searchInput.Instance:GetPropertyChangedSignal("Text"), filterConfigs)

	local function notify(description, iconName)
		vorelis:Notification({
			Name = "Configs",
			Description = description,
			Icon = iconName
		})
	end

	local reloadConfigs

	local function createRowButton(parent, x, iconName, color, onClick)
		local button = createFrame({
			Parent = parent,
			Pos = UDim2.new(1, x, 0, 11),
			Size = UDim2.fromOffset(26, 26),
			Color = "Section",
			Round = 6,
			Z = 62
		})
		local icon = createImage({
			Parent = button.Instance,
			Icon = iconName,
			Pos = UDim2.fromOffset(6, 6),
			Size = UDim2.fromOffset(14, 14),
			Color = color,
			Z = 63
		})

		createHitbox(button.Instance, 64):Connect("MouseButton1Down", onClick)

		return icon
	end

	local function addConfigRow(configName)
		local configRow = createFrame({
			Parent = configScroll.Instance,
			Size = UDim2.fromOffset(268, 48),
			Color = "Element",
			Round = 8,
			Z = 59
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
			TextSize = 13,
			Pos = UDim2.fromOffset(12, 7),
			Size = UDim2.new(1, -140, 0, 17),
			Truncate = true,
			Z = 60
		})

		local status = createText({
			Parent = configRow.Instance,
			Text = "",
			TextSize = 11,
			Pos = UDim2.fromOffset(12, 26),
			Size = UDim2.new(1, -140, 0, 14),
			Color = "DimText",
			Z = 60
		})

		createHitbox(configRow.Instance, 61):Connect("MouseButton1Down", function()
			if not vorelis:ConfigExists(configName) then
				reloadConfigs()

				return
			end

			vorelis.SelectedConfig = configName
			highlightSelected()
			vorelis:ApplyConfig(configName)
			notify("Loaded \"" .. configName .. "\".", "check")
		end)
		createRowButton(configRow.Instance, -62, "save", "Text", function()
			vorelis:SaveConfig(configName)
			vorelis.SelectedConfig = configName
			highlightSelected()
			notify("Saved current values into \"" .. configName .. "\".", "save")
		end)

		createRowButton(configRow.Instance, -92, "copy", "DimText", function()
			local copied = vorelis:ExportConfig(configName)

			notify(copied and "Copied \"" .. configName .. "\" to clipboard." or "Clipboard is not available.", copied and "check" or "alert-triangle")
		end)

		local autoIcon = createRowButton(configRow.Instance, -122, "zap", "DimText", function()
			local enable = vorelis:GetAutoload() ~= configName

			vorelis:SetAutoload(enable and configName or nil)
			highlightSelected()
			notify(enable and "\"" .. configName .. "\" loads on start." or "Auto load turned off.", "zap")
		end)

		createRowButton(configRow.Instance, -32, "trash-2", "DimText", function()
			vorelis:Confirm({
				Title = "Delete config?",
				Description = "\"" .. configName .. "\" will be removed.",
				Confirm = "Delete",
				Host = configsPopup,
				Anchor = configRow.Instance,
				Callback = function()
					vorelis:DeleteConfig(configName)
					notify("Deleted \"" .. configName .. "\".", "trash-2")
					reloadConfigs()
				end
			})
		end)
		table.insert(configRows, {
			Name = configName,
			Row = configRow,
			Stroke = rowStroke,
			Status = status,
			AutoIcon = autoIcon
		})
	end

	reloadConfigs = function()
		for _, v in configRows do
			v.Row.Instance:Destroy()
		end

		configRows = {}

		for _, name in vorelis:ListConfigs() do
			addConfigRow(name)
		end

		highlightSelected()
		filterConfigs()
	end

	local function createConfig()
		ripple(createButtonBox.Instance)

		local configName = string.gsub(nameInput.Instance.Text, "[^%w _%-]", "")

		if configName == "" then
			notify("Enter a config name first.", "alert-triangle")

			return
		end

		if vorelis:ConfigExists(configName) then
			notify("\"" .. configName .. "\" already exists.", "alert-triangle")

			return
		end

		writefile(vorelis:ConfigPath(configName), vorelis:GetConfig())
		nameInput.Instance.Text = ""
		vorelis.SelectedConfig = configName
		reloadConfigs()
		notify("Created \"" .. configName .. "\".", "plus")
	end

	createHitbox(createButtonBox.Instance, 60):Connect("MouseButton1Down", createConfig)
	createHitbox(importButtonBox.Instance, 60):Connect("MouseButton1Down", function()
		ripple(importButtonBox.Instance)

		local imported = vorelis:ImportConfig(nameInput.Instance.Text, importInput.Instance.Text)

		if not imported then
			notify("That text is not a Vorelis config.", "alert-triangle")

			return
		end

		importInput.Instance.Text = ""
		nameInput.Instance.Text = ""
		reloadConfigs()
		notify("Imported \"" .. imported .. "\".", "check")
	end)
	vorelis:Connect(nameInput.Instance.FocusLost, function(enterPressed)
		if enterPressed then
			createConfig()
		end
	end)
	local settingsFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(300, 392),
		Color = "Section",
		Round = 10,
		Z = 45
	})
	local function getSettingsSubPlacement(frame)
		return getPositionCentered(items.MainFrame, 0, 300, frame.Size.Y.Offset)
	end

	local headerArea = createFrame({
		Parent = items.MainFrame.Instance,
		Transparency = 1,
		Size = UDim2.new(1, 0, 0, 54),
		Z = 1
	})
	local settingsPopup = createPopup(settingsFrame, 45, function(offsetX)
		return getPositionCentered(items.MainFrame, offsetX, 300, settingsFrame.Instance.Size.Y.Offset)
	end, function()
		return items.SettingsButton.Instance
	end)

	settingsPopup.DimsChildren = true
	settingsPopup.Follow = true
	settingsPopup.KeepOver = headerArea.Instance
	local function createGroup(y, rows)
		return createFrame({
			Parent = settingsFrame.Instance,
			Pos = UDim2.fromOffset(8, y),
			Size = UDim2.fromOffset(284, rows * 38),
			Transparency = 1,
			Z = 46
		})
	end

	createText({
		Parent = settingsFrame.Instance,
		Text = "Settings",
		Pos = UDim2.fromOffset(16, 14),
		Size = UDim2.fromOffset(268, 18),
		Z = 47
	}).Instance.FontFace = Font.new(vorelis.Font.Family, Enum.FontWeight.Bold)
	local avatar = vorelis:Create("ImageLabel", {
		Parent = settingsFrame.Instance,
		Name = "\0",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 48),
		Size = UDim2.fromOffset(35, 35),
		ZIndex = 47,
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
		Pos = UDim2.fromOffset(62, 49),
		Size = UDim2.fromOffset(225, 16),
		Truncate = true,
		Z = 47
	})
	local userNameLabel = createText({
		Parent = settingsFrame.Instance,
		Text = "@" .. LocalPlayer.Name,
		TextSize = 12,
		Pos = UDim2.fromOffset(62, 67),
		Size = UDim2.fromOffset(225, 14),
		Color = "DimText",
		Truncate = true,
		Z = 47
	})
	local function createDivider(y)
		createFrame({
			Parent = settingsFrame.Instance,
			Pos = UDim2.fromOffset(16, y),
			Size = UDim2.fromOffset(268, 1),
			Color = "Line",
			Z = 46
		})
	end

	createDivider(94)

	local interfaceGroup = createGroup(102, 5)

	createDivider(300)

	local dataGroup = createGroup(308, 2)

	local function createSettingRow(group, positionY, iconName, label)
		local settingRow = createFrame({
			Parent = group.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(6, positionY),
			Size = UDim2.fromOffset(272, 38),
			Z = 47
		})

		settingRow.Instance.BackgroundTransparency = 1
		createImage({
			Parent = settingRow.Instance,
			Icon = iconName,
			Pos = UDim2.fromOffset(2, 12),
			Size = UDim2.fromOffset(14, 14),
			Color = "DimText",
			Z = 48
		})
		createText({
			Parent = settingRow.Instance,
			Text = label,
			TextSize = 13,
			Pos = UDim2.fromOffset(24, 0),
			Size = UDim2.fromOffset(100, 38),
			Z = 48
		})

		local value = createText({
			Parent = settingRow.Instance,
			Text = "",
			TextSize = 12,
			Pos = UDim2.new(1, -96, 0, 0),
			Size = UDim2.fromOffset(78, 38),
			Align = Enum.TextXAlignment.Right,
			Color = "DimText",
			Truncate = true,
			Z = 48
		})
		local arrow = createImage({
			Parent = settingRow.Instance,
			Icon = "115907894584787",
			Rotation = 270,
			Pos = UDim2.new(1, -12, 0, 15),
			Size = UDim2.fromOffset(11, 8),
			Color = "DimText",
			Z = 48
		})

		return settingRow, arrow, value
	end

	local scaleRow, scaleArrow, scaleValue = createSettingRow(interfaceGroup, 0, "move", "Scale")

	scaleValue.Instance.Text = "100%"
	local scaleHitbox = createHitbox(scaleRow.Instance, 48)
	local scaleList

	scaleList = createOptionList(function()
		return scaleRow.Instance
	end, 55, function()
		return getSettingsSubPlacement(scaleList.Items.Frame.Instance)
	end)

	scaleList.Host = settingsPopup
	scaleList.FixedWidth = 300
	scaleList.PageHeight = 392
	scaleList.Follow = true
	scaleList.HidesHost = true
	createBackHeader(scaleList.Items.Frame.Instance, "Scale", 60, function()
		scaleList:SetOpen(false)
	end)

	local scaleValues = {
		["80%"] = 0.8,
		["100%"] = 1,
		["110%"] = 1.1,
		["125%"] = 1.25,
		["150%"] = 1.5
	}

	for _, v in {
		"80%",
		"100%",
		"110%",
		"125%",
		"150%"
	}, nil, nil do
		scaleList:AddRow(v):Set(v == "100%", true)
	end

	scaleList.OnPick = function(row)
		for _, v in scaleList.Order, nil, nil do
			v:Set(v == row, true)
		end

		scaleValue.Instance.Text = row.Name
		scaleList:SetOpen(false)
		vorelis:SetUIScale(scaleValues[row.Name] or 1)
	end
	scaleHitbox:Connect("MouseButton1Down", function()
		scaleList:SetOpen(not scaleList.IsOpen)
	end)

	local styleRow, styleArrow, styleValue = createSettingRow(interfaceGroup, 38, "sliders-horizontal", "Menu style")

	styleValue.Instance.Text = vorelis.PresetName or ""
	local styleHitbox = createHitbox(styleRow.Instance, 48)
	local styleList

	styleList = createOptionList(function()
		return styleRow.Instance
	end, 55, function()
		return getSettingsSubPlacement(styleList.Items.Frame.Instance)
	end)

	styleList.Host = settingsPopup
	styleList.FixedWidth = 300
	styleList.PageHeight = 392
	styleList.Follow = true
	styleList.HidesHost = true
	createBackHeader(styleList.Items.Frame.Instance, "Menu style", 60, function()
		styleList:SetOpen(false)
	end)

	for _, v in vorelis.PresetList, nil, nil do
		local row = styleList:AddRow(v)

		row.Preset = v
		row:Set(v == vorelis.PresetName, true)
	end

	vorelis:OnPresetChanged(function(name)
		styleValue.Instance.Text = name

		for _, row in styleList.Order, nil, nil do
			row:Set(row.Preset == name)
		end
	end)

	styleList.OnPick = function(row)
		vorelis:SetPreset(row.Preset)
		styleList:SetOpen(false)
	end
	styleHitbox:Connect("MouseButton1Down", function()
		styleList:SetOpen(not styleList.IsOpen)
	end)

	local menuKeyRow, menuKeyArrow = createSettingRow(interfaceGroup, 76, "keyboard", "Menu keybind")

	menuKeyArrow.Instance.Visible = false

	local menuKeyBadge = createFrame({
		Parent = menuKeyRow.Instance,
		Anchor = Vector2.new(1, 0.5),
		Pos = UDim2.new(1, -1, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		Color = "Element",
		Round = 6,
		Z = 48
	})
	local menuKeyLabel = createText({
		Parent = menuKeyBadge.Instance,
		Text = "",
		TextSize = 12,
		Size = UDim2.new(1, 0, 1, 0),
		Align = Enum.TextXAlignment.Center,
		Truncate = true,
		Z = 49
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

	local displayRow, displayArrow = createSettingRow(interfaceGroup, 114, "eye", "Display")
	local displayFrame = createFrame({
		Parent = vorelis.UnusedHolder.Instance,
		Visible = false,
		Size = UDim2.fromOffset(300, 200),
		Color = "Section",
		Round = 10,
		Z = 55
	})
	local displayPopup = createPopup(displayFrame, 55, function()
		return getSettingsSubPlacement(displayFrame.Instance)
	end, function()
		return displayRow.Instance
	end)

	displayPopup.Host = settingsPopup
	displayPopup.Follow = true
	displayPopup.HidesHost = true
	createBackHeader(displayFrame.Instance, "Display", 56, function()
		displayPopup:SetOpen(false)
	end)
	createHitbox(displayRow.Instance, 48):Connect("MouseButton1Down", function()
		displayPopup:SetOpen(not displayPopup.IsOpen)
	end)

	local function createHideRow(positionY, label, value, onClick)
		local hideRow = createFrame({
			Parent = displayFrame.Instance,
			Transparency = 1,
			Pos = UDim2.fromOffset(14, positionY * 6 / 5 + 42),
			Size = UDim2.fromOffset(272, 36),
			Z = 56
		})

		createText({
			Parent = hideRow.Instance,
			Text = label,
			Pos = UDim2.fromOffset(2, 0),
			Size = UDim2.fromOffset(224, 36),
			Z = 57
		})

		local switch = createSwitch(hideRow.Instance, UDim2.new(1, -32, 0, 9), 57)

		switch:SetVisual(value, true)
		createHitbox(hideRow.Instance, 60):Connect("MouseButton1Down", function()
			switch:SetVisual(onClick())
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
	local tabBarRow, tabBarArrow, tabBarValue = createSettingRow(interfaceGroup, 152, "panel-left", "Tab bar")
	local nextTabBar = { Dynamic = "Full", Full = "Minimal", Minimal = "Dynamic" }

	tabBarValue.Instance.Text = "Dynamic"
	createHitbox(tabBarRow.Instance, 48):Connect("MouseButton1Down", function()
		window:SetTabBar(nextTabBar[window.SidebarMode or "Dynamic"])
		tabBarValue.Instance.Text = window.SidebarMode
	end)
	tabBarArrow.Instance.Rotation = 270

	local configsRow, configsArrow = createSettingRow(dataGroup, 0, "folder", "Configs")

	local unloadRow, unloadArrow = createSettingRow(dataGroup, 38, "log-out", "Unload")

	unloadArrow.Instance.Visible = false
	createHitbox(unloadRow.Instance, 48):Connect("MouseButton1Down", function()
		vorelis:Confirm({
			Title = "Unload Vorelis?",
			Description = "Active toggles are turned off and the menu closes.",
			Confirm = "Unload",
			Host = settingsPopup,
			Anchor = unloadRow.Instance,
			Callback = function()
				vorelis:Unload()
			end
		})
	end)

	configsAnchor.Row = configsRow
	configsAnchor.Position = function()
		return getSettingsSubPlacement(configsFrame.Instance)
	end
	configsPopup.Host = settingsPopup
	configsPopup.Follow = true
	configsPopup.HidesHost = true
	createHitbox(configsRow.Instance, 48):Connect("MouseButton1Down", function()
		if not configsPopup.IsOpen then
			reloadConfigs()
		end

		configsPopup:SetOpen(not configsPopup.IsOpen)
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
			Z = 225
		})

		table.insert(vorelis.Floating, bar.Instance)
		bar.Instance.AutomaticSize = Enum.AutomaticSize.X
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
			Color = "Text",
			Size = UDim2.fromOffset(24, 24),
			Z = 226
		})

		barIcon.Instance.LayoutOrder = nextLayoutOrder()
		vorelis:Thread(function()
			vorelis:UseFallbackIcon(barIcon, window.Icon)
		end)

		local barTitle = createText({
			Parent = bar.Instance,
			Text = window.Name,
			Size = UDim2.new(0, 0, 1, 0),
			Z = 226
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
				Z = 226
			}).Instance.LayoutOrder = nextLayoutOrder()
		end
		local function addStat(text)
			local stat = createText({
				Parent = bar.Instance,
				Text = text,
				TextSize = 13,
				Size = UDim2.fromOffset(0, 16),
				Color = "DimText",
				Z = 226
			})

			stat.Instance.LayoutOrder = nextLayoutOrder()

			return stat
		end
		local function addCounter(text, value)
			local stat = addStat("")

			stat.Instance.AutomaticSize = Enum.AutomaticSize.None

			local roll = createOdometer(stat, "DimText")
			local function show(newText, newValue, instant)
				stat.Instance.Size = UDim2.fromOffset(math.ceil(getTextBounds(newText, 13, 1000, vorelis.Font).X), 16)
				roll(newText, newValue, instant)
			end

			show(text, value, true)

			return show
		end

		addSeparator()

		local gameLabel = addStat("...")

		gameLabel.Instance.AutomaticSize = Enum.AutomaticSize.X

		addSeparator()

		local showFps = addCounter("0 fps", 0)

		addSeparator()

		local showPing = addCounter("0 ms", 0)

		addSeparator()

		local showClock = addCounter(os.date("%H:%M:%S"), os.time())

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
			while task.wait(1) do
				showFps(tostring(frameCount) .. " fps", frameCount)
				frameCount = 0

				local ping = 0

				pcall(function()
					ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
				end)
				showPing(tostring(ping) .. " ms", ping)
				showClock(os.date("%H:%M:%S"), os.time())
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
		window:LayoutTabs(true)

		local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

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
		}, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), items.HubIcon.Instance)
		task.delay(0.06, function()
			items.HubName.Instance.Position = UDim2.fromOffset(31, 15)
			vorelis:Tween({
				Position = UDim2.fromOffset(51, 15),
				TextTransparency = 0
			}, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), items.HubName.Instance)
		end)

		for k, v in window.SidebarOrder, nil, nil do
			task.delay(0.15 + k * 0.055, function()
				v.Object.Instance.Position = UDim2.fromOffset(v.X - 20, v.Y)
				vorelis:Tween({
					Position = UDim2.fromOffset(v.X, v.Y)
				}, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), v.Object.Instance)
				v.Object:FadeDescendants(true)
			end)
		end

		task.delay(0.25, function()
			for _, v in {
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
	items.SubTray = createFrame({
		Parent = items.TabsHolder.Instance,
		Visible = false,
		Pos = UDim2.fromOffset(8, 0),
		Size = UDim2.fromOffset(42, 0),
		Color = "Element",
		Transparency = 0.45,
		Round = 12,
		Z = 3
	})

	window.LayoutTabs = function(self, instant)
		local tweenInfo = instant and TweenInfo.new(0) or TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		local y = window.SearchFloating and 50 or 96
		local trayTop, trayBottom

		local function place(object, positionY)
			vorelis:Tween({
				Position = UDim2.fromOffset(8, positionY)
			}, tweenInfo, object.Instance)
		end

		for _, tab in window.Tabs, nil, nil do
			local expanded = window.IntroPlayed and window.SelectedTab == tab and #tab.SubSections > 1

			tab.Order.Y = y
			place(tab.Frame, y)

			local merged = expanded and window.Collapsed
			local background = window.SelectedTab == tab and not merged and 0.45 or 1

			if merged then
				trayTop = y
			end

			vorelis:StampResting(tab.Frame.Instance, "BackgroundTransparency", background)
			vorelis:Tween({
				BackgroundTransparency = background
			}, tweenInfo, tab.Frame.Instance)

			y += 38

			for _, v in tab.SubSections, nil, nil do
				local nav = v.Nav

				if expanded then
					local color = window.CurrentSub == v and "Text" or "DimText"
					local iconColor = window.Collapsed and window.CurrentSub == v and "Accent" or color

					trayBottom = y + 30

					nav.Icon:ChangeItemTheme({
						ImageColor3 = iconColor
					})
					nav.Label:ChangeItemTheme({
						TextColor3 = color
					})
					vorelis:Tween({
						ImageColor3 = vorelis.Theme[iconColor]
					}, tweenInfo, nav.Icon.Instance)
					vorelis:Tween({
						TextColor3 = vorelis.Theme[color]
					}, tweenInfo, nav.Label.Instance)

					if nav.Shown then
						place(nav.Frame, y)
					else
						nav.Shown = true
						nav.Frame.Instance.Position = UDim2.fromOffset(8, y)
						nav.Frame:FadeDescendants(true)
					end

					y += 32
				elseif nav.Shown then
					nav.Shown = false
					nav.Frame:CancelFade()
					nav.Frame:ResetFade()
					nav.Frame.Instance.Visible = false
				end
			end
		end

		local tray = items.SubTray.Instance

		tray.Visible = trayTop ~= nil and trayBottom ~= nil

		if tray.Visible then
			vorelis:Tween({
				Position = UDim2.fromOffset(8, trayTop),
				Size = UDim2.fromOffset(42, trayBottom - trayTop + 2)
			}, tweenInfo, tray)
		end
	end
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

		selectedTab.Frame = tabFrame
		selectedTab.Icon = tabIcon
		selectedTab.Label = tabLabel
		selectedTab.IconName = config.Icon or "box"
		selectedTab.Order = {
			Object = tabFrame,
			X = 8,
			Y = tabY
		}
		table.insert(window.SidebarOrder, selectedTab.Order)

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

			window:LayoutTabs()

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
			window:LayoutTabs()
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

			local columns = {}

			local function createColumn()
				local scroll = createScroll({
					Parent = page.Instance,
					Size = UDim2.fromOffset(0, 0),
					Z = 2
				})

				vorelis.PageScrolls[scroll.Instance] = true

				return {
					Scroll = scroll,
					Sections = {}
				}
			end

			columns[1] = createColumn()

			if not subSection.OneColumn then
				columns[2] = createColumn()
			end

			subSection.Columns = columns

			local wasSplit = contentWidth >= 520
			local slideUntil = 0

			local function place(object, goal)
				local remaining = slideUntil - os.clock()

				if remaining > 0 then
					vorelis:Tween(goal, TweenInfo.new(remaining, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), object)
				else
					for property, value in goal do
						object[property] = value
					end
				end
			end

			local function getSectionWidth()
				if not subSection.OneColumn and contentWidth >= (wasSplit and 500 or 530) then
					return math.floor(contentWidth / 2) - 20, true
				end

				return contentWidth - 30, false
			end

			local relayouting = false
			local pages = {}
			local activePage
			local pageBar, pageLine

			local function layoutPages(instant)
				local tweenInfo = instant and TweenInfo.new(0) or TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				local offset = 0

				for _, v in pages do
					local active = v == activePage
					local width = active and v.TextWidth + 22 or 16
					local color = active and "Text" or "DimText"

					v.Icon:ChangeItemTheme({
						ImageColor3 = color
					})
					vorelis:Tween({
						ImageColor3 = vorelis.Theme[color]
					}, tweenInfo, v.Icon.Instance)
					vorelis:Tween({
						Position = UDim2.fromOffset(offset, 0),
						Size = UDim2.fromOffset(width, 24)
					}, tweenInfo, v.Button.Instance)

					if active then
						vorelis:Tween({
							Position = UDim2.fromOffset(offset, 24),
							Size = UDim2.fromOffset(width, 2)
						}, tweenInfo, pageLine.Instance)
					end

					offset += width + 20
				end
			end

			subSection.SelectPage = function(target)
				if activePage == target then
					return
				end

				vorelis:CloseAllPopups()
				vorelis:CloseSidePanel(window)
				activePage = target
				layoutPages()
				subSection.Relayout()

				if subSection.Active then
					for _, column in columns do
						column.Scroll.Instance.CanvasPosition = Vector2.zero

						for _, v in column.Sections do
							if v.Frame.Instance.Visible then
								v.Label:FadeDescendants(true)
								v.Frame:FadeDescendants(true)
							end
						end
					end
				end
			end

			local function createSection(pageRef, options)
				local config = options or {}
				local column = not subSection.OneColumn and config.Side == "Right" and columns[2] or columns[1]
				local section = setmetatable({
					SubSection = subSection,
					PageRef = pageRef,
					NameText = config.Name or "Section",
					HostPopup = nil
				}, vorelis)

				local sectionWidth = getSectionWidth()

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
					Size = UDim2.fromOffset(sectionWidth, 0),
					Color = "Section",
					Round = 10,
					Z = 3
				})

				attachRows(section, card, sectionWidth, function()
					card.Instance.Size = UDim2.fromOffset(section.Width, section.Height)
					subSection.Relayout()
				end)
				table.insert(column.Sections, section)
				subSection.Relayout()

				return section
			end

			local function createTabbox(pageRef, options)
				local box = createSection(pageRef, options)

				return buildTabbox(box, options or {}, {
					SubSection = subSection,
					PageRef = pageRef,
					OnResize = function()
						subSection.Relayout()
					end
				})
			end

			subSection.Section = function(self, options)
				return createSection(nil, options)
			end
			subSection.Tabbox = function(self, options)
				return createTabbox(nil, options)
			end
			subSection.Page = function(self, options)
				local config = options or {}

				if not pageBar then
					pageBar = createFrame({
						Parent = page.Instance,
						Transparency = 1,
						Pos = UDim2.fromOffset(15, 0),
						Size = UDim2.new(1, -30, 0, 26),
						Z = 3
					})
					pageBar.Instance.BackgroundTransparency = 1
					pageLine = createFrame({
						Parent = pageBar.Instance,
						Pos = UDim2.fromOffset(0, 24),
						Size = UDim2.fromOffset(0, 2),
						Color = "Text",
						Round = true,
						Z = 4
					})
				end

				local entry = {
					Name = config.Name or "Page"
				}

				entry.TextWidth = math.ceil(getTextBounds(entry.Name, 14, 300, vorelis.Font).X)
				entry.Button = createFrame({
					Parent = pageBar.Instance,
					Transparency = 1,
					Size = UDim2.fromOffset(16, 24),
					Clips = true,
					Z = 3
				})
				entry.Button.Instance.BackgroundTransparency = 1
				entry.Icon = createImage({
					Parent = entry.Button.Instance,
					Icon = config.Icon or "box",
					Pos = UDim2.fromOffset(0, 4),
					Size = UDim2.fromOffset(16, 16),
					Color = "DimText",
					Z = 4
				})
				entry.Label = createText({
					Parent = entry.Button.Instance,
					Text = entry.Name,
					Pos = UDim2.fromOffset(22, 0),
					Size = UDim2.fromOffset(entry.TextWidth + 2, 24),
					Z = 4
				})
				entry.Section = function(_, sectionOptions)
					return createSection(entry, sectionOptions)
				end
				entry.Tabbox = function(_, tabboxOptions)
					return createTabbox(entry, tabboxOptions)
				end
				createHitbox(entry.Button.Instance, 5):Connect("MouseButton1Down", function()
					subSection.SelectPage(entry)
				end)
				table.insert(pages, entry)
				activePage = activePage or entry
				layoutPages(true)
				subSection.Relayout()

				return entry
			end

			subSection.Relayout = function()
				if relayouting then
					return
				end

				relayouting = true

				local sectionWidth, split = getSectionWidth()
				local halfWidth = math.floor(contentWidth / 2)
				local offsetY = 0

				local barHeight = #pages > 0 and 32 or 0

				if split ~= wasSplit then
					wasSplit = split
					slideUntil = vorelis.Resizing and os.clock() + 0.25 or 0
				end

				for index, column in columns do
					local target = split and column or columns[1]
					local cardX = (split and index == 2) and 5 or 15

					if split then
						offsetY = 0
					end

					column.Scroll.Instance.Visible = split or index == 1
					column.Scroll.Instance.Position = UDim2.fromOffset((split and index == 2) and halfWidth or 0, barHeight)
					column.Scroll.Instance.Size = UDim2.fromOffset(split and halfWidth or contentWidth, contentHeight - barHeight)

					for _, v in column.Sections, nil, nil do
						v.Label.Instance.Parent = target.Scroll.Instance
						v.Frame.Instance.Parent = target.Scroll.Instance
						v.Label.Instance.Size = UDim2.fromOffset(sectionWidth - 4, 19)

						if v.Width ~= sectionWidth then
							v.Width = sectionWidth
							v.Relayout()
						end

						local shown = #pages == 0 or (v.PageRef or pages[1]) == activePage

						v.Label.Instance.Visible = shown
						v.Frame.Instance.Visible = shown

						if shown then
							place(v.Frame.Instance, {
								Size = UDim2.fromOffset(sectionWidth, v.Height),
								Position = UDim2.fromOffset(cardX, offsetY + 25)
							})
							place(v.Label.Instance, {
								Position = UDim2.fromOffset(cardX, offsetY)
							})
							offsetY += 25 + v.Height + 8
						end
					end

					target.Scroll.Instance.CanvasSize = UDim2.fromOffset(0, offsetY + 10)
				end

				relayouting = false
			end
			table.insert(subSections, subSection)
			subSection.Relayout()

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
				}, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), page.Instance)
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
							row.Object.Instance.Visible = not row.Hidden
							row.Object.Instance.Position = UDim2.fromOffset(0, row.Y)
						end
					end
				end

				page.Instance.Parent = vorelis.UnusedHolder.Instance
			end
			local navFrame = createFrame({
				Parent = items.TabsHolder.Instance,
				Visible = false,
				Transparency = 1,
				Size = UDim2.new(1, -16, 0, 30),
				Z = 3
			})

			navFrame.Instance.BackgroundTransparency = 1
			subSection.Nav = {
				Frame = navFrame,
				Shown = false,
				Icon = createImage({
					Parent = navFrame.Instance,
					Icon = config.Icon or "box",
					Pos = UDim2.fromOffset(30, 8),
					Size = UDim2.fromOffset(14, 14),
					Color = "DimText",
					Z = 4
				}),
				Label = createText({
					Parent = navFrame.Instance,
					Text = subSection.Name,
					Pos = UDim2.fromOffset(54, 0),
					Size = UDim2.new(1, -62, 1, 0),
					Color = "DimText",
					Truncate = true,
					Z = 4
				})
			}
			createHitbox(navFrame.Instance, 5):Connect("MouseButton1Down", function()
				selectedTab:ShowSub(subSection)
			end)
			table.insert(selectedTab.SubSections, subSection)
			window:LayoutTabs()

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