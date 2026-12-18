local repo = "https://raw.githubusercontent.com/viseamn/Vorelis/main/"
getgenv().VorelisBaseUrl = repo
local Library = loadstring(game:HttpGet(repo .. "Main.lua"), "=Main")()

local Players = game:GetService("Players")
local Teams = game:GetService("Teams")

local Window = Library:Window({ Name = "Vorelis" })
Window:Watermark()

local Tabs = {
	Main = Window:Tab({ Name = "Main", Icon = "user" }),
	Key = Window:Tab({ Name = "Key System", Icon = "key" }),
	Settings = Window:Tab({ Name = "UI Settings", Icon = "settings" }),
}

local MainPage = Tabs.Main:SubSection({ Name = "General", Icon = "zap" })

MainPage:Page({ Name = "Overview", Icon = "layout-grid" })

local LeftGroup = MainPage:Section({ Name = "Groupbox", Side = "Left" })

local MyToggle = LeftGroup:Toggle({
	Name = "This is a toggle",
	Flag = "MyToggle",
	Default = true,
	Callback = function(Value)
		print("[cb] MyToggle changed to:", Value)
	end,
})

local ToggleExtra = MyToggle:Extra()
ToggleExtra:Colorpicker({
	Name = "Some color1",
	Flag = "ColorPicker1",
	Default = Color3.new(1, 0, 0),
	Callback = function(Value, Alpha)
		print("[cb] Color changed!", Value, Alpha)
	end,
})
ToggleExtra:Colorpicker({
	Name = "Some color2",
	Flag = "ColorPicker2",
	Default = Color3.new(0, 1, 0),
	Callback = function(Value)
		print("[cb] Color changed!", Value)
	end,
})

MyToggle:Set(false)

local PanelToggle = LeftGroup:Toggle({ Name = "Toggle with settings", Flag = "PanelToggle" })
local Panel = PanelToggle:Settings({ Name = "Toggle settings", Description = "Options shown on the right" })
local Display = Panel:Section({ Name = "Display" })
Display:Toggle({ Name = "Show offhand", Flag = "ShowOffhand", Default = true })
Display:Dropdown({ Name = "Durability", Flag = "Durability", Options = { "Number", "Bar", "Both" }, Default = "Both" })
Display:Slider({ Name = "Warn below", Flag = "WarnBelow", Min = 0, Max = 100, Default = 20, Suffix = "%" })
local Layout = Panel:Section({ Name = "Layout" })
Layout:Dropdown({ Style = "Inline", Name = "Anchor", Flag = "PanelAnchor", Options = { "Left", "Center", "Right" }, Default = "Center" })
Layout:Slider({ Name = "Offset", Flag = "PanelOffset", Min = -200, Max = 200, Default = 0, Suffix = "px" })
Layout:RangeSlider({ Name = "Visible range", Flag = "PanelVisible", Min = 0, Max = 1000, DefaultMin = 0, DefaultMax = 500 })
local Appearance = Panel:Section({ Name = "Appearance" })
Appearance:Toggle({ Style = "Switch", Name = "Background", Flag = "PanelBackground", Default = true })
Appearance:Colorpicker({ Name = "Accent", Flag = "PanelAccent", Default = Color3.fromRGB(130, 130, 255) })
Appearance:Textbox({ Name = "Label", Flag = "PanelLabel", Placeholder = "Item name" })
Appearance:Button({ Name = "Reset panel", Callback = function()
	Library:Notification({ Name = "Panel", Description = "Example only, nothing to reset.", Duration = 3 })
end })

LeftGroup:Button({
	Name = "Button",
	Callback = function()
		print("You clicked a button!")
	end,
})

local lastClick = 0
LeftGroup:Button({
	Name = "Double click button",
	Callback = function()
		if os.clock() - lastClick < 0.5 then
			print("You double clicked a button!")
		end
		lastClick = os.clock()
	end,
})

LeftGroup:Paragraph({ Title = "This is a label", Content = "which wraps its text!" })

local MySlider = LeftGroup:Slider({
	Name = "This is my slider!",
	Flag = "MySlider",
	Min = 0,
	Max = 5,
	Float = 0.1,
	Default = 0,
	Callback = function(Value)
		print("[cb] MySlider was changed! New value:", Value)
	end,
})
MySlider:Set(3)

LeftGroup:RangeSlider({
	Name = "Range slider",
	Flag = "MyRange",
	Min = 0,
	Max = 100,
	DefaultMin = 20,
	DefaultMax = 80,
	Callback = function(Low, High)
		print("[cb] Range changed:", Low, High)
	end,
})

LeftGroup:Textbox({
	Name = "This is a textbox",
	Flag = "MyTextbox",
	Placeholder = "Placeholder text",
	Default = "My textbox!",
	Callback = function(Value)
		print("[cb] Text updated. New text:", Value)
	end,
})

LeftGroup:Colorpicker({
	Name = "Color",
	Flag = "ColorPicker",
	Default = Color3.fromRGB(0, 255, 140),
	Callback = function(Value, Alpha)
		print("[cb] Color changed!", Value, "alpha:", Alpha)
	end,
})

LeftGroup:Toggle({
	Name = "Auto lockpick safes",
	Flag = "KeyPicker",
	Callback = function(Value)
		print("[cb] Keybind state:", Value)
	end,
}):Keybind({ Default = Enum.UserInputType.MouseButton2, Mode = "Hold" })

local LeftGroup2 = MainPage:Section({ Name = "Groupbox #2", Side = "Left" })
LeftGroup2:Paragraph({
	Title = "Scrolling",
	Content = "This label spans multiple lines! We're gonna run out of UI space...\nJust kidding! Scroll down!\nHello from below!",
})

local Dropdowns = MainPage:Section({ Name = "Dropdowns", Side = "Right" })

Dropdowns:Dropdown({
	Name = "A dropdown",
	Flag = "MyDropdown",
	Options = { "This", "is", "a", "dropdown" },
	Default = "This",
	Callback = function(Value)
		print("[cb] Dropdown got changed. New value:", Value)
	end,
})

Dropdowns:Dropdown({
	Name = "A very long dropdown",
	Flag = "MyVeryLongDropdown",
	Options = { "This", "is", "a", "very", "long", "dropdown", "with", "a", "lot", "of", "values" },
	Default = "This",
})

Dropdowns:Dropdown({
	Name = "A multi dropdown",
	Flag = "MyMultiDropdown",
	Options = { "This", "is", "a", "dropdown" },
	Multi = true,
	Default = { "This", "is" },
	Callback = function(Value)
		print("[cb] Multi dropdown got changed:", table.concat(Value, ", "))
	end,
})

local function playerNames()
	local names = {}

	for _, player in Players:GetPlayers() do
		if player ~= Players.LocalPlayer then
			table.insert(names, player.Name)
		end
	end

	return names
end

local PlayerDropdown = Dropdowns:Dropdown({
	Name = "A player dropdown",
	Options = playerNames(),
	Callback = function(Value)
		print("[cb] Player dropdown got changed:", Value)
	end,
})

local function refreshPlayers()
	PlayerDropdown:Refresh(playerNames())
end

Library:Connect(Players.PlayerAdded, refreshPlayers)
Library:Connect(Players.PlayerRemoving, function()
	task.defer(refreshPlayers)
end)

local teamNames = {}
for _, team in Teams:GetTeams() do
	table.insert(teamNames, team.Name)
end

Dropdowns:Dropdown({
	Name = "A team dropdown",
	Options = teamNames,
	Callback = function(Value)
		print("[cb] Team dropdown got changed:", Value)
	end,
})

local Extra1 = MainPage:Section({ Name = "Tab 1", Side = "Right" })
Extra1:Toggle({ Name = "Tab1 Toggle", Flag = "Tab1Toggle" })
local Extra2 = MainPage:Section({ Name = "Tab 2", Side = "Right" })
Extra2:Toggle({ Name = "Tab2 Toggle", Flag = "Tab2Toggle" })

local function sectionOf(page, name, side)
	return page:Section({ Name = name, Side = side })
end

local Movement = MainPage:Page({ Name = "Movement", Icon = "footprints" })
local Walking = sectionOf(Movement, "Walking", "Left")
local WalkExtra = Walking:Toggle({ Style = "Switch", Name = "Custom walk speed", Flag = "WalkEnabled" }):Extra()
WalkExtra:Dropdown({ Style = "Inline", Name = "Method", Flag = "WalkMethod", Options = { "Humanoid", "Velocity" }, Default = "Humanoid" })
WalkExtra:Slider({ Name = "Smoothing", Flag = "WalkSmoothing", Min = 0, Max = 1, Float = 0.05, Default = 0.2 })
WalkExtra:Toggle({ Style = "Switch", Name = "Keep after respawn", Flag = "WalkRespawn" })
Walking:Divider()
Walking:Slider({ Name = "Walk speed", Flag = "WalkSpeed", Min = 16, Max = 100, Default = 16 })
Walking:Divider()
Walking:Toggle({ Style = "Switch", Name = "Sprint", Flag = "Sprint" }):Keybind({ Default = Enum.KeyCode.LeftShift, Mode = "Hold" })
local Jumping = sectionOf(Movement, "Jumping", "Right")
local JumpExtra = Jumping:Toggle({ Style = "Switch", Name = "Infinite jump", Flag = "InfiniteJump" }):Extra()
JumpExtra:Slider({ Name = "Cooldown", Flag = "JumpCooldown", Min = 0, Max = 1, Float = 0.05, Default = 0.2, Suffix = "s" })
JumpExtra:Toggle({ Style = "Switch", Name = "Only while holding", Flag = "JumpHold" })
Jumping:Slider({ Name = "Jump power", Flag = "JumpPower", Min = 50, Max = 200, Default = 50 })
Jumping:Dropdown({ Style = "Inline", Name = "Jump style", Flag = "JumpStyle", Options = { "Normal", "Long", "High" }, Default = "Normal" })

local Visuals = MainPage:Page({ Name = "Visuals", Icon = "eye" })
local PlayerVisuals = sectionOf(Visuals, "Players", "Left")
local Boxes = PlayerVisuals:Toggle({ Style = "Switch", Name = "Boxes", Flag = "Boxes" }):Extra()
Boxes:Dropdown({ Style = "Inline", Name = "Box style", Flag = "BoxStyle", Options = { "Full", "Corner", "3D" }, Default = "Full" })
Boxes:Slider({ Name = "Thickness", Flag = "BoxThickness", Min = 1, Max = 5, Default = 1, Suffix = "px" })
Boxes:Toggle({ Style = "Switch", Name = "Filled", Flag = "BoxFilled" })
Boxes:Colorpicker({ Name = "Box color", Flag = "BoxColor", Default = Color3.fromRGB(255, 80, 80) })
Boxes:Colorpicker({ Name = "Fill color", Flag = "BoxFillColor", Default = Color3.fromRGB(255, 80, 80), Alpha = 0.7 })
local Names = PlayerVisuals:Toggle({ Style = "Switch", Name = "Names", Flag = "Names" }):Extra()
Names:Slider({ Name = "Text size", Flag = "NameSize", Min = 10, Max = 24, Default = 13 })
Names:Toggle({ Style = "Switch", Name = "Show distance", Flag = "NameDistance" })
Names:Colorpicker({ Name = "Text color", Flag = "NameColor", Default = Color3.new(1, 1, 1) })
local Health = PlayerVisuals:Toggle({ Style = "Switch", Name = "Health bar", Flag = "HealthBar" }):Extra()
Health:Dropdown({ Style = "Inline", Name = "Position", Flag = "HealthPosition", Options = { "Left", "Right", "Bottom" }, Default = "Left" })
Health:Colorpicker({ Name = "High", Flag = "HealthHigh", Default = Color3.fromRGB(80, 255, 120) })
Health:Colorpicker({ Name = "Low", Flag = "HealthLow", Default = Color3.fromRGB(255, 80, 80) })
PlayerVisuals:Slider({ Name = "Max distance", Flag = "MaxDistance", Min = 100, Max = 5000, Default = 1000 })
local PreviewSection = sectionOf(Visuals, "Preview", "Right")
PreviewSection:Preview({ Height = 300 })
local Chams = sectionOf(Visuals, "Chams", "Right")
Chams:Toggle({ Style = "Switch", Name = "Enabled", Flag = "Chams" })
Chams:Colorpicker({ Name = "Visible", Flag = "ChamsVisible", Default = Color3.fromRGB(80, 255, 120) })
Chams:Colorpicker({ Name = "Hidden", Flag = "ChamsHidden", Default = Color3.fromRGB(160, 100, 255), Alpha = 0.5 })

local Camera = MainPage:Page({ Name = "Camera", Icon = "camera" })
local View = sectionOf(Camera, "View", "Left")
View:Slider({ Name = "Field of view", Flag = "FieldOfView", Min = 40, Max = 120, Default = 70 })
View:Toggle({ Style = "Switch", Name = "Third person", Flag = "ThirdPerson" }):Keybind({ Default = Enum.KeyCode.V, Mode = "Toggle" })
View:RangeSlider({ Name = "Zoom range", Flag = "ZoomRange", Min = 0, Max = 128, DefaultMin = 8, DefaultMax = 64 })
local Freecam = sectionOf(Camera, "Freecam", "Right")
Freecam:Toggle({ Style = "Switch", Name = "Freecam", Flag = "Freecam" })
Freecam:Slider({ Name = "Speed", Flag = "FreecamSpeed", Min = 0.1, Max = 5, Float = 0.1, Default = 1 })

local World = MainPage:Page({ Name = "World", Icon = "globe" })
local Lighting = sectionOf(World, "Lighting", "Left")
Lighting:Toggle({ Style = "Switch", Name = "Full bright", Flag = "FullBright" })
Lighting:Slider({ Name = "Time of day", Flag = "TimeOfDay", Min = 0, Max = 24, Float = 0.5, Default = 14, Suffix = "h" })
Lighting:Colorpicker({ Name = "Ambient", Flag = "Ambient", Default = Color3.fromRGB(128, 128, 128) })
local Effects = sectionOf(World, "Effects", "Right")
Effects:Toggle({ Style = "Switch", Name = "Remove fog", Flag = "RemoveFog" })
Effects:Dropdown({ Name = "Hidden effects", Flag = "HiddenEffects", Options = { "Blur", "Bloom", "Sun rays" }, Multi = true, Default = {} })

local PlayerPage = MainPage:Page({ Name = "Players", Icon = "users" })
local Selection = sectionOf(PlayerPage, "Selection", "Left")
Selection:Textbox({ Name = "Search", Flag = "PlayerSearch", Placeholder = "Player name" })
Selection:Dropdown({ Name = "Priority", Flag = "Priority", Options = { "Friendly", "Neutral", "Enemy" }, Default = "Neutral" })
Selection:Dropdown({ Style = "Inline", Name = "Hitbox style", Flag = "HitboxStyle", Options = { "Static", "Dynamic", "Off" }, Default = "Static" })
local Actions = sectionOf(PlayerPage, "Actions", "Right")
Actions:Button({
	Name = "Show player count",
	Callback = function()
		Library:Notification({ Name = "Players", Description = #Players:GetPlayers() .. " in this server", Duration = 4 })
	end,
})
Actions:Paragraph({ Title = "Note", Content = "Example controls only, nothing is changed in game." })

local TestPage = Tabs.Main:SubSection({ Name = "Test", Icon = "shield" })

local Pickers = TestPage:Section({ Name = "Color pickers", Side = "Left" })
Pickers:Colorpicker({ Name = "Opaque", Flag = "TestOpaque", Default = Color3.fromRGB(255, 80, 80) })
Pickers:Colorpicker({ Name = "Half transparent", Flag = "TestHalf", Default = Color3.fromRGB(80, 160, 255), Alpha = 0.5 })
Pickers:Colorpicker({ Name = "Black", Flag = "TestBlack", Default = Color3.new(0, 0, 0) })
Pickers:Colorpicker({ Name = "A color picker with a very long name to truncate", Default = Color3.new(1, 1, 1) })

local Icons = TestPage:Section({ Name = "Icon alignment", Side = "Left" })
Icons:Toggle({ Name = "Keybind", Flag = "TestKey" }):Keybind({ Default = Enum.KeyCode.F, Mode = "Toggle" })
local ExtraOnly = Icons:Toggle({ Name = "Extra menu", Flag = "TestExtra" }):Extra()
ExtraOnly:Toggle({ Name = "Nested toggle", Flag = "TestNested" })
ExtraOnly:Slider({ Name = "Nested slider", Flag = "TestNestedSlider", Min = 0, Max = 10, Default = 4 })
ExtraOnly:Dropdown({ Name = "Nested dropdown", Options = { "One", "Two", "Three" }, Default = "One" })
ExtraOnly:Colorpicker({ Name = "Nested color", Flag = "TestNestedColor", Default = Color3.fromRGB(255, 200, 0) })
local SettingsOnly = Icons:Toggle({ Name = "Second settings panel", Flag = "TestPanel" })
local SecondPanel = SettingsOnly:Settings({ Name = "Second panel", Description = "Switch between two panels" })
local SecondCard = SecondPanel:Section({ Name = "Options" })
SecondCard:Colorpicker({ Name = "Panel color", Flag = "TestPanelColor", Default = Color3.fromRGB(160, 100, 255) })
SecondCard:RangeSlider({ Name = "Panel range", Flag = "TestPanelRange", Min = 0, Max = 50, DefaultMin = 10, DefaultMax = 30 })
local Both = Icons:Toggle({ Name = "Keybind and extra", Flag = "TestBoth" })
Both:Keybind({ Default = Enum.KeyCode.G, Mode = "Hold" })
Both:Extra():Toggle({ Name = "Option", Flag = "TestBothOption" })
Icons:Colorpicker({ Name = "Picker under toggles", Default = Color3.fromRGB(0, 200, 150) })
Icons:Button({ Name = "Button with extra" }):Extra():Toggle({ Name = "Button option", Flag = "TestButtonOption" })

local Inputs = TestPage:Section({ Name = "Inputs", Side = "Right" })
Inputs:Slider({ Name = "Negative range", Min = -50, Max = 50, Default = 0 })
Inputs:Slider({ Name = "Small steps", Min = 0, Max = 1, Float = 0.01, Default = 0.25, Suffix = "s" })
Inputs:Dropdown({ Name = "Empty dropdown", Options = {} })
Inputs:Dropdown({ Name = "Long option names", Options = { "A very long option name that should be truncated in the list", "Short" } })
Inputs:Textbox({ Name = "Empty textbox", Placeholder = "Type here" })
Inputs:Button({
	Name = "Long notification",
	Callback = function()
		Library:Notification({
			Name = "Notification",
			Description = "This text is long enough to wrap over several lines, so the card has to grow with it.",
			Duration = 6,
		})
	end,
})

local KeyPage = Tabs.Key:SubSection({ Name = "Key", OneColumn = true })
local KeyGroup = KeyPage:Section({ Name = "Key: Banana" })

local receivedKey = ""
KeyGroup:Textbox({
	Placeholder = "Enter key",
	Callback = function(Value)
		receivedKey = Value
	end,
})
KeyGroup:Button({
	Name = "Check key",
	Callback = function()
		local success = receivedKey == "Banana"

		Library:Notification({
			Name = "Expected Key: Banana",
			Description = "Received Key: " .. receivedKey .. "\nSuccess: " .. tostring(success),
			Duration = 4,
		})
	end,
})

local SettingsPage = Tabs.Settings:SubSection({ Name = "Menu" })
local MenuGroup = SettingsPage:Section({ Name = "Menu", Side = "Left" })

local ThemeDropdown = MenuGroup:Dropdown({
	Name = "Theme",
	Options = Library.PresetList,
	Default = "Vorelis",
	Callback = function(Value)
		Library:SetPreset(Value)
	end,
})
Library:OnPresetChanged(function(name)
	ThemeDropdown:Set(name, true)
end)

MenuGroup:Dropdown({
	Name = "Menu keybind",
	Options = { "RightControl", "RightShift", "Insert", "End" },
	Default = "RightShift",
	Callback = function(Value)
		Library.MenuKeybind = Enum.KeyCode[Value]
	end,
})
Library.MenuKeybind = Enum.KeyCode.RightShift

MenuGroup:Button({
	Name = "Unload",
	Callback = function()
		Library:Unload()
	end,
})
