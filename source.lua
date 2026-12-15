export type Window = {
	Name: string,
	Keybind: string | Enum.KeyCode,
	Logo: string,
	Size: UDim2 | Vector2 | {number},
	Resizable: boolean,
	MinSize: UDim2 | Vector2 | {number},
	MaxSize: UDim2 | Vector2 | {number},
	Scale: UDim2,
	TextSize: number
};

export type ConfigManager = {
	Directory: string,
	Config: string,
};

export type WriteConfig = {
	Name: string,
	Author: string,
};

export type WindowUpdate = {
	Username: string,
	Logo: string,
	WindowName: string,
	UserProfile: string
}

export type ConfigFunctions = {
	Directory: string,
	WriteConfig: (self: ConfigFunctions , Config: WriteConfig) -> any?,
	ReadInfo: (self: ConfigFunctions , ConfigName: string) -> any?,
	DeleteConfig: (self: ConfigFunctions , ConfigName: string) -> any?,
	LoadConfig: (self: ConfigFunctions , ConfigName: string) -> any?,
	GetConfigs: (self: ConfigFunctions , ConfigName: string) -> {string},
	GetConfigCount: (self: ConfigFunctions) -> number,
	GetRevision: (self: ConfigFunctions) -> number,
	GetFullConfigs: (self: ConfigFunctions , ConfigName: string) -> {
		{
			Name: string,
			Info: {
				Type: string,
				Author: string,
				Name: string,
				CreatedDate: string,
			}
		}
	},
};

export type Notify = {
	Icon: string,
	Title: string,
	Content: string,
	Duration: number
};

export type NotifyPayback = {
	SetProgress: (self: Notify , time: number) -> any?,
	Content: (self: Notify , str: string) -> any?,
	Title: (self: Notify , str: string) -> any?,
	Close: () -> any?,
}

export type TabConfig = {
	Name: string,
	Icon: string,
	Type: string,
	EnableScrolling: boolean
};

export type TabConfigManager = {
	Name: string,
	Icon: string,
	Config: ConfigFunctions
}

export type ContainerTab = {
	Name: string,
	Icon: string,
	EnableScrolling: boolean
};

export type Category = {
	Name: string
};

export type Section = {
	Name: string,
	Position: string
};

export type Toggle = {
	Name: string,
	Default: boolean,
	Flag: string | nil,
	Risky: boolean,
	Callback: (Value: boolean) -> any?
};

export type MiniToggle = {
	Default: boolean,
	Flag: string | nil,
	Callback: (Value: boolean) -> any?
};

export type TextBoxConfig = {
	Name: string,
	Default: string,
	Placeholder: string,
	Flag: string | nil,
	Numeric: boolean,
	Callback: (Text: string) -> any?
};

export type ColorPicker = {
	Name: string,
	Default: Color3,
	Flag: string | nil,
	Transparency: number,
	Callback: (Value: Color3 , Trans: number) -> any?
};

export type MiniColorPicker = {
	Default: Color3,
	Transparency: number,
	Flag: string | nil,
	Callback: (Value: Color3 , Trans: number) -> any?
};

export type Slider = {
	Name: string,
	Min: number,
	Max: number,
	Default: number,
	Type: string,
	Round: number,
	Callback: (Value: number) -> any?
};

export type Dropdown = {
	Name: string,
	Default: string | {string},
	Values: {string},
	Multi: boolean,
	Callback: (Value: string | {[string]: boolean}) -> any?
};

export type Button = {
	Name: string,
	Callback: () -> any?
};

export type Keybind = {
	Name: string,
	Default: string | Enum.KeyCode,
	Callback: (Value: string) -> any,
	Blacklist: {string | Enum.KeyCode}
};

export type MiniKeybind = {
	Default: string | Enum.KeyCode,
	Callback: (Value: string) -> any,
	Blacklist: {string | Enum.KeyCode}
};

export type Helper = {
	Text: string
};

export type Paragraph = {
	Title: string,
	Content: string
}

local env = (type(getgenv) == "function" and getgenv()) or getfenv()
local persistent = true
for _, name in ipairs({"readfile", "writefile", "isfile", "makefolder", "isfolder", "listfiles"}) do
	if type(env[name]) ~= "function" then persistent = false end
end

local files, folders = {}, {}
local function readfile(path)
	if persistent then return env.readfile(path) end
	return files[path]
end
local function writefile(path, data)
	if persistent then return env.writefile(path, data) end
	files[path] = data
end
local function isfile(path)
	if persistent then return env.isfile(path) end
	return files[path] ~= nil
end
local function delfile(path)
	if persistent then
		assert(type(env.delfile) == "function", "Delete unavailable")
		return env.delfile(path)
	end
	files[path] = nil
end
local function makefolder(path)
	if persistent then return env.makefolder(path) end
	folders[path] = true
end
local function isfolder(path)
	if persistent then return env.isfolder(path) end
	return folders[path] == true
end
local function listfiles(path)
	local names = {}
	if persistent then

		for _, entry in ipairs(env.listfiles(path)) do
			table.insert(names, path .. "/" .. entry:match("([^/\\]+)$"))
		end
	else
		local prefix = path .. "/"
		for key in pairs(files) do
			if key:sub(1,#prefix) == prefix and not key:find("/",#prefix+1,true) then
				table.insert(names,key)
			end
		end
	end
	table.sort(names)
	return names
end

local TweenService: TweenService = game:GetService('TweenService');
local UserInputService: UserInputService = game:GetService('UserInputService');
local TextService: TextService = game:GetService('TextService');
local RunService: RunService = game:GetService('RunService');
local Players: Players = game:GetService('Players');
local HttpService: HttpService = game:GetService('HttpService');
local LocalPlayer: Player = Players.LocalPlayer;
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Mouse: Mouse = LocalPlayer:GetMouse();
local CurrentCamera: Camera? = workspace.CurrentCamera;

local INSTANCE_ATTRIBUTE = "CompkillerLibraryInstance"
local Lighting = game:GetService('Lighting')

local function sweepInstances()
	local containers = { PlayerGui, workspace.CurrentCamera, Lighting }
	pcall(function() table.insert(containers, game:GetService('CoreGui')) end)
	if type(gethui) == "function" then
		pcall(function() table.insert(containers, gethui()) end)
	end
	for _, container in ipairs(containers) do
		if container then
			for _, existing in ipairs(container:GetChildren()) do
				if existing:GetAttribute(INSTANCE_ATTRIBUTE) == true then
					pcall(function() existing:Destroy() end)
				end
			end
		end
	end
end

do
	local previous = env.__CompkillerInstance
	if previous and type(previous.Destroy) == "function" then
		pcall(previous.Destroy)
	end
	env.__CompkillerInstance = nil
	sweepInstances()
end

local Compkiller = {
	Version = '1.9',
	Logo = "rbxassetid://113673727213113",
	Windows = {},
	Scale = {
		Window = UDim2.new(0, 520, 0, 499),
		Mobile = UDim2.new(0, 450,0, 375),
		TabOpen = 185,
		TabClose = 85,
	},
	ArcylicParent = CurrentCamera,
	ProtectGui = function(s) return s end,
};

Compkiller.InstantLoading = true

local monochrome = {
	Highlight = Color3.fromRGB(235, 235, 235),
	Toggle = Color3.fromRGB(165, 165, 165),
	Risky = Color3.fromRGB(205, 205, 205),
	BGDBColor = Color3.fromRGB(13, 13, 13),
	BlockColor = Color3.fromRGB(19, 19, 19),
	StrokeColor = Color3.fromRGB(38, 38, 38),
	SwitchColor = Color3.fromRGB(250, 250, 250),
	DropColor = Color3.fromRGB(27, 27, 27),
	MouseEnter = Color3.fromRGB(42, 42, 42),
	BlockBackground = Color3.fromRGB(22, 22, 22),
	LineColor = Color3.fromRGB(55, 55, 55),
	HighStrokeColor = Color3.fromRGB(64, 64, 64),
}
Compkiller.Colors = table.clone(monochrome)

Compkiller.Elements = {
	Highlight = {},
	DropHighlight = {},
	Risky = {},
	AutoButtons = {},
	BGDBColor = {},
	BlockColor = {},
	StrokeColor = {},
	SwitchColor = {},
	DropColor = {},
	BlockBackground = {},
	LineColor = {},
	HighStrokeColor = {},
};

Compkiller.DragBlacklist = {};
Compkiller.IaDrag = false;
Compkiller.LastDrag = tick();
Compkiller.Flags = {};

Compkiller._IsCapturingKey = false
Compkiller._ToggleKeyMap = {}
Compkiller._ToggleKeyForArgs = {}

function Compkiller:_BindToggleKey(args, keyName)
	if typeof(keyName) ~= "string" then
		keyName = (keyName and keyName.Name) or nil
	end
	if not keyName or keyName == "NIL" then
		self:_UnbindToggleKey(args)
		return
	end
	local prev = self._ToggleKeyForArgs[args]
	if prev and self._ToggleKeyMap[prev] then
		self._ToggleKeyMap[prev][args] = nil
	end
	self._ToggleKeyForArgs[args] = keyName
	self._ToggleKeyMap[keyName] = self._ToggleKeyMap[keyName] or {}
	self._ToggleKeyMap[keyName][args] = true
end

function Compkiller:_UnbindToggleKey(args)
	local prev = self._ToggleKeyForArgs[args]
	if prev and self._ToggleKeyMap[prev] then
		self._ToggleKeyMap[prev][args] = nil
	end
	self._ToggleKeyForArgs[args] = nil
end

function Compkiller:ToggleFlag(flag, value)
	local el = self.Flags and self.Flags[flag]
	if el and el.SetValue and el.GetValue then
		if value == nil then
			el:SetValue(not el:GetValue())
		else
			el:SetValue(value and true or false)
		end
		return el:GetValue()
	end
end

function Compkiller:BindToggleKey(flag, keyName)
	local el = self.Flags and self.Flags[flag]
	if el then
		self:_BindToggleKey(el, keyName)
	end
end

function Compkiller:Unload()
	if self._blockedConnection then
		self._blockedConnection:Disconnect()
		self._blockedConnection = nil
	end
	if self._ToggleKeyInputConn then
		pcall(function() self._ToggleKeyInputConn:Disconnect() end)
		self._ToggleKeyInputConn = nil
	end
	for _, window in ipairs(self.Windows) do
		pcall(function() window:Destroy() end)
	end
	table.clear(self.Windows)
	if self.NOTIFY_GUI then
		pcall(function() self.NOTIFY_GUI:Destroy() end)
		self.NOTIFY_GUI = nil
	end
	sweepInstances()
end

env.__CompkillerInstance = {
	Destroy = function()
		Compkiller:Unload()
	end,
}

if not Compkiller._ToggleKeyInputConn then
	Compkiller._ToggleKeyInputConn = UserInputService.InputBegan:Connect(function(input, gp)
		if gp or UserInputService:GetFocusedTextBox() then return end
		if Compkiller._IsCapturingKey then return end
		local keyName = input.KeyCode.Name
		if input.UserInputType == Enum.UserInputType.MouseButton1 then keyName = "MouseLeft"
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then keyName = "MouseRight"
		elseif input.KeyCode == Enum.KeyCode.Unknown then return end
		local map = Compkiller._ToggleKeyMap[keyName]
		if map then
			for args,_ in next, map do
				if type(args.GetValue) == "function" and type(args.SetValue) == "function" then
					args:SetValue(not args:GetValue())
				end
			end
		end
	end)
end

Compkiller.Lucide = {
	["lucide-house"] = "rbxassetid://10723407389",
	['lucide-mouse-2'] = "rbxassetid://10088146939",
	['lucide-internet'] = "rbxassetid://12785195438",
	['lucide-earth'] = "rbxassetid://115986292591138",
	['lucide-settings-3'] = "rbxassetid://14007344336",
	["lucide-accessibility"] = "rbxassetid://10709751939",
	["lucide-activity"] = "rbxassetid://10709752035",
	["lucide-air-vent"] = "rbxassetid://10709752131",
	["lucide-airplay"] = "rbxassetid://10709752254",
	["lucide-alarm-check"] = "rbxassetid://10709752405",
	["lucide-alarm-clock"] = "rbxassetid://10709752630",
	["lucide-alarm-clock-off"] = "rbxassetid://10709752508",
	["lucide-alarm-minus"] = "rbxassetid://10709752732",
	["lucide-alarm-plus"] = "rbxassetid://10709752825",
	["lucide-album"] = "rbxassetid://10709752906",
	["lucide-alert-circle"] = "rbxassetid://10709752996",
	["lucide-alert-octagon"] = "rbxassetid://10709753064",
	["lucide-alert-triangle"] = "rbxassetid://10709753149",
	["lucide-align-center"] = "rbxassetid://10709753570",
	["lucide-align-center-horizontal"] = "rbxassetid://10709753272",
	["lucide-align-center-vertical"] = "rbxassetid://10709753421",
	["lucide-align-end-horizontal"] = "rbxassetid://10709753692",
	["lucide-align-end-vertical"] = "rbxassetid://10709753808",
	["lucide-align-horizontal-distribute-center"] = "rbxassetid://10747779791",
	["lucide-align-horizontal-distribute-end"] = "rbxassetid://10747784534",
	["lucide-align-horizontal-distribute-start"] = "rbxassetid://10709754118",
	["lucide-align-horizontal-justify-center"] = "rbxassetid://10709754204",
	["lucide-align-horizontal-justify-end"] = "rbxassetid://10709754317",
	["lucide-align-horizontal-justify-start"] = "rbxassetid://10709754436",
	["lucide-align-horizontal-space-around"] = "rbxassetid://10709754590",
	["lucide-align-horizontal-space-between"] = "rbxassetid://10709754749",
	["lucide-align-justify"] = "rbxassetid://10709759610",
	["lucide-align-left"] = "rbxassetid://10709759764",
	["lucide-align-right"] = "rbxassetid://10709759895",
	["lucide-align-start-horizontal"] = "rbxassetid://10709760051",
	["lucide-align-start-vertical"] = "rbxassetid://10709760244",
	["lucide-align-vertical-distribute-center"] = "rbxassetid://10709760351",
	["lucide-align-vertical-distribute-end"] = "rbxassetid://10709760434",
	["lucide-align-vertical-distribute-start"] = "rbxassetid://10709760612",
	["lucide-align-vertical-justify-center"] = "rbxassetid://10709760814",
	["lucide-align-vertical-justify-end"] = "rbxassetid://10709761003",
	["lucide-align-vertical-justify-start"] = "rbxassetid://10709761176",
	["lucide-align-vertical-space-around"] = "rbxassetid://10709761324",
	["lucide-align-vertical-space-between"] = "rbxassetid://10709761434",
	["lucide-anchor"] = "rbxassetid://10709761530",
	["lucide-angry"] = "rbxassetid://10709761629",
	["lucide-annoyed"] = "rbxassetid://10709761722",
	["lucide-aperture"] = "rbxassetid://10709761813",
	["lucide-apple"] = "rbxassetid://10709761889",
	["lucide-archive"] = "rbxassetid://10709762233",
	["lucide-archive-restore"] = "rbxassetid://10709762058",
	["lucide-armchair"] = "rbxassetid://10709762327",
	["lucide-arrow-big-down"] = "rbxassetid://10747796644",
	["lucide-arrow-big-left"] = "rbxassetid://10709762574",
	["lucide-arrow-big-right"] = "rbxassetid://10709762727",
	["lucide-arrow-big-up"] = "rbxassetid://10709762879",
	["lucide-arrow-down"] = "rbxassetid://10709767827",
	["lucide-arrow-down-circle"] = "rbxassetid://10709763034",
	["lucide-arrow-down-left"] = "rbxassetid://10709767656",
	["lucide-arrow-down-right"] = "rbxassetid://10709767750",
	["lucide-arrow-left"] = "rbxassetid://10709768114",
	["lucide-arrow-left-circle"] = "rbxassetid://10709767936",
	["lucide-arrow-left-right"] = "rbxassetid://10709768019",
	["lucide-arrow-right"] = "rbxassetid://10709768347",
	["lucide-arrow-right-circle"] = "rbxassetid://10709768226",
	["lucide-arrow-up"] = "rbxassetid://10709768939",
	["lucide-arrow-up-circle"] = "rbxassetid://10709768432",
	["lucide-arrow-up-down"] = "rbxassetid://10709768538",
	["lucide-arrow-up-left"] = "rbxassetid://10709768661",
	["lucide-arrow-up-right"] = "rbxassetid://10709768787",
	["lucide-asterisk"] = "rbxassetid://10709769095",
	["lucide-at-sign"] = "rbxassetid://10709769286",
	["lucide-award"] = "rbxassetid://10709769406",
	["lucide-axe"] = "rbxassetid://10709769508",
	["lucide-axis-3d"] = "rbxassetid://10709769598",
	["lucide-baby"] = "rbxassetid://10709769732",
	["lucide-backpack"] = "rbxassetid://10709769841",
	["lucide-baggage-claim"] = "rbxassetid://10709769935",
	["lucide-banana"] = "rbxassetid://10709770005",
	["lucide-banknote"] = "rbxassetid://10709770178",
	["lucide-bar-chart"] = "rbxassetid://10709773755",
	["lucide-bar-chart-2"] = "rbxassetid://10709770317",
	["lucide-bar-chart-3"] = "rbxassetid://10709770431",
	["lucide-bar-chart-4"] = "rbxassetid://10709770560",
	["lucide-bar-chart-horizontal"] = "rbxassetid://10709773669",
	["lucide-barcode"] = "rbxassetid://10747360675",
	["lucide-baseline"] = "rbxassetid://10709773863",
	["lucide-bath"] = "rbxassetid://10709773963",
	["lucide-battery"] = "rbxassetid://10709774640",
	["lucide-battery-charging"] = "rbxassetid://10709774068",
	["lucide-battery-full"] = "rbxassetid://10709774206",
	["lucide-battery-low"] = "rbxassetid://10709774370",
	["lucide-battery-medium"] = "rbxassetid://10709774513",
	["lucide-beaker"] = "rbxassetid://10709774756",
	["lucide-bed"] = "rbxassetid://10709775036",
	["lucide-bed-double"] = "rbxassetid://10709774864",
	["lucide-bed-single"] = "rbxassetid://10709774968",
	["lucide-beer"] = "rbxassetid://10709775167",
	["lucide-bell"] = "rbxassetid://10709775704",
	["lucide-bell-minus"] = "rbxassetid://10709775241",
	["lucide-bell-off"] = "rbxassetid://10709775320",
	["lucide-bell-plus"] = "rbxassetid://10709775448",
	["lucide-bell-ring"] = "rbxassetid://10709775560",
	["lucide-bike"] = "rbxassetid://10709775894",
	["lucide-binary"] = "rbxassetid://10709776050",
	["lucide-bitcoin"] = "rbxassetid://10709776126",
	["lucide-bluetooth"] = "rbxassetid://10709776655",
	["lucide-bluetooth-connected"] = "rbxassetid://10709776240",
	["lucide-bluetooth-off"] = "rbxassetid://10709776344",
	["lucide-bluetooth-searching"] = "rbxassetid://10709776501",
	["lucide-bold"] = "rbxassetid://10747813908",
	["lucide-bomb"] = "rbxassetid://10709781460",
	["lucide-bone"] = "rbxassetid://10709781605",
	["lucide-book"] = "rbxassetid://10709781824",
	["lucide-book-open"] = "rbxassetid://10709781717",
	["lucide-bookmark"] = "rbxassetid://10709782154",
	["lucide-bookmark-minus"] = "rbxassetid://10709781919",
	["lucide-bookmark-plus"] = "rbxassetid://10709782044",
	["lucide-bot"] = "rbxassetid://10709782230",
	["lucide-box"] = "rbxassetid://10709782497",
	["lucide-box-select"] = "rbxassetid://10709782342",
	["lucide-boxes"] = "rbxassetid://10709782582",
	["lucide-briefcase"] = "rbxassetid://10709782662",
	["lucide-brush"] = "rbxassetid://10709782758",
	["lucide-bug"] = "rbxassetid://10709782845",
	["lucide-building"] = "rbxassetid://10709783051",
	["lucide-building-2"] = "rbxassetid://10709782939",
	["lucide-bus"] = "rbxassetid://10709783137",
	["lucide-cake"] = "rbxassetid://10709783217",
	["lucide-calculator"] = "rbxassetid://10709783311",
	["lucide-calendar"] = "rbxassetid://10709789505",
	["lucide-calendar-check"] = "rbxassetid://10709783474",
	["lucide-calendar-check-2"] = "rbxassetid://10709783392",
	["lucide-calendar-clock"] = "rbxassetid://10709783577",
	["lucide-calendar-days"] = "rbxassetid://10709783673",
	["lucide-calendar-heart"] = "rbxassetid://10709783835",
	["lucide-calendar-minus"] = "rbxassetid://10709783959",
	["lucide-calendar-off"] = "rbxassetid://10709788784",
	["lucide-calendar-plus"] = "rbxassetid://10709788937",
	["lucide-calendar-range"] = "rbxassetid://10709789053",
	["lucide-calendar-search"] = "rbxassetid://10709789200",
	["lucide-calendar-x"] = "rbxassetid://10709789407",
	["lucide-calendar-x-2"] = "rbxassetid://10709789329",
	["lucide-camera"] = "rbxassetid://10709789686",
	["lucide-camera-off"] = "rbxassetid://10747822677",
	["lucide-car"] = "rbxassetid://10709789810",
	["lucide-carrot"] = "rbxassetid://10709789960",
	["lucide-cast"] = "rbxassetid://10709790097",
	["lucide-charge"] = "rbxassetid://10709790202",
	["lucide-check"] = "rbxassetid://10709790644",
	["lucide-check-circle"] = "rbxassetid://10709790387",
	["lucide-check-circle-2"] = "rbxassetid://10709790298",
	["lucide-check-square"] = "rbxassetid://10709790537",
	["lucide-chef-hat"] = "rbxassetid://10709790757",
	["lucide-cherry"] = "rbxassetid://10709790875",
	["lucide-chevron-down"] = "rbxassetid://10709790948",
	["lucide-chevron-first"] = "rbxassetid://10709791015",
	["lucide-chevron-last"] = "rbxassetid://10709791130",
	["lucide-chevron-left"] = "rbxassetid://10709791281",
	["lucide-chevron-right"] = "rbxassetid://10709791437",
	["lucide-chevron-up"] = "rbxassetid://10709791523",
	["lucide-chevrons-down"] = "rbxassetid://10709796864",
	["lucide-chevrons-down-up"] = "rbxassetid://10709791632",
	["lucide-chevrons-left"] = "rbxassetid://10709797151",
	["lucide-chevrons-left-right"] = "rbxassetid://10709797006",
	["lucide-chevrons-right"] = "rbxassetid://10709797382",
	["lucide-chevrons-right-left"] = "rbxassetid://10709797274",
	["lucide-chevrons-up"] = "rbxassetid://10709797622",
	["lucide-chevrons-up-down"] = "rbxassetid://10709797508",
	["lucide-chrome"] = "rbxassetid://10709797725",
	["lucide-circle"] = "rbxassetid://10709798174",
	["lucide-circle-dot"] = "rbxassetid://10709797837",
	["lucide-circle-ellipsis"] = "rbxassetid://10709797985",
	["lucide-circle-slashed"] = "rbxassetid://10709798100",
	["lucide-citrus"] = "rbxassetid://10709798276",
	["lucide-clapperboard"] = "rbxassetid://10709798350",
	["lucide-clipboard"] = "rbxassetid://10709799288",
	["lucide-clipboard-check"] = "rbxassetid://10709798443",
	["lucide-clipboard-copy"] = "rbxassetid://10709798574",
	["lucide-clipboard-edit"] = "rbxassetid://10709798682",
	["lucide-clipboard-list"] = "rbxassetid://10709798792",
	["lucide-clipboard-signature"] = "rbxassetid://10709798890",
	["lucide-clipboard-type"] = "rbxassetid://10709798999",
	["lucide-clipboard-x"] = "rbxassetid://10709799124",
	["lucide-clock"] = "rbxassetid://10709805144",
	["lucide-clock-1"] = "rbxassetid://10709799535",
	["lucide-clock-10"] = "rbxassetid://10709799718",
	["lucide-clock-11"] = "rbxassetid://10709799818",
	["lucide-clock-12"] = "rbxassetid://10709799962",
	["lucide-clock-2"] = "rbxassetid://10709803876",
	["lucide-clock-3"] = "rbxassetid://10709803989",
	["lucide-clock-4"] = "rbxassetid://10709804164",
	["lucide-clock-5"] = "rbxassetid://10709804291",
	["lucide-clock-6"] = "rbxassetid://10709804435",
	["lucide-clock-7"] = "rbxassetid://10709804599",
	["lucide-clock-8"] = "rbxassetid://10709804784",
	["lucide-clock-9"] = "rbxassetid://10709804996",
	["lucide-cloud"] = "rbxassetid://10709806740",
	["lucide-cloud-cog"] = "rbxassetid://10709805262",
	["lucide-cloud-drizzle"] = "rbxassetid://10709805371",
	["lucide-cloud-fog"] = "rbxassetid://10709805477",
	["lucide-cloud-hail"] = "rbxassetid://10709805596",
	["lucide-cloud-lightning"] = "rbxassetid://10709805727",
	["lucide-cloud-moon"] = "rbxassetid://10709805942",
	["lucide-cloud-moon-rain"] = "rbxassetid://10709805838",
	["lucide-cloud-off"] = "rbxassetid://10709806060",
	["lucide-cloud-rain"] = "rbxassetid://10709806277",
	["lucide-cloud-rain-wind"] = "rbxassetid://10709806166",
	["lucide-cloud-snow"] = "rbxassetid://10709806374",
	["lucide-cloud-sun"] = "rbxassetid://10709806631",
	["lucide-cloud-sun-rain"] = "rbxassetid://10709806475",
	["lucide-cloudy"] = "rbxassetid://10709806859",
	["lucide-clover"] = "rbxassetid://10709806995",
	["lucide-code"] = "rbxassetid://10709810463",
	["lucide-code-2"] = "rbxassetid://10709807111",
	["lucide-codepen"] = "rbxassetid://10709810534",
	["lucide-codesandbox"] = "rbxassetid://10709810676",
	["lucide-coffee"] = "rbxassetid://10709810814",
	["lucide-cog"] = "rbxassetid://10709810948",
	["lucide-coins"] = "rbxassetid://10709811110",
	["lucide-columns"] = "rbxassetid://10709811261",
	["lucide-command"] = "rbxassetid://10709811365",
	["lucide-compass"] = "rbxassetid://10709811445",
	["lucide-component"] = "rbxassetid://10709811595",
	["lucide-concierge-bell"] = "rbxassetid://10709811706",
	["lucide-connection"] = "rbxassetid://10747361219",
	["lucide-contact"] = "rbxassetid://10709811834",
	["lucide-contrast"] = "rbxassetid://10709811939",
	["lucide-cookie"] = "rbxassetid://10709812067",
	["lucide-copy"] = "rbxassetid://10709812159",
	["lucide-copyleft"] = "rbxassetid://10709812251",
	["lucide-copyright"] = "rbxassetid://10709812311",
	["lucide-corner-down-left"] = "rbxassetid://10709812396",
	["lucide-corner-down-right"] = "rbxassetid://10709812485",
	["lucide-corner-left-down"] = "rbxassetid://10709812632",
	["lucide-corner-left-up"] = "rbxassetid://10709812784",
	["lucide-corner-right-down"] = "rbxassetid://10709812939",
	["lucide-corner-right-up"] = "rbxassetid://10709813094",
	["lucide-corner-up-left"] = "rbxassetid://10709813185",
	["lucide-corner-up-right"] = "rbxassetid://10709813281",
	["lucide-cpu"] = "rbxassetid://10709813383",
	["lucide-croissant"] = "rbxassetid://10709818125",
	["lucide-crop"] = "rbxassetid://10709818245",
	["lucide-cross"] = "rbxassetid://10709818399",
	["lucide-crosshair"] = "rbxassetid://10709818534",
	["lucide-crown"] = "rbxassetid://10709818626",
	["lucide-cup-soda"] = "rbxassetid://10709818763",
	["lucide-curly-braces"] = "rbxassetid://10709818847",
	["lucide-currency"] = "rbxassetid://10709818931",
	["lucide-database"] = "rbxassetid://10709818996",
	["lucide-delete"] = "rbxassetid://10709819059",
	["lucide-diamond"] = "rbxassetid://10709819149",
	["lucide-dice-1"] = "rbxassetid://10709819266",
	["lucide-dice-2"] = "rbxassetid://10709819361",
	["lucide-dice-3"] = "rbxassetid://10709819508",
	["lucide-dice-4"] = "rbxassetid://10709819670",
	["lucide-dice-5"] = "rbxassetid://10709819801",
	["lucide-dice-6"] = "rbxassetid://10709819896",
	["lucide-dices"] = "rbxassetid://10723343321",
	["lucide-diff"] = "rbxassetid://10723343416",
	["lucide-disc"] = "rbxassetid://10723343537",
	["lucide-divide"] = "rbxassetid://10723343805",
	["lucide-divide-circle"] = "rbxassetid://10723343636",
	["lucide-divide-square"] = "rbxassetid://10723343737",
	["lucide-dollar-sign"] = "rbxassetid://10723343958",
	["lucide-download"] = "rbxassetid://10723344270",
	["lucide-download-cloud"] = "rbxassetid://10723344088",
	["lucide-droplet"] = "rbxassetid://10723344432",
	["lucide-droplets"] = "rbxassetid://10734883356",
	["lucide-drumstick"] = "rbxassetid://10723344737",
	["lucide-edit"] = "rbxassetid://10734883598",
	["lucide-edit-2"] = "rbxassetid://10723344885",
	["lucide-edit-3"] = "rbxassetid://10723345088",
	["lucide-egg"] = "rbxassetid://10723345518",
	["lucide-egg-fried"] = "rbxassetid://10723345347",
	["lucide-electricity"] = "rbxassetid://10723345749",
	["lucide-electricity-off"] = "rbxassetid://10723345643",
	["lucide-equal"] = "rbxassetid://10723345990",
	["lucide-equal-not"] = "rbxassetid://10723345866",
	["lucide-eraser"] = "rbxassetid://10723346158",
	["lucide-euro"] = "rbxassetid://10723346372",
	["lucide-expand"] = "rbxassetid://10723346553",
	["lucide-external-link"] = "rbxassetid://10723346684",
	["lucide-eye"] = "rbxassetid://10723346959",
	["lucide-eye-off"] = "rbxassetid://10723346871",
	["lucide-factory"] = "rbxassetid://10723347051",
	["lucide-fan"] = "rbxassetid://10723354359",
	["lucide-fast-forward"] = "rbxassetid://10723354521",
	["lucide-feather"] = "rbxassetid://10723354671",
	["lucide-figma"] = "rbxassetid://10723354801",
	["lucide-file"] = "rbxassetid://10723374641",
	["lucide-file-archive"] = "rbxassetid://10723354921",
	["lucide-file-audio"] = "rbxassetid://10723355148",
	["lucide-file-audio-2"] = "rbxassetid://10723355026",
	["lucide-file-axis-3d"] = "rbxassetid://10723355272",
	["lucide-file-badge"] = "rbxassetid://10723355622",
	["lucide-file-badge-2"] = "rbxassetid://10723355451",
	["lucide-file-bar-chart"] = "rbxassetid://10723355887",
	["lucide-file-bar-chart-2"] = "rbxassetid://10723355746",
	["lucide-file-box"] = "rbxassetid://10723355989",
	["lucide-file-check"] = "rbxassetid://10723356210",
	["lucide-file-check-2"] = "rbxassetid://10723356100",
	["lucide-file-clock"] = "rbxassetid://10723356329",
	["lucide-file-code"] = "rbxassetid://10723356507",
	["lucide-file-cog"] = "rbxassetid://10723356830",
	["lucide-file-cog-2"] = "rbxassetid://10723356676",
	["lucide-file-diff"] = "rbxassetid://10723357039",
	["lucide-file-digit"] = "rbxassetid://10723357151",
	["lucide-file-down"] = "rbxassetid://10723357322",
	["lucide-file-edit"] = "rbxassetid://10723357495",
	["lucide-file-heart"] = "rbxassetid://10723357637",
	["lucide-file-image"] = "rbxassetid://10723357790",
	["lucide-file-input"] = "rbxassetid://10723357933",
	["lucide-file-json"] = "rbxassetid://10723364435",
	["lucide-file-json-2"] = "rbxassetid://10723364361",
	["lucide-file-key"] = "rbxassetid://10723364605",
	["lucide-file-key-2"] = "rbxassetid://10723364515",
	["lucide-file-line-chart"] = "rbxassetid://10723364725",
	["lucide-file-lock"] = "rbxassetid://10723364957",
	["lucide-file-lock-2"] = "rbxassetid://10723364861",
	["lucide-file-minus"] = "rbxassetid://10723365254",
	["lucide-file-minus-2"] = "rbxassetid://10723365086",
	["lucide-file-output"] = "rbxassetid://10723365457",
	["lucide-file-pie-chart"] = "rbxassetid://10723365598",
	["lucide-file-plus"] = "rbxassetid://10723365877",
	["lucide-file-plus-2"] = "rbxassetid://10723365766",
	["lucide-file-question"] = "rbxassetid://10723365987",
	["lucide-file-scan"] = "rbxassetid://10723366167",
	["lucide-file-search"] = "rbxassetid://10723366550",
	["lucide-file-search-2"] = "rbxassetid://10723366340",
	["lucide-file-signature"] = "rbxassetid://10723366741",
	["lucide-file-spreadsheet"] = "rbxassetid://10723366962",
	["lucide-file-symlink"] = "rbxassetid://10723367098",
	["lucide-file-terminal"] = "rbxassetid://10723367244",
	["lucide-file-text"] = "rbxassetid://10723367380",
	["lucide-file-type"] = "rbxassetid://10723367606",
	["lucide-file-type-2"] = "rbxassetid://10723367509",
	["lucide-file-up"] = "rbxassetid://10723367734",
	["lucide-file-video"] = "rbxassetid://10723373884",
	["lucide-file-video-2"] = "rbxassetid://10723367834",
	["lucide-file-volume"] = "rbxassetid://10723374172",
	["lucide-file-volume-2"] = "rbxassetid://10723374030",
	["lucide-file-warning"] = "rbxassetid://10723374276",
	["lucide-file-x"] = "rbxassetid://10723374544",
	["lucide-file-x-2"] = "rbxassetid://10723374378",
	["lucide-files"] = "rbxassetid://10723374759",
	["lucide-film"] = "rbxassetid://10723374981",
	["lucide-filter"] = "rbxassetid://10723375128",
	["lucide-fingerprint"] = "rbxassetid://10723375250",
	["lucide-flag"] = "rbxassetid://10723375890",
	["lucide-flag-off"] = "rbxassetid://10723375443",
	["lucide-flag-triangle-left"] = "rbxassetid://10723375608",
	["lucide-flag-triangle-right"] = "rbxassetid://10723375727",
	["lucide-flame"] = "rbxassetid://10723376114",
	["lucide-flashlight"] = "rbxassetid://10723376471",
	["lucide-flashlight-off"] = "rbxassetid://10723376365",
	["lucide-flask-conical"] = "rbxassetid://10734883986",
	["lucide-flask-round"] = "rbxassetid://10723376614",
	["lucide-flip-horizontal"] = "rbxassetid://10723376884",
	["lucide-flip-horizontal-2"] = "rbxassetid://10723376745",
	["lucide-flip-vertical"] = "rbxassetid://10723377138",
	["lucide-flip-vertical-2"] = "rbxassetid://10723377026",
	["lucide-flower"] = "rbxassetid://10747830374",
	["lucide-flower-2"] = "rbxassetid://10723377305",
	["lucide-focus"] = "rbxassetid://10723377537",
	["lucide-folder"] = "rbxassetid://10723387563",
	["lucide-folder-archive"] = "rbxassetid://10723384478",
	["lucide-folder-check"] = "rbxassetid://10723384605",
	["lucide-folder-clock"] = "rbxassetid://10723384731",
	["lucide-folder-closed"] = "rbxassetid://10723384893",
	["lucide-folder-cog"] = "rbxassetid://10723385213",
	["lucide-folder-cog-2"] = "rbxassetid://10723385036",
	["lucide-folder-down"] = "rbxassetid://10723385338",
	["lucide-folder-edit"] = "rbxassetid://10723385445",
	["lucide-folder-heart"] = "rbxassetid://10723385545",
	["lucide-folder-input"] = "rbxassetid://10723385721",
	["lucide-folder-key"] = "rbxassetid://10723385848",
	["lucide-folder-lock"] = "rbxassetid://10723386005",
	["lucide-folder-minus"] = "rbxassetid://10723386127",
	["lucide-folder-open"] = "rbxassetid://10723386277",
	["lucide-folder-output"] = "rbxassetid://10723386386",
	["lucide-folder-plus"] = "rbxassetid://10723386531",
	["lucide-folder-search"] = "rbxassetid://10723386787",
	["lucide-folder-search-2"] = "rbxassetid://10723386674",
	["lucide-folder-symlink"] = "rbxassetid://10723386930",
	["lucide-folder-tree"] = "rbxassetid://10723387085",
	["lucide-folder-up"] = "rbxassetid://10723387265",
	["lucide-folder-x"] = "rbxassetid://10723387448",
	["lucide-folders"] = "rbxassetid://10723387721",
	["lucide-form-input"] = "rbxassetid://10723387841",
	["lucide-forward"] = "rbxassetid://10723388016",
	["lucide-frame"] = "rbxassetid://10723394389",
	["lucide-framer"] = "rbxassetid://10723394565",
	["lucide-frown"] = "rbxassetid://10723394681",
	["lucide-fuel"] = "rbxassetid://10723394846",
	["lucide-function-square"] = "rbxassetid://10723395041",
	["lucide-gamepad"] = "rbxassetid://10723395457",
	["lucide-gamepad-2"] = "rbxassetid://10723395215",
	["lucide-gauge"] = "rbxassetid://10723395708",
	["lucide-gavel"] = "rbxassetid://10723395896",
	["lucide-gem"] = "rbxassetid://10723396000",
	["lucide-ghost"] = "rbxassetid://10723396107",
	["lucide-gift"] = "rbxassetid://10723396402",
	["lucide-gift-card"] = "rbxassetid://10723396225",
	["lucide-git-branch"] = "rbxassetid://10723396676",
	["lucide-git-branch-plus"] = "rbxassetid://10723396542",
	["lucide-git-commit"] = "rbxassetid://10723396812",
	["lucide-git-compare"] = "rbxassetid://10723396954",
	["lucide-git-fork"] = "rbxassetid://10723397049",
	["lucide-git-merge"] = "rbxassetid://10723397165",
	["lucide-git-pull-request"] = "rbxassetid://10723397431",
	["lucide-git-pull-request-closed"] = "rbxassetid://10723397268",
	["lucide-git-pull-request-draft"] = "rbxassetid://10734884302",
	["lucide-glass"] = "rbxassetid://10723397788",
	["lucide-glass-2"] = "rbxassetid://10723397529",
	["lucide-glass-water"] = "rbxassetid://10723397678",
	["lucide-glasses"] = "rbxassetid://10723397895",
	["lucide-globe"] = "rbxassetid://10723404337",
	["lucide-globe-2"] = "rbxassetid://10723398002",
	["lucide-grab"] = "rbxassetid://10723404472",
	["lucide-graduation-cap"] = "rbxassetid://10723404691",
	["lucide-grape"] = "rbxassetid://10723404822",
	["lucide-grid"] = "rbxassetid://10723404936",
	["lucide-grip-horizontal"] = "rbxassetid://10723405089",
	["lucide-grip-vertical"] = "rbxassetid://10723405236",
	["lucide-hammer"] = "rbxassetid://10723405360",
	["lucide-hand"] = "rbxassetid://10723405649",
	["lucide-hand-metal"] = "rbxassetid://10723405508",
	["lucide-hard-drive"] = "rbxassetid://10723405749",
	["lucide-hard-hat"] = "rbxassetid://10723405859",
	["lucide-hash"] = "rbxassetid://10723405975",
	["lucide-haze"] = "rbxassetid://10723406078",
	["lucide-headphones"] = "rbxassetid://10723406165",
	["lucide-heart"] = "rbxassetid://10723406885",
	["lucide-heart-crack"] = "rbxassetid://10723406299",
	["lucide-heart-handshake"] = "rbxassetid://10723406480",
	["lucide-heart-off"] = "rbxassetid://10723406662",
	["lucide-heart-pulse"] = "rbxassetid://10723406795",
	["lucide-help-circle"] = "rbxassetid://10723406988",
	["lucide-hexagon"] = "rbxassetid://10723407092",
	["lucide-highlighter"] = "rbxassetid://10723407192",
	["lucide-history"] = "rbxassetid://10723407335",
	["lucide-home"] = "rbxassetid://10723407389",
	["lucide-hourglass"] = "rbxassetid://10723407498",
	["lucide-ice-cream"] = "rbxassetid://10723414308",
	["lucide-image"] = "rbxassetid://10723415040",
	["lucide-image-minus"] = "rbxassetid://10723414487",
	["lucide-image-off"] = "rbxassetid://10723414677",
	["lucide-image-plus"] = "rbxassetid://10723414827",
	["lucide-import"] = "rbxassetid://10723415205",
	["lucide-inbox"] = "rbxassetid://10723415335",
	["lucide-indent"] = "rbxassetid://10723415494",
	["lucide-indian-rupee"] = "rbxassetid://10723415642",
	["lucide-infinity"] = "rbxassetid://10723415766",
	["lucide-info"] = "rbxassetid://10723415903",
	["lucide-inspect"] = "rbxassetid://10723416057",
	["lucide-italic"] = "rbxassetid://10723416195",
	["lucide-japanese-yen"] = "rbxassetid://10723416363",
	["lucide-joystick"] = "rbxassetid://10723416527",
	["lucide-key"] = "rbxassetid://10723416652",
	["lucide-keyboard"] = "rbxassetid://10723416765",
	["lucide-lamp"] = "rbxassetid://10723417513",
	["lucide-lamp-ceiling"] = "rbxassetid://10723416922",
	["lucide-lamp-desk"] = "rbxassetid://10723417016",
	["lucide-lamp-floor"] = "rbxassetid://10723417131",
	["lucide-lamp-wall-down"] = "rbxassetid://10723417240",
	["lucide-lamp-wall-up"] = "rbxassetid://10723417356",
	["lucide-landmark"] = "rbxassetid://10723417608",
	["lucide-languages"] = "rbxassetid://10723417703",
	["lucide-laptop"] = "rbxassetid://10723423881",
	["lucide-laptop-2"] = "rbxassetid://10723417797",
	["lucide-lasso"] = "rbxassetid://10723424235",
	["lucide-lasso-select"] = "rbxassetid://10723424058",
	["lucide-laugh"] = "rbxassetid://10723424372",
	["lucide-layers"] = "rbxassetid://10723424505",
	["lucide-layout"] = "rbxassetid://10723425376",
	["lucide-layout-dashboard"] = "rbxassetid://10723424646",
	["lucide-layout-grid"] = "rbxassetid://10723424838",
	["lucide-layout-list"] = "rbxassetid://10723424963",
	["lucide-layout-template"] = "rbxassetid://10723425187",
	["lucide-leaf"] = "rbxassetid://10723425539",
	["lucide-library"] = "rbxassetid://10723425615",
	["lucide-life-buoy"] = "rbxassetid://10723425685",
	["lucide-lightbulb"] = "rbxassetid://10723425852",
	["lucide-lightbulb-off"] = "rbxassetid://10723425762",
	["lucide-line-chart"] = "rbxassetid://10723426393",
	["lucide-link"] = "rbxassetid://10723426722",
	["lucide-link-2"] = "rbxassetid://10723426595",
	["lucide-link-2-off"] = "rbxassetid://10723426513",
	["lucide-list"] = "rbxassetid://10723433811",
	["lucide-list-checks"] = "rbxassetid://10734884548",
	["lucide-list-end"] = "rbxassetid://10723426886",
	["lucide-list-minus"] = "rbxassetid://10723426986",
	["lucide-list-music"] = "rbxassetid://10723427081",
	["lucide-list-ordered"] = "rbxassetid://10723427199",
	["lucide-list-plus"] = "rbxassetid://10723427334",
	["lucide-list-start"] = "rbxassetid://10723427494",
	["lucide-list-video"] = "rbxassetid://10723427619",
	["lucide-list-x"] = "rbxassetid://10723433655",
	["lucide-loader"] = "rbxassetid://10723434070",
	["lucide-loader-2"] = "rbxassetid://10723433935",
	["lucide-locate"] = "rbxassetid://10723434557",
	["lucide-locate-fixed"] = "rbxassetid://10723434236",
	["lucide-locate-off"] = "rbxassetid://10723434379",
	["lucide-lock"] = "rbxassetid://10723434711",
	["lucide-log-in"] = "rbxassetid://10723434830",
	["lucide-log-out"] = "rbxassetid://10723434906",
	["lucide-luggage"] = "rbxassetid://10723434993",
	["lucide-magnet"] = "rbxassetid://10723435069",
	["lucide-mail"] = "rbxassetid://10734885430",
	["lucide-mail-check"] = "rbxassetid://10723435182",
	["lucide-mail-minus"] = "rbxassetid://10723435261",
	["lucide-mail-open"] = "rbxassetid://10723435342",
	["lucide-mail-plus"] = "rbxassetid://10723435443",
	["lucide-mail-question"] = "rbxassetid://10723435515",
	["lucide-mail-search"] = "rbxassetid://10734884739",
	["lucide-mail-warning"] = "rbxassetid://10734885015",
	["lucide-mail-x"] = "rbxassetid://10734885247",
	["lucide-mails"] = "rbxassetid://10734885614",
	["lucide-map"] = "rbxassetid://10734886202",
	["lucide-map-pin"] = "rbxassetid://10734886004",
	["lucide-map-pin-off"] = "rbxassetid://10734885803",
	["lucide-maximize"] = "rbxassetid://10734886735",
	["lucide-maximize-2"] = "rbxassetid://10734886496",
	["lucide-medal"] = "rbxassetid://10734887072",
	["lucide-megaphone"] = "rbxassetid://10734887454",
	["lucide-megaphone-off"] = "rbxassetid://10734887311",
	["lucide-meh"] = "rbxassetid://10734887603",
	["lucide-menu"] = "rbxassetid://10734887784",
	["lucide-message-circle"] = "rbxassetid://10734888000",
	["lucide-message-square"] = "rbxassetid://10734888228",
	["lucide-mic"] = "rbxassetid://10734888864",
	["lucide-mic-2"] = "rbxassetid://10734888430",
	["lucide-mic-off"] = "rbxassetid://10734888646",
	["lucide-microscope"] = "rbxassetid://10734889106",
	["lucide-microwave"] = "rbxassetid://10734895076",
	["lucide-milestone"] = "rbxassetid://10734895310",
	["lucide-minimize"] = "rbxassetid://10734895698",
	["lucide-minimize-2"] = "rbxassetid://10734895530",
	["lucide-minus"] = "rbxassetid://10734896206",
	["lucide-minus-circle"] = "rbxassetid://10734895856",
	["lucide-minus-square"] = "rbxassetid://10734896029",
	["lucide-monitor"] = "rbxassetid://10734896881",
	["lucide-monitor-off"] = "rbxassetid://10734896360",
	["lucide-monitor-speaker"] = "rbxassetid://10734896512",
	["lucide-moon"] = "rbxassetid://10734897102",
	["lucide-more-horizontal"] = "rbxassetid://10734897250",
	["lucide-more-vertical"] = "rbxassetid://10734897387",
	["lucide-mountain"] = "rbxassetid://10734897956",
	["lucide-mountain-snow"] = "rbxassetid://10734897665",
	["lucide-mouse"] = "rbxassetid://10734898592",
	["lucide-mouse-pointer"] = "rbxassetid://10734898476",
	["lucide-mouse-pointer-2"] = "rbxassetid://10734898194",
	["lucide-mouse-pointer-click"] = "rbxassetid://10734898355",
	["lucide-move"] = "rbxassetid://10734900011",
	["lucide-move-3d"] = "rbxassetid://10734898756",
	["lucide-move-diagonal"] = "rbxassetid://10734899164",
	["lucide-move-diagonal-2"] = "rbxassetid://10734898934",
	["lucide-move-horizontal"] = "rbxassetid://10734899414",
	["lucide-move-vertical"] = "rbxassetid://10734899821",
	["lucide-music"] = "rbxassetid://10734905958",
	["lucide-music-2"] = "rbxassetid://10734900215",
	["lucide-music-3"] = "rbxassetid://10734905665",
	["lucide-music-4"] = "rbxassetid://10734905823",
	["lucide-navigation"] = "rbxassetid://10734906744",
	["lucide-navigation-2"] = "rbxassetid://10734906332",
	["lucide-navigation-2-off"] = "rbxassetid://10734906144",
	["lucide-navigation-off"] = "rbxassetid://10734906580",
	["lucide-network"] = "rbxassetid://10734906975",
	["lucide-newspaper"] = "rbxassetid://10734907168",
	["lucide-octagon"] = "rbxassetid://10734907361",
	["lucide-option"] = "rbxassetid://10734907649",
	["lucide-outdent"] = "rbxassetid://10734907933",
	["lucide-package"] = "rbxassetid://10734909540",
	["lucide-package-2"] = "rbxassetid://10734908151",
	["lucide-package-check"] = "rbxassetid://10734908384",
	["lucide-package-minus"] = "rbxassetid://10734908626",
	["lucide-package-open"] = "rbxassetid://10734908793",
	["lucide-package-plus"] = "rbxassetid://10734909016",
	["lucide-package-search"] = "rbxassetid://10734909196",
	["lucide-package-x"] = "rbxassetid://10734909375",
	["lucide-paint-bucket"] = "rbxassetid://10734909847",
	["lucide-paintbrush"] = "rbxassetid://10734910187",
	["lucide-paintbrush-2"] = "rbxassetid://10734910030",
	["lucide-palette"] = "rbxassetid://10734910430",
	["lucide-palmtree"] = "rbxassetid://10734910680",
	["lucide-paperclip"] = "rbxassetid://10734910927",
	["lucide-party-popper"] = "rbxassetid://10734918735",
	["lucide-pause"] = "rbxassetid://10734919336",
	["lucide-pause-circle"] = "rbxassetid://10735024209",
	["lucide-pause-octagon"] = "rbxassetid://10734919143",
	["lucide-pen-tool"] = "rbxassetid://10734919503",
	["lucide-pencil"] = "rbxassetid://10734919691",
	["lucide-percent"] = "rbxassetid://10734919919",
	["lucide-person-standing"] = "rbxassetid://10734920149",
	["lucide-phone"] = "rbxassetid://10734921524",
	["lucide-phone-call"] = "rbxassetid://10734920305",
	["lucide-phone-forwarded"] = "rbxassetid://10734920508",
	["lucide-phone-incoming"] = "rbxassetid://10734920694",
	["lucide-phone-missed"] = "rbxassetid://10734920845",
	["lucide-phone-off"] = "rbxassetid://10734921077",
	["lucide-phone-outgoing"] = "rbxassetid://10734921288",
	["lucide-pie-chart"] = "rbxassetid://10734921727",
	["lucide-piggy-bank"] = "rbxassetid://10734921935",
	["lucide-pin"] = "rbxassetid://10734922324",
	["lucide-pin-off"] = "rbxassetid://10734922180",
	["lucide-pipette"] = "rbxassetid://10734922497",
	["lucide-pizza"] = "rbxassetid://10734922774",
	["lucide-plane"] = "rbxassetid://10734922971",
	["lucide-play"] = "rbxassetid://10734923549",
	["lucide-play-circle"] = "rbxassetid://10734923214",
	["lucide-plus"] = "rbxassetid://10734924532",
	["lucide-plus-circle"] = "rbxassetid://10734923868",
	["lucide-plus-square"] = "rbxassetid://10734924219",
	["lucide-podcast"] = "rbxassetid://10734929553",
	["lucide-pointer"] = "rbxassetid://10734929723",
	["lucide-pound-sterling"] = "rbxassetid://10734929981",
	["lucide-power"] = "rbxassetid://10734930466",
	["lucide-power-off"] = "rbxassetid://10734930257",
	["lucide-printer"] = "rbxassetid://10734930632",
	["lucide-puzzle"] = "rbxassetid://10734930886",
	["lucide-quote"] = "rbxassetid://10734931234",
	["lucide-radio"] = "rbxassetid://10734931596",
	["lucide-radio-receiver"] = "rbxassetid://10734931402",
	["lucide-rectangle-horizontal"] = "rbxassetid://10734931777",
	["lucide-rectangle-vertical"] = "rbxassetid://10734932081",
	["lucide-recycle"] = "rbxassetid://10734932295",
	["lucide-redo"] = "rbxassetid://10734932822",
	["lucide-redo-2"] = "rbxassetid://10734932586",
	["lucide-refresh-ccw"] = "rbxassetid://10734933056",
	["lucide-refresh-cw"] = "rbxassetid://10734933222",
	["lucide-refrigerator"] = "rbxassetid://10734933465",
	["lucide-regex"] = "rbxassetid://10734933655",
	["lucide-repeat"] = "rbxassetid://10734933966",
	["lucide-repeat-1"] = "rbxassetid://10734933826",
	["lucide-reply"] = "rbxassetid://10734934252",
	["lucide-reply-all"] = "rbxassetid://10734934132",
	["lucide-rewind"] = "rbxassetid://10734934347",
	["lucide-rocket"] = "rbxassetid://10734934585",
	["lucide-rocking-chair"] = "rbxassetid://10734939942",
	["lucide-rotate-3d"] = "rbxassetid://10734940107",
	["lucide-rotate-ccw"] = "rbxassetid://10734940376",
	["lucide-rotate-cw"] = "rbxassetid://10734940654",
	["lucide-rss"] = "rbxassetid://10734940825",
	["lucide-ruler"] = "rbxassetid://10734941018",
	["lucide-russian-ruble"] = "rbxassetid://10734941199",
	["lucide-sailboat"] = "rbxassetid://10734941354",
	["lucide-save"] = "rbxassetid://10734941499",
	["lucide-scale"] = "rbxassetid://10734941912",
	["lucide-scale-3d"] = "rbxassetid://10734941739",
	["lucide-scaling"] = "rbxassetid://10734942072",
	["lucide-scan"] = "rbxassetid://10734942565",
	["lucide-scan-face"] = "rbxassetid://10734942198",
	["lucide-scan-line"] = "rbxassetid://10734942351",
	["lucide-scissors"] = "rbxassetid://10734942778",
	["lucide-screen-share"] = "rbxassetid://10734943193",
	["lucide-screen-share-off"] = "rbxassetid://10734942967",
	["lucide-scroll"] = "rbxassetid://10734943448",
	["lucide-search"] = "rbxassetid://10734943674",
	["lucide-send"] = "rbxassetid://10734943902",
	["lucide-separator-horizontal"] = "rbxassetid://10734944115",
	["lucide-separator-vertical"] = "rbxassetid://10734944326",
	["lucide-server"] = "rbxassetid://10734949856",
	["lucide-server-cog"] = "rbxassetid://10734944444",
	["lucide-server-crash"] = "rbxassetid://10734944554",
	["lucide-server-off"] = "rbxassetid://10734944668",
	["lucide-settings"] = "rbxassetid://10734950309",
	["lucide-settings-2"] = "rbxassetid://10734950020",
	["lucide-share"] = "rbxassetid://10734950813",
	["lucide-share-2"] = "rbxassetid://10734950553",
	["lucide-sheet"] = "rbxassetid://10734951038",
	["lucide-shield"] = "rbxassetid://10734951847",
	["lucide-shield-alert"] = "rbxassetid://10734951173",
	["lucide-shield-check"] = "rbxassetid://10734951367",
	["lucide-shield-close"] = "rbxassetid://10734951535",
	["lucide-shield-off"] = "rbxassetid://10734951684",
	["lucide-shirt"] = "rbxassetid://10734952036",
	["lucide-shopping-bag"] = "rbxassetid://10734952273",
	["lucide-shopping-cart"] = "rbxassetid://10734952479",
	["lucide-shovel"] = "rbxassetid://10734952773",
	["lucide-shower-head"] = "rbxassetid://10734952942",
	["lucide-shrink"] = "rbxassetid://10734953073",
	["lucide-shrub"] = "rbxassetid://10734953241",
	["lucide-shuffle"] = "rbxassetid://10734953451",
	["lucide-sidebar"] = "rbxassetid://10734954301",
	["lucide-sidebar-close"] = "rbxassetid://10734953715",
	["lucide-sidebar-open"] = "rbxassetid://10734954000",
	["lucide-sigma"] = "rbxassetid://10734954538",
	["lucide-signal"] = "rbxassetid://10734961133",
	["lucide-signal-high"] = "rbxassetid://10734954807",
	["lucide-signal-low"] = "rbxassetid://10734955080",
	["lucide-signal-medium"] = "rbxassetid://10734955336",
	["lucide-signal-zero"] = "rbxassetid://10734960878",
	["lucide-siren"] = "rbxassetid://10734961284",
	["lucide-skip-back"] = "rbxassetid://10734961526",
	["lucide-skip-forward"] = "rbxassetid://10734961809",
	["lucide-skull"] = "rbxassetid://10734962068",
	["lucide-slack"] = "rbxassetid://10734962339",
	["lucide-slash"] = "rbxassetid://10734962600",
	["lucide-slice"] = "rbxassetid://10734963024",
	["lucide-sliders"] = "rbxassetid://10734963400",
	["lucide-sliders-horizontal"] = "rbxassetid://10734963191",
	["lucide-smartphone"] = "rbxassetid://10734963940",
	["lucide-smartphone-charging"] = "rbxassetid://10734963671",
	["lucide-smile"] = "rbxassetid://10734964441",
	["lucide-smile-plus"] = "rbxassetid://10734964188",
	["lucide-snowflake"] = "rbxassetid://10734964600",
	["lucide-sofa"] = "rbxassetid://10734964852",
	["lucide-sort-asc"] = "rbxassetid://10734965115",
	["lucide-sort-desc"] = "rbxassetid://10734965287",
	["lucide-speaker"] = "rbxassetid://10734965419",
	["lucide-sprout"] = "rbxassetid://10734965572",
	["lucide-square"] = "rbxassetid://10734965702",
	["lucide-star"] = "rbxassetid://10734966248",
	["lucide-star-half"] = "rbxassetid://10734965897",
	["lucide-star-off"] = "rbxassetid://10734966097",
	["lucide-stethoscope"] = "rbxassetid://10734966384",
	["lucide-sticker"] = "rbxassetid://10734972234",
	["lucide-sticky-note"] = "rbxassetid://10734972463",
	["lucide-stop-circle"] = "rbxassetid://10734972621",
	["lucide-stretch-horizontal"] = "rbxassetid://10734972862",
	["lucide-stretch-vertical"] = "rbxassetid://10734973130",
	["lucide-strikethrough"] = "rbxassetid://10734973290",
	["lucide-subscript"] = "rbxassetid://10734973457",
	["lucide-sun"] = "rbxassetid://10734974297",
	["lucide-sun-dim"] = "rbxassetid://10734973645",
	["lucide-sun-medium"] = "rbxassetid://10734973778",
	["lucide-sun-moon"] = "rbxassetid://10734973999",
	["lucide-sun-snow"] = "rbxassetid://10734974130",
	["lucide-sunrise"] = "rbxassetid://10734974522",
	["lucide-sunset"] = "rbxassetid://10734974689",
	["lucide-superscript"] = "rbxassetid://10734974850",
	["lucide-swiss-franc"] = "rbxassetid://10734975024",
	["lucide-switch-camera"] = "rbxassetid://10734975214",
	["lucide-sword"] = "rbxassetid://10734975486",
	["lucide-swords"] = "rbxassetid://10734975692",
	["lucide-syringe"] = "rbxassetid://10734975932",
	["lucide-table"] = "rbxassetid://10734976230",
	["lucide-table-2"] = "rbxassetid://10734976097",
	["lucide-tablet"] = "rbxassetid://10734976394",
	["lucide-tag"] = "rbxassetid://10734976528",
	["lucide-tags"] = "rbxassetid://10734976739",
	["lucide-target"] = "rbxassetid://10734977012",
	["lucide-tent"] = "rbxassetid://10734981750",
	["lucide-terminal"] = "rbxassetid://10734982144",
	["lucide-terminal-square"] = "rbxassetid://10734981995",
	["lucide-text-cursor"] = "rbxassetid://10734982395",
	["lucide-text-cursor-input"] = "rbxassetid://10734982297",
	["lucide-thermometer"] = "rbxassetid://10734983134",
	["lucide-thermometer-snowflake"] = "rbxassetid://10734982571",
	["lucide-thermometer-sun"] = "rbxassetid://10734982771",
	["lucide-thumbs-down"] = "rbxassetid://10734983359",
	["lucide-thumbs-up"] = "rbxassetid://10734983629",
	["lucide-ticket"] = "rbxassetid://10734983868",
	["lucide-timer"] = "rbxassetid://10734984606",
	["lucide-timer-off"] = "rbxassetid://10734984138",
	["lucide-timer-reset"] = "rbxassetid://10734984355",
	["lucide-toggle-left"] = "rbxassetid://10734984834",
	["lucide-toggle-right"] = "rbxassetid://10734985040",
	["lucide-tornado"] = "rbxassetid://10734985247",
	["lucide-toy-brick"] = "rbxassetid://10747361919",
	["lucide-train"] = "rbxassetid://10747362105",
	["lucide-trash"] = "rbxassetid://10747362393",
	["lucide-trash-2"] = "rbxassetid://10747362241",
	["lucide-tree-deciduous"] = "rbxassetid://10747362534",
	["lucide-tree-pine"] = "rbxassetid://10747362748",
	["lucide-trees"] = "rbxassetid://10747363016",
	["lucide-trending-down"] = "rbxassetid://10747363205",
	["lucide-trending-up"] = "rbxassetid://10747363465",
	["lucide-triangle"] = "rbxassetid://10747363621",
	["lucide-trophy"] = "rbxassetid://10747363809",
	["lucide-truck"] = "rbxassetid://10747364031",
	["lucide-tv"] = "rbxassetid://10747364593",
	["lucide-tv-2"] = "rbxassetid://10747364302",
	["lucide-type"] = "rbxassetid://10747364761",
	["lucide-umbrella"] = "rbxassetid://10747364971",
	["lucide-underline"] = "rbxassetid://10747365191",
	["lucide-undo"] = "rbxassetid://10747365484",
	["lucide-undo-2"] = "rbxassetid://10747365359",
	["lucide-unlink"] = "rbxassetid://10747365771",
	["lucide-unlink-2"] = "rbxassetid://10747397871",
	["lucide-unlock"] = "rbxassetid://10747366027",
	["lucide-upload"] = "rbxassetid://10747366434",
	["lucide-upload-cloud"] = "rbxassetid://10747366266",
	["lucide-usb"] = "rbxassetid://10747366606",
	["lucide-user"] = "rbxassetid://10747373176",
	["lucide-user-check"] = "rbxassetid://10747371901",
	["lucide-user-cog"] = "rbxassetid://10747372167",
	["lucide-user-minus"] = "rbxassetid://10747372346",
	["lucide-user-plus"] = "rbxassetid://10747372702",
	["lucide-user-x"] = "rbxassetid://10747372992",
	["lucide-users"] = "rbxassetid://10747373426",
	["lucide-utensils"] = "rbxassetid://10747373821",
	["lucide-utensils-crossed"] = "rbxassetid://10747373629",
	["lucide-venetian-mask"] = "rbxassetid://10747374003",
	["lucide-verified"] = "rbxassetid://10747374131",
	["lucide-vibrate"] = "rbxassetid://10747374489",
	["lucide-vibrate-off"] = "rbxassetid://10747374269",
	["lucide-video"] = "rbxassetid://10747374938",
	["lucide-video-off"] = "rbxassetid://10747374721",
	["lucide-view"] = "rbxassetid://10747375132",
	["lucide-voicemail"] = "rbxassetid://10747375281",
	["lucide-volume"] = "rbxassetid://10747376008",
	["lucide-volume-1"] = "rbxassetid://10747375450",
	["lucide-volume-2"] = "rbxassetid://10747375679",
	["lucide-volume-x"] = "rbxassetid://10747375880",
	["lucide-wallet"] = "rbxassetid://10747376205",
	["lucide-wand"] = "rbxassetid://10747376565",
	["lucide-wand-2"] = "rbxassetid://10747376349",
	["lucide-watch"] = "rbxassetid://10747376722",
	["lucide-waves"] = "rbxassetid://10747376931",
	["lucide-webcam"] = "rbxassetid://10747381992",
	["lucide-wifi"] = "rbxassetid://10747382504",
	["lucide-wifi-off"] = "rbxassetid://10747382268",
	["lucide-wind"] = "rbxassetid://10747382750",
	["lucide-wrap-text"] = "rbxassetid://10747383065",
	["lucide-wrench"] = "rbxassetid://10747383470",
	["lucide-x"] = "rbxassetid://10747384394",
	["lucide-x-circle"] = "rbxassetid://10747383819",
	["lucide-x-octagon"] = "rbxassetid://10747384037",
	["lucide-x-square"] = "rbxassetid://10747384217",
	["lucide-zoom-in"] = "rbxassetid://10747384552",
	["lucide-zoom-out"] = "rbxassetid://10747384679",
};

Compkiller.FontAwesome = {
	a = "rbxassetid://74244459944328",
	['accessible-icon'] = "rbxassetid://135242143909610",
	accusoft = "rbxassetid://94057545767519",
	['address-book'] = "rbxassetid://129578640498728",
	['address-card'] = 'rbxassetid://102106715141928',
	['align-center'] = "rbxassetid://84408132800466",
	['align-justify'] = "rbxassetid://125569339749500",
	['align-left'] = "rbxassetid://110008004178539",
	['align-right'] = "rbxassetid://79774893981710",
	alipay = "rbxassetid://134274199490629",
	anchor = "rbxassetid://94979524088900",
	['anchor-circle-check'] = "rbxassetid://91871463373335",
	['anchor-circle-exclamation'] = "rbxassetid://72303311082053",
	['anchor-circle-xmark'] = "rbxassetid://106917001300524",
	['anchor-lock'] = "rbxassetid://109198662645391",
	android = "rbxassetid://93605821179752",
	['angle-down'] = "rbxassetid://122395101934469",
	['angle-left'] = "rbxassetid://132632410309959",
	['angle-right'] = "rbxassetid://105971664068240",
	['angles-down'] = "rbxassetid://96703500127872",
	['angles-left'] = "rbxassetid://70595546989447",
	['angles-right'] = "rbxassetid://131176182882747",
	['angles-up'] = "rbxassetid://96847020381396",
	['angle-up'] = "rbxassetid://136517226470297",
	['arrow-down'] = "rbxassetid://100174052036797",
	['arrow-left'] = "rbxassetid://133922718486450",
	['arrow-pointer'] = "rbxassetid://128639550333559",
	['arrow-right'] = 'rbxassetid://105166519175969',
	['arrow-right-arrow-left'] = "rbxassetid://87405428139040",
	['arrow-right-from-bracket'] = "rbxassetid://111722018253482",
	['arrow-right-to-bracket'] = "rbxassetid://79400903745367",
	['arrow-rotate-left'] = "rbxassetid://127876635051023",
	['arrow-rotate-right'] = "rbxassetid://82773599534347",
	['arrows-left-right'] = "rbxassetid://85625938291926",
	['arrows-rotate'] = "rbxassetid://109882153776270",
	['arrows-up-down'] = "rbxassetid://88240470530518",
	['arrows-up-down-left-right'] = "rbxassetid://136830364721572",
	['arrow-trend-down'] = "rbxassetid://138593805214121",
	['arrow-trend-up'] = "rbxassetid://121301107868410",
	['arrow-up'] = "rbxassetid://116473498857626",
	['arrow-up-from-bracket'] = "rbxassetid://77716847027695",
	['arrow-up-right-from-square'] = "rbxassetid://101883941536459",
	at = "rbxassetid://116468402170315",
	atom = "rbxassetid://136905279132440",
	['audio-description'] = 'rbxassetid://137490376195308',
	award = "rbxassetid://134322732056464",
	backward = "rbxassetid://115437448962693",
	['backward-fast'] = "rbxassetid://133478473989228",
	['backward-step'] = "rbxassetid://118301206125870",
	ban = "rbxassetid://89004310664420",
	bandage = "rbxassetid://109104902535966",
	bars = "rbxassetid://127661324755454",
	['bars-progress'] = "rbxassetid://77774174241071",
	['bars-staggered'] = "rbxassetid://97337529919486",
	baseball = "rbxassetid://87677782809968",
	basketball = "rbxassetid://71403045563776",
	['basket-shopping'] = "rbxassetid://129578273645224",
	['battery-empty'] = "rbxassetid://99777750808099",
	['battery-full'] = "rbxassetid://93999278270214",
	['battery-half'] = "rbxassetid://87762099115036",
	['battery-quarter'] = "rbxassetid://96680551535938",
	['battery-three-quarters'] = "rbxassetid://130840615974067",
	bell = "rbxassetid://109971903438934",
	['bell-slash'] = "rbxassetid://101758939103378",
	bilibili = "rbxassetid://85834752961243",
	biohazard = "rbxassetid://102610067899783",
	bitcoin = "rbxassetid://131632152157382",
	['bitcoin-sign'] = "rbxassetid://127809070259506",
	['bluetooth-b'] = "rbxassetid://96522278309021",
	bluetooth = "rbxassetid://113081372628241",
	bolt = "rbxassetid://89858717966393",
	bomb = "rbxassetid://113184250292244",
	book = "rbxassetid://134006112957521",
	['book-open'] = "rbxassetid://109774137257967",
	bug = "rbxassetid://105314179657552",
	['bug-slash'] = "rbxassetid://133973969610093",
	broom = "rbxassetid://95267009545395",
	bullhorn = "rbxassetid://87251830910561",
	['bullseye'] = "rbxassetid://83080500555400",
	bus = "rbxassetid://126579638968493",
	calculator = "rbxassetid://119527046782470",
	camera = "rbxassetid://133029797251962",
	['cc-amazon-pay'] = "rbxassetid://108859760370504",
	['cc-amex'] = "rbxassetid://138233598058785",
	['cc-apple-pay'] = "rbxassetid://133747941882534",
	['cc-diners-club'] = "rbxassetid://99626539664553",
	['cc-mastercard'] = "rbxassetid://118541621561504",
	['cc-visa'] = "rbxassetid://120055576031063",
	['cc-paypal'] = "rbxassetid://87250418163030",
	check = "rbxassetid://129443092324752",
	['chevron-down'] = "rbxassetid://109535175596957",
	['chevron-left'] = "rbxassetid://129113930144228",
	['chevron-right'] = "rbxassetid://105723602996553",
	['chevron-up'] = "rbxassetid://117264500851637",
	chromecast = "rbxassetid://71543589030583",
	circle = "rbxassetid://131274957777266",
	['circle-check'] = "rbxassetid://98678528147000",
	['circle-info'] = "rbxassetid://97519285421665",
	clipboard = 'rbxassetid://111512950362265',
	['clipboard-check'] = "rbxassetid://118535733506457",
	clock = "rbxassetid://98767608471295",
	code = "rbxassetid://91882036126433",
	['computer-mouse'] = "rbxassetid://114752565381440",
	cookie = "rbxassetid://101854685117513",
	copy = "rbxassetid://76996819137437",
	copyright = "rbxassetid://131736117717053",
	['credit-card'] = "rbxassetid://85213342061383",
	['crosshairs'] = "rbxassetid://133441774847498",
	database = "rbxassetid://109882554524389",
	discord = "rbxassetid://75871011309830",
	display = "rbxassetid://101851152220134",
	download = "rbxassetid://122321311031549",
	['earth-africa'] = "rbxassetid://107029199584204",
	['earth-americas'] = "rbxassetid://105574352653407",
	['earth-asia'] = "rbxassetid://138155660327900",
	['earth-europe'] = "rbxassetid://134638370907021",
	['earth-oceania'] = "rbxassetid://121780690380624",
	envelope = "rbxassetid://136184483524922",
	['envelope-open'] = "rbxassetid://132492127839357",
	envira = "rbxassetid://75781570526788",
	equals = "rbxassetid://134271902308970",
	eraser = "rbxassetid://128970640154301",
	ethereum = "rbxassetid://103421769879532",
	exclamation = "rbxassetid://125718656366676",
	eye = "rbxassetid://95235861336970",
	feather = "rbxassetid://135995843954302",
	fingerprint = "rbxassetid://125379360015007",
	fire = "rbxassetid://122498238725085",
	['floppy-disk'] = "rbxassetid://101374426361499",
	folder = "rbxassetid://131374292202389",
	['folder-open'] = "rbxassetid://78238714442180",
	forward = "rbxassetid://107937467448020",
	['forward-fast'] = "rbxassetid://83735840669276",
	['forward-step'] = "rbxassetid://104040171143566",
	gear = "rbxassetid://137945854328407",
	gift = "rbxassetid://129718366414314",
	git = "rbxassetid://117711060446092",
	github = "rbxassetid://123783733365919",
	globe = "rbxassetid://102861769355196",
	['hand-holding-hand'] = "rbxassetid://120797412134954",
	headphones = "rbxassetid://86076153665072",
	headset = "rbxassetid://108070801288944",
	['headphones-simple'] = "rbxassetid://97516570978183",
	house = "rbxassetid://86540166012974",
	['house-chimney'] = "rbxassetid://90066192203346",
	image = "rbxassetid://107205506080751",
	infinity = "rbxassetid://129024756905166",
	info = "rbxassetid://113157514619684",
	keyboard = "rbxassetid://97417417526948",
	list = "rbxassetid://87155993544457",
	['location-arrow'] = "rbxassetid://72621673664457",
	['location-crosshairs'] = "rbxassetid://93887450723164",
	lock = 'rbxassetid://80031239225283',
	palette = "rbxassetid://81372281623830",
	paste = "rbxassetid://88846256867074",
	paw = "rbxassetid://80005916079930",
	pen = "rbxassetid://97404859124912",
	pencil = "rbxassetid://76590960968733",
	['pen-nib'] = "rbxassetid://91232219924341",
	['pen-ruler'] = "rbxassetid://138407458813207",
	phone = "rbxassetid://72814141651992",
	plane = "rbxassetid://136248807279679",
	plus = "rbxassetid://133137619535544",
	['right-left'] = "rbxassetid://91273051324368",
	['right-to-bracket'] = "rbxassetid://137132451900886",
	rotate = "rbxassetid://95883878890200",
	['rotate-right'] = "rbxassetid://93357988077552",
	['rotate-left'] = "rbxassetid://96753646113822",
	shield = "rbxassetid://73441026473893",
	['shield-halved'] = "rbxassetid://114554606211174",
	user = "rbxassetid://98376828270066",
	unlock = "rbxassetid://99060354229117",
	trash = "rbxassetid://82859108629080",
	['trash-can'] = "rbxassetid://81463703129214",
	skull = "rbxassetid://99276754296574",
	robot = "rbxassetid://134497060038109",
	tag = "rbxassetid://129024358125754",
	thumbtack = "rbxassetid://119847869089109",
	['thumbs-up'] = "rbxassetid://74340984021785",
	['thumbs-down'] = "rbxassetid://86090492737223",
	['user-gear'] = "rbxassetid://137604201056497",
	video = "rbxassetid://112274059143251",
	virus = "rbxassetid://91843339206686",
	volleyball = "rbxassetid://73870192536894",
	['magnifying-glass'] = "rbxassetid://74387839235930",
};

function Compkiller:_GetIcon(name : string , font_aws) : string
	if font_aws then
		return Compkiller.FontAwesome[name] or name;
	end;

	return Compkiller.Lucide['lucide-'..tostring(name)] or Compkiller.Lucide[name] or Compkiller.Lucide[tostring(name)] or Compkiller.FontAwesome[name] or name;
end;

function Compkiller:_RandomString() : string
	return "CK="..string.char(math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102),math.random(64,102));
end;

function Compkiller:_IsMouseOverFrame(Frame : Frame) : boolean
	if not Frame then
		return;
	end;

	local AbsPos: Vector2, AbsSize: Vector2 = Frame.AbsolutePosition, Frame.AbsoluteSize;

	if Mouse.X >= AbsPos.X and Mouse.X <= AbsPos.X + AbsSize.X and Mouse.Y >= AbsPos.Y and Mouse.Y <= AbsPos.Y + AbsSize.Y then
		return true;
	end;
end;

function Compkiller:_Rounding(num: number, numDecimalPlaces: number) : number
	local mult: number = 10 ^ (numDecimalPlaces or 0);
	return math.floor(num * mult + 0.5) / mult;
end;

function Compkiller:_Animation(Self: Instance , Info: TweenInfo , Property :{[K] : V})
	local Tween = TweenService:Create(Self , Info or TweenInfo.new(0.25) , Property);

	Tween:Play();

	return Tween;
end;

function Compkiller:_Input(Frame : Frame , Callback : () -> ()) : TextButton
	local Button = Instance.new('TextButton',Frame);

	Button.ZIndex = Frame.ZIndex + 10;
	Button.Size = UDim2.fromScale(1,1);
	Button.BackgroundTransparency = 1;
	Button.TextTransparency = 1;

	if Callback then
		Button.MouseButton1Click:Connect(Callback);
	end;

	return Button;
end;

function Compkiller:GetCalculatePosition(planePos: number, planeNormal: number, rayOrigin: number, rayDirection: number) : number
	local n = planeNormal;
	local d = rayDirection;
	local v = rayOrigin - planePos;

	local num = (n.x * v.x) + (n.y * v.y) + (n.z * v.z);
	local den = (n.x * d.x) + (n.y * d.y) + (n.z * d.z);
	local a = -num / den;

	return rayOrigin + (a * rayDirection);
end;

function Compkiller:_Blur(element : Frame , WindowRemote) : RBXScriptSignal
	local Part = Instance.new('Part', workspace.CurrentCamera);
	local DepthOfField = Instance.new('DepthOfFieldEffect',game:GetService('Lighting'));
	local BlockMesh = Instance.new("BlockMesh");
	Part.CanTouch = false

	BlockMesh.Parent = Part;

	Part.Material = Enum.Material.SmoothPlastic;
	Part.Transparency = 1;
	Part.Reflectance = 0;
	Part.CastShadow = false;
	Part.Anchored = true;
	Part.CanCollide = false;
	Part.CanQuery = false;
	Part.Massless = true
	Part.Size = Vector3.new(1, 1, 1) * 0.01;
	Part.Color = Color3.fromRGB(0,0,0);

	DepthOfField.Enabled = true;
	DepthOfField.FarIntensity = 0;
	DepthOfField.FocusDistance = 0;
	DepthOfField.InFocusRadius = 1000;
	DepthOfField.NearIntensity = 1;
	DepthOfField.Name = Compkiller:_RandomString();
	DepthOfField:SetAttribute(INSTANCE_ATTRIBUTE, true);

	Part.Name = Compkiller:_RandomString();
	Part:SetAttribute(INSTANCE_ATTRIBUTE, true);

	local active
	local function UpdateFunction()
		local open = WindowRemote:GetValue()
		if active ~= open then
			active = open
			Compkiller:_Animation(DepthOfField,TweenInfo.new(0.1),{NearIntensity = open and 1 or 0})
			Compkiller:_Animation(Part,TweenInfo.new(0.1),{Transparency = open and 0.99 or 1})
		end
		local CurrentCamera = workspace.CurrentCamera
		if open and CurrentCamera then
			if Part.Parent ~= CurrentCamera then Part.Parent = CurrentCamera end
			local corner0 = element.AbsolutePosition;
			local corner1 = corner0 + element.AbsoluteSize;

			local ray0 = CurrentCamera.ScreenPointToRay(CurrentCamera,corner0.X, corner0.Y, 1);
			local ray1 = CurrentCamera.ScreenPointToRay(CurrentCamera,corner1.X, corner1.Y, 1);

			local planeOrigin = CurrentCamera.CFrame.Position + CurrentCamera.CFrame.LookVector * (0.05 - CurrentCamera.NearPlaneZ);

			local planeNormal = CurrentCamera.CFrame.LookVector;

			local pos0 = Compkiller:GetCalculatePosition(planeOrigin, planeNormal, ray0.Origin, ray0.Direction);
			local pos1 = Compkiller:GetCalculatePosition(planeOrigin, planeNormal, ray1.Origin, ray1.Direction);

			pos0 = CurrentCamera.CFrame:PointToObjectSpace(pos0);
			pos1 = CurrentCamera.CFrame:PointToObjectSpace(pos1);

			local size   = pos1 - pos0;
			local center = (pos0 + pos1) / 2;

			BlockMesh.Offset = center
			BlockMesh.Scale  = size / 0.0101;
			Part.CFrame = CurrentCamera.CFrame;
		end;
	end;

	local rbxsignal = RunService.RenderStepped:Connect(UpdateFunction)
	element.Destroying:Connect(function()
		rbxsignal:Disconnect()
		Part:Destroy();
		DepthOfField:Destroy();
	end);

	return rbxsignal;
end;

local blocked = setmetatable({}, {__mode="k"})
Compkiller._blockedConnection = UserInputService.InputEnded:Connect(function(input) blocked[input] = nil end)
function Compkiller:_AddDragBlacklist(frame)
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			blocked[input] = true
		end
	end)
end

local function trackPointer(frame, begin, move, finish)
	local active, changed, ended, focus
	local function stop()
		if not active then return end
		active = nil
		changed:Disconnect()
		ended:Disconnect()
		focus:Disconnect()
		if finish then finish() end
	end
	frame.Destroying:Connect(stop)
	frame.InputBegan:Connect(function(input)
		local mouse = input.UserInputType == Enum.UserInputType.MouseButton1
		if active or (not mouse and input.UserInputType ~= Enum.UserInputType.Touch) then return end
		active = input
		changed = UserInputService.InputChanged:Connect(function(other)
			if (mouse and other.UserInputType == Enum.UserInputType.MouseMovement) or (not mouse and other == input) then
				move(other,input)
			end
		end)
		ended = UserInputService.InputEnded:Connect(function(other)
			if other == input or (mouse and other.UserInputType == Enum.UserInputType.MouseButton1) then stop() end
		end)
		focus = UserInputService.WindowFocusReleased:Connect(stop)
		begin(input)
	end)
end

function Compkiller:_GetWindowFromElement(Element)
	for i,v : ScreenGui in next , Compkiller.Windows do
		if v and Element:IsDescendantOf(v) then
			return v;
		end;
	end;
end;

function Compkiller:_RegisterOverlay(Window , Closer)
	Compkiller.Overlays = Compkiller.Overlays or {}
	Compkiller.Overlays[Window] = Compkiller.Overlays[Window] or {}
	table.insert(Compkiller.Overlays[Window], Closer)
end;

function Compkiller:_CloseOverlays(Window)
	if Compkiller.Overlays and Compkiller.Overlays[Window] then
		for i, fn in next , Compkiller.Overlays[Window] do
			local ok = pcall(fn)
		end;
	end;
end;

function Compkiller.__SIGNAL(default)
	local Bindable = Instance.new('BindableEvent');

	Bindable.Name = string.sub(tostring({}),7);

	Bindable:SetAttribute('Value',default);

	local Binds = {
		__signals = {}
	};

	function Binds:Connect(event)
		event(Bindable:GetAttribute("Value"));

		local signal = Bindable.Event:Connect(event);

		return signal;
	end;

	function Binds:Fire(value)
		local IsSame = Bindable:GetAttribute("Value") == value;

		Bindable:SetAttribute('Value',value);

		if not IsSame then
			if self.Route then self.Route(value) end
			Bindable:Fire(value);
		end;
	end;

	function Binds:GetValue()
		return Bindable:GetAttribute("Value");
	end;

	return Binds;
end;

function Compkiller:_Hover(Frame: Frame , OnHover: () -> any?, Release: () -> any?)
	Frame.MouseEnter:Connect(OnHover);

	Frame.MouseLeave:Connect(Release);
end;

function Compkiller.__CONFIG(config , default)
	config = config or {};

	for i,v in next , default do
		if config[i] == nil then
			config[i] = v;
		end;
	end;

	return config;
end;

function Compkiller:Drag(InputFrame: Frame, MoveFrame: Frame, Speed: number)
	local origin, start, target, render
	local function settle()
		if render then render:Disconnect() render = nil end
	end
	local function cancelDrag()
		settle()
		origin, start, target = nil, nil, nil
		self.IaDrag, self.IS_DRAG_MOVE = false, false
	end
	MoveFrame.Destroying:Connect(cancelDrag)
	trackPointer(InputFrame, function(input)
		settle()
		origin, start = input.Position, MoveFrame.Position
	end, function(input, press)
		if not origin or blocked[press] then return end
		if not self.IaDrag then self.LastDrag = tick() end
		self.IaDrag, self.IS_DRAG_MOVE = true, true
		local d = input.Position - origin
		target = start + UDim2.fromOffset(d.X,d.Y)
		if not Speed or Speed <= 0 then MoveFrame.Position = target return end
		if render then return end
		render = RunService.RenderStepped:Connect(function(dt)
			local pos = MoveFrame.Position
			local diff = target - pos
			if math.abs(diff.X.Offset) + math.abs(diff.Y.Offset) <= 1 then
				MoveFrame.Position = target
				settle()
			else
				MoveFrame.Position = pos:Lerp(target,1-math.exp(-4*dt/Speed))
			end
		end)
	end, function()
		self.IaDrag, self.IS_DRAG_MOVE = false, false
	end)
	return cancelDrag
end

function Compkiller:_IsMobile()
	return UserInputService.TouchEnabled;
end;

function Compkiller:_AddLinkValue(Name , Default , GlobalBlock , LinkValues , rep , Signal)
	if Name == "Toggle" then
		local Toggle = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local UIStroke = Instance.new("UIStroke")
		local ToggleValue = Instance.new("Frame")
		local UICorner_2 = Instance.new("UICorner")

		Toggle.Name = Compkiller:_RandomString()
		Toggle.Parent = LinkValues
		Toggle.BackgroundColor3 = Compkiller.Colors.DropColor
		Toggle.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Toggle.BorderSizePixel = 0
		Toggle.Size = UDim2.new(0, 35, 0, 21)
		Toggle.ZIndex = GlobalBlock.ZIndex + 1
		Toggle.LayoutOrder = -#LinkValues:GetChildren();

		table.insert(Compkiller.Elements.DropColor , {
			Element = Toggle,
			Property = "BackgroundColor3"
		})

		UICorner.CornerRadius = UDim.new(1, 0)
		UICorner.Parent = Toggle

		UIStroke.Color = Compkiller.Colors.HighStrokeColor
		UIStroke.Transparency = 1
		UIStroke.Parent = Toggle

		table.insert(Compkiller.Elements.HighStrokeColor,{
			Element = UIStroke,
			Property = "Color"
		})

		ToggleValue.Name = Compkiller:_RandomString()
		ToggleValue.Parent = Toggle
		ToggleValue.AnchorPoint = Vector2.new(0.5, 0.5)
		ToggleValue.BackgroundColor3 = Color3.fromRGB(238,237,240)
		ToggleValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ToggleValue.BorderSizePixel = 0
		ToggleValue.Position = UDim2.new(0.3, 0, 0.5, 0)
		ToggleValue.Size = UDim2.new(0.62, 0, 0.62, 0)
		ToggleValue.SizeConstraint = Enum.SizeConstraint.RelativeYY
		ToggleValue.ZIndex = GlobalBlock.ZIndex + 2

		UICorner_2.CornerRadius = UDim.new(1, 0)
		UICorner_2.Parent = ToggleValue;

		local glow = {}
		for _, layer in ipairs({{1.25, 0.9}, {1.5, 0.94}, {1.75, 0.97}}) do
			local halo = Instance.new("Frame")
			halo.Name = Compkiller:_RandomString()
			halo.AnchorPoint = Vector2.new(0.5, 0.5)
			halo.Position = UDim2.fromScale(0.5, 0.5)
			halo.Size = UDim2.fromScale(layer[1], layer[1])
			halo.BackgroundColor3 = ToggleValue.BackgroundColor3
			halo.BackgroundTransparency = layer[2]
			halo.BorderSizePixel = 0
			halo.ZIndex = ToggleValue.ZIndex - 1
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(1, 0)
			corner.Parent = halo
			halo.Parent = ToggleValue
			table.insert(glow, {frame = halo, transparency = layer[2]})
		end

		ToggleValue:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			for _, layer in ipairs(glow) do layer.frame.BackgroundColor3 = ToggleValue.BackgroundColor3 end
		end)
		ToggleValue:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			local hidden = ToggleValue.BackgroundTransparency
			for _, layer in ipairs(glow) do layer.frame.BackgroundTransparency = layer.transparency + (1 - layer.transparency) * hidden end
		end)

		local ToggleElement = function(bool,noChange)
			if not noChange then
				Default = bool;
			end;

			if bool then
				Toggle:SetAttribute('Checked',true);

				Compkiller:_Animation(ToggleValue,rep.Tween,{
					Position = UDim2.new(0.7, 0, 0.5, 0),
					BackgroundColor3 = Color3.fromRGB(238,237,240)
				})

				Compkiller:_Animation(Toggle,rep.Tween,{
					BackgroundColor3 = Compkiller.Colors.DropColor
				})
			else
				Toggle:SetAttribute('Checked',false);

				Compkiller:_Animation(ToggleValue,rep.Tween,{
					Position = UDim2.new(0.3, 0, 0.5, 0),
					BackgroundColor3 = Color3.fromRGB(118,117,122)
				})

				Compkiller:_Animation(Toggle,rep.Tween,{
					BackgroundColor3 = Compkiller.Colors.DropColor
				})
			end;
		end;

		local Input = Compkiller:_Input(Toggle);

		Compkiller:_Hover(Input , function()
			if not Default then
				Compkiller:_Animation(ToggleValue,rep.Tween,{
					Size = UDim2.new(0.68, 0, 0.68, 0)
				})
			end;
		end , function()
			Compkiller:_Animation(ToggleValue,rep.Tween,{
				Size = UDim2.new(0.62, 0, 0.62, 0)
			})
		end);

		local ToggleUI = function(bool)
			if bool then
				ToggleElement(Default,true);

				Compkiller:_Animation(ToggleValue,rep.Tween,{
					BackgroundTransparency = 0
				})

				Compkiller:_Animation(Toggle,rep.Tween,{
					BackgroundTransparency = 0
				})

			else
				ToggleElement(false,true);

				Compkiller:_Animation(ToggleValue,rep.Tween,{
					BackgroundTransparency = 1
				})

				Compkiller:_Animation(Toggle,rep.Tween,{
					BackgroundTransparency = 1
				})

				Compkiller:_Animation(UIStroke,rep.Tween,{
					Transparency = 1
				})
			end;
		end;

		ToggleElement(Default);

		Signal:Connect(ToggleUI)

		return {
			Root = Toggle,
			ChangeValue = ToggleElement,
			Input = Input,
			ToggleUI = ToggleUI,
		};
	elseif Name == "ColorPicker" then
		local ColorPicker = Instance.new("Frame")
		local ColorFrame = Instance.new("Frame")
		local UIScale = Instance.new("UIScale")
		local UIStroke = Instance.new("UIStroke")
		local UICorner = Instance.new("UICorner")

		ColorPicker.Name = Compkiller:_RandomString()
		ColorPicker.Parent = LinkValues
		ColorPicker.BackgroundTransparency = 1.000
		ColorPicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ColorPicker.BorderSizePixel = 0
		ColorPicker.Size = UDim2.new(0, 16, 0, 16)
		ColorPicker.ZIndex = GlobalBlock.ZIndex + 1
		ColorPicker.LayoutOrder = -#LinkValues:GetChildren();

		ColorFrame.Name = Compkiller:_RandomString()
		ColorFrame.Parent = ColorPicker
		ColorFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		ColorFrame.BackgroundColor3 = Color3.fromRGB(208, 208, 208)
		ColorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ColorFrame.BorderSizePixel = 0
		ColorFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		ColorFrame.Size = UDim2.new(1, -1, 1, -1)
		ColorFrame.ZIndex = GlobalBlock.ZIndex + 1

		UIScale.Parent = ColorFrame

		UIStroke.Color = Compkiller.Colors.HighStrokeColor
		UIStroke.Parent = ColorFrame

		table.insert(Compkiller.Elements.HighStrokeColor,{
			Element = UIStroke,
			Property = "Color"
		})

		UICorner.CornerRadius = UDim.new(0, 3)
		UICorner.Parent = ColorFrame

		Signal:Connect(function(bool)
			if bool then
				Compkiller:_Animation(ColorFrame,TweenInfo.new(0.15),{
					BackgroundTransparency = 0,
				})

				Compkiller:_Animation(UIStroke,TweenInfo.new(0.15),{
					Transparency = 0,
				})
			else
				Compkiller:_Animation(ColorFrame,TweenInfo.new(0.15),{
					BackgroundTransparency = 1,
				})

				Compkiller:_Animation(UIStroke,TweenInfo.new(0.15),{
					Transparency = 1,
				})
			end;
		end)

		Compkiller:_Hover(ColorPicker, function()
			if Signal:GetValue() then
				Compkiller:_Animation(UIScale,TweenInfo.new(0.35),{
					Scale = 1.2
				})
			end;
		end , function()
			if Signal:GetValue() then
				Compkiller:_Animation(UIScale,TweenInfo.new(0.35),{
					Scale = 1
				})
			end;
		end)

		return ColorPicker , ColorFrame;
	elseif Name == "Keybind" then
		local Keys = {
			One = '1',
			Two = '2',
			Three = '3',
			Four = '4',
			Five = '5',
			Six = '6',
			Seven = '7',
			Eight = '8',
			Nine = '9',
			Zero = '0',
			['Minus'] = "-",
			['Plus'] = "+",
			BackSlash = "\\",
			Slash = "/",
			Period = '.',
			Semicolon = ';',
			Colon = ":",
			LeftControl = "LCtrl",
			RightControl = "RCtrl",
			LeftShift = "LShift",
			RightShift = "RShift",
			Return = "Enter",
			LeftBracket = "[",
			RightBracket = "]",
			Quote = "'",
			Comma = ",",
			Equals = "=",
			LeftSuper = "Super",
			RightSuper = "Super",
			LeftAlt = "LAlt",
			RightAlt = "RAlt",
			Escape = "Esc",
		};

		local GetItem = function(item)
			if item then
				if typeof(item) == 'EnumItem' then
					return Keys[item.Name] or item.Name;
				else
					return Keys[tostring(item)] or tostring(item);
				end;
			else
				return 'None';
			end;
		end;

		local Keybind = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local UIStroke = Instance.new("UIStroke")
		local TextLabel = Instance.new("TextLabel")

		Keybind.Name = Compkiller:_RandomString()
		Keybind.Parent = LinkValues
		Keybind.BackgroundColor3 = Compkiller.Colors.DropColor
		Keybind.BackgroundTransparency = 0.8
		Keybind.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Keybind.BorderSizePixel = 0
		Keybind.Size = UDim2.new(0, 45, 0, 16)
		Keybind.ZIndex = GlobalBlock.ZIndex + 2
		Keybind.ClipsDescendants = true
		Keybind.LayoutOrder = -#LinkValues:GetChildren();

		table.insert(Compkiller.Elements.DropColor , {
			Element = Keybind,
			Property = "BackgroundColor3"
		})

		UICorner.CornerRadius = UDim.new(0, 3)
		UICorner.Parent = Keybind

		UIStroke.Color = Compkiller.Colors.HighStrokeColor
		UIStroke.Parent = Keybind

		table.insert(Compkiller.Elements.HighStrokeColor,{
			Element = UIStroke,
			Property = "Color"
		})

		TextLabel.Parent = Keybind
		TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		TextLabel.BackgroundTransparency = 1.000
		TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextLabel.BorderSizePixel = 0
		TextLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		TextLabel.Size = UDim2.new(1, -5, 1, -5)
		TextLabel.ZIndex = GlobalBlock.ZIndex + 3
		TextLabel.Font = Enum.Font.Gotham
		TextLabel.Text = GetItem(Default or "None");
		TextLabel.TextColor3 = Compkiller.Colors.SwitchColor
		TextLabel.TextSize = 12.000
		TextLabel.TextTransparency = 0.200

		table.insert(Compkiller.Elements.SwitchColor,{
			Element = TextLabel,
			Property = "TextColor3"
		});

		local Update = function()
			local size = TextService:GetTextSize(TextLabel.Text,TextLabel.TextSize,TextLabel.Font,Vector2.new(math.huge,math.huge));

			Compkiller:_Animation(Keybind,TweenInfo.new(0.1),{
				Size = UDim2.new(0, size.X + 5, 0, 16)
			});
		end;

		Update();

		local ToggleUI = function(bool)
			if bool then
				Compkiller:_Animation(Keybind,rep.Tween,{
					BackgroundTransparency = 0.8
				})

				Compkiller:_Animation(UIStroke,rep.Tween,{
					Transparency = 0
				})

				Compkiller:_Animation(TextLabel,rep.Tween,{
					TextTransparency = 0.200
				})
			else
				Compkiller:_Animation(Keybind,rep.Tween,{
					BackgroundTransparency = 1
				})

				Compkiller:_Animation(UIStroke,rep.Tween,{
					Transparency = 1
				})

				Compkiller:_Animation(TextLabel,rep.Tween,{
					TextTransparency = 1
				})
			end;
		end;

		Signal:Connect(ToggleUI);

		return {
			SetValue = function(text)
				TextLabel.Text = GetItem(text or "None");

				Update();
			end,
			Root = Keybind,
		};
	elseif Name == "Helper" then
		local InfoButton = Instance.new("ImageButton")
		local UICorner = Instance.new("UICorner")
		local BlockText = Instance.new("TextLabel")
		local UIStroke = Instance.new("UIStroke")
		local UICorner_2 = Instance.new("UICorner")

		InfoButton.Name = Compkiller:_RandomString()
		InfoButton.Parent = LinkValues
		InfoButton.BackgroundTransparency = 1.000
		InfoButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
		InfoButton.BorderSizePixel = 0
		InfoButton.LayoutOrder = -#LinkValues:GetChildren();
		InfoButton.Size = UDim2.new(0, 15, 0, 15)
		InfoButton.ZIndex = GlobalBlock.ZIndex + 25
		InfoButton.Image = "rbxassetid://10723415903"
		InfoButton.ImageTransparency = 0.500

		UICorner.CornerRadius = UDim.new(1, 0)
		UICorner.Parent = InfoButton

		BlockText.Name = Compkiller:_RandomString()
		BlockText.Parent = InfoButton
		BlockText.AnchorPoint = Vector2.new(0, 0)
		BlockText.BackgroundColor3 = Compkiller.Colors.BlockColor

		table.insert(Compkiller.Elements.BlockColor , {
			Element = BlockText,
			Property = "BackgroundColor3"
		});

		BlockText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockText.BorderSizePixel = 0
		BlockText.Position = UDim2.new(0, 5, 0, 0)
		BlockText.Size = UDim2.new(0, 250, 0, 15)
		BlockText.ZIndex = GlobalBlock.ZIndex + 26
		BlockText.Font = Enum.Font.GothamMedium
		BlockText.Text = " "
		BlockText.TextColor3 = Compkiller.Colors.SwitchColor
		BlockText.TextSize = 13.000
		BlockText.TextTransparency = 0.300
		BlockText.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor,{
			Element = BlockText,
			Property = "TextColor3"
		});

		UIStroke.Color = Compkiller.Colors.StrokeColor
		UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		UIStroke.Parent = BlockText

		table.insert(Compkiller.Elements.StrokeColor,{
			Element = UIStroke,
			Property = "Color"
		});

		UICorner_2.CornerRadius = UDim.new(0, 3)
		UICorner_2.Parent = BlockText

		Signal:Connect(function(bool)
			if bool then
				Compkiller:_Animation(InfoButton,TweenInfo.new(0.15),{
					ImageTransparency = 0.500
				})
			else
				Compkiller:_Animation(InfoButton,TweenInfo.new(0.15),{
					ImageTransparency = 1
				})
			end;
		end)

		Compkiller:_Hover(InfoButton, function()
			if Signal:GetValue() then
				Compkiller:_Animation(InfoButton,TweenInfo.new(0.15),{
					ImageTransparency = 0.1
				})
			end;
		end , function()
			if Signal:GetValue() then
				Compkiller:_Animation(InfoButton,TweenInfo.new(0.15),{
					ImageTransparency = 0.500
				})
			end;
		end)

		return {
			Text = BlockText,
			UIStroke = UIStroke,
			InfoButton = InfoButton,
		};
	elseif Name == "Option" then
		local OptionButton = Instance.new("ImageButton")
		local UICorner = Instance.new("UICorner")

		OptionButton.Name = Compkiller:_RandomString()
		OptionButton.Parent = LinkValues
		OptionButton.BackgroundTransparency = 1.000
		OptionButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
		OptionButton.BorderSizePixel = 0
		OptionButton.Size = UDim2.new(0, 15, 0, 15)
		OptionButton.ZIndex = GlobalBlock.ZIndex + 2
		OptionButton.Image = "rbxassetid://14007344336"
		OptionButton.ImageTransparency = 0.500
		OptionButton.LayoutOrder = -#LinkValues:GetChildren();

		UICorner.CornerRadius = UDim.new(1, 0)
		UICorner.Parent = OptionButton

		Signal:Connect(function(bool)
			if bool then
				Compkiller:_Animation(OptionButton,TweenInfo.new(0.15),{
					ImageTransparency = 0.500
				})
			else
				Compkiller:_Animation(OptionButton,TweenInfo.new(0.15),{
					ImageTransparency = 1
				})
			end;
		end)

		Compkiller:_Hover(OptionButton, function()
			if Signal:GetValue() then
				Compkiller:_Animation(OptionButton,TweenInfo.new(0.15),{
					ImageTransparency = 0.1
				})
			end;
		end , function()
			if Signal:GetValue() then
				Compkiller:_Animation(OptionButton,TweenInfo.new(0.15),{
					ImageTransparency = 0.500
				})
			end;
		end)

		return OptionButton;
	end;
end;

function Compkiller:_CreateBlock(Signal)
	local GlobalBlock = Instance.new("Frame")
	local BlockText = Instance.new("TextLabel")
	local LinkValues = Instance.new("Frame")
	local UIListLayout = Instance.new("UIListLayout")
	local BlockLine = Instance.new("Frame")

	if Compkiller:_IsMobile() then
		Compkiller:_AddDragBlacklist(GlobalBlock);
	end;

	GlobalBlock.Name = Compkiller:_RandomString()
	GlobalBlock.BackgroundTransparency = 1.000
	GlobalBlock.BorderColor3 = Color3.fromRGB(0, 0, 0)
	GlobalBlock.BorderSizePixel = 0
	GlobalBlock.Size = UDim2.new(1, -1, 0, 30)
	GlobalBlock.ZIndex = 10

	BlockText.Name = Compkiller:_RandomString()
	BlockText.Parent = GlobalBlock
	BlockText.AnchorPoint = Vector2.new(0, 0.5)
	BlockText.BackgroundTransparency = 1.000
	BlockText.BorderColor3 = Color3.fromRGB(0, 0, 0)
	BlockText.BorderSizePixel = 0
	BlockText.Position = UDim2.new(0, 12, 0.5, 0)
	BlockText.Size = UDim2.new(1, -20, 0, 25)
	BlockText.ZIndex = 10
	BlockText.Font = Enum.Font.GothamMedium
	BlockText.Text = "Block"
	BlockText.TextColor3 = Compkiller.Colors.SwitchColor
	BlockText.TextSize = 14.000
	BlockText.TextTransparency = 0.300
	BlockText.TextXAlignment = Enum.TextXAlignment.Left

	table.insert(Compkiller.Elements.SwitchColor , {
		Element = BlockText,
		Property = 'TextColor3'
	});

	LinkValues.Name = Compkiller:_RandomString()
	LinkValues.Parent = GlobalBlock
	LinkValues.AnchorPoint = Vector2.new(1, 0.540000021)
	LinkValues.BackgroundTransparency = 1.000
	LinkValues.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LinkValues.BorderSizePixel = 0
	LinkValues.Position = UDim2.new(1, -12, 0.5, 0)
	LinkValues.Size = UDim2.new(1, 0, 0, 18)
	LinkValues.ZIndex = 11

	UIListLayout.Parent = LinkValues
	UIListLayout.FillDirection = Enum.FillDirection.Horizontal
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	UIListLayout.Padding = UDim.new(0, 8)

	BlockLine.Name = Compkiller:_RandomString()
	BlockLine.Parent = GlobalBlock
	BlockLine.Visible = false
	BlockLine.AnchorPoint = Vector2.new(0.5, 1)
	BlockLine.BackgroundColor3 = Compkiller.Colors.LineColor
	BlockLine.BackgroundTransparency = 0.500
	BlockLine.BorderColor3 = Color3.fromRGB(0, 0, 0)
	BlockLine.BorderSizePixel = 0
	BlockLine.Position = UDim2.new(0.5, 0, 1, 0)
	BlockLine.Size = UDim2.new(1, -26, 0, 1)
	BlockLine.ZIndex = 12

	table.insert(Compkiller.Elements.LineColor,{
		Element = BlockLine,
		Property = "BackgroundColor3"
	});

	local rep = {
		TextTransparency = 0.300,
		Root = GlobalBlock,
		Tween = TweenInfo.new(0.25),
	};

	function rep:SetText(Text)
		BlockText.Text = Text;
	end;

	function rep:SetTextColor(Color)
		local oldIndex = table.find(Compkiller.Elements.SwitchColor , BlockText);

		table.remove(Compkiller.Elements.SwitchColor , oldIndex);

		BlockText.TextColor3 = Color;

		table.insert(Compkiller.Elements.Risky , {
			Element = BlockText,
			Property = 'TextColor3'
		});

	end;

	function rep:SetLine(visible)
		BlockLine.Visible = false;
	end;

	function rep:SetTransparency(num)
		rep.TextTransparency = num;

		Compkiller:_Animation(BlockText,TweenInfo.new(0.3),{
			TextTransparency = rep.TextTransparency
		});
	end;

	function rep:SetParent(parent: Frame)
		GlobalBlock.Parent = parent;

		local ZINDEX = parent.ZIndex;

		GlobalBlock.ZIndex = ZINDEX + 1;
		BlockText.ZIndex = ZINDEX + 2;
		LinkValues.ZIndex = ZINDEX + 2;
		BlockLine.ZIndex = ZINDEX + 2;
	end;

	function rep:SetVisible(bool)
		if bool then
			Compkiller:_Animation(BlockText,rep.Tween,{
				TextTransparency = rep.TextTransparency
			});

			Compkiller:_Animation(BlockLine,rep.Tween,{
				BackgroundTransparency = 0.500
			});
		else
			Compkiller:_Animation(BlockText,rep.Tween,{
				TextTransparency = 1
			});

			Compkiller:_Animation(BlockLine,rep.Tween,{
				BackgroundTransparency = 1
			});
		end;
	end;

	function rep:AddLink(Name , Default)
		return Compkiller:_AddLinkValue(Name , Default , GlobalBlock , LinkValues , rep , Signal);
	end;

	return rep;
end;

function Compkiller:_AddColorPickerPanel(Button: ImageButton , Callback: (Color: Color3) -> any?)
  local Window = Compkiller:_GetWindowFromElement(Button);
  local BaseZ_Index = math.random(1,15) * 100;

  local InputBlocker = Instance.new("TextButton")
  local ColorPickerWindow = Instance.new("Frame")
  local UIStroke = Instance.new("UIStroke")
  local UICorner = Instance.new("UICorner")
  local ColorPickBox = Instance.new("ImageLabel")
  local MouseMovement = Instance.new("ImageLabel")
	local UICorner_2 = Instance.new("UICorner")
	local UIStroke_2 = Instance.new("UIStroke")
	local ColorRedGreenBlue = Instance.new("Frame")
	local UIGradient = Instance.new("UIGradient")
	local UICorner_3 = Instance.new("UICorner")
	local ColorRGBSlide = Instance.new("Frame")
	local Left = Instance.new("Frame")
	local UIStroke_3 = Instance.new("UIStroke")
	local Right = Instance.new("Frame")
	local UIStroke_4 = Instance.new("UIStroke")
	local ColorOpc = Instance.new("Frame")
	local UICorner_4 = Instance.new("UICorner")
	local ColorOptSlide = Instance.new("Frame")
	local Left_2 = Instance.new("Frame")
	local UIStroke_5 = Instance.new("UIStroke")
	local Right_2 = Instance.new("Frame")
	local UIStroke_6 = Instance.new("UIStroke")
	local UIGradient_2 = Instance.new("UIGradient")
	local UIStroke_7 = Instance.new("UIStroke")
	local TransparentImage = Instance.new("ImageLabel")
	local UICorner_5 = Instance.new("UICorner")
	local HexFrame = Instance.new("Frame")
	local UICorner_6 = Instance.new("UICorner")
	local UIStroke_8 = Instance.new("UIStroke")
	local TextLabel = Instance.new("TextLabel")

	InputBlocker.Name = "ColorPickerModal"
	InputBlocker.Parent = Window
	InputBlocker.BackgroundTransparency = 1.000
	InputBlocker.BorderSizePixel = 0
	InputBlocker.Position = UDim2.new(0, 0, 0, 0)
	InputBlocker.Size = UDim2.new(1, 0, 1, 0)
	InputBlocker.ZIndex = BaseZ_Index - 1
	InputBlocker.Visible = false
	InputBlocker.Active = true
	InputBlocker.AutoButtonColor = false
	InputBlocker.Text = ""
	InputBlocker.Modal = true
	InputBlocker.Selectable = false

	ColorPickerWindow.Name = Compkiller:_RandomString()
	ColorPickerWindow.Parent = Window
	ColorPickerWindow.BackgroundColor3 = Compkiller.Colors.BlockBackground
	ColorPickerWindow.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorPickerWindow.BorderSizePixel = 0
	ColorPickerWindow.Position = UDim2.new(123, 0, 123, 0)
	ColorPickerWindow.Size = UDim2.new(0, 175, 0, 200)
	ColorPickerWindow.ZIndex = BaseZ_Index
	ColorPickerWindow.AnchorPoint = Vector2.new(0.5,0)
	ColorPickerWindow.Active = true;

	table.insert(Compkiller.Elements.BlockBackground,{
		Element = ColorPickerWindow,
		Property = "BackgroundColor3"
	});

	Compkiller:_AddDragBlacklist(ColorPickerWindow)

	UIStroke.Color = Compkiller.Colors.HighStrokeColor
	UIStroke.Parent = ColorPickerWindow
	table.insert(Compkiller.Elements.HighStrokeColor , {
		Element = UIStroke,
		Property = "Color"
	})
	UICorner.CornerRadius = UDim.new(0, 6)
	UICorner.Parent = ColorPickerWindow

	ColorPickBox.Name = Compkiller:_RandomString()
	ColorPickBox.Parent = ColorPickerWindow
	ColorPickBox.BackgroundColor3 = Color3.fromRGB(39, 255, 35)
	ColorPickBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorPickBox.BorderSizePixel = 0
	ColorPickBox.Position = UDim2.new(0, 7, 0, 7)
	ColorPickBox.Size = UDim2.new(0, 145, 0, 145)
	ColorPickBox.ZIndex = BaseZ_Index + 1
	ColorPickBox.Image = "http://www.roblox.com/asset/?id=112554223509763"

	MouseMovement.Name = Compkiller:_RandomString()
	MouseMovement.Parent = ColorPickBox
	MouseMovement.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	MouseMovement.BackgroundTransparency = 1.000
	MouseMovement.BorderColor3 = Color3.fromRGB(0, 0, 0)
	MouseMovement.BorderSizePixel = 0
	MouseMovement.Position = UDim2.new(0.822222233, 0, 0.0592592582, 0)
	MouseMovement.Size = UDim2.new(0, 12, 0, 12)
	MouseMovement.ZIndex = BaseZ_Index + 5
	MouseMovement.AnchorPoint = Vector2.new(0.5,0.5)
	MouseMovement.Image = "rbxassetid://4805639000"

	UICorner_2.CornerRadius = UDim.new(0, 2)
	UICorner_2.Parent = ColorPickBox

	UIStroke_2.Color = Color3.fromRGB(29, 29, 29)
	UIStroke_2.Parent = ColorPickBox

	ColorRedGreenBlue.Name = Compkiller:_RandomString()
	ColorRedGreenBlue.Parent = ColorPickerWindow
	ColorRedGreenBlue.AnchorPoint = Vector2.new(1, 0)
	ColorRedGreenBlue.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ColorRedGreenBlue.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorRedGreenBlue.BorderSizePixel = 0
	ColorRedGreenBlue.ClipsDescendants = true
	ColorRedGreenBlue.Position = UDim2.new(1, -7, 0, 7)
	ColorRedGreenBlue.Size = UDim2.new(0, 10, 0, 145)
	ColorRedGreenBlue.ZIndex = BaseZ_Index + 6

	UIGradient.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.10, Color3.fromRGB(255, 153, 0)), ColorSequenceKeypoint.new(0.20, Color3.fromRGB(203, 255, 0)), ColorSequenceKeypoint.new(0.30, Color3.fromRGB(50, 255, 0)), ColorSequenceKeypoint.new(0.40, Color3.fromRGB(0, 255, 102)), ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)), ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 101, 255)), ColorSequenceKeypoint.new(0.70, Color3.fromRGB(50, 0, 255)), ColorSequenceKeypoint.new(0.80, Color3.fromRGB(204, 0, 255)), ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 0, 153)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))}
	UIGradient.Rotation = 90
	UIGradient.Parent = ColorRedGreenBlue

	UICorner_3.CornerRadius = UDim.new(1, 0)
	UICorner_3.Parent = ColorRedGreenBlue

	ColorRGBSlide.Name = Compkiller:_RandomString()
	ColorRGBSlide.Parent = ColorRedGreenBlue
	ColorRGBSlide.AnchorPoint = Vector2.new(0.5, 0)
	ColorRGBSlide.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ColorRGBSlide.BackgroundTransparency = 1.000
	ColorRGBSlide.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorRGBSlide.BorderSizePixel = 0
	ColorRGBSlide.Position = UDim2.new(0.5, 0, 0.5, 0)
	ColorRGBSlide.Size = UDim2.new(1, 0, 0, 2)
	ColorRGBSlide.ZIndex = BaseZ_Index + 7

	Left.Name = Compkiller:_RandomString()
	Left.Parent = ColorRGBSlide
	Left.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Left.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Left.BorderSizePixel = 0
	Left.Size = UDim2.new(0, 2, 1, 0)
	Left.ZIndex = BaseZ_Index + 100

	UIStroke_3.Parent = Left

	Right.Name = Compkiller:_RandomString()
	Right.Parent = ColorRGBSlide
	Right.AnchorPoint = Vector2.new(1, 0)
	Right.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Right.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Right.BorderSizePixel = 0
	Right.Position = UDim2.new(1, 0, 0, 0)
	Right.Size = UDim2.new(0, 2, 1, 0)
	Right.ZIndex = BaseZ_Index + 100

	UIStroke_4.Parent = Right

	ColorOpc.Name = Compkiller:_RandomString()
	ColorOpc.Parent = ColorPickerWindow
	ColorOpc.BackgroundColor3 = Color3.fromRGB(102, 255, 0)
	ColorOpc.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorOpc.BorderSizePixel = 0
	ColorOpc.Position = UDim2.new(0, 7, 0, 160)
	ColorOpc.Size = UDim2.new(1, -30, 0, 9)
	ColorOpc.ZIndex = BaseZ_Index + 6

	UICorner_4.CornerRadius = UDim.new(1, 0)
	UICorner_4.Parent = ColorOpc

	ColorOptSlide.Name = Compkiller:_RandomString()
	ColorOptSlide.Parent = ColorOpc
	ColorOptSlide.AnchorPoint = Vector2.new(0, 0.5)
	ColorOptSlide.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ColorOptSlide.BackgroundTransparency = 1.000
	ColorOptSlide.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorOptSlide.BorderSizePixel = 0
	ColorOptSlide.Position = UDim2.new(0.5, 0, 0.5, 0)
	ColorOptSlide.Size = UDim2.new(0, 2, 1, 0)
	ColorOptSlide.ZIndex = BaseZ_Index + 7

	Left_2.Name = Compkiller:_RandomString()
	Left_2.Parent = ColorOptSlide
	Left_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Left_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Left_2.BorderSizePixel = 0
	Left_2.Size = UDim2.new(1, 0, 0, 2)
	Left_2.ZIndex = BaseZ_Index + 100

	UIStroke_5.Parent = Left_2

	Right_2.Name = Compkiller:_RandomString()
	Right_2.Parent = ColorOptSlide
	Right_2.AnchorPoint = Vector2.new(0, 1)
	Right_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Right_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Right_2.BorderSizePixel = 0
	Right_2.Position = UDim2.new(0, 0, 1, 0)
	Right_2.Size = UDim2.new(1, 0, 0, 2)
	Right_2.ZIndex = BaseZ_Index + 100

	UIStroke_6.Parent = Right_2

	UIGradient_2.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0.00, 0.00), NumberSequenceKeypoint.new(1.00, 1.00)}
	UIGradient_2.Parent = ColorOpc

	UIStroke_7.Transparency = 0.500
	UIStroke_7.Color = Color3.fromRGB(29, 29, 29)
	UIStroke_7.Parent = ColorOpc

	TransparentImage.Name = "TransparentImage"
	TransparentImage.Parent = ColorOpc
	TransparentImage.BackgroundTransparency = 1.000
	TransparentImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TransparentImage.BorderSizePixel = 0
	TransparentImage.Size = UDim2.new(1, 0, 1, 0)
	TransparentImage.ZIndex = BaseZ_Index + 5
	TransparentImage.Image = "rbxassetid://6198493000"
	TransparentImage.ImageColor3 = Color3.fromRGB(206, 206, 206)
	TransparentImage.ScaleType = Enum.ScaleType.Crop

	UICorner_5.CornerRadius = UDim.new(1, 0)
	UICorner_5.Parent = TransparentImage

	HexFrame.Name = Compkiller:_RandomString()
	HexFrame.Parent = ColorPickerWindow
	HexFrame.AnchorPoint = Vector2.new(0.5, 1)
	HexFrame.BackgroundColor3 = Compkiller.Colors.BlockColor
	HexFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	HexFrame.BorderSizePixel = 0
	HexFrame.Position = UDim2.new(0.5, 0, 1, -5)
	HexFrame.Size = UDim2.new(1, -16, 0, 20)
	HexFrame.ZIndex = BaseZ_Index + 205

	table.insert(Compkiller.Elements.BlockColor,{
		Element = HexFrame,
		Property = "BackgroundColor3"
	});

	UICorner_6.CornerRadius = UDim.new(0, 4)
	UICorner_6.Parent = HexFrame

	UIStroke_8.Color = Compkiller.Colors.HighStrokeColor
	UIStroke_8.Parent = HexFrame

	table.insert(Compkiller.Elements.HighStrokeColor,{
		Element = UIStroke_8,
		Property = "Color"
	});

	TextLabel.Parent = HexFrame
	TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	TextLabel.BackgroundTransparency = 1.000
	TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TextLabel.BorderSizePixel = 0
	TextLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
	TextLabel.Size = UDim2.new(1, -10, 1, -5)
	TextLabel.ZIndex = BaseZ_Index + 206
	TextLabel.Font = Enum.Font.Gotham
	TextLabel.Text = "#FFFFFF"
	TextLabel.TextColor3 = Compkiller.Colors.SwitchColor
	TextLabel.TextSize = 13.000
	TextLabel.TextXAlignment = Enum.TextXAlignment.Left

	table.insert(Compkiller.Elements.SwitchColor , {
		Element = TextLabel,
		Property = 'TextColor3'
	});

	local Args = {
		IsHold = false,
		IsVisible = false,
	};

	local Tween = TweenInfo.new(0.2 , Enum.EasingStyle.Quad);
	local Tween2 = TweenInfo.new(0.275 , Enum.EasingStyle.Quad);

	Compkiller:_AddPropertyEvent(ColorPickerWindow,function(v)
		ColorPickerWindow.Visible = v;
	end)

	local ToggleUI = function(bool)
		local IsSame = Args.IsVisible == bool;

		Args.IsVisible = bool;

		local MainPosition = UDim2.new(0,Button.AbsolutePosition.X + 95,0,Button.AbsolutePosition.Y + 65);
		local DropPosition = UDim2.new(0,MainPosition.X.Offset,0,MainPosition.Y.Offset + 15);

		local MUL = Window.AbsoluteSize.Y / 2;

		if MainPosition.Y.Offset > MUL then
			MainPosition = UDim2.fromOffset(Button.AbsolutePosition.X,Button.AbsolutePosition.Y + 45);
			DropPosition = UDim2.fromOffset(MainPosition.X.Offset,MainPosition.Y.Offset - 25);

			ColorPickerWindow.AnchorPoint = Vector2.new(0.5,1)
		else
			ColorPickerWindow.AnchorPoint = Vector2.new(0.5,0)
		end;

		if bool then

			InputBlocker.Visible = true

			if not IsSame then
				ColorPickerWindow.Position = DropPosition
			end;

			Compkiller:_Animation(ColorPickerWindow,Tween2,{
				BackgroundTransparency = 0,
				Size = UDim2.new(0, 175, 0, 200)
			});

			Compkiller:_Animation(ColorPickerWindow,Tween,{
				Position = MainPosition,
			});

			Compkiller:_Animation(UIStroke_8,Tween,{
				Transparency = 0
			});

			Compkiller:_Animation(UIStroke_7,Tween,{
				Transparency = 0.5
			});

			Compkiller:_Animation(UIStroke_6,Tween,{
				Transparency = 0
			});

			Compkiller:_Animation(UIStroke_5,Tween,{
				Transparency = 0
			});

			Compkiller:_Animation(UIStroke_4,Tween,{
				Transparency = 0
			});

			Compkiller:_Animation(UIStroke_3,Tween,{
				Transparency = 0
			});

			Compkiller:_Animation(UIStroke_2,Tween,{
				Transparency = 0
			});

			Compkiller:_Animation(UIStroke,Tween,{
				Transparency = 0
			});

			Compkiller:_Animation(ColorPickBox,Tween,{
				BackgroundTransparency = 0,
				ImageTransparency = 0
			});

			Compkiller:_Animation(MouseMovement,Tween,{
				ImageTransparency = 0
			});

			Compkiller:_Animation(ColorOpc,Tween,{
				BackgroundTransparency = 0
			});

			Compkiller:_Animation(TransparentImage,Tween,{
				ImageTransparency = 0
			});

			Compkiller:_Animation(Left,Tween,{
				BackgroundTransparency = 0
			});

			Compkiller:_Animation(Left_2,Tween,{
				BackgroundTransparency = 0
			});

			Compkiller:_Animation(Right,Tween,{
				BackgroundTransparency = 0
			});

			Compkiller:_Animation(Right_2,Tween,{
				BackgroundTransparency = 0
			});

			Compkiller:_Animation(ColorRedGreenBlue,Tween,{
				BackgroundTransparency = 0
			});

			Compkiller:_Animation(HexFrame,Tween,{
				BackgroundTransparency = 0
			});

			Compkiller:_Animation(TextLabel,Tween,{
				TextTransparency = 0
			});
		else

			InputBlocker.Visible = false
			Compkiller:_Animation(UIStroke_8,Tween,{
				Transparency = 1
			});

			Compkiller:_Animation(UIStroke_7,Tween,{
				Transparency = 1
			});

			Compkiller:_Animation(UIStroke_6,Tween,{
				Transparency = 1
			});

			Compkiller:_Animation(UIStroke_5,Tween,{
				Transparency = 1
			});

			Compkiller:_Animation(UIStroke_4,Tween,{
				Transparency = 1
			});

			Compkiller:_Animation(UIStroke_3,Tween,{
				Transparency = 1
			});

			Compkiller:_Animation(UIStroke_2,Tween,{
				Transparency = 1
			});

			Compkiller:_Animation(UIStroke,Tween,{
				Transparency = 1
			});

			Compkiller:_Animation(ColorPickerWindow,Tween2,{
				BackgroundTransparency = 1,
			});

			Compkiller:_Animation(ColorPickerWindow,Tween,{
				Position = DropPosition,
			});

			Compkiller:_Animation(ColorPickBox,Tween,{
				BackgroundTransparency = 1,
				ImageTransparency = 1
			});

			Compkiller:_Animation(MouseMovement,Tween,{
				ImageTransparency = 1
			});

			Compkiller:_Animation(ColorOpc,Tween,{
				BackgroundTransparency = 1
			});

			Compkiller:_Animation(TransparentImage,Tween,{
				ImageTransparency = 1
			});

			Compkiller:_Animation(Left,Tween,{
				BackgroundTransparency = 1
			});

			Compkiller:_Animation(Left_2,Tween,{
				BackgroundTransparency = 1
			});

			Compkiller:_Animation(Right,Tween,{
				BackgroundTransparency = 1
			});

			Compkiller:_Animation(Right_2,Tween,{
				BackgroundTransparency = 1
			});

			Compkiller:_Animation(ColorRedGreenBlue,Tween,{
				BackgroundTransparency = 1
			});

			Compkiller:_Animation(HexFrame,Tween,{
				BackgroundTransparency = 1
			});

			Compkiller:_Animation(TextLabel,Tween,{
				TextTransparency = 1
			});
		end;
	end;

	InputBlocker.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local p, a, b = input.Position, ColorPickerWindow.AbsolutePosition, ColorPickerWindow.AbsoluteSize
			if p.X < a.X or p.Y < a.Y or p.X > a.X+b.X or p.Y > a.Y+b.Y then
				ToggleUI(false);
			end
		end
	end)

	Button.MouseButton1Click:Connect(function()
		ToggleUI(true);
	end)

	local H , S , V = 0,0,0;
	local Transparency = 0;

	function Args:SetColor(Color: Color3 , TransparencyValue: number)
		H , S , V = Color:ToHSV();
		Transparency = math.clamp(tonumber(TransparencyValue) or Transparency,0,1)
	end;

	function Args:Update()
		local RealColor = Color3.fromHSV(H,S,V)
		ColorPickBox.BackgroundColor3 = Color3.fromHSV(H,1,1)
		ColorOpc.BackgroundColor3 = RealColor
		MouseMovement.Position = UDim2.fromScale(S,1-V)
		ColorOptSlide.Position = UDim2.fromScale(Transparency,0.5)
		ColorRGBSlide.Position = UDim2.fromScale(0.5,H)
		TextLabel.Text = "#" .. tostring(RealColor:ToHex())

		Callback(RealColor , Transparency);
	end;

	local function bindColor(frame, apply)
		local function update(input)
			local size, pos = frame.AbsoluteSize, frame.AbsolutePosition
			if not Args.IsVisible or size.X <= 0 or size.Y <= 0 then return end
			local x = math.clamp((input.Position.X-pos.X)/size.X,0,1)
			local y = math.clamp((input.Position.Y-pos.Y)/size.Y,0,1)
			local h,s,v,a = H,S,V,Transparency
			apply(x,y)
			if h ~= H or s ~= S or v ~= V or a ~= Transparency then Args:Update() end
		end
		trackPointer(frame,update,update)
	end
	bindColor(ColorRedGreenBlue,function(_,y) H = y end)
	bindColor(ColorOpc,function(x) Transparency = x end)
	bindColor(ColorPickBox,function(x,y) S,V = x,1-y end)

	function Args:Close()
		ToggleUI(false);
	end;

	Compkiller:_RegisterOverlay(Window , function()
		if Args.IsVisible then ToggleUI(false) end
	end);

	return Args;
end;

function Compkiller:_AddPropertyEvent(Target: Frame , Callback: (boolean) -> any)
	Target:GetPropertyChangedSignal('BackgroundTransparency'):Connect(function()
		Callback(Target.BackgroundTransparency <= 0.9)
	end)
end;

function Compkiller:_LoadOption(Value , TabSignal)
	local Args = {};
	local Window = Compkiller:_GetWindowFromElement(Value.Root);
	local Tween = TweenInfo.new(0.3,Enum.EasingStyle.Quint);

	function Args:AddKeybind(Config: MiniKeybind)
		Config = Compkiller.__CONFIG(Config,{
			Name = "Keybind",
			Default = nil,
			Flag = nil,
			Callback = function() end;
			Blacklist = {}
		});

		local Keybind = Value:AddLink('Keybind' , Config.Default);

		local IsBinding = false;

		local IsBlacklist = function(v)
			return Config.Blacklist and (Config.Blacklist[v] or table.find(Config.Blacklist,v))
		end;

		Compkiller:_Input(Keybind.Root,function()
			if IsBinding then
				return;
			end;

			Keybind.SetValue("...");

			local Selected = nil;
			local EscReset = false;

			Compkiller._IsCapturingKey = true;
			IsBinding = true;
			while not Selected do
				local Key = UserInputService.InputBegan:Wait();

				if Key.KeyCode == Enum.KeyCode.Escape then
					EscReset = true
					break
				end

				if Key.KeyCode ~= Enum.KeyCode.Unknown and not IsBlacklist(Key.KeyCode) and not IsBlacklist(Key.KeyCode.Name) then
					Selected = Key.KeyCode;
				else
					if Key.UserInputType == Enum.UserInputType.MouseButton1 and not IsBlacklist(Enum.UserInputType.MouseButton1) and not IsBlacklist("MouseLeft") then
						Selected = "MouseLeft";
					elseif Key.UserInputType == Enum.UserInputType.MouseButton2 and not IsBlacklist(Enum.UserInputType.MouseButton2) and not IsBlacklist("MouseRight") then
						Selected = "MouseRight";
					end;
				end;
			end;

			if EscReset then
				Config.Default = nil;
				Keybind.SetValue(nil);
				IsBinding = false;
				Compkiller._IsCapturingKey = false;
				Config.Callback(nil);
				return
			end

			local KeyName = (typeof(Selected) == "string" and Selected) or Selected.Name;

			Config.Default = KeyName;

			Keybind.SetValue(Selected);

			IsBinding = false;
			task.defer(function() Compkiller._IsCapturingKey = false end)
			Config.Callback(KeyName);
		end);

		local Args = {};

		Args.Flag = Config.Flag;

		function Args:SetValue(value)
			Config.Default = value;

			Keybind.SetValue(Config.Default);

			Config.Callback(Config.Default);
		end;

		function Args:GetValue()
			return (typeof(Config.Default) == "string" and Config.Default) or (Config.Default and Config.Default.Name) or "NIL";
		end;

		if Config.Flag then
			Compkiller.Flags[Config.Flag] = Args;
		end;

		return Args;
	end;

	function Args:AddHelper(Config: Helper)
		Config = Compkiller.__CONFIG(Config,{
			Text = "Information."
		});

		local Helper = Value:AddLink("Helper" , Config.Default);
		local Button: ImageButton = Helper.InfoButton;

		Helper.Text.Parent = Window;

		Helper.UIStroke:GetPropertyChangedSignal('Transparency'):Connect(function()
			if Helper.UIStroke.Transparency > 0.9 then
				Helper.Text.Visible = false;
			else
				Helper.Text.Visible = true;
			end;
		end)

		local Update = function()
			local mainText = " "..Config.Text;

			mainText = string.gsub(mainText,'\n','\n ')

			Helper.Text.Text = mainText;

			local scale = TextService:GetTextSize(Helper.Text.Text,Helper.Text.TextSize,Helper.Text.Font,Vector2.new(math.huge,math.huge));

			Compkiller:_Animation(Helper.Text , TweenInfo.new(0.15), {
				Size = UDim2.fromOffset(scale.X + 50, scale.Y + 5)
			})

			return scale;
		end;

		local Release = function()
			local scale = Update()

			Compkiller:_Animation(Helper.Text,TweenInfo.new(0.15),{
				TextTransparency = 1,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(Button.AbsolutePosition.X,Button.AbsolutePosition.Y + (45))
			});

			Compkiller:_Animation(Helper.UIStroke,TweenInfo.new(0.15),{
				Transparency = 1
			});
		end;

		local Hold = function()
			local scale = Update()

			if not Helper.Text.Visible then
				Helper.Text.Position = UDim2.fromOffset(Button.AbsolutePosition.X,Button.AbsolutePosition.Y + (45))
			end;

			Compkiller:_Animation(Helper.Text,TweenInfo.new(0.15),{
				TextTransparency = 0.35,
				BackgroundTransparency = 0,
				Position = UDim2.fromOffset(Button.AbsolutePosition.X,Button.AbsolutePosition.Y + (40 - (scale.Y / 2)))
			});

			Compkiller:_Animation(Helper.UIStroke,TweenInfo.new(0.15),{
				Transparency = 0
			});

		end;

		Compkiller:_Hover(Button,  Hold, Release);

		Release();

		local Args = {};

		function Args:SetValue(value)
			Config.Text = value;
		end;

		return Args;
	end;

	function Args:AddColorPicker(Config: MiniColorPicker)
		Config = Compkiller.__CONFIG(Config,{
			Default = Color3.fromRGB(255,255,255),
			Transparency = 0,
			Callback = function() end
		});

		local ColorPicker:Frame , ColorFrame: Frame = Value:AddLink('ColorPicker' , Config.Default);

		local Button = Compkiller:_Input(ColorPicker);

		local ColorPicker = Compkiller:_AddColorPickerPanel(Button,function(color,opc)
			Config.Default = color;
			Config.Transparency = opc;

			ColorFrame.BackgroundColor3 = color;
			ColorFrame.BackgroundTransparency = opc;

			Config.Callback(Config.Default , Config.Transparency);
		end);

		ColorPicker:SetColor(Config.Default,Config.Transparency);
		ColorPicker:Update()

		local Args = {};

		Args.Flag = Config.Flag;

		function Args:SetValue(value,opc)
			Config.Default = value;
			Config.Transparency = opc;

			ColorPicker:SetColor(value,opc)

			ColorPicker:Update()

		end;

		function Args:GetValue()
			return {
				ColorPicker = {
					Color = Config.Default,
					Transparency = Config.Transparency
				}
			};
		end;

		if Config.Flag then
			Compkiller.Flags[Config.Flag] = Args;
		end;

		return Args;
	end;

	function Args:AddToggle(Config : MiniToggle)
		Config = Compkiller.__CONFIG(Config,{
			Flag = nil,
			Default = false,
			Callback = function() end;
		});

		local Toggle = Value:AddLink("Toggle" , Config.Default);

		Toggle.Input.MouseButton1Click:Connect(function()
			Config.Default = not Config.Default;

			Toggle.ChangeValue(Config.Default);

			Config.Callback(Config.Default);
		end);

		local Args = {};

		Args.Flag = Config.Flag

		function Args:SetValue(value)
			Config.Default = value;

			Toggle.ChangeValue(Config.Default);

			Config.Callback(Config.Default);
		end;

		function Args:GetValue()
			return Config.Default;
		end;

		if Config.Flag then
			Compkiller.Flags[Config.Flag] = Args;
		end;

		return Args;
	end;

	function Args:AddOption()
		local Element: ImageButton = Value:AddLink("Option");
		local BaseZ_Index = math.random(1,15) * 100;

		local Signal = Compkiller.__SIGNAL(false);

		local ExtractElement = Instance.new("Frame")
		local UIStroke = Instance.new("UIStroke")
		local UICorner = Instance.new("UICorner")
		local Elements = Instance.new("Frame")
		local UIListLayout = Instance.new("UIListLayout")
		local Toggl = false;

		local ToggleUI = function(bool)
			local IsSameValue = bool == Toggl;

			Toggl = bool;

			local MainPosition = UDim2.fromOffset(Element.AbsolutePosition.X,Element.AbsolutePosition.Y + 80);
			local DropPosition = UDim2.fromOffset(MainPosition.X.Offset,MainPosition.Y.Offset + 15);
			local MUL = Window.AbsoluteSize.Y / 2;

			if MainPosition.Y.Offset > MUL then
				MainPosition = UDim2.fromOffset(Element.AbsolutePosition.X,Element.AbsolutePosition.Y + 45);
				DropPosition = UDim2.fromOffset(MainPosition.X.Offset,MainPosition.Y.Offset - 25);
				ExtractElement.AnchorPoint = Vector2.new(0,1)
			else
				ExtractElement.AnchorPoint = Vector2.new(0,0)
			end;

			if bool then
				Signal:Fire(true);

				if not IsSameValue then
					ExtractElement.Position = DropPosition
				end;

				Compkiller:_Animation(ExtractElement , Tween , {
					Position = MainPosition,
					BackgroundTransparency = 0,
					Size = UDim2.new(0, 225, 0, UIListLayout.AbsoluteContentSize.Y)
				});

				Compkiller:_Animation(UIStroke , Tween , {
					Transparency = 0
				});

			else
				Signal:Fire(false);

				Compkiller:_Animation(ExtractElement , Tween , {
					Position = DropPosition,
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 225, 0, UIListLayout.AbsoluteContentSize.Y - 10)
				});

				Compkiller:_Animation(UIStroke , Tween , {
					Transparency = 1
				});
			end;
		end;

		Compkiller:_AddPropertyEvent(ExtractElement,function(bool)
			ExtractElement.Visible = bool;
		end);

		Compkiller:_AddDragBlacklist(ExtractElement);

		ExtractElement.Name = Compkiller:_RandomString()
		ExtractElement.Parent = Window
		ExtractElement.BackgroundColor3 = Compkiller.Colors.BlockBackground
		ExtractElement.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ExtractElement.BorderSizePixel = 0
		ExtractElement.ClipsDescendants = true
		ExtractElement.Position = UDim2.new(123, 0, 123, 0)
		ExtractElement.Size = UDim2.new(0, 225, 0, 35)
		ExtractElement.ZIndex = BaseZ_Index
		ExtractElement.Visible = false
		ExtractElement.ClipsDescendants = true

		table.insert(Compkiller.Elements.BlockBackground,{
			Element = ExtractElement,
			Property = "BackgroundColor3"
		});

		UIStroke.Color = Compkiller.Colors.HighStrokeColor
		UIStroke.Parent = ExtractElement

		table.insert(Compkiller.Elements.HighStrokeColor,{
			Element = UIStroke,
			Property = "Color"
		});

		UICorner.CornerRadius = UDim.new(0, 6)
		UICorner.Parent = ExtractElement

		Elements.Name = Compkiller:_RandomString()
		Elements.Parent = ExtractElement
		Elements.AnchorPoint = Vector2.new(0.5, 0.5)
		Elements.BackgroundTransparency = 1.000
		Elements.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Elements.BorderSizePixel = 0
		Elements.Position = UDim2.new(0.5, 0, 0.5, 0)
		Elements.Size = UDim2.new(1, -5, 1,-1)
		Elements.ZIndex = BaseZ_Index + 20

		UIListLayout.Parent = Elements
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.Padding = UDim.new(0, 0)

		ToggleUI(false);

		Compkiller:_RegisterOverlay(Window,function() if Toggl then ToggleUI(false) end end)
		Element.MouseButton1Click:Connect(function()
			ToggleUI(true);
		end);

		local outsideClick = UserInputService.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				if Toggl and not Compkiller:_IsMouseOverFrame(ExtractElement) and not Compkiller:_IsMouseOverFrame(Element) then
					ToggleUI(false);
				end;
			end
		end)

		Element.Destroying:Connect(function() outsideClick:Disconnect() end)
		return Compkiller:_LoadElement(Elements , true , Signal)
	end;

	return Args;
end;

function Compkiller:_Track(Group, Element, Property)
	local entry = {
		Element = Element,
		Property = Property
	};

	table.insert(Group, entry);

	Element.Destroying:Connect(function()
		local index = table.find(Group, entry);

		if index then
			table.remove(Group, index);
		end;
	end);
end;

function Compkiller:_LoadDropdown(BaseParent: TextButton , Callback: (any) -> any)
	local Window = Compkiller:_GetWindowFromElement(BaseParent);
	local BaseZ_Index = BaseParent.ZIndex + (math.random(1,15) * 100);

	local ROW_HEIGHT = 22;
	local ROW_GAP = 1;
	local ROW_PITCH = ROW_HEIGHT + ROW_GAP;
	local PAD = 4;
	local MAX_HEIGHT = 180;
	local SHIFT = 8;

	local OpenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out);
	local CloseInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
	local RowInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out);
	local FastInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
	local PopInfo = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out);

	local DropdownWindow = Instance.new("Frame")
	local UIStroke = Instance.new("UIStroke")
	local UICorner = Instance.new("UICorner")
	local List = Instance.new("ScrollingFrame")
	local UIListLayout = Instance.new("UIListLayout")
	local ClickBlocker = Instance.new("TextButton")
	local EventOut = Compkiller.__SIGNAL(false);

	DropdownWindow.Name = Compkiller:_RandomString()
	DropdownWindow.Parent = Window
	DropdownWindow.BackgroundColor3 = Compkiller.Colors.BlockBackground
	DropdownWindow.BackgroundTransparency = 1
	DropdownWindow.BorderSizePixel = 0
	DropdownWindow.ClipsDescendants = true
	DropdownWindow.Position = UDim2.new(123, 0, 123, 0)
	DropdownWindow.Size = UDim2.new(0, 190, 0, 30)
	DropdownWindow.ZIndex = BaseZ_Index
	DropdownWindow.Active = true
	DropdownWindow.Visible = false

	Compkiller:_Track(Compkiller.Elements.BlockBackground, DropdownWindow, "BackgroundColor3");
	Compkiller:_AddDragBlacklist(DropdownWindow);

	UIStroke.Color = Compkiller.Colors.HighStrokeColor
	UIStroke.Transparency = 1
	UIStroke.Parent = DropdownWindow

	Compkiller:_Track(Compkiller.Elements.HighStrokeColor, UIStroke, "Color");

	UICorner.CornerRadius = UDim.new(0, 6)
	UICorner.Parent = DropdownWindow

	ClickBlocker.Name = "ClickBlocker"
	ClickBlocker.Parent = DropdownWindow
	ClickBlocker.BackgroundTransparency = 1
	ClickBlocker.Size = UDim2.new(1, 0, 1, 0)
	ClickBlocker.ZIndex = BaseZ_Index + 1
	ClickBlocker.Text = ""
	ClickBlocker.AutoButtonColor = false

	List.Name = Compkiller:_RandomString()
	List.Parent = DropdownWindow
	List.Active = true
	List.BackgroundTransparency = 1
	List.BorderSizePixel = 0
	List.Position = UDim2.fromOffset(0, PAD)
	List.Size = UDim2.new(1, 0, 1, -PAD * 2)
	List.ZIndex = BaseZ_Index + 5
	List.CanvasSize = UDim2.new()
	List.ScrollBarThickness = 2
	List.ScrollBarImageTransparency = 0.4
	List.ScrollBarImageColor3 = Compkiller.Colors.LineColor
	List.ScrollingDirection = Enum.ScrollingDirection.Y
	List.ElasticBehavior = Enum.ElasticBehavior.Never
	List.TopImage = ""
	List.BottomImage = ""

	Compkiller:_Track(Compkiller.Elements.LineColor, List, "ScrollBarImageColor3");

	UIListLayout.Parent = List
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, ROW_GAP)

	local Rows = {};
	local State = {};
	local Default = nil;
	local Values = {};
	local Snapshot = {};
	local IsMulti = false;
	local IsOpen = false;
	local Dirty = true;
	local Generation = 0;

	local apply = function(object, properties, info)
		if info then
			Compkiller:_Animation(object, info, properties);
		else
			for property, value in next, properties do
				object[property] = value;
			end;
		end;
	end;

	local inDefault = function(value)
		if typeof(Default) == "table" then
			return Default[value] == true or table.find(Default, value) ~= nil;
		end;

		return Default == value;
	end;

	local readSelection = function()
		table.clear(State);

		for _, value in ipairs(Values) do
			State[value] = inDefault(value);
		end;
	end;

	local targets = function(row)
		local hot = row.Hover and IsOpen;

		return {
			Label = {TextTransparency = row.Selected and 0 or (hot and 0.15 or 0.45)},
			Check = {ImageTransparency = row.Selected and 0 or 1},
			Scale = {Scale = row.Selected and 1 or 0.6},
			Item = {BackgroundTransparency = hot and 0.5 or 1},
		};
	end;

	local paint = function(row, animate)
		local goal = targets(row);

		apply(row.Label, goal.Label, animate and FastInfo or nil);
		apply(row.Check, goal.Check, animate and FastInfo or nil);
		apply(row.Item, goal.Item, animate and FastInfo or nil);
		apply(row.Scale, goal.Scale, animate and (row.Selected and PopInfo or FastInfo) or nil);
	end;

	local geometry = function()
		local count = #Rows;
		local content = (count > 0 and (count * ROW_PITCH - ROW_GAP) or 0) + PAD * 2;
		local height = math.clamp(content, 10, MAX_HEIGHT);
		local width = BaseParent.AbsoluteSize.X - 1;

		local MainPosition = UDim2.fromOffset(BaseParent.AbsolutePosition.X + 1, BaseParent.AbsolutePosition.Y + 80);
		local Flip = false;

		if MainPosition.Y.Offset > Window.AbsoluteSize.Y / 2 then
			MainPosition = UDim2.fromOffset(BaseParent.AbsolutePosition.X + 1, BaseParent.AbsolutePosition.Y + 55);
			Flip = true;
		end;

		local DropPosition = MainPosition + UDim2.fromOffset(0, Flip and -SHIFT or SHIFT);

		return {
			Width = width,
			Height = height,
			Content = count * ROW_PITCH - ROW_GAP,
			Main = MainPosition,
			Drop = DropPosition,
			Flip = Flip,
		};
	end;

	local setOpen;

	local choose = function(row)
		if IsMulti then
			State[row.Value] = not State[row.Value];
			row.Selected = State[row.Value];

			paint(row, true);

			Callback(table.clone(State));

			return;
		end;

		if row.Selected then
			local current = Generation;

			task.delay(0.08, function()
				if current == Generation then
					setOpen(false);
				end;
			end);

			return;
		end;

		for _, other in ipairs(Rows) do
			local match = other == row;

			State[other.Value] = match;

			if other.Selected ~= match then
				other.Selected = match;
				paint(other, true);
			end;
		end;

		Default = row.Value;

		Callback(row.Value);

		local current = Generation;

		task.delay(0.1, function()
			if current == Generation then
				setOpen(false);
			end;
		end);
	end;

	local makeRow = function(value, index)
		local Item = Instance.new("Frame")
		local ItemCorner = Instance.new("UICorner")
		local Label = Instance.new("TextLabel")
		local Check = Instance.new("ImageLabel")
		local Scale = Instance.new("UIScale")

		Item.Name = Compkiller:_RandomString()
		Item.Parent = List
		Item.BackgroundColor3 = Compkiller.Colors.MouseEnter
		Item.BackgroundTransparency = 1
		Item.BorderSizePixel = 0
		Item.LayoutOrder = index
		Item.Size = UDim2.new(1, -8, 0, ROW_HEIGHT)
		Item.ZIndex = BaseZ_Index + 6
		Item.Active = true

		ItemCorner.CornerRadius = UDim.new(0, 4)
		ItemCorner.Parent = Item

		Label.Name = Compkiller:_RandomString()
		Label.Parent = Item
		Label.AnchorPoint = Vector2.new(0, 0.5)
		Label.BackgroundTransparency = 1
		Label.BorderSizePixel = 0
		Label.Position = UDim2.new(0, 9, 0.5, 0)
		Label.Size = UDim2.new(1, -32, 1, 0)
		Label.ZIndex = BaseZ_Index + 7
		Label.Font = Enum.Font.GothamMedium
		Label.Text = tostring(value)
		Label.TextColor3 = Compkiller.Colors.SwitchColor
		Label.TextSize = 12
		Label.TextTransparency = 1
		Label.TextTruncate = Enum.TextTruncate.AtEnd
		Label.TextXAlignment = Enum.TextXAlignment.Left

		Compkiller:_Track(Compkiller.Elements.SwitchColor, Label, "TextColor3");

		Check.Name = Compkiller:_RandomString()
		Check.Parent = Item
		Check.AnchorPoint = Vector2.new(1, 0.5)
		Check.BackgroundTransparency = 1
		Check.BorderSizePixel = 0
		Check.Position = UDim2.new(1, -8, 0.5, 0)
		Check.Size = UDim2.fromOffset(12, 12)
		Check.ZIndex = BaseZ_Index + 7
		Check.Image = "rbxassetid://10709790644"
		Check.ImageColor3 = Compkiller.Colors.Highlight
		Check.ImageTransparency = 1

		Compkiller:_Track(Compkiller.Elements.Highlight, Check, "ImageColor3");

		Scale.Scale = 0.6
		Scale.Parent = Check

		local row = {
			Item = Item,
			Label = Label,
			Check = Check,
			Scale = Scale,
			Value = value,
			Index = index,
			Selected = State[value] == true,
			Hover = false,
		};

		paint(row, false);

		local Hit = Compkiller:_Input(Item, function()
			choose(row);
		end);

		Hit.MouseEnter:Connect(function()
			row.Hover = true;
			Item.BackgroundColor3 = Compkiller.Colors.MouseEnter;

			if IsOpen then
				paint(row, true);
			end;
		end);

		Hit.MouseLeave:Connect(function()
			row.Hover = false;

			if IsOpen then
				paint(row, true);
			end;
		end);

		return row;
	end;

	local build = function()
		for _, row in ipairs(Rows) do
			row.Item:Destroy();
		end;

		table.clear(Rows);
		readSelection();

		for index, value in ipairs(Values) do
			table.insert(Rows, makeRow(value, index));
		end;

		List.CanvasSize = UDim2.fromOffset(0, math.max(0, #Rows * ROW_PITCH - ROW_GAP));

		Dirty = false;
	end;

	local syncRows = function(animate)
		readSelection();

		for _, row in ipairs(Rows) do
			local selected = State[row.Value] == true;

			if row.Selected ~= selected then
				row.Selected = selected;
				paint(row, animate);
			end;
		end;
	end;

	local reveal = function(show, view, generation)
		local top = List.CanvasPosition.Y;
		local ordinal = 0;

		for index, row in ipairs(Rows) do
			local y = (index - 1) * ROW_PITCH;
			local visible = y + ROW_HEIGHT > top and y < top + view;

			if show then
				if visible then
					ordinal += 1;

					row.Label.TextTransparency = 1;
					row.Label.Position = UDim2.new(0, 3, 0.5, 0);
					row.Check.ImageTransparency = 1;
					row.Item.BackgroundTransparency = 1;

					task.delay(math.min((ordinal - 1) * 0.016, 0.12), function()
						if generation ~= Generation or not row.Item.Parent then
							return;
						end;

						local goal = targets(row);

						goal.Label.Position = UDim2.new(0, 9, 0.5, 0);

						Compkiller:_Animation(row.Label, RowInfo, goal.Label);
						Compkiller:_Animation(row.Check, RowInfo, goal.Check);
						Compkiller:_Animation(row.Item, RowInfo, goal.Item);
					end);
				else
					row.Label.Position = UDim2.new(0, 9, 0.5, 0);
					paint(row, false);
				end;
			else
				row.Hover = false;

				if visible then
					Compkiller:_Animation(row.Label, FastInfo, {TextTransparency = 1});
					Compkiller:_Animation(row.Check, FastInfo, {ImageTransparency = 1});
					Compkiller:_Animation(row.Item, FastInfo, {BackgroundTransparency = 1});
				else
					row.Label.TextTransparency = 1;
					row.Check.ImageTransparency = 1;
					row.Item.BackgroundTransparency = 1;
				end;
			end;
		end;
	end;

	setOpen = function(state)
		if state == IsOpen then
			return;
		end;

		IsOpen = state;
		Generation += 1;

		local generation = Generation;

		EventOut:Fire(state);

		if state then
			if Dirty then
				build();
			end;

			local place = geometry();

			DropdownWindow.AnchorPoint = place.Flip and Vector2.new(0, 1) or Vector2.zero;
			DropdownWindow.Size = UDim2.fromOffset(place.Width, place.Height);
			DropdownWindow.Position = place.Drop;
			DropdownWindow.Visible = true;

			local view = place.Height - PAD * 2;
			local focus = 0;

			for _, row in ipairs(Rows) do
				if row.Selected then
					focus = (row.Index - 1) * ROW_PITCH - (view - ROW_HEIGHT) / 2;
					break;
				end;
			end;

			List.CanvasPosition = Vector2.new(0, math.clamp(focus, 0, math.max(0, place.Content - view)));

			reveal(true, view, generation);

			Compkiller:_Animation(DropdownWindow, OpenInfo, {
				BackgroundTransparency = 0,
				Position = place.Main,
			});

			Compkiller:_Animation(UIStroke, OpenInfo, {
				Transparency = 0,
			});
		else
			local place = geometry();

			reveal(false, place.Height - PAD * 2, generation);

			Compkiller:_Animation(DropdownWindow, CloseInfo, {
				BackgroundTransparency = 1,
				Position = place.Drop,
			});

			Compkiller:_Animation(UIStroke, CloseInfo, {
				Transparency = 1,
			});

			task.delay(CloseInfo.Time + 0.02, function()
				if generation == Generation then
					DropdownWindow.Visible = false;
				end;
			end);
		end;
	end;

	BaseParent.MouseButton1Click:Connect(function()
		setOpen(not IsOpen);
	end);

	local InputConnection = UserInputService.InputBegan:Connect(function(Input)
		if not IsOpen then
			return;
		end;

		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			if not Compkiller:_IsMouseOverFrame(DropdownWindow) and not Compkiller:_IsMouseOverFrame(BaseParent) then
				setOpen(false);
			end;
		end;
	end);

	DropdownWindow.Destroying:Connect(function()
		InputConnection:Disconnect();
	end);

	local sameValues = function(a, b)
		if #a ~= #b then
			return false;
		end;

		for index, value in ipairs(a) do
			if b[index] ~= value then
				return false;
			end;
		end;

		return true;
	end;

	local Args = {};

	function Args:SetDefault(v)
		Default = v;
	end;

	function Args:SetData(Def, Val, Multi, Vis)
		Val = Val or {};

		if IsMulti ~= Multi or not sameValues(Snapshot, Val) then
			Dirty = true;
		end;

		IsMulti = Multi;
		Default = Def;
		Values = Val;
		Snapshot = table.clone(Val);

		if Vis then
			if Dirty then
				build();
			else
				syncRows(IsOpen);
			end;
		end;
	end;

	function Args:Refersh()
		build();
	end;

	function Args:Close()
		setOpen(false);
	end;

	Compkiller:_RegisterOverlay(Window , function()
		if IsOpen then
			setOpen(false);
		end;
	end);

	Args.EventOut = EventOut;

	return Args;
end;

function Compkiller:_LoadElement(Parent: Frame , EnabledLine: boolean , Signal)
	local Zindex = Parent.ZIndex + 1;
	local Tween = TweenInfo.new(0.25,Enum.EasingStyle.Quint);

	local Args = {};

	function Args:AddLabel(text)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1,0,0,29)
		row.ZIndex = Zindex + 2
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromOffset(13,0)
		label.Size = UDim2.new(1,-26,1,0)
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.TextColor3 = Compkiller.Colors.SwitchColor
		label.ZIndex = row.ZIndex+1
		label.Parent = row
		row.Parent = Parent
		table.insert(Compkiller.Elements.SwitchColor,{Element=label,Property="TextColor3"})
		local control = {}
		function control:SetValue(v) label.Text = tostring(v) end
		function control:GetValue() return label.Text end
		control:SetValue(text)
		control.Signal = Signal:Connect(function(open)
			Compkiller:_Animation(label,Tween,{TextTransparency=open and 0.1 or 1})
		end)
		return control
	end

	function Args:AddDivider()
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1,0,0,9)
		row.ZIndex = Zindex+2
		local line = Instance.new("Frame")
		line.BackgroundColor3 = Compkiller.Colors.LineColor
		line.BorderSizePixel = 0
		line.Position = UDim2.fromOffset(13,4)
		line.Size = UDim2.new(1,-26,0,1)
		line.ZIndex = row.ZIndex+1
		line.Visible = false
		line.Parent = row
		row.Parent = Parent
		table.insert(Compkiller.Elements.LineColor,{Element=line,Property="BackgroundColor3"})
		Signal:Connect(function(open) line.BackgroundTransparency = open and 0.4 or 1 end)
		return row
	end

	function Args:AddTextbox(cfg) return self:AddTextBox(cfg) end
	function Args:AddMultiDropdown(cfg)
		local opts = table.clone(cfg or {})
		opts.Multi = true
		opts.Default = opts.Default or {}
		return self:AddDropdown(opts)
	end

	function Args:AddToggle(Config : Toggle)
		Config = Compkiller.__CONFIG(Config,{
			Name = "Toggle",
			Default = false,
			Flag = nil,
			Risky = false,
			Callback = function() end;
		});

		local Block = Compkiller:_CreateBlock(Signal);

		Block:SetParent(Parent);

		Block:SetText(Config.Name);

		if Config.Risky then
			Block:SetTextColor(Compkiller.Colors.Risky);
		end;

		Block:SetLine(EnabledLine);

		Block:SetVisible(Signal:GetValue());

		local Toggle = Block:AddLink('Toggle' , Config.Default);

		Toggle.Input.MouseButton1Click:Connect(function()
			Config.Default = not Config.Default;

			Toggle.ChangeValue(Config.Default);

			Block:SetTransparency((Config.Default and 0.1) or 0.3);

			Config.Callback(Config.Default);
		end);

		Block:SetTransparency((Config.Default and 0.1) or 0.3);

		local Args = {};

		Args.Flag = Config.Flag;

		function Args:SetValue(value)
			Config.Default = value;

			Toggle.ChangeValue(Config.Default);

			Block:SetTransparency((Config.Default and 0.1) or 0.3);

			task.defer(function()
				Config.Callback(value);
			end);
		end;

		Args.Signal = Signal:Connect(function(bool)
			Block:SetVisible(bool);

		end);

		Args.Link = Compkiller:_LoadOption(Block);

		function Args:Toggle()
			self:SetValue(not self:GetValue())
		end

		function Args:BindKey(keyName)
			Compkiller:_BindToggleKey(Args, keyName)
		end

		function Args:AddKeybind(options)
			local cfg = table.clone(options or {})
			if self._KeybindOption then return self._KeybindOption end
			local change = cfg.Changed
			cfg.Callback = function(key)
				self:BindKey(key)
				if change then change(key) end
			end
			self._KeybindOption = self.Link:AddKeybind(cfg)
			Parent.Destroying:Connect(function() Compkiller:_UnbindToggleKey(self) end)
			self:BindKey(cfg.Default)
			return self._KeybindOption
		end
		if Config.Tooltip then Args.Link:AddHelper({Text=Config.Tooltip}) end
		if Config.Keybind or Config.KeybindDefault then
			Args:AddKeybind({Default=Config.Keybind or Config.KeybindDefault})
		end

		function Args:GetValue()
			return Config.Default;
		end;

		if Config.Flag then
			Compkiller.Flags[Config.Flag] = Args;
		end;

		return Args;
	end;

	function Args:AddKeybind(Config : Keybind)
		Config = Compkiller.__CONFIG(Config,{
			Name = "Keybind",
			Default = nil,
			Flag = nil,
			Callback = function() end;
			Blacklist = {}
		});

		local Block = Compkiller:_CreateBlock(Signal);

		Block:SetParent(Parent);

		Block:SetText(Config.Name);

		Block:SetLine(EnabledLine);

		Block:SetVisible(Signal:GetValue());

		local Keybind = Block:AddLink('Keybind' , Config.Default);

		local IsBinding = false;

		local IsBlacklist = function(v)
			return Config.Blacklist and (Config.Blacklist[v] or table.find(Config.Blacklist,v))
		end;

		Compkiller:_Input(Keybind.Root,function()
			if IsBinding then
				return;
			end;

			Keybind.SetValue("...");

			local Selected = nil;

			Compkiller._IsCapturingKey = true;
			IsBinding = true;
			while not Selected do
				local Key = UserInputService.InputBegan:Wait();

				if Key.KeyCode ~= Enum.KeyCode.Unknown and not IsBlacklist(Key.KeyCode) and not IsBlacklist(Key.KeyCode.Name) then
					Selected = Key.KeyCode;
				else
					if Key.UserInputType == Enum.UserInputType.MouseButton1 and not IsBlacklist(Enum.UserInputType.MouseButton1) and not IsBlacklist("MouseLeft") then
						Selected = "MouseLeft";
					elseif Key.UserInputType == Enum.UserInputType.MouseButton2 and not IsBlacklist(Enum.UserInputType.MouseButton2) and not IsBlacklist("MouseRight") then
						Selected = "MouseRight";
					end;
				end;
			end;

			local KeyName = typeof(Selected) == "string" and Selected or Selected.Name;

			Config.Default = KeyName;

			Keybind.SetValue(Selected);

			IsBinding = false;
			task.defer(function() Compkiller._IsCapturingKey = false end)
			Config.Callback(KeyName);
		end);

		local Args = {};

		Args.Flag = Config.Flag;

		function Args:SetValue(value)
			Config.Default = value;

			Keybind.SetValue(Config.Default);

			Config.Callback(Config.Default);
		end;

		Args.Signal = Signal:Connect(function(bool)
			Block:SetVisible(bool);
		end);

		Args.Link = Compkiller:_LoadOption(Block);

		function Args:GetValue()
			return (typeof(Config.Default) == "string" and Config.Default) or (Config.Default and Config.Default.Name) or "NIL";
		end;

		if Config.Flag then
			Compkiller.Flags[Config.Flag] = Args;
		end;

		return Args;
	end;

	function Args:AddColorPicker(Config: ColorPicker)
		Config = Compkiller.__CONFIG(Config,{
			Name = "ColorPicker",
			Default = Color3.fromRGB(255,255,255),
			Flag = nil,
			Transparency = 0,
			Callback = function() end;
		});

		local Block = Compkiller:_CreateBlock(Signal);

		Block:SetParent(Parent);

		Block:SetText(Config.Name);

		Block:SetLine(EnabledLine);

		Block:SetVisible(Signal:GetValue());

		local ColorPicker:Frame , ColorFrame: Frame = Block:AddLink('ColorPicker' , Config.Default);

		local Button = Compkiller:_Input(ColorPicker);

		local ColorPicker = Compkiller:_AddColorPickerPanel(Button,function(color,opc)
			Config.Default = color;
			Config.Transparency = opc;

			ColorFrame.BackgroundColor3 = color;
			ColorFrame.BackgroundTransparency = opc;

			Config.Callback(Config.Default , Config.Transparency);
		end);

		ColorPicker:SetColor(Config.Default,Config.Transparency);
		ColorPicker:Update()

		local Args = {};

		Args.Flag = Config.Flag;

		function Args:SetValue(value,opc)
			Config.Default = value;
			Config.Transparency = opc;

			ColorPicker:SetColor(value,opc);
			ColorPicker:Update();

		end;

		Args.Signal = Signal:Connect(function(bool)
			Block:SetVisible(bool);
		end);

		Args.Link = Compkiller:_LoadOption(Block);

		function Args:GetValue()
			return {
				ColorPicker = {
					Color = Config.Default,
					Transparency = Config.Transparency
				}
			};
		end;

		if Config.Flag then
			Compkiller.Flags[Config.Flag] = Args;
		end;

		return Args;
	end;

	function Args:AddButton(Config: Button)
		Config = Compkiller.__CONFIG(Config , {
			Name = 'Button',
			Callback = function() end
		});

		local Button = Instance.new("Frame")
		local BlockLine = Instance.new("Frame")
		local Frame = Instance.new("Frame")
		local UIStroke = Instance.new("UIStroke")
		local UICorner = Instance.new("UICorner")
		local TextLabel = Instance.new("TextLabel")

		if Compkiller:_IsMobile() then
			Compkiller:_AddDragBlacklist(Button);
		end;

		Button.Name = Compkiller:_RandomString()
		Button.Parent = Parent
		Button.BackgroundTransparency = 1.000
		Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Button.BorderSizePixel = 0
		Button.Size = UDim2.new(1, -1, 0, 30)
		Button.ZIndex = Zindex + 5

		BlockLine.Name = Compkiller:_RandomString()
		BlockLine.Parent = Button
		BlockLine.Visible = false
		BlockLine.AnchorPoint = Vector2.new(0.5, 1)
		BlockLine.BackgroundColor3 = Compkiller.Colors.LineColor
		BlockLine.BackgroundTransparency = 0.500
		BlockLine.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockLine.BorderSizePixel = 0
		BlockLine.Position = UDim2.new(0.5, 0, 1, 0)
		BlockLine.Size = UDim2.new(1, -26, 0, 1)
		BlockLine.ZIndex = Zindex + 6

		table.insert(Compkiller.Elements.LineColor,{
			Element = BlockLine,
			Property = "BackgroundColor3"
		});

		Frame.Parent = Button
		Frame.AnchorPoint = Vector2.new(0.5, 0.5)
		Frame.BackgroundColor3 = Compkiller.Colors.DropColor
		Frame.BackgroundTransparency = 0.100
		Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Frame.BorderSizePixel = 0
		Frame.Position = UDim2.new(0.5, 0, 0.5, 0)
		Frame.Size = UDim2.new(1, -15, 1, -5)
		Frame.ZIndex = Zindex + 7;

		table.insert(Compkiller.Elements.DropColor,{
			Element = Frame,
			Property = "BackgroundColor3"
		});

		UIStroke.Color = Compkiller.Colors.StrokeColor
		UIStroke.Parent = Frame

		table.insert(Compkiller.Elements.StrokeColor,{
			Element = UIStroke,
			Property = "Color"
		});

		UICorner.CornerRadius = UDim.new(0, 3)
		UICorner.Parent = Frame

		TextLabel.Parent = Frame
		TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		TextLabel.BackgroundTransparency = 1.000
		TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextLabel.BorderSizePixel = 0
		TextLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		TextLabel.Size = UDim2.new(1, 0, 1, 0)
		TextLabel.ZIndex = Zindex + 8
		TextLabel.Font = Enum.Font.GothamMedium
		TextLabel.Text = Config.Name;
		if Config.Icon then
			local icon = Instance.new("ImageLabel")
			icon.BackgroundTransparency = 1
			icon.Size = UDim2.fromOffset(13,13)
			icon.AnchorPoint = Vector2.new(0,0.5)
			icon.Position = UDim2.new(0,6,0.5,0)
			icon.Image = Compkiller:_GetIcon(Config.Icon)
			icon.ImageColor3 = Compkiller.Colors.Highlight
			table.insert(Compkiller.Elements.Highlight,{Element=icon,Property="ImageColor3"})
			icon.ZIndex = TextLabel.ZIndex
			icon.Parent = Frame
			TextLabel.Position = UDim2.new(0.5,9,0.5,0)
			TextLabel.Size = UDim2.new(1,-24,1,0)
			TextLabel.TextTruncate = Enum.TextTruncate.AtEnd
			Signal:Connect(function(open) icon.ImageTransparency = open and 0.1 or 1 end)
		end
		TextLabel.TextColor3 = Compkiller.Colors.SwitchColor
		TextLabel.TextSize = 12.000
		TextLabel.TextStrokeTransparency = 0.900

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = TextLabel,
			Property = 'TextColor3'
		});

		Compkiller:_Hover(Frame,function()
			if Signal:GetValue() then
				Compkiller:_Animation(Frame,TweenInfo.new(0.2),{
					BackgroundTransparency = 0,
					BackgroundColor3 = Compkiller.Colors.MouseEnter
				})
			end;
		end,function()
			if Signal:GetValue() then
				Compkiller:_Animation(Frame,TweenInfo.new(0.2),{
					BackgroundTransparency = 0.1,
					BackgroundColor3 = Compkiller.Colors.DropColor
				})
			end;
		end);

		Compkiller:_Input(Frame,function()
			Config.Callback();
		end);

		local Args = {};

		Args.Signal = Signal:Connect(function(bool)
			if bool then
				Compkiller:_Animation(BlockLine, TweenInfo.new(0.35),{
					BackgroundTransparency = 0.500
				});

				Compkiller:_Animation(Frame, TweenInfo.new(0.35),{
					BackgroundTransparency = 0.1
				});

				Compkiller:_Animation(UIStroke, TweenInfo.new(0.35),{
					Transparency = 0
				});

				Compkiller:_Animation(TextLabel, TweenInfo.new(0.35),{
					TextStrokeTransparency = 0.900,
					TextTransparency = 0
				});

			else
				Compkiller:_Animation(BlockLine, TweenInfo.new(0.35),{
					BackgroundTransparency = 1
				});

				Compkiller:_Animation(Frame, TweenInfo.new(0.35),{
					BackgroundTransparency = 1
				});

				Compkiller:_Animation(UIStroke, TweenInfo.new(0.35),{
					Transparency = 1
				});

				Compkiller:_Animation(TextLabel, TweenInfo.new(0.35),{
					TextStrokeTransparency = 1,
					TextTransparency = 1
				});
			end;
		end);

		function Args:SetText(t)
			Config.Name = t;
			TextLabel.Text = Config.Name;
		end;

		return Args;
	end;

	function Args:AddSlider(Config: Slider)
		Config = Compkiller.__CONFIG(Config , {
			Name = 'Slider',
			Default = 50,
			Min = 0,
			Max = 100,
			Type = "",
			Round = 0,
			Callback = function() end
		});

		Config.Min, Config.Max = tonumber(Config.Min) or 0, tonumber(Config.Max) or 100
		if Config.Min > Config.Max then Config.Min, Config.Max = Config.Max, Config.Min end
		Config.Round = math.clamp(math.floor(tonumber(Config.Round) or 0),0,10)
		local function normalize(n)
			n = tonumber(n)
			if not n or n ~= n then return Config.Min end
			if n <= Config.Min then return Config.Min end
			if n >= Config.Max then return Config.Max end
			return math.clamp(Compkiller:_Rounding(n,Config.Round),Config.Min,Config.Max)
		end
		local function fraction()
			if Config.Min == Config.Max then return 0 end
			return (Config.Default - Config.Min) / (Config.Max - Config.Min)
		end
		Config.Default = normalize(Config.Default)
		local Slider = Instance.new("Frame")
		local BlockText = Instance.new("TextLabel")
		local BlockLine = Instance.new("Frame")
		local SliderBar = Instance.new("Frame")
		local UIStroke = Instance.new("UIStroke")
		local UICorner = Instance.new("UICorner")
		local SliderInput = Instance.new("Frame")
		local UICorner_2 = Instance.new("UICorner")
		local Frame = Instance.new("Frame")
		local UICorner_3 = Instance.new("UICorner")
		local UIScale = Instance.new("UIScale")
		local ValueText = Instance.new("TextLabel")

		Compkiller:_AddDragBlacklist(Slider);

		Slider.Name = Compkiller:_RandomString()
		Slider.Parent = Parent
		Slider.BackgroundTransparency = 1.000
		Slider.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Slider.BorderSizePixel = 0
		Slider.Size = UDim2.new(1, -1, 0, 45)
		Slider.ZIndex = Zindex + 1

		BlockText.Name = Compkiller:_RandomString()
		BlockText.Parent = Slider
		BlockText.BackgroundTransparency = 1.000
		BlockText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockText.BorderSizePixel = 0
		BlockText.Position = UDim2.new(0, 12, 0, 1)
		BlockText.Size = UDim2.new(1, -20, 0, 25)
		BlockText.ZIndex = Zindex + 2
		BlockText.Font = Enum.Font.GothamMedium
		BlockText.Text = Config.Name
		BlockText.TextColor3 = Compkiller.Colors.SwitchColor
		BlockText.TextSize = 14.000
		BlockText.TextTransparency = 0.100
		BlockText.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = BlockText,
			Property = 'TextColor3'
		});

		BlockLine.Name = Compkiller:_RandomString()
		BlockLine.Parent = Slider
		BlockLine.Visible = false
		BlockLine.AnchorPoint = Vector2.new(0.5, 1)
		BlockLine.BackgroundColor3 = Compkiller.Colors.LineColor
		BlockLine.BackgroundTransparency = 0.500
		BlockLine.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockLine.BorderSizePixel = 0
		BlockLine.Position = UDim2.new(0.5, 0, 1, 0)
		BlockLine.Size = UDim2.new(1, -26, 0, 1)
		BlockLine.ZIndex = Zindex + 2

		table.insert(Compkiller.Elements.LineColor,{
			Element = BlockLine,
			Property = "BackgroundColor3"
		});

		SliderBar.Name = Compkiller:_RandomString()
		SliderBar.Parent = Slider
		SliderBar.AnchorPoint = Vector2.new(0.5, 1)
		SliderBar.BackgroundColor3 = Compkiller.Colors.DropColor
		SliderBar.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SliderBar.BorderSizePixel = 0
		SliderBar.ClipsDescendants = true
		SliderBar.Position = UDim2.new(0.5, 0, 1, -9)
		SliderBar.Size = UDim2.new(1, -25, 0, 10)
		SliderBar.ZIndex = Zindex + 3

		table.insert(Compkiller.Elements.DropColor , {
			Element = SliderBar,
			Property = "BackgroundColor3"
		})

		UIStroke.Color = Compkiller.Colors.StrokeColor
		UIStroke.Parent = SliderBar

		table.insert(Compkiller.Elements.StrokeColor,{
			Element = UIStroke,
			Property = "Color"
		});

		UICorner.CornerRadius = UDim.new(0, 6)
		UICorner.Parent = SliderBar

		SliderInput.Name = Compkiller:_RandomString()
		SliderInput.Parent = SliderBar
		SliderInput.AnchorPoint = Vector2.new(0, 0.5)
		SliderInput.BackgroundColor3 = Compkiller.Colors.Highlight
		SliderInput.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SliderInput.BorderSizePixel = 0
		SliderInput.Position = UDim2.new(0, 0, 0.5, 0)
		SliderInput.Size = UDim2.new(fraction(), 0, 1, 0)
		SliderInput.ZIndex = Zindex + 4

		table.insert(Compkiller.Elements.Highlight,{
			Element = SliderInput,
			Property = "BackgroundColor3"
		});

		UICorner_2.CornerRadius = UDim.new(0, 6)
		UICorner_2.Parent = SliderInput

		Frame.Parent = SliderInput
		Frame.AnchorPoint = Vector2.new(1, 0.5)
		Frame.BackgroundColor3 = Compkiller.Colors.SwitchColor
		Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Frame.BorderSizePixel = 0
		Frame.Position = UDim2.new(1, 5, 0.5, 0)
		Frame.Rotation = 45.000
		Frame.Size = UDim2.new(1, 0, 1, 0)
		Frame.SizeConstraint = Enum.SizeConstraint.RelativeYY
		Frame.ZIndex = Zindex + 6

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = Frame,
			Property = 'BackgroundColor3'
		});

		UICorner_3.CornerRadius = UDim.new(3, 0)
		UICorner_3.Parent = Frame

		UIScale.Parent = Frame
		UIScale.Scale = 1.300

		ValueText.Name = Compkiller:_RandomString()
		ValueText.Parent = Slider
		ValueText.BackgroundTransparency = 1.000
		ValueText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueText.BorderSizePixel = 0
		ValueText.Position = UDim2.new(0, 12, 0, 1)
		ValueText.Size = UDim2.new(1, -20, 0, 25)
		ValueText.ZIndex = Zindex + 4
		ValueText.Font = Enum.Font.GothamMedium
		ValueText.Text = tostring(Config.Default)..tostring(Config.Type)
		ValueText.TextColor3 = Compkiller.Colors.SwitchColor
		ValueText.TextSize = 12.000
		ValueText.TextTransparency = 0.750
		ValueText.TextXAlignment = Enum.TextXAlignment.Right

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = ValueText,
			Property = 'TextColor3'
		});

		Compkiller:_Hover(SliderBar,function()
			if Signal:GetValue() then
				Compkiller:_Animation(ValueText,TweenInfo.new(0.2),{
					TextTransparency = 0.2
				})
			end;
		end,function()
			if Signal:GetValue() then
				Compkiller:_Animation(ValueText,TweenInfo.new(0.2),{
					TextTransparency = 0.750
				})
			end;
		end)

		local function setSlider(value, force)
			value = normalize(value)
			if not force and Config.Default == value then return end
			Config.Default = value
			ValueText.Text = tostring(value) .. tostring(Config.Type)
			SliderInput.Size = UDim2.fromScale(fraction(),1)
			Config.Callback(value)
		end
		local pressX,pressWidth
		local function update(input)
			local width = pressWidth or SliderBar.AbsoluteSize.X
			if width <= 0 then return end
			local t = math.clamp((input.Position.X - (pressX or SliderBar.AbsolutePosition.X))/width,0,1)
			setSlider(Config.Min + t * (Config.Max - Config.Min),false)
		end
		trackPointer(SliderBar,function(input)
			pressX,pressWidth = SliderBar.AbsolutePosition.X,SliderBar.AbsoluteSize.X
			update(input)
		end,update)
		local Args = {Flag = Config.Flag}
		function Args:SetValue(value)
			setSlider(value,true)
		end

		Args.Signal = Signal:Connect(function(bool)
			if bool then
				SliderInput.Size = UDim2.fromScale(fraction(),1)
				Compkiller:_Animation(ValueText,Tween,{
					TextTransparency = 0.750
				})

				Compkiller:_Animation(Frame,Tween,{
					BackgroundTransparency = 0
				})

				Compkiller:_Animation(SliderInput,Tween,{
					BackgroundTransparency = 0
				})

				Compkiller:_Animation(UIStroke,Tween,{
					Transparency = 0
				})

				Compkiller:_Animation(SliderBar,Tween,{
					BackgroundTransparency = 0
				})

				Compkiller:_Animation(BlockLine,Tween,{
					BackgroundTransparency = 0.5
				})

				Compkiller:_Animation(BlockText,Tween,{
					TextTransparency = 0.1
				})
			else
				SliderInput.Size = UDim2.fromScale(0,1)

				Compkiller:_Animation(ValueText,Tween,{
					TextTransparency = 1
				})

				Compkiller:_Animation(Frame,Tween,{
					BackgroundTransparency = 1
				})

				Compkiller:_Animation(SliderInput,Tween,{
					BackgroundTransparency = 1
				})

				Compkiller:_Animation(UIStroke,Tween,{
					Transparency = 1
				})

				Compkiller:_Animation(SliderBar,Tween,{
					BackgroundTransparency = 1
				})

				Compkiller:_Animation(BlockLine,Tween,{
					BackgroundTransparency = 1
				})

				Compkiller:_Animation(BlockText,Tween,{
					TextTransparency = 1
				})
			end;
		end);

		function Args:GetValue()
			return Config.Default;
		end;

		if Config.Flag then
			Compkiller.Flags[Config.Flag] = Args;
		end;

		return Args;
	end;

	function Args:AddParagraph(Config, content)
		if type(Config) == "string" then Config = {Title=Config,Content=content or ""} end
		Config = Compkiller.__CONFIG(Config, {
			Title = "Paragraph",
			Content = ""
		});

		local Paragraph = Instance.new("Frame")
		local BlockText = Instance.new("TextLabel")
		local BlockLine = Instance.new("Frame")
		local DescriptionText = Instance.new("TextLabel")

		if Compkiller:_IsMobile() then
			Compkiller:_AddDragBlacklist(Paragraph);
		end;

		Paragraph.Name = Compkiller:_RandomString()
		Paragraph.Parent = Parent
		Paragraph.BackgroundTransparency = 1.000
		Paragraph.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Paragraph.BorderSizePixel = 0
		Paragraph.Size = UDim2.new(1, -1, 0, 40)
		Paragraph.ZIndex = Zindex + 2
		Paragraph.ClipsDescendants = true

		BlockText.Name = Compkiller:_RandomString()
		BlockText.Parent = Paragraph
		BlockText.AnchorPoint = Vector2.new(0, 0.5)
		BlockText.BackgroundTransparency = 1.000
		BlockText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockText.BorderSizePixel = 0
		BlockText.Position = UDim2.new(0, 12, 0, 12)
		BlockText.Size = UDim2.new(1, -20, 0, 25)
		BlockText.ZIndex = Zindex + 3
		BlockText.Font = Enum.Font.GothamMedium
		BlockText.Text = Config.Title
		BlockText.TextColor3 = Compkiller.Colors.SwitchColor
		BlockText.TextSize = 14.000
		BlockText.TextTransparency = 0.300
		BlockText.TextXAlignment = Enum.TextXAlignment.Left
		BlockText.RichText = true

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = BlockText,
			Property = 'TextColor3'
		});

		BlockLine.Name = Compkiller:_RandomString()
		BlockLine.Parent = Paragraph
		BlockLine.Visible = false
		BlockLine.AnchorPoint = Vector2.new(0.5, 1)
		BlockLine.BackgroundColor3 = Compkiller.Colors.LineColor
		BlockLine.BackgroundTransparency = 0.500
		BlockLine.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockLine.BorderSizePixel = 0
		BlockLine.Position = UDim2.new(0.5, 0, 1, 0)
		BlockLine.Size = UDim2.new(1, -26, 0, 1)
		BlockLine.ZIndex = Zindex + 4

		table.insert(Compkiller.Elements.LineColor,{
			Element = BlockLine,
			Property = "BackgroundColor3"
		});

		DescriptionText.RichText = true
		DescriptionText.TextWrapped = true
		DescriptionText.Name = Compkiller:_RandomString()
		DescriptionText.Parent = Paragraph
		DescriptionText.BackgroundTransparency = 1.000
		DescriptionText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		DescriptionText.BorderSizePixel = 0
		DescriptionText.Position = UDim2.new(0, 12, 0, 22)
		DescriptionText.Size = UDim2.new(1, -20, 1, -25)
		DescriptionText.ZIndex = Zindex + 5
		DescriptionText.Font = Enum.Font.GothamMedium
		DescriptionText.Text = Config.Content
		DescriptionText.TextColor3 = Compkiller.Colors.SwitchColor
		DescriptionText.TextSize = 13.000
		DescriptionText.TextTransparency = 0.500
		DescriptionText.TextXAlignment = Enum.TextXAlignment.Left
		DescriptionText.TextYAlignment = Enum.TextYAlignment.Top

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = DescriptionText,
			Property = 'TextColor3'
		});

		local Base = 15;

		local UpdateScale = function()

			if not DescriptionText.Text:byte() then
				local TitleScale = TextService:GetTextSize(BlockText.Text,BlockText.TextSize,BlockText.Font,Vector2.new(math.huge,math.huge));

				Compkiller:_Animation(Paragraph,TweenInfo.new(0.15),{
					Size = UDim2.new(1, -1, 0, TitleScale.Y + Base)
				});
			else
				local TitleScale = TextService:GetTextSize(BlockText.Text,BlockText.TextSize,BlockText.Font,Vector2.new(math.huge,math.huge));
				local ContentScale = TextService:GetTextSize(DescriptionText.Text,DescriptionText.TextSize,DescriptionText.Font,Vector2.new(math.max(40,Paragraph.AbsoluteSize.X-20),100000));

				Compkiller:_Animation(Paragraph,TweenInfo.new(0.15),{
					Size = UDim2.new(1, -1, 0, (TitleScale.Y + ContentScale.Y) + Base)
				});
			end;
		end;

		local lastWidth = Paragraph.AbsoluteSize.X
		Paragraph:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if lastWidth ~= Paragraph.AbsoluteSize.X then
				lastWidth = Paragraph.AbsoluteSize.X
				UpdateScale()
			end
		end)
		UpdateScale();

		local Args = {};

		function Args:SetTitle(title)
			BlockText.Text = title;
			UpdateScale();
		end;

		function Args:SetContent(content)
			DescriptionText.Text = content;
			UpdateScale();
		end;

		Args.Signal = Signal:Connect(function(bool)
			if bool then
				Compkiller:_Animation(BlockText,TweenInfo.new(0.2),{
					TextTransparency = 0.300
				});

				Compkiller:_Animation(DescriptionText,TweenInfo.new(0.2),{
					TextTransparency = 0.500
				});

				Compkiller:_Animation(BlockLine,TweenInfo.new(0.2),{
					BackgroundTransparency = 0.500
				});
			else
				Compkiller:_Animation(BlockText,TweenInfo.new(0.2),{
					TextTransparency = 1
				});

				Compkiller:_Animation(DescriptionText,TweenInfo.new(0.2),{
					TextTransparency = 1
				});

				Compkiller:_Animation(BlockLine,TweenInfo.new(0.2),{
					BackgroundTransparency = 1
				});
			end;
		end);

		return Args;
	end;

	function Args:AddTextBox(Config: TextBoxConfig)
		Config = Compkiller.__CONFIG(Config , {
			Name = "TextBox",
			Default = "",
			Placeholder = "Placeholder",
			Numberic = false,
			Callback = function() end,
		});

		local TextBox = Instance.new("Frame")
		local BlockText = Instance.new("TextLabel")
		local LinkValues = Instance.new("Frame")
		local UIStroke = Instance.new("UIStroke")
		local UICorner = Instance.new("UICorner")
		local TextBox_2 = Instance.new("TextBox")
		local BlockLine = Instance.new("Frame")

		if Compkiller:_IsMobile() then
			Compkiller:_AddDragBlacklist(TextBox);
		end;

		TextBox.Name = Compkiller:_RandomString()
		TextBox.Parent = Parent
		TextBox.BackgroundTransparency = 1.000
		TextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextBox.BorderSizePixel = 0
		TextBox.Size = UDim2.new(1, -1, 0, 30)
		TextBox.ZIndex = Zindex + 1

		BlockText.Name = Compkiller:_RandomString()
		BlockText.Parent = TextBox
		BlockText.AnchorPoint = Vector2.new(0, 0.5)
		BlockText.BackgroundTransparency = 1.000
		BlockText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockText.BorderSizePixel = 0
		BlockText.Position = UDim2.new(0, 12, 0.5, 0)
		BlockText.Size = UDim2.new(1, -20, 0, 25)
		BlockText.ZIndex = Zindex + 2
		BlockText.Font = Enum.Font.GothamMedium
		BlockText.Text = Config.Name
		BlockText.TextColor3 = Compkiller.Colors.SwitchColor
		BlockText.TextSize = 14.000
		BlockText.TextTransparency = 0.300
		BlockText.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor,{
			Element = BlockText,
			Property = "TextColor3"
		})

		LinkValues.Name = Compkiller:_RandomString()
		LinkValues.Parent = TextBox
		LinkValues.AnchorPoint = Vector2.new(1, 0.540000021)
		LinkValues.BackgroundColor3 = Compkiller.Colors.DropColor
		LinkValues.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LinkValues.BorderSizePixel = 0
		LinkValues.Position = UDim2.new(1, -12, 0.5, 0)
		LinkValues.Size = UDim2.new(0, 95, 0, 16)
		LinkValues.ZIndex = Zindex + 3

		table.insert(Compkiller.Elements.DropColor,{
			Element = LinkValues,
			Property = "BackgroundColor3"
		})

		UIStroke.Color = Compkiller.Colors.StrokeColor
		UIStroke.Parent = LinkValues

		table.insert(Compkiller.Elements.StrokeColor,{
			Element = UIStroke,
			Property = "Color"
		})

		UICorner.CornerRadius = UDim.new(0, 3)
		UICorner.Parent = LinkValues

		TextBox_2.Parent = LinkValues
		TextBox_2.AnchorPoint = Vector2.new(0.5, 0.5)
		TextBox_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TextBox_2.BackgroundTransparency = 1.000
		TextBox_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextBox_2.BorderSizePixel = 0
		TextBox_2.ClipsDescendants = true
		TextBox_2.Position = UDim2.new(0.5, 0, 0.5, 0)
		TextBox_2.Size = UDim2.new(1, -5, 1, 0)
		TextBox_2.ZIndex = Zindex + 5
		TextBox_2.ClearTextOnFocus = false
		TextBox_2.Font = Enum.Font.GothamMedium
		TextBox_2.PlaceholderText = Config.Placeholder
		TextBox_2.Text = Config.Default
		TextBox_2.TextColor3 = Compkiller.Colors.SwitchColor
		TextBox_2.TextSize = 11.000

		table.insert(Compkiller.Elements.SwitchColor,{
			Element = TextBox_2,
			Property = "TextColor3"
		})

		BlockLine.Name = Compkiller:_RandomString()
		BlockLine.Parent = TextBox
		BlockLine.Visible = false
		BlockLine.AnchorPoint = Vector2.new(0.5, 1)
		BlockLine.BackgroundColor3 = Compkiller.Colors.LineColor
		BlockLine.BackgroundTransparency = 0.500
		BlockLine.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockLine.BorderSizePixel = 0
		BlockLine.Position = UDim2.new(0.5, 0, 1, 0)
		BlockLine.Size = UDim2.new(1, -26, 0, 1)
		BlockLine.ZIndex = Zindex + 3;

		table.insert(Compkiller.Elements.LineColor,{
			Element = BlockLine,
			Property = "BackgroundColor3"
		})

		local Update = function()
			local scale = TextService:GetTextSize(TextBox_2.Text,TextBox_2.TextSize,TextBox_2.Font,Vector2.new(math.huge,math.huge));
			local Base = TextService:GetTextSize(TextBox_2.PlaceholderText,TextBox_2.TextSize,TextBox_2.Font,Vector2.new(math.huge,math.huge));

			local MainScale = ((scale.X > Base.X) and scale.X) or Base.X;

			Compkiller:_Animation(LinkValues,TweenInfo.new(0.25),{
				Size = UDim2.fromOffset(math.min(MainScale + 7, math.max(25,TextBox.AbsoluteSize.X / 2)) , 16)
			})
		end;

		local parse = function(text)
			if not text then
				return "";
			end;

			if Config.Numeric then
				local out = string.gsub(tostring(text), '[^0-9.]', '')

				if tonumber(out) then
					return tonumber(out);
				end;

				return nil;
			end;

			return text;
		end;

		Update();

		TextBox_2:GetPropertyChangedSignal('Text'):Connect(Update);
		TextBox:GetPropertyChangedSignal('AbsoluteSize'):Connect(Update)

		TextBox_2:GetPropertyChangedSignal('Text'):Connect(function()
			local value = parse(TextBox_2.Text);
			if value == Config.Default then return end

			if value then

				TextBox_2.Text = tostring(value);

				task.spawn(Config.Callback,value);

				Config.Default = value;
			else
				TextBox_2.Text = string.gsub(TextBox_2.Text, '[^0-9.]', '');

				Config.Default = TextBox_2.Text;
			end;
		end);

		local Args = {};

		Args.Flag = Config.Flag;

		function Args:SetValue(Value)
			Config.Default = parse(tostring(Value)) or "";
			TextBox_2.Text = tostring(Config.Default);

			Config.Callback(Config.Default);
		end;

		Args.Signal = Signal:Connect(function(bool)
			if bool then
				Compkiller:_Animation(BlockText,TweenInfo.new(0.2),{
					TextTransparency = 0.3
				});

				Compkiller:_Animation(BlockLine,TweenInfo.new(0.2),{
					BackgroundTransparency = 0.5
				});

				Compkiller:_Animation(UIStroke,TweenInfo.new(0.2),{
					Transparency = 0
				});

				Compkiller:_Animation(LinkValues,TweenInfo.new(0.2),{
					BackgroundTransparency = 0
				});

			else
				Compkiller:_Animation(BlockText,TweenInfo.new(0.2),{
					TextTransparency = 1
				});

				Compkiller:_Animation(BlockLine,TweenInfo.new(0.2),{
					BackgroundTransparency = 1
				});

				Compkiller:_Animation(UIStroke,TweenInfo.new(0.2),{
					Transparency = 1
				});

				Compkiller:_Animation(LinkValues,TweenInfo.new(0.2),{
					BackgroundTransparency = 1
				});

			end;
		end);

		function Args:GetValue()
			return Config.Default;
		end;

		if Config.Flag then
			Compkiller.Flags[Config.Flag] = Args;
		end;

		return Args;
	end;

	function Args:AddDropdown(Config : Dropdown)
		Config = Compkiller.__CONFIG(Config,{
			Name = "Dropdown",
			Default = nil,
			Values = {"Item 1","Item 2","Item 3"},
			Multi = false,
			Callback = function() end;
		});

		local function selected(value)
			if not Config.Multi then return value end
			local list = {}
			value = type(value) == "table" and value or {value}
			for _,item in ipairs(Config.Values) do
				if value[item] == true or table.find(value,item) then table.insert(list,item) end
			end
			return list
		end
		Config.Default = selected(Config.Default)
		local function PrettyDropdownValue(raw)
			if not raw then return "None" end

			local v = raw
			if typeof(raw) == "table" then
				if raw[1] ~= nil then
					v = raw[1]
				end
			end

			v = tostring(v)

			if v == "NIL" or v == "nil" then
				return "None"
			end

			return v
		end

		local DaTabarser = function(value)
			if not value then
				return "None"
			end

			if typeof(value) == "table" then
				local names = {}

				if #value > 0 then
					for _, v in ipairs(value) do
						table.insert(names, PrettyDropdownValue(v))
					end
				else
					for _, item in ipairs(Config.Values) do
						if value[item] == true then
							table.insert(names, PrettyDropdownValue(item))
						end
					end
				end

				if #names == 0 then
					return "None"
				end

				if #names > 2 then
					return names[1] .. ", " .. names[2] .. " +" .. (#names - 2)
				end

				return table.concat(names, ", ")
			end

			return PrettyDropdownValue(value)
		end

		local Dropdown = Instance.new("Frame")
		local BlockText = Instance.new("TextLabel")
		local BlockLine = Instance.new("Frame")
		local LinkValues = Instance.new("Frame")
		local UIListLayout = Instance.new("UIListLayout")
		local ValueItems = Instance.new("Frame")
		local UIStroke = Instance.new("UIStroke")
		local UICorner = Instance.new("UICorner")
		local ValueText = Instance.new("TextLabel")
		local MainButton = Instance.new("ImageButton")

		Dropdown.Name = Compkiller:_RandomString()
		Dropdown.Parent = Parent
		Dropdown.BackgroundTransparency = 1.000
		Dropdown.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Dropdown.BorderSizePixel = 0
		Dropdown.Size = UDim2.new(1, -1, 0, 55)
		Dropdown.ZIndex = Zindex + 2

		BlockText.Name = Compkiller:_RandomString()
		BlockText.Parent = Dropdown
		BlockText.BackgroundTransparency = 1.000
		BlockText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockText.BorderSizePixel = 0
		BlockText.Position = UDim2.new(0, 12, 0, 1)
		BlockText.Size = UDim2.new(1, -20, 0, 25)
		BlockText.ZIndex = Zindex + 3
		BlockText.Font = Enum.Font.GothamMedium
		BlockText.Text = Config.Name
		BlockText.TextColor3 = Compkiller.Colors.SwitchColor
		BlockText.TextSize = 14.000
		BlockText.TextTransparency = 0.100
		BlockText.TextXAlignment = Enum.TextXAlignment.Left

		if not BlockText.Text:byte() then
			Dropdown.Size = UDim2.new(1, -1, 0, 25)
		end;

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = BlockText,
			Property = 'TextColor3'
		});

		BlockLine.Name = Compkiller:_RandomString()
		BlockLine.Parent = Dropdown
		BlockLine.Visible = false
		BlockLine.AnchorPoint = Vector2.new(0.5, 1)
		BlockLine.BackgroundColor3 = Compkiller.Colors.LineColor
		BlockLine.BackgroundTransparency = 0.500
		BlockLine.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockLine.BorderSizePixel = 0
		BlockLine.Position = UDim2.new(0.5, 0, 1, 0)
		BlockLine.Size = UDim2.new(1, -26, 0, 1)
		BlockLine.ZIndex = Zindex + 3

		table.insert(Compkiller.Elements.LineColor,{
			Element = BlockLine,
			Property = "BackgroundColor3"
		});

		LinkValues.Name = Compkiller:_RandomString()
		LinkValues.Parent = Dropdown
		LinkValues.AnchorPoint = Vector2.new(1, 0.540000021)
		LinkValues.BackgroundTransparency = 1.000
		LinkValues.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LinkValues.BorderSizePixel = 0
		LinkValues.Position = UDim2.new(1, -12, 0, 15)
		LinkValues.Size = UDim2.new(1, 0, 0, 18)
		LinkValues.ZIndex = Zindex + 3

		UIListLayout.Parent = LinkValues
		UIListLayout.FillDirection = Enum.FillDirection.Horizontal
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		UIListLayout.Padding = UDim.new(0, 8)

		ValueItems.Name = Compkiller:_RandomString()
		ValueItems.Parent = Dropdown
		ValueItems.AnchorPoint = Vector2.new(0.5, 1)
		ValueItems.BackgroundColor3 = Compkiller.Colors.DropColor
		ValueItems.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueItems.BorderSizePixel = 0
		ValueItems.ClipsDescendants = true
		ValueItems.Position = UDim2.new(0.5, 0, 1, -7)
		ValueItems.Size = UDim2.new(1, -25, 0, 18)
		ValueItems.ZIndex = Zindex + 5
		ValueItems.Visible = true

		table.insert(Compkiller.Elements.DropColor , {
			Element = ValueItems,
			Property = "BackgroundColor3"
		})

		UIStroke.Color = Compkiller.Colors.StrokeColor
		UIStroke.Parent = ValueItems

		table.insert(Compkiller.Elements.StrokeColor,{
			Element = UIStroke,
			Property = "Color"
		});

		UICorner.CornerRadius = UDim.new(0, 3)
		UICorner.Parent = ValueItems

		ValueText.Name = Compkiller:_RandomString()
		ValueText.Parent = ValueItems
		ValueText.AnchorPoint = Vector2.new(0.5, 0.5)
		ValueText.BackgroundTransparency = 1.000
		ValueText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueText.BorderSizePixel = 0
		ValueText.Position = UDim2.new(0.5, 0, 0.5, 0)
		ValueText.Size = UDim2.new(1, -28, 0, 15)
		ValueText.ZIndex = Zindex + 8
		ValueText.TextTruncate = Enum.TextTruncate.AtEnd
		ValueText.Font = Enum.Font.Gotham
		ValueText.Text = DaTabarser(Config.Default)
		ValueText.TextColor3 = Compkiller.Colors.SwitchColor
		ValueText.TextSize = 11.000
		ValueText.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = ValueText,
			Property = 'TextColor3'
		});

		MainButton.Name = Compkiller:_RandomString()
		MainButton.Parent = ValueItems
		MainButton.AnchorPoint = Vector2.new(1, 0.5)
		MainButton.BackgroundTransparency = 1.000
		MainButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainButton.BorderSizePixel = 0
		MainButton.Position = UDim2.new(1, -5, 0.5, 0)
		MainButton.Size = UDim2.new(0, 13, 0, 13)
		MainButton.ZIndex = Zindex + 5
		MainButton.Image = "rbxassetid://10709790948"

		Compkiller:_Hover(ValueItems,function()
			Compkiller:_Animation(ValueItems,TweenInfo.new(0.3),{
				BackgroundColor3 = Compkiller.Colors.MouseEnter
			});
		end,function()
			Compkiller:_Animation(ValueItems,TweenInfo.new(0.3),{
				BackgroundColor3 = Compkiller.Colors.DropColor
			});
		end);

		local pushValue = function()
			ValueText.Text = DaTabarser(Config.Default);

			if Signal:GetValue() then
				ValueText.TextTransparency = 0.6;

				Compkiller:_Animation(ValueText,TweenInfo.new(0.2,Enum.EasingStyle.Quint),{
					TextTransparency = 0
				});
			end;
		end;

		local repi;
		local Button = Compkiller:_Input(ValueItems);

		repi = Compkiller:_LoadDropdown(Button,function(value)
			Config.Default = selected(value);

			repi:SetData(Config.Default,Config.Values,Config.Multi,false);
			repi:SetDefault(Config.Default);

			pushValue();

			Config.Callback(Config.Default);
		end);

		repi.EventOut:Connect(function(v)
			local info = TweenInfo.new(0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out);

			Compkiller:_Animation(MainButton,info,{
				Rotation = v and -180 or 0
			});

			Compkiller:_Animation(UIStroke,info,{
				Color = v and Compkiller.Colors.HighStrokeColor or Compkiller.Colors.StrokeColor
			});
		end)

		repi:SetData(Config.Default,Config.Values,Config.Multi,false);
		repi:Refersh();

		local Args = {};

		Args.Flag = Config.Flag;

		function Args:SetValue(Value)
			Config.Default = selected(Value);

			pushValue();

			repi:SetData(Config.Default,Config.Values,Config.Multi,true);

			Config.Callback(Config.Default)
		end

		function Args:SetValues(v)
			Config.Values = v or {}
			if Config.Multi then
				Config.Default = selected(Config.Default)
			elseif not table.find(Config.Values,Config.Default) then
				Config.Default = Config.Values[1]
			end
			pushValue()
			repi:SetData(Config.Default,Config.Values,Config.Multi,true);
		end;

		Args.Signal = Signal:Connect(function(bool)
			if bool then
				Compkiller:_Animation(BlockText,TweenInfo.new(0.2),{
					TextTransparency = 0.100
				});

				Compkiller:_Animation(BlockLine,TweenInfo.new(0.2),{
					BackgroundTransparency = 0.100
				});

				Compkiller:_Animation(ValueItems,TweenInfo.new(0.2),{
					BackgroundTransparency = 0
				});

				Compkiller:_Animation(UIStroke,TweenInfo.new(0.2),{
					Transparency = 0
				});

				Compkiller:_Animation(ValueText,TweenInfo.new(0.32),{
					TextTransparency = 0
				});

				Compkiller:_Animation(MainButton,TweenInfo.new(0.2),{
					ImageTransparency = 0
				});
			else
				Compkiller:_Animation(BlockText,TweenInfo.new(0.2),{
					TextTransparency = 1
				});

				Compkiller:_Animation(BlockLine,TweenInfo.new(0.2),{
					BackgroundTransparency = 1
				});

				Compkiller:_Animation(ValueItems,TweenInfo.new(0.2),{
					BackgroundTransparency = 1
				});

				Compkiller:_Animation(UIStroke,TweenInfo.new(0.2),{
					Transparency = 1
				});

				Compkiller:_Animation(ValueText,TweenInfo.new(0.2),{
					TextTransparency = 1
				});

				Compkiller:_Animation(MainButton,TweenInfo.new(0.2),{
					ImageTransparency = 1
				});
			end;
		end);

		Args.Link = Compkiller:_LoadOption({
			AddLink = function(self ,Name , Default)
				return Compkiller:_AddLinkValue(Name , Default , LinkValues , LinkValues , {
					Tween = TweenInfo.new(0.2)
				} , Signal);
			end,
			Root = Dropdown
		});

		function Args:GetValue()
			return Config.Default;
		end;

		if Config.Flag then
			Compkiller.Flags[Config.Flag] = Args;
		end;

		return Args;
	end;

	return Args;
end;

function Compkiller:GetTheme()
	return Compkiller.Colors;
end;

function Compkiller:SetTheme(name)
	if name == "Dark Green" then
		Compkiller.Colors = {
			["BGDBColor"] = Color3.new(0.0429964, 0.110345, 0.0727226),
			["BlockBackground"] = Color3.new(0.159287, 0.234483, 0.201811),
			["BlockColor"] = Color3.new(0, 0.137931, 0.0951249),
			["DropColor"] = Color3.new(0, 0.227586, 0.100452),
			["Highlight"] = Color3.new(0.0666667, 0.992157, 0.628343),
			["LineColor"] = Color3.new(0.263258, 0.372414, 0.329504),
			["MouseEnter"] = Color3.new(0, 0.841379, 0.51063),
			["Risky"] = Color3.new(1, 0.398296, 0.152941),
			["StrokeColor"] = Color3.new(0.132342, 0.241379, 0.198517),
			["SwitchColor"] = Color3.new(0.927586, 1, 0.980523),
			["Toggle"] = Color3.new(0, 0.613793, 0.220119),
			HighStrokeColor = Color3.new(0, 0.241379, 0.186445),
		};
	elseif name == "Default" or name == "Monochrome" then
		Compkiller.Colors = table.clone(monochrome)
	elseif name == "Dark Blue" then
		Compkiller.Colors = {
			["BGDBColor"] = Color3.new(0.0393817, 0.0754204, 0.165517),
			["BlockBackground"] = Color3.new(0, 0.0618311, 0.172414),
			["BlockColor"] = Color3.new(0, 0.0172414, 0.103448),
			["DropColor"] = Color3.new(0, 0.0965518, 0.289655),
			["HighStrokeColor"] = Color3.new(0, 0.132604, 0.234483),
			["Highlight"] = Color3.new(0.0666667, 0.781528, 0.992157),
			["LineColor"] = Color3.new(0, 0.110345, 0.275862),
			["MouseEnter"] = Color3.new(0, 0.606896, 1),
			["Risky"] = Color3.new(0.0310345, 0.819572, 1),
			["StrokeColor"] = Color3.new(0, 0.119857, 0.248276),
			["SwitchColor"] = Color3.new(1, 1, 1),
			["Toggle"] = Color3.new(0.054902, 0.463935, 0.835294)
		}
	elseif name == "Purple Rose" then
		Compkiller.Colors = {
			["BGDBColor"] = Color3.new(0.0459068, 0.030321, 0.117241),
			["BlockBackground"] = Color3.new(0.156272, 0.119596, 0.324138),
			["BlockColor"] = Color3.new(0.0948428, 0.0576457, 0.165517),
			["DropColor"] = Color3.new(0.131034, 0, 0.0813317),
			["HighStrokeColor"] = Color3.new(0.136259, 0.101237, 0.296552),
			["Highlight"] = Color3.new(0.992157, 0.0666667, 0.33474),
			["LineColor"] = Color3.new(0.20872, 0.137408, 0.372414),
			["MouseEnter"] = Color3.new(0.365517, 0, 0.120999),
			["Risky"] = Color3.new(1, 0.6086, 0.152941),
			["StrokeColor"] = Color3.new(0.148499, 0.137836, 0.248276),
			["SwitchColor"] = Color3.new(1, 1, 1),
			["Toggle"] = Color3.new(0.835294, 0.054902, 0.248654)
		}
	elseif name == "Skeet" then
		Compkiller.Colors = {
			["BGDBColor"] = Color3.new(0.114578, 0.125191, 0.151724),
			["BlockBackground"] = Color3.new(0.128181, 0.131124, 0.151724),
			["BlockColor"] = Color3.new(0.0732699, 0.0760008, 0.0896552),
			["DropColor"] = Color3.new(0.0809037, 0.0861197, 0.0965517),
			["HighStrokeColor"] = Color3.new(0.119382, 0.1217, 0.137931),
			["Highlight"] = Color3.new(0, 0.634483, 0.0700119),
			["LineColor"] = Color3.new(0.151724, 0.151724, 0.151724),
			["MouseEnter"] = Color3.new(0.134007, 0.141391, 0.158621),
			["Risky"] = Color3.new(0.984314, 1, 0.152941),
			["StrokeColor"] = Color3.new(0.0769798, 0.0790924, 0.0896552),
			["SwitchColor"] = Color3.new(1, 1, 1),
			["Toggle"] = Color3.new(0, 0.324138, 0.10283)
		}
	end;

	Compkiller:RefreshCurrentColor()
end;

function Compkiller:RefreshCurrentColor()
	for i,v in next , Compkiller.Elements.Highlight do
		if v.Element and v.Property then
			v.Element[v.Property] = Compkiller.Colors.Highlight;
		end;
	end;

	for i,v in next , Compkiller.Elements do
		if v.Element and v.Property and v.Element:GetAttribute('Enabled') then
			v.Element[v.Property] = Compkiller.Colors.Highlight;
		end;
	end;

	for i,v in next , Compkiller.Elements.Risky do
		if v.Element and v.Property then
			v.Element[v.Property] = Compkiller.Colors.Risky;
		end;
	end;

	for i,v in next , Compkiller.Elements.BlockColor do
		if v.Element and v.Property then
			v.Element[v.Property] = Compkiller.Colors.BlockColor;
		end;
	end;

	for i,v in next , Compkiller.Elements.BGDBColor do
		if v.Element and v.Property then
			v.Element[v.Property] = Compkiller.Colors.BGDBColor;
		end;
	end;

	for i,v in next , Compkiller.Elements.StrokeColor do
		if v.Element and v.Property then
			v.Element[v.Property] = Compkiller.Colors.StrokeColor;
		end;
	end;

	for i,v in next , Compkiller.Elements.AutoButtons do
		if v.Element and v.Property then
			v.Element[v.Property] = Compkiller.Colors.DropColor;
		end;
	end;

	for i,v in next , Compkiller.Elements.SwitchColor do
		if v.Element and v.Property and v.Element[v.Property] ~= Compkiller.Colors.MouseEnter then
			v.Element[v.Property] = Compkiller.Colors.SwitchColor;
		end;
	end;

	for i,v in next , Compkiller.Elements.BlockBackground do
		if v.Element and v.Property and v.Element[v.Property] then
			v.Element[v.Property] = Compkiller.Colors.BlockBackground;
		end;
	end;

	for i,v in next , Compkiller.Elements.DropColor do
		if v.Element and v.Property then
			v.Element[v.Property] = v.Element:GetAttribute("Enabled") and Compkiller.Colors.Toggle or Compkiller.Colors.DropColor;
		end;
	end;

	for i,v in next , Compkiller.Elements.LineColor do
		if v.Element and v.Property then
			v.Element[v.Property] = Compkiller.Colors.LineColor;
		end;
	end;

	for i,v in next , Compkiller.Elements.HighStrokeColor do
		if v.Element and v.Property then
			v.Element[v.Property] = Compkiller.Colors.HighStrokeColor;
		end;
	end;
end;

function Compkiller:ChangeHighlightColor(NewColor: Color3)
	local H,S,V = NewColor:ToHSV();

	Compkiller.Colors.Highlight = NewColor;
	Compkiller.Colors.Toggle = Color3.fromHSV(H,S,V - 0.2);

	for i,v in next , Compkiller.Elements.Highlight do
		if v.Element and v.Property then
			v.Element[v.Property] = NewColor;
		end;
	end;

	for i,v in next , Compkiller.Elements do
		if v.Element and v.Property and v.Element:GetAttribute('Enabled') then
			v.Element[v.Property] = NewColor;
		end;
	end;
end;

local function createWindow(Config : Window)

	Config = Config or {}

	-- Size = UDim2.fromOffset(w,h) | Vector2.new(w,h) | {w,h}  (Scale kept as alias)
	local function normalizeSize(value)
		local t = typeof(value)
		local size
		if t == "UDim2" then size = value
		elseif t == "Vector2" then size = UDim2.fromOffset(value.X, value.Y)
		elseif t == "table" and tonumber(value[1] or value.X or value.Width) and tonumber(value[2] or value.Y or value.Height) then
			size = UDim2.fromOffset(tonumber(value[1] or value.X or value.Width), tonumber(value[2] or value.Y or value.Height))
		end
		return size
	end

	local requestedSize = normalizeSize(Config.Size) or normalizeSize(Config.Scale)
	Config.Size = nil
	Config.Scale = requestedSize

	if not Config.Scale then
		if Compkiller:_IsMobile() then
			Config.Scale = Compkiller.Scale.Mobile;
		else
			Config.Scale = Compkiller.Scale.Window;
		end;
	end;

	Config = Compkiller.__CONFIG(Config , {
		Name = "COMPKILLER",
		Keybind = "Insert",
		Logo = Compkiller.Logo;
		Scale = Compkiller.Scale.Window,
		TextSize = 15,
		Resizable = true
	});

	local InitialSize = Config.Scale
	local TabHover = Compkiller.__SIGNAL(false);
	local drawerTween = TweenInfo.new(0.45,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	local WindowOpen = Compkiller.__SIGNAL(true);
	local WindowArgs = {
		SelectedTab = nil,
		Tabs = {},
		LastTab = nil,
		IsOpen = true,
		AlwayShowTab = false,
		THREADS = {},
		PerformanceMode = false,
		Notify = Compkiller.newNotify()
	};

	WindowArgs.Username = LocalPlayer.Name;

	if Compkiller:_IsMobile() then
		WindowArgs.AlwayShowTab = true;
	end;

	local CompKiller = Instance.new("ScreenGui")
	local MainFrame = Instance.new("Frame")
	local UICorner = Instance.new("UICorner")
	local UIStroke = Instance.new("UIStroke")
	local TabFrame = Instance.new("Frame")
	local UICorner_2 = Instance.new("UICorner")
	local LineFrame1 = Instance.new("Frame")
	local CompLogo = Instance.new("ImageLabel")
	local WindowLabel = Instance.new("TextLabel")
	local TabButtons = Instance.new("Frame")
	local SelectionFrame = Instance.new("Frame")
	local UICorner_3 = Instance.new("UICorner")
	local TabButtonScrollingFrame = Instance.new("ScrollingFrame")
	local UIListLayout = Instance.new("UIListLayout")
	local Userinfo = Instance.new("Frame")
	local UserProfile = Instance.new("ImageLabel")
	local UICorner_4 = Instance.new("UICorner")
	local UserText = Instance.new("TextLabel")
	local TabMainFrame = Instance.new("Frame")

	UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
		TabButtonScrollingFrame.CanvasSize = UDim2.fromOffset(0,UIListLayout.AbsoluteContentSize.Y/WindowArgs.UIScale.Scale)
	end);

	CompKiller:SetAttribute(INSTANCE_ATTRIBUTE, true);
	CompKiller.Name = "u?name=compkiller_"..Compkiller:_RandomString();
	CompKiller.Parent = PlayerGui;
	CompKiller.ResetOnSpawn = false
	CompKiller.IgnoreGuiInset = true;
	CompKiller.ZIndexBehavior = Enum.ZIndexBehavior.Global;

	Compkiller.ProtectGui(CompKiller);

	WindowArgs.Root = CompKiller;
	WindowArgs.Frame = MainFrame;
	WindowArgs.TabPanel = TabFrame
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = MainFrame
	WindowArgs.UIScale = uiScale

	table.insert(Compkiller.Windows , CompKiller);

	MainFrame.Active = true;
	MainFrame.Name = Compkiller:_RandomString()
	MainFrame.Parent = CompKiller
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BackgroundColor3 = Compkiller.Colors.BGDBColor

	table.insert(Compkiller.Elements.BGDBColor,{
		Element = MainFrame,
		Property = 'BackgroundColor3'
	});

	MainFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	MainFrame.BorderSizePixel = 0
	MainFrame.Position = UDim2.fromScale(0.5,0.5);
	MainFrame.Size = Compkiller.Scale.Window
	MainFrame.ZIndex = 4

	MainFrame:GetPropertyChangedSignal('BackgroundTransparency'):Connect(function()
		if MainFrame.BackgroundTransparency > 0.9 then
			MainFrame.Visible = false;
		else
			MainFrame.Visible = true;
		end;
	end)

	Compkiller:_Animation(MainFrame,TweenInfo.new(1,Enum.EasingStyle.Quint,Enum.EasingDirection.InOut),{
		Size = Config.Scale
	});

	UICorner.CornerRadius = UDim.new(0, 10)
	UICorner.Parent = MainFrame

	UIStroke.Color = Compkiller.Colors.StrokeColor
	UIStroke.Transparency = 0.5
	UIStroke.Thickness = 1
	UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	UIStroke.Parent = MainFrame

	table.insert(Compkiller.Elements.StrokeColor,{
		Element = UIStroke,
		Property = "Color"
	});

	local TabFrameBaseTrans = 0.04;

	TabFrame.Active = true
	TabFrame.Name = Compkiller:_RandomString()
	TabFrame.Parent = MainFrame
	TabFrame.AnchorPoint = Vector2.new(1, 0)
	TabFrame.BackgroundColor3 = Compkiller.Colors.BGDBColor

	table.insert(Compkiller.Elements.BGDBColor,{
		Element = TabFrame,
		Property = 'BackgroundColor3'
	});

	TabFrame.BackgroundTransparency = TabFrameBaseTrans
	TabFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TabFrame.BorderSizePixel = 0
	TabFrame.ClipsDescendants = true
	TabFrame.Position = UDim2.new(0, 25, 0, 0)
	TabFrame.Size = UDim2.new(0, 85, 1, 0)

	UICorner_2.CornerRadius = UDim.new(0, 10)
	UICorner_2.Parent = TabFrame

	LineFrame1.Name = Compkiller:_RandomString()
	LineFrame1.Parent = TabFrame
	LineFrame1.AnchorPoint = Vector2.new(1, 0)
	LineFrame1.BackgroundColor3 = Compkiller.Colors.BGDBColor

	table.insert(Compkiller.Elements.BGDBColor,{
		Element = LineFrame1,
		Property = 'BackgroundColor3'
	});

	LineFrame1.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LineFrame1.BorderSizePixel = 0
	LineFrame1.Position = UDim2.new(1, -5, 0, 0)
	LineFrame1.Size = UDim2.new(0, 20, 1, 0)

	CompLogo.Name = Compkiller:_RandomString()
	CompLogo.Parent = TabFrame
	CompLogo.BackgroundTransparency = 1.000
	CompLogo.BorderColor3 = Color3.fromRGB(0, 0, 0)
	CompLogo.BorderSizePixel = 0
	CompLogo.Position = UDim2.fromOffset(2, 2)
	CompLogo.ScaleType = Enum.ScaleType.Fit
	CompLogo.Size = UDim2.fromOffset(56, 56)
	CompLogo.Image = Config.Logo

	WindowLabel.Name = Compkiller:_RandomString()
	WindowLabel.Parent = TabFrame
	WindowLabel.BackgroundTransparency = 1.000
	WindowLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	WindowLabel.BorderSizePixel = 0
	WindowLabel.Position = UDim2.new(0, 60, 0, 17)
	WindowLabel.Size = UDim2.new(0, 200, 0, 25)
	WindowLabel.Font = Enum.Font.GothamBold
	WindowLabel.Text = Config.Name
	WindowLabel.TextColor3 = Compkiller.Colors.SwitchColor
	WindowLabel.TextSize = Config.TextSize
	WindowLabel.TextXAlignment = Enum.TextXAlignment.Left

	table.insert(Compkiller.Elements.SwitchColor , {
		Element = WindowLabel,
		Property = 'TextColor3'
	});

	TabButtons.Name = Compkiller:_RandomString()
	TabButtons.Parent = TabFrame
	TabButtons.BackgroundTransparency = 1.000
	TabButtons.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TabButtons.BorderSizePixel = 0
	TabButtons.Position = UDim2.new(0, 0, 0, 60)
	TabButtons.Size = UDim2.new(1, -25, 1, -125)

	SelectionFrame.Name = Compkiller:_RandomString()
	SelectionFrame.Parent = TabButtons
	SelectionFrame.AnchorPoint = Vector2.new(1, 0)
	SelectionFrame.BackgroundColor3 = Compkiller.Colors.Highlight
	SelectionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	SelectionFrame.BorderSizePixel = 0
	SelectionFrame.BackgroundTransparency = 1
	SelectionFrame.Position = UDim2.new(1, 0, 0, 0)
	SelectionFrame.Size = UDim2.new(0, 4, 0, 32)

	table.insert(Compkiller.Elements.Highlight,{
		Element = SelectionFrame,
		Property = "BackgroundColor3"
	});

	UICorner_3.CornerRadius = UDim.new(1, 0)
	UICorner_3.Parent = SelectionFrame

	TabButtonScrollingFrame.Name = Compkiller:_RandomString()
	TabButtonScrollingFrame.Parent = TabButtons
	TabButtonScrollingFrame.Active = true
	TabButtonScrollingFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	TabButtonScrollingFrame.BackgroundTransparency = 1.000
	TabButtonScrollingFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TabButtonScrollingFrame.BorderSizePixel = 0
	TabButtonScrollingFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	TabButtonScrollingFrame.Size = UDim2.new(1, -5, 1, -5)
	TabButtonScrollingFrame.BottomImage = ""
	TabButtonScrollingFrame.ScrollBarThickness = 3
	TabButtonScrollingFrame.ScrollBarImageTransparency = 0.5
	TabButtonScrollingFrame.TopImage = ""

	UIListLayout.Parent = TabButtonScrollingFrame
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 4)

	Userinfo.Name = Compkiller:_RandomString()
	Userinfo.Parent = TabFrame
	Userinfo.AnchorPoint = Vector2.new(0, 1)
	Userinfo.BackgroundTransparency = 1.000
	Userinfo.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Userinfo.BorderSizePixel = 0
	Userinfo.Position = UDim2.new(0, 0, 1, 0)
	Userinfo.Size = UDim2.new(1, -25, 0, 60)

	UserProfile.Name = Compkiller:_RandomString()
	UserProfile.Parent = Userinfo
	UserProfile.BackgroundTransparency = 1.000
	UserProfile.BorderColor3 = Color3.fromRGB(0, 0, 0)
	UserProfile.BorderSizePixel = 0
	UserProfile.AnchorPoint = Vector2.new(0.5, 0.5)
	UserProfile.Position = UDim2.new(0, 30, 0.5, 0)
	UserProfile.Size = UDim2.new(0, 35, 0, 35)
	UserProfile.ZIndex = 2
	local avatar = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(LocalPlayer.UserId)
	UserProfile.Image = avatar

	UICorner_4.CornerRadius = UDim.new(1, 0)
	UICorner_4.Parent = UserProfile

	UserText.Name = Compkiller:_RandomString()
	UserText.Parent = Userinfo
	UserText.BackgroundTransparency = 1.000
	UserText.BorderColor3 = Color3.fromRGB(0, 0, 0)
	UserText.BorderSizePixel = 0
	UserText.AnchorPoint = Vector2.new(0, 0.5)
	UserText.Position = UDim2.new(0, 55, 0.5, 0)
	UserText.Size = UDim2.new(1, -60, 0, 20)
	UserText.TextTruncate = Enum.TextTruncate.AtEnd
	UserText.ZIndex = 2
	UserText.Font = Enum.Font.GothamMedium
	UserText.Text = "Username"
	UserText.TextColor3 = Compkiller.Colors.SwitchColor
	UserText.TextSize = 13.000
	UserText.TextXAlignment = Enum.TextXAlignment.Left

	table.insert(Compkiller.Elements.SwitchColor , {
		Element = UserText,
		Property = 'TextColor3'
	});

	TabMainFrame.Name = Compkiller:_RandomString()
	TabMainFrame.Parent = MainFrame
	TabMainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	TabMainFrame.BackgroundTransparency = 1.000
	TabMainFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TabMainFrame.BorderSizePixel = 0
	TabMainFrame.ClipsDescendants = true
	TabMainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	TabMainFrame.Size = UDim2.new(1, 0, 1, 0)
	TabMainFrame.ZIndex = 5

	if Compkiller:_IsMobile() then
		Compkiller:_AddDragBlacklist(TabButtons);
	end;

	local fadeTween = TweenInfo.new(0.18,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
	local MARGIN = 140
	local group, home
	local running = {}
	local windowGeneration = 0

	function WindowArgs:SetSize(NewSize, Animate)
		NewSize = normalizeSize(NewSize)
		if not NewSize then return self end
		Config.Scale = NewSize
		if group then
			home.Size = NewSize
			return self
		end
		if Animate == false then
			MainFrame.Size = NewSize
		else
			Compkiller:_Animation(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = NewSize})
		end
		return self
	end

	function WindowArgs:ResetSize(Animate)
		return self:SetSize(InitialSize, Animate)
	end

	function WindowArgs:GetSize()
		return Config.Scale
	end

	function WindowArgs:ResetPosition()
		if self.CancelDrag then self.CancelDrag() end
		local center = UDim2.fromScale(0.5,0.5)
		if group then
			home.Position = center
			group.Position = center
		else
			MainFrame.Position = center
		end
	end

	local function wrap()
		if group then return end
		if WindowArgs.CancelDrag then WindowArgs.CancelDrag() end
		local size, anchor = MainFrame.AbsoluteSize, MainFrame.AnchorPoint

		MARGIN = math.ceil(math.max(0, MainFrame.AbsolutePosition.X - TabFrame.AbsolutePosition.X)) + 140
		home = {Position = MainFrame.Position, Size = MainFrame.Size, Parent = MainFrame.Parent}

		group = Instance.new("CanvasGroup")
		group.Name = Compkiller:_RandomString()
		group.BackgroundTransparency = 1
		group.BorderSizePixel = 0
		group.AnchorPoint = anchor
		group.Size = UDim2.fromOffset(size.X + MARGIN * 2, size.Y + MARGIN * 2)
		group.Position = home.Position + UDim2.fromOffset((anchor.X * 2 - 1) * MARGIN, (anchor.Y * 2 - 1) * MARGIN)
		group.ZIndex = MainFrame.ZIndex
		group.Parent = home.Parent

		MainFrame.Size = UDim2.fromOffset(size.X/uiScale.Scale, size.Y/uiScale.Scale)
		MainFrame.Position = UDim2.fromOffset(MARGIN + size.X * anchor.X, MARGIN + size.Y * anchor.Y)
		MainFrame.Parent = group

		CompKiller.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	end

	local function unwrap()
		if not group then return end
		MainFrame.Parent = home.Parent
		MainFrame.Size = home.Size
		MainFrame.Position = home.Position
		group:Destroy()
		group = nil
		CompKiller.ZIndexBehavior = Enum.ZIndexBehavior.Global
	end

	WindowOpen:Connect(function(v)
		if not v then
			Compkiller:_CloseOverlays(CompKiller);
		end;

		windowGeneration += 1
		local generation = windowGeneration
		for _, tween in ipairs(running) do tween:Cancel() end
		table.clear(running)

		if WindowArgs.PerformanceMode then
			unwrap()
			MainFrame.Visible = v
			return
		end

		local fresh = group == nil
		wrap()
		MainFrame.Visible = true

		local anchor = group.AnchorPoint
		local rest = home.Position + UDim2.fromOffset((anchor.X * 2 - 1) * MARGIN, (anchor.Y * 2 - 1) * MARGIN)
		local lowered = rest + UDim2.fromOffset(0, 10)
		if v and fresh then
			group.GroupTransparency = 1
			group.Position = lowered
		end

		local fade = Compkiller:_Animation(group, fadeTween, {
			GroupTransparency = v and 0 or 1,
			Position = v and rest or lowered
		})
		table.insert(running, fade)

		task.delay(fadeTween.Time, function()
			if generation ~= windowGeneration or not CompKiller.Parent then return end
			if not v then MainFrame.Visible = false end
			unwrap()
		end)
	end);

	TabHover:Connect(function(value)
		local Style = drawerTween;

		if value then
			Compkiller:_Animation(TabFrame , Style , {
				Size = UDim2.new(0, 185,1, 0)
			});

			Compkiller:_Animation(WindowLabel , Style , {
				Position = UDim2.new(0, 60,0, 17),
				TextTransparency = 0
			});

			Compkiller:_Animation(UserText , Style , {
				Position = UDim2.new(0, 55,0.5, 0),
				TextTransparency = 0.1
			});
		else
			Compkiller:_Animation(TabFrame , Style , {
				Size = UDim2.new(0, 85,1, 0)
			});

			Compkiller:_Animation(WindowLabel , Style , {
				Position = UDim2.new(0, 60 + 25,0, 17),
				TextTransparency = 1
			});

			Compkiller:_Animation(UserText , Style , {
				Position = UDim2.new(0, 55 + 25,0.5, 0),
				TextTransparency = 1
			});
		end;
	end);

	function WindowArgs:DrawCategory(config : Category)
		config = config or {};
		config.Name = config.Name or "Category";

		local Category = Instance.new("Frame")
		local CategoryText = Instance.new("TextLabel")
		local Frame = Instance.new("Frame")
		local UIGradient = Instance.new("UIGradient")

		Category.Name = Compkiller:_RandomString()
		Category.Parent = TabButtonScrollingFrame
		Category.BackgroundTransparency = 1.000
		Category.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Category.BorderSizePixel = 0
		Category.ClipsDescendants = true
		Category.Size = UDim2.new(1, -10, 0, 22)

		if Compkiller:_IsMobile() then
			Compkiller:_AddDragBlacklist(Category);
		end;

		CategoryText.Name = Compkiller:_RandomString()
		CategoryText.Parent = Category
		CategoryText.BackgroundTransparency = 1.000
		CategoryText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		CategoryText.BorderSizePixel = 0
		CategoryText.Position = UDim2.new(0, 5, 0, 8)
		CategoryText.Size = UDim2.new(1, 200, 0, 10)
		CategoryText.Font = Enum.Font.Gotham
		CategoryText.Text = config.Name
		CategoryText.TextColor3 = Compkiller.Colors.SwitchColor
		CategoryText.TextSize = 16.000
		CategoryText.TextTransparency = 0.500
		CategoryText.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = CategoryText,
			Property = 'TextColor3'
		});

		Frame.Parent = Category
		Frame.AnchorPoint = Vector2.new(0.5, 1)
		Frame.BackgroundColor3 = Compkiller.Colors.Highlight
		Frame.BackgroundTransparency = 0.750
		Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Frame.BorderSizePixel = 0
		Frame.Position = UDim2.new(0.5, 0, 1, 0)
		Frame.Size = UDim2.new(1, 0, 0, 1)
		Frame.Visible = false

		table.insert(Compkiller.Elements.DropColor,{
			Element = Frame,
			Property = "BackgroundColor3"
		});

		UIGradient.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0.00, 1.00), NumberSequenceKeypoint.new(0.05, 0.21), NumberSequenceKeypoint.new(0.50, 0.00), NumberSequenceKeypoint.new(0.96, 0.17), NumberSequenceKeypoint.new(1.00, 1.00)}
		UIGradient.Parent = Frame

		local Tween = TweenInfo.new(0.35,Enum.EasingStyle.Quint);

		TabHover:Connect(function(bool)
			if bool then
				Compkiller:_Animation(CategoryText,drawerTween,{
					TextTransparency = 0.500
				});

				Compkiller:_Animation(Frame,drawerTween,{
					BackgroundTransparency = 0.750
				});
			else
				Compkiller:_Animation(CategoryText,drawerTween,{
					TextTransparency = 1
				});

				Compkiller:_Animation(Frame,drawerTween,{
					BackgroundTransparency = 1
				});
			end;
		end);
	end;

	local navTween = TweenInfo.new(0.2,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	local markerFade = TweenInfo.new(0.1)
	local pageTween = TweenInfo.new(0.46,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	local mainDirection, subDirection = 1, 1
	local openingMain = false

	local function bindPage(signal, page, update, kind)
		local home = page.Position
		local motion
		local function route(open, initial)
			if motion then motion:Cancel() motion = nil end
			if not open then page.Visible = false end
			page.Position = home
			if open and not initial and not openingMain then
				local offset = kind == "main" and UDim2.fromOffset(0, -36 * mainDirection)
					or UDim2.fromOffset(38 * subDirection, 0)
				page.Position = home + offset
				motion = Compkiller:_Animation(page,pageTween,{Position=home})
			end
			if update then
				local previous = openingMain
				openingMain = previous or (open and kind == "main")
				update(open)
				openingMain = previous
			end
			page.Visible = open
		end
		signal.Route = route
		route(signal:GetValue(),true)
	end

	local function selectTab(button, signal)
		if not WindowArgs.IsOpen or signal:GetValue() then return end
		Compkiller:_CloseOverlays(CompKiller)
		for _,entry in ipairs(WindowArgs.Tabs) do
			if entry.Remote:GetValue() and entry.Root ~= button then
				local older = entry.Root.LayoutOrder > button.LayoutOrder
				if entry.Root.LayoutOrder == button.LayoutOrder then
					older = entry.Root.AbsolutePosition.Y > button.AbsolutePosition.Y
				end
				mainDirection = older and -1 or 1
			end
		end
		for _,entry in ipairs(WindowArgs.Tabs) do
			if entry.Root ~= button and entry.Remote:GetValue() then entry.Remote:Fire(false) end
		end
		signal:Fire(true)
	end

	function WindowArgs:_OpenFirstPage()
        if #self.Tabs == 2 and self.Tabs[1] == self.SettingsEntry then
            local first = self.Tabs[2]
            selectTab(first.Root, first.Remote)
        end
    end

    function WindowArgs:DrawContainerTab(TabConfig : ContainerTab)
		TabConfig = Compkiller.__CONFIG(TabConfig,{
			Name = "Tab",
			Icon = "eye",
		});

		local Tween = navTween;
		local TabOpenSignal = Compkiller.__SIGNAL(false);

		local TabArgs = {
			__Current = nil,
			Tabs = {}
		};

		local TabButton = Instance.new("Frame")
		local Icon = Instance.new("ImageLabel")
		local TabNameLabel = Instance.new("TextLabel")
		local Highlight = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")

		TabButton.Name = Compkiller:_RandomString()
		TabButton.Parent = TabButtonScrollingFrame
		TabButton.BackgroundTransparency = 1.000
		TabButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabButton.BorderSizePixel = 0
		TabButton.ClipsDescendants = true
		TabButton.Size = UDim2.new(1, -10, 0, 32)
		TabButton.ZIndex = 3

		if Compkiller:_IsMobile() then
			Compkiller:_AddDragBlacklist(TabButton);
		end;

		Icon.Name = Compkiller:_RandomString()
		Icon.Parent = TabButton
		Icon.AnchorPoint = Vector2.new(0, 0.5)
		Icon.BackgroundColor3 = Compkiller.Colors.Highlight
		Icon.BackgroundTransparency = 1.000
		Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Icon.BorderSizePixel = 0
		Icon.Position = UDim2.new(0, 15, 0.5, 0)
		Icon.Size = UDim2.new(0, 22, 0, 22)
		Icon.ZIndex = 3
		Icon.Image = Compkiller:_GetIcon(TabConfig.Icon);
		Icon.ImageColor3 = Compkiller.Colors.Highlight

		table.insert(Compkiller.Elements.Highlight,{
			Element = Icon,
			Property = "ImageColor3"
		});

		TabNameLabel.Name = Compkiller:_RandomString()
		TabNameLabel.Parent = TabButton
		TabNameLabel.AnchorPoint = Vector2.new(0, 0.5)
		TabNameLabel.BackgroundTransparency = 1.000
		TabNameLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabNameLabel.BorderSizePixel = 0
		TabNameLabel.Position = UDim2.new(0, 43, 0.5, 0)
		TabNameLabel.Size = UDim2.new(0, 200, 0, 25)
		TabNameLabel.ZIndex = 3
		TabNameLabel.Font = Enum.Font.GothamMedium
		TabNameLabel.Text = TabConfig.Name;
		TabNameLabel.TextColor3 = Compkiller.Colors.SwitchColor
		TabNameLabel.TextSize = 15.000
		TabNameLabel.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = TabNameLabel,
			Property = 'TextColor3'
		});

		Highlight.Name = Compkiller:_RandomString()
		Highlight.Parent = TabButton
		Highlight.AnchorPoint = Vector2.new(0.5, 0.5)
		Highlight.BackgroundColor3 = Compkiller.Colors.Highlight
		Highlight.BackgroundTransparency = 0.925

		table.insert(Compkiller.Elements.Highlight,{
			Element = Highlight,
			Property = "BackgroundColor3"
		});
		Highlight.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Highlight.BorderSizePixel = 0
		Highlight.Position = UDim2.new(0.5, 0, 0.5, 0)
		Highlight.Size = UDim2.new(1, -17, 1, 0)
		Highlight.ZIndex = 2

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = Highlight

		local ContainerTab = Instance.new("Frame")
		local MainFrame = Instance.new("Frame")
		local Top = Instance.new("Frame")
		local UIListLayout = Instance.new("UIListLayout")

		ContainerTab.Name = Compkiller:_RandomString()
		ContainerTab.Parent = TabMainFrame
		ContainerTab.AnchorPoint = Vector2.new(0.5, 0.5)
		ContainerTab.BackgroundTransparency = 1.000
		ContainerTab.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ContainerTab.BorderSizePixel = 0
		ContainerTab.Position = UDim2.new(0.5, 0, 0.5, 0)
		ContainerTab.Size = UDim2.new(1, -15, 1, -15)
		ContainerTab.ZIndex = 6

		MainFrame.Name = Compkiller:_RandomString()
		MainFrame.Parent = ContainerTab
		MainFrame.AnchorPoint = Vector2.new(0.5, 1)
		MainFrame.BackgroundTransparency = 1.000
		MainFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainFrame.BorderSizePixel = 0
		MainFrame.Position = UDim2.new(0.5, 0, 1, -5)
		MainFrame.Size = UDim2.new(1, 0, 1, -35)
		MainFrame.ZIndex = 6
		MainFrame.ClipsDescendants = true

		Top.Name = Compkiller:_RandomString()
		Top.Parent = ContainerTab
		Top.BackgroundTransparency = 1.000
		Top.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Top.BorderSizePixel = 0
		Top.Size = UDim2.new(1, 0, 0, 25)
		Top.ZIndex = 10

		UIListLayout.Parent = Top
		UIListLayout.FillDirection = Enum.FillDirection.Horizontal
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		UIListLayout.Padding = UDim.new(0, 10)

		local TabOpen = function(bool)
			if bool then
				WindowArgs.SelectedTab = TabButton;

				Compkiller:_Animation(Icon,Tween,{
					ImageTransparency = 0,
				});

				Compkiller:_Animation(TabNameLabel,Tween,{
					TextTransparency = 0
				});

				Compkiller:_Animation(Highlight,Tween,{
					BackgroundTransparency = 0.9
				});

				for i,v in next , TabArgs.Tabs do
					if v == TabArgs.__Current then
						v.Remote:Fire(true);
					end;
				end;
			else
				Compkiller:_Animation(Icon,Tween,{
					ImageTransparency = 0.5
				});

				Compkiller:_Animation(TabNameLabel,Tween,{
					TextTransparency = 0.5
				});

				Compkiller:_Animation(Highlight,Tween,{
					BackgroundTransparency = 1
				});

				for i,v in next , TabArgs.Tabs do
					v.Remote:Fire(false);
				end;
			end;
		end;

		if not WindowArgs.Tabs[1] and WindowArgs.IsOpen then TabOpenSignal:Fire(true) end
		bindPage(TabOpenSignal, ContainerTab, TabOpen, "main")

		table.insert(WindowArgs.Tabs , {
			Root = TabButton,
			Remote = TabOpenSignal
		});

		Compkiller:_Hover(TabButton,function()
			if WindowArgs.SelectedTab ~= TabButton then
				Compkiller:_Animation(Icon,Tween,{
					ImageTransparency = 0.1
				});

				Compkiller:_Animation(TabNameLabel,Tween,{
					TextTransparency = 0.1
				});
			end;
		end , function()
			if WindowArgs.SelectedTab ~= TabButton then
				Compkiller:_Animation(Icon,Tween,{
					ImageTransparency = 0.5
				});

				Compkiller:_Animation(TabNameLabel,Tween,{
					TextTransparency = 0.5
				});
			end;
		end)

		TabHover:Connect(function(bool)
			if bool then
				Compkiller:_Animation(TabButton,drawerTween,{
					Size = UDim2.new(1, -10, 0, 32)
				});

				Compkiller:_Animation(Icon,drawerTween,{
					Position = UDim2.new(0, 15, 0.5, 0),
					Size = UDim2.new(0, 22, 0, 22),
				});

				Compkiller:_Animation(TabNameLabel,drawerTween,{
					Size = UDim2.new(0, 200, 0, 25),
					Position = UDim2.new(0, 43, 0.5, 0)
				});

				Compkiller:_Animation(UICorner,drawerTween,{
					CornerRadius = UDim.new(0, 4)
				});

				Compkiller:_Animation(Highlight,drawerTween,{
					Size = UDim2.new(1, -17, 1, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0)
				});
			else
				Compkiller:_Animation(UICorner,drawerTween,{
					CornerRadius = UDim.new(0, 10)
				});

				Compkiller:_Animation(TabButton,drawerTween,{
					Size = UDim2.new(1, -10, 0, 32)
				});

				Compkiller:_Animation(Icon,drawerTween,{
					Position = UDim2.new(0, 12, 0.5, 0),
					Size = UDim2.new(0, 20, 0, 20),
				});

				Compkiller:_Animation(TabNameLabel,drawerTween,{
					Size = UDim2.new(0, 200, 0, 25),
					Position = UDim2.new(0, 80, 0.5, 0)
				});

				Compkiller:_Animation(Highlight,drawerTween,{
					Size = UDim2.new(1, -10,1, 5),
					Position = UDim2.new(0.5, 0, 0.5, 0)
				});
			end;
		end);

		Compkiller:_Input(TabButton,function() selectTab(TabButton,TabOpenSignal) end)

		local pill = Instance.new("Frame")
		pill.BackgroundColor3 = Compkiller.Colors.BlockColor
		pill.BorderSizePixel = 0
		pill.ClipsDescendants = true
		pill.Visible = false
		pill.ZIndex = 8
		pill.Parent = ContainerTab
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 3)
		corner.Parent = pill
		local stroke = Instance.new("UIStroke")
		stroke.Color = Compkiller.Colors.StrokeColor
		stroke.Parent = pill
		local accent = Instance.new("Frame")
		accent.AnchorPoint = Vector2.new(0.5, 1)
		accent.Position = UDim2.new(0.5, 0, 1, 0)
		accent.Size = UDim2.fromOffset(14, 3)
		accent.BackgroundColor3 = Compkiller.Colors.Highlight
		accent.BorderSizePixel = 0
		accent.ZIndex = 9
		accent.Parent = pill
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(1, 0)
		round.Parent = accent
		table.insert(Compkiller.Elements.BlockColor, {Element=pill, Property="BackgroundColor3"})
		table.insert(Compkiller.Elements.StrokeColor, {Element=stroke, Property="Color"})
		table.insert(Compkiller.Elements.Highlight, {Element=accent, Property="BackgroundColor3"})

		accent.BackgroundTransparency = 1
		TabOpenSignal:Connect(function(visible)
			Compkiller:_Animation(accent,markerFade,{BackgroundTransparency = visible and 0 or 1})
		end)

		local slide
		local function movePill(target, animate)
			local x = 0
			for _,entry in ipairs(TabArgs.Tabs) do
				if entry.Root == target then break end
				x += entry.Root.Size.X.Offset + UIListLayout.Padding.Offset
			end
			local position = UDim2.fromOffset(x, math.round((Top.Size.Y.Offset-target.Size.Y.Offset)/2))
			if slide then slide:Cancel() slide = nil end
			if animate and pill.Visible then
				slide = Compkiller:_Animation(pill, navTween, {Position=position, Size=target.Size})
			else
				pill.Position = position
				pill.Size = target.Size
				pill.Visible = true
			end
		end

		function TabArgs:DrawTab(TabConfig : TabConfig)
			TabConfig = Compkiller.__CONFIG(TabConfig,{
				Name = "Tab",
				Type = "Double",
				EnableScrolling = false,
			});

			local InternalSignal = Compkiller.__SIGNAL(false)
			local Frame = Instance.new("Frame")
			local TextLabel = Instance.new("TextLabel")
			Frame.BackgroundTransparency = 1
			Frame.BorderSizePixel = 0
			Frame.ClipsDescendants = true
			Frame.LayoutOrder = #TabArgs.Tabs + 1
			Frame.ZIndex = 10
			Frame.Parent = Top

			TextLabel.Parent = Frame
			TextLabel.AnchorPoint = Vector2.new(0, 0.5)
			TextLabel.BackgroundTransparency = 1.000
			TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
			TextLabel.BorderSizePixel = 0
			TextLabel.Position = UDim2.new(0, 10, 0.5, 0)
			TextLabel.Size = UDim2.new(0, 200, 0, 20)
			TextLabel.ZIndex = 12
			TextLabel.Font = Enum.Font.GothamMedium
			TextLabel.Text = TabConfig.Name
			if TabConfig.Icon then
				local icon = Instance.new("ImageLabel")
				icon.Size = UDim2.fromOffset(13,13)
				icon.BackgroundTransparency = 1
				icon.AnchorPoint = Vector2.new(0,0.5)
				icon.Position = UDim2.new(0,9,0.5,0)
				icon.Image = Compkiller:_GetIcon(TabConfig.Icon)
				icon.ZIndex = TextLabel.ZIndex
				icon.Parent = Frame
				TextLabel.Position = UDim2.new(0,27,0.5,0)
				TextLabel:GetPropertyChangedSignal("TextTransparency"):Connect(function()
					icon.ImageTransparency = TextLabel.TextTransparency
				end)
			end
			TextLabel.TextColor3 = Compkiller.Colors.SwitchColor
			TextLabel.TextSize = 13.000
			TextLabel.TextXAlignment = Enum.TextXAlignment.Left

			table.insert(Compkiller.Elements.SwitchColor , {
				Element = TextLabel,
				Property = 'TextColor3'
			});

			local UpdateScale = function()
				local scale = TextService:GetTextSize(TextLabel.Text,TextLabel.TextSize,TextLabel.Font,Vector2.new(math.huge,math.huge));

				Frame.Size = UDim2.new(0, scale.X + (TabConfig.Icon and 36 or 19), 0, 26)
			end;

			UpdateScale()

			local function ToggleUI(active)
				Compkiller:_Animation(TextLabel,navTween,{TextTransparency = active and 0 or 0.5})
			end

			local Id = {
				Root = Frame,
				Remote = InternalSignal
			};

			InternalSignal:Connect(ToggleUI)

			if not TabArgs.Tabs[1] then
				TabArgs.__Current = Id;
				movePill(Frame, false)

				InternalSignal:Fire(TabOpenSignal:GetValue())
			end;

			table.insert(TabArgs.Tabs,Id)

			Compkiller:_Input(Frame,function()
				if not TabOpenSignal:GetValue() or TabArgs.__Current == Id then return end
				Compkiller:_CloseOverlays(CompKiller)
				local previous = TabArgs.__Current
				subDirection = (table.find(TabArgs.Tabs, previous) or 0) < (table.find(TabArgs.Tabs, Id) or 0) and 1 or -1
				if previous then previous.Remote:Fire(false) end
				TabArgs.__Current = Id
				movePill(Frame, true)
				InternalSignal:Fire(true)
			end)

			return WindowArgs:DrawTab(TabConfig , {
				ID = Id,
				Highlight = accent,
				Signal = InternalSignal,
				Parent = MainFrame
			});
		end;

		return TabArgs;
	end;

	function WindowArgs:AddUnbind(UilistLayout: UIListLayout , Scrolling)

		local upd = function()
			Scrolling.ScrollingEnabled = true
			UilistLayout.VerticalFlex = Enum.UIFlexAlignment.None;
			Scrolling.CanvasSize = UDim2.fromOffset(0,UilistLayout.AbsoluteContentSize.Y/uiScale.Scale + 5)
		end;

		upd()
		return UilistLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(upd)
	end

	function WindowArgs:DrawConfig(Configuration : TabConfigManager , Internal)
		Configuration = Compkiller.__CONFIG(Configuration,{
			Name = "Config",
			Icon = "folder",
			Config = nil
		});

		Configuration.Config = Configuration.Config or Compkiller:ConfigManager({})
		local TabOpenSignal = Compkiller.__SIGNAL(false);
		local TabArgs = {};

		local TabButton = Instance.new("Frame")
		local Icon = Instance.new("ImageLabel")
		local TabNameLabel = Instance.new("TextLabel")
		local Highlight = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")

		if Compkiller:_IsMobile() then
			Compkiller:_AddDragBlacklist(TabButton);
		end;

		TabButton.Name = Compkiller:_RandomString()
		TabButton.Parent = TabButtonScrollingFrame
		TabButton.BackgroundTransparency = 1.000
		TabButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabButton.BorderSizePixel = 0
		TabButton.ClipsDescendants = true
		TabButton.Size = UDim2.new(1, -10, 0, 32)
		TabButton.ZIndex = 3

		Icon.Name = Compkiller:_RandomString()
		Icon.Parent = TabButton
		Icon.AnchorPoint = Vector2.new(0, 0.5)
		Icon.BackgroundColor3 = Compkiller.Colors.Highlight
		Icon.BackgroundTransparency = 1.000
		Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Icon.BorderSizePixel = 0
		Icon.Position = UDim2.new(0, 15, 0.5, 0)
		Icon.Size = UDim2.new(0, 22, 0, 22)
		Icon.ZIndex = 3
		Icon.Image = Compkiller:_GetIcon(Configuration.Icon);
		Icon.ImageColor3 = Compkiller.Colors.Highlight

		table.insert(Compkiller.Elements.Highlight,{
			Element = Icon,
			Property = "ImageColor3"
		});

		TabNameLabel.Name = Compkiller:_RandomString()
		TabNameLabel.Parent = TabButton
		TabNameLabel.AnchorPoint = Vector2.new(0, 0.5)
		TabNameLabel.BackgroundTransparency = 1.000
		TabNameLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabNameLabel.BorderSizePixel = 0
		TabNameLabel.Position = UDim2.new(0, 43, 0.5, 0)
		TabNameLabel.Size = UDim2.new(0, 200, 0, 25)
		TabNameLabel.ZIndex = 3
		TabNameLabel.Font = Enum.Font.GothamMedium
		TabNameLabel.Text = Configuration.Name;
		TabNameLabel.TextColor3 = Compkiller.Colors.SwitchColor
		TabNameLabel.TextSize = 15.000
		TabNameLabel.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = TabNameLabel,
			Property = 'TextColor3'
		});

		Highlight.Name = Compkiller:_RandomString()
		Highlight.Parent = TabButton
		Highlight.AnchorPoint = Vector2.new(0.5, 0.5)
		Highlight.BackgroundColor3 = Color3.fromRGB(161, 161, 161)
		Highlight.BackgroundTransparency = 0.925
		Highlight.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Highlight.BorderSizePixel = 0
		Highlight.Position = UDim2.new(0.5, 0, 0.5, 0)
		Highlight.Size = UDim2.new(1, -17, 1, 0)
		Highlight.ZIndex = 2

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = Highlight

		local TabConfig = Instance.new("Frame")
		local ConfigList = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local UIStroke = Instance.new("UIStroke")
		local Header = Instance.new("Frame")
		local SectionText = Instance.new("TextLabel")
		local SectionClose = Instance.new("ImageLabel")
		local ScrollingFrame = Instance.new("ScrollingFrame")
		local UIListLayout = Instance.new("UIListLayout")
		local Space = Instance.new("Frame")
		local AddConfig = Instance.new("Frame")
		local UICorner_2 = Instance.new("UICorner")
		local UIStroke_2 = Instance.new("UIStroke")
		local Header_2 = Instance.new("Frame")
		local SectionText_2 = Instance.new("TextLabel")
		local SectionClose_2 = Instance.new("ImageLabel")
		local Frame = Instance.new("Frame")
		local UIStroke_3 = Instance.new("UIStroke")
		local UICorner_3 = Instance.new("UICorner")
		local TextBox = Instance.new("TextBox")
		local Button = Instance.new("Frame")
		local BlockLine = Instance.new("Frame")
		local Frame_2 = Instance.new("Frame")
		local UIStroke_4 = Instance.new("UIStroke")
		local UICorner_4 = Instance.new("UICorner")
		local TextLabel = Instance.new("TextLabel")

		TabConfig.Name = Compkiller:_RandomString()
		TabConfig.Parent = TabMainFrame
		TabConfig.AnchorPoint = Vector2.new(0.5, 0.5)
		TabConfig.BackgroundTransparency = 1.000
		TabConfig.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabConfig.BorderSizePixel = 0
		TabConfig.Position = UDim2.new(0.5, 0, 0.5, 0)
		TabConfig.Size = UDim2.new(1, 0, 1, 0)
		TabConfig.ZIndex = 6

		ConfigList.Name = Compkiller:_RandomString()
		ConfigList.Parent = TabConfig
		ConfigList.AnchorPoint = Vector2.new(0.5, 0)
		ConfigList.BackgroundColor3 = Compkiller.Colors.BlockColor

		table.insert(Compkiller.Elements.BlockColor , {
			Element = ConfigList,
			Property = "BackgroundColor3"
		});

		ConfigList.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ConfigList.BorderSizePixel = 0
		ConfigList.Position = UDim2.new(0.5, 0, 0, 5)
		ConfigList.Size = UDim2.new(1, -10, 1, -110)
		ConfigList.ZIndex = 9

		UICorner.CornerRadius = UDim.new(0, 6)
		UICorner.Parent = ConfigList

		UIStroke.Color = Compkiller.Colors.StrokeColor
		UIStroke.Parent = ConfigList

		table.insert(Compkiller.Elements.StrokeColor,{
			Element = UIStroke,
			Property = "Color"
		});

		Header.Name = Compkiller:_RandomString()
		Header.Parent = ConfigList
		Header.BackgroundTransparency = 1.000
		Header.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Header.BorderSizePixel = 0
		Header.Size = UDim2.new(1, 0, 0, 35)
		Header.ZIndex = 9

		SectionText.Name = Compkiller:_RandomString()
		SectionText.Parent = Header
		SectionText.AnchorPoint = Vector2.new(0, 0.5)
		SectionText.BackgroundTransparency = 1.000
		SectionText.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SectionText.BorderSizePixel = 0
		SectionText.Position = UDim2.new(0, 12, 0.5, 0)
		SectionText.Size = UDim2.new(0, 200, 0, 25)
		SectionText.ZIndex = 10
		SectionText.Font = Enum.Font.GothamMedium
		SectionText.Text = "Config List"
		SectionText.TextColor3 = Compkiller.Colors.SwitchColor
		SectionText.TextSize = 14.000
		SectionText.TextTransparency = 0.500
		SectionText.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = SectionText,
			Property = 'TextColor3'
		});

		SectionClose.Name = Compkiller:_RandomString()
		SectionClose.Parent = Header
		SectionClose.AnchorPoint = Vector2.new(1, 0.5)
		SectionClose.BackgroundTransparency = 1.000
		SectionClose.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SectionClose.BorderSizePixel = 0
		SectionClose.Position = UDim2.new(1, -12, 0.5, 0)
		SectionClose.Size = UDim2.new(0, 17, 0, 17)
		SectionClose.ZIndex = 10
		SectionClose.Image = "rbxassetid://10709790948"
		SectionClose.ImageTransparency = 0.500

		ScrollingFrame.Parent = ConfigList
		ScrollingFrame.Active = true
		ScrollingFrame.AnchorPoint = Vector2.new(0.5, 0)
		ScrollingFrame.BackgroundTransparency = 1.000
		ScrollingFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ScrollingFrame.BorderSizePixel = 0
		ScrollingFrame.Position = UDim2.new(0.5, 0, 0, 35)
		ScrollingFrame.Size = UDim2.new(1, -10, 1, -45)
		ScrollingFrame.ZIndex = 12
		ScrollingFrame.ScrollBarThickness = 0

		UIListLayout.Parent = ScrollingFrame
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.Padding = UDim.new(0, 7)

		Space.Name = Compkiller:_RandomString()
		Space.Parent = ScrollingFrame
		Space.BackgroundTransparency = 1.000
		Space.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Space.BorderSizePixel = 0

		AddConfig.Name = Compkiller:_RandomString()
		AddConfig.Parent = TabConfig
		AddConfig.AnchorPoint = Vector2.new(0.5, 1)
		AddConfig.BackgroundColor3 = Compkiller.Colors.BlockColor

		table.insert(Compkiller.Elements.BlockColor , {
			Element = AddConfig,
			Property = "BackgroundColor3"
		});

		AddConfig.BorderColor3 = Color3.fromRGB(0, 0, 0)
		AddConfig.BorderSizePixel = 0
		AddConfig.Position = UDim2.new(0.5, 0, 1, -5)
		AddConfig.Size = UDim2.new(1, -10, 0, 95)
		AddConfig.ZIndex = 9

		UICorner_2.CornerRadius = UDim.new(0, 6)
		UICorner_2.Parent = AddConfig

		UIStroke_2.Color = Compkiller.Colors.StrokeColor
		UIStroke_2.Parent = AddConfig

		table.insert(Compkiller.Elements.StrokeColor,{
			Element = UIStroke_2,
			Property = "Color"
		});

		Header_2.Name = Compkiller:_RandomString()
		Header_2.Parent = AddConfig
		Header_2.BackgroundTransparency = 1.000
		Header_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Header_2.BorderSizePixel = 0
		Header_2.Size = UDim2.new(1, 0, 0, 35)
		Header_2.ZIndex = 9

		SectionText_2.Name = Compkiller:_RandomString()
		SectionText_2.Parent = Header_2
		SectionText_2.AnchorPoint = Vector2.new(0, 0.5)
		SectionText_2.BackgroundTransparency = 1.000
		SectionText_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SectionText_2.BorderSizePixel = 0
		SectionText_2.Position = UDim2.new(0, 12, 0.5, 0)
		SectionText_2.Size = UDim2.new(0, 200, 0, 25)
		SectionText_2.ZIndex = 10
		SectionText_2.Font = Enum.Font.GothamMedium
		SectionText_2.Text = "Add Config"
		SectionText_2.TextColor3 = Compkiller.Colors.SwitchColor
		SectionText_2.TextSize = 14.000
		SectionText_2.TextTransparency = 0.500
		SectionText_2.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = SectionText_2,
			Property = 'TextColor3'
		});

		SectionClose_2.Name = Compkiller:_RandomString()
		SectionClose_2.Parent = Header_2
		SectionClose_2.AnchorPoint = Vector2.new(1, 0.5)
		SectionClose_2.BackgroundTransparency = 1.000
		SectionClose_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SectionClose_2.BorderSizePixel = 0
		SectionClose_2.Position = UDim2.new(1, -12, 0.5, 0)
		SectionClose_2.Size = UDim2.new(0, 17, 0, 17)
		SectionClose_2.ZIndex = 10
		SectionClose_2.Image = "rbxassetid://10709790948"
		SectionClose_2.ImageTransparency = 0.500

		Frame.Parent = AddConfig
		Frame.AnchorPoint = Vector2.new(0.5, 0)
		Frame.BackgroundColor3 = Compkiller.Colors.BlockColor

		table.insert(Compkiller.Elements.BlockColor , {
			Element = Frame,
			Property = "BackgroundColor3"
		});

		Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Frame.BorderSizePixel = 0
		Frame.Position = UDim2.new(0.5, 0, 0, 35)
		Frame.Size = UDim2.new(1, -20, 0, 20)
		Frame.ZIndex = 15

		UIStroke_3.Color = Compkiller.Colors.StrokeColor
		UIStroke_3.Parent = Frame

		table.insert(Compkiller.Elements.StrokeColor,{
			Element = UIStroke_3,
			Property = "Color"
		});

		UICorner_3.CornerRadius = UDim.new(0, 4)
		UICorner_3.Parent = Frame

		TextBox.Parent = Frame
		TextBox.AnchorPoint = Vector2.new(0.5, 0.5)
		TextBox.BackgroundTransparency = 1.000
		TextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextBox.BorderSizePixel = 0
		TextBox.Position = UDim2.new(0.5, 0, 0.5, 0)
		TextBox.Size = UDim2.new(1, -15, 1, -2)
		TextBox.ZIndex = 15
		TextBox.ClearTextOnFocus = false
		TextBox.Font = Enum.Font.GothamMedium
		TextBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
		TextBox.PlaceholderText = "Config Name..."
		TextBox.Text = ""
		TextBox.TextColor3 = Compkiller.Colors.SwitchColor
		TextBox.TextSize = 12.000
		TextBox.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = TextBox,
			Property = 'TextColor3'
		});

		Button.Name = Compkiller:_RandomString()
		Button.Parent = AddConfig
		Button.AnchorPoint = Vector2.new(0.5, 1)
		Button.BackgroundColor3 = Compkiller.Colors.SwitchColor
		Button.BackgroundTransparency = 1.000
		Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Button.BorderSizePixel = 0
		Button.Position = UDim2.new(0.5, 0, 1, -10)
		Button.Size = UDim2.new(1, -7, 0, 25)
		Button.ZIndex = 10

		BlockLine.Name = Compkiller:_RandomString()
		BlockLine.Parent = AddConfig
		BlockLine.Visible = false
		BlockLine.AnchorPoint = Vector2.new(0.5, 1)
		BlockLine.BackgroundColor3 = Compkiller.Colors.LineColor
		BlockLine.BackgroundTransparency = 0.500
		BlockLine.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlockLine.BorderSizePixel = 0
		BlockLine.Position = UDim2.new(0.5, 0, 0.5, 12)
		BlockLine.Size = UDim2.new(1, -26, 0, 1)
		BlockLine.ZIndex = 12

		table.insert(Compkiller.Elements.LineColor,{
			Element = BlockLine,
			Property = "BackgroundColor3"
		});

		Frame_2.Parent = Button
		Frame_2.AnchorPoint = Vector2.new(0.5, 0.5)
		Frame_2.BackgroundColor3 = Compkiller.Colors.DropColor
		Frame_2.BackgroundTransparency = 0.100
		Frame_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Frame_2.BorderSizePixel = 0
		Frame_2.Position = UDim2.new(0.5, 0, 0.5, 0)
		Frame_2.Size = UDim2.new(1, -15, 1, -5)
		Frame_2.ZIndex = 9

		table.insert(Compkiller.Elements.DropColor,{
			Element = Frame_2,
			Property = "BackgroundColor3"
		});

		UIStroke_4.Color = Compkiller.Colors.StrokeColor
		UIStroke_4.Parent = Frame_2

		table.insert(Compkiller.Elements.StrokeColor,{
			Element = UIStroke_4,
			Property = "Color"
		});

		UICorner_4.CornerRadius = UDim.new(0, 3)
		UICorner_4.Parent = Frame_2

		TextLabel.Parent = Frame_2
		TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		TextLabel.BackgroundTransparency = 1.000
		TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextLabel.BorderSizePixel = 0
		TextLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		TextLabel.Size = UDim2.new(1, 0, 1, 0)
		TextLabel.ZIndex = 10
		TextLabel.Font = Enum.Font.GothamMedium
		TextLabel.Text = "Add Config"
		TextLabel.TextColor3 = Compkiller.Colors.SwitchColor
		TextLabel.TextSize = 12.000
		TextLabel.TextStrokeTransparency = 0.900

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = TextLabel,
			Property = 'TextColor3'
		});

		local Tween = navTween;

		local TabOpen = function(bool)
			if bool then

				WindowArgs.SelectedTab = TabButton;

				Compkiller:_Animation(Icon,Tween,{
					ImageTransparency = 0,
				});

				Compkiller:_Animation(TabNameLabel,Tween,{
					TextTransparency = 0
				});

				Compkiller:_Animation(Highlight,Tween,{
					BackgroundTransparency = 0.925
				});

				Compkiller:_Animation(ConfigList,Tween,{
					BackgroundTransparency = 0,
				});

				Compkiller:_Animation(AddConfig,Tween,{
					BackgroundTransparency = 0,
				});

				Compkiller:_Animation(UIStroke_4,Tween,{
					Transparency = 0,
				});

				Compkiller:_Animation(UIStroke_3,Tween,{
					Transparency = 0,
				});

				Compkiller:_Animation(UIStroke_2,Tween,{
					Transparency = 0,
				});

				Compkiller:_Animation(UIStroke,Tween,{
					Transparency = 0,
				});

				Compkiller:_Animation(SectionText,Tween,{
					TextTransparency = 0.5
				});

				Compkiller:_Animation(TextLabel,Tween,{
					TextTransparency = 0,
					TextStrokeTransparency = 0.9
				});

				Compkiller:_Animation(Frame_2,Tween,{
					BackgroundTransparency = 0.1,
				});

				Compkiller:_Animation(BlockLine,Tween,{
					BackgroundTransparency = 0.5,
				});

				Compkiller:_Animation(Frame,Tween,{
					BackgroundTransparency = 0,
				});

				Compkiller:_Animation(SectionText_2,Tween,{
					TextTransparency = 0.5
				});

				Compkiller:_Animation(TextBox,Tween,{
					TextTransparency = 0
				});

				Compkiller:_Animation(SectionClose,Tween,{
					ImageTransparency = 0.5,
				});

				Compkiller:_Animation(SectionClose_2,Tween,{
					ImageTransparency = 0.5,
				});
			else

				Compkiller:_Animation(Icon,Tween,{
					ImageTransparency = 0.5
				});

				Compkiller:_Animation(TabNameLabel,Tween,{
					TextTransparency = 0.5
				});

				Compkiller:_Animation(Highlight,Tween,{
					BackgroundTransparency = 1
				});

				Compkiller:_Animation(ConfigList,Tween,{
					BackgroundTransparency = 1,
				});

				Compkiller:_Animation(AddConfig,Tween,{
					BackgroundTransparency = 1,
				});

				Compkiller:_Animation(UIStroke_4,Tween,{
					Transparency = 1,
				});

				Compkiller:_Animation(UIStroke_3,Tween,{
					Transparency = 1,
				});

				Compkiller:_Animation(UIStroke_2,Tween,{
					Transparency = 1,
				});

				Compkiller:_Animation(UIStroke,Tween,{
					Transparency = 1,
				});

				Compkiller:_Animation(SectionText,Tween,{
					TextTransparency = 1
				});

				Compkiller:_Animation(TextLabel,Tween,{
					TextTransparency = 1,
					TextStrokeTransparency = 1
				});

				Compkiller:_Animation(Frame_2,Tween,{
					BackgroundTransparency = 1,
				});

				Compkiller:_Animation(BlockLine,Tween,{
					BackgroundTransparency = 1,
				});

				Compkiller:_Animation(Frame,Tween,{
					BackgroundTransparency = 1,
				});

				Compkiller:_Animation(SectionText_2,Tween,{
					TextTransparency = 1
				});

				Compkiller:_Animation(TextBox,Tween,{
					TextTransparency = 1
				});

				Compkiller:_Animation(SectionClose,Tween,{
					ImageTransparency = 1,
				});

				Compkiller:_Animation(SectionClose_2,Tween,{
					ImageTransparency = 1,
				});
			end;
		end;

		if not WindowArgs.Tabs[1] and WindowArgs.IsOpen then TabOpenSignal:Fire(true) end
		bindPage(TabOpenSignal, TabConfig, TabOpen, "main")

		table.insert(WindowArgs.Tabs , {
			Root = TabButton,
			Remote = TabOpenSignal
		});

		Compkiller:_Hover(TabButton,function()
			if WindowArgs.SelectedTab ~= TabButton then
				Compkiller:_Animation(Icon,Tween,{
					ImageTransparency = 0.1
				});

				Compkiller:_Animation(TabNameLabel,Tween,{
					TextTransparency = 0.1
				});
			end;
		end , function()
			if WindowArgs.SelectedTab ~= TabButton then
				Compkiller:_Animation(Icon,Tween,{
					ImageTransparency = 0.5
				});

				Compkiller:_Animation(TabNameLabel,Tween,{
					TextTransparency = 0.5
				});
			end;
		end)

		TabHover:Connect(function(bool)
			if bool then
				Compkiller:_Animation(TabButton,drawerTween,{
					Size = UDim2.new(1, -10, 0, 32)
				});

				Compkiller:_Animation(Icon,drawerTween,{
					Position = UDim2.new(0, 15, 0.5, 0),
					Size = UDim2.new(0, 22, 0, 22),
				});

				Compkiller:_Animation(TabNameLabel,drawerTween,{
					Size = UDim2.new(0, 200, 0, 25),
					Position = UDim2.new(0, 43, 0.5, 0)
				});

				Compkiller:_Animation(UICorner,drawerTween,{
					CornerRadius = UDim.new(0, 4)
				});

				Compkiller:_Animation(Highlight,drawerTween,{
					Size = UDim2.new(1, -17, 1, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0)
				});
			else
				Compkiller:_Animation(UICorner,drawerTween,{
					CornerRadius = UDim.new(0, 10)
				});

				Compkiller:_Animation(TabButton,drawerTween,{
					Size = UDim2.new(1, -10, 0, 32)
				});

				Compkiller:_Animation(Icon,drawerTween,{
					Position = UDim2.new(0, 12, 0.5, 0),
					Size = UDim2.new(0, 20, 0, 20),
				});

				Compkiller:_Animation(TabNameLabel,drawerTween,{
					Size = UDim2.new(0, 200, 0, 25),
					Position = UDim2.new(0, 80, 0.5, 0)
				});

				Compkiller:_Animation(Highlight,drawerTween,{
					Size = UDim2.new(1, -10,1, 5),
					Position = UDim2.new(0.5, 0, 0.5, 0)
				});
			end;
		end);

		Compkiller:_Input(TabButton,function() selectTab(TabButton,TabOpenSignal) end)

		function TabArgs:_DrawConfig()
			local ConfigButton = {};

			local ConfigBlock = Instance.new("Frame")
			local ConfigText = Instance.new("TextLabel")
			local LinkValues = Instance.new("Frame")
			local UIListLayout = Instance.new("UIListLayout")
			local SaveButton = Instance.new("Frame")
			local Frame = Instance.new("Frame")
			local UIStroke = Instance.new("UIStroke")
			local UICorner = Instance.new("UICorner")
			local TextLabel = Instance.new("TextLabel")
			local Icon = Instance.new("ImageLabel")
			local LoadButton = Instance.new("Frame")
			local Frame_2 = Instance.new("Frame")
			local UIStroke_2 = Instance.new("UIStroke")
			local UICorner_2 = Instance.new("UICorner")
			local TextLabel_2 = Instance.new("TextLabel")
			local Icon_2 = Instance.new("ImageLabel")
			local AutoButton = Instance.new("Frame")
			local AutoFrame = Instance.new("Frame")
			local AutoStroke = Instance.new("UIStroke")
			local AutoCorner = Instance.new("UICorner")
			local AutoText = Instance.new("TextLabel")
			local AutoIcon = Instance.new("ImageLabel")
			local UIStroke_3 = Instance.new("UIStroke")
			local UICorner_3 = Instance.new("UICorner")
			local AuthorText = Instance.new("TextLabel")
			local DelButton = Instance.new("ImageButton")
			local UICorner = Instance.new("UICorner")
			local UIGradient = Instance.new("UIGradient")

			DelButton.Name = Compkiller:_RandomString()
			DelButton.Parent = LinkValues
			DelButton.BackgroundTransparency = 1.000
			DelButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
			DelButton.BorderSizePixel = 0
			DelButton.LayoutOrder = -9999
			DelButton.Size = UDim2.new(0, 35, 0, 15)
			DelButton.ZIndex = 14
			DelButton.Image = "rbxassetid://10747362393"
			DelButton.ImageColor3 = Color3.fromRGB(195, 195, 195)
			DelButton.ImageTransparency = 0.500
			DelButton.ScaleType = Enum.ScaleType.Fit

			UICorner.CornerRadius = UDim.new(1, 0)
			UICorner.Parent = DelButton
			ConfigBlock.Name = Compkiller:_RandomString()
			ConfigBlock.Parent = ScrollingFrame
			ConfigBlock.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
			ConfigBlock.BorderColor3 = Color3.fromRGB(0, 0, 0)
			ConfigBlock.BorderSizePixel = 0
			ConfigBlock.BackgroundTransparency = 1
			ConfigBlock.Size = UDim2.new(1, -1, 0, 40)
			ConfigBlock.ZIndex = 10

			if Compkiller:_IsMobile() then
				Compkiller:_AddDragBlacklist(ConfigBlock);
			end;

			ConfigText.Name = Compkiller:_RandomString()
			ConfigText.Parent = ConfigBlock
			ConfigText.AnchorPoint = Vector2.new(0, 0.5)
			ConfigText.BackgroundTransparency = 1.000
			ConfigText.BorderColor3 = Color3.fromRGB(0, 0, 0)
			ConfigText.BorderSizePixel = 0
			ConfigText.Position = UDim2.new(0, 12, 0.5, 15)
			ConfigText.Size = UDim2.new(1, -20, 0, 25)
			ConfigText.ZIndex = 10
			ConfigText.Font = Enum.Font.GothamMedium
			ConfigText.RichText = true;
			ConfigText.Text = "Config"
			ConfigText.TextColor3 = Compkiller.Colors.SwitchColor
			ConfigText.TextSize = 13.000
			ConfigText.TextTransparency = 1
			ConfigText.TextXAlignment = Enum.TextXAlignment.Left

			table.insert(Compkiller.Elements.SwitchColor , {
				Element = ConfigText,
				Property = 'TextColor3'
			});

			UIGradient.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0.00, 0.00), NumberSequenceKeypoint.new(0.29, 0.00), NumberSequenceKeypoint.new(0.33, 1.00), NumberSequenceKeypoint.new(1.00, 1.00)}
			UIGradient.Parent = ConfigText

			LinkValues.Name = Compkiller:_RandomString()
			LinkValues.Parent = ConfigBlock
			LinkValues.AnchorPoint = Vector2.new(1, 0.540000021)
			LinkValues.BackgroundTransparency = 1.000
			LinkValues.BorderColor3 = Color3.fromRGB(0, 0, 0)
			LinkValues.BorderSizePixel = 0
			LinkValues.Position = UDim2.new(1, -5, 0.5, 15)
			LinkValues.Size = UDim2.new(0, 0, 0, 18)
			LinkValues.AutomaticSize = Enum.AutomaticSize.X
			LinkValues.ZIndex = 11

			UIListLayout.Parent = LinkValues
			UIListLayout.FillDirection = Enum.FillDirection.Horizontal
			UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			UIListLayout.Padding = UDim.new(0, 3)

			SaveButton.Name = Compkiller:_RandomString()
			SaveButton.Parent = LinkValues
			SaveButton.BackgroundTransparency = 1.000
			SaveButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
			SaveButton.BorderSizePixel = 0
			SaveButton.Size = UDim2.new(0, 77, 0, 30)
			SaveButton.ZIndex = 14
			SaveButton.LayoutOrder = -2

			Frame.Parent = SaveButton
			Frame.AnchorPoint = Vector2.new(0.5, 0.5)
			Frame.BackgroundColor3 = Compkiller.Colors.DropColor
			Frame.BackgroundTransparency = 1
			Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Frame.BorderSizePixel = 0
			Frame.Position = UDim2.new(0.5, 0, 0.5, 0)
			Frame.Size = UDim2.new(1, -15, 1, -5)
			Frame.ZIndex = 14

			table.insert(Compkiller.Elements.DropColor,{
				Element = Frame,
				Property = "BackgroundColor3"
			});

			UIStroke.Transparency = 1
			UIStroke.Color = Compkiller.Colors.StrokeColor
			UIStroke.Parent = Frame

			table.insert(Compkiller.Elements.StrokeColor,{
				Element = UIStroke,
				Property = "Color"
			});

			UICorner.CornerRadius = UDim.new(0, 3)
			UICorner.Parent = Frame

			TextLabel.Parent = Frame
			TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			TextLabel.BackgroundTransparency = 1.000
			TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
			TextLabel.BorderSizePixel = 0
			TextLabel.Position = UDim2.new(0.5, 27, 0.5, 0)
			TextLabel.Size = UDim2.new(1, 0, 1, 0)
			TextLabel.ZIndex = 14
			TextLabel.Font = Enum.Font.GothamMedium
			TextLabel.Text = "Save"
			TextLabel.TextColor3 = Compkiller.Colors.SwitchColor
			TextLabel.TextSize = 12.000
			TextLabel.TextStrokeTransparency = 1
			TextLabel.TextXAlignment = Enum.TextXAlignment.Left
			TextLabel.TextTransparency = 1

			table.insert(Compkiller.Elements.SwitchColor , {
				Element = TextLabel,
				Property = 'TextColor3'
			});

			Icon.Name = Compkiller:_RandomString()
			Icon.Parent = Frame
			Icon.AnchorPoint = Vector2.new(0, 0.5)
			Icon.BackgroundTransparency = 1.000
			Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Icon.BorderSizePixel = 0
			Icon.Position = UDim2.new(0, 5, 0.5, 0)
			Icon.Size = UDim2.new(0.699999988, 0, 0.699999988, 0)
			Icon.SizeConstraint = Enum.SizeConstraint.RelativeYY
			Icon.ZIndex = 15
			Icon.Image = "rbxassetid://10734941499"
			Icon.ImageTransparency = 1;

			LoadButton.Name = Compkiller:_RandomString()
			LoadButton.Parent = LinkValues
			LoadButton.BackgroundTransparency = 1.000
			LoadButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
			LoadButton.BorderSizePixel = 0
			LoadButton.Size = UDim2.new(0, 77, 0, 30)
			LoadButton.ZIndex = 14

			Frame_2.Parent = LoadButton
			Frame_2.AnchorPoint = Vector2.new(0.5, 0.5)
			Frame_2.BackgroundColor3 = Compkiller.Colors.DropColor
			Frame_2.BackgroundTransparency = 1
			Frame_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Frame_2.BorderSizePixel = 0
			Frame_2.Position = UDim2.new(0.5, 0, 0.5, 0)
			Frame_2.Size = UDim2.new(1, -15, 1, -5)
			Frame_2.ZIndex = 14

			table.insert(Compkiller.Elements.DropColor,{
				Element = Frame_2,
				Property = "BackgroundColor3"
			});

			UIStroke_2.Transparency = 1
			UIStroke_2.Color = Compkiller.Colors.StrokeColor
			UIStroke_2.Parent = Frame_2

			table.insert(Compkiller.Elements.StrokeColor,{
				Element = UIStroke_2,
				Property = "Color"
			});

			UICorner_2.CornerRadius = UDim.new(0, 3)
			UICorner_2.Parent = Frame_2

			TextLabel_2.Parent = Frame_2
			TextLabel_2.AnchorPoint = Vector2.new(0.5, 0.5)
			TextLabel_2.BackgroundTransparency = 1.000
			TextLabel_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
			TextLabel_2.BorderSizePixel = 0
			TextLabel_2.Position = UDim2.new(0.5, 27, 0.5, 0)
			TextLabel_2.Size = UDim2.new(1, 0, 1, 0)
			TextLabel_2.ZIndex = 14
			TextLabel_2.Font = Enum.Font.GothamMedium
			TextLabel_2.Text = "Load"
			TextLabel_2.TextColor3 = Compkiller.Colors.SwitchColor
			TextLabel_2.TextSize = 12.000
			TextLabel_2.TextStrokeTransparency = 1
			TextLabel_2.TextXAlignment = Enum.TextXAlignment.Left
			TextLabel_2.TextTransparency = 1

			table.insert(Compkiller.Elements.SwitchColor , {
				Element = TextLabel_2,
				Property = 'TextColor3'
			});

			Icon_2.Name = Compkiller:_RandomString()
			Icon_2.Parent = Frame_2
			Icon_2.AnchorPoint = Vector2.new(0, 0.5)
			Icon_2.BackgroundTransparency = 1.000
			Icon_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Icon_2.BorderSizePixel = 0
			Icon_2.Position = UDim2.new(0, 5, 0.5, 0)
			Icon_2.Size = UDim2.new(0.699999988, 0, 0.699999988, 0)
			Icon_2.SizeConstraint = Enum.SizeConstraint.RelativeYY
			Icon_2.ZIndex = 15
			Icon_2.Image = "rbxassetid://10723344270"
			Icon_2.ImageTransparency = 1

			AutoButton.Name = Compkiller:_RandomString()
			AutoButton.Parent = LinkValues
			AutoButton.BackgroundTransparency = 1.000
			AutoButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
			AutoButton.BorderSizePixel = 0
			AutoButton.Size = UDim2.new(0, 77, 0, 30)
			AutoButton.ZIndex = 14
			AutoButton.LayoutOrder = -1

			AutoFrame.Parent = AutoButton
			AutoFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			AutoFrame.BackgroundColor3 = Compkiller.Colors.DropColor
			AutoFrame.BackgroundTransparency = 1
			AutoFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			AutoFrame.BorderSizePixel = 0
			AutoFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
			AutoFrame.Size = UDim2.new(1, -15, 1, -5)
			AutoFrame.ZIndex = 14

			AutoFrame:SetAttribute('AutoState', false)
			table.insert(Compkiller.Elements.AutoButtons , {
				Element = AutoFrame,
				Property = 'BackgroundColor3'
			});

			AutoStroke.Transparency = 1
			AutoStroke.Color = Compkiller.Colors.StrokeColor
			AutoStroke.Parent = AutoFrame

			table.insert(Compkiller.Elements.StrokeColor,{
				Element = AutoStroke,
				Property = "Color"
			});

			AutoCorner.CornerRadius = UDim.new(0, 3)
			AutoCorner.Parent = AutoFrame

			AutoText.Parent = AutoFrame
			AutoText.AnchorPoint = Vector2.new(0.5, 0.5)
			AutoText.BackgroundTransparency = 1.000
			AutoText.BorderColor3 = Color3.fromRGB(0, 0, 0)
			AutoText.BorderSizePixel = 0
			AutoText.Position = UDim2.new(0.5, 27, 0.5, 0)
			AutoText.Size = UDim2.new(1, 0, 1, 0)
			AutoText.ZIndex = 14
			AutoText.Font = Enum.Font.GothamMedium
			AutoText.Text = "Auto"
			AutoText.TextColor3 = Compkiller.Colors.SwitchColor
			AutoText.TextSize = 12.000
			AutoText.TextStrokeTransparency = 1
			AutoText.TextXAlignment = Enum.TextXAlignment.Left
			AutoText.TextTransparency = 1

			table.insert(Compkiller.Elements.SwitchColor , {
				Element = AutoText,
				Property = 'TextColor3'
			});

			AutoIcon.Name = Compkiller:_RandomString()
			AutoIcon.Parent = AutoFrame
			AutoIcon.AnchorPoint = Vector2.new(0, 0.5)
			AutoIcon.BackgroundTransparency = 1.000
			AutoIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
			AutoIcon.BorderSizePixel = 0
			AutoIcon.Position = UDim2.new(0, 5, 0.5, 0)
			AutoIcon.Size = UDim2.new(0.699999988, 0, 0.699999988, 0)
			AutoIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
			AutoIcon.ZIndex = 15
			AutoIcon.Image = "rbxassetid://10734941499"
			AutoIcon.ImageTransparency = 1

			local AutoTick = Instance.new("TextLabel")
			AutoTick.Name = Compkiller:_RandomString()
			AutoTick.Parent = ConfigBlock
			AutoTick.AnchorPoint = Vector2.new(0, 0.5)
			AutoTick.BackgroundTransparency = 1
			AutoTick.BorderSizePixel = 0
			AutoTick.Position = UDim2.new(0, -2, 0.5, 15)
			AutoTick.Size = UDim2.new(0, 18, 0, 18)
			AutoTick.ZIndex = 12
			AutoTick.Font = Enum.Font.GothamMedium
			AutoTick.Text = "✓"
			AutoTick.TextSize = 14
			AutoTick.TextColor3 = Compkiller.Colors.SwitchColor
			AutoTick.TextXAlignment = Enum.TextXAlignment.Center
			AutoTick.TextYAlignment = Enum.TextYAlignment.Center
			AutoTick.Visible = false

			table.insert(Compkiller.Elements.SwitchColor , {
				Element = AutoTick,
				Property = 'TextColor3'
			});
			UIStroke_3.Transparency = 1

			UIStroke_3.Color = Compkiller.Colors.StrokeColor
			UIStroke_3.Parent = ConfigBlock

			table.insert(Compkiller.Elements.StrokeColor,{
				Element = UIStroke_3,
				Property = "Color"
			});

			UICorner_3.CornerRadius = UDim.new(0, 6)
			UICorner_3.Parent = ConfigBlock

			AuthorText.Name = Compkiller:_RandomString()
			AuthorText.Parent = ConfigBlock
			AuthorText.AnchorPoint = Vector2.new(0, 0.5)
			AuthorText.BackgroundTransparency = 1.000
			AuthorText.BorderColor3 = Color3.fromRGB(0, 0, 0)
			AuthorText.BorderSizePixel = 0
			AuthorText.Position = UDim2.new(0.5, -65, 0.5, 15)
			AuthorText.Size = UDim2.new(1, -20, 0, 25)
			AuthorText.ZIndex = 10
			AuthorText.Font = Enum.Font.GothamMedium
			AuthorText.RichText = false;
			AuthorText.Text = ""
			AuthorText.TextColor3 = Compkiller.Colors.SwitchColor
			AuthorText.TextSize = 13.000
			AuthorText.TextTransparency = 1
			AuthorText.TextXAlignment = Enum.TextXAlignment.Left
			AuthorText.Visible = false

			table.insert(Compkiller.Elements.SwitchColor , {
				Element = AuthorText,
				Property = 'TextColor3'
			});

			function ConfigButton:SetInfo(Author , ConfigName)

				ConfigText.Text = ConfigName;

				if ConfigBlock.BackgroundTransparency >= 0.7 then
					ConfigButton:Update();
				end;
			end;

			function ConfigButton:Toggle(v)
				if v then
					Compkiller:_Animation(ConfigBlock,Tween,{
						BackgroundTransparency = 0
					});

					Compkiller:_Animation(LinkValues,Tween,{
						Position = UDim2.new(1, -12, 0.5, 0)
					});

					Compkiller:_Animation(ConfigText,Tween,{
						TextTransparency = 0.3,
						Position = UDim2.new(0, 12, 0.5, 0)
					});

					Compkiller:_Animation(Frame,Tween,{
						BackgroundTransparency = 0.100
					});

					Compkiller:_Animation(UIStroke,Tween,{
						Transparency = 0
					});

					Compkiller:_Animation(AuthorText,Tween,{
						TextTransparency = 0.5,
						Position = UDim2.new(0,AuthorText:GetAttribute('SPC'), 0.5, 0)
					});

					Compkiller:_Animation(Icon_2,Tween,{
						ImageTransparency = 0
					});

					Compkiller:_Animation(Icon,Tween,{
						ImageTransparency = 0
					});

					Compkiller:_Animation(Frame_2,Tween,{
						BackgroundTransparency = 0.100
					});

					Compkiller:_Animation(UIStroke_2,Tween,{
						Transparency = 0
					});

					Compkiller:_Animation(TextLabel,Tween,{
						TextStrokeTransparency = 0.900,
						TextTransparency = 0
					});

					Compkiller:_Animation(TextLabel_2,Tween,{
						TextStrokeTransparency = 0.900,
						TextTransparency = 0
					});

					Compkiller:_Animation(AutoFrame,Tween,{
						BackgroundTransparency = 0.100
					});

					Compkiller:_Animation(AutoStroke,Tween,{
						Transparency = 0
					});

					Compkiller:_Animation(AutoText,Tween,{
						TextStrokeTransparency = 0.900,
						TextTransparency = 0
					});

					Compkiller:_Animation(AutoIcon,Tween,{
						ImageTransparency = 0
					});
				else
					Compkiller:_Animation(AuthorText,Tween,{
						TextTransparency = 1,
						Position = UDim2.new(0.5, -65, 0.5, 15)
					});

					Compkiller:_Animation(Icon_2,Tween,{
						ImageTransparency = 1
					});

					Compkiller:_Animation(Icon,Tween,{
						ImageTransparency = 1
					});

					Compkiller:_Animation(LinkValues,Tween,{
						Position = UDim2.new(1, -12, 0.5, 15)
					});

					Compkiller:_Animation(ConfigBlock,Tween,{
						BackgroundTransparency = 1
					});

					Compkiller:_Animation(ConfigText,Tween,{
						TextTransparency = 1,
						Position = UDim2.new(0, 12, 0.5, 15)
					});

					Compkiller:_Animation(Frame,Tween,{
						BackgroundTransparency = 1
					});

					Compkiller:_Animation(UIStroke,Tween,{
						Transparency = 1
					});

					Compkiller:_Animation(Frame_2,Tween,{
						BackgroundTransparency = 1
					});

					Compkiller:_Animation(UIStroke_2,Tween,{
						Transparency = 1
					});

					Compkiller:_Animation(TextLabel,Tween,{
						TextStrokeTransparency = 1,
						TextTransparency = 1
					});

					Compkiller:_Animation(TextLabel_2,Tween,{
						TextStrokeTransparency = 1,
						TextTransparency = 1
					});

					Compkiller:_Animation(AutoFrame,Tween,{
						BackgroundTransparency = 1
					});

					Compkiller:_Animation(AutoStroke,Tween,{
						Transparency = 1
					});

					Compkiller:_Animation(AutoText,Tween,{
						TextStrokeTransparency = 1,
						TextTransparency = 1
					});

					Compkiller:_Animation(AutoIcon,Tween,{
						ImageTransparency = 1
					});
				end;
			end;

			function ConfigButton:Update()
				local nameScale = TextService:GetTextSize(ConfigText.Text,ConfigText.TextSize,ConfigText.Font,Vector2.new(math.huge,math.huge));

				AuthorText:SetAttribute('SPC',math.clamp(nameScale.X + 20 , 100,150));

				AuthorText.Position = UDim2.new(0, AuthorText:GetAttribute('SPC'), 0.5, 15)
			end;

			local _autoEnabled = false;

			function ConfigButton:UpdateAutoVisual()

				AutoFrame.BackgroundColor3 = Compkiller.Colors.DropColor;
				AutoFrame:SetAttribute('AutoState', _autoEnabled);
				AutoText.Text = "Auto";
				AutoTick.Visible = _autoEnabled and true or false;
			end;

			function ConfigButton:SetAutoState(on)
				_autoEnabled = on and true or false;
				ConfigButton:UpdateAutoVisual();
			end;

			ConfigButton:Update();

			Compkiller:_Input(LoadButton,function()
				task.spawn(ConfigButton.OnLoad);
			end);

			Compkiller:_Input(SaveButton,function()
				task.spawn(ConfigButton.OnSave);
			end);

			Compkiller:_Input(AutoButton,function()
				task.spawn(ConfigButton.OnAutoToggle);
			end);

			DelButton.MouseButton1Click:Connect(function()
				task.spawn(ConfigButton.OnDelete);
			end)

			ConfigButton.OnLoad = nil;
			ConfigButton.OnSave = nil;
			ConfigButton.OnDelete = nil;
			ConfigButton.OnAutoToggle = nil;

			return ConfigButton;
		end;

		function TabArgs:Init()
			local __signals = {};
			local Init = {};

			Compkiller:_Input(Button,function()
				if TextBox.Text:byte() then
					WindowArgs.Notify.new({
						Title = "Configs",
						Icon = Compkiller:_GetIcon("settings"),
						Content = "Create config \""..TextBox.Text.."\""
					})

					Configuration.Config:WriteConfig({
						Name = TextBox.Text,
						Author = WindowArgs.Username,
					});
				end;
			end);

			local function Refresh()
				local FullConfig = Configuration.Config:GetFullConfigs();

				for i,v in next, ScrollingFrame:GetChildren() do
					if v:IsA('Frame') and v.Name ~= "Space" then
						v:Destroy();
					end;
				end;

				for i,v in next , __signals do
					v:Disconnect();
				end;

				table.clear(__signals)
				for i,v in next , FullConfig do
					local Button = TabArgs:_DrawConfig();

					Button:SetInfo(v.Info.Author,v.Name);
					Button:SetAutoState(Configuration.Config:GetAutoLoad(v.Name));

					table.insert(__signals,TabOpenSignal:Connect(function(v)
						Button:Toggle(v);
					end));

					Button.OnLoad = function()
						WindowArgs.Notify.new({
							Title = "Configs",
							Icon = Compkiller:_GetIcon("settings"),
							Content = "Load config \""..v.Name.."\""
						})

						Configuration.Config:LoadConfig(v.Name);
					end;

					Button.OnSave = function()
						WindowArgs.Notify.new({
							Title = "Configs",
							Icon = Compkiller:_GetIcon("settings"),
							Content = "Save config \""..v.Name.."\""
						})

						Button:SetInfo(v.Info.Author,v.Name);

						Configuration.Config:WriteConfig({
							Name = v.Name,
							Author = v.Info.Author;
						});
					end

					Button.OnDelete = function()
						WindowArgs.Notify.new({
							Title = "Configs",
							Icon = Compkiller:_GetIcon("settings"),
							Content = "Delete config \""..v.Name.."\""
						})

						Configuration.Config:DeleteConfig(v.Name)
					end

					Button.OnAutoToggle = function()
						local newState = not Configuration.Config:GetAutoLoad(v.Name);
						Configuration.Config:SetSingleAutoLoad(v.Name, newState);
						WindowArgs.Notify.new({
							Title = "Configs",
							Icon = Compkiller:_GetIcon("settings"),
							Content = (newState and "Enabled" or "Disabled") .. " Auto Load for \""..v.Name.."\""
						})
						Refresh();
					end
				end;
			end;

			Refresh();

			Init.THREAD = task.spawn(function()
				local function version()
					local manager = Configuration.Config
					return manager.GetRevision and manager:GetRevision() or manager:GetConfigCount()
				end
				local revision = version()
				while task.wait(0.25) and ScrollingFrame.Parent do
					local current = version()
					if revision ~= current then
						revision = current
						Refresh()
					end
				end
			end)

			return Init;
		end;

		return TabArgs;
	end;

	function WindowArgs:DrawTab(TabConfig : TabConfig , Internal)
		TabConfig = Compkiller.__CONFIG(TabConfig,{
			Name = "Tab",
			Icon = "eye",
			Type = "Double"
		});

		local TabOpenSignal = Compkiller.__SIGNAL(false);
		local TabArgs = {};
		local Upvalue = {};
		local BASE_PADDING = 10;

		if Internal then

			local TabContent = Instance.new("Frame")
			local Left = Instance.new("ScrollingFrame")
			local UIListLayout = Instance.new("UIListLayout")
			local Right = Instance.new("ScrollingFrame")
			local UIListLayout_2 = Instance.new("UIListLayout")

			TabContent.Name = Compkiller:_RandomString()
			TabContent.Parent = Internal.Parent;
			TabContent.AnchorPoint = Vector2.new(0.5, 0.5)
			TabContent.BackgroundTransparency = 1.000
			TabContent.BorderColor3 = Color3.fromRGB(0, 0, 0)
			TabContent.BorderSizePixel = 0
			TabContent.Position = UDim2.new(0.5, 0, 0.5, 0)
			TabContent.Size = UDim2.new(1, -5,1, -5)
			TabContent.ZIndex = 6

			Left.Name = Compkiller:_RandomString()
			Left.Parent = TabContent
			Left.Active = true
			Left.AnchorPoint = Vector2.new(0.5, 0.5)
			Left.BackgroundTransparency = 1.000
			Left.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Left.BorderSizePixel = 0
			Left.ClipsDescendants = false
			Left.Position = UDim2.new(0.25, -3, 0.5, 0)
			Left.Size = UDim2.new(0.5, -3, 1, 0)

		UIListLayout.Parent = Left
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.VerticalFlex = Enum.UIFlexAlignment.None
		UIListLayout.Padding = UDim.new(0, BASE_PADDING)

		Right.Name = Compkiller:_RandomString()
		Right.Parent = TabContent
		Right.Active = true
		Right.AnchorPoint = Vector2.new(0.5, 0.5)
		Right.BackgroundTransparency = 1.000
		Right.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Right.BorderSizePixel = 0
		Right.ClipsDescendants = false
		Right.Position = UDim2.new(0.75, 3, 0.5, 0)
		Right.Size = UDim2.new(0.5, -3, 1, 0)
		Right.ZIndex = 8
		Right.BottomImage = ""
		Right.ScrollBarThickness = 0
		Right.TopImage = ""

		Right.CanvasSize = UDim2.new(0, 0, 0, 0)
		Right.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Right.ScrollingDirection = Enum.ScrollingDirection.Y
		Right.ScrollingEnabled = true
		Right.ElasticBehavior = Enum.ElasticBehavior.Never
		do
			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 1)
			pad.PaddingBottom = UDim.new(0, 6)
			pad.PaddingLeft = UDim.new(0, 1)
			pad.PaddingRight = UDim.new(0, 1)
			pad.Parent = Right
		end

		Upvalue.Left = Left;
		Upvalue.Right = Right;
		Upvalue.LeftLayout = UIListLayout;
		Upvalue.RightLayout = UIListLayout_2;

		UIListLayout_2:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
			local content = UIListLayout_2.AbsoluteContentSize.Y / uiScale.Scale
			local visibleHeight = Right.AbsoluteSize.Y / uiScale.Scale
			Right.ScrollingEnabled = true
		end)

		Left.ScrollBarThickness = 0
		Left.BottomImage = ""
		Left.TopImage = ""
		Left.ZIndex = 8
		Left.CanvasSize = UDim2.new(0, 0, 0, 0)
		Left.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Left.ScrollingDirection = Enum.ScrollingDirection.Y
		Left.ScrollingEnabled = true
		Left.ElasticBehavior = Enum.ElasticBehavior.Never
		do
			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 1)
			pad.PaddingBottom = UDim.new(0, 6)
			pad.PaddingLeft = UDim.new(0, 1)
			pad.PaddingRight = UDim.new(0, 1)
			pad.Parent = Left
		end

		local function RecalcLeftInternal()
			local content = UIListLayout.AbsoluteContentSize.Y / uiScale.Scale
			local visibleHeight = Left.AbsoluteSize.Y / uiScale.Scale
			Left.ScrollingEnabled = true
		end
		UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(RecalcLeftInternal)
		Left:GetPropertyChangedSignal('AbsoluteSize'):Connect(RecalcLeftInternal)
		Right:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
			local content = UIListLayout_2.AbsoluteContentSize.Y / uiScale.Scale
			Right.ScrollingEnabled = true
		end)

		local function refreshLeftLayout()

			if Left and UIListLayout then

				Left.Size = Left.Size + UDim2.new(0,0,0,0)
			end
		end

		local function refreshRightLayout()
			if Right and UIListLayout_2 then
				Right.Size = Right.Size + UDim2.new(0,0,0,0)
			end
		end

		Left.ChildAdded:Connect(function(obj)
			task.defer(refreshLeftLayout)
		end)
		Left.ChildRemoved:Connect(function(obj)
			task.defer(refreshLeftLayout)
		end)
		Right.ChildAdded:Connect(function(obj)
			task.defer(refreshRightLayout)
		end)
		Right.ChildRemoved:Connect(function(obj)
			task.defer(refreshRightLayout)
		end)

		UIListLayout_2.Parent = Right
		UIListLayout_2.HorizontalAlignment = Enum.HorizontalAlignment.Center
		UIListLayout_2.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout_2.Padding = UDim.new(0, BASE_PADDING)
		UIListLayout_2.VerticalFlex = Enum.UIFlexAlignment.None

		WindowArgs:AddUnbind(UIListLayout_2 , Right);
		WindowArgs:AddUnbind(UIListLayout , Left);

		if TabConfig.Type == "Single" then
			Right.Visible = false;
			Left.Position = UDim2.new(0.5, 0, 0.5, 0)
			Left.Size = UDim2.new(1,0,1,0)
		end;

		local Tween = navTween;

		Upvalue.Left = Left;
		Upvalue.Right = Right;

		if Compkiller:_IsMobile() then
			Compkiller:_AddDragBlacklist(Left);
			Compkiller:_AddDragBlacklist(Right);
		end;

		TabOpenSignal = Internal.Signal;

		bindPage(TabOpenSignal,TabContent,nil,"sub")
	else

		local TabButton = Instance.new("Frame")
		local Icon = Instance.new("ImageLabel")
		local TabNameLabel = Instance.new("TextLabel")
		local Highlight = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")

		TabButton.Name = Compkiller:_RandomString()
		TabButton.Parent = TabButtonScrollingFrame
		TabButton.BackgroundTransparency = 1.000
		TabButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabButton.BorderSizePixel = 0
		TabButton.ClipsDescendants = true
		TabButton.Size = UDim2.new(1, -10, 0, 32)
		TabButton.ZIndex = 3

		Icon.Name = Compkiller:_RandomString()
		Icon.Parent = TabButton
		Icon.AnchorPoint = Vector2.new(0, 0.5)
		Icon.BackgroundColor3 = Compkiller.Colors.Highlight
		Icon.BackgroundTransparency = 1.000
		Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Icon.BorderSizePixel = 0
		Icon.Position = UDim2.new(0, 15, 0.5, 0)
		Icon.Size = UDim2.new(0, 22, 0, 22)
		Icon.ZIndex = 3
		Icon.Image = Compkiller:_GetIcon(TabConfig.Icon);
		Icon.ImageColor3 = Compkiller.Colors.Highlight

		table.insert(Compkiller.Elements.Highlight,{
			Element = Icon,
			Property = "ImageColor3"
		});

		TabNameLabel.Name = Compkiller:_RandomString()
		TabNameLabel.Parent = TabButton
		TabNameLabel.AnchorPoint = Vector2.new(0, 0.5)
		TabNameLabel.BackgroundTransparency = 1.000
		TabNameLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabNameLabel.BorderSizePixel = 0
		TabNameLabel.Position = UDim2.new(0, 43, 0.5, 0)
		TabNameLabel.Size = UDim2.new(0, 200, 0, 25)
		TabNameLabel.ZIndex = 3
		TabNameLabel.Font = Enum.Font.GothamMedium
		TabNameLabel.Text = TabConfig.Name;
		TabNameLabel.TextColor3 = Compkiller.Colors.SwitchColor
		TabNameLabel.TextSize = 15.000
		TabNameLabel.TextXAlignment = Enum.TextXAlignment.Left

		table.insert(Compkiller.Elements.SwitchColor , {
			Element = TabNameLabel,
			Property = 'TextColor3'
		});

		Highlight.Name = Compkiller:_RandomString()
		Highlight.Parent = TabButton
		Highlight.AnchorPoint = Vector2.new(0.5, 0.5)
		Highlight.BackgroundColor3 = Color3.fromRGB(161, 161, 161)
		Highlight.BackgroundTransparency = 0.925
		Highlight.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Highlight.BorderSizePixel = 0
		Highlight.Position = UDim2.new(0.5, 0, 0.5, 0)
		Highlight.Size = UDim2.new(1, -17, 1, 0)
		Highlight.ZIndex = 2

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = Highlight

		local TabContent = Instance.new("Frame")
		local Left = Instance.new("ScrollingFrame")
		local UIListLayout = Instance.new("UIListLayout")
		local Right = Instance.new("ScrollingFrame")
		local UIListLayout_2 = Instance.new("UIListLayout")

		TabContent.Name = Compkiller:_RandomString()
		TabContent.Parent = TabMainFrame;
		TabContent.AnchorPoint = Vector2.new(0.5, 0.5)
		TabContent.BackgroundTransparency = 1.000
		TabContent.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabContent.BorderSizePixel = 0
		TabContent.Position = UDim2.new(0.5, 0, 0.5, 0)
		TabContent.Size = UDim2.new(1, -15, 1, -15)
		TabContent.ZIndex = 6

		Left.Name = Compkiller:_RandomString()
		Left.Parent = TabContent
		Left.Active = true
		Left.AnchorPoint = Vector2.new(0.5, 0.5)
		Left.BackgroundTransparency = 1.000
		Left.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Left.BorderSizePixel = 0
		Left.ClipsDescendants = false
		Left.Position = UDim2.new(0.25, -3, 0.5, 0)
		Left.Size = UDim2.new(0.5, -3, 1, 0)
		Left.ZIndex = 8
		Left.BottomImage = ""
		Left.ScrollBarThickness = 0
		Left.TopImage = ""

		Left.CanvasSize = UDim2.new(0, 0, 0, 0)
		Left.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Left.ScrollingDirection = Enum.ScrollingDirection.Y
		Left.ScrollingEnabled = true
		Left.ElasticBehavior = Enum.ElasticBehavior.Never
		do
			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 1)
			pad.PaddingBottom = UDim.new(0, 6)
			pad.PaddingLeft = UDim.new(0, 1)
			pad.PaddingRight = UDim.new(0, 1)
			pad.Parent = Left
		end

		local function RecalcLeft()
			local content = UIListLayout.AbsoluteContentSize.Y / uiScale.Scale
			local visibleHeight = Left.AbsoluteSize.Y / uiScale.Scale
			Left.ScrollingEnabled = true
		end

		UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(RecalcLeft);

		Left:GetPropertyChangedSignal('Size'):Connect(RecalcLeft)
		Left:GetPropertyChangedSignal('AbsoluteSize'):Connect(RecalcLeft)

		Left.ChildAdded:Connect(RecalcLeft)
		Left.ChildRemoved:Connect(RecalcLeft)

		local function RecalcRight()
			local content = UIListLayout_2.AbsoluteContentSize.Y / uiScale.Scale
			local visibleHeight = Right.AbsoluteSize.Y / uiScale.Scale
			Right.ScrollingEnabled = true
		end
		task.defer(function()
			UIListLayout_2:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(RecalcRight)
			Right:GetPropertyChangedSignal('AbsoluteSize'):Connect(RecalcRight)
			RecalcRight()
		end)

		UIListLayout.Parent = Left
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.VerticalFlex = Enum.UIFlexAlignment.None
		UIListLayout.Padding = UDim.new(0, BASE_PADDING)

		Right.Name = Compkiller:_RandomString()
		Right.Parent = TabContent
		Right.Active = true
		Right.AnchorPoint = Vector2.new(0.5, 0.5)
		Right.BackgroundTransparency = 1.000
		Right.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Right.BorderSizePixel = 0
		Right.ClipsDescendants = false
		Right.Position = UDim2.new(0.75, 3, 0.5, 0)
		Right.Size = UDim2.new(0.5, -3, 1, 0)
		Right.ZIndex = 8
		Right.BottomImage = ""
		Right.ScrollBarThickness = 0
		Right.TopImage = ""

		Right.CanvasSize = UDim2.new(0, 0, 0, 0)
		Right.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Right.ScrollingDirection = Enum.ScrollingDirection.Y
		Right.ScrollingEnabled = true
		Right.ElasticBehavior = Enum.ElasticBehavior.Never
		do
			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 1)
			pad.PaddingBottom = UDim.new(0, 6)
			pad.PaddingLeft = UDim.new(0, 1)
			pad.PaddingRight = UDim.new(0, 1)
			pad.Parent = Right
		end

		UIListLayout_2.Parent = Right
		UIListLayout_2.HorizontalAlignment = Enum.HorizontalAlignment.Center
		UIListLayout_2.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout_2.Padding = UDim.new(0, BASE_PADDING)

		Upvalue.Left = Left;
		Upvalue.Right = Right;
		Upvalue.LeftLayout = UIListLayout;
		Upvalue.RightLayout = UIListLayout_2;
		UIListLayout_2.VerticalFlex = Enum.UIFlexAlignment.None

		WindowArgs:AddUnbind(UIListLayout_2 , Right);
		WindowArgs:AddUnbind(UIListLayout , Left);
			UIListLayout_2.VerticalFlex = Enum.UIFlexAlignment.None

			WindowArgs:AddUnbind(UIListLayout_2 , Right);
			WindowArgs:AddUnbind(UIListLayout , Left);

			if Compkiller:_IsMobile() then
				Compkiller:_AddDragBlacklist(Left);
				Compkiller:_AddDragBlacklist(Right);
			end;

			if TabConfig.Type == "Single" then
				Right.Visible = false;
				Left.Position = UDim2.new(0.5, 0, 0.5, 0)
				Left.Size = UDim2.new(1, -1, 1, -1)
			end;

			local Tween = navTween;

			local TabOpen = function(bool)
				if bool then

					WindowArgs.SelectedTab = TabButton;

					Compkiller:_Animation(Icon,Tween,{
						ImageTransparency = 0,
					});

					Compkiller:_Animation(TabNameLabel,Tween,{
						TextTransparency = 0
					});

					Compkiller:_Animation(Highlight,Tween,{
						BackgroundTransparency = 0.925
					});
				else
					Compkiller:_Animation(Icon,Tween,{
						ImageTransparency = 0.5
					});

					Compkiller:_Animation(TabNameLabel,Tween,{
						TextTransparency = 0.5
					});

					Compkiller:_Animation(Highlight,Tween,{
						BackgroundTransparency = 1
					});
				end;
			end;

			if not WindowArgs.Tabs[1] and WindowArgs.IsOpen then TabOpenSignal:Fire(true) end
			bindPage(TabOpenSignal, TabContent, TabOpen, "main")

			table.insert(WindowArgs.Tabs , {
				Root = TabButton,
				Remote = TabOpenSignal
			});

			Compkiller:_Hover(TabButton,function()
				if WindowArgs.SelectedTab ~= TabButton then
					Compkiller:_Animation(Icon,Tween,{
						ImageTransparency = 0.1
					});

					Compkiller:_Animation(TabNameLabel,Tween,{
						TextTransparency = 0.1
					});
				end;
			end , function()
				if WindowArgs.SelectedTab ~= TabButton then
					Compkiller:_Animation(Icon,Tween,{
						ImageTransparency = 0.5
					});

					Compkiller:_Animation(TabNameLabel,Tween,{
						TextTransparency = 0.5
					});
				end;
			end)

			TabHover:Connect(function(bool)
				if bool then
					Compkiller:_Animation(TabButton,drawerTween,{
						Size = UDim2.new(1, -10, 0, 32)
					});

					Compkiller:_Animation(Icon,drawerTween,{
						Position = UDim2.new(0, 15, 0.5, 0),
						Size = UDim2.new(0, 22, 0, 22),
					});

					Compkiller:_Animation(TabNameLabel,drawerTween,{
						Size = UDim2.new(0, 200, 0, 25),
						Position = UDim2.new(0, 43, 0.5, 0)
					});

					Compkiller:_Animation(UICorner,drawerTween,{
						CornerRadius = UDim.new(0, 4)
					});

					Compkiller:_Animation(Highlight,drawerTween,{
						Size = UDim2.new(1, -17, 1, 0),
						Position = UDim2.new(0.5, 0, 0.5, 0)
					});
				else
					Compkiller:_Animation(UICorner,drawerTween,{
						CornerRadius = UDim.new(0, 10)
					});

					Compkiller:_Animation(TabButton,drawerTween,{
						Size = UDim2.new(1, -10, 0, 32)
					});

					Compkiller:_Animation(Icon,drawerTween,{
						Position = UDim2.new(0, 12, 0.5, 0),
						Size = UDim2.new(0, 20, 0, 20),
					});

					Compkiller:_Animation(TabNameLabel,drawerTween,{
						Size = UDim2.new(0, 200, 0, 25),
						Position = UDim2.new(0, 80, 0.5, 0)
					});

					Compkiller:_Animation(Highlight,drawerTween,{
						Size = UDim2.new(1, -10,1, 5),
						Position = UDim2.new(0.5, 0, 0.5, 0)
					});
				end;
			end);

			Compkiller:_Input(TabButton,function() selectTab(TabButton,TabOpenSignal) end)
		end;

		function TabArgs:_UpdateScrolling(Frame: ScrollingFrame , ListLayout: UIListLayout)
			local frame;

			local last = 0;
			local scale = 0;

			local Offset = ListLayout.Padding.Offset;
			local Childrens = Frame:GetChildren();

			for i,v in next ,Childrens do task.wait();
				if v:IsA('Frame') then
					if v.LayoutOrder > last then
						scale += (v.AbsoluteSize.Y/uiScale.Scale) + Offset;

						last = v.LayoutOrder;
						frame = v;
					end;
				end;
			end;

			task.wait();

			if frame then
				local originalScale = frame:GetAttribute('OrigninalScale');

				if originalScale then
					task.wait();

					local Maximum = Frame.AbsoluteSize.Y/uiScale.Scale;

					local remainingHeight = Maximum - ((scale) - (frame.AbsoluteSize.Y/uiScale.Scale));

					if originalScale >= Frame.AbsoluteSize.Y/uiScale.Scale then
						Frame:SetAttribute('LayoutStacks',originalScale + 5);
					else
						Frame:SetAttribute('LayoutStacks',((remainingHeight) + 5));
					end

					task.wait();

					local caller = WindowArgs.THREADS[frame];

					if caller then
						caller(true);
					end;
				end;
			end;

			task.wait();
		end;

		TabArgs.SectionInfo = {};

		TabArgs.SectionClose = {
			[Upvalue.Left] = {},
			[Upvalue.Right] = {},
		};

		TabArgs.LeftThread = coroutine.wrap(function()
			task.wait();

			while true do task.wait(0.01)
				TabArgs:_UpdateScrolling(Upvalue.Left , Upvalue.LeftLayout);
			end;
		end);

		TabArgs.RightThread = coroutine.wrap(function()
			task.wait(0.1);

			while true do task.wait(0.01)
				TabArgs:_UpdateScrolling(Upvalue.Right , Upvalue.RightLayout);
			end;
		end);

		function TabArgs:DrawSection(config: Section)
			config = Compkiller.__CONFIG(config,{
				Name = "Section",
				Position = "left"
			});

			local Parent = (TabConfig.Type == "Double" and ((string.lower(config.Position) == "left" and Upvalue.Left) or Upvalue.Right)) or Upvalue.Left;
			local ParentLayout = (TabConfig.Type == "Double" and ((string.lower(config.Position) == "left" and Upvalue.LeftLayout) or Upvalue.RightLayout)) or Upvalue.LeftLayout;

			local IsOpen = true;

			local Section = Instance.new("Frame")
			local UICorner = Instance.new("UICorner")
			local UIStroke = Instance.new("UIStroke")
			local UIListLayout = Instance.new("UIListLayout")
			local Header = Instance.new("Frame")
			local SectionText = Instance.new("TextLabel")
			local SectionClose = Instance.new("ImageLabel")

			Section.Name = Compkiller:_RandomString()
			Section.Parent = Parent;

			if TabConfig.Type == "Single" then
				Section.Parent = Upvalue.Left;
			end;

			Section.BackgroundColor3 = Compkiller.Colors.BlockColor

			table.insert(Compkiller.Elements.BlockColor , {
				Element = Section,
				Property = "BackgroundColor3"
			});

			if Compkiller:_IsMobile() then
				Compkiller:_AddDragBlacklist(Section);
			end;

			TabArgs._NextOrder = (TabArgs._NextOrder or 0) + 1;
			Section.LayoutOrder = TabArgs._NextOrder;
			Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Section.BorderSizePixel = 0
			Section.Size = UDim2.new(1, 0, 0, 0)
			Section.ZIndex = 9
			Section.ClipsDescendants = true;

			UICorner.CornerRadius = UDim.new(0, 6)
			UICorner.Parent = Section

			UIStroke.Color = Compkiller.Colors.StrokeColor
			UIStroke.Parent = Section

			table.insert(Compkiller.Elements.StrokeColor,{
				Element = UIStroke,
				Property = "Color"
			});

			UIListLayout.Parent = Section
			UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			UIListLayout.Padding = UDim.new(0, 3)

			Header.Name = Compkiller:_RandomString()
			Header.Parent = Section
			Header.BackgroundTransparency = 1.000
			Header.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Header.BorderSizePixel = 0
			Header.LayoutOrder = -100
			Header.Size = UDim2.new(1, 0, 0, 35)
			Header.ZIndex = 9

			SectionText.Name = Compkiller:_RandomString()
			SectionText.Parent = Header
			SectionText.AnchorPoint = Vector2.new(0, 0.5)
			SectionText.BackgroundTransparency = 1.000
			SectionText.BorderColor3 = Color3.fromRGB(0, 0, 0)
			SectionText.BorderSizePixel = 0
			SectionText.Position = UDim2.new(0, 12, 0.5, 0)
			SectionText.Size = UDim2.new(0, 200, 0, 25)
			SectionText.ZIndex = 10
			SectionText.Font = Enum.Font.GothamMedium
			SectionText.Text = config.Name;
			SectionText.TextColor3 = Compkiller.Colors.SwitchColor
			SectionText.TextSize = 14.000
			SectionText.TextTransparency = 0.500
			SectionText.TextXAlignment = Enum.TextXAlignment.Left

			table.insert(Compkiller.Elements.SwitchColor , {
				Element = SectionText,
				Property = 'TextColor3'
			});

			SectionClose.Name = Compkiller:_RandomString()
			SectionClose.Parent = Header
			SectionClose.AnchorPoint = Vector2.new(1, 0.5)
			SectionClose.BackgroundTransparency = 1.000
			SectionClose.BorderColor3 = Color3.fromRGB(0, 0, 0)
			SectionClose.BorderSizePixel = 0
			SectionClose.Position = UDim2.new(1, -12, 0.5, 0)
			SectionClose.Size = UDim2.new(0, 17, 0, 17)
			SectionClose.ZIndex = 10
			SectionClose.Image = "rbxassetid://10709790948"
			SectionClose.ImageTransparency = 0.500

			if not SectionText.Text:byte() then
				Header.Visible = false;
			else
				Header.Visible = true;
			end;

			TabArgs.SectionInfo[Section] = {
				UIListLayout = UIListLayout,
			};

			local function refresh()
				Header.Visible = SectionText.Text:byte() ~= nil
				local contentHeight = UIListLayout.AbsoluteContentSize.Y / uiScale.Scale
				local targetHeight = IsOpen and math.max(35, contentHeight - 1) or 35
				Section:SetAttribute('OrigninalScale', targetHeight)
				Section:SetAttribute('HEIGHTSCALE', targetHeight)

				Section:SetAttribute('Height', nil)
				if IsOpen then
					-- engine-driven height: sections can never overlap, even if a deferred refresh lags
					Section.AutomaticSize = Enum.AutomaticSize.Y
					Section.Size = UDim2.new(1, 0, 0, 35)
				else
					Section.AutomaticSize = Enum.AutomaticSize.None
					Section.Size = UDim2.new(1, 0, 0, 35)
				end
				if IsOpen then
					TabArgs.SectionClose[Parent][Section] = nil
				else
					TabArgs.SectionClose[Parent][Section] = Section
				end
			end

			local refreshScale = refresh
			WindowArgs.THREADS[Section] = refresh

			Section.ChildAdded:Connect(function()
				task.defer(refresh)
			end)

			UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
				task.defer(refresh)
			end)

			refresh()
			TabOpenSignal:Connect(function(bool)
				if bool then
					Compkiller:_Animation(Section,TweenInfo.new(0.21),{
						BackgroundTransparency = 0
					})

					Compkiller:_Animation(SectionText,TweenInfo.new(0.21),{
						TextTransparency = 0.500
					})

					Compkiller:_Animation(SectionClose,TweenInfo.new(0.21),{
						ImageTransparency = 0.500
					})
				else
					Compkiller:_Animation(Section,TweenInfo.new(0.21),{
						BackgroundTransparency = 1
					})

					Compkiller:_Animation(SectionText,TweenInfo.new(0.21),{
						TextTransparency = 1
					})

					Compkiller:_Animation(SectionClose,TweenInfo.new(0.21),{
						ImageTransparency = 1
					})
				end;
			end);

			Compkiller:_Input(Header,function()
				IsOpen = not IsOpen;

				if IsOpen then
					Compkiller:_Animation(SectionClose,TweenInfo.new(0.35),{
						Rotation = 0
					});
				else
					Compkiller:_Animation(SectionClose,TweenInfo.new(0.35),{
						Rotation = -180
					});
				end;

				refresh();

				refreshScale();
			end);

			return Compkiller:_LoadElement(Section , true , TabOpenSignal)
		end;

		return TabArgs;
	end;

	do
		local CloseWindow = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local ImageLabel = Instance.new("ImageLabel")

		CloseWindow.Name = Compkiller:_RandomString()
		CloseWindow.Parent = CompKiller
		CloseWindow.AnchorPoint = Vector2.new(1, 0)
		CloseWindow.BackgroundColor3 = Compkiller.Colors.BGDBColor

		table.insert(Compkiller.Elements.BGDBColor,{
			Element = CloseWindow,
			Property = 'BackgroundColor3'
		});

		CloseWindow.BackgroundTransparency = 1
		CloseWindow.BorderColor3 = Color3.fromRGB(0, 0, 0)
		CloseWindow.BorderSizePixel = 0
		CloseWindow.Position = UDim2.new(1, -10, 0, 10)
		CloseWindow.Size = UDim2.new(0, 0, 0, 30)
		CloseWindow.ZIndex = 150
		CloseWindow.ClipsDescendants = true;

		UICorner.CornerRadius = UDim.new(0, 3)
		UICorner.Parent = CloseWindow

		ImageLabel.Parent = CloseWindow
		ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		ImageLabel.BackgroundTransparency = 1.000
		ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ImageLabel.BorderSizePixel = 0
		ImageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		ImageLabel.Size = UDim2.fromOffset(38, 38)
		ImageLabel.ScaleType = Enum.ScaleType.Fit
		ImageLabel.ZIndex = 151
		ImageLabel.Image = Config.Logo
		ImageLabel.ImageTransparency = 1
		ImageLabel.ClipsDescendants = false;

		local ToggleCloseUI = function(v)
			ImageLabel.Image = Config.Logo;

			if v then
				ImageLabel.ClipsDescendants = true;

				Compkiller:_Animation(CloseWindow,TweenInfo.new(0.2),{
					Size = UDim2.new(0, 45, 0, 30),
					BackgroundTransparency = 0.025
				})

				Compkiller:_Animation(ImageLabel,TweenInfo.new(0.2),{
					ImageTransparency = (ImageLabel:GetAttribute('Hover') and 0) or 0.08
				})
			else
				ImageLabel.ClipsDescendants = false;

				Compkiller:_Animation(CloseWindow,TweenInfo.new(0.2),{
					Size = UDim2.new(0, 0, 0, 30),
					BackgroundTransparency = 1
				})

				Compkiller:_Animation(ImageLabel,TweenInfo.new(0.2),{
					ImageTransparency = 1
				})
			end;
		end;

		function WindowArgs:Toggle(Value: boolean)
			WindowArgs.IsOpen = Value
			WindowOpen:Fire(Value);
		end;

		function WindowArgs:_ToggleUI()
			WindowArgs.IsOpen = not WindowArgs.IsOpen;

			WindowArgs:Toggle(WindowArgs.IsOpen)
		end;

		local Button = Compkiller:_Input(CloseWindow,function()
			WindowArgs:_ToggleUI()
		end)

		if not Compkiller:_IsMobile() then

			Compkiller:_Hover(Button,function()
				ImageLabel:SetAttribute("Hover",true);
			end , function()
				ImageLabel:SetAttribute("Hover",false);
			end);
		end;

		local function syncClose()
			local mobile = Compkiller:_IsMobile()
			if mobile then ImageLabel:SetAttribute("Hover",not WindowArgs.IsOpen) end
			ToggleCloseUI(mobile or not WindowArgs.IsOpen)
		end
		WindowOpen:Connect(syncClose)
		ImageLabel:GetAttributeChangedSignal("Hover"):Connect(function()
			if not Compkiller:_IsMobile() then syncClose() end
		end)
		local keyConnection = UserInputService.InputBegan:Connect(function(Input,Typing)
			if not Typing and not Compkiller._IsCapturingKey and not UserInputService:GetFocusedTextBox() and (Input.KeyCode == Config.Keybind or Input.KeyCode.Name == Config.Keybind) then
				WindowArgs:_ToggleUI()
			end;
		end);
		MainFrame.Destroying:Connect(function() keyConnection:Disconnect() end)
	end;

	function WindowArgs:Update(config: WindowUpdate)
		config = config or {};
		config.Logo = config.Logo or Config.Logo;
		config.Username = config.Username or LocalPlayer.DisplayName;
		config.WindowName = config.WindowName or Config.Name;
		config.UserProfile = config.UserProfile or WindowArgs.Profile or Config.UserProfile or avatar;

		UserText.Text = config.Username;
		CompLogo.Image = config.Logo;
		WindowLabel.Text = config.WindowName;
		UserProfile.Image = config.UserProfile;
		WindowArgs.Username = config.Username;

		Config.Logo = config.Logo or Config.Logo;
		WindowArgs.Username = config.Username or WindowArgs.Username;
		Config.Name = config.WindowName or Config.Name;
		WindowArgs.Profile = config.UserProfile or WindowArgs.Profile;
	end;

	WindowArgs.LOOP_THREAD = task.spawn(function()
		local TimeTic = tick();

		local BlurElement = Instance.new("Frame")

		BlurElement.Name = Compkiller:_RandomString()
		BlurElement.Parent = MainFrame
		BlurElement.AnchorPoint = Vector2.new(1, 0.5)
		BlurElement.BackgroundTransparency = 1.000
		BlurElement.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BlurElement.BorderSizePixel = 0
		BlurElement.Position = UDim2.new(1, -5, 0.5, 0)
		BlurElement.Size = UDim2.new(1, 0, 1, 0)
		BlurElement.ZIndex = -100
		BlurElement.Active = true

		Compkiller:_Blur(BlurElement , WindowOpen);

		local MovementFrame = Instance.new("Frame")

		MovementFrame.Name = Compkiller:_RandomString()
		MovementFrame.Parent = MainFrame
		MovementFrame.AnchorPoint = Vector2.new(1, 0.5)
		MovementFrame.BackgroundTransparency = 1.000
		MovementFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MovementFrame.BorderSizePixel = 0
		MovementFrame.Position = UDim2.new(1, 0, 0.5, 0)
		MovementFrame.Size = UDim2.new(1, 0, 1, 0)
		MovementFrame.ZIndex = 9

		WindowArgs.CancelDrag = Compkiller:Drag(MovementFrame,MainFrame,0.1)

		-- RESIZE GRIP (правый нижний угол)
		do
			local minSize = normalizeSize(Config.MinSize) or UDim2.fromOffset(400, 300)
			local maxSize = normalizeSize(Config.MaxSize)

			local Grip = Instance.new("TextButton")
			local Triangle = Instance.new("Frame")
			local TriangleGradient = Instance.new("UIGradient")

			Grip.Name = Compkiller:_RandomString()
			Grip.Parent = MainFrame
			Grip.AnchorPoint = Vector2.new(1, 1)
			Grip.BackgroundTransparency = 1
			Grip.BorderSizePixel = 0
			Grip.AutoButtonColor = false
			Grip.Text = ""
			Grip.Active = true
			Grip.Position = UDim2.new(1, -3, 1, -3)
			Grip.Size = UDim2.fromOffset(18, 18)
			Grip.ZIndex = 120
			Grip.Visible = Config.Resizable ~= false

			Triangle.Name = Compkiller:_RandomString()
			Triangle.Parent = Grip
			Triangle.AnchorPoint = Vector2.new(1, 1)
			Triangle.BackgroundColor3 = Compkiller.Colors.Highlight
			Triangle.BorderSizePixel = 0
			Triangle.Active = false
			Triangle.Position = UDim2.new(1, -2, 1, -2)
			Triangle.Size = UDim2.fromOffset(12, 12)
			Triangle.ZIndex = 121

			TriangleGradient.Rotation = 45
			TriangleGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.499, 1),
				NumberSequenceKeypoint.new(0.5, 0.45),
				NumberSequenceKeypoint.new(1, 0.45),
			})
			TriangleGradient.Parent = Triangle

			table.insert(Compkiller.Elements.Highlight,{
				Element = Triangle,
				Property = "BackgroundColor3"
			});

			Compkiller:_AddDragBlacklist(Grip)

			local startAbs, startPos, origin
			local hovered, resizing = false, false

			local function paint()
				Compkiller:_Animation(Triangle, TweenInfo.new(0.15), {
					BackgroundTransparency = (hovered or resizing) and 0 or 0.25
				})
			end
			Triangle.BackgroundTransparency = 0.25

			Grip.MouseEnter:Connect(function() hovered = true paint() end)
			Grip.MouseLeave:Connect(function() hovered = false paint() end)

			trackPointer(Grip, function(input)
				if group then origin = nil return end
				startAbs, startPos, origin = MainFrame.AbsoluteSize, MainFrame.Position, input.Position
				resizing = true
				if WindowArgs.CancelDrag then WindowArgs.CancelDrag() end
				Compkiller.IaDrag = true
				paint()
			end, function(input)
				if not origin or group then return end
				local scale = uiScale.Scale
				local viewport = CurrentCamera and CurrentCamera.ViewportSize or Vector2.new(1920, 1080)

				local wantX = startAbs.X + (input.Position.X - origin.X)
				local wantY = startAbs.Y + (input.Position.Y - origin.Y)

				local minX, minY = minSize.X.Offset * scale, minSize.Y.Offset * scale
				local maxX = maxSize and maxSize.X.Offset * scale or (viewport.X - 20)
				local maxY = maxSize and maxSize.Y.Offset * scale or (viewport.Y - 20)

				local newX = math.clamp(wantX, minX, math.max(minX, maxX))
				local newY = math.clamp(wantY, minY, math.max(minY, maxY))

				MainFrame.Size = UDim2.fromOffset(math.round(newX / scale), math.round(newY / scale))

				-- окно центрировано (AnchorPoint 0.5): сдвигаем центр, чтобы левый верхний угол остался на месте
				MainFrame.Position = startPos + UDim2.fromOffset((newX - startAbs.X) / 2, (newY - startAbs.Y) / 2)
			end, function()
				origin = nil
				resizing = false
				Compkiller.IaDrag = false
				Config.Scale = MainFrame.Size
				paint()
			end)

			function WindowArgs:SetResizable(Value)
				Grip.Visible = Value and true or false
			end
		end

		table.insert(Compkiller.Elements.Highlight,{
			Element = SelectionFrame,
			Property = "BackgroundColor3"
		});

		local previousY, previousVisible, previousWidth, previousTab, markerTween
		while task.wait() and MainFrame.Parent do
			local width = TabFrame.AbsoluteSize.X / uiScale.Scale - 35
			if width ~= previousWidth then
				previousWidth = width
				BlurElement.Size = UDim2.new(1,width,1,0)
				MovementFrame.Size = BlurElement.Size
			end
			local tab = WindowArgs.SelectedTab
			local y = tab and math.round((tab.AbsolutePosition.Y - TabButtons.AbsolutePosition.Y + tab.AbsoluteSize.Y/2)/uiScale.Scale - 16)
			local visible = y ~= nil and y >= 0 and y+32 <= TabButtons.AbsoluteSize.Y/uiScale.Scale + 0.5
			if WindowArgs.IsOpen and visible and (previousTab ~= tab or previousY ~= y or not previousVisible) then
				if markerTween then markerTween:Cancel() markerTween = nil end
				local target = UDim2.new(1,0,0,y)
				if previousVisible and previousTab ~= tab then
					markerTween = Compkiller:_Animation(SelectionFrame,navTween,{Position=target})
				else
					SelectionFrame.Position = target
				end
				previousY, previousTab = y,tab
			end
			if WindowArgs.IsOpen and previousVisible ~= visible then
				previousVisible = visible
				Compkiller:_Animation(SelectionFrame,markerFade,{BackgroundTransparency = visible and 0 or 1})
			end
			if WindowArgs.AlwayShowTab and WindowArgs.IsOpen then
				TabHover:Fire(true);
			end;
		end;
	end);

	WindowArgs:Update();

	local hoverVersion = 0
	Compkiller:_Hover(TabFrame,function()
		hoverVersion += 1
		TabHover:Fire(true)
	end,function()
		hoverVersion += 1
		local version = hoverVersion
		task.delay(0.08,function()
			if version == hoverVersion and TabFrame.Parent and not WindowArgs.AlwayShowTab then
				TabHover:Fire(false)
			end
		end)
	end)

	return WindowArgs;
end;

function Compkiller:GetDate(Time)
	Time = Time or tick();

	local val = os.date('*t',Time);

	return string.format("%s/%s/%s",val.day,val.month,val.year);
end;

function Compkiller:GetTimeNow(Time)
	Time = Time or tick();

	local val = os.date('*t',Time);

	return string.format("%s:%s:%s",val.hour,val.min,val.sec);
end;

function Compkiller:GetConfig(Type: string)
	local ConfigFlags = {};

	for i,v in next , Compkiller.Flags do
		local Value = v:GetValue();
		local Suf = {};

		if typeof(Value) == "table" and Value.ColorPicker and typeof(Value.ColorPicker) == 'table' then
			Suf.Color3 = {
				R = Value.ColorPicker.Color.R,
				G = Value.ColorPicker.Color.G,
				B = Value.ColorPicker.Color.B
			};

			Suf.Transparency = Value.ColorPicker.Transparency;

			Suf.Type = "ColorPicker";
		else
			Suf.Value = Value;
			Suf.Type = "NormalElement";
		end;

		if Type == "KV" then
			ConfigFlags[v.Flag] = {
				Flag = v.Flag,
				Value = Suf,
				Functions = v,
			}
		elseif Type == "MK" then
			ConfigFlags[v.Flag] = {
				Flag = v.Flag,
				Value = Suf,
			}
		else
			table.insert(ConfigFlags , {
				Flag = v.Flag,
				Value = Suf
			})
		end;
	end;

	return ConfigFlags;
end;

function Compkiller:_Path(...)
	local args = {...};

	return table.concat(args, "/");
end;

local Base64 = {} do
	local b='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
	Base64.Encode = function(data)
		return ((data:gsub('.', function(x)
			local r,b='',x:byte()
			for i=8,1,-1 do r=r..(b%2^i-b%2^(i-1)>0 and '1' or '0') end
			return r;
		end)..'0000'):gsub('%d%d%d?%d?%d?%d?', function(x)
			if (#x < 6) then return '' end
			local c=0
			for i=1,6 do c=c+(x:sub(i,i)=='1' and 2^(6-i) or 0) end
			return b:sub(c+1,c+1)
		end)..({ '', '==', '=' })[#data%3+1])
	end;
	Base64.Decode = function(data)
		data = string.gsub(data, '[^'..b..'=]', '')
		return (data:gsub('.', function(x)
			if (x == '=') then return '' end
			local r,f='',(b:find(x)-1)
			for i=6,1,-1 do r=r..(f%2^i-f%2^(i-1)>0 and '1' or '0') end
			return r;
		end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
			if (#x ~= 8) then return '' end
			local c=0
			for i=1,8 do c=c+(x:sub(i,i)=='1' and 2^(8-i) or 0) end
			return string.char(c)
		end))
	end;
end;

local function decodeProfile(raw)
    assert(type(raw) == "string" and #raw <= 4194304)
    if not raw:match("^%s*[{%[]") then raw = Base64.Decode(raw) end
    local data = HttpService:JSONDecode(raw)
    assert(type(data) == "table")
    return data
end
local function packProfile()
    local data = {}
    for flag,control in pairs(Compkiller.Flags) do
        local v,extra = control:GetValue()
        if type(v) == "table" and v.ColorPicker then
            extra,v = v.ColorPicker.Transparency,v.ColorPicker.Color
        end
        local kind = typeof(v)
        if kind == "Color3" then
            v = {r=v.R,g=v.G,b=v.B}
        elseif kind == "EnumItem" then
            kind,v = "Enum",{i=tostring(v.EnumType),v=v.Name}
        elseif kind == "UDim2" then
            v = {xs=v.X.Scale,xo=v.X.Offset,ys=v.Y.Scale,yo=v.Y.Offset}
        end
        data[flag] = {_t=kind,_v=v,_ez=extra}
    end
    return data
end
local function unpackProfile(entry)
    if entry._t then
        local v = entry._v
        if entry._t == "Color3" then return Color3.new(v.r,v.g,v.b),entry._ez end
        if entry._t == "Enum" then return Enum[(v.i:gsub("^Enum%.",""))][v.v] end
        if entry._t == "UDim2" then return UDim2.new(v.xs,v.xo,v.ys,v.yo) end
        return v,entry._ez
    end
    local value = entry.Value
    if value.Type == "ColorPicker" then
        local c = value.Color3
        return Color3.new(c.R,c.G,c.B),value.Transparency
    end
    assert(value.Type == "NormalElement")
    return value.Value
end
local revisions = {}
function Compkiller:ConfigManager(ConfigManager: ConfigManager) : ConfigFunctions
	ConfigManager = Compkiller.__CONFIG(ConfigManager , {
		Directory = "Compkiller",
		Config = "Software"
	});

	if not isfolder(ConfigManager.Directory) then
		makefolder(ConfigManager.Directory);
	end;

	if not isfolder(Compkiller:_Path(ConfigManager.Directory , ConfigManager.Config)) then
		makefolder(Compkiller:_Path(ConfigManager.Directory , ConfigManager.Config));
	end;

	local Args = {
		Directory = Compkiller:_Path(ConfigManager.Directory , ConfigManager.Config);
		EnableNotify = false,
	};

	local notify = Compkiller.newNotify();

	function Args:GetRevision() return revisions[Args.Directory] or 0 end
	local function changed() revisions[Args.Directory] = Args:GetRevision()+1 end
	local AutoPath = Compkiller:_Path(Args.Directory , "__autoload.json");

	local legacyAuto = Compkiller:_Path(ConfigManager.Directory,"autoload")
    local function _readAuto()
        if isfile(legacyAuto) then
            local name = readfile(legacyAuto)
            if name and name ~= "" then return {[name]=true} end
            return {}
        end
		if isfile(AutoPath) then
			local ok, decoded = pcall(function()
				return HttpService:JSONDecode(readfile(AutoPath));
			end);
			if ok and type(decoded) == "table" then
				return decoded;
			end;
		end;
		return {};
	end;

	local function _writeAuto(tbl)
		local ok, enc = pcall(function()
			return HttpService:JSONEncode(tbl);
		end);
		if ok then
			writefile(AutoPath , enc);
            local first = next(tbl)
            if first and next(tbl,first) then
                if isfile(legacyAuto) then delfile(legacyAuto) end
            else
                writefile(legacyAuto,first or "")
            end
		end;
	end;

	function Args:WriteConfig(Config: WriteConfig)
		Config = Compkiller.__CONFIG(Config , {
			Name = Compkiller:_RandomString(),
			Author = LocalPlayer.Name,
		});

		if Config.Name == "__autoload.json" or not Config.Name:match("%S") or Config.Name:find("/",1,true) then return false end
		local Flags = packProfile()
        Flags.__info = {timestamp=os.time(),name=Config.Name,author=Config.Author}
if Args.EnableNotify then
			notify.new({
				Title = "Configs",
				Icon = Compkiller:_GetIcon('settings'),
				Content = "Create config \""..Config.Name.."\""
			})
		end

		writefile(Compkiller:_Path(Args.Directory , Config.Name) , Base64.Encode(HttpService:JSONEncode(Flags)));
		changed()
        return true
	end;

	function Args:LoadConfigFromString(str: string)
		local ok, data = pcall(decodeProfile,str)
        if not ok then return false,"Invalid config" end
        local queue, errors = {},{}
        for key,entry in pairs(data) do
            if key ~= "__info" and key ~= "__INFORMATION" and type(entry) == "table" then
                local flag = entry.Flag or key
                local control = Compkiller.Flags[flag]
                if control then
                    local valid,item = pcall(function()
                        local value,extra = unpackProfile(entry)
                        local current = control:GetValue()
                        if type(current) == "table" and current.ColorPicker then current = current.ColorPicker.Color end
                        if typeof(value) == "EnumItem" and type(current) == "string" then value = value.Name end
                        assert(value ~= nil and (current == nil or typeof(current) == typeof(value)))
                        if flag == "MenuKeybind" then assert(Enum.KeyCode[value] and value ~= "Unknown") end
                        return {control=control,value=value,extra=extra,flag=flag}
                    end)
                    if valid then table.insert(queue,item) else table.insert(errors,flag) end
                end
            end
        end
        if #queue == 0 or #errors > 0 then return false,errors end
        table.sort(queue,function(a,b)
            if type(a.value) ~= type(b.value) then return type(a.value) < type(b.value) end
            return tostring(a.flag) < tostring(b.flag)
        end)
        for _,item in ipairs(queue) do
            if not pcall(item.control.SetValue,item.control,item.value,item.extra) then table.insert(errors,item.flag) end
        end
        return #errors == 0,errors
    end

    function Args:GetCurrentConfig()
		return Compkiller:GetConfig("MK")
	end;

	function Args:CopyConfig(ConfigName: string, clipboard)
		clipboard(readfile(Compkiller:_Path(Args.Directory , ConfigName)))
	end;

	function Args:ReadInfo(ConfigName: string)
		local _path = Compkiller:_Path(Args.Directory , ConfigName);

		if isfile(_path) then
			local info = readfile(_path);

			local ok, decoded = pcall(decodeProfile,info)
			if not ok or type(decoded) ~= "table" then return false end

			if decoded.__info then
                local meta = decoded.__info
                return {Type="Information",Name=ConfigName,Author=meta.author or "-",CreatedDate=os.date("%Y-%m-%d",meta.timestamp or os.time())}
            end
            return decoded.__INFORMATION;
		end;

		return false;
	end;

	function Args:GetConfigs()
		local names = {};

		for i,v in next , listfiles(Args.Directory) do
			local Name = string.sub(v , #Args.Directory + 2);

			if Name ~= "__autoload.json" then table.insert(names , Name) end
		end;

		return names;
	end;

	function Args:GetFullConfigs()
		local names = {};

		for i,v in next , listfiles(Args.Directory) do
			local Name = string.sub(v , #Args.Directory + 2);
			local Info = Args:ReadInfo(Name);

			if Info and type(Info) == "table" and Info.Type == "Information" then
				table.insert(names , {
					Name = Name,
					Info = Info,
				});
			end;
		end;

		return names;
	end;

	function Args:SetAutoLoad(ConfigName , enabled)
		local map = _readAuto();
		if enabled then
			map[ConfigName] = true;
		else
			map[ConfigName] = nil;
		end;
		_writeAuto(map);
	end;

	function Args:SetSingleAutoLoad(ConfigName, enabled)
		local map = {}
		if enabled then
			map[ConfigName] = true
		end
		_writeAuto(map)
	end;

	function Args:GetAutoLoad(ConfigName)
		local map = _readAuto();
		return map[ConfigName] and true or false;
	end;

	function Args:GetAutoLoadMap()
		return _readAuto();
	end;

	function Args:LoadAuto()
		for name, enabled in next , _readAuto() do
			if enabled then
				self:LoadConfig(name);
			end;
		end;
	end;

	function Args:DeleteConfig(ConfigName)
		local _path = Compkiller:_Path(Args.Directory,ConfigName);

		if Args.EnableNotify then
			notify.new({
				Title = "Configs",
				Icon = Compkiller:_GetIcon('settings'),
				Content = "Delete config \""..ConfigName.."\""
			})
		end

		if isfile(_path) then
			delfile(_path);
			changed()
		end;
		self:SetAutoLoad(ConfigName,false);
	end;

	function Args:GetConfigCount()
		local count = 0;
		for _,v in next , listfiles(Args.Directory) do
			local Name = string.sub(v , #Args.Directory + 2);
			local Info = Args:ReadInfo(Name);
			if Info and type(Info) == "table" and Info.Type == "Information" then
				count += 1;
			end;
		end;
		return count;
	end;

	function Args:LoadConfig(ConfigName: string)
		local _path = Compkiller:_Path(Args.Directory, ConfigName);

		if isfile(_path) then
			local info = readfile(_path);

			local ok, errors = self:LoadConfigFromString(info)
			if Args.EnableNotify then
				notify.new({Title="Configs",Icon=Compkiller:_GetIcon("settings"),
					Content=(ok and "Loaded " or "Failed to load ") .. ConfigName})
			end
			return ok, errors
		end
		return false, "Missing config"
	end

	return Args;
end;

function Compkiller:Loader(IconId, Duration)
	local CompKiller = Instance.new("ScreenGui")

	CompKiller:SetAttribute(INSTANCE_ATTRIBUTE, true)
	CompKiller.Name = Compkiller:_RandomString()
	CompKiller.Parent = PlayerGui
	CompKiller.Enabled = true
	CompKiller.ResetOnSpawn = false
	CompKiller.IgnoreGuiInset = true
	CompKiller.ZIndexBehavior = Enum.ZIndexBehavior.Global

	local Loader = Instance.new("Frame")
	local Icon = Instance.new("ImageLabel")
	local Vignette = Instance.new("ImageLabel")

	Loader.Name = Compkiller:_RandomString()
	Loader.Parent = CompKiller
	Loader.AnchorPoint = Vector2.new(0.5, 0.5)
	Loader.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	Loader.BackgroundTransparency = 1
	Loader.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Loader.BorderSizePixel = 0
	Loader.Position = UDim2.new(0.5, 0, 0.5, 0)
	Loader.Size = UDim2.new(1, 0, 1, 0)

	Icon.Name = Compkiller:_RandomString()
	Icon.Parent = Loader
	Icon.AnchorPoint = Vector2.new(0.5, 0.5)
	Icon.BackgroundTransparency = 1.000
	Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Icon.BorderSizePixel = 0
	Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
	Icon.Size = UDim2.new(0, 750, 0, 750)
	Icon.ZIndex = 100
	Icon.Image = IconId or Compkiller:_GetIcon("layers")
	Icon.ImageTransparency = 1

	Vignette.Name = Compkiller:_RandomString()
	Vignette.Parent = Loader
	Vignette.BackgroundTransparency = 1.000
	Vignette.BorderColor3 = Color3.fromRGB(36, 36, 36)
	Vignette.BorderSizePixel = 0
	Vignette.Size = UDim2.new(1, 0, 1, 0)
	Vignette.Image = "rbxassetid://18720640102"
	Vignette.ImageColor3 = Compkiller.Colors.Highlight
	Vignette.ImageTransparency = 1
	Vignette.AnchorPoint = Vector2.new(0.5,0.5)
	Vignette.Position = UDim2.fromScale(0.5,0.5)

	local Event = Instance.new("BindableEvent")

	if Compkiller.InstantLoading then

		Loader.BackgroundTransparency = 0.5
		Icon.ImageTransparency = 0
		Icon.Size = UDim2.new(0, 200, 0, 200)
		Vignette.ImageTransparency = 0.2

		task.spawn(function()

			task.wait(Duration or 0.1)

			Loader.BackgroundTransparency = 1
			Icon.ImageTransparency = 1
			Vignette.ImageTransparency = 1

			CompKiller:Destroy()
			Event:Fire()
		end)

		return {
			yield = function()
				return Event.Event:Wait()
			end
		}
	end

	Compkiller:_Animation(Loader,TweenInfo.new(0.55,Enum.EasingStyle.Quint),{
		BackgroundTransparency = 0.5
	})

	task.delay(0.5,function()
		Compkiller:_Animation(Icon,TweenInfo.new(0.75,Enum.EasingStyle.Quint),{
			ImageTransparency = 0.01,
			Size = UDim2.new(0, 200, 0, 200)
		})

		task.delay(0.25,function()
			Compkiller:_Animation(Vignette,TweenInfo.new(5),{
				ImageTransparency = 0.2
			})

			task.wait(Duration or 4.5)

			Compkiller:_Animation(Vignette,TweenInfo.new(3,Enum.EasingStyle.Quint,Enum.EasingDirection.InOut),{
				Size = UDim2.new(2, 0, 2, 0)
			})

			Compkiller:_Animation(Icon,TweenInfo.new(0.75,Enum.EasingStyle.Quint,Enum.EasingDirection.InOut),{
				ImageTransparency = 1,
			})

			Compkiller:_Animation(Loader,TweenInfo.new(1.5,Enum.EasingStyle.Quint,Enum.EasingDirection.InOut),{
				BackgroundTransparency = 1
			})

			task.delay(0.1,function()
				Compkiller:_Animation(Vignette,TweenInfo.new(1,Enum.EasingStyle.Quint,Enum.EasingDirection.InOut),{
					ImageTransparency = 1
				})

				task.wait(0.2)

				task.delay(3,function()
					CompKiller:Destroy()
				end)
			end)

			task.delay(0.6,function()
				Event:Fire()
			end)
		end)
	end)

	return {
		yield = function()
			return Event.Event:Wait()
		end
	}
end

function Compkiller.newNotify()
	if Compkiller.NOTIFY_CACHE then
		return Compkiller.NOTIFY_CACHE;
	end;

	local Notification = Instance.new("ScreenGui")
	local NotifyContainer = Instance.new("Frame")
	local UIListLayout = Instance.new("UIListLayout")

	Notification:SetAttribute(INSTANCE_ATTRIBUTE, true)
	Compkiller.NOTIFY_GUI = Notification
	Notification.Name = Compkiller:_RandomString()
	Notification.Parent = PlayerGui
	Notification.ResetOnSpawn = false
	Notification.ZIndexBehavior = Enum.ZIndexBehavior.Global

	NotifyContainer.Name = Compkiller:_RandomString()
	NotifyContainer.Parent = Notification
	NotifyContainer.AnchorPoint = Vector2.new(1, 0)
	NotifyContainer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	NotifyContainer.BackgroundTransparency = 1.000
	NotifyContainer.BorderColor3 = Color3.fromRGB(0, 0, 0)
	NotifyContainer.BorderSizePixel = 0
	NotifyContainer.Position = UDim2.new(1, -10, 0, 1)
	NotifyContainer.Size = UDim2.new(0, 100, 0, 100)

	UIListLayout.Parent = NotifyContainer
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 3)

	local LayoutREF = 0;

	Compkiller.NOTIFY_CACHE = {
		new = function(Notify: Notify) : NotifyPayback
			Notify = Compkiller.__CONFIG(Notify, {
				Icon = Compkiller:_GetIcon("bell"),
				Title = "Notification",
				Content = "Content",
				Duration = 3,
			});

			LayoutREF -= 5;

			local BlockFrame = Instance.new("Frame")
			local NotifyFrame = Instance.new("Frame")
			local UICorner = Instance.new("UICorner")
			local NotifyIcon = Instance.new("ImageLabel")
			local Header = Instance.new("TextLabel")
			local Body = Instance.new("TextLabel")
			local TimeLeftFrame = Instance.new("Frame")
			local UICorner_2 = Instance.new("UICorner")
			local TimeLeft = Instance.new("Frame")
			local UICorner_3 = Instance.new("UICorner")

			BlockFrame.Name = Compkiller:_RandomString()
			BlockFrame.Parent = NotifyContainer
			BlockFrame.AnchorPoint = Vector2.new(1, 0)
			BlockFrame.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
			BlockFrame.BackgroundTransparency = 1.000
			BlockFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			BlockFrame.BorderSizePixel = 0
			BlockFrame.ClipsDescendants = false
			BlockFrame.Size = UDim2.new(0, 200, 0, 0)
			BlockFrame.LayoutOrder = LayoutREF;

			NotifyFrame.Name = Compkiller:_RandomString()
			NotifyFrame.Parent = BlockFrame
			NotifyFrame.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
			NotifyFrame.BackgroundTransparency = 0.100
			NotifyFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			NotifyFrame.BorderSizePixel = 0
			NotifyFrame.ClipsDescendants = false
			NotifyFrame.Size = UDim2.new(1, 0, 1, -5)
			NotifyFrame.ZIndex = 2
			NotifyFrame.Position = UDim2.new(1,200,0,0)

			UICorner.CornerRadius = UDim.new(0, 4)
			UICorner.Parent = NotifyFrame

			NotifyIcon.Name = Compkiller:_RandomString()
			NotifyIcon.Parent = NotifyFrame
			NotifyIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			NotifyIcon.BackgroundTransparency = 1.000
			NotifyIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
			NotifyIcon.BorderSizePixel = 0
			NotifyIcon.Position = UDim2.new(0, 6, 0, 6)
			NotifyIcon.Size = UDim2.new(0, 25, 0, 25)
			NotifyIcon.ZIndex = 4
			NotifyIcon.Image = Compkiller:_GetIcon(Notify.Icon);

			Header.Name = Compkiller:_RandomString()
			Header.Parent = NotifyFrame
			Header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			Header.BackgroundTransparency = 1.000
			Header.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Header.BorderSizePixel = 0
			Header.Position = UDim2.new(0, 40, 0, 10)
			Header.Size = UDim2.new(1, -50, 0, 15)
			Header.ZIndex = 3
			Header.Font = Enum.Font.GothamBold
			Header.Text = Notify.Title
			Header.TextColor3 = Compkiller.Colors.SwitchColor
			Header.TextSize = 14.000
			Header.TextXAlignment = Enum.TextXAlignment.Left

			Body.Name = Compkiller:_RandomString()
			Body.Parent = NotifyFrame
			Body.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			Body.BackgroundTransparency = 1.000
			Body.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Body.BorderSizePixel = 0
			Body.Position = UDim2.new(0, 10, 0, 33)
			Body.Size = UDim2.new(1, -15, 0, 30)
			Body.ZIndex = 3
			Body.Font = Enum.Font.GothamMedium
			Body.Text = Notify.Content
			Body.TextColor3 = Compkiller.Colors.SwitchColor
			Body.TextSize = 12.000
			Body.TextTransparency = 0.500
			Body.TextXAlignment = Enum.TextXAlignment.Left
			Body.TextYAlignment = Enum.TextYAlignment.Top

			TimeLeftFrame.Name = Compkiller:_RandomString()
			TimeLeftFrame.Parent = NotifyFrame
			TimeLeftFrame.AnchorPoint = Vector2.new(0, 1)
			TimeLeftFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			TimeLeftFrame.BackgroundTransparency = 1.000
			TimeLeftFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			TimeLeftFrame.BorderSizePixel = 0
			TimeLeftFrame.Position = UDim2.new(0, 0, 1, 1)
			TimeLeftFrame.Size = UDim2.new(1, 0, 0, 5)
			TimeLeftFrame.ZIndex = 5

			UICorner_2.CornerRadius = UDim.new(0, 4)
			UICorner_2.Parent = TimeLeftFrame

			TimeLeft.Name = Compkiller:_RandomString()
			TimeLeft.Parent = TimeLeftFrame
			TimeLeft.BackgroundColor3 = Compkiller.Colors.Highlight
			TimeLeft.BorderColor3 = Color3.fromRGB(0, 0, 0)
			TimeLeft.BorderSizePixel = 0
			TimeLeft.Size = UDim2.new(0, 0, 1, 0)
			TimeLeft.ZIndex = 5

			UICorner_3.CornerRadius = UDim.new(0, 1)
			UICorner_3.Parent = TimeLeft

			local UpdateText = function()
				local TitleScale = TextService:GetTextSize(Header.Text,Header.TextSize,Header.Font,Vector2.new(math.huge,math.huge));
				local BodyScale = TextService:GetTextSize(Body.Text,Body.TextSize,Body.Font,Vector2.new(math.huge,math.huge));

				local MainX = (TitleScale.X >= BodyScale.X and TitleScale.X) or BodyScale.X;
				local MainY = TitleScale.Y + ((Body.Text:byte() and BodyScale.Y) or 1);

				if BlockFrame:GetAttribute('Already') then
					Compkiller:_Animation(BlockFrame,TweenInfo.new(0.3),{
						Size = UDim2.new(0,MainX + 55,0,MainY + 35)
					});
				else
					BlockFrame:SetAttribute('Already',true)
					BlockFrame.Size = UDim2.new(0, MainX + 45, 0, 0);

					Compkiller:_Animation(BlockFrame,TweenInfo.new(0.3),{
						Size = UDim2.new(0,MainX + 55,0,MainY + 35)
					});
				end;
			end;

			UpdateText();

			local Close = function()
				Compkiller:_Animation(NotifyFrame,TweenInfo.new(0.65,Enum.EasingStyle.Quint),{
					Position = UDim2.new(1,200,0,0)
				});

				task.wait(0.3);

				Compkiller:_Animation(BlockFrame,TweenInfo.new(0.3),{
					Size = UDim2.new(1,0,0,0)
				});

				task.wait(0.35)
				BlockFrame:Destroy();

			end;

			local Show = function()
				Compkiller:_Animation(NotifyFrame,TweenInfo.new(0.5,Enum.EasingStyle.Quint),{
					Position = UDim2.new(0,0,0,0)
				});
			end;

			if typeof(Notify.Duration) == 'number' and Notify.Duration ~= math.huge then
				Compkiller:_Animation(TimeLeft,TweenInfo.new(Notify.Duration + 0.2,Enum.EasingStyle.Linear),{
					Size = UDim2.new(1, 0, 1, 0)
				});

				return task.delay(0.25,function()
					Show();

					task.delay(Notify.Duration + 0.2,Close)
				end);
			end;

			Show();

			return {
				Title = function(self , new)
					Header.Text = new;
					UpdateText();
				end,

				Content = function(self , new)
					Body.Text = new;
					UpdateText();
				end,

				SetProgress = function(self , new , Time)
					new = tonumber(new) or 0
					new = math.clamp(new > 1 and new / 100 or new,0,1)
					if Time and Time <= 0 then
						TimeLeft.Size = UDim2.new(new, 0, 1, 0)
						UpdateText()
						return
					end
					Compkiller:_Animation(TimeLeft,TweenInfo.new(Time or 0.85,(Time and Enum.EasingStyle.Linear) or Enum.EasingStyle.Quint),{
						Size = UDim2.new(new, 0, 1, 0)
					});

					UpdateText();
				end,

				Close = Close,
			}
		end,
	};

	return Compkiller.NOTIFY_CACHE;
end;

local NeverZen = {_backend=Compkiller, Flags=Compkiller.Flags}
function Compkiller:Notification()
	return self.newNotify()
end

local function adaptPage(page, window)
	function page:AddSection(cfg)
		local section = self:DrawSection(cfg)
		local original = section.AddKeybind
		function section:AddKeybind(options)
			local cfg = table.clone(options or {})
			local callback = cfg.Callback
			local state = false
			local action = {}
			function action:GetValue() return state end
			function action:SetValue(value)
				state = value
				if callback then callback(value) end
			end
			cfg.Callback = function(key)
				Compkiller:_BindToggleKey(action,key)
				if cfg.Changed then cfg.Changed(key) end
			end
			local key = original(self,cfg)
			Compkiller:_BindToggleKey(action,cfg.Default)
			function key:IsActive() return state end
			window.Root.Destroying:Connect(function() Compkiller:_UnbindToggleKey(action) end)
			return key
		end
		return section
	end
	return page
end

local installAnimeOverlay
do
local writefile, makefolder = env.writefile, env.makefolder
local ANIME_OVERLAY_FRAMES_RAW_URL = "https://avernushub.vercel.app/b64.lua"
local ANIME_OVERLAY_FRAME_COUNT = 0
local ANIME_OVERLAY_FRAME_DURATION = 1 / 30
local cachedAnimeOverlayFrames

local function loadAnimeOverlayFrames()
	if cachedAnimeOverlayFrames then return cachedAnimeOverlayFrames end

	local ok, frames = pcall(function()
		return loadstring(game:HttpGet(ANIME_OVERLAY_FRAMES_RAW_URL))()
	end)
	if not ok then
		error("[AvernusLib] Could not download/execute animation module: " .. tostring(frames), 2)
	end
	if type(frames) ~= "table" or #frames < 1 then
		error("[AvernusLib] Animation module must return a non-empty table of Base64 frames", 2)
	end
	local sourceFrameCount = #frames
	for frameIndex = 1, sourceFrameCount do
		if type(frames[frameIndex]) ~= "string" then
			error("[AvernusLib] Missing/invalid animation frame " .. tostring(frameIndex), 2)
		end
	end

	ANIME_OVERLAY_FRAME_COUNT = sourceFrameCount
	cachedAnimeOverlayFrames = frames
	return cachedAnimeOverlayFrames
end

local ANIME_OVERLAY_ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local ANIME_OVERLAY_LOOKUP = {}
for i = 1, #ANIME_OVERLAY_ALPHABET do
	ANIME_OVERLAY_LOOKUP[string.byte(ANIME_OVERLAY_ALPHABET, i)] = i - 1
end

local function decodeAnimeOverlayBase64(data)
	local chunks = {}
	local chunkCount = 0
	local bytes = table.create(256)
	local byteCount = 0
	local buffer = 0
	local bitCount = 0
	local unpackValues = table.unpack or unpack

	local function flushBytes()
		if byteCount == 0 then return end
		chunkCount += 1
		chunks[chunkCount] = string.char(unpackValues(bytes, 1, byteCount))
		table.clear(bytes)
		byteCount = 0
	end

	for i = 1, #data do
		local value = ANIME_OVERLAY_LOOKUP[string.byte(data, i)]
		if value ~= nil then
			buffer = buffer * 64 + value
			bitCount += 6
			if bitCount >= 8 then
				bitCount -= 8
				byteCount += 1
				bytes[byteCount] = math.floor(buffer / (2 ^ bitCount)) % 256
				buffer = buffer % (2 ^ bitCount)
				if byteCount >= 256 then flushBytes() end
			end
		end
	end
	flushBytes()
	return table.concat(chunks)
end

local cachedAnimeOverlayAssets
local function getAnimeOverlayAssets()
	if cachedAnimeOverlayAssets then return cachedAnimeOverlayAssets end
	if type(writefile) ~= "function" then
		return nil, "writefile is not available in this executor"
	end

	local assetLoaders = {}
	if type(getcustomasset) == "function" then table.insert(assetLoaders, getcustomasset) end
	if type(getsynasset) == "function" and getsynasset ~= getcustomasset then
		table.insert(assetLoaders, getsynasset)
	end
	if #assetLoaders == 0 then
		return nil, "getcustomasset/getsynasset is not available in this executor"
	end
	if type(makefolder) == "function" then pcall(makefolder, "AvernusLib") end

	local assets = {}
	local assetByPayload = {}
	local encodedFrames = loadAnimeOverlayFrames()
	for frameIndex, encodedFrame in ipairs(encodedFrames) do
		local loadedAsset = assetByPayload[encodedFrame]
		if not loadedAsset then
			local imageData = decodeAnimeOverlayBase64(encodedFrame)
			local fileName = string.format("MalfoidAnimation_Original180_v5_Frame_%03d.png", frameIndex)
			local imagePath = "AvernusLib/" .. fileName
			local wrote, writeResult = pcall(writefile, imagePath, imageData)
			if not wrote or writeResult == false then
				imagePath = "AvernusLib_" .. fileName
				wrote, writeResult = pcall(writefile, imagePath, imageData)
			end
			if not wrote or writeResult == false then
				return nil, "could not write animation frame " .. tostring(frameIndex)
			end

			for _, loader in ipairs(assetLoaders) do
				local ok, asset = pcall(loader, imagePath)
				if ok and type(asset) == "string" and asset ~= "" then
					loadedAsset = asset
					break
				end
			end
			if not loadedAsset then
				return nil, "getcustomasset/getsynasset could not load animation frame " .. tostring(frameIndex)
			end
			assetByPayload[encodedFrame] = loadedAsset
		end
		assets[frameIndex] = loadedAsset
	end

	cachedAnimeOverlayAssets = assets
	return assets
end

installAnimeOverlay = function(WindowSignal, config, section)
	local destroyed = false
	local Services = {UserInputService=UserInputService, ContentProvider=game:GetService("ContentProvider")}
	local UI = {}
	function UI.new(class, props)
		if destroyed then error("Window closed") end
		local item = Instance.new(class)
		for key,value in pairs(props) do
			if key ~= "Parent" then item[key] = value end
		end
		item.Parent = props.Parent
		return item
	end
	local NeverZen = {ProtectGui=Compkiller.ProtectGui}
	function NeverZen:RandomString() return Compkiller:_RandomString() end
	function NeverZen:SafeParent(gui)
		gui.Parent = WindowSignal.Root.Parent
	end
	local AnimeImageOptions = typeof(config.AnimeImage) == "table" and config.AnimeImage or {};
	local AnimeImageDefault = config.AnimeImage == true or AnimeImageOptions.Default == true or AnimeImageOptions.Enabled == true;
	local AnimeImageAspectRatio = 1327 / 1920;
	local animeImageGui = nil;
	local animeImageLabel = nil;
	local animeDragging = false;
	local animeAnimationAssets = nil;
	local animeAnimationLabels = {};
	local animeAnimationConnection = nil;
	local animeFrameIndex = 1;
	local animeFrameAccumulator = 0;
	local animeImageVisible = false;
	local animeImageBasePosition = AnimeImageOptions.Position or UDim2.new(1, -24, 1, -24);
	local configuredAnimeSize = AnimeImageOptions.Size;
	local animeImageHeight = math.clamp(tonumber(AnimeImageOptions.Height) or (typeof(configuredAnimeSize) == "UDim2" and configuredAnimeSize.Y.Offset > 0 and configuredAnimeSize.Y.Offset or 450), 160, 520);
	local animeImageSize = configuredAnimeSize or UDim2.fromOffset(math.floor(animeImageHeight * AnimeImageAspectRatio + 0.5), animeImageHeight);
	local animeImageDraggable = AnimeImageOptions.Draggable == true;
	local setAnimeImageSwitch = nil;
	local setAnimeDraggableSwitch = nil;
	local setAnimeSizeSlider = nil;
	WindowSignal.AnimeImageVisible = false;
	WindowSignal.AnimeImageHeight = animeImageHeight;
	WindowSignal.AnimeImagePosition = animeImageBasePosition;
	WindowSignal.AnimeImageDraggable = animeImageDraggable;
	local connections = {};
	local dragInteractions = {};
	local function bind(signal, fn)
		local connection = signal:Connect(fn);
		table.insert(connections, connection);
		return connection;
	end;

	local function addDrag(handler)
		table.insert(dragInteractions, handler);
	end;

	bind(Services.UserInputService.InputChanged, function(input)
		if #dragInteractions == 0 then return end;
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end;
		for i = #dragInteractions, 1, -1 do
			local handler = dragInteractions[i];
			if handler and handler.update then
				handler.update(input.Position);
			end
		end
	end);

	bind(Services.UserInputService.InputEnded, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end;
		for i = #dragInteractions, 1, -1 do
			local handler = dragInteractions[i];
			table.remove(dragInteractions, i);
			if handler and handler.release then
				pcall(handler.release);
			end
		end
	end);
	local function clampAnimeImagePosition(position)
		if typeof(position) ~= "UDim2" or not animeImageLabel then return position end
		local ok, viewport = pcall(function()
			return workspace.CurrentCamera.ViewportSize
		end)
		if not ok or not viewport then return position end
		local size = Vector2.new(
			animeImageSize.X.Scale * viewport.X + animeImageSize.X.Offset,
			animeImageSize.Y.Scale * viewport.Y + animeImageSize.Y.Offset
		)
		if size.X <= 0 or size.Y <= 0 then size = animeImageLabel.AbsoluteSize end
		if size.X <= 0 or size.Y <= 0 then
			size = Vector2.new(math.floor(animeImageHeight * AnimeImageAspectRatio + 0.5), animeImageHeight)
		end
		local anchor = animeImageLabel.AnchorPoint
		local x = position.X.Scale * viewport.X + position.X.Offset
		local y = position.Y.Scale * viewport.Y + position.Y.Offset
		local minX = size.X * anchor.X
		local maxX = viewport.X - size.X * (1 - anchor.X)
		local minY = size.Y * anchor.Y
		local maxY = viewport.Y - size.Y * (1 - anchor.Y)
		if maxX < minX then maxX = minX end
		if maxY < minY then maxY = minY end
		x = math.clamp(x, minX, maxX)
		y = math.clamp(y, minY, maxY)
		return UDim2.new(
			position.X.Scale, x - position.X.Scale * viewport.X,
			position.Y.Scale, y - position.Y.Scale * viewport.Y
		)
	end

	local function setAnimeImagePosition(position)
		if typeof(position) ~= "UDim2" then return false end
		if animeImageLabel then position = clampAnimeImagePosition(position) end
		animeImageBasePosition = position
		WindowSignal.AnimeImagePosition = position
		if animeImageLabel and not animeDragging then animeImageLabel.Position = position end
		return true
	end

	local function setAnimeImageHeight(height, skipSwitchSync)
		local value = math.clamp(math.floor((tonumber(height) or animeImageHeight) + 0.5), 160, 520)
		animeImageHeight = value
		animeImageSize = UDim2.fromOffset(math.floor(value * AnimeImageAspectRatio + 0.5), value)
		WindowSignal.AnimeImageHeight = value
		if animeImageLabel then
			animeImageLabel.Size = animeImageSize
			animeImageBasePosition = clampAnimeImagePosition(animeImageBasePosition)
			animeImageLabel.Position = animeImageBasePosition
			WindowSignal.AnimeImagePosition = animeImageBasePosition
		end
		if not skipSwitchSync and setAnimeSizeSlider then pcall(setAnimeSizeSlider, value) end
		return value
	end

	local function setAnimeImageDraggable(value, skipSwitchSync)
		animeImageDraggable = value and true or false
		WindowSignal.AnimeImageDraggable = animeImageDraggable
		if animeImageLabel then animeImageLabel.Active = animeImageDraggable end
		if not skipSwitchSync and setAnimeDraggableSwitch then pcall(setAnimeDraggableSwitch, animeImageDraggable) end
		return true
	end

	local function stopAnimeImageAnimation()
		if animeAnimationConnection then
			pcall(function() animeAnimationConnection:Disconnect() end)
			animeAnimationConnection = nil
		end
	end

	local function setAnimeAnimationFrame(index)
		if not animeAnimationAssets or not animeAnimationLabels then return false end
		local normalized = ((index - 1) % ANIME_OVERLAY_FRAME_COUNT) + 1
		local nextLabel = animeAnimationLabels[normalized]
		if not nextLabel or not nextLabel.Parent then return false end

		nextLabel.Size = animeImageSize
		nextLabel.Position = animeImageBasePosition
		
		for _, frameLabel in ipairs(animeAnimationLabels) do
			if frameLabel ~= nextLabel and (frameLabel.Visible or frameLabel.Active) then
				frameLabel.Visible = false
				frameLabel.Active = false
			end
		end
		nextLabel.Active = animeImageDraggable
		nextLabel.Visible = true
		animeImageLabel = nextLabel
		WindowSignal.AnimeImage = animeImageLabel
		animeFrameIndex = normalized
		WindowSignal.AnimeImageFrame = normalized
		return true
	end

	local function startAnimeImageAnimation()
		if animeAnimationConnection or not animeImageVisible or not animeImageGui or not animeImageGui.Enabled
			or not animeImageLabel or not animeImageLabel.Parent or not animeAnimationAssets then return end
		local ok, connection = pcall(function()
			return RunService.RenderStepped:Connect(function(deltaTime)
				if destroyed or not animeImageVisible or not animeImageGui or not animeImageGui.Enabled
					or not animeImageLabel or not animeImageLabel.Parent then
					stopAnimeImageAnimation()
					return
				end
				animeFrameAccumulator += deltaTime
				local framesToAdvance = math.floor(animeFrameAccumulator / ANIME_OVERLAY_FRAME_DURATION)
				if framesToAdvance <= 0 then return end
				animeFrameAccumulator -= framesToAdvance * ANIME_OVERLAY_FRAME_DURATION
				setAnimeAnimationFrame(animeFrameIndex + framesToAdvance)
			end)
		end)
		if ok then animeAnimationConnection = connection end
	end

	local function createAnimeOverlay()
		local imageAssets, assetError = getAnimeOverlayAssets()
		if not imageAssets then error(assetError or "failed to load linked anime animation") end
		animeAnimationAssets = imageAssets
		animeAnimationLabels = {}

		animeImageGui = UI.new("ScreenGui", {
			Name = "Avernus_AnimeOverlay_" .. NeverZen:RandomString(),
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Global,
			DisplayOrder = AnimeImageOptions.DisplayOrder or 51,
		})
		NeverZen:SafeParent(animeImageGui)
		NeverZen.ProtectGui(animeImageGui)

		animeImageBasePosition = clampAnimeImagePosition(animeImageBasePosition)

		local function bindAnimeImageDrag(imageLabel)
			bind(imageLabel.InputBegan, function(input)
				if destroyed or not animeImageVisible or not animeImageDraggable or animeDragging then return end
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
				local startInput = input.Position
				local startPosition = imageLabel.Position
				animeImageLabel = imageLabel
				WindowSignal.AnimeImage = imageLabel
				animeDragging = true
				addDrag({
					update = function(position)
						if not animeDragging or not animeImageLabel or not animeImageLabel.Parent then return end
						local delta = position - startInput
					local nextPosition = UDim2.new(
						startPosition.X.Scale, startPosition.X.Offset + delta.X,
						startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
						)
						animeImageBasePosition = clampAnimeImagePosition(nextPosition)
						if animeImageLabel and animeImageLabel.Parent then animeImageLabel.Position = animeImageBasePosition end
						WindowSignal.AnimeImagePosition = animeImageBasePosition
					end,
					release = function()
						if not animeDragging then return end
						animeDragging = false
						if animeImageLabel and animeImageLabel.Parent then
							animeImageBasePosition = animeImageLabel.Position
							WindowSignal.AnimeImagePosition = animeImageBasePosition
						end
					end,
				})
			end)
		end

		for frameIndex, asset in ipairs(imageAssets) do
			local imageLabel = UI.new("ImageLabel", {
				Name = "AnimeCharacterFrame_" .. tostring(frameIndex),
				Parent = animeImageGui,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AnchorPoint = AnimeImageOptions.AnchorPoint or Vector2.new(1, 1),
				Position = animeImageBasePosition,
				Size = animeImageSize,
				Image = asset,
				ImageTransparency = AnimeImageOptions.Transparency or 0,
				ScaleType = Enum.ScaleType.Fit,
				ClipsDescendants = false,
				ZIndex = 1,
				Active = frameIndex == 1 and animeImageDraggable,
				Visible = frameIndex == 1,
			})
			table.insert(animeAnimationLabels, imageLabel)
			bindAnimeImageDrag(imageLabel)
		end
		animeImageLabel = animeAnimationLabels[1]
		if not animeImageLabel then error("no animation frames were loaded") end
		WindowSignal.AnimeImage = animeImageLabel
		animeFrameIndex = 1
		animeFrameAccumulator = 0

		local preloadFailure = nil
		Services.ContentProvider:PreloadAsync(animeAnimationLabels, function(contentId, status)
			if status ~= Enum.AssetFetchStatus.Success and not preloadFailure then
				preloadFailure = tostring(contentId) .. " (" .. tostring(status) .. ")"
			end
		end)
		if preloadFailure then
			error("could not preload all animation frames: " .. preloadFailure)
		end

		setAnimeAnimationFrame(1)
	end

	local function setAnimeImageVisible(value, skipSwitchSync)
		if destroyed then return false end
		local visible = value and true or false
		if visible then
			if not animeImageGui or not animeImageGui.Parent then
				local ok, err = pcall(createAnimeOverlay)
				if not ok then
					if animeImageGui then pcall(function() animeImageGui:Destroy() end) end
					animeImageGui = nil
					animeImageLabel = nil
					animeAnimationLabels = {}
					animeAnimationAssets = nil
					WindowSignal.AnimeImage = nil
					warn("[AvernusLib] Could not show the linked anime image: " .. tostring(err))
					return false
				end
			end
			animeImageGui.Enabled = true
		else
			animeDragging = false
			if animeImageGui then animeImageGui.Enabled = false end
		end
		animeImageVisible = visible
		WindowSignal.AnimeImageVisible = visible
		if visible then
			animeFrameIndex = 1
			animeFrameAccumulator = 0
			setAnimeAnimationFrame(1)
			startAnimeImageAnimation()
		else
			stopAnimeImageAnimation()
		end
		if not skipSwitchSync and setAnimeImageSwitch then pcall(setAnimeImageSwitch, visible) end
		return true
	end

	function WindowSignal:SetAnimeImageVisible(value)
		return setAnimeImageVisible(value, false)
	end

	function WindowSignal:ToggleAnimeImage()
		return setAnimeImageVisible(not animeImageVisible, false)
	end

	function WindowSignal:SetAnimeImageSize(height)
		return setAnimeImageHeight(height, false)
	end
	WindowSignal.SetAnimeImageHeight = WindowSignal.SetAnimeImageSize

	function WindowSignal:SetAnimeImagePosition(position)
		return setAnimeImagePosition(position)
	end

	function WindowSignal:ResetAnimeImagePosition()
		return setAnimeImagePosition(AnimeImageOptions.Position or UDim2.new(1, -24, 1, -24))
	end

	function WindowSignal:SetAnimeImageDraggable(value)
		return setAnimeImageDraggable(value, false)
	end

	WindowSignal.SetAnimeImage = WindowSignal.SetAnimeImageVisible

	local function cleanup()
		for _,connection in ipairs(connections) do connection:Disconnect() end
		table.clear(connections)
		table.clear(dragInteractions)
		stopAnimeImageAnimation()
		animeDragging = false
		animeAnimationAssets = nil
		animeAnimationLabels = {}
		if animeImageGui then
			pcall(function() animeImageGui:Destroy() end)
			animeImageGui = nil
			animeImageLabel = nil
		end
		animeImageVisible = false
		WindowSignal.AnimeImageVisible = false

		WindowSignal.AnimeImage = nil
	end
	WindowSignal.Root.Destroying:Connect(function()
		destroyed = true
		cleanup()
	end)

	local control, busy, wanted
	local function request(value)
		wanted = value
		if destroyed or busy then return end
		busy = true
		while not destroyed and wanted ~= animeImageVisible do
			local ok = setAnimeImageVisible(wanted, true)
			if not ok then
				wanted = false
				if not destroyed and control:GetValue() then control:SetValue(false) end
				break
			end
		end
		busy = false
		if destroyed then cleanup() end
	end
	control = section:AddToggle({
		Name="Hentai Girl", Flag="AnimeOverlay", Default=AnimeImageDefault,
		Callback=function(value)
			if control and control:GetValue() == value then request(value) end
		end
	})
	setAnimeImageSwitch = function(value)
		if not destroyed and control:GetValue() ~= value then control:SetValue(value) end
	end
	if AnimeImageDefault then task.spawn(request,true) end
	return function() control:SetValue(AnimeImageDefault) end
end
end

local function installSettings(window,config)
    local backend,configs = Compkiller,window.ConfigManager
    local tab = window:DrawTab({Name="Settings",Icon="settings"})
    window.SettingsEntry = window.Tabs[#window.Tabs]
    window.SettingsEntry.Root.LayoutOrder = 1000000
    local appearance = tab:DrawSection({Name="Interface",Position="left"})
        local fontEntries = {
            {"Builder Sans", "BuilderSans"},
            {"Roboto Mono", "RobotoMono"}, {"Roboto", "Roboto"},
            {"Roboto Condensed", "RobotoCondensed"}, {"Gotham", "Gotham"},
            {"Gotham Medium", "GothamMedium"}, {"Gotham Bold", "GothamBold"},
            {"Source Sans", "SourceSans"}, {"Source Sans Bold", "SourceSansBold"},
            {"Source Sans Light", "SourceSansLight"}, {"Code", "Code"},
            {"Arial", "Arial"}, {"Arial Bold", "ArialBold"},
            {"Ubuntu", "Ubuntu"}, {"Nunito", "Nunito"},
            {"Oswald", "Oswald"}, {"Merriweather", "Merriweather"},
            {"Garamond", "Garamond"}, {"Bodoni", "Bodoni"},
            {"Bangers", "Bangers"}, {"Fredoka One", "FredokaOne"},
            {"Josefin Sans", "JosefinSans"}, {"Kalam", "Kalam"},
            {"Patrick Hand", "PatrickHand"}, {"Permanent Marker", "PermanentMarker"},
            {"Special Elite", "SpecialElite"}, {"Denk One", "DenkOne"},
            {"Titillium Web", "TitilliumWeb"}, {"Sarpanch", "Sarpanch"},
            {"Arcade", "Arcade"}, {"Cartoon", "Cartoon"},
            {"Fantasy", "Fantasy"}, {"Sci-Fi", "SciFi"},
            {"Highway", "Highway"}, {"Creepster", "Creepster"},
        }
    local fonts,fontNames = {},{}
    for _,entry in ipairs(fontEntries) do
        local ok,font = pcall(function() return Enum.Font[entry[2]] end)
        if ok and font then
            fonts[entry[1]]=font
            table.insert(fontNames,entry[1])
        end
    end
    local currentFont
    local function applyFont(object)
        if currentFont and (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
            object.Font = currentFont
        end
    end
    window.Root.DescendantAdded:Connect(function(object)
        if currentFont then task.defer(applyFont,object) end
    end)
    local originalAccent,originalKey = backend.Colors.Highlight,config.Keybind
    local fontControl = appearance:AddDropdown({Name="Font",Flag="InterfaceFont",Default="Gotham Medium",
        Values=fontNames,
        Callback=function(name)
            currentFont = fonts[name] or fonts["Gotham Medium"]
            for _,object in ipairs(window.Root:GetDescendants()) do applyFont(object) end
        end})
    local accentControl = appearance:AddColorPicker({Name="Accent Color",Flag="AccentColor",Default=backend.Colors.Highlight,
        Callback=function(color)
            if color ~= backend.Colors.Highlight then
                backend:ChangeHighlightColor(color)
                backend:RefreshCurrentColor()
            end
        end})
    local keyControl = appearance:AddKeybind({Name="Toggle Menu",Flag="MenuKeybind",Default=config.Keybind,
        Blacklist={"MouseLeft","MouseRight"},Callback=function(key) config.Keybind=key end})

    local scaleControl = appearance:AddSlider({
        Name="UI Scale", Flag="InterfaceScale", Min=75, Max=125, Default=100, Type="%",
        Callback=function(value)
            window.UIScale.Scale = math.clamp(value,75,125)/100
        end
    })
    local initialParticles = not not config.Particles
    local particles
    particles = appearance:AddToggle({
        Name="Particles", Flag="InterfaceParticles", Default=initialParticles,
        Callback=function(enabled)
            if window.Root.Parent and particles and particles:GetValue() == enabled then
                window:SetParticles(enabled)
            end
        end
    })
    window.ParticlesControl = particles
    local actions = tab:DrawSection({Name="Actions",Position="right"})
    local resetOverlay = installAnimeOverlay(window,config,actions)
    local reset = false
    actions:AddButton({Name="Reset Window Position",Icon="move",Callback=function()
        window:ResetPosition()
    end})
    actions:AddButton({Name="Reset Settings",Icon="rotate-ccw",Callback=function()
        reset = true
        backend:_CloseOverlays(window.Root)
        fontControl:SetValue("Gotham Medium")
        accentControl:SetValue(originalAccent,0)
        keyControl:SetValue(originalKey)
        scaleControl:SetValue(100)
        particles:SetValue(initialParticles)
        resetOverlay()
        window:ResetSize()
        window:ResetPosition()
    end})
    actions:AddButton({Name="Unload UI",Icon="power",Callback=function()
        if not window.Root.Parent then return end
        backend:_CloseOverlays(window.Root)
        if #backend.Windows <= 1 then
            backend:Unload()
        else
            local index = table.find(backend.Windows,window.Root)
            if index then table.remove(backend.Windows,index) end
            window.Root:Destroy()
        end
    end})

    task.delay(2.5, function()
        if reset or not window.Root.Parent then return end
        local names = configs:GetConfigs()
        for name, enabled in pairs(configs:GetAutoLoadMap()) do
            if enabled and table.find(names,name) then
                configs:LoadConfig(name)
                break
            end
        end
    end)
end

function NeverZen.new(options)
	local config = table.clone(options or {})
	config.Keybind = config.Keybind or Enum.KeyCode.LeftAlt
	local window = createWindow(config)
	window.ConfigFolder = config.ConfigFolder or "NeverZen"
	window.ConfigManager = Compkiller:ConfigManager({Directory=window.ConfigFolder,Config="Configs"})

	function window:AddTab(options)
		local tab, container, page = {}, nil, nil
		local settings = table.clone(options or {})
		function tab:AddSubTab(info)
			assert(not page,"Use AddSection on a subtab once the tab has subtabs")
			if not container then container = window:DrawContainerTab(settings) window:_OpenFirstPage() end
			return adaptPage(container:DrawTab(table.clone(info or {})),window)
		end
		function tab:AddSection(info)
			assert(not container,"Call AddSection on the desired subtab")
			if not page then page = adaptPage(window:DrawTab(settings),window) window:_OpenFirstPage() end
			return page:AddSection(info)
		end
		return tab
	end

	local layer, connection
	local function clearParticles()
		if connection then connection:Disconnect() connection = nil end
		if layer then layer:Destroy() layer = nil end
	end
	function window:SetParticles(on)
		on = not not on
		if self.ParticlesControl and self.ParticlesControl:GetValue() ~= on then
			self.ParticlesControl:SetValue(on)
		end
		if not on then clearParticles() return end
		if layer then return end
		layer = Instance.new("Frame")
		layer.Name = "Particles"
		layer.BackgroundTransparency = 1
		layer.Size = UDim2.fromScale(1,1)
		layer.ClipsDescendants = true
		layer.ZIndex = 10
		layer.Active = false
		layer.Parent = window.Frame
		local rng, dots = Random.new(), {}
		local tau = 2*math.pi
		local function place(p)
			p.x = rng:NextNumber(0.02,0.98)
			p.phase = rng:NextNumber(0,tau)
			p.dx, p.dy = 0,0
		end
		local function makeDot(i)
			local dot = Instance.new("Frame")
			local near = i%5 == 0
			local size = near and 3 or (i%2 == 0 and 2 or 1)
			dot.Name = "Dust"
			dot.AnchorPoint = Vector2.new(0.5,0.5)
			dot.Size = UDim2.fromOffset(size,size)
			dot.BackgroundTransparency = 1
			dot.BackgroundColor3 = Color3.fromRGB(190,190,190)
			dot.BorderSizePixel = 0
			dot.ZIndex = layer.ZIndex
			dot.Active = false
			if size > 1 then
				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(1,0)
				corner.Parent = dot
			end
			dot.Parent = layer
			local p = {
				view=dot, y=rng:NextNumber(), speed=rng:NextNumber(4,8)+size*2,
				radius=rng:NextNumber(6,15), rate=rng:NextNumber(0.32,0.72),
				alpha=near and rng:NextNumber(0.10,0.18) or rng:NextNumber(0.19,0.38)
			}
			place(p)
			dots[i] = p
		end
		local time, count, opacity = 0,0,0
		local function render(dt)
			local size = layer.AbsoluteSize
			local factor = window.UIScale.Scale
			local width,height = size.X/factor,size.Y/factor
			if width < 2 or height < 2 then return end
			dt = math.min(dt,0.05)
			opacity = math.clamp(opacity + (window.IsOpen and 3 or -7)*dt,0,1)
			if opacity == 0 then layer.Visible = false return end
			if not layer.Visible then layer.Visible = true end
			time += dt
			local wanted = math.clamp(math.round(width*height/6000),14,64)
			if count ~= wanted then
				for i=count+1,wanted do
					if not dots[i] then makeDot(i) end
					dots[i].view.Visible = true
				end
				for i=wanted+1,count do dots[i].view.Visible = false end
				count = wanted
			end
			local mx,my = -1000,-1000
			if UserInputService.MouseEnabled then
				local mouse = UserInputService:GetMouseLocation()
				local pos = layer.AbsolutePosition
				mx,my = (mouse.X-pos.X)/factor,(mouse.Y-pos.Y)/factor
			end
			local follow = 1-math.exp(-7*dt)
			for i=1,count do
				local p = dots[i]
				p.y -= dt*p.speed/height
				if p.y <= 0 then p.y += 1 place(p) end
				local phase = p.phase + time*p.rate
				local x = width*p.x + math.sin(phase)*p.radius + math.sin(time*0.22)*6
				local y = height*p.y
				local dx,dy = x-mx,y-my
				local d2 = dx*dx+dy*dy
				local push = d2 < 6400 and 0.62*(1-math.sqrt(d2)/80)^2 or 0
				p.dx += (dx*push-p.dx)*follow
				p.dy += (dy*push-p.dy)*follow
				x,y = x+p.dx,y+p.dy
				local edge = math.clamp(math.min(x,y,width-x,height-y)/32,0,1)
				local fade = edge*edge*(3-2*edge)
				p.view.Position = UDim2.fromOffset(math.round(x),math.round(y))
				p.view.BackgroundTransparency = 1-opacity*fade*p.alpha*(0.82+0.18*math.sin(phase*1.7))
			end
		end
		connection = RunService.RenderStepped:Connect(render)
	end
	window.Root.Destroying:Connect(function()
		clearParticles()
	end)
	window:SetParticles(config.Particles)
	installSettings(window,config)
	return window
end

return NeverZen
