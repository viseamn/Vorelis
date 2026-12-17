-- Port of Obsidian's Example.lua (https://github.com/deividcomsono/Obsidian, modified from LinoriaLib's example)
-- to the Vorelis API.
-- Obsidian features with no Vorelis equivalent are omitted: tooltips, Disabled, Visible, Risky,
-- labels, dividers, tabboxes, draggable labels and the "Press" keybind mode.

local baseUrl = getgenv().VorelisBaseUrl
local Library = loadstring(
	baseUrl and game:HttpGet(baseUrl .. "Main.lua") or readfile("Vorelis/Main.lua"),
	"=Main"
)()

local Players = game:GetService("Players")
local Teams = game:GetService("Teams")

local Window = Library:Window({ Name = "mspaint" })
Window:Watermark()

local Tabs = {
	Main = Window:Tab({ Name = "Main", Icon = "user" }),
	Key = Window:Tab({ Name = "Key System", Icon = "key" }),
	Settings = Window:Tab({ Name = "UI Settings", Icon = "settings" }),
}

local MainPage = Tabs.Main:SubSection({ Name = "General" })

-- Toggles
local LeftGroup = MainPage:Section({ Name = "Groupbox", Side = "Left" })

local MyToggle = LeftGroup:Toggle({
	Name = "This is a toggle",
	Flag = "MyToggle",
	Default = true,
	Callback = function(Value)
		print("[cb] MyToggle changed to:", Value)
	end,
})

-- Extra() adds the ">" popup, which holds the two color pickers.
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

-- Settings() adds the gear that opens the right side panel.
local PanelToggle = LeftGroup:Toggle({ Name = "Toggle with settings", Flag = "PanelToggle" })
local Panel = PanelToggle:Settings({ Name = "Toggle settings", Description = "Options shown on the right" })
local Display = Panel:Section({ Name = "Display" })
Display:Toggle({ Name = "Show offhand", Flag = "ShowOffhand", Default = true })
Display:Dropdown({ Name = "Durability", Flag = "Durability", Options = { "Number", "Bar", "Both" }, Default = "Both" })
Display:Slider({ Name = "Warn below", Flag = "WarnBelow", Min = 0, Max = 100, Default = 20, Suffix = "%" })

-- Buttons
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

-- Sliders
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

-- Keybinds are attached to toggles. Mode is "Toggle" or "Hold".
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
	Content = "This label spans multiple lines! We're gonna run out of UI space...\nJust kidding! Scroll down!\n\n\nHello from below!",
})

-- Dropdowns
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

-- Stands in for Obsidian's tabbox.
local Extra1 = MainPage:Section({ Name = "Tab 1", Side = "Right" })
Extra1:Toggle({ Name = "Tab1 Toggle", Flag = "Tab1Toggle" })
local Extra2 = MainPage:Section({ Name = "Tab 2", Side = "Right" })
Extra2:Toggle({ Name = "Tab2 Toggle", Flag = "Tab2Toggle" })

-- Key system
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

-- UI settings. Configs, style presets and menu scale are built into the window header.
local SettingsPage = Tabs.Settings:SubSection({ Name = "Menu" })
local MenuGroup = SettingsPage:Section({ Name = "Menu", Side = "Left" })

MenuGroup:Dropdown({
	Name = "Theme",
	Options = Library.PresetList,
	Default = "Vorelis",
	Callback = function(Value)
		Library:SetPreset(Value)
	end,
})

-- Not flagged, so configs do not overwrite the menu key.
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
