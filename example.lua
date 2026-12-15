local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/qwezil/compkiller-recoded/refs/heads/main/source.lua"))()
local Backend = Library._backend

local Window = Library.new({
	Name = "Example Hub",
	Keybind = Enum.KeyCode.RightShift,
	Size = UDim2.new(0, 520, 0, 499),
	MinSize = Vector2.new(400, 300),
	MaxSize = Vector2.new(900, 700),
	Resizable = true,
	ConfigFolder = "ExampleHub",
	Particles = true,
})

Window:Update({
	WindowName = "Example Hub",
	Username = game.Players.LocalPlayer.DisplayName,
})

-- Combat ---------------------------------------------------------------

Window:DrawCategory({ Name = "Game" })

local Combat = Window:AddTab({ Name = "Combat", Icon = "crosshair", Type = "Double" })

local Aim = Combat:AddSection({ Name = "Aim", Position = "left" })

local AimToggle = Aim:AddToggle({
	Name = "Aimbot",
	Default = false,
	Flag = "aim_enabled",
	Tooltip = "Locks onto the closest target.",
	Keybind = Enum.KeyCode.Q,
	Callback = function(value)
		print("aimbot", value)
	end,
})

AimToggle.Link:AddColorPicker({
	Default = Color3.fromRGB(255, 80, 80),
	Transparency = 0,
	Flag = "aim_color",
	Callback = function(color, transparency)
		print("aim color", color, transparency)
	end,
})

local AimOptions = AimToggle.Link:AddOption()
AimOptions:AddSlider({ Name = "Smoothing", Min = 0, Max = 1, Default = 0.25, Round = 2, Flag = "aim_smoothing" })
AimOptions:AddToggle({ Name = "Wall check", Default = true, Flag = "aim_wallcheck" })

Aim:AddToggle({
	Name = "Silent aim",
	Default = false,
	Risky = true,
	Flag = "aim_silent",
})

Aim:AddSlider({
	Name = "FOV",
	Min = 10,
	Max = 360,
	Default = 90,
	Round = 0,
	Type = "°",
	Flag = "aim_fov",
	Callback = function(value)
		print("fov", value)
	end,
})

Aim:AddDropdown({
	Name = "Target part",
	Values = { "Head", "Torso", "Closest" },
	Default = "Head",
	Flag = "aim_part",
	Callback = function(value)
		print("part", value)
	end,
})

Aim:AddKeybind({
	Name = "Hold key",
	Default = Enum.KeyCode.E,
	Flag = "aim_hold",
	Callback = function(active)
		print("hold", active)
	end,
	Changed = function(key)
		print("rebound to", key)
	end,
})

local Filters = Combat:AddSection({ Name = "Filters", Position = "right" })

Filters:AddDropdown({
	Name = "Teams",
	Values = { "Enemies", "Allies", "Neutral" },
	Default = { "Enemies" },
	Multi = true,
	Flag = "filter_teams",
	Callback = function(selected)
		print(table.concat(selected, ", "))
	end,
})

Filters:AddMultiDropdown({
	Name = "Ignore",
	Values = { "Knocked", "Invisible", "Friends" },
	Default = {},
	Flag = "filter_ignore",
})

Filters:AddTextBox({
	Name = "Max distance",
	Default = "500",
	Placeholder = "studs",
	Numeric = true,
	Flag = "filter_distance",
	Callback = function(text)
		print("distance", tonumber(text))
	end,
})

Filters:AddTextBox({
	Name = "Whitelist",
	Placeholder = "player name",
	Flag = "filter_whitelist",
})

Filters:AddDivider()

Filters:AddLabel("Filters apply to all targeting modes.")

local Info = Filters:AddParagraph({
	Title = "Status",
	Content = "Idle",
})

Filters:AddButton({
	Name = "Update status",
	Icon = "rotate",
	Callback = function()
		Info:SetTitle("Status")
		Info:SetContent("Last update: " .. os.date("%H:%M:%S"))
	end,
})

local Presets = Combat:AddSection({ Name = "Presets", Position = "left" })
local PresetButton = Presets:AddButton({
	Name = "Apply legit preset",
	Callback = function()
		Library.Flags.aim_fov:SetValue(45)
		Library.Flags.aim_part:SetValue("Torso")
		Library.Flags.aim_silent:SetValue(false)
		PresetButton:SetText("Legit preset applied")
	end,
})

-- Visuals (sub tabs) ------------------------------------------------------

local Visuals = Window:AddTab({ Name = "Visuals", Icon = "eye" })

local Players = Visuals:AddSubTab({ Name = "Players", Type = "Double" })
local Boxes = Players:AddSection({ Name = "Boxes", Position = "left" })
Boxes:AddToggle({ Name = "Box ESP", Flag = "esp_box" })
Boxes:AddToggle({ Name = "Name", Flag = "esp_name" })
Boxes:AddToggle({ Name = "Health bar", Default = true, Flag = "esp_health" })
Boxes:AddColorPicker({
	Name = "Enemy color",
	Default = Color3.fromRGB(255, 60, 60),
	Transparency = 0.1,
	Flag = "esp_enemy",
})
Boxes:AddColorPicker({
	Name = "Ally color",
	Default = Color3.fromRGB(60, 200, 120),
	Flag = "esp_ally",
})

local Extras = Players:AddSection({ Name = "Extras", Position = "right" })
Extras:AddSlider({ Name = "Max distance", Min = 100, Max = 5000, Default = 1500, Round = 0, Type = " studs", Flag = "esp_range" })
Extras:AddDropdown({ Name = "Font", Values = { "Gotham", "Code", "Arial" }, Default = "Gotham", Flag = "esp_font" })

local World = Visuals:AddSubTab({ Name = "World", Type = "Single" })
local Lighting = World:AddSection({ Name = "Lighting" })
Lighting:AddToggle({ Name = "Fullbright", Flag = "world_fullbright" })
Lighting:AddSlider({ Name = "Brightness", Min = 0, Max = 5, Default = 1, Round = 1, Flag = "world_brightness" })

-- Misc (single column) -----------------------------------------------------

Window:DrawCategory({ Name = "Other" })

local Misc = Window:AddTab({ Name = "Misc", Icon = "palette", Type = "Single" })

local Theme = Misc:AddSection({ Name = "Theme" })
Theme:AddDropdown({
	Name = "Theme",
	Values = { "Default", "Dark Green", "Dark Blue", "Purple Rose", "Skeet" },
	Default = "Default",
	Callback = function(name)
		Backend:SetTheme(name)
	end,
})

local Notifications = Misc:AddSection({ Name = "Notifications" })

Notifications:AddButton({
	Name = "Simple",
	Callback = function()
		Window.Notify.new({
			Title = "Example Hub",
			Content = "Settings saved.",
			Duration = 3,
		})
	end,
})

Notifications:AddButton({
	Name = "With progress",
	Callback = function()
		local note = Window.Notify.new({
			Title = "Loading",
			Content = "0%",
			Duration = 6,
		})
		task.spawn(function()
			for i = 1, 10 do
				note:SetProgress(i * 10, 0.4)
				note:Content(i * 10 .. "%")
				task.wait(0.5)
			end
			note:Title("Done")
			note:Content("Finished.")
		end)
	end,
})

local Flags = Misc:AddSection({ Name = "Flags" })

Flags:AddButton({
	Name = "Print flag values",
	Callback = function()
		print("aimbot:", Library.Flags.aim_enabled:GetValue())
		print("fov:", Library.Flags.aim_fov:GetValue())
		print("part:", Library.Flags.aim_part:GetValue())
		print("color:", Library.Flags.aim_color:GetValue().ColorPicker.Color)
	end,
})

Flags:AddButton({
	Name = "Toggle aimbot flag",
	Callback = function()
		Backend:ToggleFlag("aim_enabled")
	end,
})

local WindowControls = Misc:AddSection({ Name = "Window" })

WindowControls:AddButton({
	Name = "Size 520 x 499",
	Callback = function() Window:SetSize(UDim2.new(0, 520, 0, 499)) end,
})

WindowControls:AddButton({
	Name = "Size 700 x 560",
	Callback = function() Window:SetSize(Vector2.new(700, 560)) end,
})

WindowControls:AddButton({
	Name = "Print size",
	Callback = function() print(Window:GetSize()) end,
})

WindowControls:AddToggle({
	Name = "Resize grip",
	Default = true,
	Callback = function(value) Window:SetResizable(value) end,
})

WindowControls:AddToggle({
	Name = "Particles",
	Default = true,
	Callback = function(value) Window:SetParticles(value) end,
})

WindowControls:AddButton({
	Name = "Reset position",
	Callback = function() Window:ResetPosition() end,
})

WindowControls:AddButton({
	Name = "Hide window",
	Callback = function() Window:Toggle(false) end,
})

WindowControls:AddButton({
	Name = "Unload",
	Callback = function() Backend:Unload() end,
})
