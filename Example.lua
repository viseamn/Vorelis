local repo = "https://raw.githubusercontent.com/viseamn/Vorelis/main/"
getgenv().VorelisBaseUrl = repo
local Library = loadstring(game:HttpGet(repo .. "Main.lua"), "=Main")()

local Players = game:GetService("Players")
local Teams = game:GetService("Teams")

local Window = Library:Window({
	Name = "Vorelis",
})
local Watermark = Window:Watermark()
Library.MenuKeybind = Enum.KeyCode.RightShift

local Tabs = {
	Main = Window:Tab({
		Name = "Main",
		Icon = "user",
	}),
	Lab = Window:Tab({
		Name = "Playground",
		Icon = "code",
	}),
}

local MainPage = Tabs.Main:SubSection({
	Name = "General",
	Icon = "zap",
})

MainPage:Page({
	Name = "Overview",
	Icon = "layout-grid",
})

local LeftGroup = MainPage:Section({
	Name = "Groupbox",
	Side = "Left",
})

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

local PanelToggle = LeftGroup:Toggle({
	Name = "Toggle with settings",
	Flag = "PanelToggle",
})
local Panel = PanelToggle:Settings({
	Name = "Toggle settings",
	Description = "Options shown on the right",
})
local Display = Panel:Section({
	Name = "Display",
})
Display:Toggle({
	Name = "Show offhand",
	Flag = "ShowOffhand",
	Default = true,
})
Display:Dropdown({
	Name = "Durability",
	Flag = "Durability",
	Options = { "Number", "Bar", "Both" },
	Default = "Both",
})
Display:Slider({
	Name = "Warn below",
	Flag = "WarnBelow",
	Min = 0,
	Max = 100,
	Default = 20,
	Suffix = "%",
})
local Layout = Panel:Section({
	Name = "Layout",
})
Layout:Dropdown({
	Style = "Inline",
	Name = "Anchor",
	Flag = "PanelAnchor",
	Options = { "Left", "Center", "Right" },
	Default = "Center",
})
Layout:Slider({
	Name = "Offset",
	Flag = "PanelOffset",
	Min = -200,
	Max = 200,
	Default = 0,
	Suffix = "px",
})
Layout:RangeSlider({
	Name = "Visible range",
	Flag = "PanelVisible",
	Min = 0,
	Max = 1000,
	DefaultMin = 0,
	DefaultMax = 500,
})
local Appearance = Panel:Section({
	Name = "Appearance",
})
Appearance:Toggle({
	Style = "Switch",
	Name = "Background",
	Flag = "PanelBackground",
	Default = true,
})
Appearance:Colorpicker({
	Name = "Accent",
	Flag = "PanelAccent",
	Default = Color3.fromRGB(130, 130, 255),
})
Appearance:Textbox({
	Name = "Label",
	Flag = "PanelLabel",
	Placeholder = "Item name",
})
Appearance:Button({
	Name = "Reset panel",
	Callback = function()
		Library:Notification({
			Name = "Panel",
			Description = "Example only, nothing to reset.",
			Duration = 3,
		})
	end,
})

local Parent = LeftGroup:Toggle({
	Name = "Parent option",
	Flag = "ParentOption",
	Tooltip = "Turn on to show the settings below",
})
LeftGroup:Slider({
	Name = "Child slider",
	Flag = "ChildSlider",
	Min = 0,
	Max = 100,
	Default = 50,
}):DependsOn(Parent)
LeftGroup:Dropdown({
	Name = "Child mode",
	Flag = "ChildMode",
	Options = { "Fast", "Safe" },
	Default = "Safe",
})
	:DependsOn(Parent)
	:Tooltip("Only shown while the parent option is on")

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

LeftGroup:Paragraph({
	Title = "This is a label",
	Content = "which wraps its text!",
})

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
}):Keybind({
	Default = Enum.UserInputType.MouseButton2,
	Mode = "Hold",
})

local LeftGroup2 = MainPage:Section({
	Name = "Groupbox #2",
	Side = "Left",
})
LeftGroup2:Paragraph({
	Title = "Scrolling",
	Content = "This label spans multiple lines! We're gonna run out of UI space...\nJust kidding! Scroll down!\nHello from below!",
})

local Dropdowns = MainPage:Section({
	Name = "Dropdowns",
	Side = "Right",
})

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

local Tabbox = MainPage:Tabbox({
	Name = "Tabbox",
	Side = "Right",
})

local CombatTab = Tabbox:Tab({
	Name = "Combat",
	Icon = "crosshair",
})
CombatTab:Toggle({
	Name = "Tab1 Toggle",
	Flag = "Tab1Toggle",
})

local ConfigTab = Tabbox:Tab({
	Name = "Config",
	Icon = "sliders-horizontal",
})
ConfigTab:Toggle({
	Name = "Tab2 Toggle",
	Flag = "Tab2Toggle",
})
ConfigTab:Slider({
	Name = "Tab2 Slider",
	Flag = "Tab2Slider",
	Min = 0,
	Max = 100,
	Default = 40,
})
ConfigTab:Button({
	Name = "Tab2 Button",
	Callback = function()
		print("Tabbox button clicked")
	end,
})

local NestedTab = Tabbox:Tab({
	Name = "Nested",
	Icon = "layers",
	MaxHeight = 150,
})
local Nested = NestedTab:Tabbox()
local GeneralTab = Nested:Tab({
	Icon = "settings",
})
GeneralTab:Toggle({
	Name = "Nested toggle",
	Flag = "NestedToggle",
})
GeneralTab:Dropdown({
	Name = "Nested dropdown",
	Flag = "NestedDropdown",
	Options = { "One", "Two" },
	Default = "One",
})
GeneralTab:Slider({
	Name = "Nested slider",
	Flag = "NestedSlider",
	Min = 0,
	Max = 10,
	Default = 4,
})
Nested:Tab({
	Icon = "wrench",
}):Toggle({
	Name = "Advanced toggle",
	Flag = "AdvancedToggle",
})

local function sectionOf(page, name, side)
	return page:Section({
		Name = name,
		Side = side,
	})
end

local Movement = MainPage:Page({
	Name = "Movement",
	Icon = "footprints",
})
local Walking = sectionOf(Movement, "Walking", "Left")
local WalkExtra = Walking:Toggle({
	Style = "Switch",
	Name = "Custom walk speed",
	Flag = "WalkEnabled",
}):Extra()
WalkExtra:Dropdown({
	Style = "Inline",
	Name = "Method",
	Flag = "WalkMethod",
	Options = { "Humanoid", "Velocity" },
	Default = "Humanoid",
})
WalkExtra:Slider({
	Name = "Smoothing",
	Flag = "WalkSmoothing",
	Min = 0,
	Max = 1,
	Float = 0.05,
	Default = 0.2,
})
WalkExtra:Toggle({
	Style = "Switch",
	Name = "Keep after respawn",
	Flag = "WalkRespawn",
})
Walking:Divider()
Walking:Slider({
	Name = "Walk speed",
	Flag = "WalkSpeed",
	Min = 16,
	Max = 100,
	Default = 16,
})
Walking:Divider()
Walking:Toggle({
	Style = "Switch",
	Name = "Sprint",
	Flag = "Sprint",
}):Keybind({
	Default = Enum.KeyCode.LeftShift,
	Mode = "Hold",
})
local Jumping = sectionOf(Movement, "Jumping", "Right")
local JumpExtra = Jumping:Toggle({
	Style = "Switch",
	Name = "Infinite jump",
	Flag = "InfiniteJump",
}):Extra()
JumpExtra:Slider({
	Name = "Cooldown",
	Flag = "JumpCooldown",
	Min = 0,
	Max = 1,
	Float = 0.05,
	Default = 0.2,
	Suffix = "s",
})
JumpExtra:Toggle({
	Style = "Switch",
	Name = "Only while holding",
	Flag = "JumpHold",
})
Jumping:Slider({
	Name = "Jump power",
	Flag = "JumpPower",
	Min = 50,
	Max = 200,
	Default = 50,
})
Jumping:Dropdown({
	Style = "Inline",
	Name = "Jump style",
	Flag = "JumpStyle",
	Options = { "Normal", "Long", "High" },
	Default = "Normal",
})

local Visuals = MainPage:Page({
	Name = "Visuals",
	Icon = "eye",
})
local PlayerVisuals = sectionOf(Visuals, "Players", "Left")
local Boxes = PlayerVisuals:Toggle({
	Style = "Switch",
	Name = "Boxes",
	Flag = "Boxes",
}):Extra()
Boxes:Dropdown({
	Style = "Inline",
	Name = "Box style",
	Flag = "BoxStyle",
	Options = { "Full", "Corner", "3D" },
	Default = "Full",
})
Boxes:Slider({
	Name = "Thickness",
	Flag = "BoxThickness",
	Min = 1,
	Max = 5,
	Default = 1,
	Suffix = "px",
})
Boxes:Toggle({
	Style = "Switch",
	Name = "Filled",
	Flag = "BoxFilled",
})
Boxes:Colorpicker({
	Name = "Box color",
	Flag = "BoxColor",
	Default = Color3.fromRGB(255, 80, 80),
})
Boxes:Colorpicker({
	Name = "Fill color",
	Flag = "BoxFillColor",
	Default = Color3.fromRGB(255, 80, 80),
	Alpha = 0.7,
})
local Names = PlayerVisuals:Toggle({
	Style = "Switch",
	Name = "Names",
	Flag = "Names",
}):Extra()
Names:Slider({
	Name = "Text size",
	Flag = "NameSize",
	Min = 10,
	Max = 24,
	Default = 13,
})
Names:Toggle({
	Style = "Switch",
	Name = "Show distance",
	Flag = "NameDistance",
})
Names:Colorpicker({
	Name = "Text color",
	Flag = "NameColor",
	Default = Color3.new(1, 1, 1),
})
local Health = PlayerVisuals:Toggle({
	Style = "Switch",
	Name = "Health bar",
	Flag = "HealthBar",
}):Extra()
Health:Dropdown({
	Style = "Inline",
	Name = "Position",
	Flag = "HealthPosition",
	Options = { "Left", "Right", "Bottom" },
	Default = "Left",
})
Health:Colorpicker({
	Name = "High",
	Flag = "HealthHigh",
	Default = Color3.fromRGB(80, 255, 120),
})
Health:Colorpicker({
	Name = "Low",
	Flag = "HealthLow",
	Default = Color3.fromRGB(255, 80, 80),
})
PlayerVisuals:Slider({
	Name = "Max distance",
	Flag = "MaxDistance",
	Min = 100,
	Max = 5000,
	Default = 1000,
})
local PreviewSection = sectionOf(Visuals, "Preview", "Right")
PreviewSection:Preview({
	Height = 300,
})
local Chams = sectionOf(Visuals, "Chams", "Right")
Chams:Toggle({
	Style = "Switch",
	Name = "Enabled",
	Flag = "Chams",
})
Chams:Colorpicker({
	Name = "Visible",
	Flag = "ChamsVisible",
	Default = Color3.fromRGB(80, 255, 120),
})
Chams:Colorpicker({
	Name = "Hidden",
	Flag = "ChamsHidden",
	Default = Color3.fromRGB(160, 100, 255),
	Alpha = 0.5,
})

local Camera = MainPage:Page({
	Name = "Camera",
	Icon = "camera",
})
local View = sectionOf(Camera, "View", "Left")
View:Slider({
	Name = "Field of view",
	Flag = "FieldOfView",
	Min = 40,
	Max = 120,
	Default = 70,
})
View:Toggle({
	Style = "Switch",
	Name = "Third person",
	Flag = "ThirdPerson",
}):Keybind({
	Default = Enum.KeyCode.V,
	Mode = "Toggle",
})
View:RangeSlider({
	Name = "Zoom range",
	Flag = "ZoomRange",
	Min = 0,
	Max = 128,
	DefaultMin = 8,
	DefaultMax = 64,
})
local Freecam = sectionOf(Camera, "Freecam", "Right")
Freecam:Toggle({
	Style = "Switch",
	Name = "Freecam",
	Flag = "Freecam",
})
Freecam:Slider({
	Name = "Speed",
	Flag = "FreecamSpeed",
	Min = 0.1,
	Max = 5,
	Float = 0.1,
	Default = 1,
})

local World = MainPage:Page({
	Name = "World",
	Icon = "globe",
})
local Lighting = sectionOf(World, "Lighting", "Left")
Lighting:Toggle({
	Style = "Switch",
	Name = "Full bright",
	Flag = "FullBright",
})
Lighting:Slider({
	Name = "Time of day",
	Flag = "TimeOfDay",
	Min = 0,
	Max = 24,
	Float = 0.5,
	Default = 14,
	Suffix = "h",
})
Lighting:Colorpicker({
	Name = "Ambient",
	Flag = "Ambient",
	Default = Color3.fromRGB(128, 128, 128),
})
local Effects = sectionOf(World, "Effects", "Right")
Effects:Toggle({
	Style = "Switch",
	Name = "Remove fog",
	Flag = "RemoveFog",
})
Effects:Dropdown({
	Name = "Hidden effects",
	Flag = "HiddenEffects",
	Options = { "Blur", "Bloom", "Sun rays" },
	Multi = true,
	Default = {},
})

local PlayerPage = MainPage:Page({
	Name = "Players",
	Icon = "users",
})
local Selection = sectionOf(PlayerPage, "Selection", "Left")
Selection:Textbox({
	Name = "Search",
	Flag = "PlayerSearch",
	Placeholder = "Player name",
})
Selection:Dropdown({
	Name = "Priority",
	Flag = "Priority",
	Options = { "Friendly", "Neutral", "Enemy" },
	Default = "Neutral",
})
Selection:Dropdown({
	Style = "Inline",
	Name = "Hitbox style",
	Flag = "HitboxStyle",
	Options = { "Static", "Dynamic", "Off" },
	Default = "Static",
})
local Actions = sectionOf(PlayerPage, "Actions", "Right")
Actions:Button({
	Name = "Show player count",
	Callback = function()
		Library:Notification({
			Name = "Players",
			Description = #Players:GetPlayers() .. " in this server",
			Duration = 4,
		})
	end,
})
Actions:Paragraph({
	Title = "Note",
	Content = "Example controls only, nothing is changed in game.",
})

local TestPage = Tabs.Main:SubSection({
	Name = "Test",
	Icon = "shield",
})

local Pickers = TestPage:Section({
	Name = "Color pickers",
	Side = "Left",
})
Pickers:Colorpicker({
	Name = "Opaque",
	Flag = "TestOpaque",
	Default = Color3.fromRGB(255, 80, 80),
})
Pickers:Colorpicker({
	Name = "Half transparent",
	Flag = "TestHalf",
	Default = Color3.fromRGB(80, 160, 255),
	Alpha = 0.5,
})
Pickers:Colorpicker({
	Name = "Black",
	Flag = "TestBlack",
	Default = Color3.new(0, 0, 0),
})
Pickers:Colorpicker({
	Name = "A color picker with a very long name to truncate",
	Default = Color3.new(1, 1, 1),
})

local Icons = TestPage:Section({
	Name = "Icon alignment",
	Side = "Left",
})
Icons:Toggle({
	Name = "Keybind",
	Flag = "TestKey",
}):Keybind({
	Default = Enum.KeyCode.F,
	Mode = "Toggle",
})
local ExtraOnly = Icons:Toggle({
	Name = "Extra menu",
	Flag = "TestExtra",
}):Extra()
ExtraOnly:Toggle({
	Name = "Nested toggle",
	Flag = "TestNested",
})
ExtraOnly:Slider({
	Name = "Nested slider",
	Flag = "TestNestedSlider",
	Min = 0,
	Max = 10,
	Default = 4,
})
ExtraOnly:Dropdown({
	Name = "Nested dropdown",
	Options = { "One", "Two", "Three" },
	Default = "One",
})
ExtraOnly:Colorpicker({
	Name = "Nested color",
	Flag = "TestNestedColor",
	Default = Color3.fromRGB(255, 200, 0),
})
local SettingsOnly = Icons:Toggle({
	Name = "Second settings panel",
	Flag = "TestPanel",
})
local SecondPanel = SettingsOnly:Settings({
	Name = "Second panel",
	Description = "Switch between two panels",
})
local SecondCard = SecondPanel:Section({
	Name = "Options",
})
SecondCard:Colorpicker({
	Name = "Panel color",
	Flag = "TestPanelColor",
	Default = Color3.fromRGB(160, 100, 255),
})
SecondCard:RangeSlider({
	Name = "Panel range",
	Flag = "TestPanelRange",
	Min = 0,
	Max = 50,
	DefaultMin = 10,
	DefaultMax = 30,
})
local Both = Icons:Toggle({
	Name = "Keybind and extra",
	Flag = "TestBoth",
})
Both:Keybind({
	Default = Enum.KeyCode.G,
	Mode = "Hold",
})
Both:Extra():Toggle({
	Name = "Option",
	Flag = "TestBothOption",
})
Icons:Colorpicker({
	Name = "Picker under toggles",
	Default = Color3.fromRGB(0, 200, 150),
})
Icons:Button({
	Name = "Button with extra",
}):Extra():Toggle({
	Name = "Button option",
	Flag = "TestButtonOption",
})

local Inputs = TestPage:Section({
	Name = "Inputs",
	Side = "Right",
})
Inputs:Slider({
	Name = "Negative range",
	Min = -50,
	Max = 50,
	Default = 0,
})
Inputs:Slider({
	Name = "Small steps",
	Min = 0,
	Max = 1,
	Float = 0.01,
	Default = 0.25,
	Suffix = "s",
})
Inputs:Dropdown({
	Name = "Empty dropdown",
	Options = {},
})
Inputs:Dropdown({
	Name = "Long option names",
	Options = { "A very long option name that should be truncated in the list", "Short" },
})
Inputs:Textbox({
	Name = "Empty textbox",
	Placeholder = "Type here",
})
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

local function notify(name, description)
	Library:Notification({
		Name = name,
		Description = description,
		Duration = 3,
	})
end

local LabPage = Tabs.Lab:SubSection({
	Name = "Live API",
	Icon = "zap",
})

local ControlPage = LabPage:Page({
	Name = "Control",
	Icon = "sliders-horizontal",
})

local Targets = ControlPage:Section({
	Name = "Targets",
	Side = "Left",
})
local TargetToggle = Targets:Toggle({
	Style = "Switch",
	Name = "Target toggle",
	Flag = "LabToggle",
})
local TargetSlider = Targets:Slider({
	Name = "Target slider",
	Flag = "LabSlider",
	Min = 0,
	Max = 100,
	Default = 25,
})
local TargetRange = Targets:RangeSlider({
	Name = "Target range",
	Flag = "LabRange",
	Min = 0,
	Max = 100,
	DefaultMin = 10,
	DefaultMax = 40,
})
local TargetDropdown = Targets:Dropdown({
	Name = "Target dropdown",
	Flag = "LabDropdown",
	Options = { "Alpha", "Beta", "Gamma" },
	Default = "Alpha",
})
local TargetInputs = Targets:Textbox({
	Name = "Two inputs",
	Inputs = { { Placeholder = "X", Flag = "LabX" }, { Placeholder = "Y", Flag = "LabY" } },
})

local Drivers = ControlPage:Section({
	Name = "Set from code",
	Side = "Right",
})
Drivers:Button({
	Name = "Flip toggle",
	Callback = function()
		TargetToggle:Set(not TargetToggle.Value)
	end,
})
Drivers:Button({
	Name = "Randomize sliders",
	Callback = function()
		local low = math.random(0, 50)

		TargetSlider:Set(math.random(0, 100))
		TargetRange:Set(low, low + math.random(5, 50))
	end,
})
Drivers:Button({
	Name = "Refresh dropdown",
	Callback = function()
		local values = {}

		for index = 1, math.random(3, 12) do
			values[index] = "Item " .. index
		end

		TargetDropdown:Refresh(values)
		TargetDropdown:Set(values[#values])
	end,
})
Drivers:Button({
	Name = "Fill inputs",
	Callback = function()
		TargetInputs:Set(1, math.random(-500, 500))
		TargetInputs:Set(2, math.random(-500, 500))
	end,
})
Drivers:Button({
	Name = "Show flags",
	Callback = function()
		local flags = Library.Flags

		notify("Flags", "Toggle " .. tostring(flags.LabToggle) .. ", slider " .. tostring(flags.LabSlider) .. ", dropdown " .. tostring(flags.LabDropdown))
	end,
})

local DynamicPage = LabPage:Page({
	Name = "Dynamic",
	Icon = "refresh-cw",
})

local Texts = DynamicPage:Section({
	Name = "Changing text",
	Side = "Left",
})
local Status = Texts:Paragraph({
	Title = "Status",
	Content = "Press the button below.",
})
local clicks = 0
local Counter
Counter = Texts:Button({
	Name = "Clicked 0 times",
	Callback = function()
		clicks += 1
		Counter:SetText("Clicked " .. clicks .. " times")
		Status:SetTitle("Status " .. clicks)
		Status:SetContent("Last click at " .. os.date("%H:%M:%S"))
	end,
})
Texts:Button({
	Name = "Rename watermark",
	Callback = function()
		Watermark:SetName("Vorelis " .. math.random(1, 99))
	end,
})

local Binds = DynamicPage:Section({
	Name = "Keybinds",
	Side = "Right",
})
local BoundToggle = Binds:Toggle({
	Style = "Switch",
	Name = "Bound toggle",
	Flag = "LabBound",
})
local Bind = BoundToggle:Keybind({
	Default = Enum.KeyCode.B,
	Mode = "Toggle",
})
Binds:Dropdown({
	Style = "Inline",
	Name = "Mode",
	Options = { "Toggle", "Hold" },
	Default = "Toggle",
	Callback = function(value)
		Bind:SetMode(value)
	end,
})
Binds:Dropdown({
	Style = "Inline",
	Name = "Key",
	Options = { "B", "N", "M" },
	Default = "B",
	Callback = function(value)
		Bind:SetKey(Enum.KeyCode[value])
	end,
})

local ViewportPage = LabPage:Page({
	Name = "Viewport",
	Icon = "box",
})

local Stage = ViewportPage:Section({
	Name = "Object",
	Side = "Left",
})
local block = Instance.new("Part")
block.Size = Vector3.new(4, 4, 4)
block.Color = Color3.fromRGB(134, 134, 255)
block.Material = Enum.Material.SmoothPlastic
local View3D = Stage:Preview({
	Height = 260,
	Object = block,
	Clone = true,
})

local Orbit = ViewportPage:Section({
	Name = "Camera",
	Side = "Right",
})
Orbit:Slider({
	Name = "Field of view",
	Min = 20,
	Max = 100,
	Default = 70,
	Callback = function(value)
		View3D:SetFieldOfView(value)
	end,
})
Orbit:Button({
	Name = "Rotate 45",
	Callback = function()
		View3D:Rotate(45, 0)
	end,
})
Orbit:Button({
	Name = "Zoom in",
	Callback = function()
		View3D:Zoom(1)
	end,
})
Orbit:Button({
	Name = "Zoom out",
	Callback = function()
		View3D:Zoom(-1)
	end,
})
Orbit:Button({
	Name = "Refocus",
	Callback = function()
		View3D:Focus()
	end,
})
Orbit:Toggle({
	Style = "Switch",
	Name = "Drag to rotate",
	Default = true,
	Callback = function(value)
		View3D:SetInteractive(value)
	end,
})

local Stress = Tabs.Lab:SubSection({
	Name = "Stress",
	Icon = "layers",
})

for column, side in { "Left", "Right" } do
	for group = 1, 2 do
		local section = Stress:Section({
			Name = "Block " .. ((column - 1) * 2 + group),
			Side = side,
		})

		for index = 1, 6 do
			section:Toggle({
				Name = "Option " .. index,
				Flag = "Stress" .. column .. group .. index,
			})

			if index == 3 then
				section:Divider()
			end
		end
	end
end

Library:LoadAutoload()
