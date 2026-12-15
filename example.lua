local NeverZen = loadstring(game:HttpGet("https://raw.githubusercontent.com/qwezil/compkiller-recoded/refs/heads/main/source.lua"))()
local window = NeverZen.new({
    Name = "NeverZen",
    Keybind = Enum.KeyCode.LeftAlt,
    ConfigFolder = "NeverZenShowcase",
    Particles = true,
})

local backend = NeverZen._backend
local flags = NeverZen.Flags
local configs = window.ConfigManager

local function notify(title, content, duration, icon)
    return backend:Notification().new({
        Title = title,
        Content = content,
        Icon = icon or "bell",
        Duration = duration or 3,
    })
end

local main = window:AddTab({Name = "Main", Icon = "house"})

local overview = main:AddSubTab({Name = "Overview", Icon = "layout-dashboard"})
local controls = overview:AddSection({Name = "Controls", Position = "left"})
local live = overview:AddSection({Name = "Live values", Position = "right"})

local statusLabel = live:AddLabel("Status: disabled")
local volumeLabel = live:AddLabel("Volume: 50%")
local modeLabel = live:AddLabel("Mode: Normal")
local channelsInfo = live:AddParagraph("Channels", "Music, Effects")
live:AddDivider()

local enabled = controls:AddToggle({
    Name = "Enabled",
    Flag = "ShowEnabled",
    Default = false,
    Tooltip = "Click the switch or press the bound key.",
    Callback = function(value)
        statusLabel:SetValue(value and "Status: enabled" or "Status: disabled")
    end,
})
local enabledKey = enabled:AddKeybind({
    Default = Enum.KeyCode.E,
    Flag = "ShowEnabledKey",
})

controls:AddToggle({
    Name = "Risky feature",
    Flag = "ShowRisky",
    Risky = true,
    Default = false,
    Tooltip = "Risky toggles use the Risky color.",
    Callback = function(value)
        notify("Risky", value and "Risky feature on" or "Risky feature off", 2, "alert-triangle")
    end,
})

local volume = controls:AddSlider({
    Name = "Volume",
    Flag = "ShowVolume",
    Min = 0, Max = 100, Default = 50, Round = 0, Type = "%",
    Callback = function(value)
        volumeLabel:SetValue("Volume: " .. value .. "%")
    end,
})

local mode = controls:AddDropdown({
    Name = "Mode",
    Flag = "ShowMode",
    Values = {"Normal", "Detailed", "Minimal"},
    Default = "Normal",
    Callback = function(value)
        modeLabel:SetValue("Mode: " .. tostring(value))
    end,
})

local channels = controls:AddMultiDropdown({
    Name = "Channels",
    Flag = "ShowChannels",
    Values = {"Music", "Effects", "Voice", "Ambient"},
    Default = {"Music", "Effects"},
    Callback = function(values)
        channelsInfo:SetTitle("Channels (" .. #values .. ")")
        channelsInfo:SetContent(#values > 0 and table.concat(values, ", ") or "None")
    end,
})

live:AddButton({
    Name = "Toggle by flag",
    Icon = "power",
    Callback = function() backend:ToggleFlag("ShowEnabled") end,
})
live:AddButton({
    Name = "Apply preset",
    Icon = "wand",
    Callback = function()
        enabled:SetValue(true)
        volume:SetValue(25)
        mode:SetValue("Minimal")
        channels:SetValue({"Music"})
    end,
})
live:AddButton({
    Name = "Reset controls",
    Icon = "rotate-ccw",
    Callback = function()
        enabled:SetValue(false)
        enabledKey:SetValue("E")
        volume:SetValue(50)
        mode:SetValue("Normal")
        channels:SetValue({"Music", "Effects"})
    end,
})
live:AddButton({
    Name = "Read values",
    Icon = "list",
    Callback = function()
        notify(tostring(mode:GetValue()),
            flags.ShowVolume:GetValue() .. "%  /  " .. #channels:GetValue() .. " channels")
    end,
})

local inputs = main:AddSubTab({Name = "Inputs", Icon = "keyboard"})
local fields = inputs:AddSection({Name = "Input", Position = "left"})
local output = inputs:AddSection({Name = "Output", Position = "right"})

local message = output:AddParagraph("Message", "Hello, NeverZen!")
local keyState = output:AddLabel("Shortcut: off")
local colorState = output:AddLabel("Color: #D2D2D2")
local alphaState = output:AddLabel("Transparency: 0%")
local offsetState = output:AddLabel("Offset: 0.00")
local numberState = output:AddLabel("Number: 0")
output:AddDivider()

local text = fields:AddTextbox({
    Name = "Message",
    Flag = "ShowText",
    Placeholder = "Type here",
    Default = "Hello, NeverZen!",
    Callback = function(value)
        message:SetContent(value == "" and "Empty" or value)
    end,
})

local number = fields:AddTextbox({
    Name = "Number",
    Flag = "ShowNumber",
    Numeric = true,
    Placeholder = "0",
    Default = "0",
    Callback = function(value)
        numberState:SetValue("Number: " .. tostring(value))
    end,
})

local shortcut = fields:AddKeybind({
    Name = "Shortcut",
    Flag = "ShowShortcut",
    Default = Enum.KeyCode.K,
    Blacklist = {Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D},
    Callback = function(active)
        keyState:SetValue(active and "Shortcut: on" or "Shortcut: off")
    end,
})

local color = fields:AddColorPicker({
    Name = "Sample color",
    Flag = "ShowColor",
    Default = Color3.fromRGB(210, 210, 210),
    Transparency = 0,
    Callback = function(value, transparency)
        colorState:SetValue("Color: #" .. value:ToHex():upper())
        alphaState:SetValue(("Transparency: %.0f%%"):format(transparency * 100))
    end,
})

local offset = fields:AddSlider({
    Name = "Offset",
    Flag = "ShowOffset",
    Min = -5, Max = 5, Default = 0, Round = 2,
    Callback = function(value)
        offsetState:SetValue(("Offset: %.2f"):format(value))
    end,
})

output:AddButton({
    Name = "Reset inputs",
    Icon = "rotate-ccw",
    Callback = function()
        text:SetValue("Hello, NeverZen!")
        number:SetValue("0")
        shortcut:SetValue("K")
        offset:SetValue(0)
        color:SetValue(Color3.fromRGB(210, 210, 210), 0)
    end,
})

local extras = main:AddSubTab({Name = "Options", Icon = "settings"})
local gear = extras:AddSection({Name = "Gear menus", Position = "left"})
local notes = extras:AddSection({Name = "Notes", Position = "right"})

local custom = gear:AddToggle({
    Name = "Custom notification",
    Flag = "ShowCustom",
    Default = false,
    Tooltip = "Open the gear for extra settings.",
})

local gearMenu = custom.Link:AddOption()
gearMenu:AddSlider({Name = "Duration", Flag = "ShowDuration", Min = 1, Max = 8, Default = 3, Round = 1, Type = "s"})
gearMenu:AddToggle({Name = "Uppercase", Flag = "ShowUppercase", Default = false})
gearMenu:AddTextbox({Name = "Title", Flag = "ShowCustomTitle", Default = "NeverZen", Placeholder = "Title"})
gearMenu:AddDropdown({
    Name = "Icon", Flag = "ShowCustomIcon",
    Values = {"bell", "info", "star", "heart", "zap"}, Default = "bell",
})

local accentToggle = gear:AddToggle({Name = "Inline extras", Flag = "ShowInline", Default = true})
accentToggle.Link:AddColorPicker({
    Flag = "ShowInlineColor",
    Default = Color3.fromRGB(120, 200, 255),
    Callback = function(c) notify("Inline color", "#" .. c:ToHex():upper(), 1.5, "palette") end,
})
accentToggle.Link:AddKeybind({Flag = "ShowInlineKey", Default = Enum.KeyCode.J})
accentToggle.Link:AddHelper({Text = "Mini color picker, mini keybind\nand helper live in the row."})

gear:AddButton({
    Name = "Send notification",
    Icon = "send",
    Callback = function()
        local content = text:GetValue()
        if content == "" then content = "Empty" end
        local isCustom = custom:GetValue()
        if isCustom and flags.ShowUppercase:GetValue() then content = content:upper() end
        notify(
            isCustom and flags.ShowCustomTitle:GetValue() or "NeverZen",
            content,
            isCustom and flags.ShowDuration:GetValue() or 3,
            isCustom and flags.ShowCustomIcon:GetValue() or "bell"
        )
    end,
})

notes:AddParagraph("Gear menu", "The cog next to <b>Custom notification</b> opens a floating panel with its own elements.")
notes:AddParagraph("Keybinds", "Toggle keybinds flip their toggle. Section keybinds report an active state.")
notes:AddParagraph("Flags", "Every element with a <i>Flag</i> is saved and restored by the config manager.")

local interface = window:AddTab({Name = "Interface", Icon = "layout"})
local appearance = interface:AddSection({Name = "Window", Position = "left"})
local actions = interface:AddSection({Name = "Actions", Position = "right"})

local particles = appearance:AddToggle({
    Name = "Particles",
    Flag = "ShowParticles",
    Default = true,
    Callback = function(value) window:SetParticles(value) end,
})

local title = appearance:AddTextbox({
    Name = "Title",
    Flag = "ShowTitle",
    Default = "NeverZen",
    Placeholder = "NeverZen",
    Callback = function(value)
        window:Update({WindowName = value:match("%S") and value or "NeverZen"})
    end,
})

local themes = {"Default", "Dark Green", "Dark Blue", "Purple Rose", "Skeet"}
local themeDropdown = appearance:AddDropdown({
    Name = "Theme",
    Flag = "SelectTheme",
    Values = themes,
    Default = "Default",
    Callback = function(value) backend:SetTheme(value) end,
})

local accentColor = appearance:AddColorPicker({
    Name = "Accent color",
    Flag = "ToggleColor",
    Default = Color3.fromRGB(235, 235, 235),
    Callback = function(value)
        backend:ChangeHighlightColor(value)
        backend:RefreshCurrentColor()
    end,
})

appearance:AddDivider()
appearance:AddButton({
    Name = "Reset window",
    Icon = "refresh-cw",
    Callback = function()
        title:SetValue("NeverZen")
        particles:SetValue(true)
        themeDropdown:SetValue("Default")
        accentColor:SetValue(Color3.fromRGB(235, 235, 235), 0)
    end,
})

actions:AddParagraph("Shortcuts", "Left Alt hides or opens the window. Other keys are set on the Main tab.")
actions:AddButton({
    Name = "Show notification",
    Icon = "bell",
    Callback = function() notify("NeverZen", "Notifications are working.", 4) end,
})
actions:AddButton({
    Name = "Persistent notification",
    Icon = "pin",
    Callback = function()
        local toast = notify("Pinned", "Closes in 3 seconds", math.huge, "info")
        task.delay(3, function() toast:Close() end)
    end,
})

local busy = false
actions:AddButton({
    Name = "Show progress",
    Icon = "play",
    Callback = function()
        if busy then return end
        busy = true
        local toast = notify("Progress", "Starting", math.huge, "loader-2")
        toast:SetProgress(0, 0)
        task.spawn(function()
            for step = 1, 4 do
                toast:Content(("Step %d of 4"):format(step))
                toast:SetProgress(step / 4, 0.4)
                task.wait(0.5)
            end
            toast:Title("Complete")
            toast:Content("All four steps finished.")
            task.wait(1)
            toast:Close()
            busy = false
        end)
    end,
})
actions:AddButton({
    Name = "Hide window",
    Icon = "monitor",
    Callback = function() window:Toggle(false) end,
})
actions:AddButton({
    Name = "Performance mode",
    Icon = "gauge",
    Callback = function()
        window.PerformanceMode = not window.PerformanceMode
        notify("Performance", window.PerformanceMode and "Animations off" or "Animations on", 2, "gauge")
    end,
})

local icons = window:AddTab({Name = "Icons", Icon = "star"})
local lucide = icons:AddSection({Name = "Lucide", Position = "left"})
local awesome = icons:AddSection({Name = "FontAwesome", Position = "right"})

for _, name in ipairs({"home", "settings", "user", "heart", "zap"}) do
    lucide:AddButton({Name = name, Icon = name, Callback = function() notify("Lucide", name, 1.5, name) end})
end
for _, name in ipairs({"gear", "shield", "bolt", "fire", "robot"}) do
    awesome:AddButton({Name = name, Icon = name, Callback = function() notify("FontAwesome", name, 1.5, name) end})
end

window:DrawConfig({
    Name = "Configs",
    Icon = "folder",
    Config = configs,
}):Init()

configs:LoadAuto()
task.delay(0.5, function()
    notify("NeverZen", "Showcase loaded. Press Left Alt to toggle.", 4, "check-circle")
end)
