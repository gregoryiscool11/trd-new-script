-- Total Roblox Drama - Combined Vote Logger, Statue ESP & Bag ESP GUI
-- Votes: workspace.Chart.ChartGui.Store.Players.<Username>.Votes.<1..13>.Value (voter from .char)
-- Statue ESP: workspace.MainMap > [any descendant] > StatueScript
-- Bag ESP: workspace.MainMap > [any descendant] matching "BagScript" or "bag"
-- Avatar tab: build any look from catalog items (client side only)

-- The intro. Players can turn it on or off in Settings; INTRO is what they get before
-- they pick. INTRO_MUSIC is any public Roblox audio ID; leave it empty for no music.
local INTRO = true
local INTRO_MUSIC = ""

-- Where shared outfits are sent. You can switch to your own ntfy server if this gets popular.
local SHARE_SERVER = "https://ntfy.sh"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local function getGuiParent()
	local ok, parent = pcall(function()
		return gethui and gethui()
	end)
	if ok and parent then
		return parent
	end
	return CoreGui
end

local guiParent = getGuiParent()

-- Clean up previous instances
for _, name in ipairs({ "TRDVoteLoggerGui", "TRDStatueTracerGui", "TRDStatueHighlightGui", "TRDStatueESPGui", "TRDCombinedGui", "TRDIntroGui" }) do
	local old = guiParent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

for _, name in ipairs({ "TRDStatueHighlight", "TRDBagHighlight" }) do
	local old = Workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- Build Combined GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TRDCombinedGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 560, 0, 340)
MainFrame.Position = UDim2.new(0.5, -280, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

MainFrame.Visible = false -- shown once everything is built

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(65, 70, 85)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Top Bar (Drag Handle)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 12)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 110, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Blizzard"
TitleLabel.TextColor3 = Color3.fromRGB(240, 244, 255)
TitleLabel.TextSize = 17
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local ClearBtn = Instance.new("TextButton")
ClearBtn.Size = UDim2.new(0, 54, 0, 24)
ClearBtn.Position = UDim2.new(1, -96, 0.5, -12)
ClearBtn.BackgroundColor3 = Color3.fromRGB(58, 63, 78)
ClearBtn.Text = "Clear"
ClearBtn.TextColor3 = Color3.fromRGB(230, 235, 245)
ClearBtn.TextSize = 12
ClearBtn.Font = Enum.Font.GothamMedium
ClearBtn.Parent = TopBar

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(0, 5)
ClearCorner.Parent = ClearBtn

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 28, 0, 24)
MinimizeBtn.Position = UDim2.new(1, -36, 0.5, -12)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(72, 79, 98)
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextSize = 16
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.Parent = TopBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 5)
MinCorner.Parent = MinimizeBtn

-- Content Container (hidden on minimize)
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, 0, 1, -38)
ContentFrame.Position = UDim2.new(0, 0, 0, 38)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 120, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = ContentFrame

local PageTitle = Instance.new("TextLabel")
PageTitle.Size = UDim2.new(1, -144, 0, 28)
PageTitle.Position = UDim2.new(0, 132, 0, 4)
PageTitle.BackgroundTransparency = 1
PageTitle.TextColor3 = Color3.fromRGB(240, 244, 255)
PageTitle.TextSize = 16
PageTitle.Font = Enum.Font.GothamBold
PageTitle.TextXAlignment = Enum.TextXAlignment.Left
PageTitle.Parent = ContentFrame

-- Footer
local FooterLabel = Instance.new("TextLabel")
FooterLabel.Size = UDim2.new(1, -8, 0, 16)
FooterLabel.Position = UDim2.new(0, 4, 1, -20)
FooterLabel.BackgroundTransparency = 1
FooterLabel.Text = "TikTok: gregstrd"
FooterLabel.TextColor3 = Color3.fromRGB(140, 148, 170)
FooterLabel.TextSize = 11
FooterLabel.Font = Enum.Font.Gotham
FooterLabel.Parent = Sidebar

-- Lets the search bar open the right sub-list before showing a result
local SearchReveal = {}

-- Tabs
local function addCorner(object, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = object
end

local function makeTabButton(text, order)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -16, 0, 25)
	button.Position = UDim2.new(0, 8, 0, 8 + (order - 1) * 28)
	button.BorderSizePixel = 0
	button.Text = text
	button.TextSize = 13
	button.Font = Enum.Font.GothamBold
	button.TextXAlignment = Enum.TextXAlignment.Left
	button.Parent = Sidebar
	addCorner(button, 7)

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 10)
	padding.Parent = button
	return button
end

local function makePage()
	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, -120, 1, -36)
	page.Position = UDim2.new(0, 120, 0, 36)
	page.BackgroundTransparency = 1
	page.Parent = ContentFrame
	return page
end

local MainTabBtn = makeTabButton("Main", 1)
local AutoplayTabBtn = makeTabButton("Autoplay", 2)
local SkinsTabBtn = makeTabButton("Skins", 3)
local AvatarTabBtn = makeTabButton("Avatar", 4)
local NameTabBtn = makeTabButton("Name", 5)
local TeamersTabBtn = makeTabButton("Teamers", 6)
local LogsTabBtn = makeTabButton("Notify Votes", 7)
local SettingsTabBtn = makeTabButton("Settings", 8)
LogsTabBtn.TextSize = 11
local MainPage = makePage()
local LogsPage = makePage()
local TeamersPage = makePage()
local SkinsPage = makePage()
local AvatarPage = makePage()
local NamePage = makePage()
local SettingsPage = makePage()
local AutoplayPage = makePage()

local unreadVotes = 0

local function showTab(name)
	PageTitle.Text = name
	local onLogs = name == "Notify Votes"
	MainPage.Visible = name == "Main"
	TeamersPage.Visible = name == "Teamers"
	SkinsPage.Visible = name == "Skins"
	AvatarPage.Visible = name == "Avatar"
	NamePage.Visible = name == "Name"
	SettingsPage.Visible = name == "Settings"
	AutoplayPage.Visible = name == "Autoplay"
	LogsPage.Visible = onLogs
	ClearBtn.Visible = onLogs

	for button, active in pairs({ [MainTabBtn] = name == "Main", [TeamersTabBtn] = name == "Teamers", [SkinsTabBtn] = name == "Skins", [AvatarTabBtn] = name == "Avatar", [NameTabBtn] = name == "Name", [SettingsTabBtn] = name == "Settings", [AutoplayTabBtn] = name == "Autoplay", [LogsTabBtn] = onLogs }) do
		button.BackgroundColor3 = active and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(34, 38, 48)
		button.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 158, 178)
	end

	if onLogs then
		unreadVotes = 0
		LogsTabBtn.Text = "Notify Votes"
	end
end

TeamersTabBtn.MouseButton1Click:Connect(function()
	showTab("Teamers")
end)
SkinsTabBtn.MouseButton1Click:Connect(function()
	showTab("Skins")
end)
AvatarTabBtn.MouseButton1Click:Connect(function()
	showTab("Avatar")
end)
NameTabBtn.MouseButton1Click:Connect(function()
	showTab("Name")
end)
SettingsTabBtn.MouseButton1Click:Connect(function()
	showTab("Settings")
end)
AutoplayTabBtn.MouseButton1Click:Connect(function()
	showTab("Autoplay")
end)
MainTabBtn.MouseButton1Click:Connect(function()
	showTab("Main")
end)
LogsTabBtn.MouseButton1Click:Connect(function()
	showTab("Notify Votes")
end)
showTab("Main")

-- Controls Row (Statue & Bag ESP Toggles)
local ControlsBar = Instance.new("Frame")
ControlsBar.Size = UDim2.new(1, -16, 0, 36)
ControlsBar.Position = UDim2.new(0, 8, 0, 0)
ControlsBar.BackgroundTransparency = 1
ControlsBar.Parent = MainPage

local EspBtn = Instance.new("TextButton")
EspBtn.Name = "StatueESPBtn"
EspBtn.Size = UDim2.new(0.5, -4, 1, 0)
EspBtn.Position = UDim2.new(0, 0, 0, 0)
EspBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
EspBtn.Text = "Statue ESP: OFF"
EspBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
EspBtn.TextSize = 13
EspBtn.Font = Enum.Font.GothamBold
EspBtn.Parent = ControlsBar

local EspCorner = Instance.new("UICorner")
EspCorner.CornerRadius = UDim.new(0, 6)
EspCorner.Parent = EspBtn

local EspStroke = Instance.new("UIStroke")
EspStroke.Color = Color3.fromRGB(75, 83, 104)
EspStroke.Thickness = 1
EspStroke.Parent = EspBtn

local BagBtn = Instance.new("TextButton")
BagBtn.Name = "BagESPBtn"
BagBtn.Size = UDim2.new(0.5, -4, 1, 0)
BagBtn.Position = UDim2.new(0.5, 4, 0, 0)
BagBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
BagBtn.Text = "Bag ESP: OFF"
BagBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
BagBtn.TextSize = 13
BagBtn.Font = Enum.Font.GothamBold
BagBtn.Parent = ControlsBar

local BagCorner = Instance.new("UICorner")
BagCorner.CornerRadius = UDim.new(0, 6)
BagCorner.Parent = BagBtn

local BagStroke = Instance.new("UIStroke")
BagStroke.Color = Color3.fromRGB(75, 83, 104)
BagStroke.Thickness = 1
BagStroke.Parent = BagBtn

-- Auto Win Button
local WinBtn = Instance.new("TextButton")
WinBtn.Name = "AutoWinBtn"
WinBtn.Size = UDim2.new(1, -16, 0, 36)
WinBtn.Position = UDim2.new(0, 8, 0, 88)
WinBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
WinBtn.Text = "Auto Win"
WinBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
WinBtn.TextSize = 13
WinBtn.Font = Enum.Font.GothamBold
WinBtn.Parent = MainPage

local WinCorner = Instance.new("UICorner")
WinCorner.CornerRadius = UDim.new(0, 6)
WinCorner.Parent = WinBtn

local WinStroke = Instance.new("UIStroke")
WinStroke.Color = Color3.fromRGB(75, 83, 104)
WinStroke.Thickness = 1
WinStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
WinStroke.Parent = WinBtn

-- Bring Statue / Bring Bag Buttons
local function makeBringButton(text, position)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0.5, -12, 0, 36)
	button.Position = position
	button.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
	button.Text = text
	button.TextColor3 = Color3.fromRGB(240, 244, 255)
	button.TextSize = 13
	button.Font = Enum.Font.GothamBold
	button.Parent = MainPage

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = button

	return button
end

local BringStatueBtn = makeBringButton("Bring Statue", UDim2.new(0, 8, 0, 44))
local BringBagBtn = makeBringButton("Bring Bag", UDim2.new(0.5, 4, 0, 44))

-- Shows the latest action on the Main tab
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -16, 0, 40)
StatusLabel.Position = UDim2.new(0, 8, 0, 134)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = ""
StatusLabel.TextWrapped = true
StatusLabel.TextSize = 12
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Parent = MainPage


-- Vote Log ScrollingFrame
local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Name = "LogScroll"
LogScroll.Size = UDim2.new(1, -16, 1, -8)
LogScroll.Position = UDim2.new(0, 8, 0, 0)
LogScroll.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
LogScroll.BorderSizePixel = 0
LogScroll.ScrollBarThickness = 5
LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogScroll.Parent = LogsPage

local LogCorner = Instance.new("UICorner")
LogCorner.CornerRadius = UDim.new(0, 6)
LogCorner.Parent = LogScroll

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 4)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = LogScroll

local LogPad = Instance.new("UIPadding")
LogPad.PaddingTop = UDim.new(0, 6)
LogPad.PaddingBottom = UDim.new(0, 6)
LogPad.PaddingLeft = UDim.new(0, 8)
LogPad.PaddingRight = UDim.new(0, 8)
LogPad.Parent = LogScroll

-- Dragging Logic
do
	local dragging, dragInput, dragStart, startPos

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Minimize Logic
local minimized = false
local fullSize = MainFrame.Size
MinimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		ContentFrame.Visible = false
		MainFrame.Size = UDim2.new(fullSize.X.Scale, fullSize.X.Offset, 0, 38)
		MinimizeBtn.Text = "+"
	else
		MainFrame.Size = fullSize
		ContentFrame.Visible = true
		MinimizeBtn.Text = "-"
	end
end)

-- Logging Helper
local logCount = 0
local lastLoggedKey = {}

-- Keep only the newest entries so long sessions don't slow down
local function trimLog()
	local entries = {}
	for _, child in ipairs(LogScroll:GetChildren()) do
		if child:IsA("TextLabel") or child:IsA("Frame") then
			table.insert(entries, child)
		end
	end
	table.sort(entries, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for index = 1, #entries - 80 do
		entries[index]:Destroy()
	end
end

local function addLog(text, color, toList)
	logCount += 1
	local entry = Instance.new("TextLabel")
	entry.Size = UDim2.new(1, -4, 0, 0)
	entry.AutomaticSize = Enum.AutomaticSize.Y
	entry.BackgroundTransparency = 1
	entry.TextWrapped = true
	entry.TextXAlignment = Enum.TextXAlignment.Left
	entry.TextSize = 12
	entry.Font = Enum.Font.Gotham
	entry.TextColor3 = color or Color3.fromRGB(220, 225, 235)
	entry.LayoutOrder = logCount
	entry.Text = text
	if toList then
		entry.Parent = LogScroll
		trimLog()
	end

	StatusLabel.Text = text
	StatusLabel.TextColor3 = entry.TextColor3

	task.defer(function()
		LogScroll.CanvasPosition = Vector2.new(0, math.max(0, LogScroll.AbsoluteCanvasSize.Y))
	end)
end

local function escapeRich(text)
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function addVote(roundName, voter, target)
	logCount += 1

	local card = Instance.new("Frame")
	card.Name = "VoteCard"
	card.Size = UDim2.new(1, -4, 0, 36)
	card.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	card.BorderSizePixel = 0
	card.LayoutOrder = logCount
	card.Parent = LogScroll
	trimLog()
	addCorner(card, 8)

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(0, 38, 0, 24)
	badge.Position = UDim2.new(0, 6, 0.5, -12)
	badge.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
	badge.BorderSizePixel = 0
	badge.Text = "R" .. roundName
	badge.TextColor3 = Color3.fromRGB(255, 255, 255)
	badge.TextSize = 12
	badge.Font = Enum.Font.GothamBold
	badge.Parent = card
	addCorner(badge, 6)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.Position = UDim2.new(0, 52, 0, 0)
	label.BackgroundTransparency = 1
	label.RichText = true
	label.Text = string.format(
		'<b>%s</b>  <font color="#8C94AA">voted</font>  <font color="#FF7B7B"><b>%s</b></font>',
		escapeRich(voter),
		escapeRich(target)
	)
	label.TextColor3 = Color3.fromRGB(240, 244, 255)
	label.TextSize = 13
	label.Font = Enum.Font.Gotham
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = card

	task.defer(function()
		LogScroll.CanvasPosition = Vector2.new(0, math.max(0, LogScroll.AbsoluteCanvasSize.Y))
	end)
end

ClearBtn.MouseButton1Click:Connect(function()
	for _, child in ipairs(LogScroll:GetChildren()) do
		if child:IsA("TextLabel") or child:IsA("Frame") then
			child:Destroy()
		end
	end
end)

task.wait() -- let the game draw a frame while loading

-- ========================
-- VOTE LOGGER MODULE
-- ========================
local function getVoterCharacterName(playerEntry)
	local charObj = playerEntry:FindFirstChild("char") or playerEntry:FindFirstChild("Char")
	if charObj and charObj:IsA("ValueBase") then
		local val = tostring(charObj.Value or ""):match("^%s*(.-)%s*$")
		if val ~= "" and val:lower() ~= "none" and val:lower() ~= "nil" then
			return val
		end
	end
	return playerEntry.Name
end

local hookedConnections = {}

local latestRound = nil
local refreshQueued = false

local function cleanVote(value)
	local target = tostring(value or ""):match("^%s*(.-)%s*$")
	if target == "" or target:lower() == "none" or target:lower() == "nil" then
		return nil
	end
	return target
end

local function readVote(playerEntry, roundName)
	local votes = playerEntry:FindFirstChild("Votes")
	local node = votes and votes:FindFirstChild(roundName)
	if node and not node:IsA("ValueBase") then
		node = node:FindFirstChild("Value")
	end
	return node and node:IsA("ValueBase") and cleanVote(node.Value) or nil
end

-- Spectators and people who have left don't get listed
local function isStillPlaying(playerEntry)
	local player = Players:FindFirstChild(playerEntry.Name)
	if not player then
		return false
	end
	local team = player.Team
	return not (team and team.Name:lower():find("spectator"))
end

-- Redraws the list for the round that changed most recently
local function refreshVotes(storePlayers)
	for _, child in ipairs(LogScroll:GetChildren()) do
		if child.Name == "VoteCard" then
			child:Destroy()
		end
	end
	if not latestRound then
		return
	end

	for _, entry in ipairs(storePlayers:GetChildren()) do
		local target = readVote(entry, latestRound)
		if target and isStillPlaying(entry) then
			addVote(latestRound, getVoterCharacterName(entry), target)

			local key = entry.Name .. ":" .. latestRound .. ":" .. target:lower()
			if not lastLoggedKey[key] then
				lastLoggedKey[key] = true
				if not LogsPage.Visible then
					unreadVotes += 1
					LogsTabBtn.Text = "Notify Votes (" .. unreadVotes .. ")"
				end
			end
		end
	end
end

local storePlayersFolder = nil

-- Several values often change at once, so redraw once for all of them
local function queueRefresh()
	if refreshQueued or not storePlayersFolder then
		return
	end
	refreshQueued = true
	task.delay(0.2, function()
		refreshQueued = false
		refreshVotes(storePlayersFolder)
	end)
end

local function recordVote(playerEntry, roundName, votedValue, isChange)
	if not cleanVote(votedValue) then
		if roundName == latestRound then
			queueRefresh()
		end
		return
	end

	-- A live change picks the round; on load, the highest round with votes wins
	if isChange or not latestRound or tonumber(roundName) > tonumber(latestRound) then
		latestRound = roundName
	end
	queueRefresh()
end

local function watchRoundNode(playerEntry, roundNode)
	if hookedConnections[roundNode] then
		return
	end

	local conns = {}

	local function bindValueObject(valObj)
		if not valObj:IsA("ValueBase") then
			return
		end
		recordVote(playerEntry, roundNode.Name, valObj.Value, false)
		table.insert(conns, valObj.Changed:Connect(function(newVal)
			recordVote(playerEntry, roundNode.Name, newVal, true)
		end))
	end

	if roundNode:IsA("ValueBase") then
		bindValueObject(roundNode)
	else
		local valueChild = roundNode:FindFirstChild("Value")
		if valueChild then
			bindValueObject(valueChild)
		end
		table.insert(conns, roundNode.ChildAdded:Connect(function(child)
			if child.Name == "Value" then
				bindValueObject(child)
			end
		end))
	end

	hookedConnections[roundNode] = conns
end

local function isValidRoundNumber(name)
	local num = tonumber(name)
	return num ~= nil and num >= 1 and num <= 13 and math.floor(num) == num
end

local function watchVotesFolder(playerEntry, votesFolder)
	for _, child in ipairs(votesFolder:GetChildren()) do
		if isValidRoundNumber(child.Name) then
			watchRoundNode(playerEntry, child)
		end
	end

	votesFolder.ChildAdded:Connect(function(child)
		if isValidRoundNumber(child.Name) then
			watchRoundNode(playerEntry, child)
		end
	end)
end

local function watchPlayerEntry(playerEntry)
	local votesFolder = playerEntry:FindFirstChild("Votes")
	if votesFolder then
		watchVotesFolder(playerEntry, votesFolder)
	end

	playerEntry.ChildAdded:Connect(function(child)
		if child.Name == "Votes" then
			watchVotesFolder(playerEntry, child)
		end
	end)
end

local function startVoteWatcher()
	local chart = Workspace:WaitForChild("Chart", 15)
	local chartGui = chart and chart:WaitForChild("ChartGui", 15)
	local store = chartGui and chartGui:WaitForChild("Store", 15)
	local storePlayers = store and store:WaitForChild("Players", 15)

	if not storePlayers then
		addLog("Vote watcher: could not find ChartGui.Store.Players", Color3.fromRGB(255, 120, 120), true)
		return
	end

	storePlayersFolder = storePlayers

	local function watchTeam(player)
		player:GetPropertyChangedSignal("Team"):Connect(queueRefresh)
	end
	for _, player in ipairs(Players:GetPlayers()) do
		watchTeam(player)
	end
	Players.PlayerAdded:Connect(function(player)
		watchTeam(player)
		queueRefresh()
	end)
	Players.PlayerRemoving:Connect(queueRefresh)

	for _, entry in ipairs(storePlayers:GetChildren()) do
		watchPlayerEntry(entry)
	end
	queueRefresh()

	storePlayers.ChildAdded:Connect(function(entry)
		watchPlayerEntry(entry)
	end)
end

task.wait() -- let the game draw a frame while loading

-- ========================
-- SHARED ESP HELPER
-- ========================
local function getPrimaryPart(target)
	if not target then
		return nil
	end
	if target:IsA("BasePart") then
		return target
	end
	if target:IsA("Model") then
		return target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true)
	end
	return target:FindFirstChildWhichIsA("BasePart", true)
end

local function createESPController(config)
	local highlight = Instance.new("Highlight")
	highlight.Name = config.highlightName
	highlight.FillColor = config.color
	highlight.FillTransparency = 0.35
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Enabled = false
	highlight.Parent = Workspace

	local box = Instance.new("SelectionBox")
	box.Name = config.boxName
	box.Color3 = config.color
	box.LineThickness = 0.06
	box.SurfaceTransparency = 0.75
	box.SurfaceColor3 = config.color
	box.Visible = false
	box.Parent = guiParent

	local billboard = Instance.new("BillboardGui")
	billboard.Name = config.tagName
	billboard.Size = UDim2.new(0, 140, 0, 34)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.Enabled = false
	billboard.Parent = guiParent

	local tagLabel = Instance.new("TextLabel")
	tagLabel.Size = UDim2.new(1, 0, 1, 0)
	tagLabel.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
	tagLabel.BackgroundTransparency = 0.25
	tagLabel.TextColor3 = config.color
	tagLabel.TextStrokeTransparency = 0.2
	tagLabel.Font = Enum.Font.GothamBold
	tagLabel.TextSize = 13
	tagLabel.Text = config.label
	tagLabel.Parent = billboard

	local tagCorner = Instance.new("UICorner")
	tagCorner.CornerRadius = UDim.new(0, 6)
	tagCorner.Parent = tagLabel

	local enabled = false
	local conn = nil
	local lastScan = 0
	local currentTarget = nil
	local currentPart = nil

	local function clear()
		currentTarget = nil
		currentPart = nil
		highlight.Enabled = false
		highlight.Adornee = nil
		box.Visible = false
		box.Adornee = nil
		billboard.Enabled = false
		billboard.Adornee = nil
	end

	local function attach(target)
		local part = getPrimaryPart(target)
		if not target or not part then
			clear()
			return
		end

		currentTarget = target
		currentPart = part

		highlight.Adornee = target:IsA("Model") and target or (target.Parent and target.Parent:IsA("Model") and target.Parent or target)
		highlight.Enabled = true

		box.Adornee = part
		box.Visible = true

		billboard.Adornee = part
		billboard.Enabled = true
	end

	local function stop()
		enabled = false
		if conn then
			conn:Disconnect()
			conn = nil
		end
		clear()
		config.button.Text = config.name .. ": OFF"
		config.button.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		config.stroke.Color = Color3.fromRGB(75, 83, 104)
	end

	local function start()
		enabled = true
		lastScan = 0
		config.button.Text = config.name .. ": ON"
		config.button.BackgroundColor3 = config.activeBg
		config.stroke.Color = config.color

		conn = RunService.RenderStepped:Connect(function()
			if not enabled then
				return
			end

			if (not currentTarget or not currentTarget.Parent or not currentPart or not currentPart.Parent) and (tick() - lastScan >= 0.75) then
				lastScan = tick()
				attach(config.finder())
			end

			if currentPart and currentPart.Parent then
				local char = LocalPlayer.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if root then
					local dist = math.floor((currentPart.Position - root.Position).Magnitude)
					tagLabel.Text = string.format("%s [%dm]", config.label, dist)
				else
					tagLabel.Text = config.label
				end
			end
		end)
	end

	config.button.MouseButton1Click:Connect(function()
		if enabled then
			stop()
		else
			start()
		end
	end)

	return {
		destroy = function()
			stop()
			highlight:Destroy()
			box:Destroy()
			billboard:Destroy()
		end,
	}
end

task.wait() -- let the game draw a frame while loading

-- ========================
-- FINDERS
-- ========================
-- The map is searched once; after that, only new objects are checked
local scanned = { map = nil, list = {}, connection = nil }

local function mapScripts(name)
	local map = Workspace:FindFirstChild("MainMap")
	if map ~= scanned.map then
		if scanned.connection then
			scanned.connection:Disconnect()
			scanned.connection = nil
		end
		scanned.map, scanned.list = map, {}

		if map then
			local function check(desc)
				if (desc.Name == "StatueScript" or desc.Name == "BagScript") and desc:IsA("LuaSourceContainer") then
					table.insert(scanned.list, desc)
				end
			end
			scanned.connection = map.DescendantAdded:Connect(check)
			for _, desc in ipairs(map:GetDescendants()) do
				check(desc)
			end
		end
	end

	local found = {}
	for index = #scanned.list, 1, -1 do
		local desc = scanned.list[index]
		if not map or not desc:IsDescendantOf(map) then
			table.remove(scanned.list, index)
		elseif desc.Name == name then
			table.insert(found, 1, desc)
		end
	end
	return found
end

local function findStatueTarget()
	local first = mapScripts("StatueScript")[1]
	return first and first.Parent
end

local function findBagTargets()
	local targets = {}
	local seen = {}
	for _, desc in ipairs(mapScripts("BagScript")) do
		local target = desc.Parent
		if target and not seen[target] then
			seen[target] = true
			table.insert(targets, target)
		end
	end
	return targets
end

-- Multi-target version of the same Highlight / SelectionBox / Billboard
-- method used by createESPController for the Statue.
local function createMultiBagESPController()
	local enabled = false
	local conn = nil
	local lastScan = 0
	local activeTargets = {}
	local bagColor = Color3.fromRGB(255, 180, 40)

	local function removeTarget(target)
		local objects = activeTargets[target]
		if not objects then
			return
		end

		for _, object in ipairs(objects) do
			object:Destroy()
		end
		activeTargets[target] = nil
	end

	local function attachTarget(target)
		if activeTargets[target] then
			return
		end

		local part = getPrimaryPart(target)
		if not target or not part then
			return
		end

		local highlight = Instance.new("Highlight")
		highlight.Name = "TRDBagHighlight"
		highlight.FillColor = bagColor
		highlight.FillTransparency = 0.35
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		highlight.OutlineTransparency = 0
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Adornee = target:IsA("Model") and target or (target.Parent and target.Parent:IsA("Model") and target.Parent or target)
		highlight.Parent = Workspace

		local box = Instance.new("SelectionBox")
		box.Name = "TRDBagBox"
		box.Color3 = bagColor
		box.LineThickness = 0.06
		box.SurfaceTransparency = 0.75
		box.SurfaceColor3 = bagColor
		box.Adornee = part
		box.Visible = true
		box.Parent = guiParent

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "TRDBagTag"
		billboard.Size = UDim2.new(0, 140, 0, 34)
		billboard.StudsOffset = Vector3.new(0, 3, 0)
		billboard.AlwaysOnTop = true
		billboard.Adornee = part
		billboard.Enabled = true
		billboard.Parent = guiParent

		local tagLabel = Instance.new("TextLabel")
		tagLabel.Size = UDim2.new(1, 0, 1, 0)
		tagLabel.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
		tagLabel.BackgroundTransparency = 0.25
		tagLabel.TextColor3 = bagColor
		tagLabel.TextStrokeTransparency = 0.2
		tagLabel.Font = Enum.Font.GothamBold
		tagLabel.TextSize = 13
		tagLabel.Text = "BAG"
		tagLabel.Parent = billboard

		local tagCorner = Instance.new("UICorner")
		tagCorner.CornerRadius = UDim.new(0, 6)
		tagCorner.Parent = tagLabel

		activeTargets[target] = { highlight, box, billboard, tagLabel, part }
	end

	local function scanTargets()
		local found = {}
		for _, target in ipairs(findBagTargets()) do
			if target and target.Parent then
				found[target] = true
				attachTarget(target)
			end
		end

		for target, objects in pairs(activeTargets) do
			local part = objects[5]
			if not found[target] or not target.Parent or not part or not part.Parent then
				removeTarget(target)
			end
		end
	end

	local function stop()
		enabled = false
		if conn then
			conn:Disconnect()
			conn = nil
		end

		for target in pairs(activeTargets) do
			removeTarget(target)
		end

		BagBtn.Text = "Bag ESP: OFF"
		BagBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		BagStroke.Color = Color3.fromRGB(75, 83, 104)
	end

	local function start()
		enabled = true
		lastScan = 0
		BagBtn.Text = "Bag ESP: ON"
		BagBtn.BackgroundColor3 = Color3.fromRGB(82, 60, 22)
		BagStroke.Color = bagColor

		scanTargets()

		conn = RunService.RenderStepped:Connect(function()
			if not enabled then
				return
			end

			if tick() - lastScan >= 0.75 then
				lastScan = tick()
				scanTargets()
			end

			local character = LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			for _, objects in pairs(activeTargets) do
				local tagLabel = objects[4]
				local part = objects[5]
				if part and part.Parent then
					if root then
						local dist = math.floor((part.Position - root.Position).Magnitude)
						tagLabel.Text = string.format("BAG [%dm]", dist)
					else
						tagLabel.Text = "BAG"
					end
				end
			end
		end)
	end

	BagBtn.MouseButton1Click:Connect(function()
		if enabled then
			stop()
		else
			start()
		end
	end)

	return {
		destroy = stop,
		getTargets = function()
			local list = {}
			for target in pairs(activeTargets) do
				table.insert(list, target)
			end
			return list
		end,
	}
end

task.wait() -- let the game draw a frame while loading

-- ========================
-- AUTO WIN
-- ========================
-- The win pad's name is random each server, so find it by its TouchInterest:
-- Workspace.Assets.Challenge.Challenge.Build.<random>...TouchInterest
local function findWinPads()
	local pads = {}
	local builds, parts = 0, 0
	local assets = nil
	for _, child in ipairs(Workspace:GetChildren()) do
		if child.Name:lower() == "assets" then
			assets = child
			break
		end
	end
	if not assets then
		return pads, "no 'assets' folder in Workspace"
	end

	-- Search every branch, because several folders can share a name
	for _, desc in ipairs(assets:GetDescendants()) do
		if desc.Name:lower() == "build" then
			builds += 1
			for _, child in ipairs(desc:GetDescendants()) do
				if child:IsA("BasePart") then
					parts += 1
					if child:FindFirstChildWhichIsA("TouchTransmitter") and not table.find(pads, child) then
						table.insert(pads, child)
					end
				end
			end
		end
	end

	local info = string.format("build folders: %d, parts inside: %d, streaming: %s", builds, parts, tostring(Workspace.StreamingEnabled))
	return pads, info
end

local winIndex = 0

WinBtn.MouseButton1Click:Connect(function()
	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		addLog("Auto Win: your character isn't loaded", Color3.fromRGB(255, 120, 120))
		return
	end

	local pads, info = findWinPads()
	if #pads == 0 then
		addLog("Auto Win: no TouchInterest found (" .. info .. ")", Color3.fromRGB(255, 120, 120))
		return
	end

	-- If there are several touch parts, each click tries the next one
	winIndex = winIndex % #pads + 1
	local pad = pads[winIndex]

	root.AssemblyLinearVelocity = Vector3.zero
	character:PivotTo(CFrame.new(pad.Position + Vector3.new(0, 3, 0)))

	addLog(string.format("Auto Win: teleported to %s (%d/%d)", pad.Name, winIndex, #pads), Color3.fromRGB(255, 225, 120))
end)

task.wait() -- let the game draw a frame while loading

-- ========================
-- BRING STATUE / BAG
-- ========================
local function bringToMe(target, label)
	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local main = getPrimaryPart(target)
	if not root or not main then
		addLog("Bring " .. label .. ": not found", Color3.fromRGB(255, 120, 120))
		return
	end

	-- Shift every part by the same amount so the object stays in one piece
	local offset = (root.Position + root.CFrame.LookVector * 2) - main.Position
	local parts = {}
	if target:IsA("BasePart") then
		table.insert(parts, target)
	end
	for _, desc in ipairs(target:GetDescendants()) do
		if desc:IsA("BasePart") then
			table.insert(parts, desc)
		end
	end

	local goals = {}
	for _, part in ipairs(parts) do
		goals[part] = part.CFrame + offset
	end
	for part, goal in pairs(goals) do
		part.CFrame = goal
	end

	addLog("Brought " .. label .. " to you", Color3.fromRGB(255, 225, 120))
end

BringStatueBtn.MouseButton1Click:Connect(function()
	bringToMe(findStatueTarget(), "statue")
end)

task.wait() -- let the game draw a frame while loading

-- ========================
-- TEAMER DETECTOR
-- ========================
local DetectBtn = Instance.new("TextButton")
DetectBtn.Size = UDim2.new(1, -16, 0, 36)
DetectBtn.Position = UDim2.new(0, 8, 0, 0)
DetectBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
DetectBtn.Text = "Detect Teamers"
DetectBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
DetectBtn.TextSize = 13
DetectBtn.Font = Enum.Font.GothamBold
DetectBtn.Parent = TeamersPage
addCorner(DetectBtn, 6)

local TeamScroll = Instance.new("ScrollingFrame")
TeamScroll.Size = UDim2.new(1, -16, 1, -52)
TeamScroll.Position = UDim2.new(0, 8, 0, 44)
TeamScroll.BackgroundTransparency = 1
TeamScroll.BorderSizePixel = 0
TeamScroll.ScrollBarThickness = 4
TeamScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
TeamScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
TeamScroll.Parent = TeamersPage

local TeamLayout = Instance.new("UIListLayout")
TeamLayout.SortOrder = Enum.SortOrder.LayoutOrder
TeamLayout.Padding = UDim.new(0, 4)
TeamLayout.Parent = TeamScroll

local teamLines = 0

local function addTeamLine(text)
	teamLines += 1
	local line = Instance.new("TextLabel")
	line.Size = UDim2.new(1, -6, 0, 0)
	line.AutomaticSize = Enum.AutomaticSize.Y
	line.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	line.BorderSizePixel = 0
	line.Text = text
	line.TextWrapped = true
	line.TextColor3 = Color3.fromRGB(240, 244, 255)
	line.TextSize = 13
	line.Font = Enum.Font.Gotham
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.LayoutOrder = teamLines
	line.Parent = TeamScroll
	addCorner(line, 8)

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = line
end

-- In-game character name only, never the username
local function getCharacterName(player)
	local node = Workspace
	for _, name in ipairs({ "Chart", "ChartGui", "Store", "Players", player.Name }) do
		node = node:FindFirstChild(name)
		if not node then
			return nil
		end
	end
	local charName = getVoterCharacterName(node)
	if charName == player.Name then
		return nil
	end
	return charName
end

local function areFriends(a, b)
	local ok, result = pcall(function()
		return a:IsFriendsWithAsync(b.UserId)
	end)
	if not ok then
		ok, result = pcall(function()
			return a:IsFriendsWith(b.UserId)
		end)
	end
	return ok, ok and result == true
end

-- Downloads a player's friends list as a set of user IDs
local function getFriendIds(player)
	local ids, count = {}, 0
	local ok = pcall(function()
		local pages = Players:GetFriendsAsync(player.UserId)
		while true do
			for _, friend in ipairs(pages:GetCurrentPage()) do
				ids[friend.Id] = true
				count += 1
			end
			if pages.IsFinished then
				break
			end
			pages:AdvanceToNextPageAsync()
		end
	end)
	return ids, ok, count
end

local function joinNames(names)
	if #names <= 2 then
		return table.concat(names, " and ")
	end
	return table.concat(names, ", ", 1, #names - 1) .. ", and " .. names[#names]
end

local detecting = false

DetectBtn.MouseButton1Click:Connect(function()
	if detecting then
		return
	end
	detecting = true
	DetectBtn.Text = "Checking..."
	for _, child in ipairs(TeamScroll:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local list, names, skipped = {}, {}, 0
	for _, player in ipairs(Players:GetPlayers()) do
		local charName = getCharacterName(player)
		if charName then
			table.insert(list, player)
			names[player] = charName
		else
			skipped += 1
		end
	end

	local links, friendIds, listsLoaded = {}, {}, 0
	for _, player in ipairs(list) do
		links[player] = {}
		local ids, ok, count = getFriendIds(player)
		friendIds[player] = ids
		if ok and count > 0 then
			listsLoaded += 1
		end
	end

	-- Check every pair once: friends lists first, then Roblox's direct check
	local failed = 0
	for i = 1, #list do
		for j = i + 1, #list do
			local a, b = list[i], list[j]
			local friends = friendIds[a][b.UserId] or friendIds[b][a.UserId]
			if not friends then
				local okA, resultA = areFriends(a, b)
				local okB, resultB = areFriends(b, a)
				friends = resultA or resultB
				if not okA and not okB then
					failed += 1
				end
			end
			if friends then
				table.insert(links[a], b)
				table.insert(links[b], a)
			end
		end
	end

	-- Group everyone who is connected through friends
	local visited, teams = {}, 0
	for _, start in ipairs(list) do
		if not visited[start] and #links[start] > 0 then
			visited[start] = true
			local group = { start }
			local index = 1
			while index <= #group do
				for _, friend in ipairs(links[group[index]]) do
					if not visited[friend] then
						visited[friend] = true
						table.insert(group, friend)
					end
				end
				index += 1
			end

			local others = {}
			for k = 2, #group do
				table.insert(others, names[group[k]])
			end
			teams += 1
			addTeamLine(names[start] .. " is teaming with " .. joinNames(others))
		end
	end

	if teams == 0 then
		addTeamLine("No friends found among the players checked.")
	end
	addTeamLine(string.format("Checked %d players, loaded %d friends lists.", #list, listsLoaded))
	if failed > 0 then
		addTeamLine(failed .. " friend checks failed. Wait a bit and try again.")
	end
	if skipped > 0 then
		addTeamLine(skipped .. " player(s) skipped: no character name.")
	end

	DetectBtn.Text = "Detect Teamers"
	detecting = false
end)

-- Filled in by the Avatar tab and the sharing section
local Share = { on = false, count = 0, showCount = function() end }

task.wait() -- let the game draw a frame while loading

-- ========================
-- SKIN CHANGER (client side only)
-- ========================
do
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	local SkinScroll = Instance.new("ScrollingFrame")
	SkinScroll.Size = UDim2.new(1, -16, 1, -40)
	SkinScroll.Position = UDim2.new(0, 8, 0, 32)
	SkinScroll.BackgroundTransparency = 1
	SkinScroll.BorderSizePixel = 0
	SkinScroll.ScrollBarThickness = 4
	SkinScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	SkinScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	SkinScroll.Parent = SkinsPage

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -6, 0, 30)
	grid.CellPadding = UDim2.new(0, 6, 0, 6)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = SkinScroll

	local COLOR_PARTS = {
		HeadColor3 = { "Head" },
		TorsoColor3 = { "Torso", "UpperTorso", "LowerTorso" },
		LeftArmColor3 = { "Left Arm", "LeftUpperArm", "LeftLowerArm", "LeftHand" },
		RightArmColor3 = { "Right Arm", "RightUpperArm", "RightLowerArm", "RightHand" },
		LeftLegColor3 = { "Left Leg", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" },
		RightLegColor3 = { "Right Leg", "RightUpperLeg", "RightLowerLeg", "RightFoot" },
	}

	-- What we changed on the current character, so it can be undone
	local state = nil
	local currentSkin = nil
	local resetFace = nil

	-- Filled in by the custom avatar section below
	local avatarOn = false
	local function nothing() end
	local updateAvatar, stopAvatar, setAvatarFace = nothing, nothing, nothing

	local function isAppearance(object)
		return object:IsA("Shirt") or object:IsA("Pants") or object:IsA("ShirtGraphic")
			or object:IsA("BodyColors") or object:IsA("Accessory") or object:IsA("CharacterMesh")
	end

	local function restore()
		if not state then
			return
		end
		for _, object in ipairs(state.added) do
			object:Destroy()
		end
		for _, face in ipairs(state.faces) do
			face.decal.Texture = face.texture
		end
		for object, transparency in pairs(state.hidden) do
			object.Transparency = transparency
		end
		for _, mesh in ipairs(state.meshes) do
			mesh.part:ApplyMesh(mesh.backup)
			mesh.part.Size = mesh.size
			mesh.backup:Destroy()
		end
		if state.character.Parent then
			for _, moved in ipairs(state.moved) do
				moved.object.Parent = moved.parent
			end
			for _, object in ipairs(state.removed) do
				object.Parent = state.character
			end
			for part, color in pairs(state.colors) do
				part.Color = color
			end
		end
		state = nil
	end

	-- Undoes the last outfit, then takes off what the character has on
	local function startOutfit(character, keepsPiece)
		restore()
		state = { character = character, added = {}, removed = {}, colors = {}, hidden = {}, meshes = {}, moved = {}, faces = {} }

		for _, object in ipairs(character:GetChildren()) do
			if isAppearance(object) and not (keepsPiece and keepsPiece(object)) then
				table.insert(state.removed, object)
				object.Parent = nil
			end
		end
	end

	local function findAttachment(character, name)
		-- A custom head has its own spots for hats and hair
		local onHead = state.head and state.head:FindFirstChild(name)
		if onHead and onHead:IsA("Attachment") then
			return onHead
		end
		for _, desc in ipairs(character:GetDescendants()) do
			if desc:IsA("Attachment") and desc.Name == name and desc.Parent:IsA("BasePart") then
				-- Skip attachments that belong to other accessories
				if desc.Parent.Parent == character then
					return desc
				end
			end
		end
		return nil
	end

	local function weld(part0, part1, c0, c1)
		local joint = Instance.new("Weld")
		joint.Part0 = part0
		joint.Part1 = part1
		joint.C0 = c0
		joint.C1 = c1
		joint.Parent = part1
	end

	-- Welds hair, beards and similar items on by hand (needed client side)
	local function attach(character, template)
		local item = template:Clone()
		if not item then
			return
		end

		local parts = {}
		if item:IsA("BasePart") then
			table.insert(parts, item)
		end
		for _, desc in ipairs(item:GetDescendants()) do
			if desc:IsA("BasePart") then
				table.insert(parts, desc)
			end
		end

		local handle = item:FindFirstChild("Handle") or parts[1]
		local head = character:FindFirstChild("Head")
		if not handle or not head then
			item:Destroy()
			return
		end

		-- Keep multi-part items in one piece
		for _, part in ipairs(parts) do
			for _, joint in ipairs(part:GetChildren()) do
				if joint:IsA("JointInstance") or joint:IsA("WeldConstraint") then
					joint:Destroy()
				end
			end
		end
		for _, part in ipairs(parts) do
			if part ~= handle then
				weld(handle, part, handle.CFrame:ToObjectSpace(part.CFrame), CFrame.new())
			end
			part.Anchored = false
			part.CanCollide = false
			part.Massless = true
		end

		-- Catalog items can have extra attachments, so use the one that matches
		local own, target
		for _, child in ipairs(handle:GetChildren()) do
			if child:IsA("Attachment") and not target then
				own, target = child, findAttachment(character, child.Name)
			end
		end
		if target then
			handle.CFrame = target.WorldCFrame * own.CFrame:Inverse()
			weld(target.Parent, handle, target.CFrame, own.CFrame)
		else
			local point = item:IsA("Accessory") and item.AttachmentPoint or CFrame.new()
			handle.CFrame = head.CFrame * point:Inverse()
			weld(head, handle, CFrame.new(), point)
		end

		item.Parent = character
		table.insert(state.added, item)
	end

	local function wear(skin, character)
		character = character or LocalPlayer.Character
		local clothes = skin:FindFirstChild("Clothes")
		if not character or not clothes then
			addLog("Skins: no character or Clothes folder", Color3.fromRGB(255, 120, 120))
			return
		end

		startOutfit(character)

		local function apply(folder)
			for _, object in ipairs(folder:GetChildren()) do
				if object:IsA("Folder") then
					apply(object)
				elseif object:IsA("BodyColors") then
					for property, names in pairs(COLOR_PARTS) do
						for _, name in ipairs(names) do
							local part = character:FindFirstChild(name)
							if part then
								state.colors[part] = state.colors[part] or part.Color
								part.Color = object[property]
							end
						end
					end
				elseif object:IsA("Shirt") or object:IsA("Pants") or object:IsA("ShirtGraphic") or object:IsA("CharacterMesh") then
					local copy = object:Clone()
					copy.Parent = character
					table.insert(state.added, copy)
				else
					attach(character, object)
				end
			end
		end
		apply(clothes)
	end

	local function makeSkinButton(text, order, onClick)
		local button = Instance.new("TextButton")
		button.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		button.Text = text
		button.TextColor3 = Color3.fromRGB(240, 244, 255)
		button.TextSize = 12
		button.TextTruncate = Enum.TextTruncate.AtEnd
		button.Font = Enum.Font.GothamBold
		button.LayoutOrder = order
		button.Parent = SkinScroll
		addCorner(button, 6)
		button.MouseButton1Click:Connect(onClick)
		return button
	end

	makeSkinButton("Reset", 0, function()
		currentSkin = nil
		stopAvatar()
		restore()
		if resetFace then
			resetFace()
		end
	end)

	local products = ReplicatedStorage:FindFirstChild("AccessProducts")
	local characters = products and products:FindFirstChild("Characters")
	local skins = characters and characters:GetChildren() or {}
	table.sort(skins, function(a, b)
		return a.Name < b.Name
	end)

	local order = 0
	local characterButtons, extraButtons = {}, {}
	local function addSkinEntry(list, label, skin)
		order += 1
		table.insert(list, makeSkinButton(label, order, function()
			currentSkin = skin
			stopAvatar()
			wear(skin)
		end))
	end

	for _, character in ipairs(skins) do
		addSkinEntry(characterButtons, character.Name, character)

		-- Extra skins: Characters.<name>.Skins.<skin name>.Clothes
		local extraFolder = character:FindFirstChild("Skins")
		if extraFolder then
			local extras = extraFolder:GetChildren()
			table.sort(extras, function(a, b)
				return a.Name < b.Name
			end)
			for _, extra in ipairs(extras) do
				if extra:FindFirstChild("Clothes") then
					addSkinEntry(extraButtons, character.Name .. " - " .. extra.Name, extra)
				end
			end
		end
	end

	-- Faces
	local currentFace = nil
	local faceOriginals = setmetatable({}, { __mode = "k" })

	local function restoreFace()
		for decal, original in pairs(faceOriginals) do
			if original == false then
				decal:Destroy()
			else
				decal.Texture = original
			end
		end
		table.clear(faceOriginals)
	end

	local function applyFace()
		local character = LocalPlayer.Character
		local head = state and state.head or character and character:FindFirstChild("Head")
		if not head or not currentFace then
			return
		end
		-- Headless has no face, and 3D heads already have one built in
		if state and (state.headless or state.head and state.head:FindFirstChildOfClass("FaceControls")) then
			return
		end

		local decals = {}
		for _, child in ipairs(head:GetChildren()) do
			if child:IsA("Decal") and child.Face == Enum.NormalId.Front then
				table.insert(decals, child)
			end
		end
		if #decals == 0 then
			local decal = Instance.new("Decal")
			decal.Name = "face"
			decal.Face = Enum.NormalId.Front
			decal.Parent = head
			faceOriginals[decal] = false
			table.insert(decals, decal)
		end

		for _, decal in ipairs(decals) do
			if faceOriginals[decal] == nil then
				faceOriginals[decal] = decal.Texture
			end
			decal.Texture = currentFace
		end
	end

	-- Same as applyFace, but for another player's character
	local function wearFace(character, texture)
		local head = state.head or character:FindFirstChild("Head")
		if not texture or not head or state.headless or head:FindFirstChildOfClass("FaceControls") then
			return
		end
		local found = false
		for _, child in ipairs(head:GetChildren()) do
			if child:IsA("Decal") and child.Face == Enum.NormalId.Front then
				found = true
				table.insert(state.faces, { decal = child, texture = child.Texture })
				child.Texture = texture
			end
		end
		if not found then
			local decal = Instance.new("Decal")
			decal.Face = Enum.NormalId.Front
			decal.Texture = texture
			decal.Parent = head
			table.insert(state.added, decal)
		end
	end

	local function textureFromId(id)
		local texture = nil
		pcall(function()
			local object = game:GetObjects("rbxassetid://" .. id)[1]
			if object:IsA("Decal") then
				texture = object.Texture
			end
		end)
		return texture or string.format("rbxthumb://type=Asset&id=%s&w=420&h=420", id)
	end

	local faceItems = {}

	local faceBox = Instance.new("TextBox")
	faceBox.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
	faceBox.PlaceholderText = "Face ID + Enter"
	faceBox.Text = ""
	faceBox.ClearTextOnFocus = false
	faceBox.TextColor3 = Color3.fromRGB(240, 244, 255)
	faceBox.TextSize = 12
	faceBox.Font = Enum.Font.Gotham
	faceBox.LayoutOrder = 1
	faceBox.Parent = SkinScroll
	addCorner(faceBox, 6)
	table.insert(faceItems, faceBox)

	faceBox.FocusLost:Connect(function()
		local id = faceBox.Text:match("%d+")
		if id then
			currentFace = textureFromId(id)
			applyFace()
			setAvatarFace(currentFace)
		end
	end)

	resetFace = function()
		currentFace = nil
		faceBox.Text = ""
		restoreFace()
	end

	-- Look for face decals the game already has
	local SKIP = { Characters = true, Skins = true, Clothes = true, Head = true, face = true, Face = true }
	local seenFaces = {}
	for _, desc in ipairs(products and products:GetDescendants() or {}) do
		local isFace = desc:IsA("Decal") and desc.Texture ~= ""
			and (desc.Name:lower():find("face") or desc.Parent.Name == "Head")
		if isFace and not seenFaces[desc.Texture] then
			seenFaces[desc.Texture] = true

			local words = {}
			local node = desc
			while node and node ~= products do
				if not SKIP[node.Name] then
					table.insert(words, 1, node.Name)
				end
				node = node.Parent
			end

			order += 1
			local texture = desc.Texture
			local label = #words > 0 and table.concat(words, " - ") or ("Face " .. order)
			table.insert(faceItems, makeSkinButton(label, order + 1, function()
				currentFace = texture
				applyFace()
				setAvatarFace(texture)
			end))
		end
	end

	-- Characters / Skins / Faces switch
	local function makeSwitch(text, position)
		local button = Instance.new("TextButton")
		button.Size = UDim2.new(1 / 3, -8, 0, 24)
		button.Position = position
		button.BorderSizePixel = 0
		button.Text = text
		button.TextSize = 12
		button.Font = Enum.Font.GothamBold
		button.Parent = SkinsPage
		addCorner(button, 6)
		return button
	end

	local switches = {
		Characters = makeSwitch("Characters", UDim2.new(0, 8, 0, 0)),
		Skins = makeSwitch("Skins", UDim2.new(1 / 3, 4, 0, 0)),
		Faces = makeSwitch("Faces", UDim2.new(2 / 3, 0, 0, 0)),
	}
	local lists = { Characters = characterButtons, Skins = extraButtons, Faces = faceItems }

	local function showList(selected)
		for name, list in pairs(lists) do
			for _, item in ipairs(list) do
				item.Visible = name == selected
			end
		end
		for name, button in pairs(switches) do
			local active = name == selected
			button.BackgroundColor3 = active and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(34, 38, 48)
			button.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 158, 178)
		end
		SkinScroll.CanvasPosition = Vector2.new(0, 0)
	end

	for name, list in pairs(lists) do
		for _, item in ipairs(list) do
			SearchReveal[item] = function()
				showList(name)
			end
		end
	end

	for name, button in pairs(switches) do
		button.MouseButton1Click:Connect(function()
			showList(name)
		end)
	end
	showList("Characters")

	if #skins == 0 then
		makeSkinButton("No skins found", 1, function() end)
	end

	-- ========================
	-- CUSTOM AVATAR (client side only)
	-- Build any look from catalog items, item IDs or a copied player
	-- ========================
	-- This is a function because Luau only allows 200 local variables per function
	local function buildAvatarTab()
		local HttpService = game:GetService("HttpService")
		local MarketplaceService = game:GetService("MarketplaceService")
		local AvatarEditorService = game:GetService("AvatarEditorService")
		local AssetService = game:GetService("AssetService")
		local OUTFIT_FILE = "Blizzard_outfits.json"

		-- Item types that fill a single slot (you can only wear one of each)
		local SLOTS = {
			TShirt = "GraphicTShirt",
			Shirt = "Shirt",
			Pants = "Pants",
			Head = "Head",
			DynamicHead = "Head",
			Torso = "Torso",
			LeftArm = "LeftArm",
			RightArm = "RightArm",
			LeftLeg = "LeftLeg",
			RightLeg = "RightLeg",
		}
		-- Item types you can stack as many of as you want
		local ACCESSORIES = {
			Hat = "Hat",
			HairAccessory = "Hair",
			FaceAccessory = "Face",
			NeckAccessory = "Neck",
			ShoulderAccessory = "Shoulder",
			FrontAccessory = "Front",
			BackAccessory = "Back",
			WaistAccessory = "Waist",
			TShirtAccessory = "TShirt",
			ShirtAccessory = "Shirt",
			PantsAccessory = "Pants",
			JacketAccessory = "Jacket",
			SweaterAccessory = "Sweater",
			ShortsAccessory = "Shorts",
			LeftShoeAccessory = "LeftShoe",
			RightShoeAccessory = "RightShoe",
			DressSkirtAccessory = "DressSkirt",
			EyebrowAccessory = "Eyebrow",
			EyelashAccessory = "Eyelash",
		}
		-- Everything else is layered 3D clothing, which only R15 bodies support
		local RIGID = { Hat = true, Hair = true, Face = true, Neck = true, Shoulder = true, Front = true, Back = true, Waist = true }
		local LIMBS = { "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }
		local COLOR_KEYS = { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" }

		local typeNames = {}
		for _, item in ipairs(Enum.AvatarAssetType:GetEnumItems()) do
			typeNames[item.Value] = item.Name
		end

		local function typeName(value)
			local number = tonumber(value)
			if number then
				return typeNames[number]
			end
			return tostring(value):match("%w+$")
		end

		local function wearable(kind)
			return kind == "Face" or SLOTS[kind] ~= nil or ACCESSORIES[kind] ~= nil
		end

		-- Roblox renamed these functions to end in Async, so try both names
		local function callAsync(service, name, ...)
			local args = table.pack(...)
			local ok, result = pcall(function()
				return service[name .. "Async"](service, table.unpack(args, 1, args.n))
			end)
			if ok then
				return result
			end
			return service[name](service, table.unpack(args, 1, args.n))
		end

		local function toId(value)
			return string.format("%.0f", tonumber(value))
		end

		-- parts: one-slot items, items: accessories, colors: hex per body part
		local function emptyLook()
			return { parts = {}, items = {}, colors = {}, headless = false }
		end

		local function copyLook(source)
			return HttpService:JSONDecode(HttpService:JSONEncode(source))
		end

		local look = emptyLook()
		local lastGood = emptyLook()

		local function lookIsEmpty()
			return not next(look.parts) and #look.items == 0 and not next(look.colors) and not look.face and not look.headless
		end

		local function findItem(id)
			for index, item in ipairs(look.items) do
				if item.id == id then
					return index
				end
			end
			return nil
		end

		-- An entry is { kind = "Hat", id = "123", name = "Cool Hat" }
		local function isWorn(entries)
			for _, entry in ipairs(entries) do
				local worn
				if entry.kind == "Face" then
					worn = look.face ~= nil and look.face.id == entry.id
				elseif SLOTS[entry.kind] then
					local part = look.parts[SLOTS[entry.kind]]
					worn = part ~= nil and part.id == entry.id
				else
					worn = findItem(entry.id) ~= nil
				end
				if not worn then
					return false
				end
			end
			return #entries > 0
		end

		local function addEntries(entries)
			-- A new head or face replaces the old head, face and headless
			for _, entry in ipairs(entries) do
				if entry.kind == "Face" or SLOTS[entry.kind] == "Head" then
					look.parts.Head = nil
					look.face = nil
					look.headless = false
				end
			end
			for _, entry in ipairs(entries) do
				if entry.kind == "Face" then
					look.face = { id = entry.id, name = entry.name, texture = entry.texture }
				elseif SLOTS[entry.kind] then
					look.parts[SLOTS[entry.kind]] = { id = entry.id, name = entry.name }
				elseif not findItem(entry.id) then
					table.insert(look.items, { id = entry.id, name = entry.name, type = ACCESSORIES[entry.kind] })
				end
			end
		end

		local function removeEntries(entries)
			for _, entry in ipairs(entries) do
				if entry.kind == "Face" then
					look.face = nil
				elseif SLOTS[entry.kind] then
					look.parts[SLOTS[entry.kind]] = nil
				else
					local index = findItem(entry.id)
					if index then
						table.remove(look.items, index)
					end
				end
			end
		end

		-- ---- Building and wearing ----

		local buildId = 0
		local built = { key = nil, model = nil }
		local avatarFace = false

		-- Has Roblox build a dummy wearing the look, so its pieces can be copied
		local function buildModel(look, rigType)
			local key = HttpService:JSONEncode({ rigType.Name, look.parts, look.items })
			if built.key == key then
				return built.model, key
			end

			local description = Instance.new("HumanoidDescription")
			description.BodyTypeScale = 0
			description.ProportionScale = 0
			pcall(function()
				description.UseAvatarSettings = false
			end)

			for property, part in pairs(look.parts) do
				description[property] = tonumber(part.id)
			end

			local accessories, tweaks = {}, {}
			for order, item in ipairs(look.items) do
				local layered = item.layered or not RIGID[item.type]
				if not layered or rigType == Enum.HumanoidRigType.R15 then
					tweaks[item.id] = item.adjust
					table.insert(accessories, {
						AssetId = tonumber(item.id),
						AccessoryType = Enum.AccessoryType[item.type],
						IsLayered = layered,
						Order = layered and order or nil,
						Puffiness = item.puffiness,
					})
				end
			end
			if #accessories > 0 then
				description:SetAccessories(accessories, true)
			end
			-- Put back position, rotation and size tweaks from copied players
			for _, child in ipairs(description:GetChildren()) do
				if child:IsA("AccessoryDescription") then
					for property, axes in pairs(tweaks[toId(child.AssetId)] or {}) do
						child[property] = Vector3.new(axes[1], axes[2], axes[3])
					end
				end
			end

			local model = callAsync(Players, "CreateHumanoidModelFromDescription", description, rigType)
			description:Destroy()
			return model, key
		end

		-- Where the neck sits, measured from the middle of the head
		local function neckPoint(character, head)
			local rig = head:FindFirstChild("NeckRigAttachment")
			if rig and rig:IsA("Attachment") then
				return rig.Position
			end
			for _, desc in ipairs(character:GetDescendants()) do
				if desc:IsA("Motor6D") and desc.Part1 == head then
					return desc.C1.Position
				end
			end
			return Vector3.new(0, -head.Size.Y / 2, 0)
		end

		local function hideHead(head)
			state.hidden[head] = head.Transparency
			head.Transparency = 1
			for _, child in ipairs(head:GetChildren()) do
				if child:IsA("Decal") then
					state.hidden[child] = child.Transparency
					child.Transparency = 1
				end
			end
		end

		-- Puts a copy of the new head over the real one, which is hidden
		local function wearHead(character, head, model, source)
			local offset = neckPoint(character, head) - neckPoint(model, source)
			local copy = source:Clone()
			for _, desc in ipairs(copy:GetDescendants()) do
				if desc:IsA("JointInstance") or desc:IsA("Constraint") or desc:IsA("WeldConstraint") then
					desc:Destroy()
				end
			end
			copy.Name = "AvatarHead"
			copy.Anchored = false
			copy.CanCollide = false
			copy.CanTouch = false
			copy.CanQuery = false
			copy.Massless = true
			copy.Color = head.Color
			copy.CFrame = head.CFrame * CFrame.new(offset)
			weld(head, copy, CFrame.new(offset), CFrame.new())
			copy.Parent = character

			hideHead(head)
			table.insert(state.added, copy)
			state.head = copy
		end

		-- R15 only: swaps the shape of one body part
		local function swapMesh(part, source)
			if not part or not source or not part:IsA("MeshPart") or not source:IsA("MeshPart") then
				return
			end
			local backup = part:Clone()
			if not backup then
				return
			end
			backup:ClearAllChildren()

			local size = part.Size
			part:ApplyMesh(source)
			part.Size = size
			table.insert(state.meshes, { part = part, backup = backup, size = size })

			for _, child in ipairs(part:GetChildren()) do
				if child:IsA("SurfaceAppearance") or child:IsA("WrapTarget") then
					table.insert(state.moved, { object = child, parent = part })
					child.Parent = nil
				end
			end
			for _, child in ipairs(source:GetChildren()) do
				if child:IsA("SurfaceAppearance") or child:IsA("WrapTarget") then
					local copy = child:Clone()
					copy.Parent = part
					table.insert(state.added, copy)
				end
			end
		end

		-- With "Keep Game Outfit" on, only the pieces you replaced come off.
		-- Colors, faces and headless alone never take your clothes off.
		local function pieceKeeper(look)
			return function(object)
				if not look.keep and (next(look.parts) or #look.items > 0) then
					return false
				elseif object:IsA("BodyColors") then
					return false
				elseif object:IsA("Shirt") then
					return not look.parts.Shirt
				elseif object:IsA("Pants") then
					return not look.parts.Pants
				elseif object:IsA("ShirtGraphic") then
					return not look.parts.GraphicTShirt
				elseif object:IsA("CharacterMesh") then
					return not look.parts[object.BodyPart.Name]
				end
				return true
			end
		end

		-- Puts a finished look on a character and returns how many items didn't fit
		local function dress(character, humanoid, head, model, look)
			startOutfit(character, pieceKeeper(look))

			-- Head first, so hats and hair line up with it
			local newHead = model and model:FindFirstChild("Head")
			if look.headless then
				state.headless = true
				hideHead(head)
			elseif look.parts.Head and newHead then
				wearHead(character, head, model, newHead)
			end

			local isR15 = humanoid.RigType == Enum.HumanoidRigType.R15
			local shapes, accessoryCount = {}, 0
			for _, object in ipairs(model and model:GetChildren() or {}) do
				if object:IsA("Shirt") or object:IsA("Pants") or object:IsA("ShirtGraphic") or object:IsA("CharacterMesh") then
					if object:IsA("CharacterMesh") then
						shapes[object.BodyPart.Name] = true
					end
					local copy = object:Clone()
					copy.Parent = character
					table.insert(state.added, copy)
				elseif object:IsA("Accessory") then
					accessoryCount += 1
					attach(character, object)
				end
			end

			local missing = math.max(#look.items - accessoryCount, 0)
			for _, limb in ipairs(LIMBS) do
				if look.parts[limb] and model then
					if isR15 then
						for _, name in ipairs(COLOR_PARTS[limb .. "Color3"]) do
							swapMesh(character:FindFirstChild(name), model:FindFirstChild(name))
						end
					elseif not shapes[limb] then
						missing += 1
					end
				end
			end

			for key, hex in pairs(look.colors) do
				local color = Color3.fromHex(hex)
				for _, name in ipairs(COLOR_PARTS[key .. "3"]) do
					local part = character:FindFirstChild(name)
					if part then
						state.colors[part] = state.colors[part] or part.Color
						part.Color = color
					end
				end
				if key == "HeadColor" and state.head then
					state.head.Color = color
				end
			end

			return missing
		end

		-- Returns true and how many items didn't fit, false and a reason,
		-- or nil if a newer change took over while this one was loading
		local function wearAvatar()
			local character = LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local head = character and character:FindFirstChild("Head")
			if not humanoid or not head then
				return false, "Your character isn't loaded"
			end

			buildId += 1
			local id = buildId
			local model = nil
			if next(look.parts) or #look.items > 0 then
				local ok, result, key = pcall(buildModel, look, humanoid.RigType)
				if id ~= buildId then
					if ok and result and result ~= built.model then
						result:Destroy()
					end
					return nil
				end
				if not ok or not result then
					return false, "Roblox couldn't load that item, so it was left out"
				end
				if result ~= built.model then
					if built.model then
						built.model:Destroy()
					end
					built.key, built.model = key, result
				end
				model = result
			end
			if character ~= LocalPlayer.Character then
				return false, "You respawned, try again"
			end

			avatarOn = true
			currentSkin = nil
			local missing = dress(character, humanoid, head, model, look)

			if look.face then
				avatarFace = true
				currentFace = look.face.texture
			elseif avatarFace then
				avatarFace = false
				resetFace()
			end
			applyFace()

			return true, missing
		end

		-- ---- Avatar tab ----

		local ACCENT, IDLE, BUTTON = Color3.fromRGB(88, 101, 242), Color3.fromRGB(34, 38, 48), Color3.fromRGB(42, 47, 60)
		local WHITE, GREY = Color3.fromRGB(240, 244, 255), Color3.fromRGB(150, 158, 178)

		local function style(object, position, size, parent)
			object.Position = position
			object.Size = size
			object.BackgroundColor3 = BUTTON
			object.BorderSizePixel = 0
			object.TextColor3 = WHITE
			object.TextSize = 11
			object.Font = Enum.Font.GothamBold
			object.Parent = parent
			addCorner(object, 6)
			return object
		end

		local function makeButton(text, position, size, parent, onClick)
			local button = Instance.new("TextButton")
			button.Text = text
			button.TextTruncate = Enum.TextTruncate.AtEnd
			style(button, position, size, parent)
			if onClick then
				button.MouseButton1Click:Connect(onClick)
			end
			return button
		end

		local function makeBox(placeholder, position, size, parent)
			local box = Instance.new("TextBox")
			box.PlaceholderText = placeholder
			box.Text = ""
			box.ClearTextOnFocus = false
			box.ClipsDescendants = true
			style(box, position, size, parent)
			box.Font = Enum.Font.Gotham
			return box
		end

		local function makeScroll(position, size, parent)
			local scroll = Instance.new("ScrollingFrame")
			scroll.Position = position
			scroll.Size = size
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.ScrollBarThickness = 4
			scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			scroll.Parent = parent
			return scroll
		end

		local function makeGrid(scroll, width, height)
			local layout = Instance.new("UIGridLayout")
			layout.CellSize = UDim2.new(0, width, 0, height)
			layout.CellPadding = UDim2.new(0, 6, 0, 6)
			layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = scroll
			local padding = Instance.new("UIPadding")
			padding.PaddingTop = UDim.new(0, 2)
			padding.PaddingLeft = UDim.new(0, 2)
			padding.Parent = scroll
		end

		local function clearButtons(parent)
			for _, child in ipairs(parent:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
		end

		local Status = Instance.new("TextLabel")
		Status.Size = UDim2.new(1, -16, 0, 14)
		Status.Position = UDim2.new(0, 8, 0, 28)
		Status.BackgroundTransparency = 1
		Status.Text = "Tip: Copy Player with an empty box starts from your own avatar"
		Status.TextColor3 = GREY
		Status.TextSize = 11
		Status.TextTruncate = Enum.TextTruncate.AtEnd
		Status.Font = Enum.Font.Gotham
		Status.Parent = AvatarPage

		local function say(text)
			Status.Text = text
		end

		local views, viewButtons = {}, {}
		local refresh
		local wornCount = 0
		local VIEW_NAMES = { "Items", "Wearing", "Body", "Outfits" }

		local function showView(selected)
			for name, view in pairs(views) do
				local active = name == selected
				view.Visible = active
				viewButtons[name].BackgroundColor3 = active and ACCENT or IDLE
				viewButtons[name].TextColor3 = active and WHITE or GREY
			end
		end

		for index, name in ipairs(VIEW_NAMES) do
			local view = Instance.new("Frame")
			view.Size = UDim2.new(1, -16, 1, -50)
			view.Position = UDim2.new(0, 8, 0, 46)
			view.BackgroundTransparency = 1
			view.Parent = AvatarPage
			views[name] = view
			SearchReveal[view] = function()
				showView(name)
			end
			viewButtons[name] = makeButton(name, UDim2.new((index - 1) / 5, 9 - index, 0, 0), UDim2.new(1 / 5, -7, 0, 24), AvatarPage, function()
				showView(name)
			end)
		end
		local PowerBtn = makeButton("Avatar: OFF", UDim2.new(4 / 5, 4, 0, 0), UDim2.new(1 / 5, -12, 0, 24), AvatarPage)

		-- Wearing view
		makeButton("Clear All", UDim2.new(0, 0, 0, 0), UDim2.new(0, 80, 0, 24), views.Wearing, function()
			look = emptyLook()
			lastGood = emptyLook()
			stopAvatar()
			restore()
			applyFace()
			say("Cleared. Back to your game character.")
		end)
		local KeepBtn = makeButton("Keep Game Outfit: OFF", UDim2.new(0, 86, 0, 0), UDim2.new(0, 150, 0, 24), views.Wearing, function()
			look.keep = not look.keep
			if avatarOn then
				updateAvatar(look.keep and "Wearing it over your game outfit" or "Game outfit hidden")
			else
				refresh()
			end
		end)
		local WearingHint = Instance.new("TextLabel")
		WearingHint.Size = UDim2.new(1, 0, 0, 14)
		WearingHint.Position = UDim2.new(0, 0, 0, 28)
		WearingHint.BackgroundTransparency = 1
		WearingHint.TextColor3 = GREY
		WearingHint.TextSize = 11
		WearingHint.Font = Enum.Font.Gotham
		WearingHint.Parent = views.Wearing
		local WearingScroll = makeScroll(UDim2.new(0, 0, 0, 46), UDim2.new(1, 0, 1, -46), views.Wearing)
		makeGrid(WearingScroll, 62, 62)

		-- Body view (buttons are filled in by refresh)
		local HeadlessBtn = makeButton("Headless: OFF", UDim2.new(1 / 3, 2, 0, 0), UDim2.new(1 / 3, -4, 0, 24), views.Body)

		local thumbs = {}

		local function thumbUrl(kind, id)
			return string.format("rbxthumb://type=%s&id=%s&w=150&h=150", kind, id)
		end

		local function makeThumb(parent, image, order, name, onClick)
			local thumb = Instance.new("ImageButton")
			thumb.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
			thumb.BorderSizePixel = 0
			thumb.Image = image
			thumb.LayoutOrder = order
			thumb.Parent = parent
			addCorner(thumb, 6)
			thumb.MouseEnter:Connect(function()
				say(name)
			end)
			thumb.MouseButton1Click:Connect(onClick)
			return thumb
		end

		Share.showCount = function()
			local text = wornCount > 0 and "Tap an item to take it off" or "Nothing on yet"
			if Share.on then
				if Share.count == 0 then
					text ..= "  -  No other Blizzard users here yet"
				else
					text ..= "  -  Sharing with " .. Share.count .. (Share.count == 1 and " Blizzard user here" or " Blizzard users here")
				end
			end
			WearingHint.Text = text
		end

		-- Redraws everything that depends on the current look
		refresh = function()
			PowerBtn.Text = avatarOn and "Avatar: ON" or "Avatar: OFF"
			PowerBtn.BackgroundColor3 = avatarOn and Color3.fromRGB(28, 110, 70) or BUTTON
			KeepBtn.Text = look.keep and "Keep Game Outfit: ON" or "Keep Game Outfit: OFF"
			KeepBtn.BackgroundColor3 = look.keep and ACCENT or BUTTON
			HeadlessBtn.Text = look.headless and "Headless: ON" or "Headless: OFF"
			HeadlessBtn.BackgroundColor3 = look.headless and ACCENT or BUTTON

			for thumb, info in pairs(thumbs) do
				info.outline.Enabled = info.entries ~= nil and isWorn(info.entries)
			end

			clearButtons(WearingScroll)
			local count = 0
			local function addWorn(kind, item, image)
				count += 1
				local name = item.name or kind
				makeThumb(WearingScroll, image or thumbUrl("Asset", item.id), count, name, function()
					removeEntries({ { kind = kind, id = item.id } })
					updateAvatar("Took off " .. name)
				end)
			end
			if look.face then
				addWorn("Face", look.face, look.face.texture)
			end
			for _, kind in ipairs({ "Head", "Shirt", "Pants", "TShirt", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }) do
				if look.parts[SLOTS[kind]] then
					addWorn(kind, look.parts[SLOTS[kind]])
				end
			end
			for _, item in ipairs(look.items) do
				addWorn("Accessory", item)
			end
			wornCount = count
			Share.showCount()
		end

		updateAvatar = function(message)
			say("Loading...")
			local ok, detail = wearAvatar()
			if ok == nil then
				return
			end
			if ok then
				lastGood = copyLook(look)
				if detail > 0 then
					message ..= string.format(" (%d item(s) don't fit this body type)", detail)
				end
				say(message)
			else
				look = copyLook(lastGood)
				say(detail)
			end
			refresh()
		end

		local function toggleEntries(entries, name)
			if #entries == 0 then
				say("There's nothing wearable in that")
			elseif isWorn(entries) then
				removeEntries(entries)
				updateAvatar("Took off " .. name)
			else
				say("Loading...")
				for _, entry in ipairs(entries) do
					if entry.kind == "Face" then
						entry.texture = entry.texture or textureFromId(entry.id)
					end
				end
				addEntries(entries)
				updateAvatar("Added " .. name)
			end
		end

		-- ---- Finding items ----

		local function entriesFromList(list)
			local entries = {}
			for _, item in ipairs(list or {}) do
				local kind = typeName(item.AssetType)
				if kind and wearable(kind) then
					table.insert(entries, { kind = kind, id = toId(item.Id), name = item.Name })
				end
			end
			return entries
		end

		-- Returns the bundle's wearable items and its name
		local function loadBundle(id)
			local ok, details = pcall(callAsync, AvatarEditorService, "GetItemDetails", tonumber(id), Enum.AvatarItemType.Bundle)
			if ok and details and details.BundledItems then
				return entriesFromList(details.BundledItems), details.Name
			end
			ok, details = pcall(function()
				return AssetService:GetBundleDetailsAsync(tonumber(id))
			end)
			if ok and details then
				return entriesFromList(details.Items), details.Name
			end
			return nil
		end

		-- Accepts a plain ID or a catalog / bundle link
		local function loadFromId(text)
			local bundleId = text:match("bundles?/(%d+)")
			local id = bundleId or text:match("catalog/(%d+)") or text:match("%d+")
			if not id then
				return nil
			end
			if not bundleId then
				local ok, info = pcall(callAsync, MarketplaceService, "GetProductInfo", tonumber(id), Enum.InfoType.Asset)
				if ok and info then
					local kind = typeNames[info.AssetTypeId]
					-- Images (1) and decals (13) can be used as a face
					if info.AssetTypeId == 1 or info.AssetTypeId == 13 then
						kind = "Face"
					end
					if kind and wearable(kind) then
						return { { kind = kind, id = toId(id), name = info.Name } }, info.Name
					end
				end
			end
			return loadBundle(id)
		end

		local ItemBox = makeBox("Search words, item ID or link, or username", UDim2.new(0, 0, 0, 0), UDim2.new(1, -110, 0, 26), views.Items)
		local FilterBtn = makeButton("Type: All", UDim2.new(1, -104, 0, 0), UDim2.new(0, 104, 0, 26), views.Items)
		local ItemScroll = makeScroll(UDim2.new(0, 0, 0, 62), UDim2.new(1, 0, 1, -62), views.Items)
		makeGrid(ItemScroll, 62, 62)
		local FilterScroll = makeScroll(UDim2.new(0, 0, 0, 62), UDim2.new(1, 0, 1, -62), views.Items)
		makeGrid(FilterScroll, 98, 24)
		FilterScroll.Visible = false

		local FILTERS = {
			{ name = "All" },
			{ name = "Hair", assets = { "HairAccessory" } },
			{ name = "Hats", assets = { "Hat" } },
			{ name = "Heads", bundles = { "DynamicHead", "DynamicHeadAvatar" } },
			{ name = "Bodies", bundles = { "BodyParts" } },
			{ name = "Shirts", assets = { "Shirt" } },
			{ name = "Pants", assets = { "Pants" } },
			{ name = "T-Shirts", assets = { "TShirt" } },
			{ name = "Face Items", assets = { "FaceAccessory" } },
			{ name = "Back", assets = { "BackAccessory" } },
			{ name = "Neck", assets = { "NeckAccessory" } },
			{ name = "Shoulder", assets = { "ShoulderAccessory" } },
			{ name = "Front", assets = { "FrontAccessory" } },
			{ name = "Waist", assets = { "WaistAccessory" } },
			{ name = "3D Clothes", assets = { "TShirtAccessory", "ShirtAccessory", "PantsAccessory", "JacketAccessory", "SweaterAccessory", "ShortsAccessory", "DressSkirtAccessory" } },
			{ name = "3D Shoes", bundles = { "Shoes" } },
		}
		local filter = FILTERS[1]
		local searchId = 0

		local function toEnums(enum, names)
			local list = {}
			for _, name in ipairs(names) do
				table.insert(list, enum[name])
			end
			return list
		end

		local function showResults(pages, id, shown)
			for _, item in ipairs(pages:GetCurrentPage()) do
				local isBundle = typeName(item.ItemType) == "Bundle"
				local entries
				if isBundle then
					entries = item.BundledItems and entriesFromList(item.BundledItems)
				else
					entries = entriesFromList({ item })
				end

				-- Skip emotes, gear and animations. Unopened bundles load on tap.
				if not entries and typeName(item.BundleType) ~= "Animations" or entries and #entries > 0 then
					shown += 1
					local info = { entries = entries }
					local thumb = makeThumb(ItemScroll, thumbUrl(isBundle and "BundleThumbnail" or "Asset", toId(item.Id)), shown, item.Name, function()
						info.entries = info.entries or loadBundle(toId(item.Id)) or {}
						toggleEntries(info.entries, item.Name)
					end)
					info.outline = Instance.new("UIStroke")
					info.outline.Color = Color3.fromRGB(0, 255, 140)
					info.outline.Thickness = 2
					info.outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					info.outline.Enabled = entries ~= nil and isWorn(entries)
					info.outline.Parent = thumb
					thumbs[thumb] = info
				end
			end

			if not pages.IsFinished then
				local more
				more = makeButton("More", UDim2.new(), UDim2.new(), ItemScroll, function()
					more:Destroy()
					local ok = pcall(function()
						pages:AdvanceToNextPageAsync()
					end)
					if id ~= searchId then
						return
					end
					if ok then
						showResults(pages, id, shown)
					else
						say("Couldn't load more. Wait a bit and search again.")
					end
				end)
				more.LayoutOrder = shown + 1
			end
			return shown
		end

		local function search()
			searchId += 1
			local id = searchId
			FilterScroll.Visible = false
			ItemScroll.Visible = true
			ItemScroll.CanvasPosition = Vector2.new(0, 0)
			table.clear(thumbs)
			clearButtons(ItemScroll)
			say("Searching...")

			local ok, pages = pcall(function()
				local params = CatalogSearchParams.new()
				params.SearchKeyword = ItemBox.Text
				params.IncludeOffSale = true
				if filter.assets then
					params.AssetTypes = toEnums(Enum.AvatarAssetType, filter.assets)
				end
				if filter.bundles then
					params.BundleTypes = toEnums(Enum.BundleType, filter.bundles)
				end
				return callAsync(AvatarEditorService, "SearchCatalog", params)
			end)
			if id ~= searchId then
				return
			end
			if not ok or not pages then
				say("Search failed. Wait a bit, or paste an item ID instead.")
				return
			end
			say(showResults(pages, id, 0) > 0 and "Tap an item to wear it, tap again to take it off" or "Nothing found")
		end

		for index, option in ipairs(FILTERS) do
			local button = makeButton(option.name, UDim2.new(), UDim2.new(), FilterScroll, function()
				filter = option
				FilterBtn.Text = "Type: " .. option.name
				search()
			end)
			button.LayoutOrder = index
		end
		FilterBtn.MouseButton1Click:Connect(function()
			FilterScroll.Visible = not FilterScroll.Visible
			ItemScroll.Visible = not FilterScroll.Visible
		end)

		ItemBox.FocusLost:Connect(function(enterPressed)
			if enterPressed then
				search()
			end
		end)
		makeButton("Search", UDim2.new(0, 0, 0, 32), UDim2.new(1 / 3, -4, 0, 24), views.Items, search)

		makeButton("Add ID / Link", UDim2.new(1 / 3, 2, 0, 32), UDim2.new(1 / 3, -4, 0, 24), views.Items, function()
			if not ItemBox.Text:match("%d") then
				say("Paste an item ID or catalog link in the box first")
				return
			end
			say("Looking up item...")
			local entries, name = loadFromId(ItemBox.Text)
			if entries then
				toggleEntries(entries, name or "item")
			else
				say("That ID isn't something you can wear")
			end
		end)

		-- ---- Copying a player ----

		local function findUserId(text)
			if text == "" then
				return LocalPlayer.UserId
			end
			if text:match("^%d+$") then
				return tonumber(text)
			end
			for _, player in ipairs(Players:GetPlayers()) do
				if player.Name:lower() == text:lower() or player.DisplayName:lower() == text:lower() then
					return player.UserId
				end
			end
			return callAsync(Players, "GetUserIdFromName", text)
		end

		local function lookFromDescription(description)
			local new = emptyLook()
			for _, property in pairs(SLOTS) do
				if description[property] ~= 0 then
					new.parts[property] = { id = toId(description[property]) }
				end
			end
			for _, key in ipairs(COLOR_KEYS) do
				new.colors[key] = description[key]:ToHex()
			end
			if description.Face ~= 0 then
				local id = toId(description.Face)
				new.face = { id = id, texture = textureFromId(id) }
			end

			local accessories = description:GetAccessories(true)
			table.sort(accessories, function(a, b)
				return (a.Order or 0) < (b.Order or 0)
			end)
			for _, info in ipairs(accessories) do
				table.insert(new.items, {
					id = toId(info.AssetId),
					type = info.AccessoryType.Name,
					layered = info.IsLayered or nil,
					puffiness = info.Puffiness,
				})
			end

			-- Remember any position, rotation or size tweaks the player made
			for _, child in ipairs(description:GetChildren()) do
				if child:IsA("AccessoryDescription") and not child.IsLayered then
					for _, item in ipairs(new.items) do
						if item.id == toId(child.AssetId) then
							item.adjust = {}
							for _, property in ipairs({ "Position", "Rotation", "Scale" }) do
								local value = child[property]
								item.adjust[property] = { value.X, value.Y, value.Z }
							end
						end
					end
				end
			end
			return new
		end

		makeButton("Copy Player", UDim2.new(2 / 3, 4, 0, 32), UDim2.new(1 / 3, -4, 0, 24), views.Items, function()
			local text = ItemBox.Text:match("^%s*@?(.-)%s*$")
			say("Loading avatar...")
			local ok, new = pcall(function()
				return lookFromDescription(callAsync(Players, "GetHumanoidDescriptionFromUserId", findUserId(text)))
			end)
			if not ok then
				say("Couldn't find that player")
				return
			end
			look = new
			updateAvatar("Copied " .. (text == "" and "your avatar" or text))
		end)

		-- ---- Body: colors and headless ----

		local PAINT = { { "Whole Body" }, { "Head", "HeadColor" }, { "Torso", "TorsoColor" }, { "Left Arm", "LeftArmColor" }, { "Right Arm", "RightArmColor" }, { "Left Leg", "LeftLegColor" }, { "Right Leg", "RightLegColor" } }
		local paintIndex = 1

		local function paintBody(color)
			local target = PAINT[paintIndex]
			for _, key in ipairs(target[2] and { target[2] } or COLOR_KEYS) do
				look.colors[key] = color:ToHex()
			end
			updateAvatar("Painted " .. target[1]:lower())
		end

		local PaintBtn
		PaintBtn = makeButton("Paint: Whole Body", UDim2.new(0, 0, 0, 0), UDim2.new(1 / 3, -4, 0, 24), views.Body, function()
			paintIndex = paintIndex % #PAINT + 1
			PaintBtn.Text = "Paint: " .. PAINT[paintIndex][1]
		end)

		HeadlessBtn.MouseButton1Click:Connect(function()
			look.headless = not look.headless
			updateAvatar(look.headless and "Headless on" or "Headless off")
		end)

		local ColorBox = makeBox("#FF8800 or 255,136,0", UDim2.new(2 / 3, 4, 0, 0), UDim2.new(1 / 3, -4, 0, 24), views.Body)
		ColorBox.FocusLost:Connect(function()
			local text = ColorBox.Text
			local hex = text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
			local r, g, b = text:match("(%d+)%D+(%d+)%D+(%d+)")
			if hex then
				paintBody(Color3.fromHex(hex))
			elseif r then
				paintBody(Color3.fromRGB(math.min(tonumber(r), 255), math.min(tonumber(g), 255), math.min(tonumber(b), 255)))
			elseif text ~= "" then
				say("Type a color like #FF8800 or 255,136,0")
			end
		end)

		local SwatchScroll = makeScroll(UDim2.new(0, 0, 0, 30), UDim2.new(1, 0, 1, -30), views.Body)
		makeGrid(SwatchScroll, 28, 28)
		local SWATCHES = {
			"FFE4CC", "FFDBAC", "F1C27D", "E0AC69", "D7A06E", "C68642", "A3785A", "8D5524", "6B4226", "4A2C1A", "2E1A12",
			"FF5959", "FF9A3C", "FFE14D", "8CE04F", "2FBF71", "35C9C9", "3FA7FF", "3F5BFF", "8A4FFF", "D24BFF", "FF6FC2",
			"FFFFFF", "C8C8C8", "8C8C8C", "505050", "111111", "F5CD30", "0D69AC", "A4BD47", "7F9F5F", "8B0000", "FFB3D9",
		}
		for index, hex in ipairs(SWATCHES) do
			local swatch = makeButton("", UDim2.new(), UDim2.new(), SwatchScroll, function()
				paintBody(Color3.fromHex(hex))
			end)
			swatch.BackgroundColor3 = Color3.fromHex(hex)
			swatch.LayoutOrder = index
		end

		-- ---- Saved outfits ----

		local outfits = {}
		pcall(function()
			for _, outfit in ipairs(HttpService:JSONDecode(readfile(OUTFIT_FILE))) do
				if outfit.name and outfit.look and outfit.look.parts and outfit.look.items and outfit.look.colors then
					table.insert(outfits, outfit)
				end
			end
		end)

		local function saveOutfits()
			if not writefile then
				return false
			end
			return (pcall(function()
				writefile(OUTFIT_FILE, HttpService:JSONEncode(outfits))
			end))
		end

		local OutfitBox = makeBox("Outfit name", UDim2.new(0, 0, 0, 0), UDim2.new(1, -110, 0, 26), views.Outfits)
		local OutfitScroll = makeScroll(UDim2.new(0, 0, 0, 32), UDim2.new(1, 0, 1, -32), views.Outfits)
		local OutfitLayout = Instance.new("UIListLayout")
		OutfitLayout.Padding = UDim.new(0, 4)
		OutfitLayout.SortOrder = Enum.SortOrder.LayoutOrder
		OutfitLayout.Parent = OutfitScroll

		local function listOutfits()
			clearButtons(OutfitScroll)
			for index, outfit in ipairs(outfits) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -8, 0, 28)
				row.BackgroundTransparency = 1
				row.LayoutOrder = index
				row.Parent = OutfitScroll

				makeButton(outfit.name, UDim2.new(0, 0, 0, 0), UDim2.new(1, -66, 1, 0), row, function()
					look = copyLook(outfit.look)
					updateAvatar("Wearing " .. outfit.name)
				end)

				-- Deleting takes two taps
				local deleteBtn
				deleteBtn = makeButton("Delete", UDim2.new(1, -60, 0, 0), UDim2.new(0, 60, 1, 0), row, function()
					if deleteBtn.Text == "Delete" then
						deleteBtn.Text = "Sure?"
						task.delay(3, function()
							deleteBtn.Text = "Delete"
						end)
						return
					end
					table.remove(outfits, table.find(outfits, outfit))
					saveOutfits()
					listOutfits()
					say("Deleted " .. outfit.name)
				end)
			end
		end

		makeButton("Save Outfit", UDim2.new(1, -104, 0, 0), UDim2.new(0, 104, 0, 26), views.Outfits, function()
			if lookIsEmpty() then
				say("Put something on first")
				return
			end
			local name = OutfitBox.Text:match("^%s*(.-)%s*$")
			if name == "" then
				name = "Outfit " .. (#outfits + 1)
			end

			-- Saving with a name you already used replaces that outfit
			local new = { name = name, look = copyLook(look) }
			local replaced = false
			for index, outfit in ipairs(outfits) do
				if outfit.name == name then
					outfits[index] = new
					replaced = true
				end
			end
			if not replaced then
				table.insert(outfits, new)
			end
			local saved = saveOutfits()
			listOutfits()
			say("Saved " .. name .. (saved and "" or " (only until you leave: no file support)"))
		end)

		-- ---- On / off, and staying in sync with the Skins tab ----

		stopAvatar = function()
			avatarOn = false
			buildId += 1
			if avatarFace then
				avatarFace = false
				resetFace()
			end
			refresh()
		end

		PowerBtn.MouseButton1Click:Connect(function()
			if avatarOn then
				stopAvatar()
				restore()
				applyFace()
				say("Back to your game character")
			elseif lookIsEmpty() then
				say("Add an item or copy a player first")
			else
				updateAvatar("Avatar on")
			end
		end)

		-- Picking a face in the Skins tab also changes the custom avatar
		setAvatarFace = function(texture)
			if avatarOn then
				look.parts.Head = nil
				look.headless = false
				look.face = { name = "Face", texture = texture }
				updateAvatar("Face changed")
			end
		end

		-- ---- Sharing: turning a look into a short message and back ----

		local SHARED_PARTS = { "Shirt", "Pants", "GraphicTShirt", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }

		-- Faces are sent as an ID: "t" for a picture, "d" for a decal thumbnail
		local function packFace(texture)
			local id = texture and texture:match("%d%d%d%d%d+")
			return id and ((texture:find("rbxthumb") and "d" or "t") .. id) or ""
		end

		local function unpackFace(text)
			local kind, id = text:match("^([td])(%d+)$")
			if not kind or #id > 20 then
				return nil
			end
			return kind == "t" and "rbxassetid://" .. id or string.format("rbxthumb://type=Asset&id=%s&w=420&h=420", id)
		end

		-- What you have on right now: { parts, items, colors, face, flags, skin }
		Share.current = function()
			local parts, items, colors, skin, flags = {}, {}, {}, {}, 0
			local face = packFace(currentFace)
			if avatarOn then
				for _, property in ipairs(SHARED_PARTS) do
					if look.parts[property] then
						table.insert(parts, { property, look.parts[property].id })
					end
				end
				for _, item in ipairs(look.items) do
					local tweak = {}
					for _, property in ipairs(item.adjust and { "Position", "Rotation", "Scale" } or {}) do
						for axis = 1, 3 do
							table.insert(tweak, math.round(item.adjust[property][axis] * 1000) / 1000)
						end
					end
					table.insert(items, { item.id, item.type, item.layered and 1 or 0, item.puffiness or -1, tweak })
				end
				for _, key in ipairs(next(look.colors) and COLOR_KEYS or {}) do
					table.insert(colors, look.colors[key] or "")
				end
				flags = 1 + (look.headless and 2 or 0) + (look.keep and 4 or 0)
			elseif currentSkin then
				local isExtra = currentSkin.Parent and currentSkin.Parent.Name == "Skins"
				skin = isExtra and { currentSkin.Parent.Parent.Name, currentSkin.Name } or { currentSkin.Name }
			end
			return { parts, items, colors, face, flags, skin }
		end

		-- Messages come from other people, so only accept exactly what we expect
		local function isId(value)
			return type(value) == "string" and #value <= 20 and value:match("^%d+$") ~= nil
		end

		local accessoryTypes = {}
		for _, name in pairs(ACCESSORIES) do
			accessoryTypes[name] = true
		end

		local function unpackLook(data)
			local new = emptyLook()
			for _, part in ipairs(data[1]) do
				if table.find(SHARED_PARTS, part[1]) and isId(part[2]) then
					new.parts[part[1]] = { id = part[2] }
				end
			end
			for index, item in ipairs(data[2]) do
				if index <= 30 and isId(item[1]) and accessoryTypes[item[2]] then
					local entry = { id = item[1], type = item[2], layered = item[3] == 1 or nil }
					if type(item[4]) == "number" and item[4] >= 0 and item[4] <= 1 then
						entry.puffiness = item[4]
					end
					local tweak, fine = item[5], type(item[5]) == "table" and #item[5] == 9
					for axis = 1, fine and 9 or 0 do
						local limit = axis <= 3 and 1 or axis <= 6 and 360 or 2
						local value = tweak[axis]
						fine = fine and type(value) == "number" and math.abs(value) <= limit and (axis <= 6 or value >= 0.3)
					end
					if fine then
						entry.adjust = {
							Position = { tweak[1], tweak[2], tweak[3] },
							Rotation = { tweak[4], tweak[5], tweak[6] },
							Scale = { tweak[7], tweak[8], tweak[9] },
						}
					end
					table.insert(new.items, entry)
				end
			end
			for index, key in ipairs(COLOR_KEYS) do
				local hex = data[3][index]
				if type(hex) == "string" and hex:match("^%x%x%x%x%x%x$") then
					new.colors[key] = hex
				end
			end
			new.headless = data[5] % 4 >= 2
			new.keep = data[5] % 8 >= 4
			return new
		end

		local function findSkin(names)
			local skin = characters and type(names[1]) == "string" and characters:FindFirstChild(names[1])
			if skin and type(names[2]) == "string" then
				local extras = skin:FindFirstChild("Skins")
				skin = extras and extras:FindFirstChild(names[2])
			end
			return skin and skin:FindFirstChild("Clothes") and skin or nil
		end

		-- ---- Sharing: dressing other players on your screen ----

		-- Each player's changes are kept apart, so they can be undone one by one
		local others = {}

		local function withState(theirs, work)
			local mine = state
			state = theirs
			pcall(work)
			theirs, state = state, mine
			return theirs
		end

		Share.undress = function(player)
			local entry = others[player]
			if entry then
				others[player] = nil
				entry.gone = true
				withState(entry.state, restore)
			end
		end

		-- Returns false if their character isn't loaded yet
		Share.dress = function(player, data)
			Share.undress(player)
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local head = character and character:FindFirstChild("Head")
			if not humanoid or not head then
				return false
			end

			local ok, theirLook = pcall(unpackLook, data)
			if not ok then
				return true
			end
			local skin = data[5] == 0 and findSkin(data[6])
			local texture = unpackFace(data[4])
			if not skin and not texture and not theirLook.headless and not next(theirLook.parts)
				and #theirLook.items == 0 and not next(theirLook.colors) then
				return true
			end
			local entry = { state = nil }
			others[player] = entry

			local model = nil
			if not skin and (next(theirLook.parts) or #theirLook.items > 0) then
				local built2, result = pcall(buildModel, theirLook, humanoid.RigType)
				if not built2 or not result then
					return true
				end
				model = result
			end

			if not entry.gone and player.Character == character then
				entry.state = withState(nil, function()
					if skin then
						wear(skin, character)
					else
						dress(character, humanoid, head, model, theirLook)
					end
					wearFace(character, texture)
				end)
			end
			if model and model ~= built.model then
				model:Destroy()
			end
			return true
		end

		-- Running the script again puts your game character back first
		ScreenGui.Destroying:Connect(function()
			avatarOn = false
			buildId += 1
			restore()
			restoreFace()
			for player in pairs(others) do
				Share.undress(player)
			end
		end)

		listOutfits()
		showView("Items")
		refresh()
	end

	-- If the Avatar tab ever fails to load, the rest of the menu still works
	local avatarOk, avatarError = pcall(buildAvatarTab)
	if not avatarOk then
		addLog("Avatar tab failed to load: " .. tostring(avatarError), Color3.fromRGB(255, 120, 120))
	end

	-- Put the skin back on after respawning (stops once the menu is closed)
	local connection
	connection = LocalPlayer.CharacterAdded:Connect(function()
		if not SkinScroll:IsDescendantOf(game) then
			connection:Disconnect()
			return
		end
		state = nil
		task.wait(1.5)
		if avatarOn then
			updateAvatar("Avatar back on after respawning")
		elseif currentSkin then
			wear(currentSkin)
		end
		applyFace()
	end)
end

task.wait() -- let the game draw a frame while loading

-- ========================
-- NAME CHANGER (client side only)
-- ========================
do
	local UserInputService = game:GetService("UserInputService")

	local customName, customColor, customFont = nil, nil, nil
	local originals = setmetatable({}, { __mode = "k" })

	-- Your name tag: Workspace.<username>.Head.NameGUI.name
	local function getNameLabel(character)
		character = character or LocalPlayer.Character
		local head = character and character:FindFirstChild("Head")
		local gui = head and head:FindFirstChild("NameGUI")
		local label = gui and gui:FindFirstChild("name")
		if label and label:IsA("TextLabel") then
			return label
		end
		return gui and gui:FindFirstChildWhichIsA("TextLabel", true)
	end

	-- Paints a name tag, remembering in store how it looked before
	local function paintTag(label, store, name, color, font)
		if not label or not (name or color or font) then
			return
		end

		if not store[label] then
			local gradient = label:FindFirstChildOfClass("UIGradient")
			store[label] = {
				text = label.Text,
				color = label.TextColor3,
				rich = label.RichText,
				font = label.FontFace,
				gradient = gradient,
				gradientOn = gradient and gradient.Enabled,
			}
		end
		local original = store[label]

		if font then
			label.Font = font
		end
		-- With only a font picked, the name and its colors stay as they are
		if not name and not color then
			return
		end

		label.RichText = false
		label.Text = name or (original.text:gsub("<[^>]+>", ""))
		label.TextColor3 = color or original.color
		-- A gradient would tint over the chosen color
		if original.gradient then
			original.gradient.Enabled = color == nil and original.gradientOn
		end
	end

	local function restoreTags(store)
		for label, original in pairs(store) do
			label.RichText = original.rich
			label.Text = original.text
			label.TextColor3 = original.color
			label.FontFace = original.font
			if original.gradient then
				original.gradient.Enabled = original.gradientOn
			end
		end
		table.clear(store)
	end

	local function applyName()
		paintTag(getNameLabel(), originals, customName, customColor, customFont)
	end

	-- ---- Sharing names with other Blizzard users ----

	-- A short list of bad words, scrambled so nobody has to read them here
	local BLOCKED = {}
	for word in ("shpx fuvg ovgpu phag avttre avttn snttbg snttl ergneq juber fyhg chffl cravf intvan cbea uragnv encvfg uvgyre anmv xvxr genaal puvax qvyqb oybjwbo betnfz qvpxurnq nffubyr onfgneq xlf xvyylbhefrys wrexbss bayls"):gmatch("%a+") do
		word = word:gsub("%a", function(letter)
			return string.char((string.byte(letter) - 97 + 13) % 26 + 97)
		end)
		table.insert(BLOCKED, word)
	end
	local LOOKALIKES = { ["0"] = "o", ["1"] = "i", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["7"] = "t", ["!"] = "i" }

	-- Returns the name if it's fine to show to other people, or nil
	Share.cleanName = function(text)
		if type(text) ~= "string" or #text > 120 or not utf8.len(text) then
			return nil
		end
		-- Plain letters, numbers, simple marks and emoji only
		local kept, count = {}, 0
		for _, code in utf8.codes(text) do
			local symbol = utf8.char(code)
			local emoji = code >= 0x1F300 and code <= 0x1FAFF or code >= 0x2600 and code <= 0x27BF or code == 0x2B50 or code == 0xFE0F or code == 0x200D
			if count < 24 and (emoji or symbol:match("^[%w _%-!']$")) then
				count += 1
				table.insert(kept, symbol)
			end
		end
		local name = table.concat(kept):match("^%s*(.-)%s*$")
		if name == "" then
			return nil
		end

		local letters = name:lower():gsub(".", LOOKALIKES):gsub("[^a-z]", "")
		-- Also check with stretched letters squeezed: "hellllo" becomes "helo" and "hello"
		local squeezed, doubled = "", ""
		for letter in letters:gmatch(".") do
			if squeezed:sub(-1) ~= letter then
				squeezed ..= letter
			end
			if doubled:sub(-2) ~= letter .. letter then
				doubled ..= letter
			end
		end
		for _, word in ipairs(BLOCKED) do
			-- Short ones only count as a whole word, so "skyscraper" is fine
			if #word <= 3 then
				for whole in name:lower():gmatch("%a+") do
					if whole == word then
						return nil
					end
				end
			elseif doubled:find(word, 1, true) or not word:find("(%a)%1") and squeezed:find(word, 1, true) then
				return nil
			end
		end
		return name
	end

	-- What gets sent: { name, color, font }, or {} if you haven't changed anything
	Share.currentName = function()
		local name = customName and Share.cleanName(customName) or ""
		if name == "" and not customColor and not customFont then
			return {}
		end
		return { name, customColor and customColor:ToHex() or "", customFont and customFont.Name or "" }
	end

	local theirOriginals = setmetatable({}, { __mode = "k" })
	local theirNames = {}

	local function applyTheirNames()
		for player, tag in pairs(theirNames) do
			paintTag(getNameLabel(player.Character), theirOriginals, tag.name, tag.color, tag.font)
		end
	end

	-- Shows another player's shared name, or puts their real one back
	Share.setName = function(player, data)
		local old = theirNames[player]
		if old and old.data == data then
			return
		end
		local label = player.Character and getNameLabel(player.Character)
		if old and label and theirOriginals[label] then
			restoreTags({ [label] = theirOriginals[label] })
			theirOriginals[label] = nil
		end
		theirNames[player] = nil
		if type(data) ~= "table" then
			return
		end

		local tag = { data = data, name = Share.cleanName(data[1]) }
		if type(data[2]) == "string" and data[2]:match("^%x%x%x%x%x%x$") then
			tag.color = Color3.fromHex(data[2])
		end
		if type(data[3]) == "string" and data[3]:match("^%w+$") then
			pcall(function()
				tag.font = Enum.Font[data[3]]
			end)
		end
		if tag.name or tag.color or tag.font then
			theirNames[player] = tag
			applyTheirNames()
		end
	end

	-- Running the script again puts everyone's real name back first
	ScreenGui.Destroying:Connect(function()
		table.clear(theirNames)
		customName, customColor, customFont = nil, nil, nil
		restoreTags(theirOriginals)
		restoreTags(originals)
	end)

	local NameBox = Instance.new("TextBox")
	NameBox.Size = UDim2.new(1, -166, 0, 36)
	NameBox.Position = UDim2.new(0, 158, 0, 4)
	NameBox.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
	NameBox.PlaceholderText = "New name (press Enter)"
	NameBox.Text = ""
	NameBox.ClearTextOnFocus = false
	NameBox.TextColor3 = Color3.fromRGB(240, 244, 255)
	NameBox.TextSize = 13
	NameBox.Font = Enum.Font.GothamBold
	NameBox.Parent = NamePage
	addCorner(NameBox, 6)

	local ResetName = Instance.new("TextButton")
	ResetName.Size = UDim2.new(1, -166, 0, 32)
	ResetName.Position = UDim2.new(0, 158, 0, 48)
	ResetName.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
	ResetName.Text = "Reset Name"
	ResetName.TextColor3 = Color3.fromRGB(240, 244, 255)
	ResetName.TextSize = 13
	ResetName.Font = Enum.Font.GothamBold
	ResetName.Parent = NamePage
	addCorner(ResetName, 6)

	local Preview = Instance.new("TextLabel")
	Preview.Size = UDim2.new(1, -166, 0, 32)
	Preview.Position = UDim2.new(0, 158, 0, 92)
	Preview.BackgroundTransparency = 1
	Preview.Text = "Pick a color on the wheel"
	Preview.TextColor3 = Color3.fromRGB(240, 244, 255)
	Preview.TextSize = 13
	Preview.TextTruncate = Enum.TextTruncate.AtEnd
	Preview.Font = Enum.Font.GothamBold
	Preview.Parent = NamePage

	-- Color wheel drawn from small squares, so no image is needed
	local SIZE, CELL = 140, 5
	local RADIUS = SIZE / 2

	local Wheel = Instance.new("Frame")
	Wheel.Size = UDim2.new(0, SIZE, 0, SIZE)
	Wheel.Position = UDim2.new(0, 8, 0, 4)
	Wheel.BackgroundTransparency = 1
	Wheel.Active = true
	Wheel.Parent = NamePage

	local function colorAt(x, y)
		local hue = (math.atan2(y, x) / (2 * math.pi)) % 1
		local saturation = math.min(math.sqrt(x * x + y * y) / RADIUS, 1)
		return Color3.fromHSV(hue, saturation, 1)
	end

	for px = 0, SIZE - CELL, CELL do
		if px % (CELL * 4) == 0 then
			task.wait()
		end
		for py = 0, SIZE - CELL, CELL do
			local x, y = px + CELL / 2 - RADIUS, py + CELL / 2 - RADIUS
			if x * x + y * y <= RADIUS * RADIUS then
				local square = Instance.new("Frame")
				square.Size = UDim2.new(0, CELL, 0, CELL)
				square.Position = UDim2.new(0, px, 0, py)
				square.BackgroundColor3 = colorAt(x, y)
				square.BorderSizePixel = 0
				square.Parent = Wheel
			end
		end
	end

	local function updatePreview()
		Preview.Text = customName or LocalPlayer.Name
		Preview.TextColor3 = customColor or Color3.fromRGB(240, 244, 255)
		Preview.Font = customFont or Enum.Font.GothamBold
	end

	-- Font list: every button is written in its own font
	local FontScroll = Instance.new("ScrollingFrame")
	FontScroll.Size = UDim2.new(1, -166, 1, -130)
	FontScroll.Position = UDim2.new(0, 158, 0, 128)
	FontScroll.BackgroundTransparency = 1
	FontScroll.BorderSizePixel = 0
	FontScroll.ScrollBarThickness = 4
	FontScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	FontScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	FontScroll.Parent = NamePage

	local fontGrid = Instance.new("UIGridLayout")
	fontGrid.CellSize = UDim2.new(1 / 3, -6, 0, 26)
	fontGrid.CellPadding = UDim2.new(0, 4, 0, 4)
	fontGrid.SortOrder = Enum.SortOrder.LayoutOrder
	fontGrid.Parent = FontScroll

	local fontButtons = {}

	local function pickFont(font)
		customFont = font
		for button, buttonFont in pairs(fontButtons) do
			local active = buttonFont == (font or "Default")
			button.BackgroundColor3 = active and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(42, 47, 60)
		end
		-- Default puts the game's own font back
		local label = getNameLabel()
		if not font and label and originals[label] then
			label.FontFace = originals[label].font
		end
		updatePreview()
		applyName()
	end

	local function addFontButton(text, font, order)
		local button = Instance.new("TextButton")
		button.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		button.BorderSizePixel = 0
		button.Text = text
		button.TextColor3 = Color3.fromRGB(240, 244, 255)
		button.TextSize = 13
		button.TextTruncate = Enum.TextTruncate.AtEnd
		button.Font = font or Enum.Font.GothamBold
		button.LayoutOrder = order
		button.Parent = FontScroll
		addCorner(button, 6)
		fontButtons[button] = font or "Default"
		button.MouseButton1Click:Connect(function()
			pickFont(font)
		end)
	end

	addFontButton("Game Font", nil, 0)
	local FONTS = {
		"Bangers", "LuckiestGuy", "FredokaOne", "Creepster", "PermanentMarker", "Arcade", "IndieFlower", "AmaticSC",
		"Cartoon", "SciFi", "Fantasy", "GrenzeGotisch", "Fondamento", "SpecialElite", "PatrickHand", "Kalam", "DenkOne",
		"Michroma", "Sarpanch", "Jura", "Oswald", "Highway", "Bodoni", "Garamond", "Antique", "Merriweather",
		"JosefinSans", "Nunito", "TitilliumWeb", "Ubuntu", "GothamBold", "GothamBlack", "BuilderSansExtraBold",
		"RobotoCondensed", "RobotoMono", "Code", "SourceSansBold", "ArialBold", "Legacy",
	}
	-- Short labels for the ones too long to fit on a button
	local FONT_LABELS = {
		PermanentMarker = "Marker", SpecialElite = "Typewriter", GrenzeGotisch = "Gothic", BuilderSansExtraBold = "Builder",
		RobotoCondensed = "Condensed", RobotoMono = "Mono", SourceSansBold = "Source Sans", TitilliumWeb = "Titillium",
	}
	for order, name in ipairs(FONTS) do
		-- Skips any font this version of Roblox doesn't have
		local ok, font = pcall(function()
			return Enum.Font[name]
		end)
		if ok and font then
			-- "LuckiestGuy" shows as "Luckiest Guy"
			addFontButton(FONT_LABELS[name] or (name:gsub("(%l)(%u)", "%1 %2")), font, order)
		end
	end

	local function pick(position)
		local x = position.X - (Wheel.AbsolutePosition.X + RADIUS)
		local y = position.Y - (Wheel.AbsolutePosition.Y + RADIUS)
		customColor = colorAt(x, y)
		updatePreview()
		applyName()
	end

	local function isPress(input)
		return input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
	end

	local dragging = false
	Wheel.InputBegan:Connect(function(input)
		if isPress(input) then
			local offset = Vector2.new(input.Position.X, input.Position.Y) - (Wheel.AbsolutePosition + Vector2.new(RADIUS, RADIUS))
			if offset.Magnitude <= RADIUS then
				dragging = true
				pick(input.Position)
			end
		end
	end)

	local moved = UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			pick(input.Position)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input)
		if isPress(input) then
			dragging = false
		end
	end)

	NameBox.FocusLost:Connect(function()
		customName = NameBox.Text ~= "" and NameBox.Text or nil
		-- Put the real name back first if the box was emptied
		local label = getNameLabel()
		if label and originals[label] and not customName then
			label.Text = originals[label].text
			label.RichText = originals[label].rich
		end
		updatePreview()
		applyName()
		if customName and Share.on and not Share.cleanName(customName) then
			Preview.Text = "Only you can see that name"
			task.delay(3, updatePreview)
		end
	end)

	ResetName.MouseButton1Click:Connect(function()
		customName, customColor = nil, nil
		pickFont(nil)
		NameBox.Text = ""
		restoreTags(originals)
		updatePreview()
	end)

	-- Re-apply after respawns or if the game changes the tag back
	task.spawn(function()
		while Wheel:IsDescendantOf(game) do
			applyName()
			applyTheirNames()
			task.wait(0.2)
		end
		moved:Disconnect()
		ended:Disconnect()
	end)
end

task.wait() -- let the game draw a frame while loading

-- ========================
-- SETTINGS: THEMES AND BACKGROUND
-- ========================
do
	local HttpService = game:GetService("HttpService")
	local InsertService = game:GetService("InsertService")
	local SAVE_FILE = "Blizzard_settings.json"

	local rgb = Color3.fromRGB
	-- Order: window, top bar, button, small button, card, log, accent
	local BASE = { rgb(24, 26, 32), rgb(34, 38, 48), rgb(42, 47, 60), rgb(58, 63, 78), rgb(32, 36, 46), rgb(18, 20, 25), rgb(88, 101, 242) }
	local THEMES = {
		{ name = "Default", colors = BASE },
		{ name = "Ice", colors = { rgb(14, 30, 45), rgb(22, 48, 70), rgb(30, 68, 96), rgb(44, 90, 122), rgb(22, 50, 72), rgb(10, 24, 36), rgb(0, 150, 210) } },
		{ name = "Purple", colors = { rgb(30, 20, 44), rgb(46, 30, 68), rgb(62, 42, 92), rgb(82, 58, 118), rgb(46, 32, 66), rgb(22, 14, 34), rgb(155, 89, 230) } },
		{ name = "Red", colors = { rgb(36, 18, 20), rgb(56, 26, 30), rgb(78, 36, 42), rgb(104, 52, 58), rgb(56, 28, 32), rgb(26, 12, 14), rgb(215, 60, 70) } },
		{ name = "Black", colors = { rgb(8, 8, 8), rgb(16, 16, 16), rgb(28, 28, 28), rgb(44, 44, 44), rgb(20, 20, 20), rgb(4, 4, 4), rgb(90, 90, 90) } },
	}

	local settings = { theme = "Default", kind = nil, value = nil }

	-- Theme colors: remember each object's original color and swap it
	local logical = setmetatable({}, { __mode = "k" })
	local applied = setmetatable({}, { __mode = "k" })
	local palette = BASE

	local function paint(object)
		local original = logical[object]
		for index, color in ipairs(BASE) do
			if original == color then
				applied[object] = palette[index]
				object.BackgroundColor3 = palette[index]
				return
			end
		end
		applied[object] = original
	end

	local function watch(object)
		if not object:IsA("GuiObject") or logical[object] then
			return
		end
		logical[object] = object.BackgroundColor3
		paint(object)
		object:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			local current = object.BackgroundColor3
			-- Ignore our own changes
			if current ~= applied[object] then
				logical[object] = current
				paint(object)
			end
		end)
	end

	local function setTheme(name)
		for _, theme in ipairs(THEMES) do
			if theme.name == name then
				settings.theme = name
				palette = theme.colors
				for object in pairs(logical) do
					paint(object)
				end
			end
		end
	end

	local Background = Instance.new("ImageLabel")
	Background.Size = UDim2.new(1, 0, 1, 0)
	Background.BackgroundTransparency = 1
	Background.ImageTransparency = 0.35
	Background.ScaleType = Enum.ScaleType.Crop
	Background.ZIndex = 0
	Background.Visible = false
	Background.Parent = MainFrame
	addCorner(Background, 8)

	local function setImage(kind, value)
		local image = nil
		if kind == "decal" then
			image = string.format("rbxthumb://type=Asset&id=%s&w=420&h=420", value)
		elseif kind == "file" and isfile and getcustomasset then
			pcall(function()
				if isfile(value) then
					image = getcustomasset(value)
				end
			end)
		end

		Background.Image = image or ""
		Background.Visible = image ~= nil
		-- Let the picture show through
		TopBar.BackgroundTransparency = image and 0.3 or 0
		Sidebar.BackgroundTransparency = image and 0.3 or 0
		LogScroll.BackgroundTransparency = image and 0.4 or 0
		return image ~= nil
	end

	-- Some executors only allow certain file types, so there's a second one to try.
	-- Settings also stay in memory, so running the script again always remembers them.
	local SAVE_FILES = { SAVE_FILE, "Blizzard_settings.txt" }
	local memory = getgenv and getgenv() or shared

	local function save()
		local text = HttpService:JSONEncode(settings)
		pcall(function()
			memory.BlizzardSettings = text
		end)
		for _, file in ipairs(SAVE_FILES) do
			-- Read it back, because some executors fail without saying so
			local ok, stored = pcall(function()
				writefile(file, text)
				return readfile(file)
			end)
			if ok and stored == text then
				return true
			end
		end
		return false
	end

	local function loadSaved()
		local texts = { memory and memory.BlizzardSettings or false }
		for _, file in ipairs(SAVE_FILES) do
			local ok, text = pcall(function()
				return readfile(file)
			end)
			table.insert(texts, ok and text or false)
		end
		for _, text in ipairs(texts) do
			local ok, data = pcall(function()
				return HttpService:JSONDecode(text)
			end)
			if text and ok and type(data) == "table" then
				return data
			end
		end
		return nil
	end

	-- Layout
	local function makeButton(text, position, size)
		local button = Instance.new("TextButton")
		button.Position = position
		button.Size = size
		button.BackgroundColor3 = BASE[3]
		button.BorderSizePixel = 0
		button.Text = text
		button.TextColor3 = rgb(240, 244, 255)
		button.TextSize = 11
		button.Font = Enum.Font.GothamBold
		button.Parent = SettingsPage
		addCorner(button, 6)
		return button
	end

	local Status = Instance.new("TextLabel")
	Status.Size = UDim2.new(1, -16, 0, 16)
	Status.Position = UDim2.new(0, 8, 0, 92)
	Status.BackgroundTransparency = 1
	Status.Text = ""
	Status.TextColor3 = rgb(150, 158, 178)
	Status.TextSize = 11
	Status.TextTruncate = Enum.TextTruncate.AtEnd
	Status.Font = Enum.Font.Gotham
	Status.Parent = SettingsPage

	local function saved(message)
		Status.Text = message .. (save() and " (saved)" or " (until you leave: your executor can't save files)")
	end

	for index, theme in ipairs(THEMES) do
		local button = makeButton(theme.name, UDim2.new((index - 1) / 6, 8 - (index - 1) * 2, 0, 0), UDim2.new(1 / 6, -8, 0, 26))
		button.MouseButton1Click:Connect(function()
			setTheme(theme.name)
			saved(theme.name .. " theme")
		end)
	end

	-- Remembers if the intro should play the next time you run the script
	local IntroBtn = makeButton("", UDim2.new(5 / 6, -2, 0, 0), UDim2.new(1 / 6, -8, 0, 26))
	local function showIntroSetting()
		IntroBtn.Text = INTRO and "Intro: ON" or "Intro: OFF"
		IntroBtn.BackgroundColor3 = INTRO and rgb(28, 110, 70) or BASE[3]
	end
	showIntroSetting()
	IntroBtn.MouseButton1Click:Connect(function()
		INTRO = not INTRO
		settings.intro = INTRO
		showIntroSetting()
		saved(INTRO and "Intro will play every time" or "Intro is off from now on")
	end)

	local ShareBtn = makeButton("", UDim2.new(5 / 6, -2, 0, 32), UDim2.new(1 / 6, -8, 0, 26))
	local function showShareSetting()
		ShareBtn.Text = Share.on and "Share: ON" or "Share: OFF"
		ShareBtn.BackgroundColor3 = Share.on and rgb(28, 110, 70) or BASE[3]
		Share.showCount()
	end
	showShareSetting()
	Share.choose = function(on)
		Share.on, Share.chosen = on, true
		-- The number goes up when more gets shared, so people are asked again
		settings.share, settings.shareAsked = on, 2
		showShareSetting()
		saved(on and "Sharing with Blizzard users here" or "Sharing is off")
	end
	ShareBtn.MouseButton1Click:Connect(function()
		if Share.available then
			Share.choose(not Share.on)
		else
			Status.Text = "Your executor can't share outfits here"
		end
	end)

	local Input = Instance.new("TextBox")
	Input.Size = UDim2.new(5 / 6, -16, 0, 26)
	Input.Position = UDim2.new(0, 8, 0, 32)
	Input.BackgroundColor3 = BASE[3]
	Input.PlaceholderText = "Search words, decal ID, or file name"
	Input.Text = ""
	Input.ClearTextOnFocus = false
	Input.TextColor3 = rgb(240, 244, 255)
	Input.TextSize = 12
	Input.Font = Enum.Font.Gotham
	Input.Parent = SettingsPage
	addCorner(Input, 6)

	local SearchBtn = makeButton("Search Decals", UDim2.new(0, 8, 0, 64), UDim2.new(1 / 3, -8, 0, 26))
	local UseBtn = makeButton("Use ID / File", UDim2.new(1 / 3, 4, 0, 64), UDim2.new(1 / 3, -8, 0, 26))
	local RemoveBtn = makeButton("Remove Image", UDim2.new(2 / 3, 0, 0, 64), UDim2.new(1 / 3, -8, 0, 26))

	local Results = Instance.new("ScrollingFrame")
	Results.Size = UDim2.new(1, -16, 1, -112)
	Results.Position = UDim2.new(0, 8, 0, 110)
	Results.BackgroundTransparency = 1
	Results.BorderSizePixel = 0
	Results.ScrollBarThickness = 4
	Results.CanvasSize = UDim2.new(0, 0, 0, 0)
	Results.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Results.Parent = SettingsPage

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0, 64, 0, 64)
	grid.CellPadding = UDim2.new(0, 6, 0, 6)
	grid.Parent = Results

	local function choose(kind, value)
		if setImage(kind, value) then
			settings.kind, settings.value = kind, value
			saved("Background set")
		else
			setImage(settings.kind, settings.value)
			Status.Text = "Couldn't load that image"
		end
	end

	UseBtn.MouseButton1Click:Connect(function()
		local text = Input.Text:match("^%s*(.-)%s*$")
		if text:match("^%d+$") then
			choose("decal", text)
		elseif text ~= "" then
			choose("file", text)
		end
	end)

	RemoveBtn.MouseButton1Click:Connect(function()
		settings.kind, settings.value = nil, nil
		setImage(nil, nil)
		saved("Image removed")
	end)

	local function searchDecals(query)
		local ids = {}
		-- Roblox's built-in free decal search
		pcall(function()
			local page = InsertService:GetFreeDecalsAsync(query, 0)[1]
			for _, result in ipairs(page.Results) do
				table.insert(ids, result.AssetId)
			end
		end)
		-- Backup: the Creator Store web search
		if #ids == 0 then
			pcall(function()
				local url = "https://apis.roblox.com/toolbox-service/v1/marketplace/13?limit=30&keyword=" .. HttpService:UrlEncode(query)
				for _, result in ipairs(HttpService:JSONDecode(game:HttpGet(url)).data) do
					table.insert(ids, result.id)
				end
			end)
		end
		return ids
	end

	local searching = false
	SearchBtn.MouseButton1Click:Connect(function()
		if searching or Input.Text == "" then
			return
		end
		searching = true
		Status.Text = "Searching..."
		for _, child in ipairs(Results:GetChildren()) do
			if child:IsA("ImageButton") then
				child:Destroy()
			end
		end

		local ids = searchDecals(Input.Text)
		for _, id in ipairs(ids) do
			local thumb = Instance.new("ImageButton")
			thumb.BackgroundColor3 = BASE[5]
			thumb.BorderSizePixel = 0
			thumb.Image = string.format("rbxthumb://type=Asset&id=%d&w=150&h=150", id)
			thumb.Parent = Results
			addCorner(thumb, 6)
			thumb.MouseButton1Click:Connect(function()
				choose("decal", tostring(id))
			end)
		end

		Status.Text = #ids > 0 and "Tap a picture to use it" or "Search returned nothing. You can still paste a decal ID."
		searching = false
	end)

	-- Theme everything in the menu, including things added later
	watch(MainFrame)
	for index, object in ipairs(MainFrame:GetDescendants()) do
		watch(object)
		if index % 150 == 0 then
			task.wait()
		end
	end
	MainFrame.DescendantAdded:Connect(function(object)
		task.defer(watch, object)
	end)

	-- Load the saved theme
	pcall(function()
		local data = loadSaved()
		if data then
			if data.share == false or data.share and data.shareAsked == 2 then
				Share.on, Share.chosen = data.share == true, true
				settings.share, settings.shareAsked = Share.on, 2
				showShareSetting()
			end
			if data.intro ~= nil then
				INTRO = data.intro == true
				settings.intro = INTRO
				showIntroSetting()
			end
			setTheme(data.theme)
			if data.kind and setImage(data.kind, data.value) then
				settings.kind, settings.value = data.kind, data.value
			end
		end
	end)
end

task.wait() -- let the game draw a frame while loading

-- ========================
-- SHARING: see the outfits and custom names of other Blizzard users in your server
-- Everyone who turned it on posts what they changed to a message room only people
-- in this server can work out, then reads what the others posted. Your Roblox
-- username is never sent.
-- ========================
local function startSharing()
	local HttpService = game:GetService("HttpService")
	if game.JobId == "" or not Share.current then
		return
	end

	-- SHA-256, so room and player codes can't be turned back into who or where
	local function sha256(text)
		local band, bxor, bnot = bit32.band, bit32.bxor, bit32.bnot
		local rotate, shift = bit32.rrotate, bit32.rshift
		local constants, state = {}, {}
		local number = 2
		while #constants < 64 do
			local prime = true
			for divisor = 2, math.floor(math.sqrt(number)) do
				if number % divisor == 0 then
					prime = false
					break
				end
			end
			if prime then
				if #state < 8 then
					table.insert(state, math.floor(number ^ (1 / 2) % 1 * 2 ^ 32))
				end
				table.insert(constants, math.floor(number ^ (1 / 3) % 1 * 2 ^ 32))
			end
			number += 1
		end

		local length = #text * 8
		text ..= "\128" .. string.rep("\0", (55 - #text) % 64) .. "\0\0\0\0"
		for index = 3, 0, -1 do
			text ..= string.char(shift(length, index * 8) % 256)
		end

		for block = 1, #text, 64 do
			local words = {}
			for index = 1, 16 do
				local a, b, c, d = string.byte(text, block + index * 4 - 4, block + index * 4 - 1)
				words[index] = a * 2 ^ 24 + b * 2 ^ 16 + c * 2 ^ 8 + d
			end
			for index = 17, 64 do
				local x, y = words[index - 15], words[index - 2]
				local s0 = bxor(rotate(x, 7), rotate(x, 18), shift(x, 3))
				local s1 = bxor(rotate(y, 17), rotate(y, 19), shift(y, 10))
				words[index] = (words[index - 16] + s0 + words[index - 7] + s1) % 2 ^ 32
			end
			local a, b, c, d, e, f, g, h = table.unpack(state)
			for index = 1, 64 do
				local s1 = bxor(rotate(e, 6), rotate(e, 11), rotate(e, 25))
				local pick = bxor(band(e, f), band(bnot(e), g))
				local first = (h + s1 + pick + constants[index] + words[index]) % 2 ^ 32
				local s0 = bxor(rotate(a, 2), rotate(a, 13), rotate(a, 22))
				local most = bxor(band(a, b), band(a, c), band(b, c))
				h, g, f, e, d, c, b, a = g, f, e, (d + first) % 2 ^ 32, c, b, a, (first + s0 + most) % 2 ^ 32
			end
			for index, value in ipairs({ a, b, c, d, e, f, g, h }) do
				state[index] = (state[index] + value) % 2 ^ 32
			end
		end
		return string.format(string.rep("%08x", 8), table.unpack(state))
	end

	local room = SHARE_SERVER .. "/blizzard-" .. sha256("room|" .. game.JobId):sub(1, 40)
	local codes = {}
	local function codeFor(player)
		codes[player.UserId] = codes[player.UserId] or sha256(game.JobId .. "|" .. player.UserId):sub(1, 16)
		return codes[player.UserId]
	end

	local web = request or http_request or (syn and syn.request) or (http and http.request)

	local function post(text)
		if web then
			local answer = web({ Url = room, Method = "POST", Body = text, Headers = { ["Content-Type"] = "text/plain", Firebase = "no" } })
			assert(answer.StatusCode == 200, "post failed")
		else
			game:HttpGet(room .. "/publish?firebase=no&message=" .. HttpService:UrlEncode(text))
		end
	end

	local function read(since)
		local url = room .. "/json?poll=1&since=" .. since
		if web then
			local answer = web({ Url = url, Method = "GET" })
			assert(answer.StatusCode == 200, "read failed")
			return answer.Body
		end
		return game:HttpGet(url)
	end

	Share.available = true

	-- ---- Asking first ----

	if Share.chosen == nil then
		local Card = Instance.new("Frame")
		Card.Size = UDim2.new(1, -40, 0, 178)
		Card.Position = UDim2.new(0, 20, 0, 46)
		Card.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
		Card.BorderSizePixel = 0
		Card.Active = true
		Card.ZIndex = 5
		Card.Parent = ContentFrame
		addCorner(Card, 8)
		local outline = Instance.new("UIStroke")
		outline.Color = Color3.fromRGB(88, 101, 242)
		outline.Thickness = 2
		outline.Parent = Card

		local function addText(text, y, height, size, font)
			local label = Instance.new("TextLabel")
			label.Position = UDim2.new(0, 14, 0, y)
			label.Size = UDim2.new(1, -28, 0, height)
			label.BackgroundTransparency = 1
			label.Text = text
			label.TextWrapped = true
			label.TextColor3 = Color3.fromRGB(240, 244, 255)
			label.TextSize = size
			label.Font = font
			label.Parent = Card
		end
		addText("See each other's outfits and names?", 10, 20, 15, Enum.Font.GothamBold)
		addText("You and other Blizzard users in your server can see each other's skins, custom outfits and custom names. "
			.. "They're sent through ntfy.sh, a free message site. Your Roblox username isn't sent, but the site can see your IP, like any website. "
			.. "You can change this in Settings.", 34, 92, 12, Enum.Font.Gotham)

		local function addChoice(text, x, on)
			local button = Instance.new("TextButton")
			button.Position = UDim2.new(x, x == 0 and 14 or 4, 1, -42)
			button.Size = UDim2.new(0.5, -18, 0, 30)
			button.BackgroundColor3 = on and Color3.fromRGB(28, 110, 70) or Color3.fromRGB(58, 63, 78)
			button.BorderSizePixel = 0
			button.Text = text
			button.TextColor3 = Color3.fromRGB(240, 244, 255)
			button.TextSize = 13
			button.Font = Enum.Font.GothamBold
			button.Parent = Card
			addCorner(button, 6)
			button.MouseButton1Click:Connect(function()
				Card:Destroy()
				Share.choose(on)
			end)
		end
		addChoice("Turn On", 0, true)
		addChoice("No Thanks", 0.5, false)
	end

	-- ---- Sending and reading ----

	-- An outfit is six things (see Share.current) and the custom name is the seventh
	local NO_OUTFIT = HttpService:JSONEncode({ {}, {}, {}, "", 0, {} })
	local NOTHING = HttpService:JSONEncode({ {}, {}, {}, "", 0, {}, {} })
	local latest, latestCount = {}, 0
	local worn, busy = {}, {}
	local lastSent, waiting, since = nil, nil, "all"
	local lastRead, nextRead, nextPost, trouble = -1000, 0, 0, 0

	-- After an error, wait longer each time instead of hammering the site
	local function failed()
		trouble = math.min(trouble + 1, 5)
		local pause = 15 * 2 ^ trouble
		nextRead, nextPost = tick() + pause, tick() + pause
	end

	local function sendMine()
		local current = Share.current()
		current[7] = Share.currentName and Share.currentName() or {}
		local mine = HttpService:JSONEncode(current)
		-- Wait until you stop changing things before sending
		if mine == lastSent or mine ~= waiting then
			waiting = mine
			return
		end
		if tick() < nextPost then
			return
		end
		local message = '["' .. codeFor(LocalPlayer) .. '",' .. mine .. "]"
		if #message > 4000 then
			lastSent = mine
			return
		end
		if pcall(post, message) then
			lastSent, trouble, nextPost = mine, 0, tick() + 5
		else
			failed()
		end
	end

	local function readOthers()
		local ok, body = pcall(read, since)
		if not ok or type(body) ~= "string" then
			failed()
			return
		end
		trouble = 0
		for line in body:gmatch("[^\r\n]+") do
			pcall(function()
				local event = HttpService:JSONDecode(line)
				if event.event ~= "message" then
					return
				end
				since = event.id
				local data = HttpService:JSONDecode(event.message)
				local code, outfit = data[1], data[2]
				if type(code) == "string" and #code == 16 and type(outfit) == "table" then
					if not latest[code] then
						latestCount += 1
					end
					if latest[code] or latestCount <= 200 then
						-- Names are kept apart, so a new name doesn't reload the outfit
						local name = table.remove(outfit, 7)
						latest[code] = { text = HttpService:JSONEncode(outfit), outfit = outfit, name = name }
					end
				end
			end)
		end
	end

	local known = {}
	local function undo(player)
		worn[player] = nil
		Share.undress(player)
		if Share.setName then
			Share.setName(player, nil)
		end
	end

	-- Dresses everyone whose outfit or character changed since last time
	local function dressOthers()
		local count, here = 0, {}
		for _, player in ipairs(Players:GetPlayers()) do
			local found = player ~= LocalPlayer and latest[codeFor(player)]
			if found then
				count += 1
				here[player] = true
				if Share.setName then
					pcall(Share.setName, player, found.name)
				end
				local last = worn[player]
				local changed = not last or last.text ~= found.text or last.character ~= player.Character
				if changed and not busy[player] then
					busy[player] = true
					task.spawn(function()
						local character = player.Character
						local ok, done = pcall(function()
							if found.text == NO_OUTFIT then
								Share.undress(player)
								return true
							end
							return Share.dress(player, found.outfit)
						end)
						if not ok or done then
							worn[player] = { text = found.text, character = character }
						end
						busy[player] = nil
						if not Share.on or not ScreenGui.Parent then
							worn[player] = nil
							Share.undress(player)
						end
					end)
				end
			end
		end
		for player in pairs(known) do
			if not here[player] then
				undo(player)
			end
		end
		known = here
		if count ~= Share.count then
			Share.count = count
			Share.showCount()
		end
	end

	task.spawn(function()
		local wasOn = false
		while ScreenGui.Parent do
			if Share.on then
				wasOn = true
				sendMine()
				-- Check often only when someone else here is sharing
				local gap = Share.count > 0 and 10 or 25
				if tick() >= nextRead and tick() >= lastRead + gap and #Players:GetPlayers() > 1 then
					lastRead = tick()
					readOthers()
				end
				if Share.on then
					dressOthers()
				end
			elseif wasOn then
				-- Turned off: take your outfit down and undress everyone
				wasOn = false
				for player in pairs(known) do
					undo(player)
				end
				known = {}
				if lastSent and lastSent ~= NOTHING then
					pcall(post, '["' .. codeFor(LocalPlayer) .. '",' .. NOTHING .. "]")
				end
				lastSent, waiting, latest, latestCount, since, lastRead = nil, nil, {}, 0, "all", -1000
				Share.count = 0
				Share.showCount()
			end
			task.wait(2)
		end
	end)
end

do
	-- If sharing can't start, the rest of the menu still works
	local ok, problem = pcall(startSharing)
	if not ok then
		addLog("Outfit sharing failed to start: " .. tostring(problem), Color3.fromRGB(255, 120, 120))
	end
end

-- ========================
-- AUTOPLAY (recorded obby runs)
-- ========================
do
	local RunService = game:GetService("RunService")
	local HttpService = game:GetService("HttpService")

	-- { time, x, y, z, yaw, vx, vy, vz, moveX, moveZ, state }
	-- Only decoded when clicked, so they don't slow down loading
	local RECORDINGS = {
		{ name = "Bootcamp", frames = [==[[[0,141.699,15.869,-72.509,-2.429,0,0,0,0,0,"Running"],[0.035,141.742,15.869,-72.46,-2.429,5.128,0,5.941,0.653,0.757,"Running"],[0.072,142.167,15.869,-71.967,-2.429,10.454,0,12.111,0.653,0.757,"Running"],[0.106,142.516,15.869,-71.563,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.145,142.864,15.869,-71.159,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.179,143.3,15.869,-70.655,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.216,143.648,15.869,-70.251,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.251,143.997,15.869,-69.847,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.286,144.345,15.869,-69.444,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.321,144.694,15.869,-69.04,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.355,145.042,15.869,-68.636,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.389,145.434,15.869,-68.182,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.423,145.783,15.869,-67.778,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.458,146.175,15.869,-67.324,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.493,146.524,15.869,-66.92,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.528,146.916,15.869,-66.466,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.564,147.264,15.869,-66.062,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.598,147.613,15.869,-65.659,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.639,148.048,15.869,-65.154,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.672,148.397,15.869,-64.75,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.707,148.745,15.869,-64.346,-2.429,10.455,0,12.112,0.653,0.757,"Running"],[0.743,149.181,15.869,-63.842,-2.436,10.455,0,12.112,0.653,0.757,"Running"],[0.777,149.484,15.869,-63.487,-2.436,10.37,0,12.185,0.648,0.762,"Running"],[0.814,149.87,15.869,-63.028,-2.45,10.211,0,12.318,0.637,0.771,"Running"],[0.847,150.209,15.869,-62.616,-2.457,10.114,0,12.398,0.632,0.775,"Running"],[0.881,150.543,15.869,-62.2,-2.478,9.943,0,12.535,0.621,0.784,"Running"],[0.917,150.913,15.869,-61.727,-2.485,9.851,0,12.608,0.616,0.788,"Running"],[0.952,151.238,15.869,-61.305,-2.492,9.686,0,12.735,0.605,0.797,"Running"],[0.988,151.599,15.869,-60.826,-2.499,9.586,0,12.81,0.599,0.801,"Running"],[1.028,151.956,15.869,-60.343,-2.513,9.41,0,12.941,0.588,0.809,"Running"],[1.062,152.306,15.869,-59.856,-2.527,9.236,0,13.065,0.576,0.817,"Running"],[1.096,152.612,16.939,-59.419,-2.534,9.144,49.73,13.129,0.571,0.821,"Freefall"],[1.133,152.916,18.474,-58.981,-2.541,9.044,43.19,13.198,0.565,0.825,"Freefall"],[1.169,153.253,19.94,-58.485,-2.548,8.948,35.832,13.264,0.559,0.829,"Freefall"],[1.204,153.549,21.012,-58.041,-2.562,8.855,29.292,13.327,0.553,0.833,"Freefall"],[1.244,153.915,22.045,-57.483,-2.562,8.761,21.117,13.388,0.548,0.837,"Freefall"],[1.278,154.243,22.684,-56.981,-2.562,8.761,13.76,13.388,0.548,0.837,"Freefall"],[1.314,154.535,23.02,-56.535,-2.562,8.761,7.22,13.388,0.548,0.837,"Freefall"],[1.354,154.864,23.138,-56.033,-2.562,8.761,-0.138,13.388,0.548,0.837,"Freefall"],[1.389,155.192,22.979,-55.531,-2.569,8.761,-7.495,13.388,0.548,0.837,"Freefall"],[1.423,155.481,22.607,-55.083,-2.569,8.667,-14.035,13.449,0.542,0.841,"Freefall"],[1.458,155.769,22.016,-54.634,-2.576,8.578,-20.575,13.506,0.536,0.844,"Freefall"],[1.491,156.087,21.091,-54.125,-2.597,8.307,-27.933,13.674,0.518,0.855,"Freefall"],[1.529,156.36,20.121,-53.667,-2.611,8.133,-14.479,13.779,0.506,0.863,"Landed"],[1.57,156.692,20.343,-53.089,-2.639,7.843,5.151,13.946,0.488,0.873,"Landed"],[1.604,156.978,20.445,-52.561,-2.653,7.514,1.407,14.126,0.469,0.883,"Running"],[1.64,157.223,20.471,-52.087,-2.674,7.22,0.419,14.278,0.451,0.893,"Running"],[1.681,157.518,20.479,-51.49,-2.695,6.93,0.092,14.421,0.432,0.902,"Running"],[1.715,157.773,20.481,-50.947,-2.716,6.713,0.023,14.523,0.419,0.908,"Running"],[1.751,157.988,20.481,-50.459,-2.744,6.318,0.007,14.7,0.394,0.919,"Running"],[1.785,158.191,21.955,-49.965,-2.771,5.897,48.095,14.873,0.368,0.93,"Freefall"],[1.818,158.38,23.436,-49.467,-2.799,5.484,41.555,15.031,0.342,0.94,"Freefall"],[1.854,158.554,24.699,-48.962,-2.834,4.992,35.015,15.201,0.309,0.951,"Freefall"],[1.89,158.733,25.858,-48.39,-2.855,4.64,27.657,15.312,0.289,0.957,"Freefall"],[1.924,158.881,26.658,-47.877,-2.862,4.41,21.117,15.38,0.276,0.961,"Freefall"],[1.96,159.039,27.296,-47.299,-2.89,3.997,13.76,15.493,0.249,0.969,"Freefall"],[1.995,159.165,27.632,-46.781,-2.925,3.592,7.22,15.591,0.222,0.975,"Freefall"],[2.028,159.276,27.75,-46.259,-2.946,3.15,0.68,15.687,0.194,0.981,"Freefall"],[2.064,159.377,27.65,-45.735,-2.967,2.896,-5.86,15.736,0.181,0.984,"Freefall"],[2.103,159.486,27.219,-45.077,-2.995,2.385,-14.035,15.821,0.146,0.989,"Freefall"],[2.139,159.567,26.539,-44.483,-3.023,2.012,-21.393,15.873,0.125,0.992,"Freefall"],[2.174,159.629,25.704,-43.953,-3.044,1.72,-27.933,15.907,0.105,0.995,"Freefall"],[2.214,159.689,24.352,-43.289,-3.071,1.234,-36.108,15.952,0.077,0.997,"Freefall"],[2.249,159.728,22.845,-42.691,-3.086,0.911,-43.465,15.974,0.056,0.998,"Freefall"],[2.284,159.757,21.274,-42.158,-3.093,0.784,-50.005,15.981,0.049,0.999,"Freefall"],[2.32,159.78,19.484,-41.625,-3.113,0.531,-56.545,15.991,0.028,1,"Freefall"],[2.356,159.797,17.21,-41.026,-3.114,0.447,-63.903,15.994,0.028,1,"Freefall"],[2.391,159.812,15.58,-40.492,-3.114,0.447,-6.05,15.994,0.028,1,"Landed"],[2.432,159.831,15.77,-39.826,-3.121,0.447,3.739,15.994,0.028,1,"Running"],[2.466,159.841,15.839,-39.293,-3.142,0.16,1.174,15.999,0.007,1,"Running"],[2.501,159.833,15.861,-38.693,3.1,-0.522,0.3,15.991,-0.035,0.999,"Running"],[2.535,159.805,15.867,-38.16,3.072,-1.094,0.089,15.962,-0.07,0.998,"Running"],[2.57,159.763,17.141,-37.629,3.03,-1.607,48.912,15.919,-0.105,0.995,"Freefall"],[2.605,159.691,18.822,-37.033,3.009,-2.098,41.555,15.862,-0.132,0.991,"Freefall"],[2.646,159.597,20.366,-36.373,2.988,-2.335,33.38,15.829,-0.146,0.989,"Freefall"],[2.68,159.523,21.244,-35.912,2.967,-2.729,27.657,15.765,-0.174,0.985,"Freefall"],[2.716,159.407,22.21,-35.256,2.96,-2.873,19.482,15.74,-0.181,0.984,"Freefall"],[2.75,159.308,22.736,-34.732,2.946,-2.998,12.942,15.717,-0.187,0.982,"Freefall"],[2.786,159.202,23.045,-34.209,2.939,-3.216,6.402,15.673,-0.201,0.98,"Freefall"],[2.821,159.09,23.136,-33.688,2.918,-3.537,-0.138,15.604,-0.222,0.975,"Freefall"],[2.856,158.951,22.977,-33.104,2.891,-3.855,-7.495,15.529,-0.242,0.97,"Freefall"],[2.889,158.814,22.605,-32.589,2.863,-4.298,-14.035,15.412,-0.269,0.963,"Freefall"],[2.924,158.663,22.741,-32.083,2.82,-4.7,20.435,14.976,-0.302,0.953,"Landed"],[2.961,158.47,23.151,-31.527,2.779,-5.452,4.082,14.722,-0.349,0.937,"Running"],[2.995,158.274,23.196,-31.042,2.723,-6.205,-0.193,14.427,-0.4,0.916,"Running"],[3.036,158.003,23.086,-30.446,2.695,-6.67,-3.033,14.224,-0.426,0.905,"Running"],[3.075,157.72,24.093,-29.854,2.681,-6.982,49.73,14.351,-0.438,0.899,"Freefall"],[3.111,157.482,25.628,-29.377,2.674,-7.209,43.19,14.284,-0.451,0.893,"Freefall"],[3.145,157.241,26.945,-28.901,2.674,-7.214,36.65,14.281,-0.451,0.893,"Freefall"],[3.18,156.969,28.166,-28.366,2.66,-7.397,29.292,14.187,-0.463,0.886,"Freefall"],[3.216,156.717,29.02,-27.896,2.639,-7.609,22.752,14.075,-0.476,0.88,"Freefall"],[3.251,156.425,29.72,-27.372,2.625,-7.898,15.395,13.915,-0.494,0.869,"Freefall"],[3.285,156.127,30.144,-26.851,2.618,-7.998,8.037,13.857,-0.5,0.866,"Freefall"],[3.32,155.894,30.283,-26.447,2.618,-8,2.315,13.856,-0.5,0.866,"Freefall"],[3.355,155.627,30.238,-25.985,2.618,-8,-4.225,13.856,-0.5,0.866,"Freefall"],[3.389,155.327,29.926,-25.465,2.618,-8,-11.583,13.856,-0.5,0.866,"Freefall"],[3.424,155.06,29.417,-25.003,2.618,-8,-18.123,13.856,-0.5,0.866,"Freefall"],[3.458,154.793,28.691,-24.542,2.618,-8,-24.663,13.856,-0.5,0.866,"Freefall"],[3.492,154.527,27.828,-24.08,2.618,-8,-11.394,13.856,-0.5,0.866,"Landed"],[3.528,154.193,27.8,-23.502,2.618,-8,-0.001,13.856,-0.5,0.866,"Landed"],[3.564,153.927,27.583,-23.04,2.618,-8,-10.152,13.856,-0.5,0.866,"Running"],[3.598,153.66,27.122,-22.579,2.625,-8,-16.692,13.856,-0.5,0.866,"Running"],[3.632,153.396,26.948,-22.115,2.625,-7.903,1.662,13.912,-0.494,0.869,"Running"],[3.666,153.133,26.991,-21.651,2.625,-7.903,0.834,13.912,-0.494,0.869,"Running"],[3.701,152.836,26.998,-21.13,2.625,-7.903,0.001,13.912,-0.494,0.869,"Running"],[3.736,152.573,27.437,-20.666,2.625,-7.903,52.182,13.912,-0.494,0.869,"Jumping"],[3.771,152.31,29.053,-20.202,2.625,-7.903,45.642,13.912,-0.494,0.869,"Freefall"],[3.806,152.013,30.612,-19.68,2.625,-7.903,38.285,13.912,-0.494,0.869,"Freefall"],[3.847,151.684,32.019,-19.101,2.625,-7.903,30.11,13.912,-0.494,0.869,"Freefall"],[3.882,151.421,32.901,-18.637,2.625,-7.903,23.57,13.912,-0.494,0.869,"Freefall"],[3.917,151.124,33.631,-18.115,2.625,-7.903,16.212,13.912,-0.494,0.869,"Freefall"],[3.954,150.861,34.049,-17.652,2.625,-7.903,9.672,13.912,-0.494,0.869,"Freefall"],[3.993,150.531,34.265,-17.072,2.625,-7.903,1.497,13.912,-0.494,0.869,"Freefall"],[4.026,150.268,34.192,-16.608,2.625,-7.903,-5.043,13.912,-0.494,0.869,"Freefall"],[4.062,150.005,33.901,-16.144,2.625,-7.903,-11.583,13.912,-0.494,0.869,"Freefall"],[4.097,149.711,33.314,-15.621,2.639,-7.723,-18.94,14.013,-0.482,0.876,"Freefall"],[4.131,149.463,32.56,-15.149,2.707,-7.14,-25.48,14.318,-0.445,0.896,"Freefall"],[4.167,149.261,31.588,-14.656,2.868,-5.164,-32.02,15.14,-0.309,0.951,"Freefall"],[4.208,149.139,30.066,-14.004,-3.1,-0.77,-40.195,15.938,-0.028,1,"Landed"],[4.244,149.211,29.616,-13.41,-2.862,3.706,-0.044,15.556,0.242,0.97,"Landed"],[4.278,149.369,30.464,-12.902,-2.723,5.414,50.547,15.036,0.388,0.922,"Freefall"],[4.312,149.625,32.207,-12.359,-2.654,7.294,43.19,14.241,0.457,0.889,"Freefall"],[4.348,149.887,33.524,-11.895,-2.591,8.256,36.65,13.705,0.518,0.855,"Freefall"],[4.389,150.256,34.863,-11.34,-2.507,9.284,28.475,13.031,0.582,0.813,"Freefall"],[4.424,150.577,35.69,-10.914,-2.472,9.84,21.935,12.616,0.616,0.788,"Freefall"],[4.458,150.952,36.359,-10.446,-2.464,10.026,14.577,12.469,0.627,0.779,"Freefall"],[4.495,151.286,36.723,-10.03,-2.464,10.026,8.037,12.469,0.627,0.779,"Freefall"],[4.528,151.62,36.868,-9.615,-2.464,10.026,1.497,12.469,0.627,0.779,"Freefall"],[4.564,151.995,36.771,-9.146,-2.478,9.94,-5.86,12.538,0.621,0.784,"Freefall"],[4.605,152.359,36.398,-8.669,-2.513,9.535,-13.218,12.848,0.593,0.805,"Freefall"],[4.64,152.706,35.749,-8.18,-2.555,8.976,-20.575,13.245,0.559,0.829,"Freefall"],[4.673,152.994,34.94,-7.731,-2.604,8.366,-27.115,13.638,0.518,0.855,"Freefall"],[4.707,153.297,33.77,-7.213,-2.632,7.906,-34.473,13.91,0.494,0.869,"Freefall"],[4.744,153.528,33.227,-6.794,-2.646,6.206,-0.274,11.467,0.476,0.88,"Landed"],[4.785,153.779,33.126,-6.323,-2.653,5.954,-7.699,11.198,0.469,0.883,"Running"],[4.819,154.001,34.797,-5.905,-2.653,7.45,47.277,14.011,0.469,0.883,"Freefall"],[4.853,154.252,36.251,-5.435,-2.653,7.512,40.737,14.127,0.469,0.883,"Freefall"],[4.888,154.534,37.625,-4.905,-2.639,7.596,33.38,14.082,0.476,0.88,"Freefall"],[4.923,154.799,38.615,-4.443,-2.584,8.336,26.84,13.656,0.524,0.852,"Freefall"],[4.958,155.134,39.468,-3.945,-2.5,9.374,19.482,12.966,0.588,0.809,"Freefall"],[4.993,155.459,39.995,-3.522,-2.465,9.928,12.942,12.547,0.621,0.784,"Freefall"],[5.028,155.793,40.304,-3.106,-2.464,10.026,6.402,12.469,0.627,0.779,"Freefall"],[5.063,156.169,40.391,-2.639,-2.464,10.026,-0.955,12.469,0.627,0.779,"Freefall"],[5.103,156.585,40.388,-2.118,-2.492,9.865,0,12.597,0.616,0.788,"Landed"],[5.139,156.89,40.246,-1.681,-2.604,8.622,-7.357,13.477,0.536,0.844,"Running"],[5.174,157.136,40.228,-1.208,-2.806,6.322,-0.003,14.694,0.381,0.925,"Running"],[5.208,157.282,40.228,-0.629,-3.093,1.947,0,15.875,0.111,0.994,"Running"],[5.244,157.31,41.899,-0.101,2.852,-1.027,47.277,15.759,-0.242,0.97,"Freefall"],[5.279,157.187,43.353,0.409,2.716,-5.703,40.737,14.855,-0.4,0.916,"Freefall"],[5.314,156.964,44.588,0.894,2.681,-6.968,34.197,14.403,-0.438,0.899,"Freefall"],[5.354,156.658,45.825,1.485,2.639,-7.603,26.022,14.078,-0.476,0.88,"Freefall"],[5.39,156.366,46.648,2.01,2.632,-7.806,18.665,13.967,-0.488,0.873,"Freefall"],[5.43,156.041,47.238,2.592,2.632,-7.806,10.49,13.967,-0.488,0.873,"Freefall"],[5.465,155.781,47.465,3.057,2.632,-7.806,3.95,13.967,-0.488,0.873,"Freefall"],[5.498,155.521,47.474,3.523,2.632,-7.806,-2.59,13.967,-0.488,0.873,"Freefall"],[5.534,155.228,47.224,4.046,2.618,-7.889,-9.948,13.92,-0.494,0.869,"Freefall"],[5.569,154.952,46.77,4.503,2.556,-8.629,-16.488,13.473,-0.542,0.841,"Freefall"],[5.604,154.65,46.098,4.943,2.507,-9.33,-23.028,12.998,-0.588,0.809,"Freefall"],[5.64,154.288,45.081,5.421,2.465,-9.912,-30.385,12.56,-0.621,0.784,"Freefall"],[5.674,153.946,43.945,5.83,2.395,-10.549,-36.925,12.029,-0.664,0.748,"Freefall"],[5.71,153.529,42.407,6.261,2.325,-11.483,-44.283,11.142,-0.719,0.695,"Landed"],[5.744,153.129,42.324,6.614,2.227,-12.333,2.426,10.192,-0.775,0.632,"Running"],[5.78,152.692,42.378,6.919,2.053,-13.726,1.006,8.213,-0.866,0.5,"Running"],[5.814,152.149,42.398,7.173,1.927,-14.854,0.262,5.944,-0.93,0.368,"Running"],[5.847,151.643,42.403,7.34,1.836,-15.367,0.077,4.455,-0.961,0.276,"Running"],[5.883,151.127,43.694,7.473,1.76,-15.638,49.73,3.376,-0.98,0.201,"Freefall"],[5.917,150.536,45.406,7.573,1.69,-15.854,42.372,2.154,-0.991,0.132,"Freefall"],[5.952,150.005,46.695,7.627,1.635,-15.95,35.832,1.263,-0.997,0.077,"Freefall"],[5.987,149.472,47.767,7.65,1.571,-15.997,29.292,0.279,-1,0.014,"Freefall"],[6.021,148.872,48.712,7.643,1.543,-15.994,21.935,-0.428,-1,-0.028,"Freefall"],[6.055,148.339,49.321,7.625,1.529,-15.987,15.395,-0.654,-0.999,-0.042,"Freefall"],[6.092,147.807,49.711,7.602,1.529,-15.986,8.855,-0.67,-0.999,-0.042,"Freefall"],[6.131,147.141,49.893,7.574,1.529,-15.986,0.68,-0.67,-0.999,-0.042,"Freefall"],[6.166,146.608,49.793,7.552,1.529,-15.986,-5.86,-0.67,-0.999,-0.042,"Freefall"],[6.2,146.075,49.475,7.53,1.529,-15.986,-12.4,-0.67,-0.999,-0.042,"Freefall"],[6.236,145.475,48.857,7.505,1.529,-15.986,-19.758,-0.67,-0.999,-0.042,"Freefall"],[6.271,144.943,48.076,7.482,1.529,-15.986,-26.298,-0.67,-0.999,-0.042,"Freefall"],[6.307,144.343,46.936,7.457,1.529,-15.986,-33.655,-0.67,-0.999,-0.042,"Freefall"],[6.346,143.677,45.347,7.429,1.529,-15.986,-41.83,-0.67,-0.999,-0.042,"Freefall"],[6.382,143.144,43.83,7.407,1.529,-15.986,-48.37,-0.67,-0.999,-0.042,"Freefall"],[6.417,142.545,41.862,7.382,1.529,-15.986,-55.728,-0.67,-0.999,-0.042,"Freefall"],[6.453,142.012,39.882,7.359,1.529,-15.986,-62.268,-0.67,-0.999,-0.042,"Freefall"],[6.493,141.346,37.1,7.332,1.529,-15.986,-70.443,-0.67,-0.999,-0.042,"Freefall"],[6.527,140.831,34.63,7.356,1.578,-14.763,-76.982,2.687,-0.736,0.677,"Freefall"],[6.561,140.383,31.941,7.565,1.534,-11.901,-83.522,10.55,-0.736,0.677,"Landed"],[6.595,139.991,31.72,7.926,1.529,-11.778,-1.338,10.831,-0.736,0.677,"Landed"],[6.632,139.549,33.149,8.33,1.576,-11.778,48.095,10.83,-0.736,0.677,"Freefall"],[6.666,139.107,34.8,8.732,1.581,-11.778,40.737,10.83,-0.736,0.677,"Freefall"],[6.703,138.715,36.035,9.09,1.555,-11.781,34.197,10.83,-0.736,0.677,"Freefall"],[6.742,138.224,37.273,9.536,1.581,-11.778,26.022,10.83,-0.736,0.677,"Freefall"],[6.776,137.831,38.017,9.894,1.581,-11.778,19.482,10.83,-0.736,0.677,"Freefall"],[6.812,137.39,38.595,10.295,1.581,-11.779,12.125,10.83,-0.736,0.677,"Freefall"],[6.848,136.997,38.876,10.653,1.581,-11.778,5.585,10.83,-0.736,0.677,"Freefall"],[6.882,136.605,38.94,11.01,1.555,-11.78,-0.955,10.83,-0.736,0.677,"Freefall"],[6.917,136.16,38.751,11.409,1.567,-11.924,-8.313,10.669,-0.745,0.667,"Freefall"],[6.952,135.761,38.351,11.759,1.56,-12.003,-14.853,10.581,-0.75,0.661,"Freefall"],[6.987,135.361,37.733,12.108,1.534,-12.004,-21.393,10.581,-0.75,0.661,"Freefall"],[7.027,134.861,36.655,12.544,1.56,-12.003,-29.568,10.581,-0.75,0.661,"Freefall"],[7.063,134.461,35.546,12.893,1.534,-12.004,-36.108,10.581,-0.75,0.661,"Freefall"],[7.102,133.961,33.855,13.329,1.56,-12.003,-44.283,10.581,-0.75,0.661,"Freefall"],[7.138,133.511,32.041,13.722,1.56,-12.003,-51.64,10.581,-0.75,0.661,"Freefall"],[7.174,133.061,29.951,14.114,1.56,-12.003,-58.998,10.581,-0.75,0.661,"Freefall"],[7.21,132.661,27.862,14.463,1.56,-12.003,-65.538,10.581,-0.75,0.661,"Freefall"],[7.25,132.211,25.251,14.856,1.534,-12.004,-72.895,10.581,-0.75,0.661,"Freefall"],[7.284,131.762,22.364,15.248,1.56,-12.003,-80.252,10.581,-0.75,0.661,"Freefall"],[7.32,131.312,19.201,15.641,1.56,-12.003,-87.61,10.581,-0.75,0.661,"Freefall"],[7.354,130.912,16.158,15.991,1.532,-12.006,-94.15,10.647,-0.75,0.661,"Landed"],[7.389,130.512,15.533,16.344,1.508,-12.002,9.306,10.582,-0.75,0.661,"Landed"],[7.424,130.112,15.759,16.697,1.508,-12.002,4.242,10.581,-0.75,0.661,"Running"],[7.459,129.661,15.841,17.094,1.508,-12.002,1.113,10.581,-0.75,0.661,"Running"],[7.493,129.261,15.861,17.446,1.508,-12.002,0.331,10.581,-0.75,0.661,"Running"],[7.529,128.861,15.866,17.799,1.508,-12.002,0.098,10.581,-0.75,0.661,"Running"],[7.569,128.361,15.868,18.24,1.508,-12.002,0.021,10.581,-0.75,0.661,"Running"],[7.605,127.961,15.869,18.593,1.508,-12.002,0.006,10.581,-0.75,0.661,"Running"],[7.638,127.495,15.869,18.943,1.508,-14.544,0.002,3.156,-0.998,-0.063,"Running"],[7.673,126.967,15.869,18.92,1.508,-15.968,0,-1.003,-0.998,-0.063,"Running"],[7.708,126.434,15.869,18.886,1.508,-15.968,0,-1.005,-0.998,-0.063,"Running"],[7.743,125.835,15.869,18.852,1.522,-15.98,0,-0.798,-0.999,-0.049,"Running"],[7.779,125.303,16.521,18.826,1.529,-15.984,51.365,-0.712,-0.999,-0.042,"Freefall"],[7.814,124.703,18.294,18.8,1.529,-15.986,44.007,-0.67,-0.999,-0.042,"Freefall"],[7.854,124.104,19.791,18.775,1.529,-15.986,36.65,-0.67,-0.999,-0.042,"Freefall"],[7.889,123.504,21.012,18.751,1.536,-15.99,29.292,-0.574,-0.999,-0.035,"Freefall"],[7.922,122.971,21.866,18.732,1.543,-15.99,22.752,-0.558,-0.999,-0.035,"Freefall"],[7.958,122.438,22.502,18.717,1.543,-15.994,16.212,-0.447,-1,-0.028,"Freefall"],[7.992,121.838,22.957,18.7,1.543,-15.994,8.855,-0.447,-1,-0.028,"Freefall"],[8.028,121.239,23.135,18.684,1.543,-15.994,1.497,-0.447,-1,-0.028,"Freefall"],[8.063,120.772,23.084,18.671,1.543,-15.994,-4.225,-0.447,-1,-0.028,"Freefall"],[8.097,120.172,22.772,18.654,1.543,-15.994,-11.583,-0.447,-1,-0.028,"Freefall"],[8.133,119.639,22.263,18.639,1.543,-15.994,-18.123,-0.447,-1,-0.028,"Freefall"],[8.175,118.973,21.321,18.62,1.543,-15.994,-26.298,-0.447,-1,-0.028,"Freefall"],[8.209,118.44,20.322,18.605,1.543,-15.994,-32.838,-0.447,-1,-0.028,"Freefall"],[8.242,117.84,18.937,18.589,1.543,-15.994,-40.195,-0.447,-1,-0.028,"Freefall"],[8.278,117.307,17.474,18.574,1.543,-15.994,-46.735,-0.447,-1,-0.028,"Freefall"],[8.312,116.774,15.794,18.557,1.536,-15.99,-53.275,-0.557,-0.999,-0.035,"Landed"],[8.347,116.174,15.717,18.536,1.529,-15.99,5.095,-0.558,-0.999,-0.035,"Running"],[8.381,115.641,15.822,18.514,1.529,-15.986,1.845,-0.67,-0.999,-0.042,"Running"],[8.416,115.042,15.857,18.489,1.529,-15.986,0.477,-0.67,-0.999,-0.042,"Running"],[8.453,114.509,15.865,18.466,1.529,-15.986,0.142,-0.67,-0.999,-0.042,"Running"],[8.488,113.976,15.868,18.444,1.529,-15.986,0.042,-0.67,-0.999,-0.042,"Running"],[8.527,113.31,15.869,18.416,1.529,-15.986,0.009,-0.67,-0.999,-0.042,"Running"],[8.561,112.777,15.869,18.394,1.529,-15.986,0.003,-0.67,-0.999,-0.042,"Running"],[8.595,112.244,15.869,18.371,1.529,-15.986,0.001,-0.67,-0.999,-0.042,"Running"],[8.632,111.645,17.761,18.346,1.529,-15.986,47.277,-0.67,-0.999,-0.042,"Freefall"],[8.667,111.045,19.381,18.321,1.529,-15.986,39.92,-0.67,-0.999,-0.042,"Freefall"],[8.702,110.513,20.589,18.299,1.529,-15.986,33.38,-0.67,-0.999,-0.042,"Freefall"],[8.737,109.98,21.579,18.276,1.529,-15.986,26.84,-0.67,-0.999,-0.042,"Freefall"],[8.773,109.38,22.432,18.248,1.522,-15.981,19.482,-0.781,-0.999,-0.049,"Freefall"],[8.807,108.848,22.959,18.222,1.522,-15.981,12.942,-0.782,-0.999,-0.049,"Freefall"],[8.847,108.182,23.311,18.19,1.515,-15.981,4.767,-0.782,-0.999,-0.049,"Freefall"],[8.881,107.649,23.347,18.16,1.508,-15.975,-1.773,-0.893,-0.998,-0.056,"Freefall"],[8.917,107.051,23.127,18.12,1.494,-15.961,-9.13,-1.116,-0.998,-0.07,"Freefall"],[8.952,106.519,22.7,18.076,1.473,-15.926,-15.67,-1.539,-0.995,-0.098,"Freefall"],[8.986,105.923,21.959,18.01,1.445,-15.876,-23.028,-1.987,-0.992,-0.125,"Freefall"],[9.02,105.395,21.069,17.936,1.411,-15.814,-29.568,-2.429,-0.988,-0.153,"Freefall"],[9.055,104.869,19.961,17.844,1.376,-15.721,-36.108,-2.976,-0.982,-0.187,"Freefall"],[9.09,104.347,18.635,17.736,1.355,-15.631,-42.648,-3.414,-0.977,-0.215,"Freefall"],[9.125,103.765,18.159,17.601,1.319,-15.43,-0.046,-3.828,-0.97,-0.242,"Landed"],[9.159,103.254,18.09,17.46,1.278,-15.261,-6.882,-4.468,-0.959,-0.282,"Running"],[9.196,102.749,17.738,17.299,1.222,-15.051,-13.422,-5.145,-0.944,-0.329,"Running"],[9.236,102.133,17.375,17.054,1.145,-14.557,0.534,-6.432,-0.914,-0.407,"Running"],[9.271,101.656,17.418,16.822,1.068,-14.072,1.509,-7.45,-0.88,-0.476,"Running"],[9.304,101.139,17.249,16.523,1.019,-13.605,-8.872,-8.336,-0.852,-0.524,"Running"],[9.339,100.688,18.92,16.239,0.985,-13.342,47.277,-8.829,-0.833,-0.553,"Freefall"],[9.374,100.25,20.374,15.935,0.929,-12.935,40.737,-9.416,-0.805,-0.593,"Freefall"],[9.408,99.777,21.748,15.566,0.88,-12.412,33.38,-10.096,-0.775,-0.632,"Freefall"],[9.445,99.371,22.738,15.221,0.845,-12.001,26.84,-10.582,-0.748,-0.664,"Freefall"],[9.481,98.923,23.591,14.821,0.838,-11.891,19.482,-10.705,-0.743,-0.669,"Freefall"],[9.515,98.53,24.118,14.461,0.817,-11.74,12.942,-10.87,-0.734,-0.679,"Freefall"],[9.548,98.141,24.427,14.096,0.817,-11.664,6.402,-10.953,-0.729,-0.685,"Freefall"],[9.583,97.752,24.518,13.731,0.817,-11.663,-0.138,-10.953,-0.729,-0.685,"Freefall"],[9.617,97.315,24.359,13.32,0.817,-11.663,-7.495,-10.953,-0.729,-0.685,"Freefall"],[9.651,96.98,24.34,13.005,0.817,-9.921,-0.003,-9.316,-0.729,-0.685,"Landed"],[9.687,96.605,24.56,12.658,0.838,-10.094,6.745,-9.224,-0.738,-0.674,"Running"],[9.721,96.261,24.626,12.354,0.873,-10.451,-4.742,-9.027,-0.757,-0.653,"Running"],[9.757,95.899,24.63,12.061,0.935,-11.204,3.22,-8.565,-0.797,-0.605,"Running"],[9.791,95.455,25.526,11.75,1.026,-12.96,50.547,-8.436,-0.844,-0.536,"Freefall"],[9.826,94.991,27.089,11.489,1.109,-14.205,44.007,-7.361,-0.889,-0.457,"Freefall"],[9.862,94.51,28.433,11.26,1.166,-14.594,37.467,-6.558,-0.914,-0.407,"Freefall"],[9.896,93.955,29.685,11.033,1.207,-14.91,30.11,-5.805,-0.932,-0.362,"Freefall"],[9.93,93.453,30.566,10.851,1.249,-15.135,23.57,-5.188,-0.947,-0.322,"Freefall"],[9.966,92.945,31.229,10.69,1.298,-15.354,17.03,-4.498,-0.961,-0.276,"Freefall"],[10,92.43,31.674,10.552,1.333,-15.513,10.49,-3.918,-0.97,-0.242,"Freefall"],[10.034,91.845,31.914,10.416,1.347,-15.602,3.132,-3.546,-0.975,-0.222,"Freefall"],[10.068,91.325,31.896,10.298,1.347,-15.602,-3.408,-3.545,-0.975,-0.222,"Freefall"],[10.104,90.805,31.66,10.18,1.347,-15.602,-9.948,-3.545,-0.975,-0.222,"Freefall"],[10.138,90.22,31.133,10.047,1.347,-15.602,-17.305,-3.545,-0.975,-0.222,"Freefall"],[10.173,89.7,30.434,9.928,1.347,-15.602,-23.845,-3.545,-0.975,-0.222,"Freefall"],[10.208,89.115,29.386,9.796,1.347,-15.602,-31.203,-3.545,-0.975,-0.222,"Freefall"],[10.243,88.595,28.224,9.677,1.347,-15.602,-37.743,-3.545,-0.975,-0.222,"Freefall"],[10.278,88.075,26.843,9.559,1.347,-15.602,-44.283,-3.545,-0.975,-0.222,"Freefall"],[10.314,87.555,25.244,9.441,1.347,-15.602,-50.823,-3.545,-0.975,-0.222,"Freefall"],[10.354,86.905,22.939,9.293,1.347,-15.602,-58.998,-3.545,-0.975,-0.222,"Freefall"],[10.387,86.319,20.574,9.16,1.347,-15.602,-66.355,-3.545,-0.975,-0.222,"Freefall"],[10.424,85.8,18.239,9.042,1.347,-15.529,-72.895,-3.528,-0.975,-0.222,"Landed"],[10.458,85.219,17.468,8.908,1.326,-15.438,7.632,-3.717,-0.972,-0.235,"Landed"],[10.492,84.706,18.621,8.773,1.265,-15.359,49.73,-4.458,-0.959,-0.282,"Freefall"],[10.527,84.204,20.156,8.594,1.16,-14.781,43.19,-6.122,-0.922,-0.388,"Freefall"],[10.563,83.662,21.622,8.338,1.076,-14.198,35.832,-7.376,-0.886,-0.463,"Freefall"],[10.597,83.203,22.694,8.068,0.965,-13.379,29.292,-8.771,-0.833,-0.553,"Freefall"],[10.632,82.778,23.548,7.746,0.832,-12.233,22.752,-10.309,-0.757,-0.653,"Freefall"],[10.667,82.345,24.248,7.331,0.762,-11.28,15.395,-11.348,-0.705,-0.71,"Freefall"],[10.702,81.983,24.638,6.939,0.713,-10.639,8.855,-11.951,-0.664,-0.748,"Freefall"],[10.736,81.637,24.811,6.533,0.684,-10.142,2.315,-12.375,-0.632,-0.775,"Freefall"],[10.771,81.309,24.765,6.113,0.622,-9.568,-4.225,-12.823,-0.593,-0.805,"Freefall"],[10.805,80.972,24.454,5.617,0.559,-8.603,-11.583,-13.49,-0.536,-0.844,"Freefall"],[10.84,80.694,23.945,5.162,0.531,-8.199,-18.123,-13.74,-0.512,-0.859,"Freefall"],[10.876,80.426,23.218,4.7,0.496,-7.858,-24.663,-13.937,-0.488,-0.873,"Freefall"],[10.912,80.149,22.14,4.168,0.44,-7.064,-32.02,-14.356,-0.438,-0.899,"Freefall"],[10.951,79.879,20.619,3.559,0.378,-6.119,-40.195,-14.784,-0.381,-0.925,"Freefall"],[10.985,79.687,19.156,3.061,0.336,-5.494,-46.735,-15.027,-0.342,-0.94,"Freefall"],[11.02,79.52,17.476,2.555,0.28,-4.677,-53.275,-15.301,-0.289,-0.957,"Freefall"],[11.055,79.361,15.634,1.976,0.237,-3.898,-14.855,-15.518,-0.242,-0.97,"Landed"],[11.09,79.24,15.734,1.457,0.216,-3.483,4.694,-15.616,-0.215,-0.977,"Running"],[11.124,79.111,17.599,0.871,0.216,-3.436,46.46,-15.627,-0.215,-0.977,"Freefall"],[11.159,78.996,19.025,0.35,0.216,-3.436,39.92,-15.627,-0.215,-0.977,"Freefall"],[11.193,78.882,20.233,-0.171,0.216,-3.436,33.38,-15.627,-0.215,-0.977,"Freefall"],[11.23,78.755,21.332,-0.757,0.203,-3.235,26.022,-15.67,-0.201,-0.98,"Freefall"],[11.264,78.651,22.077,-1.28,0.189,-3.108,19.482,-15.695,-0.194,-0.981,"Freefall"],[11.299,78.551,22.603,-1.804,0.175,-2.93,12.942,-15.729,-0.181,-0.984,"Freefall"],[11.334,78.458,22.912,-2.329,0.168,-2.71,6.402,-15.769,-0.167,-0.986,"Freefall"],[11.368,78.358,22.999,-2.921,0.168,-2.668,-0.955,-15.776,-0.167,-0.986,"Freefall"],[11.403,78.273,22.845,-3.447,0.147,-2.385,-7.495,-15.821,-0.146,-0.989,"Freefall"],[11.437,78.201,22.472,-3.976,0.119,-1.943,-14.035,-15.881,-0.118,-0.993,"Freefall"],[11.471,78.133,21.793,-4.572,0.105,-1.688,-21.393,-15.911,-0.105,-0.995,"Freefall"],[11.506,78.079,20.957,-5.102,0.098,-1.567,-27.933,-15.923,-0.098,-0.995,"Freefall"],[11.541,78.027,19.903,-5.633,0.098,-1.561,-34.473,-15.924,-0.098,-0.995,"Freefall"],[11.578,77.968,18.457,-6.23,0.098,-1.561,-41.83,-15.924,-0.098,-0.995,"Freefall"],[11.613,77.916,16.94,-6.761,0.098,-1.561,-48.37,-15.924,-0.098,-0.995,"Freefall"],[11.653,77.851,15.52,-7.425,0.084,-1.561,4.018,-15.924,-0.098,-0.995,"Landed"],[11.687,77.81,16.681,-7.956,0.042,-0.95,49.73,-15.972,-0.056,-0.998,"Freefall"],[11.722,77.755,18.393,-8.541,0.055,-3.3,42.372,-14.778,-0.717,-0.697,"Freefall"],[11.757,77.566,19.682,-8.999,0.038,-7.682,35.832,-12.927,-0.697,-0.717,"Freefall"],[11.798,77.152,20.988,-9.5,-0.01,-10.757,27.657,-11.843,-0.672,-0.741,"Freefall"],[11.833,76.81,21.787,-9.905,-0.078,-10.193,21.117,-12.335,-0.635,-0.773,"Freefall"],[11.868,76.441,22.426,-10.375,-0.073,-9.809,13.76,-12.641,-0.613,-0.79,"Freefall"],[11.902,76.118,22.762,-10.796,-0.073,-9.806,7.22,-12.643,-0.613,-0.79,"Freefall"],[11.936,75.807,22.88,-11.219,-0.12,-8.325,0.68,-12.468,0,0,"Freefall"],[11.972,75.557,22.752,-11.593,-0.126,-5.347,-6.678,-8.009,0,0,"Freefall"],[12.006,75.429,22.407,-11.786,-0.126,-2.701,-13.218,-4.045,0,0,"Freefall"],[12.041,75.388,21.758,-11.847,-0.126,-0.054,-20.575,-0.081,0,0,"Freefall"],[12.077,75.347,20.95,-11.853,-0.126,-6.507,-27.115,-0.822,-0.992,-0.125,"Landed"],[12.111,74.862,20.363,-11.914,-0.126,-15.866,0.801,-2.004,-0.992,-0.125,"Running"],[12.145,74.333,20.455,-11.981,-0.126,-15.874,2.164,-2.005,-0.992,-0.125,"Running"],[12.179,73.805,21.743,-12.047,-0.099,-15.874,48.912,-2.007,-0.992,-0.125,"Freefall"],[12.215,73.215,23.424,-12.122,-0.059,-15.874,41.555,-2.007,-0.992,-0.125,"Freefall"],[12.25,72.625,24.829,-12.197,-0.059,-15.874,34.197,-2.007,-0.992,-0.125,"Freefall"],[12.284,72.119,25.846,-12.296,-0.065,-14.402,27.657,-4.617,-0.618,-0.786,"Freefall"],[12.32,71.748,26.634,-12.336,-0.092,-8.225,20.544,1.592,-0.618,-0.786,"Freefall"],[12.354,71.488,27.196,-12.31,-0.093,-8.205,14.005,-1.077,-0.618,-0.786,"Freefall"],[12.388,71.169,27.568,-12.462,-0.066,-8.984,6.648,-6.405,-0.618,-0.786,"Freefall"],[12.422,70.916,27.803,-12.501,-0.111,-5.984,11.027,-0.513,-0.618,-0.786,"Climbing"],[12.456,70.805,28.176,-12.511,-0.112,-1.239,11.2,-0.072,-0.624,-0.782,"Climbing"],[12.492,70.801,28.596,-12.512,-0.105,-0.001,11.2,-0.003,-0.629,-0.777,"Climbing"],[12.529,70.801,28.969,-12.512,-0.105,0,11.2,0,-0.629,-0.777,"Climbing"],[12.564,70.801,29.389,-12.512,-0.105,0,11.2,0,-0.629,-0.777,"Climbing"],[12.598,70.796,29.753,-12.517,-0.105,-0.75,9.565,-0.926,-0.629,-0.777,"Running"],[12.639,70.683,29.964,-12.662,-0.053,-4.5,1.39,-5.572,-0.629,-0.777,"Freefall"],[12.679,70.383,30.424,-13.035,-0.104,-10.063,18.658,-12.414,-0.629,-0.777,"Landed"],[12.716,70.005,31.017,-13.501,-0.105,-10.069,53,-12.434,-0.629,-0.777,"Jumping"],[12.75,69.63,32.882,-13.967,-0.054,-10.069,46.46,-12.435,-0.629,-0.777,"Freefall"],[12.786,69.298,34.308,-14.381,-0.052,-10.069,39.92,-12.435,-0.629,-0.777,"Freefall"],[12.827,68.883,35.784,-14.899,-0.052,-10.069,31.745,-12.435,-0.629,-0.777,"Freefall"],[12.867,68.468,36.919,-15.417,-0.052,-10.069,23.57,-12.435,-0.629,-0.777,"Freefall"],[12.902,68.136,37.582,-15.831,-0.052,-10.069,17.03,-12.435,-0.629,-0.777,"Freefall"],[12.938,67.805,38.027,-16.245,-0.079,-10.069,10.49,-12.437,-0.629,-0.777,"Freefall"],[12.972,67.431,38.268,-16.711,-0.052,-10.069,3.132,-12.435,-0.629,-0.777,"Freefall"],[13.006,67.099,38.249,-17.125,-0.052,-10.069,-3.408,-12.435,-0.629,-0.777,"Freefall"],[13.042,66.767,38.013,-17.54,-0.079,-10.069,-9.948,-12.437,-0.629,-0.777,"Freefall"],[13.076,66.394,37.487,-18.006,-0.052,-10.069,-17.305,-12.435,-0.629,-0.777,"Freefall"],[13.112,66.061,36.787,-18.419,-0.065,-10.205,-23.845,-12.325,-0.64,-0.768,"Freefall"],[13.152,65.629,35.607,-18.923,0.01,-10.732,-32.02,-11.867,-0.672,-0.741,"Freefall"],[13.186,65.268,34.417,-19.312,0.031,-11.062,-38.56,-11.561,-0.692,-0.722,"Freefall"],[13.222,64.857,32.817,-19.745,0.031,-11.074,-45.918,-11.549,-0.692,-0.722,"Freefall"],[13.256,64.491,31.164,-20.13,0.031,-11.074,-52.458,-11.549,-0.692,-0.722,"Freefall"],[13.29,64.149,29.41,-20.525,-0.03,-7.084,-30.816,-13.073,0.035,-0.999,"Landed"],[13.327,64.12,29.442,-21.104,-0.042,0.648,4.134,-15.964,0.042,-0.999,"Running"],[13.361,64.145,31.114,-21.636,-0.056,0.781,47.277,-15.981,0.049,-0.999,"Freefall"],[13.395,64.174,32.567,-22.169,-0.056,0.893,40.737,-15.975,0.056,-0.998,"Freefall"],[13.429,64.208,33.941,-22.768,-0.056,0.893,33.38,-15.975,0.056,-0.998,"Freefall"],[13.463,64.237,34.931,-23.301,-0.056,0.893,26.84,-15.975,0.056,-0.998,"Freefall"],[13.499,64.267,35.703,-23.833,-0.056,0.893,20.3,-15.975,0.056,-0.998,"Freefall"],[13.533,64.301,36.311,-24.432,-0.056,0.893,12.942,-15.975,0.056,-0.998,"Freefall"],[13.568,64.33,36.62,-24.965,-0.056,0.893,6.402,-15.975,0.056,-0.998,"Freefall"],[13.603,64.36,36.711,-25.497,-0.056,0.893,-0.138,-15.975,0.056,-0.998,"Freefall"],[13.639,64.394,36.552,-26.096,-0.056,0.893,-7.495,-15.975,0.056,-0.998,"Freefall"],[13.675,64.423,36.18,-26.629,-0.049,0.893,-14.035,-15.975,0.056,-0.998,"Freefall"],[13.709,64.45,35.5,-27.228,-0.035,0.575,-21.393,-15.99,0.035,-0.999,"Freefall"],[13.749,64.464,34.545,-27.828,-0.007,0.16,-28.75,-15.999,0.007,-1,"Freefall"],[13.783,64.458,33.464,-28.361,0.049,-0.503,-35.29,-15.992,-0.035,-0.999,"Freefall"],[13.819,64.426,33.067,-28.884,0.084,-0.993,-0.039,-12.954,-0.077,-0.997,"Landed"],[13.854,64.385,33.915,-29.372,0.084,-1.168,50.547,-13.916,-0.084,-0.996,"Freefall"],[13.891,64.342,35.477,-29.892,0.084,-1.339,44.007,-15.942,-0.084,-0.996,"Freefall"],[13.931,64.286,37.123,-30.556,0.084,-1.339,35.832,-15.944,-0.084,-0.996,"Freefall"],[13.965,64.241,38.195,-31.088,0.084,-1.339,29.292,-15.944,-0.084,-0.996,"Freefall"],[13.999,64.198,39.049,-31.619,0.07,-1.233,22.752,-15.952,-0.077,-0.997,"Freefall"],[14.034,64.164,39.749,-32.218,0.029,-0.593,15.395,-15.989,-0.035,-0.999,"Freefall"],[14.068,64.156,40.139,-32.751,-0.013,0.083,8.855,-16,0.007,-1,"Freefall"],[14.103,64.174,40.318,-33.351,-0.062,0.843,1.497,-15.977,0.056,-0.998,"Freefall"],[14.138,64.212,40.266,-33.816,-0.133,1.685,-4.264,-15.91,0.111,-0.994,"Landed"],[14.172,64.303,40.204,-34.409,-0.202,2.96,0.191,-15.723,0.187,-0.982,"Running"],[14.206,64.427,40.21,-34.927,-0.279,4.258,0.111,-15.422,0.269,-0.963,"Running"],[14.243,64.607,40.212,-35.5,-0.349,5.225,0.029,-15.123,0.329,-0.944,"Running"],[14.277,64.8,40.213,-35.997,-0.419,6.168,0.009,-14.763,0.388,-0.922,"Running"],[14.312,65.021,40.213,-36.482,-0.447,6.868,0.003,-14.451,0.432,-0.902,"Running"],[14.346,65.252,40.141,-36.963,-0.461,6.913,-4.903,-14.429,0.445,-0.896,"Running"],[14.38,65.514,40.851,-37.503,-0.482,7.343,50.547,-14.214,0.463,-0.886,"Freefall"],[14.417,65.766,42.413,-37.972,-0.509,7.702,44.007,-14.024,0.482,-0.876,"Freefall"],[14.457,66.099,44.059,-38.55,-0.537,8.096,35.832,-13.801,0.506,-0.863,"Freefall"],[14.492,66.408,45.25,-39.064,-0.551,8.37,28.475,-13.636,0.524,-0.852,"Freefall"],[14.528,66.688,46.076,-39.518,-0.552,8.384,21.935,-13.628,0.524,-0.852,"Freefall"],[14.569,67.037,46.803,-40.086,-0.552,8.384,13.76,-13.628,0.524,-0.852,"Freefall"],[14.604,67.352,47.166,-40.597,-0.552,8.384,6.402,-13.628,0.524,-0.852,"Freefall"],[14.638,67.631,47.257,-41.052,-0.552,8.384,-0.138,-13.628,0.524,-0.852,"Freefall"],[14.679,67.981,47.063,-41.619,-0.552,8.384,-8.313,-13.628,0.524,-0.852,"Freefall"],[14.716,68.26,46.664,-42.074,-0.552,8.384,-14.853,-13.628,0.524,-0.852,"Freefall"],[14.751,68.574,45.954,-42.585,-0.552,8.384,-22.21,-13.628,0.524,-0.852,"Freefall"],[14.792,68.924,44.841,-43.152,-0.552,8.384,-30.385,-13.628,0.524,-0.852,"Freefall"],[14.832,69.238,43.548,-43.664,-0.545,8.324,-37.743,-13.664,0.518,-0.855,"Freefall"],[14.866,69.543,42.213,-44.181,-0.503,7.919,-10.546,-13.902,0.494,-0.869,"Landed"],[14.902,69.786,42.299,-44.655,-0.405,6.771,3.702,-14.495,0.419,-0.908,"Running"],[14.938,69.981,42.588,-45.151,-0.279,5.253,53,-15.111,0.302,-0.953,"Jumping"],[14.972,70.13,44.452,-45.731,-0.162,2.933,46.46,-15.728,0.181,-0.984,"Freefall"],[15.007,70.201,45.878,-46.259,-0.084,1.59,39.92,-15.92,0.091,-0.996,"Freefall"],[15.041,70.236,47.087,-46.791,-0.021,0.547,33.38,-15.99,0.028,-1,"Freefall"],[15.075,70.239,48.185,-47.391,0.027,-0.204,26.022,-15.999,-0.014,-1,"Freefall"],[15.112,70.222,48.93,-47.924,0.049,-0.663,19.482,-15.986,-0.042,-0.999,"Freefall"],[15.152,70.19,49.554,-48.59,0.049,-0.782,11.307,-15.981,-0.049,-0.999,"Freefall"],[15.187,70.163,49.808,-49.123,0.049,-0.782,4.767,-15.981,-0.049,-0.999,"Freefall"],[15.221,70.134,49.834,-49.722,0.049,-0.782,-2.59,-15.981,-0.049,-0.999,"Freefall"],[15.255,70.108,49.625,-50.255,0.049,-0.782,-9.13,-15.981,-0.049,-0.999,"Freefall"],[15.289,70.082,49.198,-50.788,0.049,-0.782,-15.67,-15.981,-0.049,-0.999,"Freefall"],[15.325,70.053,48.457,-51.387,0.049,-0.782,-23.028,-15.981,-0.049,-0.999,"Freefall"],[15.361,70.027,47.567,-51.919,0.049,-0.782,-29.568,-15.981,-0.049,-0.999,"Freefall"],[15.396,69.997,46.305,-52.519,0.049,-0.782,-36.925,-15.981,-0.049,-0.999,"Freefall"],[15.43,69.971,44.951,-53.051,0.049,-0.782,-43.465,-15.981,-0.049,-0.999,"Freefall"],[15.465,69.946,43.38,-53.584,0.035,-0.676,-50.005,-15.986,-0.042,-0.999,"Freefall"],[15.5,69.929,41.352,-54.184,0.014,-0.338,-57.363,-15.996,-0.021,-1,"Freefall"],[15.534,69.928,39.317,-54.717,-0.02,0.191,-63.903,-15.999,0.014,-1,"Freefall"],[15.57,69.955,37.064,-55.25,-0.111,1.311,-70.443,-15.945,0.091,-0.996,"Freefall"],[15.611,70.062,33.942,-55.907,-0.271,3.612,-78.617,-15.585,0.235,-0.972,"Freefall"],[15.645,70.223,31.644,-56.415,-0.412,5.731,-19.207,-14.936,0.368,-0.93,"Landed"],[15.681,70.483,31.872,-56.955,-0.524,7.657,6.952,-14.048,0.482,-0.876,"Running"],[15.714,70.767,32.005,-57.406,-0.621,9.083,2.273,-13.171,0.571,-0.821,"Running"],[15.748,71.09,32.028,-57.831,-0.726,9.935,-1.382,-12.541,0.648,-0.762,"Running"],[15.783,71.421,32.114,-58.249,-0.782,9.938,53,-12.539,0.7,-0.714,"Jumping"],[15.819,71.841,33.948,-58.677,-0.803,11.43,45.642,-11.196,0.714,-0.7,"Freefall"],[15.86,72.328,35.662,-59.132,-0.838,11.878,37.467,-10.72,0.743,-0.669,"Freefall"],[15.894,72.727,36.788,-59.485,-0.852,12.038,30.927,-10.54,0.752,-0.659,"Freefall"],[15.93,73.179,37.795,-59.88,-0.852,12.039,23.57,-10.539,0.752,-0.659,"Freefall"],[15.964,73.581,38.458,-60.231,-0.859,12.102,17.03,-10.467,0.757,-0.653,"Freefall"],[15.999,73.986,38.903,-60.578,-0.873,12.184,10.49,-10.371,0.762,-0.648,"Freefall"],[16.036,74.45,39.143,-60.958,-0.907,12.536,3.132,-9.943,0.784,-0.621,"Freefall"],[16.07,74.874,39.125,-61.282,-0.928,12.807,-3.408,-9.59,0.801,-0.599,"Freefall"],[16.105,75.357,38.844,-61.637,-0.949,12.999,-10.765,-9.329,0.813,-0.582,"Freefall"],[16.145,75.848,38.287,-61.982,-0.977,13.177,-18.123,-9.075,0.825,-0.565,"Freefall"],[16.185,76.404,37.344,-62.35,-1.005,13.447,-26.298,-8.671,0.841,-0.542,"Freefall"],[16.222,76.912,36.205,-62.669,-1.019,13.619,-33.655,-8.397,0.852,-0.524,"Freefall"],[16.257,77.368,34.961,-62.946,-1.026,13.686,-40.195,-8.289,0.855,-0.518,"Freefall"],[16.292,77.824,33.498,-63.222,-1.047,13.722,-46.735,-8.229,0.859,-0.512,"Freefall"],[16.326,78.344,31.927,-63.518,-1.068,13.78,-7.377,-7.598,0.876,-0.482,"Landed"],[16.362,78.805,31.909,-63.766,-1.089,13.856,-0.003,-7.369,0.883,-0.469,"Landed"],[16.404,79.387,31.646,-64.064,-1.131,14.087,-10.969,-6.924,0.899,-0.438,"Running"],[16.442,79.982,31.12,-64.334,-1.18,14.423,-2.462,-6.206,0.919,-0.394,"Running"],[16.479,80.467,31.202,-64.532,-1.215,14.6,3.269,-5.788,0.935,-0.355,"Running"],[16.512,81.015,31.317,-64.748,-1.278,14.603,3.056,-5.782,0.953,-0.302,"Running"],[16.548,81.502,31.419,-64.941,-1.361,14.603,3.056,-5.782,0.974,-0.228,"Running"],[16.584,82.049,31.533,-65.158,-1.445,14.603,3.056,-5.782,0.989,-0.146,"Running"],[16.623,82.623,31.525,-65.289,-1.528,15.898,-3.484,-1.226,0.998,-0.056,"Freefall"],[16.659,83.222,31.241,-65.3,-1.611,15.997,-10.842,0.282,1,0.021,"Freefall"],[16.693,83.755,30.757,-65.269,-1.647,15.961,-17.382,1.113,0.998,0.07,"Freefall"],[16.729,84.286,30.055,-65.228,-1.661,15.944,-23.922,1.333,0.996,0.084,"Freefall"],[16.764,84.884,29.005,-65.171,-1.675,15.914,-31.279,1.656,0.995,0.105,"Freefall"],[16.8,85.479,27.678,-65.098,-1.724,15.845,-38.637,2.221,0.99,0.139,"Freefall"],[16.834,85.939,26.456,-65.02,-1.759,15.727,-44.359,2.944,0.982,0.187,"Freefall"],[16.868,86.526,24.639,-64.896,-1.808,15.582,-51.717,3.633,0.974,0.228,"Freefall"],[16.901,87.043,22.793,-64.764,-1.843,15.444,-58.257,4.183,0.965,0.262,"Freefall"],[16.936,87.555,20.728,-64.615,-1.878,15.299,-64.797,4.685,0.955,0.296,"Freefall"],[16.971,88.125,18.145,-64.427,-1.912,15.117,-72.154,5.241,0.944,0.329,"Freefall"],[17.007,88.623,15.617,-64.237,-1.969,14.811,-78.694,6.051,0.925,0.381,"Landed"],[17.046,89.236,15.631,-63.975,-1.983,14.663,8.488,6.403,0.916,0.4,"Running"],[17.082,89.725,15.796,-63.761,-1.983,14.662,2.849,6.406,0.916,0.4,"Running"],[17.119,90.274,15.85,-63.521,-1.983,14.662,0.733,6.406,0.916,0.4,"Running"],[17.159,90.885,15.865,-63.254,-1.983,14.662,0.16,6.406,0.916,0.4,"Running"],[17.193,91.374,15.868,-63.041,-1.983,14.662,0.048,6.406,0.916,0.4,"Running"],[17.229,91.924,15.869,-62.8,-1.983,14.662,0.012,6.406,0.916,0.4,"Running"],[17.264,92.412,16.311,-62.587,-1.983,14.662,53,6.406,0.916,0.4,"Jumping"],[17.306,93.024,18.331,-62.323,-1.976,14.706,44.825,6.303,0.919,0.394,"Freefall"],[17.345,93.577,19.859,-62.088,-1.962,14.749,37.467,6.202,0.922,0.388,"Freefall"],[17.381,94.132,21.111,-61.861,-1.948,14.868,30.11,5.91,0.93,0.368,"Freefall"],[17.416,94.692,22.087,-61.645,-1.927,14.99,22.752,5.594,0.937,0.349,"Freefall"],[17.453,95.194,22.723,-61.465,-1.892,15.132,16.212,5.199,0.947,0.322,"Freefall"],[17.487,95.701,23.14,-61.299,-1.878,15.238,9.672,4.879,0.953,0.302,"Freefall"],[17.526,96.338,23.356,-61.102,-1.864,15.317,1.497,4.625,0.957,0.289,"Freefall"],[17.561,96.912,23.259,-60.929,-1.864,15.317,-5.86,4.625,0.957,0.289,"Freefall"],[17.595,97.423,22.941,-60.778,-1.857,15.349,-12.4,4.518,0.959,0.282,"Freefall"],[17.632,97.926,23.183,-60.63,-1.857,15.067,6.687,4.434,0.959,0.282,"Landed"],[17.666,98.491,23.24,-60.463,-1.857,15.067,-0.97,4.434,0.959,0.282,"Running"],[17.7,98.932,24.072,-60.334,-1.857,15.243,50.547,4.486,0.959,0.282,"Freefall"],[17.735,99.507,25.815,-60.164,-1.857,15.349,43.19,4.517,0.959,0.282,"Freefall"],[17.769,100.019,27.132,-60.014,-1.857,15.349,36.65,4.517,0.959,0.282,"Freefall"],[17.802,100.593,28.353,-59.841,-1.864,15.317,29.292,4.624,0.957,0.289,"Freefall"],[17.84,101.103,29.207,-59.685,-1.871,15.285,22.752,4.731,0.955,0.296,"Freefall"],[17.875,101.676,29.906,-59.508,-1.871,15.284,15.395,4.731,0.955,0.296,"Freefall"],[17.91,102.186,30.297,-59.35,-1.871,15.284,8.855,4.731,0.955,0.296,"Freefall"],[17.951,102.759,30.476,-59.172,-1.871,15.284,1.497,4.731,0.955,0.296,"Freefall"],[17.986,103.332,30.379,-58.995,-1.871,15.284,-5.86,4.731,0.955,0.296,"Freefall"],[18.02,103.842,30.061,-58.837,-1.864,15.284,-12.4,4.731,0.955,0.296,"Freefall"],[18.055,104.417,29.442,-58.667,-1.837,15.379,-19.758,4.413,0.961,0.276,"Freefall"],[18.098,105.064,28.432,-58.506,-1.781,15.619,-27.933,3.47,0.977,0.215,"Freefall"],[18.132,105.587,27.378,-58.403,-1.738,15.748,-34.472,2.827,0.985,0.174,"Landed"],[18.166,106.114,26.826,-58.319,-1.717,15.822,3.336,2.38,0.989,0.146,"Running"],[18.2,106.708,28.718,-58.237,-1.683,15.885,47.277,1.914,0.993,0.118,"Freefall"],[18.237,107.238,30.171,-58.18,-1.676,15.912,40.737,1.673,0.995,0.105,"Freefall"],[18.271,107.769,31.407,-58.124,-1.676,15.912,34.197,1.672,0.995,0.105,"Freefall"],[18.305,108.299,32.424,-58.068,-1.676,15.912,27.657,1.672,0.995,0.105,"Freefall"],[18.339,108.896,33.308,-58.006,-1.676,15.912,20.3,1.672,0.995,0.105,"Freefall"],[18.372,109.426,33.862,-57.95,-1.676,15.912,13.76,1.672,0.995,0.105,"Freefall"],[18.407,110.023,34.225,-57.887,-1.676,15.912,6.402,1.672,0.995,0.105,"Freefall"],[18.443,110.553,34.315,-57.831,-1.676,15.912,-0.138,1.672,0.995,0.105,"Freefall"],[18.477,111.083,34.188,-57.767,-1.73,15.834,-6.678,2.294,0.989,0.146,"Freefall"],[18.514,111.664,33.784,-57.625,-2.006,14.972,-14.035,5.608,0.93,0.368,"Freefall"],[18.553,112.202,33.316,-57.262,-2.491,10.5,-0.375,11.167,0.674,0.738,"Landed"],[18.588,112.411,33.388,-56.855,-2.989,3.381,1.317,13.174,0.228,0.974,"Landed"],[18.623,112.485,34.885,-56.401,3.08,1.224,48.912,14.524,-0.035,0.999,"Freefall"],[18.659,112.459,36.566,-55.814,3.051,-1.416,41.555,15.935,-0.091,0.996,"Freefall"],[18.693,112.41,37.828,-55.283,3.051,-1.45,35.015,15.934,-0.091,0.996,"Freefall"],[18.73,112.362,38.873,-54.752,3.058,-1.45,28.475,15.934,-0.091,0.996,"Freefall"],[18.764,112.312,39.787,-54.154,3.071,-1.243,21.117,15.952,-0.077,0.997,"Freefall"],[18.798,112.292,40.369,-53.621,-3.136,-0.157,14.577,15.999,-0.007,1,"Freefall"],[18.832,112.306,40.732,-53.088,-3.065,0.837,8.037,15.978,0.056,0.998,"Freefall"],[18.866,112.374,40.88,-52.492,-2.948,2.691,0.68,15.77,0.174,0.985,"Freefall"],[18.901,112.484,40.835,-52.015,-2.863,2.96,-0.18,11.079,0.262,0.965,"Landed"],[18.937,112.589,40.835,-51.659,-2.848,3.213,0,10.657,0.289,0.957,"Landed"],[18.972,112.711,40.523,-51.259,-2.848,3.296,-11.787,10.649,0.296,0.955,"Running"],[19.013,112.843,42.009,-50.79,-2.952,3.308,48.912,13.039,0.215,0.977,"Freefall"],[19.047,112.924,43.517,-50.286,-3.064,1.538,42.372,15.914,0.091,0.996,"Freefall"],[19.084,112.944,44.952,-49.686,3.101,-0.264,35.015,15.997,-0.021,1,"Freefall"],[19.123,112.903,46.112,-49.088,3.051,-1.426,27.657,15.936,-0.091,0.996,"Freefall"],[19.159,112.855,46.912,-48.557,3.051,-1.45,21.117,15.934,-0.091,0.996,"Freefall"],[19.199,112.795,47.604,-47.893,3.051,-1.45,12.942,15.934,-0.091,0.996,"Freefall"],[19.235,112.74,47.936,-47.295,3.051,-1.45,5.585,15.934,-0.091,0.996,"Freefall"],[19.271,112.692,48,-46.764,3.051,-1.45,-0.955,15.934,-0.091,0.996,"Freefall"],[19.306,112.638,47.811,-46.167,3.051,-1.45,-8.313,15.934,-0.091,0.996,"Freefall"],[19.339,112.59,47.411,-45.639,3.051,-1.405,-14.853,15.441,-0.091,0.996,"Landed"],[19.375,112.546,47.305,-45.124,3.072,-1.188,-6.899,15.358,-0.077,0.997,"Landed"],[19.409,112.511,47.447,-44.603,3.086,-0.771,52.182,12.137,-0.063,0.998,"Jumping"],[19.443,112.487,49.064,-44.115,3.113,-0.58,45.642,15.944,-0.035,0.999,"Freefall"],[19.477,112.477,50.462,-43.582,-3.128,-0.023,39.102,16,0,1,"Freefall"],[19.511,112.488,51.643,-43.049,-3.107,0.536,32.562,15.991,0.035,0.999,"Freefall"],[19.548,112.509,52.711,-42.449,-3.107,0.558,25.205,15.99,0.035,0.999,"Freefall"],[19.583,112.528,53.429,-41.916,-3.107,0.558,18.665,15.99,0.035,0.999,"Freefall"],[19.617,112.549,53.975,-41.316,-3.107,0.558,11.307,15.99,0.035,0.999,"Freefall"],[19.652,112.568,54.23,-40.783,-3.107,0.558,4.767,15.99,0.035,0.999,"Freefall"],[19.685,112.586,54.266,-40.25,-3.107,0.558,-1.773,15.99,0.035,0.999,"Freefall"],[19.722,112.607,54.046,-39.651,-3.107,0.558,-9.13,15.99,0.035,0.999,"Freefall"],[19.757,112.626,53.619,-39.118,-3.107,0.558,-15.67,15.99,0.035,0.999,"Freefall"],[19.792,112.644,52.974,-38.585,-3.107,0.558,-22.21,15.99,0.035,0.999,"Freefall"],[19.832,112.668,51.861,-37.918,-3.107,0.558,-30.385,15.99,0.035,0.999,"Freefall"],[19.866,112.689,50.569,-37.319,-3.107,0.558,-37.743,15.99,0.035,0.999,"Freefall"],[19.9,112.707,49.188,-36.786,-3.107,0.558,-44.283,15.99,0.035,0.999,"Freefall"],[19.937,112.726,47.589,-36.253,-3.107,0.558,-50.823,15.99,0.035,0.999,"Freefall"],[19.972,112.747,45.53,-35.653,-3.107,0.558,-58.18,15.99,0.035,0.999,"Freefall"],[20.013,112.77,42.919,-34.987,-3.107,0.558,-66.355,15.99,0.035,0.999,"Freefall"],[20.048,112.789,40.584,-34.454,-3.107,0.558,-72.895,15.99,0.035,0.999,"Freefall"],[20.082,112.81,37.697,-33.854,-3.107,0.558,-80.252,15.99,0.035,0.999,"Freefall"],[20.118,112.828,34.9,-33.321,-3.107,0.558,-86.792,15.99,0.035,0.999,"Freefall"],[20.152,112.847,31.884,-32.788,-3.107,0.558,-93.332,15.99,0.035,0.999,"Freefall"],[20.188,112.865,28.65,-32.255,-3.107,0.558,-99.872,15.99,0.035,0.999,"Freefall"],[20.229,112.889,24.302,-31.589,-3.107,0.558,-108.047,15.99,0.035,0.999,"Freefall"],[20.263,112.907,20.577,-31.056,-3.107,0.558,-114.587,15.99,0.035,0.999,"Freefall"],[20.296,112.918,16.127,-30.736,-3.107,0.011,-121.945,0.304,0,0,"Landed"],[20.333,112.918,15.381,-30.735,-3.107,0,13.966,0,0,0,"Running"],[20.374,112.918,15.751,-30.735,-3.107,0,4.582,0,0,0,"Running"]]]==] },
		{ name = "Cave Chaos", frames = [==[[[0,97.8,19.82,-32.131,2.125,0,0,0,0,0,"Running"],[0.034,97.589,19.82,-32,2.125,-12.521,0,7.758,-0.85,0.527,"Running"],[0.07,97.137,19.82,-31.72,2.125,-13.601,0.001,8.427,-0.85,0.527,"Running"],[0.105,96.684,19.82,-31.439,2.125,-13.601,0,8.427,-0.85,0.527,"Running"],[0.144,96.117,19.82,-31.088,2.125,-13.601,0,8.427,-0.85,0.527,"Running"],[0.18,95.663,19.814,-30.807,2.125,-13.601,-0.033,8.427,-0.85,0.527,"Running"],[0.214,95.21,19.817,-30.526,2.125,-13.601,0.076,8.427,-0.85,0.527,"Running"],[0.249,94.757,19.818,-30.245,2.125,-13.601,0.025,8.427,-0.85,0.527,"Running"],[0.283,94.247,19.819,-29.929,2.125,-13.601,0.006,8.427,-0.85,0.527,"Running"],[0.318,93.793,19.819,-29.648,2.125,-13.601,0.002,8.427,-0.85,0.527,"Running"],[0.354,93.34,19.813,-29.368,2.125,-13.601,-0.214,8.427,-0.85,0.527,"Running"],[0.389,92.83,19.808,-29.051,2.125,-13.601,0.052,8.427,-0.85,0.527,"Running"],[0.422,92.376,19.804,-28.771,2.119,-13.651,-0.421,8.345,-0.854,0.521,"Running"],[0.457,91.919,19.798,-28.496,2.112,-13.717,-0.145,8.236,-0.857,0.515,"Running"],[0.493,91.405,19.801,-28.187,2.112,-13.717,0.077,8.236,-0.857,0.515,"Running"],[0.526,90.946,19.819,-27.915,2.105,-13.774,0.793,8.14,-0.861,0.509,"Running"],[0.561,90.43,19.847,-27.61,2.105,-13.774,0.814,8.14,-0.861,0.509,"Running"],[0.597,89.97,19.876,-27.339,2.105,-13.774,0.681,8.14,-0.861,0.509,"Running"],[0.632,89.511,19.903,-27.067,2.105,-13.774,0.558,8.14,-0.861,0.509,"Running"],[0.667,89.054,19.913,-26.793,2.125,-13.681,0.174,8.296,-0.854,0.521,"Running"],[0.701,88.544,19.916,-26.477,2.139,-13.545,0.045,8.517,-0.846,0.533,"Running"],[0.743,87.984,19.866,-26.116,2.153,-13.422,-4.067,8.71,-0.835,0.55,"Running"],[0.776,87.536,19.608,-25.825,2.167,-13.422,-10.607,8.71,-0.831,0.556,"Running"],[0.811,87.04,21.473,-25.488,2.188,-13.119,46.46,9.16,-0.819,0.573,"Freefall"],[0.846,86.659,22.733,-25.218,2.188,-13.045,40.737,9.264,-0.815,0.579,"Freefall"],[0.881,86.171,24.107,-24.87,2.195,-12.983,33.38,9.35,-0.811,0.585,"Freefall"],[0.916,85.738,25.097,-24.558,2.195,-12.98,26.84,9.355,-0.811,0.585,"Freefall"],[0.95,85.252,25.95,-24.207,2.202,-12.924,19.482,9.433,-0.807,0.59,"Freefall"],[0.986,84.821,26.477,-23.892,2.209,-12.914,12.942,9.446,-0.807,0.59,"Freefall"],[1.027,84.287,26.829,-23.492,2.223,-12.724,4.767,9.701,-0.795,0.607,"Freefall"],[1.061,83.867,26.865,-23.165,2.251,-12.534,-1.773,9.944,-0.782,0.624,"Freefall"],[1.096,83.404,26.646,-22.782,2.292,-12.166,-9.13,10.391,-0.759,0.651,"Freefall"],[1.133,83.01,26.219,-22.423,2.355,-11.541,-15.67,11.08,-0.717,0.697,"Freefall"],[1.173,82.551,25.378,-21.94,2.445,-10.543,-23.845,12.035,-0.656,0.754,"Freefall"],[1.209,82.187,24.331,-21.463,2.57,-9.135,-31.203,13.135,-0.568,0.823,"Freefall"],[1.249,81.887,23.007,-20.945,2.69,-7.357,-38.56,14.207,-0.454,0.891,"Freefall"],[1.284,81.661,22.234,-20.461,2.74,-6.507,19.044,14.617,-0.404,0.915,"Landed"],[1.318,81.438,22.953,-19.905,2.803,-5.472,12.055,15.035,-0.339,0.941,"Landed"],[1.352,81.271,23.174,-19.398,2.845,-4.706,3.703,15.292,-0.293,0.956,"Running"],[1.386,81.117,23.24,-18.888,2.852,-4.576,1.101,15.332,-0.286,0.958,"Running"],[1.424,80.945,23.223,-18.313,2.852,-4.576,-1.365,15.332,-0.286,0.958,"Running"],[1.458,80.793,23.188,-17.802,2.852,-4.576,-0.666,15.332,-0.286,0.958,"Running"],[1.494,80.621,23.119,-17.227,2.852,-4.576,-0.173,15.332,-0.286,0.958,"Running"],[1.533,80.449,23.096,-16.652,2.852,-4.576,-0.014,15.332,-0.286,0.958,"Running"],[1.569,80.278,23.101,-16.077,2.852,-4.576,0.111,15.332,-0.286,0.958,"Running"],[1.603,80.106,23.103,-15.502,2.852,-4.576,0.03,15.332,-0.286,0.958,"Running"],[1.638,79.954,23.104,-14.991,2.852,-4.576,0.009,15.332,-0.286,0.958,"Running"],[1.673,79.801,23.104,-14.48,2.852,-4.576,0.003,15.332,-0.286,0.958,"Running"],[1.707,79.631,23.104,-13.904,2.866,-4.471,0.001,15.363,-0.279,0.96,"Running"],[1.741,79.507,23.106,-13.455,2.886,-4.152,0.414,15.452,-0.259,0.966,"Running"],[1.777,79.36,23.14,-12.873,2.907,-3.731,1.044,15.559,-0.232,0.973,"Running"],[1.819,79.216,23.189,-12.222,2.949,-3.186,1.318,15.679,-0.198,0.98,"Running"],[1.853,79.119,23.228,-11.698,2.977,-2.735,1.288,15.764,-0.171,0.985,"Running"],[1.888,79.027,23.258,-11.105,3.005,-2.21,0.441,15.846,-0.136,0.991,"Running"],[1.922,78.961,23.266,-10.576,3.04,-1.756,0.133,15.903,-0.108,0.994,"Running"],[1.956,78.91,23.269,-10.045,3.061,-1.311,0.039,15.946,-0.081,0.997,"Running"],[1.993,78.87,23.269,-9.446,3.096,-0.861,0.01,15.977,-0.053,0.999,"Running"],[2.027,78.851,23.27,-8.913,3.131,-0.308,0.003,15.997,-0.018,1,"Running"],[2.063,78.85,23.27,-8.38,-3.117,0.22,0.001,15.998,0.017,1,"Running"],[2.097,78.871,23.27,-7.78,-3.083,0.81,0,15.979,0.052,0.999,"Running"],[2.132,78.909,23.27,-7.248,-3.048,1.37,0,15.941,0.087,0.996,"Running"],[2.166,78.965,23.49,-6.718,-3.006,1.91,53,15.885,0.128,0.992,"Jumping"],[2.2,79.054,25.325,-6.125,-2.964,2.794,45.642,15.754,0.177,0.984,"Freefall"],[2.236,79.155,26.723,-5.601,-2.936,3.151,39.102,15.687,0.197,0.98,"Freefall"],[2.27,79.266,27.904,-5.079,-2.915,3.444,32.562,15.625,0.218,0.976,"Freefall"],[2.304,79.404,28.972,-4.495,-2.894,3.809,25.205,15.54,0.238,0.971,"Freefall"],[2.34,79.539,29.69,-3.98,-2.873,4.135,18.665,15.456,0.259,0.966,"Freefall"],[2.374,79.683,30.189,-3.466,-2.852,4.519,12.125,15.348,0.285,0.958,"Freefall"],[2.408,79.86,30.491,-2.893,-2.831,4.871,4.767,15.241,0.305,0.952,"Freefall"],[2.443,80.029,30.527,-2.387,-2.81,5.198,-1.773,15.132,0.325,0.946,"Freefall"],[2.478,80.208,30.345,-1.885,-2.789,5.513,-8.313,15.02,0.345,0.939,"Freefall"],[2.513,80.394,29.945,-1.385,-2.782,5.624,-14.853,14.979,0.352,0.936,"Freefall"],[2.554,80.652,29.04,-0.698,-2.782,5.625,-23.845,14.979,0.352,0.936,"Freefall"],[2.589,80.84,28.122,-0.199,-2.782,5.625,-30.385,14.979,0.352,0.936,"Freefall"],[2.624,81.027,26.987,0.3,-2.782,5.625,-36.925,14.979,0.352,0.936,"Freefall"],[2.658,81.238,25.449,0.862,-2.782,5.625,-44.283,14.979,0.352,0.936,"Freefall"],[2.694,81.426,24.361,1.361,-2.782,5.625,-2.551,14.979,0.352,0.936,"Landed"],[2.728,81.639,24.354,1.922,-2.775,5.729,0,14.939,0.358,0.934,"Landed"],[2.763,81.83,24.092,2.42,-2.775,5.729,-10.969,14.939,0.358,0.934,"Running"],[2.798,82.021,23.603,2.918,-2.775,5.729,-17.509,14.939,0.358,0.934,"Running"],[2.833,82.212,23.41,3.416,-2.775,5.729,0.932,14.939,0.358,0.934,"Running"],[2.867,82.403,23.437,3.914,-2.775,5.729,0.543,14.939,0.358,0.934,"Running"],[2.9,82.618,23.447,4.474,-2.775,5.729,0.144,14.939,0.358,0.934,"Running"],[2.936,82.809,23.45,4.972,-2.775,5.729,0.019,14.939,0.358,0.934,"Running"],[2.971,83.004,23.45,5.468,-2.747,6,0,14.832,0.378,0.926,"Running"],[3.005,83.238,23.435,6.021,-2.72,6.431,-0.092,14.65,0.403,0.915,"Running"],[3.041,83.459,23.632,6.506,-2.699,6.655,53,14.55,0.422,0.906,"Jumping"],[3.076,83.717,25.466,7.048,-2.692,6.958,45.642,14.408,0.435,0.9,"Freefall"],[3.11,83.95,26.865,7.528,-2.678,7.054,39.102,14.361,0.441,0.897,"Freefall"],[3.144,84.19,28.046,8.004,-2.671,7.254,32.562,14.261,0.454,0.891,"Freefall"],[3.179,84.465,29.114,8.537,-2.657,7.444,25.205,14.163,0.466,0.885,"Freefall"],[3.213,84.717,29.831,9.007,-2.636,7.641,18.665,14.058,0.478,0.878,"Freefall"],[3.25,84.979,30.331,9.472,-2.622,7.942,12.125,13.89,0.497,0.868,"Freefall"],[3.285,85.277,30.632,9.993,-2.622,7.947,4.767,13.887,0.497,0.868,"Freefall"],[3.319,85.544,30.669,10.454,-2.601,8.134,-1.773,13.778,0.509,0.861,"Freefall"],[3.353,85.82,30.487,10.911,-2.58,8.386,-8.313,13.626,0.527,0.85,"Freefall"],[3.388,86.105,30.087,11.361,-2.573,8.614,-14.853,13.483,0.538,0.843,"Freefall"],[3.424,86.431,29.377,11.865,-2.552,8.859,-22.21,13.323,0.556,0.831,"Freefall"],[3.458,86.734,28.514,12.304,-2.503,9.258,-28.75,13.05,0.579,0.815,"Freefall"],[3.492,87.095,27.283,12.783,-2.476,9.796,-36.108,12.65,0.613,0.79,"Freefall"],[3.526,87.427,25.956,13.201,-2.455,10.052,-42.648,12.448,0.629,0.777,"Freefall"],[3.562,87.769,24.412,13.609,-2.426,10.403,-49.188,12.156,0.651,0.759,"Freefall"],[3.595,88.12,22.95,14.011,-2.419,10.576,-11.352,12.006,0.661,0.75,"Landed"],[3.631,88.517,23.133,14.461,-2.419,10.577,5.083,12.005,0.661,0.75,"Running"],[3.665,88.87,23.23,14.861,-2.419,10.577,1.65,12.005,0.661,0.75,"Running"],[3.701,89.222,23.23,15.261,-2.419,10.577,-2.367,12.005,0.661,0.75,"Running"],[3.735,89.619,23.173,15.712,-2.419,10.577,-2.24,12.005,0.661,0.75,"Running"],[3.771,90.016,23.13,16.162,-2.419,10.577,-1.136,12.005,0.661,0.75,"Running"],[3.805,90.368,23.092,16.562,-2.426,10.577,0.09,12.005,0.661,0.75,"Running"],[3.84,90.718,23.101,16.964,-2.426,10.493,0.215,12.079,0.656,0.755,"Running"],[3.875,91.112,23.105,17.417,-2.426,10.493,0.059,12.079,0.656,0.755,"Running"],[3.91,91.462,24.8,17.82,-2.426,10.493,48.095,12.079,0.656,0.755,"Freefall"],[3.949,91.855,26.451,18.273,-2.426,10.493,40.737,12.079,0.656,0.755,"Freefall"],[3.984,92.249,27.825,18.726,-2.426,10.493,33.38,12.079,0.656,0.755,"Freefall"],[4.019,92.598,28.815,19.128,-2.426,10.493,26.84,12.079,0.656,0.755,"Freefall"],[4.053,92.997,29.668,19.577,-2.399,10.803,19.482,11.802,0.677,0.736,"Freefall"],[4.089,93.366,30.195,19.962,-2.336,11.357,12.942,11.269,0.712,0.702,"Freefall"],[4.124,93.759,30.504,20.323,-2.28,12.035,6.402,10.543,0.754,0.656,"Freefall"],[4.16,94.22,30.591,20.706,-2.231,12.548,-0.955,9.926,0.786,0.619,"Freefall"],[4.195,94.647,30.436,21.026,-2.196,12.945,-7.495,9.403,0.811,0.585,"Freefall"],[4.237,95.189,29.937,21.414,-2.189,13.039,-15.67,9.273,0.815,0.58,"Freefall"],[4.278,95.732,29.096,21.8,-2.189,13.039,-23.845,9.273,0.815,0.58,"Freefall"],[4.312,96.167,28.179,22.109,-2.189,13.039,-30.385,9.273,0.815,0.58,"Freefall"],[4.347,96.597,27.043,22.425,-2.244,12.695,-36.925,9.737,0.79,0.613,"Freefall"],[4.381,97.057,25.505,22.81,-2.307,11.954,-44.283,10.634,0.745,0.667,"Freefall"],[4.416,97.447,24.181,23.174,-2.35,11.501,-10.185,11.123,0.717,0.697,"Landed"],[4.451,97.869,24.352,23.6,-2.391,11.084,4.695,11.539,0.692,0.722,"Running"],[4.492,98.318,24.452,24.092,-2.419,10.591,1.128,11.993,0.661,0.75,"Running"],[4.526,98.667,24.472,24.496,-2.44,10.336,0.336,12.213,0.645,0.764,"Running"],[4.561,99.007,24.478,24.907,-2.468,10.078,0.1,12.427,0.629,0.777,"Running"],[4.595,99.335,24.48,25.327,-2.496,9.72,0.03,12.709,0.607,0.795,"Running"],[4.63,99.69,24.48,25.811,-2.524,9.36,0.008,12.976,0.585,0.811,"Running"],[4.666,99.996,24.48,26.248,-2.538,9.082,0.002,13.172,0.568,0.823,"Running"],[4.701,100.336,24.48,26.742,-2.538,9.081,0.001,13.173,0.568,0.823,"Running"],[4.742,100.677,24.48,27.236,-2.538,9.081,0,13.173,0.568,0.823,"Running"],[4.777,101.018,24.48,27.73,-2.538,9.081,0,13.173,0.568,0.823,"Running"],[4.812,101.32,25.133,28.169,-2.538,9.081,51.365,13.173,0.568,0.823,"Jumping"],[4.847,101.661,26.906,28.663,-2.538,9.081,44.007,13.173,0.568,0.823,"Freefall"],[4.881,101.964,28.25,29.102,-2.538,9.081,37.467,13.173,0.568,0.823,"Freefall"],[4.916,102.266,29.376,29.541,-2.538,9.081,30.927,13.173,0.568,0.823,"Freefall"],[4.951,102.607,30.383,30.035,-2.531,9.081,23.57,13.173,0.568,0.823,"Freefall"],[4.991,102.951,31.113,30.527,-2.524,9.23,16.212,13.069,0.579,0.815,"Freefall"],[5.027,103.298,31.568,31.016,-2.524,9.264,8.855,13.045,0.579,0.815,"Freefall"],[5.061,103.607,31.74,31.451,-2.524,9.264,2.315,13.045,0.579,0.815,"Freefall"],[5.096,103.916,31.695,31.886,-2.524,9.264,-4.225,13.045,0.579,0.815,"Freefall"],[5.132,104.263,31.383,32.375,-2.524,9.264,-11.583,13.045,0.579,0.815,"Freefall"],[5.168,104.572,30.875,32.81,-2.524,9.264,-18.123,13.045,0.579,0.815,"Freefall"],[5.208,104.997,29.819,33.407,-2.517,9.342,-27.115,12.989,0.585,0.811,"Freefall"],[5.242,105.273,28.933,33.783,-2.476,9.586,-32.838,12.81,0.602,0.799,"Freefall"],[5.276,105.653,27.548,34.248,-2.406,10.538,-40.195,12.038,0.661,0.75,"Freefall"],[5.311,106.029,26.086,34.625,-2.268,11.927,-46.735,10.662,0.75,0.662,"Freefall"],[5.346,106.514,24.18,34.977,-2.066,13.661,-54.093,8.325,0.857,0.515,"Freefall"],[5.381,107.001,22.254,35.191,-1.85,15.124,-60.633,5.213,0.948,0.319,"Freefall"],[5.415,107.506,21.005,35.296,-1.637,15.345,1.8,1.818,0.994,0.108,"Landed"],[5.449,108.085,21.173,35.298,-1.463,15.42,2.808,-1.132,0.997,-0.08,"Running"],[5.484,108.594,21.149,35.216,-1.344,15.155,-3.578,-3.203,0.977,-0.211,"Running"],[5.52,109.093,20.907,35.084,-1.267,14.864,-10.118,-4.444,0.956,-0.292,"Running"],[5.556,109.656,22.287,34.905,-1.254,15.2,48.095,-4.985,0.95,-0.312,"Freefall"],[5.59,110.162,23.767,34.737,-1.247,15.166,41.555,-5.098,0.948,-0.319,"Freefall"],[5.63,110.794,25.311,34.525,-1.246,15.166,33.38,-5.098,0.948,-0.319,"Freefall"],[5.663,111.299,26.301,34.353,-1.226,15.1,26.84,-5.289,0.943,-0.332,"Freefall"],[5.699,111.8,27.073,34.169,-1.198,14.956,20.3,-5.684,0.934,-0.358,"Freefall"],[5.735,112.357,27.681,33.946,-1.163,14.775,12.942,-6.139,0.923,-0.384,"Freefall"],[5.77,112.845,27.99,33.731,-1.135,14.568,6.402,-6.617,0.909,-0.416,"Freefall"],[5.805,113.387,28.077,33.474,-1.107,14.367,-0.955,-7.043,0.897,-0.441,"Freefall"],[5.839,113.862,27.922,33.231,-1.086,14.166,-7.495,-7.438,0.885,-0.466,"Freefall"],[5.873,114.331,27.55,32.976,-1.051,13.953,-14.035,-7.83,0.871,-0.491,"Freefall"],[5.908,114.849,26.87,32.675,-1.03,13.776,-21.393,-8.138,0.861,-0.509,"Freefall"],[5.942,115.304,26.035,32.396,-1.009,13.551,-27.933,-8.506,0.846,-0.533,"Freefall"],[5.977,115.754,24.981,32.109,-0.995,13.482,-34.472,-8.616,0.843,-0.538,"Freefall"],[6.013,116.201,23.709,31.818,-0.981,13.364,-41.013,-8.798,0.835,-0.55,"Freefall"],[6.048,116.696,22.018,31.481,-0.954,13.12,-48.37,-9.158,0.819,-0.573,"Freefall"],[6.09,117.234,19.815,31.086,-0.919,12.726,-56.545,-9.698,0.795,-0.607,"Freefall"],[6.124,117.654,18.644,30.758,-0.883,12.424,1.847,-10.081,0.773,-0.634,"Landed"],[6.158,118.063,18.831,30.415,-0.856,12.156,4.371,-10.403,0.759,-0.651,"Running"],[6.193,118.511,18.917,30.017,-0.828,11.858,1.197,-10.741,0.741,-0.671,"Running"],[6.227,118.9,18.939,29.651,-0.793,11.49,0.356,-11.135,0.717,-0.697,"Running"],[6.263,119.322,18.868,29.225,-0.758,11.092,-2.348,-11.531,0.692,-0.722,"Running"],[6.299,119.688,18.843,28.837,-0.744,10.92,-2.274,-11.694,0.682,-0.731,"Running"],[6.34,120.135,18.736,28.343,-0.709,10.525,-0.759,-12.051,0.656,-0.754,"Running"],[6.373,120.479,18.772,27.936,-0.681,10.177,1.707,-12.346,0.635,-0.773,"Running"],[6.407,120.811,18.821,27.518,-0.639,9.761,1.542,-12.678,0.608,-0.794,"Running"],[6.442,121.163,18.871,27.032,-0.59,9.113,1.269,-13.151,0.568,-0.823,"Running"],[6.479,121.451,18.913,26.583,-0.534,8.324,1.123,-13.664,0.515,-0.857,"Running"],[6.514,121.743,18.936,26.059,-0.458,7.304,0.318,-14.235,0.454,-0.891,"Running"],[6.554,121.987,18.942,25.511,-0.36,5.934,0.081,-14.858,0.365,-0.931,"Running"],[6.589,122.186,18.944,24.945,-0.304,4.917,0.021,-15.226,0.306,-0.952,"Running"],[6.624,122.338,19.603,24.434,-0.269,4.489,52.182,-15.357,0.266,-0.964,"Jumping"],[6.659,122.488,21.407,23.853,-0.221,3.638,44.825,-15.581,0.225,-0.974,"Freefall"],[6.694,122.591,22.778,23.33,-0.172,2.757,38.285,-15.761,0.171,-0.985,"Freefall"],[6.734,122.696,24.186,22.672,-0.144,2.399,30.11,-15.819,0.15,-0.989,"Freefall"],[6.769,122.769,25.067,22.144,-0.123,1.987,23.57,-15.876,0.122,-0.993,"Freefall"],[6.802,122.832,25.73,21.614,-0.109,1.845,17.03,-15.893,0.115,-0.993,"Freefall"],[6.839,122.896,26.216,21.017,-0.095,1.628,9.672,-15.917,0.101,-0.995,"Freefall"],[6.874,122.942,26.415,20.486,-0.067,1.155,3.132,-15.958,0.067,-0.998,"Freefall"],[6.909,122.975,26.397,19.954,-0.06,0.954,-3.408,-15.972,0.06,-0.998,"Freefall"],[6.944,123.011,26.116,19.355,-0.06,0.954,-10.765,-15.972,0.06,-0.998,"Freefall"],[6.985,123.051,25.48,18.689,-0.06,0.954,-18.94,-15.972,0.06,-0.998,"Freefall"],[7.021,123.083,24.726,18.157,-0.06,0.954,-25.48,-15.972,0.06,-0.998,"Freefall"],[7.056,123.118,23.618,17.558,-0.066,0.954,-32.838,-15.972,0.06,-0.998,"Freefall"],[7.091,123.155,22.4,17.026,-0.08,1.241,-39.378,-15.952,0.081,-0.997,"Freefall"],[7.13,123.213,22.479,16.362,-0.102,1.51,15.646,-15.929,0.094,-0.996,"Landed"],[7.165,123.27,22.812,15.832,-0.122,1.837,6.061,-15.894,0.115,-0.993,"Running"],[7.198,123.341,22.959,15.303,-0.157,2.374,3.189,-15.823,0.15,-0.989,"Running"],[7.234,123.443,23.026,14.712,-0.206,3.037,0.963,-15.709,0.191,-0.982,"Running"],[7.271,123.556,23.044,14.191,-0.227,3.557,0.289,-15.599,0.225,-0.974,"Running"],[7.305,123.697,23.049,13.607,-0.248,3.914,0.074,-15.514,0.246,-0.969,"Running"],[7.34,123.832,23.051,13.091,-0.262,4.131,0.022,-15.458,0.259,-0.966,"Running"],[7.381,124.007,23.051,12.448,-0.276,4.345,0.005,-15.399,0.273,-0.962,"Running"],[7.414,124.157,23.051,11.936,-0.304,4.66,0,-15.3,0.293,-0.956,"Running"],[7.452,124.317,23.022,11.422,-0.431,3.288,-0.303,-9.762,0.313,-0.95,"Running"],[7.486,124.244,23.463,11.338,-0.458,0.418,52.183,-9.393,0.346,-0.938,"Jumping"],[7.521,124.175,25.012,11.289,-0.409,0.469,42.81,-6.536,0.391,-0.92,"Freefall"],[7.555,124.254,26.464,10.956,-0.444,3.753,35.452,-10.772,0.429,-0.903,"Freefall"],[7.59,124.438,27.523,10.53,-0.458,6.88,28.912,-14.165,0.442,-0.897,"Freefall"],[7.624,124.679,28.364,10.055,-0.478,7.361,22.372,-14.206,0.46,-0.888,"Freefall"],[7.658,124.926,28.987,9.583,-0.486,7.466,15.832,-14.151,0.467,-0.884,"Freefall"],[7.693,125.21,29.427,9.054,-0.506,7.661,8.475,-14.047,0.479,-0.878,"Freefall"],[7.728,125.474,29.587,8.59,-0.534,8.047,1.935,-13.829,0.503,-0.864,"Freefall"],[7.761,125.783,29.507,8.076,-0.548,8.339,-5.423,-13.655,0.521,-0.853,"Freefall"],[7.796,126.061,29.203,7.621,-0.548,8.341,-11.963,-13.654,0.521,-0.853,"Freefall"],[7.832,126.339,28.682,7.166,-0.548,8.341,-18.503,-13.654,0.521,-0.853,"Freefall"],[7.867,126.652,27.835,6.654,-0.548,8.341,-25.86,-13.654,0.521,-0.853,"Freefall"],[7.903,126.93,26.85,6.199,-0.548,8.341,-32.4,-13.654,0.521,-0.853,"Landed"],[7.937,127.208,26.466,5.744,-0.548,8.341,2.745,-13.654,0.521,-0.853,"Running"],[7.971,127.52,26.554,5.232,-0.548,8.341,1.427,-13.654,0.521,-0.853,"Running"],[8.008,127.798,26.58,4.776,-0.548,8.341,0.436,-13.654,0.521,-0.853,"Running"],[8.048,128.146,26.589,4.208,-0.548,8.341,0.096,-13.654,0.521,-0.853,"Running"],[8.081,128.424,27.242,3.752,-0.548,8.341,51.365,-13.654,0.521,-0.853,"Jumping"],[8.116,128.737,29.015,3.24,-0.548,8.341,44.007,-13.654,0.521,-0.853,"Freefall"],[8.151,129.015,30.359,2.785,-0.548,8.341,37.467,-13.654,0.521,-0.853,"Freefall"],[8.186,129.296,31.486,2.332,-0.562,8.517,30.927,-13.545,0.533,-0.846,"Freefall"],[8.221,129.618,32.492,1.826,-0.569,8.624,23.57,-13.477,0.539,-0.842,"Freefall"],[8.257,129.907,33.155,1.377,-0.583,8.718,17.03,-13.416,0.545,-0.838,"Freefall"],[8.292,130.201,33.6,0.932,-0.59,8.87,10.49,-13.316,0.557,-0.831,"Freefall"],[8.325,130.497,33.827,0.489,-0.59,8.905,3.95,-13.293,0.557,-0.831,"Freefall"],[8.36,130.831,33.822,-0.009,-0.59,8.905,-3.408,-13.293,0.557,-0.831,"Freefall"],[8.395,131.128,33.586,-0.452,-0.59,8.905,-9.948,-13.293,0.557,-0.831,"Freefall"],[8.429,131.462,33.06,-0.951,-0.59,8.905,-17.305,-13.293,0.557,-0.831,"Freefall"],[8.463,131.761,32.36,-1.393,-0.604,9.072,-23.845,-13.179,0.568,-0.823,"Freefall"],[8.497,132.067,31.443,-1.83,-0.625,9.268,-30.385,-13.043,0.58,-0.815,"Freefall"],[8.533,132.383,30.307,-2.259,-0.66,9.683,-36.925,-12.737,0.608,-0.794,"Freefall"],[8.567,132.756,28.769,-2.729,-0.688,10.071,-44.283,-12.433,0.63,-0.777,"Freefall"],[8.602,133.1,27.171,-3.137,-0.729,10.556,-50.823,-12.024,0.662,-0.75,"Freefall"],[8.638,133.51,25.111,-3.575,-0.785,11.154,-58.18,-11.471,0.697,-0.717,"Freefall"],[8.673,133.892,23.05,-3.947,-0.827,11.678,-64.72,-10.937,0.732,-0.682,"Landed"],[8.708,134.339,22.329,-4.347,-0.863,12.068,6.168,-10.505,0.755,-0.656,"Landed"],[8.747,134.798,22.491,-4.733,-0.89,12.356,2.472,-10.165,0.773,-0.634,"Running"],[8.783,135.215,22.535,-5.066,-0.918,12.616,0.749,-9.841,0.79,-0.613,"Running"],[8.818,135.693,23.816,-5.428,-0.939,12.837,48.912,-9.55,0.803,-0.596,"Freefall"],[8.854,136.18,25.497,-5.779,-0.967,13.099,41.555,-9.188,0.819,-0.573,"Freefall"],[8.895,136.679,26.902,-6.112,-1.009,13.455,34.197,-8.657,0.843,-0.539,"Freefall"],[8.931,137.188,28.031,-6.43,-1.03,13.651,26.84,-8.346,0.854,-0.521,"Freefall"],[8.965,137.646,28.803,-6.702,-1.044,13.809,20.3,-8.081,0.864,-0.503,"Freefall"],[9.008,138.225,29.462,-7.034,-1.058,13.939,12.125,-7.855,0.871,-0.491,"Freefall"],[9.041,138.69,29.743,-7.294,-1.065,13.994,5.585,-7.758,0.875,-0.485,"Freefall"],[9.075,139.215,29.8,-7.585,-1.072,13.996,-1.773,-7.752,0.875,-0.485,"Freefall"],[9.109,139.684,29.618,-7.839,-1.092,14.146,-8.313,-7.477,0.885,-0.466,"Freefall"],[9.145,140.159,29.218,-8.081,-1.114,14.337,-14.853,-7.103,0.897,-0.441,"Freefall"],[9.178,140.639,28.6,-8.314,-1.121,14.407,-21.393,-6.959,0.9,-0.435,"Freefall"],[9.213,141.179,27.645,-8.575,-1.128,14.407,-28.75,-6.959,0.9,-0.435,"Freefall"],[9.251,141.723,26.414,-8.829,-1.142,14.549,-36.108,-6.658,0.909,-0.416,"Freefall"],[9.285,142.208,25.087,-9.05,-1.142,14.55,-42.648,-6.656,0.909,-0.416,"Freefall"],[9.319,142.693,23.64,-9.272,-1.142,14.55,-25.965,-6.656,0.909,-0.416,"Landed"],[9.353,143.178,23.639,-9.494,-1.142,14.55,3.325,-6.656,0.909,-0.416,"Running"],[9.388,143.723,23.706,-9.744,-1.142,14.55,1.127,-6.656,0.909,-0.416,"Running"],[9.422,144.208,25.401,-9.966,-1.142,14.55,48.095,-6.656,0.909,-0.416,"Freefall"],[9.456,144.693,26.881,-10.188,-1.142,14.55,41.555,-6.656,0.909,-0.416,"Freefall"],[9.491,145.239,28.286,-10.437,-1.142,14.55,34.197,-6.656,0.909,-0.416,"Freefall"],[9.525,145.724,29.304,-10.659,-1.142,14.55,27.657,-6.656,0.909,-0.416,"Freefall"],[9.561,146.209,30.103,-10.881,-1.135,14.55,21.117,-6.656,0.909,-0.416,"Freefall"],[9.596,146.692,30.684,-11.106,-1.121,14.473,14.577,-6.82,0.903,-0.429,"Freefall"],[9.631,147.232,31.078,-11.369,-1.107,14.316,7.22,-7.145,0.894,-0.447,"Freefall"],[9.666,147.707,31.196,-11.61,-1.093,14.259,0.68,-7.259,0.891,-0.454,"Freefall"],[9.702,148.24,31.068,-11.887,-1.086,14.158,-6.678,-7.452,0.885,-0.466,"Freefall"],[9.741,148.771,30.664,-12.166,-1.079,14.156,-14.035,-7.458,0.885,-0.466,"Freefall"],[9.777,149.3,29.985,-12.45,-1.079,14.103,-21.393,-7.556,0.881,-0.472,"Freefall"],[9.811,149.769,29.149,-12.703,-1.065,14.051,-27.933,-7.654,0.878,-0.478,"Freefall"],[9.845,150.234,28.095,-12.963,-1.044,13.908,-34.473,-7.91,0.868,-0.497,"Freefall"],[9.88,150.752,26.649,-13.267,-1.03,13.775,-41.83,-8.14,0.861,-0.509,"Freefall"],[9.921,151.319,24.719,-13.617,-0.989,13.44,-50.005,-8.681,0.839,-0.544,"Freefall"],[9.956,151.763,23.454,-13.913,-0.981,13.299,-2.322,-8.896,0.831,-0.556,"Landed"],[9.991,152.206,23.641,-14.209,-0.981,13.299,4.99,-8.896,0.831,-0.556,"Running"],[10.027,152.705,23.742,-14.543,-0.981,13.299,1.396,-8.896,0.831,-0.556,"Running"],[10.063,153.148,23.767,-14.839,-0.981,13.299,0.416,-8.896,0.831,-0.556,"Running"],[10.098,153.647,23.775,-15.173,-0.981,13.299,0.106,-8.896,0.831,-0.556,"Running"],[10.138,154.145,23.777,-15.507,-0.981,13.299,0.027,-8.896,0.831,-0.556,"Running"],[10.172,154.644,23.777,-15.84,-0.981,13.299,0.007,-8.896,0.831,-0.556,"Running"],[10.205,155.087,23.777,-16.137,-0.981,13.299,0.002,-8.896,0.831,-0.556,"Running"],[10.242,155.53,23.777,-16.433,-0.981,13.299,0.001,-8.896,0.831,-0.556,"Running"],[10.276,156.029,23.777,-16.767,-0.981,13.299,0,-8.896,0.831,-0.556,"Running"],[10.312,156.472,23.777,-17.064,-0.981,13.299,0,-8.896,0.831,-0.556,"Running"],[10.346,156.971,23.777,-17.397,-0.981,13.299,0,-8.896,0.831,-0.556,"Running"],[10.382,157.413,23.777,-17.695,-0.967,13.185,0,-9.063,0.823,-0.568,"Running"],[10.416,157.849,23.777,-18.003,-0.932,12.943,0,-9.406,0.807,-0.59,"Running"],[10.451,158.273,23.777,-18.327,-0.897,12.582,0,-9.884,0.786,-0.618,"Running"],[10.485,158.741,23.777,-18.701,-0.89,12.441,0,-10.061,0.777,-0.629,"Running"],[10.519,159.156,23.777,-19.037,-0.89,12.438,0,-10.065,0.777,-0.629,"Running"],[10.554,159.57,24.847,-19.372,-0.89,12.438,49.73,-10.065,0.777,-0.629,"Freefall"],[10.588,160.037,26.559,-19.75,-0.89,12.438,42.372,-10.065,0.777,-0.629,"Freefall"],[10.622,160.451,27.849,-20.085,-0.89,12.438,35.832,-10.065,0.777,-0.629,"Freefall"],[10.658,160.866,28.921,-20.421,-0.89,12.438,29.292,-10.065,0.777,-0.629,"Freefall"],[10.692,161.331,29.866,-20.8,-0.883,12.368,21.935,-10.151,0.773,-0.634,"Freefall"],[10.729,161.795,30.535,-21.181,-0.883,12.367,14.577,-10.152,0.773,-0.634,"Freefall"],[10.764,162.207,30.898,-21.519,-0.883,12.367,8.037,-10.152,0.773,-0.634,"Freefall"],[10.799,162.619,31.044,-21.857,-0.883,12.367,1.497,-10.152,0.773,-0.634,"Freefall"],[10.838,163.131,30.919,-22.285,-0.856,12.162,-6.678,-10.396,0.759,-0.651,"Freefall"],[10.873,163.53,30.574,-22.638,-0.835,11.868,-13.218,-10.73,0.741,-0.671,"Freefall"],[10.908,163.925,30.01,-22.996,-0.835,11.856,-19.758,-10.744,0.741,-0.671,"Freefall"],[10.945,164.37,29.116,-23.399,-0.835,11.856,-27.115,-10.744,0.741,-0.671,"Freefall"],[10.987,164.864,27.799,-23.847,-0.835,11.856,-35.29,-10.744,0.741,-0.671,"Freefall"],[11.02,165.259,26.5,-24.205,-0.841,11.903,-41.83,-10.692,0.746,-0.666,"Freefall"],[11.061,165.761,24.57,-24.645,-0.862,12.078,-50.005,-10.494,0.755,-0.656,"Freefall"],[11.094,166.167,22.78,-24.99,-0.876,12.285,-56.545,-10.251,0.768,-0.64,"Freefall"],[11.13,166.631,20.507,-25.37,-0.897,12.434,-63.903,-10.07,0.777,-0.629,"Freefall"],[11.167,167.05,18.621,-25.7,-0.932,12.727,-16.085,-9.696,0.799,-0.602,"Landed"],[11.201,167.536,18.8,-26.052,-0.967,13.098,5.588,-9.188,0.819,-0.573,"Running"],[11.242,168.032,20.492,-26.389,-0.988,13.298,47.277,-8.898,0.831,-0.556,"Freefall"],[11.276,168.535,22.112,-26.717,-1.002,13.473,39.92,-8.63,0.843,-0.539,"Freefall"],[11.31,168.986,23.32,-27.002,-1.016,13.592,33.38,-8.441,0.85,-0.527,"Freefall"],[11.347,169.5,24.418,-27.311,-1.051,13.822,26.022,-8.06,0.864,-0.503,"Freefall"],[11.381,169.967,25.163,-27.568,-1.079,14.1,19.482,-7.562,0.881,-0.472,"Freefall"],[11.416,170.439,25.69,-27.816,-1.1,14.236,12.942,-7.302,0.891,-0.454,"Freefall"],[11.449,170.917,25.999,-28.052,-1.148,14.48,6.402,-6.807,0.906,-0.422,"Freefall"],[11.484,171.467,26.085,-28.293,-1.176,14.727,-0.955,-6.253,0.921,-0.39,"Freefall"],[11.521,171.961,25.931,-28.493,-1.218,14.921,-7.495,-5.775,0.934,-0.358,"Freefall"],[11.555,172.527,25.497,-28.692,-1.26,15.194,-14.853,-5.012,0.95,-0.312,"Freefall"],[11.59,173.037,24.879,-28.848,-1.302,15.386,-21.393,-4.388,0.962,-0.272,"Freefall"],[11.623,173.554,24.043,-28.98,-1.371,15.605,-27.933,-3.53,0.976,-0.218,"Freefall"],[11.657,174.079,22.989,-29.075,-1.441,15.822,-34.473,-2.374,0.99,-0.142,"Freefall"],[11.693,174.675,21.543,-29.136,-1.531,15.967,-41.83,-1.01,0.998,-0.059,"Freefall"],[11.727,175.208,20.026,-29.137,-1.643,15.985,-48.37,0.663,0.999,0.046,"Freefall"],[11.761,175.728,19.488,-29.09,-1.7,15.397,-0.139,1.76,0.993,0.115,"Landed"],[11.796,176.302,19.388,-28.998,-1.791,15.224,-7.699,3.022,0.98,0.198,"Running"],[11.832,176.804,19.008,-28.871,-1.882,14.942,-14.239,4.317,0.958,0.286,"Running"],[11.868,177.355,19.039,-28.678,-1.966,14.535,3.552,5.648,0.931,0.365,"Running"],[11.903,177.831,19.155,-28.467,-2.063,14.124,3.425,6.691,0.897,0.442,"Running"],[11.937,178.293,20.474,-28.22,-2.202,13.254,49.73,8.882,0.819,0.574,"Freefall"],[11.972,178.713,22.009,-27.892,-2.293,12.212,43.19,10.337,0.759,0.651,"Freefall"],[12.006,179.156,23.476,-27.487,-2.349,11.558,35.832,11.064,0.722,0.692,"Freefall"],[12.04,179.529,24.548,-27.106,-2.391,11.004,29.292,11.615,0.687,0.727,"Freefall"],[12.074,179.889,25.401,-26.713,-2.412,10.693,22.752,11.902,0.666,0.746,"Freefall"],[12.116,180.365,26.219,-26.155,-2.495,10.016,13.76,12.477,0.624,0.782,"Freefall"],[12.151,180.675,26.555,-25.721,-2.552,8.926,7.22,13.279,0.556,0.831,"Freefall"],[12.187,180.966,26.673,-25.274,-2.587,8.558,0.68,13.519,0.533,0.846,"Freefall"],[12.221,181.246,26.573,-24.82,-2.594,8.337,-5.86,13.656,0.521,0.854,"Freefall"],[12.255,181.558,26.2,-24.308,-2.594,8.332,-13.218,13.659,0.521,0.854,"Freefall"],[12.289,181.836,25.637,-23.853,-2.594,8.332,-19.758,13.659,0.521,0.854,"Freefall"],[12.324,182.109,24.856,-23.395,-2.622,8.05,-26.298,13.827,0.503,0.864,"Freefall"],[12.359,182.393,23.717,-22.866,-2.72,7.009,-33.655,14.382,0.435,0.9,"Landed"],[12.394,182.588,23.707,-22.371,-2.866,4.881,4.723,15.234,0.299,0.954,"Running"],[12.429,182.708,23.813,-21.784,-3.076,1.941,1.526,15.879,0.115,0.993,"Running"],[12.463,182.718,23.84,-21.251,3.075,-0.736,0.458,15.981,-0.053,0.999,"Running"],[12.499,182.665,24.069,-20.721,2.97,-2.011,53,15.872,-0.143,0.99,"Jumping"],[12.534,182.557,25.903,-20.131,2.901,-3.466,45.642,15.62,-0.218,0.976,"Freefall"],[12.568,182.419,27.302,-19.616,2.832,-4.625,39.102,15.316,-0.293,0.956,"Freefall"],[12.605,182.239,28.482,-19.114,2.699,-6.145,32.562,14.77,-0.397,0.918,"Freefall"],[12.643,181.916,29.652,-18.533,2.505,-9.059,24.387,13.183,-0.574,0.819,"Freefall"],[12.678,181.584,30.342,-18.115,2.433,-10.372,17.847,12.182,-0.651,0.759,"Freefall"],[12.713,181.192,30.858,-17.661,2.426,-10.501,10.49,12.072,-0.656,0.754,"Freefall"],[12.749,180.842,31.085,-17.259,2.405,-10.553,3.95,12.026,-0.662,0.75,"Freefall"],[12.783,180.482,31.094,-16.866,2.391,-10.885,-2.59,11.727,-0.682,0.731,"Freefall"],[12.817,180.071,30.844,-16.428,2.384,-10.996,-9.948,11.623,-0.687,0.726,"Freefall"],[12.852,179.704,30.39,-16.041,2.384,-10.997,-16.488,11.622,-0.687,0.726,"Freefall"],[12.887,179.338,29.717,-15.653,2.384,-10.997,-23.028,11.622,-0.687,0.726,"Freefall"],[12.922,178.926,28.701,-15.217,2.384,-10.997,-30.385,11.622,-0.687,0.726,"Freefall"],[12.957,178.559,27.565,-14.83,2.384,-10.997,-36.925,11.622,-0.687,0.726,"Freefall"],[12.992,178.192,26.212,-14.443,2.377,-10.997,-43.465,11.622,-0.687,0.726,"Freefall"],[13.027,177.777,24.428,-14.01,2.377,-11.078,-50.823,11.545,-0.692,0.722,"Freefall"],[13.061,177.406,22.612,-13.626,2.37,-11.158,-57.363,11.468,-0.697,0.717,"Freefall"],[13.096,177.038,21.22,-13.248,2.363,-10.85,-3.241,11.053,-0.702,0.712,"Landed"],[13.131,176.627,21.212,-12.839,2.349,-11.01,0,10.851,-0.712,0.702,"Landed"],[13.171,176.166,20.847,-12.389,2.342,-11.085,-12.604,10.773,-0.717,0.697,"Running"],[13.206,175.795,20.855,-12.031,2.335,-11.159,1.653,10.696,-0.722,0.692,"Running"],[13.242,175.422,20.947,-11.677,2.321,-11.28,3.345,10.567,-0.732,0.682,"Running"],[13.278,174.998,21.087,-11.282,2.321,-11.307,3.927,10.538,-0.732,0.682,"Running"],[13.313,174.621,21.221,-10.93,2.321,-11.307,4.079,10.538,-0.732,0.682,"Running"],[13.352,174.15,21.392,-10.491,2.321,-11.307,4.117,10.538,-0.732,0.682,"Running"],[13.386,173.771,21.53,-10.142,2.314,-11.38,4.127,10.458,-0.736,0.677,"Running"],[13.421,173.344,21.685,-9.75,2.314,-11.38,4.128,10.458,-0.736,0.677,"Running"],[13.458,172.964,21.822,-9.401,2.314,-11.38,4.139,10.458,-0.736,0.677,"Running"],[13.492,172.538,21.978,-9.009,2.314,-11.38,4.13,10.458,-0.736,0.677,"Running"],[13.525,172.158,22.115,-8.661,2.314,-11.38,4.13,10.458,-0.736,0.677,"Running"],[13.561,171.779,22.253,-8.312,2.314,-11.38,4.132,10.458,-0.736,0.677,"Running"],[13.595,171.352,22.408,-7.92,2.314,-11.38,4.13,10.458,-0.736,0.677,"Running"],[13.631,170.971,22.546,-7.573,2.307,-11.452,4.13,10.379,-0.741,0.671,"Running"],[13.665,170.59,22.684,-7.227,2.307,-11.453,4.14,10.378,-0.741,0.671,"Running"],[13.7,170.208,22.822,-6.881,2.307,-11.453,4.141,10.378,-0.741,0.671,"Running"],[13.736,169.778,22.977,-6.492,2.307,-11.453,4.133,10.378,-0.741,0.671,"Running"],[13.771,169.397,23.115,-6.146,2.307,-11.453,4.14,10.378,-0.741,0.671,"Running"],[13.805,168.967,23.26,-5.756,2.307,-11.453,3.397,10.378,-0.741,0.671,"Running"],[13.84,168.586,23.368,-5.41,2.307,-11.453,3.133,10.378,-0.741,0.671,"Running"],[13.874,168.204,23.463,-5.065,2.307,-11.453,2.842,10.378,-0.741,0.671,"Running"],[13.908,167.778,23.579,-4.672,2.328,-11.308,3.501,10.537,-0.732,0.682,"Running"],[13.944,167.406,23.687,-4.315,2.349,-11.089,3.358,10.769,-0.717,0.697,"Running"],[13.979,167.043,23.81,-3.95,2.377,-10.787,3.881,11.076,-0.697,0.717,"Running"],[14.014,166.688,23.943,-3.575,2.405,-10.505,4.049,11.348,-0.677,0.736,"Running"],[14.047,166.346,24.079,-3.19,2.44,-10.107,4.088,11.71,-0.651,0.759,"Running"],[14.081,165.977,24.232,-2.742,2.482,-9.603,4.075,12.137,-0.619,0.786,"Running"],[14.116,165.628,24.394,-2.278,2.516,-9.089,4.711,12.538,-0.585,0.811,"Running"],[14.15,165.33,25.542,-1.853,2.551,-8.906,50.547,13.205,-0.557,0.831,"Freefall"],[14.186,165.039,27.105,-1.406,2.593,-8.567,44.007,13.513,-0.533,0.846,"Freefall"],[14.221,164.727,28.602,-0.894,2.607,-8.247,36.65,13.711,-0.515,0.857,"Freefall"],[14.257,164.46,29.701,-0.432,2.621,-7.957,30.11,13.881,-0.497,0.868,"Freefall"],[14.299,164.128,30.768,0.146,2.621,-7.956,21.935,13.882,-0.497,0.868,"Freefall"],[14.339,163.797,31.495,0.725,2.635,-7.873,13.76,13.929,-0.491,0.871,"Freefall"],[14.373,163.542,31.831,1.194,2.663,-7.486,7.22,14.141,-0.467,0.884,"Freefall"],[14.407,163.3,31.949,1.669,2.684,-7.112,0.68,14.332,-0.442,0.897,"Freefall"],[14.443,163.042,31.821,2.21,2.712,-6.682,-6.678,14.538,-0.417,0.909,"Freefall"],[14.478,162.825,31.476,2.698,2.733,-6.366,-13.218,14.679,-0.397,0.918,"Freefall"],[14.513,162.617,30.912,3.189,2.761,-6.095,-19.758,14.794,-0.378,0.926,"Freefall"],[14.549,162.397,30.018,3.747,2.782,-5.664,-27.115,14.964,-0.352,0.936,"Freefall"],[14.588,162.167,28.701,4.372,2.796,-5.427,-35.29,15.052,-0.339,0.941,"Freefall"],[14.623,161.989,27.661,4.875,2.817,-5.208,-5.652,15.059,-0.326,0.945,"Landed"],[14.657,161.824,27.339,5.382,2.852,-4.727,-12.534,15.276,-0.293,0.956,"Landed"],[14.692,161.662,27.041,5.959,2.893,-4.053,0.699,15.457,-0.252,0.968,"Running"],[14.727,161.536,27.164,6.475,2.928,-3.613,4.516,15.53,-0.225,0.974,"Running"],[14.762,161.429,27.246,6.996,2.97,-2.918,0.943,15.677,-0.177,0.984,"Running"],[14.797,161.348,27.223,7.521,3.019,-2.076,-1.256,15.814,-0.129,0.992,"Running"],[14.832,161.281,27.177,8.116,3.054,-1.555,-1.235,15.876,-0.094,0.996,"Running"],[14.867,161.235,27.131,8.712,3.075,-1.066,-1.208,15.919,-0.067,0.998,"Running"],[14.903,161.203,27.091,9.243,3.096,-0.846,-1.195,15.933,-0.053,0.999,"Running"],[14.943,161.178,27.042,9.907,3.131,-0.413,-1.17,15.952,-0.025,1,"Running"],[14.977,161.178,27.004,10.439,-3.11,0.253,-1.13,15.958,0.017,1,"Running"],[15.011,161.206,26.967,10.97,-3.055,1.231,-1.067,15.916,0.08,0.997,"Running"],[15.047,161.277,26.929,11.565,-2.957,2.548,-0.975,15.765,0.163,0.987,"Running"],[15.081,161.386,26.898,12.086,-2.901,3.668,-0.891,15.548,0.231,0.973,"Running"],[15.117,161.515,26.856,12.603,-2.9,3.915,-0.522,15.489,0.245,0.97,"Running"],[15.152,161.678,26.821,13.248,-2.898,3.915,-1.026,15.489,0.245,0.97,"Running"],[15.187,161.808,26.787,13.764,-2.897,3.915,-1.325,15.489,0.245,0.97,"Running"],[15.227,161.972,26.755,14.41,-2.896,3.914,-0.974,15.489,0.245,0.97,"Running"],[15.261,162.102,26.722,14.926,-2.896,3.914,-1.319,15.489,0.245,0.97,"Running"],[15.296,162.233,26.698,15.442,-2.895,3.914,-0.32,15.489,0.245,0.97,"Running"],[15.332,162.363,26.668,15.959,-2.895,3.914,-0.975,15.489,0.245,0.97,"Running"],[15.367,162.526,26.632,16.604,-2.895,3.914,-0.32,15.489,0.245,0.97,"Running"],[15.403,162.657,26.595,17.12,-2.895,3.904,-1.878,15.45,0.245,0.97,"Running"],[15.437,162.787,26.554,17.636,-2.894,3.918,-1.411,15.504,0.245,0.97,"Running"],[15.471,162.918,26.53,18.153,-2.894,3.92,-0.308,15.512,0.245,0.97,"Running"],[15.506,163.048,26.534,18.67,-2.894,3.92,0.23,15.512,0.245,0.97,"Running"],[15.546,163.212,26.558,19.316,-2.894,3.918,0.956,15.504,0.245,0.97,"Running"],[15.581,163.342,26.594,19.833,-2.894,3.918,1.137,15.504,0.245,0.97,"Running"],[15.616,163.473,26.634,20.35,-2.894,3.918,1.07,15.504,0.245,0.97,"Running"],[15.65,163.536,26.659,20.6,-2.894,0.145,0.571,0.575,0,0,"Running"],[15.685,163.536,26.67,20.6,-2.894,0,0.13,0,0,0,"Running"],[15.721,163.536,26.672,20.6,-2.894,0,0.037,0,0,0,"Running"],[15.756,163.536,26.673,20.6,-2.894,0,0.011,0,0,0,"Running"],[15.796,163.536,26.673,20.6,-2.894,0,0.002,0,0,0,"Running"]]]==] },
		{ name = "Colosseum Climb", frames = [==[[[0,116.429,15.005,-27.563,1.281,0,0,0,0,0,"Running"],[0.036,116.429,15.005,-27.563,1.281,0,0,0,0,0,"Running"],[0.072,116.064,14.999,-27.671,1.281,-15.162,-0.818,-4.522,-0.958,-0.286,"Running"],[0.107,115.553,15.001,-27.824,1.281,-15.333,0.151,-4.573,-0.958,-0.286,"Running"],[0.141,115.042,15.004,-27.976,1.281,-15.333,0.052,-4.573,-0.958,-0.286,"Running"],[0.175,114.531,15.005,-28.129,1.281,-15.333,0.014,-4.573,-0.958,-0.286,"Running"],[0.211,113.956,16.87,-28.3,1.281,-15.333,46.46,-4.573,-0.958,-0.286,"Freefall"],[0.244,113.381,18.459,-28.472,1.281,-15.333,39.102,-4.573,-0.958,-0.286,"Freefall"],[0.282,112.87,19.64,-28.624,1.281,-15.333,32.562,-4.573,-0.958,-0.286,"Freefall"],[0.316,112.359,20.602,-28.776,1.281,-15.333,26.022,-4.573,-0.958,-0.286,"Freefall"],[0.35,111.848,21.347,-28.929,1.281,-15.333,19.482,-4.573,-0.958,-0.286,"Freefall"],[0.384,111.273,21.924,-29.1,1.281,-15.333,12.125,-4.573,-0.958,-0.286,"Freefall"],[0.419,110.761,22.206,-29.252,1.281,-15.352,5.585,-4.506,-0.96,-0.279,"Freefall"],[0.454,110.184,22.262,-29.416,1.284,-15.395,-1.773,-4.358,-0.962,-0.272,"Freefall"],[0.488,109.671,22.08,-29.562,1.287,-15.395,-8.313,-4.358,-0.962,-0.272,"Freefall"],[0.522,109.158,21.681,-29.707,1.295,-15.395,-14.853,-4.358,-0.962,-0.272,"Freefall"],[0.557,108.58,20.971,-29.87,1.295,-15.395,-22.21,-4.358,-0.962,-0.272,"Freefall"],[0.591,108.067,20.108,-30.016,1.295,-15.395,-28.75,-4.358,-0.962,-0.272,"Freefall"],[0.626,107.554,19.027,-30.161,1.295,-15.395,-35.29,-4.358,-0.962,-0.272,"Freefall"],[0.66,107.041,17.728,-30.306,1.295,-15.395,-41.83,-4.358,-0.962,-0.272,"Landed"],[0.695,106.528,17.46,-30.451,1.295,-15.395,4.609,-4.358,-0.962,-0.272,"Running"],[0.732,105.886,17.584,-30.633,1.295,-15.395,1.532,-4.358,-0.962,-0.272,"Running"],[0.769,105.373,17.689,-30.778,1.295,-15.395,4.49,-4.358,-0.962,-0.272,"Running"],[0.803,104.86,17.885,-30.924,1.295,-15.395,7.837,-4.358,-0.962,-0.272,"Running"],[0.841,104.218,18.216,-31.105,1.295,-15.395,7.331,-4.358,-0.962,-0.272,"Running"],[0.875,103.705,18.467,-31.25,1.295,-15.395,5.837,-4.358,-0.962,-0.272,"Running"],[0.911,103.192,18.739,-31.396,1.295,-15.395,9.018,-4.358,-0.962,-0.272,"Running"],[0.947,102.679,18.994,-31.542,1.288,-15.366,7.724,-4.46,-0.96,-0.279,"Running"],[0.981,102.103,19.281,-31.71,1.288,-15.364,9.828,-4.466,-0.96,-0.279,"Running"],[1.015,101.591,20.952,-31.858,1.288,-15.364,47.277,-4.466,-0.96,-0.279,"Freefall"],[1.052,101.015,22.572,-32.026,1.288,-15.364,39.92,-4.466,-0.96,-0.279,"Freefall"],[1.088,100.503,23.78,-32.175,1.281,-15.364,33.38,-4.466,-0.96,-0.279,"Freefall"],[1.128,99.864,24.984,-32.365,1.281,-15.333,25.205,-4.573,-0.958,-0.286,"Freefall"],[1.162,99.289,25.775,-32.536,1.281,-15.333,17.847,-4.573,-0.958,-0.286,"Freefall"],[1.196,98.778,26.248,-32.689,1.281,-15.333,11.307,-4.573,-0.958,-0.286,"Freefall"],[1.231,98.266,26.502,-32.841,1.281,-15.333,4.767,-4.573,-0.958,-0.286,"Freefall"],[1.266,97.755,26.538,-32.994,1.281,-15.333,-1.773,-4.573,-0.958,-0.286,"Freefall"],[1.3,97.18,26.562,-33.165,1.274,-15.333,2.1,-4.573,-0.958,-0.286,"Landed"],[1.335,96.671,27.032,-33.323,1.26,-15.269,53,-4.78,-0.952,-0.306,"Jumping"],[1.369,96.101,28.867,-33.51,1.239,-15.164,45.642,-5.103,-0.948,-0.319,"Freefall"],[1.404,95.661,30.102,-33.667,1.204,-14.994,39.92,-5.584,-0.936,-0.352,"Freefall"],[1.438,95.104,31.446,-33.889,1.163,-14.742,32.562,-6.218,-0.92,-0.391,"Freefall"],[1.474,94.621,32.409,-34.114,1.079,-14.283,26.022,-7.21,-0.891,-0.454,"Freefall"],[1.509,94.154,33.154,-34.373,1.016,-13.765,19.482,-8.156,-0.857,-0.515,"Freefall"],[1.544,93.649,33.731,-34.697,0.953,-13.263,12.125,-8.949,-0.827,-0.562,"Freefall"],[1.578,93.221,34.013,-35.015,0.877,-12.563,5.585,-9.907,-0.781,-0.624,"Freefall"],[1.613,92.768,34.069,-35.407,0.807,-11.806,-1.773,-10.798,-0.736,-0.677,"Freefall"],[1.647,92.388,33.887,-35.782,0.778,-11.235,-8.313,-11.392,-0.702,-0.712,"Freefall"],[1.682,92.016,33.487,-36.164,0.771,-11.153,-14.853,-11.472,-0.697,-0.717,"Freefall"],[1.716,91.598,32.777,-36.594,0.771,-11.153,-22.21,-11.472,-0.697,-0.717,"Landed"],[1.751,91.226,31.973,-36.976,0.771,-11.153,-14.655,-11.472,-0.697,-0.717,"Landed"],[1.786,90.808,33.221,-37.406,0.771,-11.153,48.912,-11.472,-0.697,-0.717,"Freefall"],[1.82,90.436,34.729,-37.789,0.771,-11.153,42.372,-11.472,-0.697,-0.717,"Freefall"],[1.855,90.064,36.019,-38.171,0.771,-11.153,35.832,-11.472,-0.697,-0.717,"Freefall"],[1.89,89.692,37.09,-38.554,0.764,-11.153,29.292,-11.472,-0.697,-0.717,"Freefall"],[1.925,89.275,38.036,-38.985,0.771,-11.153,21.935,-11.472,-0.697,-0.717,"Freefall"],[1.959,88.901,38.644,-39.365,0.778,-11.233,15.395,-11.394,-0.702,-0.712,"Freefall"],[1.995,88.48,39.068,-39.793,0.778,-11.233,8.037,-11.394,-0.702,-0.712,"Freefall"],[2.03,88.106,39.214,-40.172,0.778,-11.233,1.497,-11.394,-0.702,-0.712,"Freefall"],[2.066,87.731,39.141,-40.552,0.778,-11.233,-5.043,-11.394,-0.702,-0.712,"Freefall"],[2.1,87.317,38.798,-40.986,0.71,-10.635,-12.4,-11.952,-0.661,-0.75,"Freefall"],[2.135,86.988,38.263,-41.405,0.597,-9.311,-18.94,-13.011,-0.579,-0.815,"Landed"],[2.169,86.665,37.454,-41.911,0.52,-8.186,-13.012,-13.747,-0.509,-0.861,"Running"],[2.204,86.405,39.126,-42.376,0.472,-7.385,47.277,-14.193,-0.46,-0.888,"Freefall"],[2.243,86.119,40.908,-42.978,0.403,-6.469,39.102,-14.634,-0.403,-0.915,"Freefall"],[2.279,85.94,41.953,-43.409,0.38,-6.045,33.38,-14.814,-0.378,-0.926,"Freefall"],[2.313,85.717,43.052,-43.966,0.38,-5.94,26.022,-14.856,-0.371,-0.929,"Freefall"],[2.348,85.495,43.874,-44.523,0.38,-5.94,18.665,-14.856,-0.371,-0.929,"Freefall"],[2.384,85.297,44.374,-45.019,0.374,-5.94,12.125,-14.856,-0.371,-0.929,"Freefall"],[2.425,85.067,44.692,-45.644,0.318,-5.213,3.95,-15.127,-0.325,-0.946,"Freefall"],[2.459,84.905,44.701,-46.152,0.29,-4.688,-2.59,-15.298,-0.292,-0.956,"Freefall"],[2.495,84.757,44.492,-46.665,0.262,-4.289,-9.13,-15.414,-0.265,-0.964,"Freefall"],[2.529,84.608,43.996,-47.238,0.234,-3.646,-16.488,-14.352,0,0,"Freefall"],[2.563,84.508,43.324,-47.63,0.192,-2.472,-23.028,-9.733,0,0,"Freefall"],[2.598,84.448,42.434,-47.868,0.115,-1.299,-29.567,-5.113,0,0,"Freefall"],[2.634,84.411,41.172,-48.182,0.038,-0.761,-36.925,-15.471,-0.045,-0.999,"Landed"],[2.675,84.404,40.579,-48.847,-0.032,0.259,3.362,-15.998,0.018,-1,"Running"],[2.709,84.43,42.087,-49.38,-0.128,1.724,48.912,-15.903,0.115,-0.993,"Freefall"],[2.745,84.51,43.595,-49.907,-0.192,2.783,42.372,-15.756,0.177,-0.984,"Freefall"],[2.781,84.459,45.151,-49.708,-0.22,-4.558,49.047,20.692,0.211,-0.977,"Freefall"],[2.816,84.327,46.663,-49.106,-0.269,-3.495,42.507,16.046,0.252,-0.968,"Freefall"],[2.856,84.214,48.247,-48.57,-0.283,-2.048,34.332,10.266,0.279,-0.96,"Freefall"],[2.89,84.165,49.381,-48.293,-0.283,-0.727,26.975,5.069,0.279,-0.96,"Freefall"],[2.926,84.162,50.158,-48.211,-0.283,0.447,20.435,0.449,0.279,-0.96,"Freefall"],[2.96,84.199,50.716,-48.282,-0.283,1.621,13.895,-4.171,0.279,-0.96,"Freefall"],[2.996,84.288,51.084,-48.547,-0.283,2.942,6.537,-9.368,0.279,-0.96,"Freefall"],[3.036,84.426,51.176,-49.007,-0.283,4.263,-0.82,-14.565,0.279,-0.96,"Freefall"],[3.071,84.592,50.992,-49.581,-0.283,4.466,-8.178,-15.364,0.279,-0.96,"Freefall"],[3.105,84.737,50.855,-50.079,-0.283,3.967,9.963,-13.648,0.279,-0.96,"Climbing"],[3.141,84.855,51.272,-50.483,-0.283,2.47,11.2,-8.498,0.279,-0.96,"Climbing"],[3.176,84.912,51.645,-50.681,-0.283,1.14,11.2,-3.921,0.279,-0.96,"Climbing"],[3.21,84.926,52.018,-50.73,-0.283,0.02,11.2,-0.069,0.279,-0.96,"Climbing"],[3.245,84.926,52.438,-50.73,-0.283,0,11.2,0,0.279,-0.96,"Climbing"],[3.279,84.926,52.811,-50.73,-0.297,0,11.2,0,0.286,-0.958,"Climbing"],[3.315,84.926,53.185,-50.73,-0.304,0,11.2,0,0.292,-0.956,"Climbing"],[3.349,84.926,53.558,-50.73,-0.311,0,11.2,0,0.299,-0.954,"Climbing"],[3.384,84.926,53.978,-50.73,-0.332,0,11.2,0,0.319,-0.948,"Climbing"],[3.417,84.926,54.398,-50.73,-0.353,0,11.2,0,0.345,-0.938,"Climbing"],[3.455,84.926,54.771,-50.73,-0.367,0,11.2,0,0.358,-0.934,"Climbing"],[3.489,84.926,55.145,-50.73,-0.395,0,11.2,0,0.384,-0.923,"Climbing"],[3.522,84.926,55.518,-50.73,-0.429,0,11.2,0,0.41,-0.912,"Climbing"],[3.558,84.926,55.891,-50.73,-0.485,0,11.2,0,0.46,-0.888,"Climbing"],[3.593,84.926,56.311,-50.73,-0.52,0,11.2,0,0.491,-0.871,"Climbing"],[3.627,84.934,56.664,-50.742,-0.562,0.936,8.747,-1.523,0.527,-0.85,"Freefall"],[3.662,85.031,56.839,-50.893,-0.604,3.915,1.39,-5.981,0.562,-0.827,"Freefall"],[3.697,85.214,56.763,-51.164,-0.631,6.776,-5.15,-9.791,0.585,-0.811,"Freefall"],[3.737,85.607,56.864,-51.686,-0.674,9.881,2.202,-12.584,0.618,-0.786,"Landed"],[3.773,85.943,56.905,-52.1,-0.688,10.152,0.696,-12.366,0.635,-0.773,"Running"],[3.806,86.285,56.886,-52.51,-0.709,10.327,-2.89,-12.221,0.646,-0.764,"Running"],[3.842,86.678,56.818,-52.963,-0.73,10.58,-1.599,-12.003,0.661,-0.75,"Running"],[3.876,87.035,56.795,-53.359,-0.751,10.819,-2.302,-11.787,0.677,-0.736,"Running"],[3.912,87.401,56.74,-53.747,-0.779,11.071,0.027,-11.551,0.692,-0.722,"Running"],[3.945,87.827,56.749,-54.169,-0.813,11.536,0.183,-11.087,0.722,-0.692,"Running"],[3.98,88.219,56.752,-54.532,-0.841,11.843,0.057,-10.759,0.741,-0.672,"Running"],[4.014,88.618,56.753,-54.885,-0.855,12.066,0.017,-10.508,0.755,-0.656,"Running"],[4.049,89.073,56.754,-55.276,-0.869,12.212,0.004,-10.338,0.764,-0.645,"Running"],[4.085,89.482,56.754,-55.619,-0.876,12.293,0.001,-10.241,0.768,-0.64,"Running"],[4.128,89.994,56.754,-56.045,-0.883,12.338,0,-10.187,0.773,-0.635,"Running"],[4.163,90.459,56.754,-56.425,-0.897,12.492,0,-9.997,0.782,-0.624,"Running"],[4.197,90.877,56.754,-56.756,-0.904,12.571,0,-9.898,0.786,-0.618,"Running"],[4.231,91.296,56.754,-57.086,-0.911,12.575,0,-9.893,0.786,-0.618,"Running"],[4.264,91.719,56.754,-57.411,-0.932,12.817,0,-9.577,0.803,-0.596,"Running"],[4.3,92.205,56.754,-57.763,-0.953,13.042,0,-9.269,0.815,-0.579,"Running"],[4.335,92.642,56.754,-58.069,-0.974,13.187,0,-9.061,0.827,-0.562,"Running"],[4.37,93.086,56.754,-58.363,-1.009,13.453,0,-8.661,0.843,-0.539,"Running"],[4.404,93.595,56.754,-58.682,-1.016,13.599,0,-8.43,0.85,-0.527,"Running"],[4.441,94.105,56.754,-58.998,-1.016,13.599,0,-8.43,0.85,-0.527,"Running"],[4.476,94.56,56.754,-59.275,-1.03,13.714,0,-8.241,0.857,-0.515,"Running"],[4.51,95.018,56.754,-59.55,-1.03,13.716,0,-8.239,0.857,-0.515,"Running"],[4.549,95.589,56.754,-59.893,-1.03,13.716,0,-8.239,0.857,-0.515,"Running"],[4.584,96.046,56.754,-60.168,-1.03,13.716,0,-8.239,0.857,-0.515,"Running"],[4.621,96.561,56.754,-60.476,-1.03,13.716,0,-8.239,0.857,-0.515,"Running"],[4.656,97.018,56.754,-60.751,-1.03,13.716,0,-8.239,0.857,-0.515,"Running"],[4.691,97.532,56.754,-61.06,-1.03,13.716,0,-8.239,0.857,-0.515,"Running"],[4.725,97.989,56.754,-61.335,-1.03,13.716,0,-8.239,0.857,-0.515,"Running"],[4.759,98.447,56.754,-61.609,-1.03,13.716,0,-8.239,0.857,-0.515,"Running"],[4.793,98.904,56.754,-61.884,-1.03,13.716,0,-8.239,0.857,-0.515,"Running"],[4.83,99.362,56.754,-62.156,-1.044,13.808,0,-8.083,0.864,-0.503,"Running"],[4.872,99.94,56.754,-62.49,-1.058,13.885,0,-7.951,0.868,-0.497,"Running"],[4.91,100.523,56.754,-62.813,-1.086,14.081,0,-7.597,0.881,-0.472,"Running"],[4.944,101.055,56.754,-63.089,-1.107,14.299,0,-7.179,0.894,-0.448,"Running"],[4.98,101.534,56.754,-63.324,-1.128,14.445,0,-6.881,0.903,-0.429,"Running"],[5.014,102.018,56.754,-63.549,-1.156,14.586,0,-6.577,0.912,-0.41,"Running"],[5.05,102.568,56.772,-63.788,-1.176,14.728,0.962,-6.253,0.921,-0.391,"Running"],[5.084,103.063,56.818,-63.986,-1.211,14.93,1.157,-5.753,0.934,-0.358,"Running"],[5.12,103.564,56.883,-64.169,-1.253,15.112,2.097,-5.255,0.946,-0.325,"Running"],[5.154,104.136,56.954,-64.349,-1.302,15.357,1.457,-4.489,0.96,-0.279,"Running"],[5.189,104.653,56.982,-64.482,-1.344,15.562,0.473,-3.719,0.973,-0.232,"Running"],[5.223,105.174,56.99,-64.594,-1.386,15.697,0.152,-3.099,0.982,-0.191,"Running"],[5.259,105.766,56.994,-64.691,-1.442,15.847,0.05,-2.204,0.991,-0.136,"Running"],[5.294,106.296,56.995,-64.754,-1.47,15.913,0.025,-1.664,0.995,-0.101,"Running"],[5.327,106.894,56.995,-64.806,-1.512,15.962,0.017,-1.092,0.998,-0.066,"Running"],[5.361,107.426,56.996,-64.831,-1.539,15.988,0.015,-0.616,0.999,-0.038,"Running"],[5.397,107.959,56.996,-64.845,-1.56,15.997,0.008,-0.284,1,-0.017,"Running"],[5.432,108.493,56.997,-64.849,-1.574,16,0.015,-0.055,1,-0.003,"Running"],[5.468,109.093,56.997,-64.847,-1.574,16,0.014,0.058,1,0.004,"Running"],[5.51,109.759,58.492,-64.842,-1.581,15.999,48.912,0.169,1,0.011,"Freefall"],[5.544,110.293,60,-64.837,-1.581,15.999,42.372,0.169,1,0.011,"Freefall"],[5.579,110.893,61.436,-64.83,-1.581,15.999,35.015,0.169,1,0.011,"Freefall"],[5.614,111.426,62.48,-64.825,-1.581,15.999,28.475,0.169,1,0.011,"Freefall"],[5.647,111.959,63.307,-64.819,-1.581,15.999,21.935,0.169,1,0.011,"Freefall"],[5.682,112.559,63.976,-64.813,-1.581,15.999,14.577,0.169,1,0.011,"Freefall"],[5.718,113.093,64.339,-64.807,-1.581,15.999,8.037,0.169,1,0.011,"Freefall"],[5.76,113.759,64.487,-64.8,-1.581,15.999,-0.138,0.169,1,0.011,"Freefall"],[5.8,114.426,64.294,-64.793,-1.581,15.999,-8.313,0.169,1,0.011,"Freefall"],[5.836,114.959,63.894,-64.789,-1.574,16,-14.853,0.059,1,0.004,"Freefall"],[5.87,115.559,63.184,-64.787,-1.574,16,-22.21,0.058,1,0.004,"Freefall"],[5.905,116.093,62.321,-64.785,-1.574,16,-28.75,0.058,1,0.004,"Freefall"],[5.939,116.626,61.24,-64.783,-1.574,16,-35.29,0.058,1,0.004,"Freefall"],[5.974,117.159,59.941,-64.781,-1.574,16,-41.83,0.058,1,0.004,"Freefall"],[6.008,117.759,58.219,-64.779,-1.574,16,-49.188,0.058,1,0.004,"Freefall"],[6.042,118.293,56.457,-64.777,-1.574,16,-55.728,0.058,1,0.004,"Freefall"],[6.077,118.826,56.472,-64.775,-1.574,16,17.635,0.058,1,0.004,"Landed"],[6.112,119.426,56.863,-64.77,-1.581,15.999,5.648,0.169,1,0.011,"Running"],[6.147,119.959,56.965,-64.759,-1.602,15.993,1.701,0.486,1,0.032,"Running"],[6.182,120.492,56.996,-64.738,-1.616,15.984,0.515,0.722,0.999,0.045,"Running"],[6.216,121.091,57.006,-64.71,-1.623,15.979,0.141,0.824,0.999,0.052,"Running"],[6.253,121.624,57.009,-64.682,-1.623,15.978,0.052,0.839,0.999,0.052,"Running"],[6.287,122.223,57.01,-64.647,-1.637,15.965,0.023,1.06,0.998,0.066,"Running"],[6.327,122.821,57.01,-64.6,-1.665,15.933,0.016,1.46,0.996,0.094,"Running"],[6.362,123.418,57.011,-64.542,-1.672,15.919,0.014,1.603,0.995,0.101,"Running"],[6.396,123.948,57.012,-64.482,-1.7,15.881,0.014,1.945,0.993,0.122,"Running"],[6.431,124.542,57.012,-64.395,-1.735,15.803,0.014,2.502,0.988,0.157,"Running"],[6.468,125.067,57.013,-64.304,-1.749,15.748,0.014,2.829,0.984,0.177,"Running"],[6.504,125.656,57.013,-64.191,-1.777,15.687,0.014,3.149,0.98,0.198,"Running"],[6.542,126.243,57.014,-64.065,-1.791,15.616,0.014,3.485,0.976,0.218,"Running"],[6.578,126.763,57.014,-63.946,-1.805,15.59,0.014,3.601,0.974,0.225,"Running"],[6.619,127.411,57.015,-63.788,-1.826,15.512,0.014,3.921,0.969,0.245,"Running"],[6.654,127.99,57.015,-63.633,-1.84,15.426,0.014,4.248,0.964,0.266,"Running"],[6.688,128.504,56.99,-63.49,-1.854,15.395,-2.852,4.357,0.962,0.272,"Running"],[6.722,129.079,56.925,-63.32,-1.868,15.302,-0.119,4.673,0.956,0.292,"Running"],[6.757,129.588,56.873,-63.16,-1.882,15.238,-0.076,4.878,0.952,0.306,"Running"],[6.792,130.094,56.749,-62.992,-1.903,15.164,-3.262,5.104,0.948,0.319,"Running"],[6.828,130.598,56.754,-62.817,-1.923,15.068,0.588,5.381,0.941,0.339,"Running"],[6.863,131.16,56.766,-62.607,-1.944,14.908,0.184,5.81,0.931,0.365,"Running"],[6.898,131.655,56.77,-62.409,-1.965,14.816,0.055,6.041,0.926,0.378,"Running"],[6.939,132.271,56.771,-62.153,-1.972,14.771,0.012,6.15,0.923,0.384,"Running"],[6.973,132.762,56.771,-61.944,-1.979,14.7,0.004,6.318,0.918,0.397,"Running"],[7.006,133.311,56.771,-61.702,-1.993,14.594,0.001,6.558,0.912,0.41,"Running"],[7.045,133.857,56.771,-61.454,-2,14.548,0,6.66,0.909,0.416,"Running"],[7.079,134.342,56.771,-61.232,-2.007,14.547,0,6.662,0.909,0.416,"Running"],[7.115,134.824,56.771,-61.004,-2.028,14.407,0,6.96,0.9,0.435,"Running"],[7.155,135.422,56.771,-60.71,-2.028,14.355,0,7.066,0.897,0.442,"Running"],[7.189,135.899,56.771,-60.472,-2.042,14.263,0,7.251,0.891,0.454,"Running"],[7.224,136.374,56.771,-60.228,-2.056,14.205,0,7.363,0.888,0.46,"Running"],[7.265,136.963,56.771,-59.915,-2.07,14.1,0,7.562,0.881,0.473,"Running"],[7.301,137.489,56.771,-59.627,-2.077,13.994,0,7.757,0.875,0.485,"Running"],[7.337,137.952,56.771,-59.362,-2.105,13.831,0,8.045,0.864,0.503,"Running"],[7.371,138.466,56.771,-59.052,-2.126,13.656,0,8.337,0.853,0.521,"Running"],[7.406,138.916,56.771,-58.766,-2.154,13.383,0,8.768,0.835,0.551,"Running"],[7.445,139.413,56.771,-58.43,-2.189,13.133,0,9.139,0.819,0.574,"Running"],[7.479,139.9,56.771,-58.08,-2.21,12.912,0,9.449,0.807,0.591,"Running"],[7.513,140.325,56.771,-57.758,-2.224,12.711,0,9.718,0.794,0.607,"Running"],[7.551,140.799,56.771,-57.391,-2.245,12.576,0,9.891,0.786,0.618,"Running"],[7.585,141.214,56.771,-57.055,-2.273,12.305,0.005,10.226,0.768,0.64,"Running"],[7.621,141.667,56.771,-56.662,-2.307,11.939,0.005,10.652,0.745,0.667,"Running"],[7.656,142.061,56.772,-56.302,-2.321,11.777,0.004,10.831,0.736,0.677,"Running"],[7.69,142.449,56.772,-55.936,-2.349,11.503,0.001,11.121,0.717,0.697,"Running"],[7.731,142.912,56.772,-55.457,-2.405,10.838,0,11.77,0.677,0.736,"Running"],[7.766,143.269,56.772,-55.061,-2.412,10.663,0,11.929,0.666,0.746,"Running"],[7.799,143.667,56.772,-54.611,-2.419,10.58,0,12.003,0.661,0.75,"Running"],[7.834,144.016,56.772,-54.209,-2.44,10.343,0,12.207,0.645,0.764,"Running"],[7.87,144.359,56.772,-53.8,-2.447,10.241,0,12.293,0.64,0.768,"Running"],[7.905,144.743,56.772,-53.339,-2.447,10.24,0,12.294,0.64,0.768,"Running"],[7.94,145.084,56.772,-52.929,-2.454,10.24,0,12.294,0.64,0.768,"Running"],[7.975,145.465,56.721,-52.466,-2.461,10.154,-4.087,12.365,0.629,0.777,"Running"],[8.01,145.804,56.985,-52.053,-2.461,10.154,52.182,12.365,0.629,0.777,"Jumping"],[8.044,146.14,58.602,-51.639,-2.461,10.068,45.642,12.435,0.629,0.777,"Freefall"],[8.077,146.517,60.16,-51.173,-2.461,10.068,38.285,12.435,0.629,0.777,"Freefall"],[8.112,146.853,61.314,-50.758,-2.461,10.068,31.745,12.435,0.629,0.777,"Freefall"],[8.148,147.188,62.249,-50.344,-2.461,10.068,25.205,12.435,0.629,0.777,"Freefall"],[8.184,147.566,63.041,-49.877,-2.461,10.068,17.847,12.435,0.629,0.777,"Freefall"],[8.219,147.901,63.513,-49.463,-2.468,10.068,11.307,12.435,0.629,0.777,"Freefall"],[8.253,148.275,63.784,-48.994,-2.475,9.905,3.95,12.565,0.618,0.786,"Freefall"],[8.288,148.603,63.793,-48.573,-2.482,9.805,-2.59,12.644,0.613,0.79,"Freefall"],[8.321,148.928,63.584,-48.15,-2.489,9.717,-9.13,12.712,0.607,0.794,"Freefall"],[8.355,149.249,63.157,-47.724,-2.496,9.628,-15.67,12.779,0.602,0.799,"Freefall"],[8.391,149.608,62.416,-47.243,-2.503,9.538,-23.028,12.846,0.596,0.803,"Freefall"],[8.425,149.925,61.526,-46.814,-2.51,9.45,-29.568,12.911,0.591,0.807,"Landed"],[8.46,150.238,61.067,-46.383,-2.517,9.359,3.85,12.978,0.585,0.811,"Running"],[8.495,150.588,62.397,-45.895,-2.524,9.269,48.912,13.042,0.579,0.815,"Freefall"],[8.529,150.893,63.905,-45.458,-2.538,9.086,42.372,13.17,0.568,0.823,"Freefall"],[8.569,151.269,65.483,-44.907,-2.552,8.992,34.197,13.234,0.562,0.827,"Freefall"],[8.605,151.565,66.5,-44.464,-2.559,8.819,27.657,13.35,0.55,0.835,"Freefall"],[8.64,151.859,67.3,-44.018,-2.566,8.806,21.117,13.359,0.55,0.835,"Freefall"],[8.676,152.18,67.938,-43.512,-2.6,8.354,13.76,13.646,0.521,0.854,"Freefall"],[8.71,152.448,68.274,-43.051,-2.642,7.778,7.22,13.982,0.485,0.875,"Freefall"],[8.745,152.699,68.392,-42.58,-2.67,7.4,0.68,14.186,0.46,0.888,"Freefall"],[8.779,152.939,68.292,-42.104,-2.698,7.007,-5.86,14.384,0.435,0.9,"Freefall"],[8.812,153.185,67.919,-41.557,-2.767,6.181,-13.218,14.758,0.384,0.923,"Freefall"],[8.849,153.367,67.356,-41.056,-2.845,4.983,-19.758,15.204,0.306,0.952,"Freefall"],[8.883,153.533,66.462,-40.479,-2.887,4.158,-27.115,15.45,0.259,0.966,"Landed"],[8.918,153.662,65.607,-39.962,-2.915,3.624,-8.225,15.584,0.225,0.974,"Landed"],[8.954,153.789,65.666,-39.375,-2.95,3.178,2.205,15.681,0.198,0.98,"Running"],[8.989,153.888,65.668,-38.851,-2.971,2.942,-2.581,15.727,0.17,0.985,"Running"],[9.028,154.008,66.633,-38.195,-2.971,2.726,49.73,15.766,0.17,0.985,"Freefall"],[9.064,154.097,68.168,-37.67,-2.978,2.617,43.19,15.784,0.163,0.987,"Freefall"],[9.098,154.182,69.485,-37.143,-2.985,2.502,36.65,15.803,0.156,0.988,"Freefall"],[9.135,154.275,70.706,-36.55,-2.992,2.406,29.292,15.818,0.149,0.989,"Freefall"],[9.169,154.355,71.56,-36.023,-2.992,2.391,22.752,15.82,0.149,0.989,"Freefall"],[9.203,154.445,72.26,-35.43,-2.992,2.391,15.395,15.82,0.149,0.989,"Freefall"],[9.237,154.524,72.65,-34.903,-2.992,2.391,8.855,15.82,0.149,0.989,"Freefall"],[9.271,154.604,72.823,-34.375,-2.992,2.391,2.315,15.82,0.149,0.989,"Freefall"],[9.306,154.684,72.777,-33.848,-2.992,2.391,-4.225,15.82,0.149,0.989,"Freefall"],[9.342,154.774,72.466,-33.255,-2.992,2.391,-11.583,15.82,0.149,0.989,"Freefall"],[9.377,154.853,71.957,-32.727,-2.992,2.391,-18.123,15.82,0.149,0.989,"Freefall"],[9.413,154.933,72.045,-32.203,-2.992,1.768,11.168,11.696,0.149,0.989,"Climbing"],[9.452,154.99,72.431,-31.825,-2.992,1.679,7.93,11.107,0.149,0.989,"Freefall"],[9.486,155.067,72.575,-31.302,-3.005,2.271,0.572,15.753,0.143,0.99,"Freefall"],[9.521,155.137,72.628,-30.773,-3.02,1.965,1.736,15.879,0.122,0.993,"Landed"],[9.556,155.202,72.662,-30.244,-3.02,1.948,0.579,15.881,0.122,0.993,"Running"],[9.591,155.271,72.677,-29.648,-3.033,1.742,0.749,15.905,0.108,0.994,"Running"],[9.625,155.327,72.705,-29.118,-3.047,1.616,1.087,15.918,0.101,0.995,"Running"],[9.66,155.371,72.745,-28.586,-3.089,1.107,1.044,15.961,0.066,0.998,"Running"],[9.695,155.396,72.794,-27.987,-3.124,0.412,1.391,15.995,0.024,1,"Running"],[9.73,155.398,72.824,-27.454,3.117,-0.246,0.541,15.998,-0.018,1,"Running"],[9.764,155.377,72.834,-26.921,3.075,-0.896,0.163,15.975,-0.059,0.998,"Running"],[9.798,155.329,72.837,-26.323,3.033,-1.599,0.042,15.92,-0.101,0.995,"Running"],[9.834,155.265,72.837,-25.793,3.005,-2.056,0.012,15.867,-0.129,0.992,"Running"],[9.869,155.189,72.838,-25.265,2.991,-2.388,0.004,15.821,-0.15,0.989,"Running"],[9.904,155.092,72.838,-24.673,2.963,-2.817,0.001,15.75,-0.177,0.984,"Running"],[9.938,154.994,72.838,-24.149,2.943,-3.052,0.001,15.706,-0.191,0.982,"Running"],[9.972,154.888,72.838,-23.626,2.936,-3.258,0.001,15.665,-0.205,0.979,"Running"],[10.008,154.76,72.838,-23.04,2.915,-3.492,0.001,15.614,-0.218,0.976,"Running"],[10.042,154.637,74.509,-22.521,2.887,-3.909,47.277,15.515,-0.245,0.969,"Freefall"],[10.077,154.501,75.962,-22.006,2.873,-4.204,40.737,15.438,-0.266,0.964,"Freefall"],[10.112,154.335,77.337,-21.429,2.845,-4.57,33.38,15.334,-0.286,0.958,"Freefall"],[10.146,154.177,78.327,-20.92,2.838,-4.786,26.84,15.267,-0.299,0.954,"Freefall"],[10.182,154.017,79.099,-20.411,2.831,-4.853,20.3,15.246,-0.306,0.952,"Freefall"],[10.223,153.811,79.757,-19.777,2.81,-5.065,12.125,15.177,-0.319,0.948,"Freefall"],[10.257,153.611,80.059,-19.211,2.789,-5.419,4.767,15.054,-0.339,0.941,"Freefall"],[10.292,153.424,80.095,-18.711,2.768,-5.729,-1.773,14.939,-0.358,0.934,"Freefall"],[10.327,153.201,79.875,-18.155,2.74,-6.134,-9.13,14.778,-0.384,0.923,"Freefall"],[10.364,152.988,79.448,-17.666,2.719,-6.541,-15.67,14.602,-0.41,0.912,"Freefall"],[10.399,152.765,78.803,-17.181,2.691,-6.826,-22.21,14.471,-0.429,0.903,"Freefall"],[10.439,152.463,77.691,-16.587,2.642,-7.522,-30.385,14.121,-0.473,0.881,"Landed"],[10.48,152.137,77.488,-16.006,2.607,-8.035,2.423,13.836,-0.503,0.864,"Running"],[10.514,151.863,77.539,-15.548,2.579,-8.324,0.903,13.664,-0.521,0.853,"Running"],[10.548,151.542,77.556,-15.041,2.566,-8.701,0.234,13.427,-0.545,0.839,"Running"],[10.584,151.247,77.56,-14.596,2.545,-8.9,0.07,13.296,-0.556,0.831,"Running"],[10.618,150.946,77.562,-14.157,2.524,-9.165,0.021,13.115,-0.574,0.819,"Running"],[10.653,150.596,77.562,-13.669,2.503,-9.437,0.005,12.921,-0.591,0.807,"Running"],[10.689,150.275,78,-13.243,2.475,-9.713,52.182,12.715,-0.613,0.79,"Jumping"],[10.724,149.904,79.804,-12.772,2.461,-9.971,44.825,12.513,-0.624,0.781,"Freefall"],[10.758,149.565,81.175,-12.36,2.433,-10.312,38.285,12.234,-0.646,0.764,"Freefall"],[10.794,149.216,82.329,-11.957,2.419,-10.498,31.745,12.075,-0.656,0.755,"Freefall"],[10.828,148.861,83.264,-11.559,2.398,-10.796,25.205,11.809,-0.677,0.736,"Freefall"],[10.868,148.409,84.127,-11.068,2.398,-10.831,17.03,11.776,-0.677,0.736,"Freefall"],[10.902,148,84.613,-10.63,2.377,-10.993,9.672,11.626,-0.687,0.726,"Freefall"],[10.94,147.583,84.822,-10.198,2.37,-11.156,2.315,11.47,-0.697,0.717,"Freefall"],[10.976,147.211,84.777,-9.816,2.363,-11.156,-4.225,11.469,-0.697,0.717,"Freefall"],[11.01,146.837,84.513,-9.436,2.356,-11.236,-10.765,11.391,-0.702,0.712,"Freefall"],[11.043,146.457,84.032,-9.062,2.335,-11.468,-17.305,11.158,-0.717,0.697,"Freefall"],[11.077,146.072,83.332,-8.692,2.328,-11.549,-23.845,11.073,-0.722,0.692,"Freefall"],[11.11,145.635,82.285,-8.281,2.321,-11.701,-31.202,10.912,-0.731,0.682,"Freefall"],[11.147,145.242,81.122,-7.921,2.3,-11.917,-37.743,10.677,-0.746,0.666,"Freefall"],[11.181,144.843,79.741,-7.567,2.293,-12.002,-44.283,10.58,-0.75,0.661,"Freefall"],[11.216,144.389,77.927,-7.175,2.266,-12.211,-51.64,10.339,-0.764,0.645,"Freefall"],[11.252,143.977,76.084,-6.836,2.251,-12.431,-58.18,10.073,-0.777,0.629,"Freefall"],[11.287,143.562,74.022,-6.501,2.238,-12.502,-64.72,9.985,-0.782,0.624,"Freefall"],[11.32,143.09,71.582,-6.13,2.23,-12.565,-38.288,9.885,-0.786,0.618,"Landed"],[11.354,142.669,71.583,-5.804,2.223,-12.699,5.458,9.714,-0.794,0.607,"Landed"],[11.388,142.244,71.689,-5.483,2.216,-12.773,1.669,9.623,-0.799,0.602,"Running"],[11.425,141.818,71.712,-5.162,2.216,-12.775,0.177,9.624,-0.799,0.602,"Running"],[11.467,141.285,71.696,-4.761,2.216,-12.776,-0.342,9.625,-0.799,0.602,"Running"],[11.502,140.806,71.685,-4.4,2.216,-12.777,-0.272,9.626,-0.799,0.602,"Running"],[11.536,140.38,71.677,-4.079,2.216,-12.778,-0.228,9.627,-0.799,0.602,"Running"],[11.57,139.901,71.672,-3.718,2.216,-12.779,-0.038,9.627,-0.799,0.602,"Running"],[11.606,139.475,71.67,-3.397,2.209,-12.779,-0.056,9.627,-0.799,0.602,"Running"],[11.641,138.994,71.67,-3.039,2.209,-12.846,0.003,9.538,-0.803,0.596,"Running"],[11.675,138.565,71.671,-2.721,2.209,-12.846,0.059,9.538,-0.803,0.596,"Running"],[11.711,138.137,71.674,-2.403,2.209,-12.845,0.121,9.538,-0.803,0.596,"Running"],[11.75,137.602,71.681,-2.006,2.209,-12.845,0.192,9.537,-0.803,0.596,"Running"],[11.784,137.174,71.689,-1.688,2.209,-12.843,0.278,9.536,-0.803,0.596,"Running"],[11.82,136.692,71.701,-1.331,2.209,-12.842,0.35,9.535,-0.803,0.596,"Running"],[11.856,136.264,71.714,-1.013,2.209,-12.84,0.418,9.533,-0.803,0.596,"Running"],[11.89,135.837,71.729,-0.694,2.216,-12.775,0.502,9.617,-0.799,0.602,"Running"],[11.925,135.361,71.749,-0.33,2.23,-12.636,0.569,9.796,-0.79,0.613,"Running"],[11.959,134.94,71.77,-0.003,2.237,-12.572,0.648,9.871,-0.786,0.618,"Running"],[11.994,134.522,71.793,0.328,2.251,-12.493,0.72,9.968,-0.782,0.624,"Running"],[12.029,134.056,71.821,0.705,2.251,-12.418,0.79,10.054,-0.777,0.629,"Running"],[12.066,133.643,71.849,1.04,2.251,-12.415,0.868,10.051,-0.777,0.629,"Running"],[12.1,133.177,71.883,1.417,2.251,-12.411,0.952,10.048,-0.777,0.629,"Running"],[12.14,132.66,71.925,1.835,2.251,-12.407,1.028,10.044,-0.777,0.629,"Running"],[12.175,132.247,71.961,2.17,2.251,-12.402,1.114,10.041,-0.777,0.629,"Running"],[12.209,131.833,71.999,2.505,2.251,-12.4,1.176,10.039,-0.777,0.629,"Running"],[12.244,131.42,72.04,2.839,2.251,-12.394,1.241,10.034,-0.777,0.629,"Running"],[12.286,130.904,72.094,3.257,2.251,-12.389,1.341,10.03,-0.777,0.629,"Running"],[12.321,130.439,72.145,3.633,2.251,-12.384,1.411,10.026,-0.777,0.629,"Running"],[12.356,130.027,72.194,3.967,2.251,-12.378,1.487,10.021,-0.777,0.629,"Running"],[12.392,129.563,72.251,4.343,2.251,-12.372,1.566,10.016,-0.777,0.629,"Running"],[12.43,129.097,72.311,4.716,2.237,-12.434,1.632,9.924,-0.782,0.624,"Running"],[12.466,128.681,72.368,5.044,2.237,-12.496,1.717,9.831,-0.786,0.618,"Running"],[12.5,128.262,72.426,5.369,2.209,-12.663,1.78,9.602,-0.799,0.602,"Running"],[12.535,127.782,72.512,5.722,2.182,-12.969,3.581,9.242,-0.815,0.579,"Running"],[12.571,127.286,72.667,6.057,2.14,-13.375,3.616,8.706,-0.839,0.545,"Running"],[12.606,126.833,72.818,6.337,2.098,-13.756,4.77,8.161,-0.861,0.509,"Running"],[12.64,126.311,72.964,6.633,2.063,-13.993,3.426,7.758,-0.875,0.485,"Running"],[12.675,125.839,73.03,6.881,2.042,-14.249,1.154,7.277,-0.891,0.454,"Running"],[12.71,125.361,73.053,7.118,2.021,-14.403,0.556,6.968,-0.9,0.435,"Running"],[12.75,124.761,73.072,7.408,2.021,-14.406,0.318,6.962,-0.9,0.435,"Running"],[12.784,124.28,73.064,7.638,2.007,-14.454,0.147,6.862,-0.903,0.429,"Running"],[12.821,123.734,73.065,7.888,1.986,-14.594,-1.375,6.559,-0.912,0.41,"Running"],[12.856,123.246,73.057,8.102,1.979,-14.682,-0.158,6.358,-0.918,0.397,"Running"],[12.891,122.755,73.058,8.312,1.965,-14.756,0.056,6.186,-0.923,0.384,"Running"],[12.925,122.261,73.059,8.513,1.944,-14.881,0.019,5.878,-0.931,0.365,"Running"],[12.96,121.702,73.06,8.731,1.937,-14.936,0.005,5.738,-0.934,0.358,"Running"],[12.995,121.203,73.06,8.919,1.916,-15.002,0.002,5.563,-0.939,0.345,"Running"],[13.03,120.638,73.06,9.12,1.902,-15.124,0.001,5.223,-0.946,0.325,"Running"],[13.065,120.133,73.06,9.29,1.888,-15.187,0.001,5.035,-0.95,0.312,"Running"],[13.1,119.561,73.06,9.474,1.867,-15.268,0.001,4.785,-0.954,0.299,"Running"],[13.141,118.987,73.06,9.647,1.846,-15.353,0.001,4.503,-0.96,0.279,"Running"],[13.175,118.474,73.06,9.792,1.839,-15.415,0.001,4.288,-0.964,0.265,"Running"],[13.209,117.895,73.06,9.95,1.825,-15.455,0.001,4.14,-0.966,0.259,"Running"],[13.245,117.378,73.06,10.08,1.805,-15.553,0.001,3.753,-0.973,0.232,"Running"],[13.279,116.793,73.06,10.215,1.784,-15.615,0.001,3.491,-0.976,0.218,"Running"],[13.314,116.271,73.04,10.324,1.763,-15.702,-2.452,3.073,-0.982,0.191,"Running"],[13.35,115.746,72.918,10.42,1.735,-15.766,-0.103,2.728,-0.985,0.17,"Running"],[13.39,115.088,72.893,10.524,1.707,-15.83,-2.358,2.323,-0.99,0.143,"Running"],[13.425,114.559,72.81,10.591,1.672,-15.908,-1.819,1.707,-0.995,0.101,"Running"],[13.459,113.961,72.813,10.644,1.637,-15.956,0.272,1.189,-0.997,0.073,"Running"],[13.493,113.428,72.818,10.67,1.588,-15.994,0.094,0.425,-1,0.024,"Running"],[13.529,112.829,72.82,10.671,1.539,-15.998,0.024,-0.26,-1,-0.018,"Running"],[13.565,112.296,72.82,10.648,1.504,-15.974,0.007,-0.907,-0.998,-0.059,"Running"],[13.599,111.697,72.82,10.607,1.49,-15.957,0.002,-1.173,-0.997,-0.073,"Running"],[13.639,111.1,72.821,10.553,1.462,-15.922,0.068,-1.576,-0.995,-0.101,"Running"],[13.675,110.57,72.824,10.491,1.442,-15.872,0.1,-2.019,-0.992,-0.129,"Running"],[13.716,109.909,72.829,10.4,1.421,-15.836,0.132,-2.283,-0.99,-0.143,"Running"],[13.751,109.317,72.834,10.307,1.393,-15.77,0.098,-2.705,-0.985,-0.17,"Running"],[13.785,108.793,72.836,10.207,1.358,-15.666,0.031,-3.251,-0.979,-0.205,"Running"],[13.821,108.207,72.836,10.077,1.337,-15.593,0.008,-3.586,-0.974,-0.225,"Running"],[13.855,107.689,72.836,9.951,1.316,-15.515,0.002,-3.911,-0.969,-0.245,"Running"],[13.89,107.175,72.836,9.808,1.267,-15.346,0.001,-4.526,-0.958,-0.286,"Running"],[13.932,106.54,72.836,9.605,1.246,-15.2,0.001,-4.997,-0.95,-0.312,"Running"],[13.972,105.845,72.836,9.37,1.239,-15.13,0.001,-5.205,-0.945,-0.326,"Running"],[14.008,105.405,72.836,9.215,1.218,-15.056,0.001,-5.416,-0.941,-0.339,"Running"],[14.043,104.842,74.311,9.008,1.218,-15.015,48.095,-5.526,-0.938,-0.345,"Freefall"],[14.079,104.279,75.961,8.801,1.218,-15.015,40.737,-5.526,-0.938,-0.345,"Freefall"],[14.115,103.779,77.196,8.617,1.218,-15.015,34.197,-5.526,-0.938,-0.345,"Freefall"],[14.153,103.154,78.434,8.383,1.211,-14.976,26.022,-5.631,-0.936,-0.352,"Freefall"],[14.19,102.656,79.179,8.192,1.197,-14.937,19.482,-5.735,-0.934,-0.358,"Freefall"],[14.23,102.037,79.803,7.946,1.183,-14.819,11.307,-6.032,-0.926,-0.378,"Freefall"],[14.265,101.543,80.057,7.744,1.176,-14.773,4.767,-6.145,-0.923,-0.384,"Freefall"],[14.301,101.051,80.094,7.539,1.176,-14.771,-1.773,-6.15,-0.923,-0.384,"Freefall"],[14.341,100.375,79.788,7.253,1.169,-14.727,-10.765,-6.253,-0.92,-0.391,"Freefall"],[14.377,99.885,79.306,7.043,1.162,-14.684,-17.305,-6.355,-0.918,-0.397,"Freefall"],[14.417,99.273,78.398,6.778,1.162,-14.683,-25.48,-6.356,-0.918,-0.397,"Freefall"],[14.452,98.784,77.426,6.566,1.162,-14.683,-32.02,-6.356,-0.918,-0.397,"Landed"],[14.486,98.233,77.226,6.329,1.169,-14.721,3.275,-6.268,-0.92,-0.391,"Running"],[14.522,97.742,77.931,6.12,1.169,-14.727,51.365,-6.253,-0.92,-0.391,"Jumping"],[14.557,97.251,79.521,5.912,1.169,-14.727,44.825,-6.253,-0.92,-0.391,"Freefall"],[14.591,96.699,81.048,5.677,1.169,-14.727,37.467,-6.253,-0.92,-0.391,"Freefall"],[14.632,96.147,82.3,5.443,1.169,-14.727,30.11,-6.253,-0.92,-0.391,"Freefall"],[14.667,95.595,83.276,5.208,1.169,-14.727,22.752,-6.253,-0.92,-0.391,"Freefall"],[14.702,95.104,83.912,5,1.169,-14.727,16.212,-6.253,-0.92,-0.391,"Freefall"],[14.738,94.574,84.387,4.775,1.169,-12.534,11.218,-5.322,-0.92,-0.391,"Climbing"],[14.772,94.207,84.807,4.619,1.169,-7.598,11.2,-3.226,-0.92,-0.391,"Climbing"],[14.808,94.036,85.181,4.546,1.169,-3.21,11.2,-1.363,-0.92,-0.391,"Climbing"],[14.849,94.002,85.601,4.532,1.169,-0.009,11.2,-0.004,-0.92,-0.391,"Climbing"],[14.883,94.002,86.021,4.532,1.169,0,11.2,0,-0.92,-0.391,"Climbing"],[14.918,94.002,86.394,4.532,1.169,0,11.2,0,-0.92,-0.391,"Climbing"],[14.952,94.002,86.814,4.532,1.162,0,11.2,0,-0.918,-0.397,"Climbing"],[14.986,94.002,87.188,4.532,1.162,0,11.2,0,-0.918,-0.397,"Climbing"],[15.022,94.002,87.561,4.532,1.162,0,11.2,0,-0.918,-0.397,"Climbing"],[15.058,94.002,87.934,4.532,1.162,0,11.2,0,-0.918,-0.397,"Climbing"],[15.098,93.995,88.437,4.529,1.162,-1.094,9.565,-0.473,-0.918,-0.397,"Running"],[15.133,93.877,88.634,4.478,1.176,-5.483,3.025,-2.333,-0.923,-0.384,"Freefall"],[15.166,93.611,88.612,4.368,1.197,-9.92,-3.515,-4.073,-0.928,-0.371,"Freefall"],[15.201,93.169,88.614,4.199,1.232,-15.019,4.824,-5.434,-0.941,-0.339,"Landed"],[15.237,92.665,88.723,4.026,1.26,-15.207,1.99,-4.974,-0.952,-0.306,"Running"],[15.277,92.246,88.764,3.471,1.274,-7.412,0.383,-14.178,-0.463,-0.886,"Running"],[15.312,91.993,88.778,3.001,1.288,-7.701,0.802,-14.025,-0.482,-0.876,"Running"],[15.35,91.734,88.82,2.535,1.295,-7.804,1.658,-13.968,-0.488,-0.873,"Running"],[15.384,91.437,88.833,2.014,1.316,-8.081,1.562,-13.81,-0.506,-0.863,"Running"],[15.419,91.163,88.805,1.556,1.337,-8.345,-0.216,-13.651,-0.524,-0.852,"Running"],[15.453,90.88,88.811,1.104,1.365,-8.625,0.182,-13.476,-0.542,-0.841,"Running"],[15.495,90.508,88.869,0.551,1.393,-9.095,1.366,-13.164,-0.571,-0.821,"Running"],[15.528,90.16,88.896,0.062,1.414,-9.401,0.377,-12.947,-0.588,-0.809,"Running"],[15.564,89.884,88.902,-0.314,1.435,-9.491,0.131,-12.881,-0.599,-0.801,"Running"],[15.605,89.44,88.905,-0.898,1.442,-9.76,0.025,-12.678,-0.61,-0.792,"Running"],[15.641,89.114,88.848,-1.319,1.462,-9.899,-4.369,-12.57,-0.621,-0.784,"Running"],[15.675,88.736,88.791,-1.786,1.483,-10.185,0.727,-12.34,-0.637,-0.771,"Running"],[15.71,88.393,88.808,-2.194,1.483,-10.283,0.314,-12.258,-0.643,-0.766,"Running"],[15.745,88.05,88.849,-2.603,1.483,-10.283,1.887,-12.258,-0.643,-0.766,"Running"],[15.787,87.579,88.894,-3.164,1.455,-10.28,0.442,-12.287,-0.643,-0.766,"Running"],[15.82,87.236,88.902,-3.573,1.274,-10.259,0.145,-12.35,-0.643,-0.766,"Running"],[15.855,86.894,88.904,-3.982,1.133,-10.255,0.042,-12.325,-0.643,-0.766,"Running"],[15.889,86.551,88.905,-4.39,1.027,-10.256,0.012,-12.306,-0.643,-0.766,"Running"],[15.924,86.208,88.905,-4.799,0.947,-10.26,0.003,-12.292,-0.643,-0.766,"Running"],[15.959,85.78,88.905,-5.31,0.873,-10.265,0.001,-12.281,-0.643,-0.766,"Running"],[16,85.351,88.905,-5.821,0.821,-10.269,0,-12.273,-0.643,-0.766,"Running"],[16.035,85.008,88.905,-6.229,0.791,-10.272,0,-12.269,-0.643,-0.766,"Running"],[16.069,84.666,88.905,-6.638,0.769,-10.275,0,-12.266,-0.643,-0.766,"Running"],[16.105,84.323,88.905,-7.047,0.751,-10.277,0,-12.264,-0.643,-0.766,"Running"],[16.14,83.98,88.905,-7.455,0.738,-10.278,0,-12.262,-0.643,-0.766,"Running"],[16.175,83.552,88.905,-7.966,0.726,-10.28,0,-12.261,-0.643,-0.766,"Running"],[16.21,83.209,88.905,-8.375,0.719,-10.281,0.002,-12.26,-0.643,-0.766,"Running"],[16.244,82.866,88.919,-8.783,0.714,-10.281,0.875,-12.26,-0.643,-0.766,"Running"],[16.278,82.523,88.958,-9.192,0.71,-10.282,1.113,-12.259,-0.643,-0.766,"Running"],[16.313,82.181,89.014,-9.6,0.707,-10.282,2.153,-12.259,-0.643,-0.766,"Running"],[16.349,81.838,89.085,-10.009,0.705,-10.282,2.246,-12.259,-0.643,-0.766,"Running"],[16.383,81.409,89.151,-10.52,0.703,-10.283,1.258,-12.258,-0.643,-0.766,"Running"],[16.419,81.067,89.184,-10.928,0.702,-10.283,0.861,-12.258,-0.643,-0.766,"Running"],[16.458,80.638,89.201,-11.439,0.701,-10.283,0.208,-12.258,-0.643,-0.766,"Running"],[16.493,80.295,89.204,-11.848,0.7,-10.283,0.059,-12.258,-0.643,-0.766,"Running"],[16.529,79.953,89.205,-12.256,0.7,-10.283,0.016,-12.258,-0.643,-0.766,"Running"],[16.564,79.872,89.205,-12.352,0.699,-0.054,0.004,-0.064,0,0,"Running"],[16.599,79.872,89.205,-12.352,0.699,0,0.001,0,0,0,"Running"]]]==] },
		{ name = "Construction Course", frames = [==[[[0,51.534,15.004,-5.944,-2.712,0,0,0,0,0,"Running"],[0.036,51.534,15.004,-5.944,-2.712,0,0,0,0,0,"Running"],[0.076,51.585,15.656,-5.833,-2.712,2.45,51.365,5.352,0.416,0.909,"Jumping"],[0.112,51.723,17.429,-5.53,-2.712,4.682,44.007,10.228,0.416,0.909,"Freefall"],[0.145,51.916,18.773,-5.109,-2.712,6.569,37.467,14.35,0.416,0.909,"Freefall"],[0.179,52.138,19.9,-4.624,-2.712,6.66,30.927,14.548,0.416,0.909,"Freefall"],[0.214,52.36,20.808,-4.14,-2.712,6.66,24.387,14.548,0.416,0.909,"Freefall"],[0.249,52.61,21.569,-3.594,-2.712,6.66,17.03,14.548,0.416,0.909,"Freefall"],[0.284,52.832,22.014,-3.109,-2.712,6.66,10.49,14.548,0.416,0.909,"Freefall"],[0.32,53.054,22.241,-2.624,-2.712,6.66,3.95,14.548,0.416,0.909,"Freefall"],[0.356,53.303,22.236,-2.079,-2.712,6.66,-3.408,14.548,0.416,0.909,"Freefall"],[0.39,53.525,22,-1.594,-2.712,6.66,-9.948,14.548,0.416,0.909,"Freefall"],[0.425,53.775,21.474,-1.048,-2.712,6.66,-17.305,14.548,0.416,0.909,"Freefall"],[0.459,53.994,21.188,-0.571,-2.712,5.979,-0.147,13.06,0.416,0.909,"Landed"],[0.499,54.491,21.101,0.507,-2.712,12.499,-5.491,27.059,0.416,0.909,"Running"],[0.533,54.909,20.782,1.413,-2.712,12.556,-12.031,27.184,0.416,0.909,"Running"],[0.57,55.329,20.981,2.319,-2.712,12.64,8.494,27.145,0.423,0.906,"Running"],[0.604,55.751,21.263,3.223,-2.71,12.739,8.318,27.099,0.429,0.903,"Running"],[0.64,56.178,21.535,4.126,-2.706,12.849,8.111,27.046,0.435,0.9,"Running"],[0.679,56.72,21.846,5.257,-2.7,13.174,5.99,27.458,0.441,0.897,"Running"],[0.715,57.094,23.142,6.032,-2.695,10.659,48.912,22.019,0.448,0.894,"Freefall"],[0.748,57.448,24.823,6.756,-2.689,8.504,41.555,17.109,0.454,0.891,"Freefall"],[0.784,57.703,26.086,7.257,-2.684,7.363,35.015,14.221,0.46,0.888,"Freefall"],[0.818,57.948,27.13,7.73,-2.679,7.362,28.475,14.206,0.46,0.888,"Freefall"],[0.853,58.195,27.957,8.203,-2.674,7.461,21.935,14.154,0.466,0.885,"Freefall"],[0.887,58.48,28.626,8.731,-2.667,7.653,14.577,14.051,0.479,0.878,"Freefall"],[0.923,58.775,29.02,9.254,-2.657,8.032,7.22,13.838,0.503,0.864,"Freefall"],[0.959,59.051,29.138,9.71,-2.642,8.506,0.68,13.552,0.533,0.846,"Freefall"],[0.994,59.343,29.038,10.156,-2.623,8.954,-5.86,13.26,0.562,0.827,"Freefall"],[1.029,59.686,28.665,10.648,-2.598,9.263,-13.218,13.046,0.579,0.815,"Freefall"],[1.07,60.042,28.016,11.131,-2.573,9.678,-20.575,12.741,0.607,0.794,"Freefall"],[1.103,60.372,27.207,11.55,-2.549,10.111,-27.115,12.4,0.635,0.773,"Freefall"],[1.139,60.757,26.037,12.01,-2.52,10.406,-34.473,12.153,0.651,0.759,"Freefall"],[1.173,61.151,24.81,12.463,-2.494,10.66,-9.449,11.933,0.666,0.746,"Landed"],[1.208,61.554,24.914,12.908,-2.47,10.755,3.473,11.847,0.672,0.741,"Running"],[1.243,61.919,24.975,13.296,-2.45,11.069,1.13,11.555,0.692,0.722,"Running"],[1.278,62.292,24.994,13.678,-2.43,11.308,0.328,11.32,0.707,0.707,"Running"],[1.312,62.673,24.999,14.05,-2.409,11.553,0.094,11.071,0.722,0.692,"Running"],[1.346,63.065,25.001,14.412,-2.386,11.922,0.027,10.672,0.745,0.667,"Running"],[1.382,63.515,26.866,14.809,-2.36,12.073,46.46,10.499,0.755,0.656,"Freefall"],[1.417,63.919,28.292,15.157,-2.34,12.148,39.92,10.413,0.759,0.651,"Freefall"],[1.451,64.325,29.5,15.502,-2.324,12.22,33.38,10.328,0.764,0.646,"Freefall"],[1.492,64.837,30.703,15.929,-2.306,12.292,25.205,10.243,0.768,0.64,"Freefall"],[1.526,65.25,31.421,16.268,-2.294,12.43,18.665,10.075,0.777,0.629,"Freefall"],[1.564,65.719,31.967,16.641,-2.28,12.632,11.307,9.82,0.79,0.613,"Freefall"],[1.598,66.142,32.222,16.966,-2.267,12.71,4.767,9.719,0.794,0.607,"Freefall"],[1.633,66.623,32.247,17.325,-2.202,12.901,-2.59,9.463,0.807,0.591,"Freefall"],[1.668,67.055,32.038,17.637,-2.189,13.032,-9.13,9.283,0.815,0.579,"Freefall"],[1.703,67.49,31.611,17.946,-2.189,13.041,-15.67,9.269,0.815,0.579,"Freefall"],[1.737,67.979,30.87,18.294,-2.189,13.041,-23.028,9.269,0.815,0.579,"Freefall"],[1.776,68.472,29.854,18.636,-2.168,13.224,-30.385,9.007,0.827,0.562,"Freefall"],[1.81,68.915,28.718,18.933,-2.147,13.354,-36.925,8.814,0.835,0.551,"Freefall"],[1.846,69.445,27.454,19.276,-2.119,17.65,-5.997,11.459,0.85,0.527,"Landed"],[1.881,70.339,27.439,19.854,-2.091,25.206,-0.001,16.094,0.864,0.503,"Landed"],[1.917,71.184,27.304,20.382,-2.063,25.44,-7.126,15.718,0.878,0.479,"Running"],[1.951,72.035,27.169,20.901,-2.049,25.546,4.588,15.523,0.885,0.466,"Running"],[1.987,72.889,27.403,21.414,-2.035,25.645,7.693,15.337,0.891,0.454,"Running"],[2.021,73.856,27.697,21.978,-1.993,25.922,7.904,14.78,0.909,0.416,"Running"],[2.056,74.73,27.943,22.464,-1.958,26.508,5.938,14.458,0.923,0.384,"Running"],[2.09,75.669,29.808,22.964,-1.896,23.222,46.46,11.891,0.945,0.326,"Freefall"],[2.126,76.377,31.234,23.301,-1.84,19.698,39.92,8.683,0.96,0.279,"Freefall"],[2.167,77.107,32.71,23.56,-1.791,15.911,31.745,4.102,0.974,0.225,"Freefall"],[2.208,77.761,33.845,23.696,-1.749,15.723,23.57,2.963,0.983,0.184,"Freefall"],[2.242,78.286,34.508,23.788,-1.728,15.784,17.03,2.62,0.987,0.163,"Freefall"],[2.276,78.813,34.953,23.869,-1.714,15.834,10.49,2.299,0.99,0.143,"Freefall"],[2.312,79.407,35.193,23.952,-1.7,15.852,3.132,2.173,0.991,0.136,"Freefall"],[2.346,79.937,35.175,24.018,-1.686,15.893,-3.408,1.843,0.993,0.115,"Freefall"],[2.381,80.533,34.894,24.084,-1.679,15.906,-10.765,1.729,0.994,0.108,"Freefall"],[2.418,81.063,34.413,24.142,-1.679,15.906,-17.305,1.729,0.994,0.108,"Freefall"],[2.452,81.593,33.713,24.199,-1.679,15.906,-23.845,1.729,0.994,0.108,"Freefall"],[2.486,82.123,32.796,24.257,-1.679,15.906,-30.385,1.729,0.994,0.108,"Freefall"],[2.526,82.786,31.342,24.329,-1.679,15.906,-38.56,1.729,0.994,0.108,"Freefall"],[2.562,83.383,29.743,24.394,-1.679,15.906,-45.918,1.729,0.994,0.108,"Landed"],[2.597,83.913,29.672,24.452,-1.679,15.906,5.008,1.729,0.994,0.108,"Running"],[2.631,84.443,29.78,24.509,-1.679,15.906,1.95,1.729,0.994,0.108,"Running"],[2.668,85.04,29.818,24.574,-1.679,15.906,0.507,1.729,0.994,0.108,"Running"],[2.703,85.636,29.827,24.639,-1.679,15.906,0.129,1.729,0.994,0.108,"Running"],[2.738,86.166,29.83,24.696,-1.679,15.906,0.038,1.729,0.994,0.108,"Running"],[2.777,86.829,29.83,24.772,-1.686,15.894,0.008,1.84,0.993,0.115,"Running"],[2.812,87.358,29.831,24.837,-1.693,15.881,0.002,1.951,0.993,0.122,"Running"],[2.847,87.887,29.831,24.906,-1.714,15.852,0.001,2.171,0.991,0.136,"Running"],[2.888,88.547,29.831,25.003,-1.721,15.82,0,2.391,0.989,0.15,"Running"],[2.922,89.073,29.831,25.087,-1.735,15.785,0,2.613,0.987,0.163,"Running"],[2.956,89.665,29.831,25.188,-1.742,15.766,0,2.724,0.985,0.17,"Running"],[2.992,90.19,29.831,25.279,-1.742,15.766,0,2.724,0.985,0.17,"Running"],[3.027,90.716,29.831,25.37,-1.742,15.766,0,2.724,0.985,0.17,"Running"],[3.063,91.307,29.831,25.472,-1.742,15.766,0,2.724,0.985,0.17,"Running"],[3.097,91.898,29.831,25.574,-1.742,15.766,0,2.724,0.985,0.17,"Running"],[3.133,92.424,29.831,25.664,-1.735,15.782,0,2.63,0.987,0.163,"Running"],[3.166,92.95,29.831,25.749,-1.728,15.803,0,2.505,0.988,0.156,"Running"],[3.2,93.478,29.831,25.83,-1.721,15.82,0,2.394,0.989,0.15,"Running"],[3.236,94.005,31.305,25.909,-1.721,15.82,48.095,2.394,0.989,0.15,"Freefall"],[3.272,94.598,32.955,25.999,-1.721,15.82,40.737,2.394,0.989,0.15,"Freefall"],[3.306,95.126,34.191,26.079,-1.721,15.82,34.197,2.394,0.989,0.15,"Freefall"],[3.34,95.719,35.32,26.169,-1.721,15.82,26.84,2.394,0.989,0.15,"Freefall"],[3.375,96.246,36.092,26.249,-1.721,15.82,20.3,2.394,0.989,0.15,"Freefall"],[3.41,96.738,36.646,26.385,-1.747,13.675,13.76,5.966,0.593,0.805,"Freefall"],[3.444,97.136,36.982,26.643,-1.754,10.165,7.22,8.933,-0.15,0.989,"Freefall"],[3.479,97.398,37.1,26.979,-1.754,6.021,0.68,11.228,-0.15,0.989,"Freefall"],[3.513,97.407,37.334,27.506,-1.716,-2.216,8.037,15.367,-0.143,0.99,"Landed"],[3.549,97.327,37.866,28.084,-1.693,-2.117,52.182,15.43,-0.129,0.992,"Jumping"],[3.584,97.344,39.482,28.575,-1.71,2.53,45.642,14.307,0.632,0.775,"Freefall"],[3.618,97.532,41.041,29.055,-1.585,6.655,38.285,11.175,1,0.031,"Freefall"],[3.658,97.852,42.323,29.387,-1.512,10.005,30.927,6.988,0.999,-0.052,"Freefall"],[3.693,98.237,43.231,29.547,-1.442,12.741,24.387,3.087,0.993,-0.115,"Freefall"],[3.729,98.77,43.993,29.566,-1.387,15.26,17.03,-1.643,0.985,-0.17,"Freefall"],[3.764,99.291,44.438,29.468,-1.358,15.665,10.49,-3.253,0.979,-0.204,"Freefall"],[3.798,99.812,44.665,29.353,-1.344,15.6,3.95,-3.557,0.974,-0.225,"Freefall"],[3.832,100.332,44.674,29.233,-1.344,15.59,-2.59,-3.598,0.974,-0.225,"Freefall"],[3.866,100.916,44.423,29.098,-1.344,15.59,-9.948,-3.598,0.974,-0.225,"Landed"],[3.901,101.436,43.969,28.978,-1.344,15.59,-16.488,-3.598,0.974,-0.225,"Landed"],[3.935,102.02,43.772,28.84,-1.337,15.565,1.596,-3.707,0.973,-0.232,"Running"],[3.972,102.538,43.812,28.714,-1.323,15.538,0.74,-3.815,0.971,-0.238,"Running"],[4.007,103.055,43.83,28.583,-1.323,15.511,1.349,-3.924,0.969,-0.245,"Running"],[4.041,103.637,43.927,28.435,-1.316,15.488,2.897,-4.017,0.968,-0.252,"Running"],[4.076,104.152,43.888,28.297,-1.295,15.427,-4.238,-4.242,0.964,-0.265,"Running"],[4.111,104.663,43.624,28.147,-1.26,15.303,-10.778,-4.67,0.956,-0.292,"Running"],[4.146,105.234,43.436,27.96,-1.232,15.136,-6.197,-5.187,0.946,-0.326,"Running"],[4.18,105.735,43.119,27.778,-1.197,14.947,-9.197,-5.707,0.934,-0.358,"Running"],[4.215,106.229,43.103,27.577,-1.155,14.704,1.157,-6.308,0.918,-0.397,"Running"],[4.25,106.776,43.136,27.331,-1.142,14.549,0.669,-6.657,0.909,-0.416,"Running"],[4.285,107.261,43.157,27.109,-1.142,14.548,0.564,-6.66,0.909,-0.416,"Running"],[4.32,107.806,43.178,26.859,-1.142,14.548,0.506,-6.66,0.909,-0.416,"Running"],[4.354,108.291,43.187,26.637,-1.142,14.548,0.17,-6.66,0.909,-0.416,"Running"],[4.388,108.776,43.19,26.415,-1.142,14.548,0.051,-6.66,0.909,-0.416,"Running"],[4.422,109.261,44.054,26.193,-1.142,14.548,50.547,-6.66,0.909,-0.416,"Freefall"],[4.46,109.807,45.796,25.944,-1.148,14.592,43.19,-6.563,0.912,-0.41,"Freefall"],[4.494,110.294,47.113,25.728,-1.162,14.639,36.65,-6.457,0.915,-0.403,"Freefall"],[4.53,110.845,48.334,25.49,-1.169,14.722,29.292,-6.265,0.921,-0.391,"Freefall"],[4.57,111.4,49.28,25.26,-1.19,14.84,21.935,-5.982,0.929,-0.371,"Freefall"],[4.603,111.897,49.888,25.067,-1.211,14.975,15.395,-5.635,0.936,-0.352,"Freefall"],[4.637,112.459,50.312,24.859,-1.225,15.049,8.037,-5.434,0.941,-0.339,"Freefall"],[4.673,112.962,50.457,24.681,-1.239,15.126,1.497,-5.214,0.946,-0.326,"Freefall"],[4.715,113.594,50.332,24.467,-1.253,15.165,-6.678,-5.102,0.948,-0.319,"Freefall"],[4.749,114.164,49.929,24.28,-1.253,15.2,-14.035,-4.996,0.95,-0.312,"Freefall"],[4.785,114.67,49.338,24.113,-1.253,15.2,-20.575,-4.996,0.95,-0.312,"Freefall"],[4.819,115.177,48.53,23.947,-1.253,15.2,-27.115,-4.996,0.95,-0.312,"Freefall"],[4.855,115.747,47.36,23.759,-1.253,15.2,-34.473,-4.996,0.95,-0.312,"Freefall"],[4.896,116.375,46.495,23.553,-1.253,14.907,-0.286,-4.9,0.95,-0.312,"Landed"],[4.931,116.872,46.478,23.39,-1.253,14.905,-3.75,-4.899,0.95,-0.312,"Running"],[4.972,117.493,46.074,23.185,-1.253,14.905,-13.422,-4.899,0.95,-0.312,"Running"],[5.006,118.052,45.76,23.002,-1.253,14.905,1.45,-4.899,0.95,-0.312,"Running"],[5.04,118.548,45.854,22.838,-1.253,14.905,3.119,-4.899,0.95,-0.312,"Running"],[5.075,119.045,45.959,22.675,-1.253,14.905,3.142,-4.899,0.95,-0.312,"Running"],[5.109,119.542,46.064,22.512,-1.253,14.905,3.136,-4.899,0.95,-0.312,"Running"],[5.144,120.101,46.181,22.328,-1.253,14.905,3.133,-4.899,0.95,-0.312,"Running"],[5.181,120.598,46.286,22.165,-1.253,14.905,3.138,-4.899,0.95,-0.312,"Running"],[5.222,121.219,46.417,21.961,-1.253,14.905,3.264,-4.899,0.95,-0.312,"Running"],[5.262,121.84,46.559,21.756,-1.253,14.905,3.438,-4.899,0.95,-0.312,"Running"],[5.298,122.337,46.676,21.593,-1.253,14.905,3.522,-4.899,0.95,-0.312,"Running"],[5.339,122.961,48.009,21.388,-1.253,15.184,48.912,-4.991,0.95,-0.312,"Freefall"],[5.374,123.531,49.69,21.201,-1.253,15.2,41.555,-4.996,0.95,-0.312,"Freefall"],[5.409,124.037,50.952,21.034,-1.253,15.2,35.015,-4.996,0.95,-0.312,"Freefall"],[5.443,124.544,51.997,20.868,-1.253,15.2,28.475,-4.996,0.95,-0.312,"Freefall"],[5.478,125.114,52.911,20.68,-1.253,15.2,21.117,-4.996,0.95,-0.312,"Freefall"],[5.514,125.621,53.492,20.514,-1.253,15.2,14.577,-4.996,0.95,-0.312,"Freefall"],[5.55,126.191,53.886,20.326,-1.253,15.2,7.22,-4.996,0.95,-0.312,"Freefall"],[5.584,126.697,54.004,20.16,-1.253,15.2,0.68,-4.996,0.95,-0.312,"Freefall"],[5.618,127.204,53.904,19.993,-1.253,15.2,-5.86,-4.996,0.95,-0.312,"Freefall"],[5.653,127.711,53.586,19.827,-1.253,15.2,-12.4,-4.996,0.95,-0.312,"Freefall"],[5.687,128.28,52.968,19.637,-1.246,15.165,-19.758,-5.102,0.948,-0.319,"Freefall"],[5.722,128.785,52.186,19.466,-1.239,15.131,-26.298,-5.203,0.946,-0.326,"Freefall"],[5.757,129.351,51.047,19.268,-1.232,15.092,-33.655,-5.313,0.943,-0.332,"Freefall"],[5.792,129.853,49.803,19.087,-1.218,15.022,-40.195,-5.509,0.939,-0.345,"Freefall"],[5.827,130.348,49.174,18.903,-1.197,14.674,-0.316,-5.587,0.934,-0.358,"Landed"],[5.861,130.893,49.133,18.681,-1.155,14.426,-5.781,-6.219,0.918,-0.397,"Running"],[5.896,131.369,48.809,18.459,-1.093,14.103,-12.604,-7.001,0.894,-0.448,"Running"],[5.932,131.829,48.662,18.207,-1.016,13.598,2.04,-7.929,0.861,-0.509,"Running"],[5.971,132.381,49.316,17.843,-0.883,13.023,51.365,-8.934,0.79,-0.613,"Jumping"],[6.007,132.782,50.906,17.495,-0.779,11.544,44.825,-11.077,0.717,-0.697,"Freefall"],[6.049,133.238,52.586,17.009,-0.709,10.57,36.65,-12.011,0.656,-0.755,"Freefall"],[6.082,133.621,53.807,16.546,-0.667,9.987,29.292,-12.5,0.624,-0.781,"Freefall"],[6.116,133.947,54.661,16.124,-0.646,9.72,22.752,-12.709,0.607,-0.794,"Freefall"],[6.152,134.265,55.297,15.696,-0.618,9.455,16.212,-12.907,0.591,-0.807,"Freefall"],[6.187,134.605,55.752,15.202,-0.57,8.826,8.855,-13.345,0.551,-0.835,"Freefall"],[6.223,134.888,55.924,14.75,-0.541,8.283,2.315,-13.689,0.515,-0.857,"Freefall"],[6.256,135.192,55.788,14.235,-0.527,7.999,-8.668,-13.736,0.503,-0.864,"Landed"],[6.291,135.459,55.376,13.777,-0.52,7.996,-15.208,-13.737,0.503,-0.864,"Running"],[6.326,135.722,54.746,13.317,-0.52,7.906,-21.748,-13.802,0.497,-0.868,"Running"],[6.359,135.987,54.501,12.854,-0.52,7.952,0.142,-13.883,0.497,-0.868,"Running"],[6.394,136.252,55.574,12.392,-0.52,7.952,49.73,-13.884,0.497,-0.868,"Freefall"],[6.428,136.551,57.285,11.871,-0.52,7.952,42.372,-13.884,0.497,-0.868,"Freefall"],[6.463,136.816,58.575,11.408,-0.52,7.952,35.832,-13.884,0.497,-0.868,"Freefall"],[6.498,137.114,59.766,10.887,-0.52,7.952,28.475,-13.884,0.497,-0.868,"Freefall"],[6.534,137.379,60.592,10.425,-0.52,7.952,21.935,-13.884,0.497,-0.868,"Freefall"],[6.57,137.644,61.201,9.962,-0.52,7.952,15.395,-13.884,0.497,-0.868,"Freefall"],[6.606,137.943,61.625,9.441,-0.52,7.952,8.037,-13.884,0.497,-0.868,"Freefall"],[6.641,138.241,61.773,8.921,-0.527,7.952,0.68,-13.884,0.497,-0.868,"Freefall"],[6.675,138.475,61.697,8.517,-0.534,8.049,-5.043,-13.828,0.503,-0.864,"Freefall"],[6.716,138.818,61.3,7.945,-0.548,8.332,-13.218,-13.659,0.521,-0.854,"Freefall"],[6.755,139.171,60.562,7.38,-0.569,8.615,-21.393,-13.482,0.539,-0.842,"Freefall"],[6.792,139.499,59.606,6.877,-0.59,8.887,-28.75,-13.305,0.556,-0.831,"Freefall"],[6.826,139.798,58.525,6.435,-0.597,8.994,-35.29,-13.233,0.562,-0.827,"Freefall"],[6.86,140.1,57.226,5.996,-0.611,9.173,-41.83,-13.11,0.574,-0.819,"Freefall"],[6.894,140.446,55.505,5.506,-0.625,9.268,-49.188,-13.043,0.579,-0.815,"Freefall"],[6.93,140.759,53.742,5.074,-0.632,9.45,-55.728,-12.911,0.591,-0.807,"Freefall"],[6.965,141.078,51.762,4.646,-0.646,9.629,-62.268,-12.778,0.602,-0.799,"Freefall"],[7,141.4,49.564,4.222,-0.66,9.717,-68.808,-12.711,0.607,-0.794,"Freefall"],[7.041,141.808,47.891,3.696,-0.66,9.782,6.92,-12.609,0.613,-0.79,"Landed"],[7.074,142.174,48.135,3.223,-0.66,9.782,3.598,-12.609,0.613,-0.79,"Running"],[7.11,142.501,48.183,2.802,-0.66,9.782,0.302,-12.609,0.613,-0.79,"Running"],[7.144,142.867,48.144,2.33,-0.66,9.782,-1.151,-12.609,0.613,-0.79,"Running"],[7.18,143.193,48.106,1.909,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.217,143.56,48.062,1.437,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.25,143.886,48.024,1.016,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.285,144.212,47.986,0.596,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.321,144.579,47.942,0.123,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.36,144.946,47.899,-0.35,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.395,145.313,47.856,-0.823,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.429,145.639,47.818,-1.243,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.466,145.965,47.779,-1.663,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.501,146.332,47.736,-2.136,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.535,146.658,47.698,-2.556,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.569,146.984,47.659,-2.977,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.604,147.35,47.616,-3.45,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.638,147.677,47.578,-3.87,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.68,148.084,47.53,-4.395,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.714,148.41,47.491,-4.815,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.75,148.777,47.448,-5.288,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.786,149.103,47.41,-5.709,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.82,149.429,47.371,-6.129,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.86,149.837,47.323,-6.654,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.894,150.203,47.28,-7.127,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.93,150.529,47.242,-7.547,-0.66,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[7.965,150.856,47.203,-7.968,-0.653,9.782,-1.152,-12.609,0.613,-0.79,"Running"],[8,151.219,47.158,-8.443,-0.653,9.691,-1.204,-12.674,0.607,-0.794,"Running"],[8.036,151.54,47.117,-8.867,-0.646,9.6,-1.256,-12.738,0.602,-0.799,"Running"],[8.077,151.937,47.063,-9.399,-0.632,9.509,-1.308,-12.801,0.596,-0.803,"Running"],[8.11,152.289,47.012,-9.883,-0.625,9.326,-1.41,-12.925,0.585,-0.811,"Running"],[8.146,152.595,46.962,-10.317,-0.604,9.057,-1.558,-13.098,0.568,-0.823,"Running"],[8.18,152.894,46.908,-10.755,-0.597,8.948,-1.617,-13.165,0.562,-0.827,"Running"],[8.216,153.192,46.854,-11.194,-0.59,8.858,-1.665,-13.22,0.556,-0.831,"Running"],[8.251,153.524,46.791,-11.69,-0.59,8.853,-1.668,-13.223,0.556,-0.831,"Running"],[8.285,153.819,46.736,-12.131,-0.59,8.853,-1.668,-13.223,0.556,-0.831,"Running"],[8.321,154.151,46.673,-12.627,-0.59,8.853,-1.668,-13.223,0.556,-0.831,"Running"],[8.36,154.482,46.611,-13.123,-0.59,8.853,-1.668,-13.223,0.556,-0.831,"Running"],[8.396,154.814,46.548,-13.619,-0.59,8.853,-1.668,-13.223,0.556,-0.831,"Running"],[8.43,155.11,46.495,-14.06,-0.59,8.862,-1.509,-13.236,0.556,-0.831,"Running"],[8.464,155.442,46.438,-14.556,-0.59,8.862,-1.508,-13.236,0.556,-0.831,"Running"],[8.5,155.737,46.387,-14.997,-0.59,8.862,-1.51,-13.236,0.556,-0.831,"Running"],[8.534,156.033,46.337,-15.438,-0.59,8.862,-1.508,-13.236,0.556,-0.831,"Running"],[8.569,156.365,46.275,-15.934,-0.59,8.853,-1.668,-13.223,0.556,-0.831,"Running"],[8.605,156.66,46.235,-16.375,-0.59,8.853,-0.094,-13.223,0.556,-0.831,"Running"],[8.646,157.029,46.161,-16.926,-0.59,8.853,-3.302,-13.223,0.556,-0.831,"Running"],[8.681,157.361,45.884,-17.422,-0.59,8.853,-10.66,-13.223,0.556,-0.831,"Running"],[8.715,157.656,45.406,-17.862,-0.59,8.853,-17.2,-13.223,0.556,-0.831,"Running"],[8.757,157.987,44.607,-18.358,-0.59,8.853,-24.557,-13.223,0.556,-0.831,"Running"],[8.798,158.358,43.397,-18.912,-0.59,8.902,-32.732,-13.295,0.556,-0.831,"Freefall"],[8.831,158.655,42.183,-19.355,-0.59,8.902,-39.272,-13.295,0.556,-0.831,"Freefall"],[8.868,159.026,40.36,-19.909,-0.59,8.902,-47.447,-13.295,0.556,-0.831,"Freefall"],[8.905,159.323,38.655,-20.352,-0.59,8.902,-53.987,-13.295,0.556,-0.831,"Freefall"],[8.939,159.619,36.733,-20.796,-0.59,8.902,-60.527,-13.295,0.556,-0.831,"Freefall"],[8.977,159.953,34.31,-21.294,-0.59,8.902,-67.885,-13.295,0.556,-0.831,"Freefall"],[9.012,160.287,31.611,-21.793,-0.59,8.902,-75.242,-13.295,0.556,-0.831,"Freefall"],[9.048,160.621,28.636,-22.291,-0.59,8.902,-82.6,-13.295,0.556,-0.831,"Freefall"],[9.084,160.918,25.76,-22.734,-0.59,8.902,-89.14,-13.295,0.556,-0.831,"Freefall"],[9.119,161.215,22.666,-23.178,-0.583,8.902,-95.68,-13.295,0.556,-0.831,"Freefall"],[9.16,161.582,18.492,-23.734,-0.583,8.809,-103.855,-13.357,0.551,-0.835,"Freefall"],[9.201,161.949,14.549,-24.291,-0.583,8.809,-27.509,-13.357,0.551,-0.835,"Landed"],[9.235,162.24,14.747,-24.737,-0.569,8.657,8.959,-13.456,0.539,-0.842,"Running"],[9.271,162.56,14.935,-25.245,-0.548,8.434,2.658,-13.597,0.527,-0.85,"Running"],[9.31,162.904,14.988,-25.816,-0.527,8.159,0.587,-13.763,0.509,-0.861,"Running"],[9.346,163.164,14.998,-26.281,-0.478,7.498,0.174,-14.134,0.466,-0.885,"Running"],[9.381,163.425,15.002,-26.821,-0.408,6.494,0.044,-14.622,0.404,-0.915,"Running"],[9.418,163.631,15.002,-27.314,-0.388,6.049,0.013,-14.813,0.378,-0.926,"Running"],[9.457,163.855,15.876,-27.87,-0.381,5.948,51.365,-14.853,0.371,-0.928,"Freefall"],[9.491,164.078,17.649,-28.427,-0.381,5.943,44.007,-14.855,0.371,-0.928,"Freefall"],[9.526,164.276,18.993,-28.922,-0.381,5.943,37.467,-14.855,0.371,-0.928,"Freefall"],[9.563,164.499,20.245,-29.479,-0.381,5.943,30.11,-14.855,0.371,-0.928,"Freefall"],[9.597,164.697,21.126,-29.975,-0.381,5.943,23.57,-14.855,0.371,-0.928,"Freefall"],[9.632,164.92,21.856,-30.532,-0.381,5.943,16.212,-14.855,0.371,-0.928,"Freefall"],[9.673,165.143,22.311,-31.089,-0.381,5.943,8.855,-14.855,0.371,-0.928,"Freefall"],[9.709,165.366,22.49,-31.646,-0.381,5.943,1.497,-14.855,0.371,-0.928,"Freefall"],[9.743,165.564,22.417,-32.141,-0.381,5.943,-5.043,-14.855,0.371,-0.928,"Freefall"],[9.783,165.807,22.02,-32.762,-0.36,5.737,-13.218,-14.936,0.358,-0.934,"Freefall"],[9.82,165.992,21.456,-33.262,-0.332,5.361,-19.758,-15.075,0.332,-0.943,"Freefall"],[9.854,166.158,20.675,-33.769,-0.276,4.66,-26.298,-15.306,0.286,-0.958,"Freefall"],[9.887,166.311,19.536,-34.349,-0.221,3.637,-33.655,-15.581,0.225,-0.974,"Freefall"],[9.922,166.42,19.013,-34.871,-0.171,2.994,32.177,-15.717,0.184,-0.983,"Landed"],[9.957,166.515,20.06,-35.463,-0.136,2.301,16.967,-15.834,0.143,-0.99,"Landed"],[9.992,166.586,21.304,-35.992,-0.115,1.888,50.547,-15.888,0.115,-0.993,"Freefall"],[10.028,166.639,22.866,-36.522,-0.087,1.403,44.007,-15.938,0.087,-0.996,"Freefall"],[10.063,166.686,24.363,-37.121,-0.06,1.078,36.65,-15.964,0.066,-0.998,"Freefall"],[10.098,166.715,25.462,-37.653,-0.052,0.839,30.11,-15.978,0.052,-0.999,"Freefall"],[10.142,166.749,26.529,-38.319,-0.045,0.733,21.935,-15.983,0.045,-0.999,"Freefall"],[10.178,166.774,27.256,-38.985,-0.025,0.409,13.76,-15.995,0.024,-1,"Freefall"],[10.213,166.787,27.592,-39.518,-0.025,0.392,7.22,-15.995,0.024,-1,"Freefall"],[10.251,166.799,27.709,-40.118,-0.018,0.281,-0.138,-15.998,0.018,-1,"Freefall"],[10.285,166.806,27.582,-40.651,-0.004,0.169,-6.678,-15.999,0.011,-1,"Freefall"],[10.319,166.806,27.179,-41.251,0.017,-0.15,-14.035,-15.999,-0.01,-1,"Freefall"],[10.353,166.794,26.588,-41.785,0.038,-0.497,-20.575,-15.992,-0.031,-1,"Freefall"],[10.388,166.768,25.78,-42.317,0.066,-0.931,-27.115,-15.973,-0.059,-0.998,"Freefall"],[10.422,166.734,25.472,-42.79,0.087,-1.074,-0.08,-13.432,-0.08,-0.997,"Landed"],[10.459,166.682,25.873,-43.31,0.115,-1.609,53,-14.129,-0.115,-0.993,"Jumping"],[10.494,166.616,27.518,-43.823,0.136,-2.163,46.46,-15.849,-0.136,-0.991,"Freefall"],[10.535,166.525,29.266,-44.483,0.136,-2.17,38.285,-15.852,-0.136,-0.991,"Freefall"],[10.575,166.435,30.674,-45.144,0.136,-2.17,30.11,-15.852,-0.136,-0.991,"Freefall"],[10.61,166.363,31.555,-45.672,0.136,-2.17,23.57,-15.852,-0.136,-0.991,"Freefall"],[10.643,166.281,32.286,-46.267,0.136,-2.17,16.212,-15.852,-0.136,-0.991,"Freefall"],[10.68,166.206,32.703,-46.795,0.157,-2.376,9.672,-15.823,-0.149,-0.989,"Freefall"],[10.716,166.107,32.913,-47.387,0.185,-2.815,2.315,-15.75,-0.177,-0.984,"Freefall"],[10.756,165.996,32.846,-47.976,0.192,-3.046,-5.043,-15.707,-0.191,-0.982,"Freefall"],[10.789,165.878,32.504,-48.565,0.199,-3.161,-12.4,-15.685,-0.198,-0.98,"Freefall"],[10.824,165.773,31.968,-49.087,0.199,-3.162,-18.94,-15.685,-0.198,-0.98,"Freefall"],[10.86,165.668,31.214,-49.61,0.206,-3.162,-25.48,-15.685,-0.198,-0.98,"Freefall"],[10.895,165.559,30.242,-50.132,0.206,-3.271,-32.02,-15.662,-0.204,-0.979,"Freefall"],[10.935,165.413,29.12,-50.832,0.213,-3.009,-0.746,-14.409,-0.204,-0.979,"Landed"],[10.973,165.298,29.118,-51.334,0.255,-3.762,0,-15.525,-0.238,-0.971,"Landed"],[11.008,165.162,29.891,-51.841,0.331,-4.656,51.365,-15.254,-0.312,-0.95,"Freefall"],[11.042,164.958,31.664,-52.405,0.373,-5.806,44.007,-14.909,-0.365,-0.931,"Freefall"],[11.082,164.728,33.161,-52.959,0.436,-6.473,36.65,-14.631,-0.41,-0.912,"Freefall"],[11.116,164.463,34.382,-53.498,0.492,-7.426,29.292,-14.172,-0.466,-0.885,"Freefall"],[11.152,164.203,35.236,-53.963,0.534,-8.008,22.752,-13.851,-0.503,-0.864,"Freefall"],[11.187,163.89,35.936,-54.475,0.582,-8.682,15.395,-13.439,-0.545,-0.839,"Freefall"],[11.222,163.587,36.326,-54.913,0.645,-9.425,8.855,-12.929,-0.591,-0.807,"Freefall"],[11.256,163.254,36.499,-55.33,0.715,-10.339,2.315,-12.21,-0.651,-0.759,"Freefall"],[11.291,162.898,36.453,-55.727,0.778,-11,-4.225,-11.618,-0.692,-0.722,"Freefall"],[11.325,162.515,36.19,-56.098,0.869,-11.928,-10.765,-10.662,-0.75,-0.661,"Freefall"],[11.36,162.051,35.633,-56.478,0.925,-12.65,-18.123,-9.796,-0.794,-0.607,"Freefall"],[11.394,161.565,34.8,-56.829,0.98,-13.212,-25.48,-9.024,-0.827,-0.562,"Freefall"],[11.429,161.116,33.828,-57.117,1.009,-13.537,-32.02,-8.529,-0.846,-0.533,"Freefall"],[11.463,160.68,33.467,-57.389,1.016,-12.856,-0.094,-7.973,-0.85,-0.527,"Landed"],[11.498,160.198,33.869,-57.688,1.016,-12.854,53,-7.971,-0.85,-0.527,"Jumping"],[11.535,159.75,35.513,-57.966,1.016,-13.597,46.46,-8.432,-0.85,-0.527,"Freefall"],[11.569,159.296,36.939,-58.247,1.016,-13.598,39.92,-8.432,-0.85,-0.527,"Freefall"],[11.605,158.787,38.283,-58.563,1.016,-13.598,32.562,-8.432,-0.85,-0.527,"Freefall"],[11.64,158.333,39.245,-58.844,1.016,-13.598,26.022,-8.432,-0.85,-0.527,"Freefall"],[11.675,157.823,40.068,-59.16,1.016,-13.598,18.665,-8.432,-0.85,-0.527,"Freefall"],[11.715,157.257,40.658,-59.512,1.016,-13.598,10.49,-8.432,-0.85,-0.527,"Freefall"],[11.749,156.804,40.885,-59.793,1.016,-13.598,3.95,-8.432,-0.85,-0.527,"Freefall"],[11.785,156.349,40.894,-60.072,1.03,-13.656,-2.59,-8.337,-0.854,-0.521,"Freefall"],[11.82,155.834,40.644,-60.38,1.037,-13.77,-9.948,-8.147,-0.861,-0.509,"Freefall"],[11.86,155.316,40.118,-60.682,1.051,-13.863,-17.305,-7.989,-0.868,-0.497,"Freefall"],[11.894,154.794,39.316,-60.978,1.064,-13.939,-24.663,-7.855,-0.871,-0.491,"Freefall"],[11.929,154.326,38.371,-61.233,1.085,-14.099,-31.203,-7.564,-0.881,-0.473,"Freefall"],[11.964,153.851,37.208,-61.477,1.113,-14.303,-37.743,-7.171,-0.894,-0.448,"Freefall"],[11.998,153.322,36.268,-61.732,1.134,-13.653,-0.827,-6.485,-0.903,-0.429,"Landed"],[12.032,152.864,36.266,-61.94,1.155,-13.803,0,-6.107,-0.915,-0.404,"Landed"],[12.068,152.402,36.003,-62.138,1.19,-13.929,-10.969,-5.808,-0.923,-0.384,"Running"],[12.103,151.934,35.909,-62.323,1.211,-14.096,1.783,-5.385,-0.936,-0.352,"Running"],[12.137,151.402,36.04,-62.517,1.239,-14.227,4.368,-5.028,-0.943,-0.332,"Running"],[12.171,150.926,36.201,-62.678,1.267,-14.362,5.031,-4.634,-0.952,-0.306,"Running"],[12.206,150.445,36.373,-62.826,1.288,-14.48,5.241,-4.257,-0.96,-0.279,"Running"],[12.242,149.899,36.571,-62.975,1.337,-14.631,5.273,-3.723,-0.969,-0.245,"Running"],[12.277,149.407,36.747,-63.081,1.407,-14.856,5.291,-2.768,-0.984,-0.177,"Running"],[12.313,148.846,36.945,-63.166,1.442,-14.999,5.239,-1.971,-0.992,-0.129,"Running"],[12.346,148.337,37.103,-63.226,1.476,-15.8,3.322,-1.633,-0.995,-0.101,"Running"],[12.382,147.816,37.776,-63.272,1.511,-15.544,52.182,-1.284,-0.998,-0.066,"Jumping"],[12.416,147.218,39.58,-63.303,1.539,-15.987,44.825,-0.632,-0.999,-0.038,"Freefall"],[12.452,146.685,40.951,-63.317,1.56,-15.997,38.285,-0.287,-1,-0.018,"Freefall"],[12.487,146.085,42.234,-63.324,1.56,-15.999,30.927,-0.169,-1,-0.011,"Freefall"],[12.528,145.418,43.335,-63.331,1.56,-15.999,22.752,-0.169,-1,-0.011,"Freefall"],[12.563,144.885,43.971,-63.336,1.56,-15.999,16.212,-0.169,-1,-0.011,"Freefall"],[12.605,144.218,44.459,-63.343,1.56,-15.999,8.037,-0.169,-1,-0.011,"Freefall"],[12.639,143.685,44.604,-63.349,1.56,-15.999,1.497,-0.169,-1,-0.011,"Freefall"],[12.679,143.018,44.479,-63.356,1.56,-15.999,-6.678,-0.169,-1,-0.011,"Freefall"],[12.713,142.485,44.134,-63.361,1.56,-15.999,-13.218,-0.169,-1,-0.011,"Freefall"],[12.748,141.986,43.571,-63.446,1.541,-14.154,-19.758,-4.558,-0.705,-0.71,"Freefall"],[12.782,141.499,42.677,-63.716,1.522,-12.097,-27.115,-9.501,-0.71,-0.705,"Freefall"],[12.818,141.114,41.65,-64.08,1.58,-11.432,-33.655,-11.206,-0.714,-0.7,"Landed"],[12.852,140.686,41.429,-64.5,1.581,-11.431,3.152,-11.195,-0.714,-0.7,"Running"],[12.888,140.305,41.499,-64.873,1.581,-11.431,1.268,-11.195,-0.714,-0.7,"Running"],[12.924,139.924,41.522,-65.246,1.581,-11.431,0.384,-11.195,-0.714,-0.7,"Running"],[12.958,139.495,41.529,-65.666,1.581,-11.431,0.097,-11.195,-0.714,-0.7,"Running"],[12.994,139.114,42.821,-66.038,1.56,-11.432,49.73,-11.195,-0.714,-0.7,"Freefall"],[13.028,138.733,44.356,-66.408,1.555,-11.433,43.19,-11.195,-0.714,-0.7,"Freefall"],[13.067,138.256,45.968,-66.87,1.529,-11.432,35.015,-11.195,-0.714,-0.7,"Freefall"],[13.103,137.828,47.128,-67.285,1.529,-11.432,27.657,-11.195,-0.714,-0.7,"Freefall"],[13.136,137.494,47.839,-67.608,1.569,-11.482,21.935,-11.145,-0.719,-0.695,"Freefall"],[13.174,137.058,48.508,-68.016,1.597,-11.784,14.577,-10.826,-0.738,-0.674,"Freefall"],[13.209,136.609,48.902,-68.41,1.598,-12.104,7.22,-10.464,-0.757,-0.653,"Freefall"],[13.245,136.199,49.02,-68.747,1.666,-12.441,0.68,-10.064,-0.779,-0.627,"Freefall"],[13.284,135.663,48.861,-69.137,1.73,-13.243,-7.495,-8.979,-0.829,-0.559,"Freefall"],[13.318,135.209,48.488,-69.412,1.834,-13.9,-14.035,-7.927,-0.873,-0.488,"Freefall"],[13.352,134.675,47.809,-69.679,1.891,-14.549,-21.393,-6.659,-0.911,-0.413,"Freefall"],[13.388,134.177,46.973,-69.862,2.05,-15.315,-27.933,-4.624,-0.959,-0.282,"Freefall"],[13.423,133.675,45.919,-69.895,2.264,-13.461,-34.473,6.588,-0.786,0.618,"Landed"],[13.458,133.235,45.683,-69.494,2.433,-10.959,2.986,11.655,-0.682,0.731,"Running"],[13.493,132.907,45.75,-69.074,2.566,-8.988,1.221,13.234,-0.556,0.831,"Running"],[13.527,132.606,45.774,-68.555,2.698,-7.23,0.318,14.272,-0.448,0.894,"Running"],[13.562,132.399,45.779,-68.064,2.817,-5.567,0.094,15,-0.345,0.938,"Running"],[13.597,132.241,45.761,-67.555,2.894,-4.574,-2.408,15.332,-0.259,0.966,"Running"],[13.631,132.088,45.558,-67.044,2.957,-4.572,-8.948,15.333,-0.198,0.98,"Running"],[13.666,131.95,46.237,-66.53,2.984,-2.913,50.547,15.716,-0.163,0.987,"Freefall"],[13.7,131.855,47.98,-65.937,2.984,-2.504,43.19,15.803,-0.156,0.988,"Freefall"],[13.735,131.772,49.297,-65.411,2.991,-2.435,36.65,15.814,-0.15,0.989,"Freefall"],[13.77,131.703,50.396,-64.882,3.047,-1.778,30.11,15.901,-0.108,0.994,"Freefall"],[13.81,131.645,51.463,-64.218,3.061,-1.285,21.935,15.948,-0.08,0.997,"Freefall"],[13.846,131.597,52.132,-63.62,3.061,-1.284,14.577,15.948,-0.08,0.997,"Freefall"],[13.88,131.554,52.496,-63.088,3.061,-1.284,8.037,15.948,-0.08,0.997,"Freefall"],[13.916,131.506,52.644,-62.49,3.061,-1.284,0.68,15.948,-0.08,0.997,"Freefall"],[13.951,131.463,52.544,-61.958,3.061,-1.284,-5.86,15.948,-0.08,0.997,"Freefall"],[13.992,131.413,52.551,-61.331,3.047,-1.045,11.043,12.979,-0.087,0.996,"Climbing"],[14.026,131.356,53.044,-60.859,2.95,-2.62,15.781,15.645,-0.17,0.985,"Running"],[14.061,131.194,53.369,-60.289,2.684,-5.847,3.544,14.702,-0.378,0.926,"Running"],[14.096,130.912,53.4,-59.848,2.356,-10.259,0.263,11.921,-0.661,0.75,"Running"],[14.131,130.517,53.321,-59.506,2.147,-12.688,-3.07,9.243,-0.815,0.579,"Running"],[14.165,130.009,54.12,-59.207,2.028,-14.21,50.547,7.252,-0.894,0.448,"Freefall"],[14.199,129.527,55.682,-58.979,1.987,-14.586,44.007,6.577,-0.912,0.41,"Freefall"],[14.235,129.034,57.026,-58.776,1.91,-14.942,37.467,5.719,-0.936,0.352,"Freefall"],[14.27,128.465,58.278,-58.587,1.847,-15.323,30.11,4.605,-0.958,0.286,"Freefall"],[14.306,127.948,59.159,-58.457,1.77,-15.626,23.57,3.436,-0.977,0.211,"Freefall"],[14.341,127.423,59.822,-58.362,1.694,-15.816,17.03,2.413,-0.99,0.143,"Freefall"],[14.38,126.759,60.344,-58.302,1.61,-15.977,8.855,0.861,-0.999,0.052,"Freefall"],[14.414,126.16,60.523,-58.278,1.609,-15.988,1.497,0.613,-0.999,0.038,"Freefall"],[14.45,125.627,60.45,-58.259,1.602,-15.992,-5.043,0.517,-1,0.031,"Freefall"],[14.491,124.96,60.053,-58.238,1.595,-15.995,-13.218,0.406,-1,0.024,"Freefall"],[14.525,124.427,59.49,-58.225,1.595,-15.995,-19.758,0.39,-1,0.024,"Freefall"],[14.562,123.827,58.596,-58.211,1.595,-15.995,-27.115,0.39,-1,0.024,"Freefall"],[14.597,123.294,57.569,-58.196,1.609,-15.992,-33.655,0.501,-1,0.031,"Freefall"],[14.631,122.761,56.325,-58.175,1.623,-15.985,-40.195,0.683,-0.999,0.045,"Freefall"],[14.666,122.162,54.664,-58.144,1.63,-15.973,-47.553,0.932,-0.998,0.059,"Freefall"],[14.701,121.63,53.067,-58.107,1.651,-15.95,-27.609,1.26,-0.997,0.08,"Landed"],[14.735,121.099,53.389,-58.058,1.679,-15.919,13.779,1.609,-0.995,0.101,"Running"],[14.769,120.569,54.424,-57.996,1.7,-15.874,50.547,2.006,-0.992,0.129,"Freefall"],[14.805,119.975,56.167,-57.917,1.707,-15.852,43.19,2.17,-0.991,0.136,"Freefall"],[14.839,119.446,57.484,-57.845,1.707,-15.852,36.65,2.17,-0.991,0.136,"Freefall"],[14.874,118.962,58.583,-57.698,1.726,-13.463,30.11,6.289,-0.61,0.792,"Freefall"],[14.908,118.512,59.559,-57.37,1.731,-10.846,22.752,10.958,-0.627,0.779,"Freefall"],[14.942,118.171,60.194,-56.967,1.717,-10.189,16.212,12.337,-0.637,0.77,"Freefall"],[14.979,117.782,60.649,-56.513,1.683,-10.527,8.855,12.05,-0.659,0.752,"Freefall"],[15.02,117.335,60.831,-56.023,1.662,-10.859,0.68,11.751,-0.679,0.734,"Freefall"],[15.056,116.972,60.731,-55.636,1.621,-10.952,-5.86,11.667,-0.685,0.729,"Freefall"],[15.092,116.556,60.358,-55.208,1.634,-11.194,-13.218,11.433,-0.7,0.714,"Freefall"],[15.125,116.18,59.794,-54.833,1.627,-11.276,-19.758,11.352,-0.705,0.71,"Freefall"],[15.164,115.754,58.9,-54.415,1.579,-11.507,-27.115,11.12,-0.719,0.695,"Freefall"],[15.2,115.317,57.73,-54.008,1.578,-11.74,-34.472,10.872,-0.734,0.679,"Freefall"],[15.234,114.921,56.458,-53.654,1.557,-11.964,-41.013,10.625,-0.748,0.664,"Freefall"],[15.268,114.516,54.969,-53.311,1.482,-12.368,-47.553,10.154,-0.775,0.632,"Freefall"],[15.304,114.04,53.032,-52.951,1.466,-12.869,-54.91,9.509,-0.805,0.593,"Freefall"],[15.338,113.605,51.079,-52.647,1.418,-13.25,-61.45,8.97,-0.829,0.559,"Freefall"],[15.374,113.096,48.622,-52.34,1.32,-13.893,-68.808,7.048,-0.966,-0.259,"Freefall"],[15.41,112.621,46.205,-52.205,1.233,-14.685,-75.348,-0.38,-0.945,-0.326,"Landed"],[15.444,112.06,45.45,-52.403,1.19,-14.903,9.684,-5.821,-0.931,-0.365,"Landed"],[15.478,111.566,45.674,-52.604,1.169,-14.736,4.148,-6.232,-0.92,-0.391,"Running"],[15.512,111.08,45.601,-52.823,1.106,-14.423,-7.838,-6.925,-0.9,-0.435,"Running"],[15.548,110.608,45.217,-53.072,1.03,-13.897,-14.378,-7.927,-0.864,-0.503,"Running"],[15.583,110.102,44.708,-53.394,0.953,-13.191,-1.673,-9.054,-0.823,-0.568,"Running"],[15.617,109.673,44.748,-53.711,0.89,-12.6,1.223,-9.86,-0.786,-0.618,"Running"],[15.651,109.264,44.771,-54.053,0.834,-12.038,0.406,-10.54,-0.75,-0.661,"Running"],[15.685,108.874,44.779,-54.416,0.792,-11.508,0.122,-11.116,-0.717,-0.697,"Running"],[15.719,108.448,45.643,-54.839,0.778,-11.249,50.547,-11.378,-0.702,-0.712,"Freefall"],[15.756,108.027,47.385,-55.266,0.778,-11.234,43.19,-11.393,-0.702,-0.712,"Freefall"],[15.793,107.652,48.702,-55.646,0.778,-11.234,36.65,-11.393,-0.702,-0.712,"Freefall"],[15.828,107.278,49.801,-56.026,0.771,-11.234,30.11,-11.393,-0.702,-0.712,"Freefall"],[15.869,106.813,50.869,-56.503,0.771,-11.154,21.935,-11.471,-0.697,-0.717,"Freefall"],[15.904,106.441,51.477,-56.886,0.771,-11.154,15.395,-11.471,-0.697,-0.717,"Freefall"],[15.938,106.023,51.901,-57.316,0.771,-11.154,8.037,-11.471,-0.697,-0.717,"Freefall"],[15.978,105.558,52.049,-57.794,0.771,-11.154,-0.138,-11.471,-0.697,-0.717,"Freefall"],[16.012,105.233,51.949,-58.128,0.771,-11.154,-5.86,-11.471,-0.697,-0.717,"Freefall"],[16.047,104.814,51.576,-58.559,0.771,-11.154,-13.218,-11.471,-0.697,-0.717,"Freefall"],[16.081,104.445,51.013,-58.942,0.76,-10.6,-19.758,-11.692,0.014,-1,"Freefall"],[16.117,104.148,50.119,-59.419,0.719,-5.628,-27.115,-13.682,0.014,-1,"Freefall"],[16.151,104.04,49.093,-59.906,0.745,-1.208,-33.655,-15.443,0.014,-1,"Freefall"],[16.185,104.039,47.848,-60.434,0.745,0.222,-40.195,-16,0.014,-1,"Freefall"],[16.221,104.054,47.398,-60.971,0.714,0.652,-0.044,-13.585,0.049,-0.999,"Landed"],[16.257,104.102,47.797,-61.472,0.639,1.54,52.182,-13.278,0.132,-0.991,"Jumping"],[16.292,104.185,49.414,-61.976,0.505,3.275,45.642,-15.653,0.208,-0.978,"Freefall"],[16.327,104.316,50.812,-62.49,0.459,4.458,39.102,-15.367,0.282,-0.959,"Freefall"],[16.366,104.523,52.254,-63.12,0.364,5.543,30.927,-15.009,0.349,-0.937,"Freefall"],[16.401,104.727,53.163,-63.61,0.274,6.752,24.387,-14.504,0.426,-0.905,"Freefall"],[16.435,104.975,53.853,-64.079,0.174,8.281,17.847,-13.688,0.53,-0.848,"Freefall"],[16.47,105.322,54.369,-64.565,0.063,9.827,10.49,-12.627,0.616,-0.788,"Freefall"],[16.505,105.653,54.596,-64.98,0.042,10.194,3.95,-12.333,0.637,-0.77,"Freefall"],[16.541,106.032,54.591,-65.442,0.035,10.2,-3.408,-12.328,0.637,-0.77,"Freefall"],[16.576,106.371,54.355,-65.851,0.035,10.285,-9.948,-12.257,0.643,-0.766,"Freefall"],[16.61,106.71,53.9,-66.259,0.061,10.285,-16.488,-12.259,0.643,-0.766,"Freefall"],[16.645,107.077,53.276,-66.701,0.063,8.294,-3.123,-9.81,0.643,-0.766,"Landed"],[16.68,107.342,53.269,-67.015,0.087,7.893,-0.001,-9.404,0.643,-0.766,"Landed"],[16.715,107.606,54.092,-67.331,0.076,8.274,50.547,-9.859,0.643,-0.766,"Freefall"],[16.748,107.969,55.834,-67.768,0.035,10.282,43.19,-12.253,0.643,-0.766,"Freefall"],[16.784,108.308,57.151,-68.176,0.042,10.212,36.65,-12.318,0.637,-0.77,"Freefall"],[16.819,108.643,58.25,-68.588,0.075,10.118,30.11,-12.397,0.632,-0.775,"Freefall"],[16.854,108.976,59.131,-69.001,0.082,10.059,23.57,-12.445,0.627,-0.779,"Freefall"],[16.889,109.343,59.862,-69.472,0.117,9.71,16.212,-12.72,0.605,-0.796,"Freefall"],[16.923,109.652,60.28,-69.904,0.179,9.03,9.672,-13.21,0.559,-0.829,"Freefall"],[16.958,109.88,60.489,-70.42,0.301,3.749,2.315,-14.155,-0.272,-0.962,"Freefall"],[16.993,109.916,60.444,-70.9,0.462,-1,-4.225,-14.514,-0.41,-0.912,"Freefall"],[17.028,109.793,60.18,-71.377,0.617,-5.728,-10.765,-13.986,-0.556,-0.831,"Freefall"],[17.062,109.518,59.699,-71.815,0.777,-10.136,-17.305,-12.241,-0.677,-0.736,"Freefall"],[17.097,109.077,58.896,-72.219,0.966,-12.819,-24.663,-9.567,-0.807,-0.591,"Landed"],[17.132,108.628,57.952,-72.505,1.113,-13.711,-31.203,-8.246,-0.888,-0.46,"Landed"],[17.166,108.182,58.972,-72.747,1.204,-14.592,49.73,-6.213,-0.928,-0.371,"Freefall"],[17.2,107.619,60.684,-72.952,1.259,-15.187,42.372,-5.034,-0.95,-0.312,"Freefall"],[17.234,107.108,61.974,-73.106,1.315,-15.415,35.832,-4.284,-0.964,-0.266,"Freefall"],[17.27,106.591,63.046,-73.234,1.358,-15.603,29.292,-3.54,-0.976,-0.218,"Freefall"],[17.305,106.003,63.991,-73.354,1.385,-15.705,21.935,-3.057,-0.982,-0.191,"Freefall"],[17.338,105.478,64.599,-73.45,1.4,-15.763,15.395,-2.741,-0.985,-0.17,"Freefall"],[17.373,104.952,64.99,-73.539,1.414,-15.785,8.855,-2.615,-0.987,-0.163,"Freefall"],[17.408,104.36,65.169,-73.632,1.42,-15.818,1.497,-2.409,-0.989,-0.15,"Freefall"],[17.442,103.832,65.096,-73.709,1.441,-15.851,-5.043,-2.179,-0.991,-0.136,"Freefall"],[17.477,103.236,64.754,-73.779,1.469,-15.906,-12.4,-1.731,-0.994,-0.108,"Freefall"],[17.513,102.705,64.218,-73.833,1.469,-15.918,-18.94,-1.618,-0.995,-0.101,"Freefall"],[17.548,102.109,63.354,-73.894,1.47,-15.918,-26.298,-1.618,-0.995,-0.101,"Freefall"],[17.583,101.595,62.355,-73.946,1.47,-14.996,-32.838,-1.524,-0.995,-0.101,"Landed"],[17.619,101.086,61.138,-73.998,1.47,-15.861,-39.378,-1.612,-0.995,-0.101,"Running"],[17.66,100.441,60.739,-74.064,1.463,-15.074,6.918,-1.623,-0.994,-0.108,"Running"],[17.695,99.935,60.811,-74.125,1.428,-15.074,1.428,-2.017,-0.991,-0.136,"Running"],[17.734,99.308,61.003,-74.222,1.407,-14.903,4.379,-2.462,-0.987,-0.163,"Running"],[17.768,98.813,61.014,-74.309,1.372,-14.847,-2.565,-2.738,-0.983,-0.184,"Running"],[17.803,98.258,60.765,-74.423,1.358,-14.774,-9.922,-3.179,-0.977,-0.211,"Running"],[17.837,97.766,60.567,-74.531,1.351,-14.752,-4.637,-3.296,-0.976,-0.218,"Running"],[17.874,97.213,60.367,-74.658,1.33,-14.714,-5.227,-3.491,-0.973,-0.232,"Running"],[17.91,96.724,60.193,-74.779,1.323,-14.67,-5.202,-3.707,-0.969,-0.245,"Running"],[17.944,96.235,60.02,-74.905,1.302,-14.61,-5.172,-3.973,-0.964,-0.266,"Running"],[17.984,95.628,59.805,-75.079,1.281,-14.527,-5.13,-4.316,-0.958,-0.286,"Running"],[18.018,95.145,59.655,-75.226,1.26,-14.474,-4.835,-4.521,-0.954,-0.299,"Running"],[18.053,94.606,59.466,-75.41,1.218,-14.272,-5.009,-5.217,-0.938,-0.345,"Running"],[18.089,94.133,59.301,-75.592,1.19,-14.142,-4.949,-5.613,-0.928,-0.371,"Running"],[18.123,93.664,59.132,-75.787,1.148,-13.977,-4.992,-6.072,-0.915,-0.404,"Running"],[18.159,93.146,58.936,-76.028,1.113,-13.719,-4.85,-6.715,-0.897,-0.442,"Running"],[18.193,92.69,58.778,-76.255,1.106,-13.665,-4.738,-6.843,-0.894,-0.448,"Running"],[18.228,92.235,58.62,-76.485,1.099,-13.622,-4.719,-6.941,-0.891,-0.454,"Running"],[18.262,91.724,58.443,-76.745,1.099,-13.621,-4.719,-6.942,-0.891,-0.454,"Running"],[18.296,91.27,58.286,-76.976,1.099,-13.621,-4.719,-6.942,-0.891,-0.454,"Running"],[18.332,90.816,58.129,-77.208,1.099,-13.621,-4.719,-6.942,-0.891,-0.454,"Running"],[18.366,90.305,57.952,-77.468,1.099,-13.621,-4.719,-6.942,-0.891,-0.454,"Running"],[18.401,89.851,57.795,-77.699,1.099,-13.622,-4.719,-6.942,-0.891,-0.454,"Running"],[18.436,89.34,57.618,-77.96,1.099,-13.622,-4.719,-6.942,-0.891,-0.454,"Running"],[18.47,88.886,57.478,-78.191,1.099,-13.622,-4.69,-6.942,-0.891,-0.454,"Running"],[18.504,88.432,57.321,-78.423,1.099,-13.622,-4.718,-6.942,-0.891,-0.454,"Running"],[18.541,87.922,57.144,-78.683,1.099,-13.622,-4.719,-6.942,-0.891,-0.454,"Running"],[18.575,87.465,56.981,-78.909,1.141,-13.777,-4.901,-6.578,-0.903,-0.429,"Running"],[18.61,86.934,56.789,-79.116,1.309,-14.45,-5.099,-4.606,-0.954,-0.299,"Running"],[18.646,86.44,56.74,-79.209,1.483,-14.961,-0.67,-1.819,-0.993,-0.115,"Running"],[18.68,85.94,56.595,-79.238,1.567,-15.041,-7.21,-0.312,-1,-0.018,"Running"],[18.716,85.437,57.046,-79.227,1.679,-15.442,51.365,0.873,-0.996,0.087,"Freefall"],[18.755,84.778,58.999,-79.139,1.742,-15.793,43.19,2.563,-0.987,0.163,"Freefall"],[18.796,84.122,60.611,-79.016,1.783,-15.685,35.015,3.157,-0.98,0.198,"Freefall"],[18.831,83.602,61.656,-78.899,1.818,-15.541,28.475,3.8,-0.969,0.245,"Freefall"],[18.867,83.024,62.57,-78.741,1.887,-15.311,21.117,4.644,-0.956,0.292,"Freefall"],[18.902,82.522,63.152,-78.559,1.979,-14.824,14.577,6.017,-0.923,0.384,"Freefall"],[18.937,81.978,63.545,-78.307,2.048,-14.277,7.22,7.222,-0.891,0.454,"Freefall"],[18.977,81.455,63.662,-78.014,2.139,-13.653,-0.138,8.342,-0.85,0.527,"Freefall"],[19.013,80.957,63.504,-77.68,2.202,-13.004,-7.495,9.322,-0.811,0.585,"Freefall"],[19.048,80.48,63.07,-77.315,2.251,-12.466,-14.853,10.029,-0.777,0.629,"Freefall"],[19.084,80.07,62.452,-76.975,2.279,-12.223,-21.393,10.324,-0.764,0.645,"Freefall"],[19.118,79.665,61.616,-76.628,2.286,-12.149,-27.933,10.412,-0.759,0.651,"Freefall"],[19.156,79.163,60.265,-76.188,2.293,-12.003,-36.108,10.58,-0.75,0.661,"Freefall"],[19.191,78.765,58.939,-75.833,2.307,-11.864,-42.648,10.735,-0.741,0.672,"Freefall"],[19.227,78.373,57.395,-75.472,2.321,-11.707,-49.188,10.907,-0.731,0.682,"Freefall"],[19.263,77.939,55.397,-75.057,2.362,-11.398,-56.545,11.228,-0.712,0.702,"Freefall"],[19.298,77.57,53.389,-74.673,2.412,-10.819,-63.085,11.787,-0.672,0.741,"Freefall"],[19.334,77.174,50.87,-74.222,2.446,-10.353,-70.443,12.199,-0.646,0.764,"Freefall"],[19.374,76.753,47.748,-73.705,2.488,-9.91,-78.617,12.561,-0.618,0.786,"Freefall"],[19.41,76.437,45.005,-73.275,2.544,-9.165,-85.157,13.114,-0.568,0.823,"Freefall"],[19.445,76.148,42.043,-72.827,2.614,-8.294,-91.697,13.682,-0.515,0.857,"Freefall"],[19.483,75.837,38.035,-72.238,2.732,-6.722,-99.872,14.518,-0.416,0.909,"Freefall"],[19.517,75.638,34.584,-71.744,2.795,-5.554,-106.412,15.005,-0.345,0.938,"Freefall"],[19.555,75.445,30.44,-71.176,2.844,-4.819,-113.77,15.257,-0.299,0.954,"Freefall"],[19.589,75.298,26.525,-70.663,2.886,-4.164,-120.31,15.449,-0.259,0.966,"Freefall"],[19.624,75.146,21.86,-70.082,2.887,-4.034,-127.667,15.483,-0.252,0.968,"Freefall"],[19.659,74.995,16.919,-69.502,2.887,-4.034,-135.025,15.483,-0.252,0.968,"Landed"],[19.695,74.861,14.219,-68.986,2.887,-4.034,6.723,15.483,-0.252,0.968,"Landed"],[19.73,74.726,15.208,-68.47,2.887,-4.034,52.182,15.483,-0.252,0.968,"Jumping"],[19.769,74.557,17.195,-67.825,2.873,-4.127,44.007,15.459,-0.259,0.966,"Freefall"],[19.803,74.4,18.253,-67.872,2.842,-5.173,32.433,4.235,-0.306,0.952,"Freefall"],[19.839,74.21,19.408,-67.757,2.762,-4.482,52.182,4.791,-0.365,0.931,"Freefall"],[19.874,74.047,21.024,-67.51,2.726,-5.286,45.642,9.489,-0.397,0.918,"Freefall"],[19.909,73.819,22.583,-67.049,2.685,-6.876,38.284,14.257,-0.435,0.9,"Freefall"],[19.951,73.519,23.991,-66.454,2.663,-7.361,30.109,14.206,-0.46,0.888,"Freefall"],[19.986,73.273,24.872,-65.981,2.656,-7.458,23.569,14.156,-0.466,0.885,"Freefall"],[20.023,72.993,25.602,-65.45,2.656,-7.463,16.212,14.153,-0.466,0.885,"Freefall"],[20.061,72.682,26.09,-64.86,2.656,-7.463,8.037,14.153,-0.466,0.885,"Freefall"],[20.096,72.433,26.236,-64.389,2.656,-7.463,1.497,14.153,-0.466,0.885,"Freefall"],[20.13,72.185,26.163,-63.917,2.656,-7.463,-5.043,14.153,-0.466,0.885,"Freefall"],[20.165,71.936,25.872,-63.445,2.649,-7.463,-11.583,14.153,-0.466,0.885,"Freefall"],[20.199,71.653,25.284,-62.916,2.649,-7.562,-18.941,14.1,-0.473,0.881,"Freefall"],[20.233,71.398,24.53,-62.447,2.642,-7.66,-25.481,14.047,-0.479,0.878,"Freefall"],[20.268,71.111,23.422,-61.921,2.642,-7.66,-32.838,14.047,-0.479,0.878,"Freefall"],[20.304,70.856,22.204,-61.452,2.656,-7.576,-39.378,14.093,-0.473,0.881,"Freefall"],[20.339,70.608,20.769,-60.98,2.663,-7.369,-45.918,14.202,-0.46,0.888,"Freefall"],[20.374,70.334,18.894,-60.446,2.67,-7.266,-53.276,14.255,-0.454,0.891,"Freefall"],[20.408,70.092,16.995,-59.971,2.67,-7.265,-59.816,14.256,-0.454,0.891,"Freefall"],[20.444,69.85,14.879,-59.496,2.67,-7.265,-66.356,14.256,-0.454,0.891,"Landed"],[20.478,69.577,14.803,-58.961,2.67,-7.265,6.749,14.256,-0.454,0.891,"Landed"],[20.513,69.335,14.941,-58.486,2.67,-7.265,2.425,14.256,-0.454,0.891,"Running"],[20.547,69.094,14.985,-58.01,2.677,-7.17,0.73,14.303,-0.448,0.894,"Running"],[20.582,68.825,14.999,-57.474,2.677,-7.165,0.186,14.306,-0.448,0.894,"Running"],[20.616,68.586,15.002,-56.997,2.677,-7.165,0.055,14.306,-0.448,0.894,"Running"],[20.651,68.35,15.003,-56.519,2.691,-7.065,0.016,14.356,-0.442,0.897,"Running"],[20.687,68.119,15.003,-56.038,2.705,-6.869,0.005,14.45,-0.429,0.903,"Running"],[20.727,67.838,15.003,-55.434,2.712,-6.663,0.001,14.546,-0.416,0.909,"Running"],[20.764,67.591,15.003,-54.887,2.733,-6.4,0,14.664,-0.397,0.918,"Running"],[20.8,67.362,15.003,-54.333,2.782,-5.858,0,14.889,-0.365,0.931,"Running"],[20.834,67.183,15.003,-53.83,2.831,-5.032,0,15.188,-0.312,0.95,"Running"],[20.868,67.031,15.003,-53.319,2.894,-4.171,0,15.447,-0.259,0.966,"Running"],[20.903,66.901,15.003,-52.734,2.957,-3.075,0,15.702,-0.191,0.982,"Running"],[20.937,66.806,15.003,-52.209,2.977,-2.73,0,15.765,-0.17,0.985,"Running"],[20.971,66.719,15.003,-51.683,2.977,-2.614,0,15.785,-0.163,0.987,"Running"],[21.007,66.631,15.003,-51.156,2.977,-2.614,0,15.785,-0.163,0.987,"Running"],[21.041,66.533,15.003,-50.564,2.977,-2.614,0,15.785,-0.163,0.987,"Running"],[21.076,66.423,15.003,-50.051,2.975,-3.832,0,15.113,-0.163,0.987,"Running"],[21.117,66.037,16.675,-49.565,2.93,-11.327,47.277,10.38,-0.813,0.582,"Freefall"],[21.158,65.563,18.294,-49.209,2.958,-12.969,39.92,9.373,-0.809,0.588,"Freefall"],[21.192,65.087,19.638,-48.848,2.98,-12.564,32.562,9.908,-0.784,0.621,"Freefall"],[21.226,64.682,20.601,-48.505,3.036,-11.995,26.022,10.59,-0.748,0.664,"Freefall"],[21.263,64.248,21.423,-48.095,3.099,-11.392,18.665,11.236,-0.71,0.705,"Freefall"],[21.298,63.886,21.923,-47.707,-3.102,-10.692,12.125,11.905,-0.664,0.748,"Freefall"],[21.334,63.497,22.224,-47.254,-3.107,-10.302,4.767,12.242,-0.643,0.766,"Freefall"],[21.374,63.121,22.25,-46.79,-3.06,-10.032,-2.59,12.467,-0.627,0.779,"Freefall"],[21.409,62.751,21.999,-46.321,-3.079,-9.939,-9.948,12.539,-0.621,0.784,"Freefall"],[21.442,62.424,21.545,-45.903,-3.079,-9.939,-16.488,12.539,-0.621,0.784,"Freefall"],[21.477,62.056,20.774,-45.433,-3.072,-9.864,-23.845,12.599,-0.616,0.788,"Freefall"],[21.512,61.735,19.856,-45.011,-3.051,-9.676,-30.385,12.743,-0.605,0.796,"Freefall"],[21.548,61.42,18.721,-44.583,-3.018,-9.496,-36.925,12.88,-0.593,0.805,"Freefall"],[21.583,61.071,17.183,-44.098,-3.023,-9.328,-44.283,13.001,-0.582,0.813,"Freefall"],[21.618,60.771,15.584,-43.673,-2.979,-8.506,-50.823,10.695,-0.571,0.821,"Landed"],[21.652,60.568,14.775,-43.612,-2.957,-5.178,4.404,-1.245,-0.565,0.825,"Landed"],[21.686,60.373,15.94,-43.653,-2.985,-5.467,49.73,-0.136,-0.565,0.825,"Freefall"],[21.72,60.171,17.475,-43.572,-3.009,-6.699,43.19,4.485,-0.565,0.825,"Freefall"],[21.755,59.929,18.792,-43.336,-3.009,-7.936,36.65,9.11,-0.565,0.825,"Freefall"],[21.79,59.645,19.891,-42.95,-2.983,-9.016,30.11,13.116,-0.565,0.825,"Freefall"],[21.826,59.314,20.867,-42.453,-2.988,-8.868,22.752,13.318,-0.553,0.833,"Freefall"],[21.86,59.029,21.503,-42.005,-2.941,-8.515,16.212,13.548,-0.53,0.848,"Freefall"],[21.895,58.719,21.958,-41.495,-2.946,-8.212,8.855,13.733,-0.512,0.859,"Freefall"],[21.931,58.452,22.13,-41.036,-2.913,-8.098,2.315,13.802,-0.506,0.862,"Freefall"],[21.97,58.154,22.064,-40.519,-2.892,-7.94,-5.043,13.893,-0.494,0.869,"Freefall"],[22.005,57.869,21.721,-39.994,-2.891,-7.529,-12.4,14.119,-0.47,0.883,"Freefall"],[22.046,57.577,21.017,-39.398,-2.835,-6.83,-20.575,14.47,-0.426,0.905,"Freefall"],[22.083,57.341,20.092,-38.849,-2.983,-6.203,-27.933,14.749,-0.388,0.922,"Freefall"],[22.117,57.137,19.039,-38.358,-3.123,-6.201,-34.473,14.749,-0.388,0.922,"Freefall"],[22.153,56.932,17.767,-37.866,3.055,-6.201,-41.013,14.749,-0.388,0.922,"Freefall"],[22.187,56.701,16.076,-37.313,2.968,-6.201,-48.37,14.749,-0.388,0.922,"Freefall"],[22.223,56.495,15.955,-36.821,2.911,-6.229,-0.019,14.743,-0.388,0.922,"Landed"],[22.262,56.236,15.773,-36.206,2.861,-6.22,-9.334,14.744,-0.388,0.922,"Running"],[22.298,56.169,15.326,-35.714,2.924,4.804,-15.874,14.822,0.378,0.926,"Running"],[22.331,56.314,15.177,-35.356,3.01,1.639,1.486,3.936,0,0,"Running"],[22.367,56.316,15.219,-35.351,3.011,0,0.552,0,0,0,"Running"],[22.402,56.316,15.228,-35.351,3.011,0,0.162,0,0,0,"Running"],[22.436,56.316,15.231,-35.351,3.011,0,0.047,0,0,0,"Running"],[22.47,56.316,15.232,-35.351,3.011,0,0.013,0,0,0,"Running"],[22.505,56.316,15.232,-35.351,3.011,0,0.004,0,0,0,"Running"],[22.538,56.316,15.232,-35.351,3.011,0,0.001,0,0,0,"Running"],[22.576,56.316,15.232,-35.351,3.011,0,0,0,0,0,"Running"],[22.611,56.316,15.232,-35.351,3.011,0,0,0,0,0,"Running"],[22.647,56.316,15.232,-35.351,3.011,0,0,0,0,0,"Running"],[22.686,56.316,15.232,-35.351,3.011,0,0,0,0,0,"Running"],[22.721,56.316,15.232,-35.351,3.011,0,0,0,0,0,"Running"],[22.756,56.316,15.232,-35.351,3.011,0,0,0,0,0,"Running"],[22.79,56.316,15.232,-35.351,3.011,0,0,0,0,0,"Running"],[22.824,56.316,15.232,-35.351,3.011,0,0,0,0,0,"Running"]]]==] },
		{ name = "Hill Hike", frames = [==[[[0,146.091,15.869,-63.236,1.815,0,0,0,0,0,"Running"],[0.035,145.783,15.869,-63.16,1.815,-15.308,0,3.817,-0.97,0.242,"Running"],[0.07,145.266,15.869,-63.031,1.815,-15.525,0,3.871,-0.97,0.242,"Running"],[0.105,144.749,15.869,-62.902,1.815,-15.525,0,3.871,-0.97,0.242,"Running"],[0.14,144.231,15.869,-62.773,1.815,-15.525,0,3.871,-0.97,0.242,"Running"],[0.174,143.714,15.869,-62.644,1.815,-15.525,0,3.871,-0.97,0.242,"Running"],[0.208,143.067,15.869,-62.482,1.815,-15.525,0,3.871,-0.97,0.242,"Running"],[0.244,142.549,15.869,-62.353,1.815,-15.525,0,3.871,-0.97,0.242,"Running"],[0.278,142.03,15.869,-62.232,1.632,-15.741,0,2.835,-0.986,0.167,"Running"],[0.312,141.432,15.869,-62.237,1.466,-15.939,0,-1.387,-0.996,-0.091,"Running"],[0.346,140.902,15.869,-62.301,1.438,-15.86,0,-2.113,-0.991,-0.132,"Running"],[0.383,140.374,15.869,-62.372,1.438,-15.859,0,-2.116,-0.991,-0.132,"Running"],[0.424,139.713,15.869,-62.46,1.438,-15.859,0,-2.116,-0.991,-0.132,"Running"],[0.458,139.118,15.869,-62.539,1.438,-15.859,0,-2.116,-0.991,-0.132,"Running"],[0.495,138.589,15.869,-62.61,1.438,-15.859,0,-2.116,-0.991,-0.132,"Running"],[0.529,137.995,15.869,-62.689,1.438,-15.859,0,-2.116,-0.991,-0.132,"Running"],[0.566,137.466,15.869,-62.76,1.438,-15.859,0,-2.116,-0.991,-0.132,"Running"],[0.606,136.805,15.869,-62.846,1.452,-15.874,0,-2.008,-0.992,-0.125,"Running"],[0.639,136.276,15.875,-62.905,1.48,-15.885,0.463,-1.579,-0.995,-0.098,"Running"],[0.673,135.75,15.911,-62.944,1.529,-15.66,1.632,-0.805,-0.999,-0.049,"Running"],[0.708,135.231,15.992,-62.957,1.571,-15.394,3.049,-0.088,-1,0,"Running"],[0.743,134.661,16.138,-62.951,1.606,-15.034,4.535,0.402,-1,0.028,"Running"],[0.779,134.16,16.303,-62.928,1.634,-15.008,5.198,0.894,-0.998,0.063,"Running"],[0.813,133.597,16.503,-62.889,1.655,-14.984,5.391,1.238,-0.996,0.084,"Running"],[0.849,133.099,16.684,-62.84,1.689,-14.94,5.456,1.696,-0.993,0.118,"Running"],[0.89,132.477,16.912,-62.761,1.703,-14.906,5.451,1.988,-0.991,0.132,"Running"],[0.931,131.857,17.139,-62.668,1.752,-14.835,5.442,2.491,-0.986,0.167,"Running"],[0.967,131.365,17.321,-62.574,1.766,-14.762,5.452,2.922,-0.981,0.194,"Running"],[1,130.873,17.503,-62.477,1.766,-14.762,5.442,2.923,-0.981,0.194,"Running"],[1.034,130.319,17.706,-62.367,1.766,-14.762,5.424,2.923,-0.981,0.194,"Running"],[1.07,129.828,17.888,-62.265,1.801,-14.691,5.437,3.29,-0.975,0.222,"Running"],[1.105,129.279,18.091,-62.131,1.829,-14.594,5.398,3.731,-0.969,0.249,"Running"],[1.14,128.794,18.271,-62.001,1.836,-14.541,5.384,3.95,-0.965,0.262,"Running"],[1.175,128.31,18.451,-61.867,1.864,-14.483,5.392,4.178,-0.959,0.282,"Running"],[1.217,127.71,18.674,-61.682,1.885,-14.36,5.362,4.623,-0.951,0.309,"Running"],[1.251,127.172,18.875,-61.505,1.892,-14.318,5.316,4.763,-0.949,0.316,"Running"],[1.285,126.696,19.052,-61.344,1.906,-14.261,5.311,4.95,-0.944,0.329,"Running"],[1.321,126.222,19.229,-61.174,1.927,-14.192,5.313,5.163,-0.94,0.342,"Running"],[1.355,125.691,19.428,-60.977,1.934,-14.129,5.268,5.351,-0.935,0.355,"Running"],[1.39,125.221,19.604,-60.794,1.948,-14.055,5.249,5.563,-0.93,0.368,"Running"],[1.431,124.637,19.823,-60.56,1.962,-14.019,5.231,5.663,-0.927,0.375,"Running"],[1.464,124.172,19.997,-60.365,1.976,-13.913,5.216,5.947,-0.919,0.394,"Running"],[1.502,123.651,20.193,-60.14,1.99,-13.869,5.191,6.059,-0.916,0.4,"Running"],[1.537,123.19,20.366,-59.935,1.99,-13.83,5.198,6.158,-0.914,0.407,"Running"],[1.571,122.729,20.539,-59.729,1.99,-13.83,5.188,6.158,-0.914,0.407,"Running"],[1.612,122.152,20.755,-59.473,1.997,-13.83,5.182,6.158,-0.914,0.407,"Running"],[1.646,121.635,20.949,-59.238,1.997,-13.791,5.155,6.256,-0.911,0.413,"Running"],[1.68,121.175,21.121,-59.03,1.997,-13.791,5.151,6.256,-0.911,0.413,"Running"],[1.715,120.716,21.293,-58.821,1.997,-13.791,5.155,6.256,-0.911,0.413,"Running"],[1.751,120.256,21.465,-58.613,1.997,-13.791,5.173,6.256,-0.911,0.413,"Running"],[1.786,119.739,21.659,-58.378,1.997,-13.791,5.155,6.256,-0.911,0.413,"Running"],[1.82,119.214,21.836,-58.14,1.997,-14.069,4.344,6.382,-0.911,0.413,"Running"],[1.855,118.738,21.962,-57.924,1.997,-14.425,3.285,6.543,-0.911,0.413,"Running"],[1.89,118.255,22.045,-57.705,1.997,-14.54,1.87,6.595,-0.911,0.413,"Running"],[1.923,117.769,22.087,-57.485,1.997,-14.571,0.779,6.61,-0.911,0.413,"Running"],[1.957,117.283,22.101,-57.264,1.997,-14.571,0.238,6.61,-0.911,0.413,"Running"],[1.993,116.737,22.967,-57.016,1.997,-14.571,50.547,6.61,-0.911,0.413,"Freefall"],[2.029,116.251,24.529,-56.796,2.004,-14.571,44.007,6.61,-0.911,0.413,"Freefall"],[2.063,115.767,25.874,-56.573,2.004,-14.524,37.467,6.711,-0.908,0.419,"Freefall"],[2.098,115.222,27.125,-56.321,2.004,-14.524,30.11,6.711,-0.908,0.419,"Freefall"],[2.133,114.678,28.101,-56.069,2.004,-14.524,22.752,6.711,-0.908,0.419,"Freefall"],[2.168,114.194,28.737,-55.846,2.004,-14.524,16.212,6.711,-0.908,0.419,"Freefall"],[2.203,113.709,29.155,-55.622,2.004,-14.524,9.672,6.711,-0.908,0.419,"Freefall"],[2.237,113.225,29.355,-55.398,2.004,-14.524,3.132,6.711,-0.908,0.419,"Freefall"],[2.271,112.681,29.319,-55.147,2.004,-14.524,-4.225,6.711,-0.908,0.419,"Freefall"],[2.307,112.197,29.055,-54.923,2.004,-14.524,-10.765,6.711,-0.908,0.419,"Freefall"],[2.342,111.652,28.498,-54.671,2.004,-14.524,-18.123,6.711,-0.908,0.419,"Freefall"],[2.382,111.107,27.666,-54.42,2.004,-14.524,-25.48,6.711,-0.908,0.419,"Freefall"],[2.416,110.563,26.557,-54.168,2.004,-14.524,-32.837,6.711,-0.908,0.419,"Freefall"],[2.451,110.284,25.869,-53.754,2.004,-5.56,1.921,14.984,-0.345,0.938,"Landed"],[2.486,110.1,26.412,-53.254,2.004,-5.525,52.182,15.016,-0.345,0.938,"Jumping"],[2.521,109.916,28.029,-52.756,2.036,-5.427,45.642,15.053,-0.339,0.941,"Freefall"],[2.556,109.714,29.587,-52.193,2.077,-5.225,38.285,15.123,-0.326,0.946,"Freefall"],[2.591,109.543,30.741,-51.691,2.072,-4.939,31.745,15.22,-0.306,0.952,"Freefall"],[2.625,109.38,31.676,-51.186,2.086,-4.72,25.205,15.29,-0.292,0.956,"Freefall"],[2.66,109.242,32.468,-50.619,2.139,-1.64,17.847,15.023,0.482,0.876,"Freefall"],[2.696,109.288,32.984,-50.073,2.168,3.651,10.49,14.398,0.506,0.863,"Freefall"],[2.73,109.494,33.211,-49.609,2.189,8.084,3.95,13.72,0.518,0.855,"Freefall"],[2.766,109.813,33.583,-49.105,2.168,8.848,23.671,13.38,0.553,0.833,"Landed"],[2.8,110.08,34.035,-48.722,2.213,9.365,10.005,12.974,0.588,0.809,"Landed"],[2.84,110.486,34.271,-48.193,2.248,9.925,3.427,12.55,0.621,0.784,"Running"],[2.875,110.869,34.766,-47.731,2.283,10.354,53,12.198,0.653,0.757,"Jumping"],[2.91,111.218,36.41,-47.332,2.361,10.62,46.46,11.967,0.664,0.748,"Freefall"],[2.945,111.572,37.836,-46.939,2.358,10.782,39.92,11.822,0.674,0.738,"Freefall"],[2.98,111.936,39.044,-46.556,2.386,11.158,33.38,11.468,0.7,0.714,"Freefall"],[3.014,112.355,40.142,-46.134,2.426,11.341,26.022,11.286,0.71,0.705,"Freefall"],[3.048,112.734,40.887,-45.766,2.468,11.713,19.482,10.9,0.734,0.679,"Freefall"],[3.084,113.179,41.464,-45.371,2.496,12.108,12.125,10.459,0.757,0.653,"Freefall"],[3.121,113.583,41.746,-45.031,2.498,12.366,5.585,10.153,0.775,0.632,"Freefall"],[3.155,114.057,41.773,-44.669,2.586,13.121,-5.822,9.302,0.817,0.576,"Landed"],[3.196,114.567,41.392,-44.353,2.653,13.917,-13.443,7.896,0.873,0.488,"Landed"],[3.231,115.099,40.734,-44.076,2.695,14.363,-20.801,7.049,0.899,0.438,"Running"],[3.265,115.584,40.609,-43.855,2.751,14.691,2.654,6.338,0.919,0.394,"Running"],[3.3,116.083,40.671,-43.667,2.841,15.17,1.143,5.082,0.951,0.309,"Running"],[3.334,116.596,40.692,-43.521,2.918,15.527,0.348,3.86,0.972,0.235,"Running"],[3.367,117.183,40.698,-43.396,2.953,15.712,0.089,3.021,0.982,0.187,"Running"],[3.403,117.708,40.7,-43.303,2.981,15.79,0.026,2.58,0.987,0.16,"Running"],[3.437,118.303,40.7,-43.225,3.072,15.935,0.007,1.422,0.996,0.084,"Running"],[3.472,118.836,40.7,-43.208,-3.121,15.999,0.002,-0.069,1,-0.007,"Running"],[3.508,119.368,40.701,-43.227,-3.086,15.978,0.001,-0.844,0.998,-0.056,"Running"],[3.543,119.967,40.701,-43.263,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.584,120.633,40.701,-43.305,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.619,121.165,40.701,-43.339,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.654,121.697,40.701,-43.372,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.687,122.296,40.701,-43.41,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.723,122.828,40.701,-43.443,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.757,123.361,40.701,-43.477,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.793,123.96,40.701,-43.514,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.833,124.558,40.701,-43.552,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.868,125.157,40.701,-43.59,-3.079,15.968,0,-1.005,0.998,-0.063,"Running"],[3.905,125.69,40.701,-43.618,-3.114,15.985,0,-0.682,0.999,-0.042,"Running"],[3.94,126.29,40.701,-43.628,3.121,16,0,0.077,1,0.007,"Running"],[3.974,126.822,40.701,-43.608,3.079,15.973,0,0.914,0.998,0.063,"Running"],[4.013,127.487,40.701,-43.552,3.023,15.903,0,1.755,0.994,0.111,"Running"],[4.048,128.015,40.701,-43.48,2.988,15.815,0,2.425,0.988,0.153,"Running"],[4.085,128.608,40.701,-43.388,2.988,15.812,0,2.448,0.988,0.153,"Running"],[4.12,129.135,40.701,-43.306,2.988,15.812,0,2.448,0.988,0.153,"Running"],[4.155,129.728,40.701,-43.215,2.988,15.812,0,2.448,0.988,0.153,"Running"],[4.19,130.256,40.701,-43.136,3.016,15.855,0,2.148,0.991,0.132,"Running"],[4.223,130.786,40.701,-43.079,3.065,15.94,0,1.378,0.996,0.084,"Running"],[4.264,131.452,40.701,-43.051,-3.121,16,0,0.04,1,0,"Running"],[4.299,131.984,40.701,-43.075,-3.044,15.951,0,-1.238,0.996,-0.084,"Running"],[4.335,132.578,42.165,-43.143,-2.893,15.785,48.095,-2.611,0.986,-0.167,"Freefall"],[4.369,133.095,43.645,-43.254,-2.824,15.536,41.555,-3.825,0.97,-0.242,"Freefall"],[4.404,133.606,44.908,-43.389,-2.829,15.404,35.015,-4.324,0.961,-0.276,"Freefall"],[4.437,134.113,45.952,-43.536,-2.815,15.332,28.475,-4.575,0.957,-0.289,"Freefall"],[4.472,134.682,46.867,-43.71,-2.775,15.285,21.117,-4.73,0.955,-0.296,"Freefall"],[4.508,135.187,47.448,-43.866,-2.808,15.286,14.577,-4.727,0.955,-0.296,"Freefall"],[4.544,135.755,47.841,-44.042,-2.775,15.285,7.22,-4.73,0.955,-0.296,"Freefall"],[4.585,136.388,47.955,-44.232,-2.817,15.402,-0.955,-4.334,0.963,-0.269,"Freefall"],[4.619,136.903,47.8,-44.352,-2.914,15.74,-7.495,-2.864,0.985,-0.174,"Freefall"],[4.654,137.494,47.366,-44.411,-3.082,15.989,-14.853,-0.536,1,-0.028,"Freefall"],[4.695,138.085,46.656,-44.36,2.945,15.756,-22.21,2.761,0.982,0.187,"Freefall"],[4.73,138.655,45.67,-44.188,2.759,15.019,-29.567,5.747,0.932,0.362,"Landed"],[4.764,139.129,44.752,-43.946,2.569,13.74,-7.83,8.197,0.855,0.518,"Landed"],[4.8,139.192,44.828,-43.735,2.454,-0.513,1.996,5.587,0.779,0.627,"Running"],[4.834,139.441,44.887,-43.399,2.394,8.169,-0.163,10.199,0.714,0.7,"Running"],[4.869,139.772,44.954,-43.01,2.332,9.106,7.532,10.763,0.69,0.724,"Running"],[4.909,140.157,46.59,-42.512,2.365,10.065,51.365,11.772,0.685,0.729,"Freefall"],[4.943,140.527,48.179,-42.135,2.391,10.952,44.825,11.664,0.685,0.729,"Freefall"],[4.979,140.89,49.551,-41.75,2.358,10.95,38.285,11.667,0.685,0.729,"Freefall"],[5.015,141.297,50.833,-41.316,2.391,10.952,30.927,11.665,0.685,0.729,"Freefall"],[5.049,141.659,51.741,-40.931,2.358,10.95,24.387,11.666,0.685,0.729,"Freefall"],[5.083,142.02,52.432,-40.545,2.358,10.95,17.847,11.666,0.685,0.729,"Freefall"],[5.118,142.427,52.948,-40.111,2.391,10.952,10.49,11.664,0.685,0.729,"Freefall"],[5.153,142.789,53.175,-39.726,2.358,10.95,3.95,11.666,0.685,0.729,"Freefall"],[5.188,143.196,53.17,-39.292,2.391,10.952,-3.408,11.665,0.685,0.729,"Freefall"],[5.229,143.603,52.888,-38.858,2.358,10.95,-10.765,11.666,0.685,0.729,"Freefall"],[5.265,144.009,52.332,-38.424,2.377,10.881,-18.123,11.73,0.679,0.734,"Freefall"],[5.299,144.363,51.605,-38.032,2.33,10.625,-24.663,11.963,0.664,0.748,"Freefall"],[5.335,144.757,51.49,-37.582,2.282,10.482,23.565,12.121,0.653,0.757,"Landed"],[5.371,145.1,52.018,-37.173,2.248,10.15,9.368,12.369,0.632,0.775,"Running"],[5.411,145.51,52.229,-36.647,2.199,9.599,2.963,12.8,0.599,0.801,"Running"],[5.445,145.819,52.292,-36.213,2.157,9.084,1.706,13.171,0.565,0.825,"Running"],[5.48,146.109,52.328,-35.766,2.115,8.432,0.647,13.598,0.524,0.852,"Running"],[5.514,146.419,52.329,-35.252,2.101,8.115,0,13.789,0.506,0.863,"Running"],[5.549,146.685,52.329,-34.79,2.08,7.908,0,13.909,0.494,0.869,"Running"],[5.583,146.978,52.329,-34.266,2.08,7.806,0,13.967,0.488,0.873,"Running"],[5.618,147.236,52.331,-33.799,2.073,7.708,0.281,14.021,0.482,0.876,"Running"],[5.651,147.489,52.34,-33.33,2.046,7.432,0.172,14.169,0.463,0.886,"Running"],[5.687,147.762,52.343,-32.795,2.032,7.216,0.046,14.28,0.451,0.893,"Running"],[5.722,147.998,52.396,-32.317,2.025,7.015,1.757,14.38,0.438,0.899,"Running"],[5.756,148.225,52.4,-31.834,1.997,6.713,-1.62,14.524,0.419,0.908,"Running"],[5.791,148.467,52.862,-31.286,1.969,6.324,53,14.697,0.394,0.919,"Jumping"],[5.826,148.671,54.506,-30.796,2.019,6.096,46.46,14.793,0.381,0.925,"Freefall"],[5.861,148.869,55.932,-30.306,1.981,5.99,39.92,14.837,0.375,0.927,"Freefall"],[5.896,149.084,57.276,-29.752,2,5.683,32.562,14.957,0.355,0.935,"Freefall"],[5.93,149.269,58.239,-29.256,1.993,5.576,26.022,14.997,0.349,0.937,"Freefall"],[5.966,149.452,58.983,-28.76,1.939,5.473,19.482,15.035,0.342,0.94,"Freefall"],[6.001,149.614,59.51,-28.258,1.834,4.265,12.942,15.419,0.255,0.967,"Freefall"],[6.036,149.714,59.842,-27.672,1.644,1.164,5.585,15.952,0.063,0.998,"Freefall"],[6.071,149.68,59.906,-27.146,1.367,-2.694,-0.955,15.761,-0.194,0.981,"Freefall"],[6.111,149.466,59.679,-26.524,1.121,-7.042,-9.13,14.36,-0.451,0.893,"Freefall"],[6.145,149.168,59.252,-26.089,0.808,-10.51,-15.67,12.046,-0.679,0.734,"Freefall"],[6.182,148.72,58.511,-25.699,0.641,-12.881,-23.028,9.637,-0.805,0.593,"Landed"],[6.218,148.285,57.62,-25.39,0.615,-13.077,-29.568,9.225,-0.817,0.576,"Landed"],[6.252,147.796,58.599,-25.044,0.65,-13.074,50.547,9.223,-0.817,0.576,"Freefall"],[6.286,147.363,60.161,-24.74,0.648,-13.077,44.007,9.22,-0.817,0.576,"Freefall"],[6.325,146.823,61.807,-24.359,0.681,-13.075,35.832,9.222,-0.817,0.576,"Freefall"],[6.361,146.391,62.879,-24.054,0.681,-13.075,29.292,9.222,-0.817,0.576,"Freefall"],[6.397,145.905,63.824,-23.712,0.681,-13.075,21.935,9.222,-0.817,0.576,"Freefall"],[6.432,145.475,64.433,-23.404,0.709,-12.947,15.395,9.401,-0.809,0.588,"Freefall"],[6.473,144.953,64.887,-23,0.765,-12.421,7.22,10.086,-0.775,0.632,"Freefall"],[6.508,144.551,65.005,-22.656,0.773,-11.93,0.68,10.662,-0.743,0.669,"Freefall"],[6.543,144.118,64.877,-22.249,0.849,-11.447,-6.678,11.179,-0.714,0.7,"Freefall"],[6.583,143.701,64.473,-21.825,0.843,-11.069,-14.035,11.553,-0.69,0.724,"Freefall"],[6.619,143.292,63.794,-21.393,0.883,-10.955,-21.393,11.661,-0.685,0.729,"Freefall"],[6.652,142.929,62.958,-21.008,0.883,-10.954,-27.933,11.663,-0.685,0.729,"Freefall"],[6.687,142.567,61.904,-20.623,0.883,-10.954,-34.473,11.663,-0.685,0.729,"Freefall"],[6.722,142.16,60.878,-20.19,0.835,-10.871,-2.077,11.575,-0.685,0.729,"Landed"],[6.757,141.799,60.873,-19.805,0.817,-10.822,-0.001,11.524,-0.685,0.729,"Landed"],[6.793,141.392,62.307,-19.372,0.877,-10.952,48.095,11.662,-0.685,0.729,"Freefall"],[6.827,141.03,63.788,-18.987,0.883,-10.954,41.555,11.663,-0.685,0.729,"Freefall"],[6.863,140.666,65.05,-18.603,0.836,-11.037,35.015,11.584,-0.69,0.724,"Freefall"],[6.904,140.205,66.322,-18.131,0.815,-11.273,26.84,11.354,-0.705,0.71,"Freefall"],[6.938,139.781,67.175,-17.713,0.842,-11.432,19.482,11.194,-0.714,0.7,"Freefall"],[6.973,139.404,67.702,-17.343,0.835,-11.433,12.942,11.194,-0.714,0.7,"Freefall"],[7.007,139.023,68.011,-16.976,0.801,-11.512,6.402,11.112,-0.719,0.695,"Freefall"],[7.041,138.643,68.102,-16.609,0.801,-11.512,-0.138,11.112,-0.719,0.695,"Freefall"],[7.076,138.215,67.943,-16.196,0.835,-11.51,-7.495,11.114,-0.719,0.695,"Freefall"],[7.111,137.835,67.571,-15.829,0.835,-11.51,-14.035,11.114,-0.719,0.695,"Freefall"],[7.147,137.454,66.98,-15.462,0.801,-11.512,-20.575,11.112,-0.719,0.695,"Freefall"],[7.182,137.026,66.055,-15.049,0.801,-11.513,-27.933,11.111,-0.719,0.695,"Freefall"],[7.218,136.6,64.855,-14.634,0.842,-11.433,-35.29,11.193,-0.714,0.7,"Freefall"],[7.252,136.223,63.556,-14.264,0.842,-11.433,-41.83,11.194,-0.714,0.7,"Freefall"],[7.286,135.845,62.039,-13.895,0.842,-11.432,-48.37,11.194,-0.714,0.7,"Freefall"],[7.321,135.42,61.287,-13.479,0.778,-11.298,-0.141,11.063,-0.714,0.7,"Landed"],[7.362,134.95,61.186,-13.019,0.775,-11.258,-7.699,11.024,-0.714,0.7,"Running"],[7.403,134.528,60.744,-12.606,0.775,-11.257,-15.057,11.024,-0.714,0.7,"Running"],[7.445,134.06,60.59,-12.147,0.775,-11.225,1.766,10.993,-0.714,0.7,"Running"],[7.478,133.686,60.67,-11.78,0.775,-11.225,2.704,10.992,-0.714,0.7,"Running"],[7.514,133.265,60.778,-11.368,0.775,-11.225,2.949,10.992,-0.714,0.7,"Running"],[7.549,132.892,60.881,-11.003,0.775,-11.19,3.167,10.958,-0.714,0.7,"Running"],[7.583,132.472,61.002,-10.592,0.775,-11.19,3.247,10.958,-0.714,0.7,"Running"],[7.618,132.1,61.112,-10.227,0.775,-11.152,3.376,10.921,-0.714,0.7,"Running"],[7.653,131.728,61.227,-9.863,0.775,-11.152,3.475,10.921,-0.714,0.7,"Running"],[7.687,131.31,61.358,-9.454,0.775,-11.117,3.54,10.886,-0.714,0.7,"Running"],[7.723,130.941,61.479,-9.089,0.789,-10.965,3.687,11.019,-0.705,0.71,"Running"],[7.759,130.535,61.62,-8.671,0.817,-10.714,3.771,11.246,-0.69,0.724,"Running"],[7.797,130.14,61.763,-8.245,0.831,-10.471,3.831,11.458,-0.674,0.738,"Running"],[7.832,129.792,61.891,-7.862,0.845,-10.388,3.863,11.529,-0.669,0.743,"Running"],[7.867,129.405,62.037,-7.427,0.845,-10.301,3.889,11.602,-0.664,0.748,"Running"],[7.903,129.062,62.167,-7.04,0.845,-10.301,3.909,11.602,-0.664,0.748,"Running"],[7.938,128.671,62.306,-6.6,0.845,-10.505,3.352,11.832,-0.664,0.748,"Running"],[7.974,128.318,62.392,-6.203,0.845,-10.621,1.892,11.962,-0.664,0.748,"Running"],[8.007,127.916,62.431,-5.757,0.824,-10.858,0.536,11.752,-0.679,0.734,"Running"],[8.043,127.546,62.44,-5.373,0.775,-11.261,0.16,11.366,-0.705,0.71,"Running"],[8.077,127.159,62.266,-5.006,0.719,-11.802,-8.551,10.803,-0.738,0.674,"Running"],[8.111,126.748,61.858,-4.667,0.635,-12.681,-15.091,9.755,-0.797,0.605,"Running"],[8.145,126.311,61.233,-4.361,0.559,-13.392,-21.631,8.754,-0.841,0.542,"Running"],[8.182,125.794,61.128,-4.056,0.489,-13.997,2.95,7.75,-0.876,0.482,"Running"],[8.217,125.32,61.19,-3.813,0.44,-14.396,1.108,6.981,-0.902,0.432,"Running"],[8.252,124.773,61.211,-3.566,0.398,-14.697,0.287,6.325,-0.919,0.394,"Running"],[8.292,124.218,61.217,-3.339,0.356,-14.901,0.073,5.827,-0.932,0.362,"Running"],[8.325,123.653,61.218,-3.136,0.314,-15.171,0.019,5.084,-0.949,0.316,"Running"],[8.36,123.141,61.218,-2.986,0.251,-15.463,0.006,4.109,-0.967,0.255,"Running"],[8.395,122.558,61.219,-2.847,0.209,-15.623,0.001,3.454,-0.977,0.215,"Running"],[8.431,122.034,61.219,-2.747,0.154,-15.787,0,2.597,-0.987,0.16,"Running"],[8.473,121.374,61.219,-2.651,0.14,-15.844,0,2.227,-0.99,0.139,"Running"],[8.507,120.846,61.219,-2.579,0.133,-15.859,0,2.116,-0.991,0.132,"Running"],[8.541,120.317,61.219,-2.509,0.133,-15.859,0,2.116,-0.991,0.132,"Running"],[8.578,119.723,61.219,-2.429,0.133,-15.859,0,2.116,-0.991,0.132,"Running"],[8.613,119.194,61.219,-2.359,0.133,-15.859,0,2.116,-0.991,0.132,"Running"],[8.647,118.6,61.219,-2.275,0.154,-15.829,0,2.331,-0.989,0.146,"Running"],[8.681,118.074,61.219,-2.187,0.195,-15.741,0,2.866,-0.984,0.181,"Running"],[8.715,117.552,61.219,-2.079,0.223,-15.628,0,3.429,-0.977,0.215,"Running"],[8.748,117.032,61.198,-1.959,0.23,-15.577,-2.452,3.653,-0.974,0.228,"Running"],[8.786,116.448,61.177,-1.822,0.23,-15.577,0.096,3.654,-0.974,0.228,"Running"],[8.82,115.929,61.135,-1.7,0.23,-15.577,0.128,3.654,-0.974,0.228,"Running"],[8.855,115.41,61.146,-1.578,0.23,-15.577,0.244,3.654,-0.974,0.228,"Running"],[8.896,114.696,61.151,-1.411,0.23,-15.577,0.049,3.654,-0.974,0.228,"Running"],[8.93,114.176,61.152,-1.289,0.23,-15.577,0.015,3.654,-0.974,0.228,"Running"],[8.965,113.657,61.152,-1.167,0.23,-15.577,0.004,3.654,-0.974,0.228,"Running"],[8.999,113.138,61.373,-1.045,0.23,-15.577,53,3.654,-0.974,0.228,"Jumping"],[9.035,112.557,63.238,-0.909,0.302,-15.555,46.46,3.746,-0.972,0.235,"Freefall"],[9.069,112.044,64.664,-0.78,0.332,-15.475,39.92,4.065,-0.967,0.255,"Freefall"],[9.105,111.473,66.008,-0.615,0.374,-15.29,32.562,4.712,-0.955,0.296,"Freefall"],[9.146,110.847,67.177,-0.405,0.423,-15.047,24.387,5.439,-0.94,0.342,"Freefall"],[9.18,110.356,67.867,-0.208,0.486,-14.716,17.847,6.28,-0.919,0.394,"Freefall"],[9.217,109.876,68.34,0.012,0.48,-14.45,11.307,6.87,-0.902,0.432,"Freefall"],[9.252,109.34,68.61,0.271,0.52,-14.381,3.95,7.013,-0.899,0.438,"Freefall"],[9.285,108.865,68.619,0.503,0.52,-14.381,-2.59,7.013,-0.899,0.438,"Freefall"],[9.32,108.39,68.41,0.734,0.487,-14.383,-9.13,7.01,-0.899,0.438,"Freefall"],[9.353,107.915,67.983,0.966,0.48,-14.383,-15.67,7.01,-0.899,0.438,"Freefall"],[9.39,107.377,67.243,1.22,0.499,-14.518,-23.028,6.725,-0.908,0.419,"Freefall"],[9.424,106.896,66.352,1.44,0.479,-14.608,-29.568,6.526,-0.914,0.407,"Freefall"],[9.459,106.61,66.391,1.407,0.406,-10.524,37.394,2.166,-0.927,0.375,"Landed"],[9.492,106.14,67.561,1.581,0.356,-15.224,23.544,5.916,-0.935,0.355,"Landed"],[9.528,105.633,68.888,1.769,0.293,-15.893,53.006,6.057,-0.951,0.309,"Jumping"],[9.562,105.215,70.624,1.983,0.219,1.377,45.475,9.346,-0.975,0.222,"Freefall"],[9.597,105.147,72.176,2.31,0.199,-3.628,38.116,7.419,-0.988,0.153,"Freefall"],[9.632,104.952,73.324,2.522,0.115,-7.927,31.575,5.313,-0.998,0.063,"Freefall"],[9.666,104.617,74.254,2.651,-0.036,-11.887,25.035,2.614,-0.999,-0.049,"Freefall"],[9.701,104.102,75.04,2.666,-0.122,-15.222,17.678,-1.591,-0.987,-0.16,"Freefall"],[9.735,103.59,75.506,2.552,-0.241,-15.398,11.138,-4.34,-0.961,-0.276,"Freefall"],[9.771,103.031,75.771,2.35,-0.331,-14.812,3.78,-6.049,-0.925,-0.381,"Freefall"],[9.807,102.543,76.095,2.141,-0.401,-14.72,28.711,-6.426,-0.916,-0.4,"Landed"],[9.841,101.998,76.863,1.89,-0.461,-14.396,11.832,-6.983,-0.899,-0.438,"Landed"],[9.877,101.584,77.063,1.673,-0.524,-13.995,4.175,-7.754,-0.873,-0.488,"Running"],[9.916,100.963,77.149,1.285,-0.621,-13.161,0.787,-9.098,-0.821,-0.571,"Running"],[9.95,100.539,77.163,0.961,-0.698,-12.423,0.234,-10.083,-0.775,-0.632,"Running"],[9.988,100.137,77.167,0.611,-0.754,-11.805,0.069,-10.799,-0.734,-0.679,"Running"],[10.022,99.701,77.169,0.199,-0.761,-11.587,0.018,-11.034,-0.724,-0.69,"Running"],[10.057,99.315,77.39,-0.169,-0.761,-11.587,53,-11.034,-0.724,-0.69,"Jumping"],[10.097,98.836,79.411,-0.625,-0.695,-11.586,44.825,-11.035,-0.724,-0.69,"Freefall"],[10.131,98.454,80.782,-0.991,-0.701,-11.509,38.285,-11.115,-0.719,-0.695,"Freefall"],[10.166,98.074,81.936,-1.359,-0.735,-11.507,31.745,-11.118,-0.719,-0.695,"Freefall"],[10.201,97.647,82.973,-1.772,-0.701,-11.508,24.387,-11.116,-0.719,-0.695,"Freefall"],[10.236,97.267,83.663,-2.139,-0.735,-11.507,17.847,-11.118,-0.719,-0.695,"Freefall"],[10.27,96.839,84.179,-2.553,-0.701,-11.508,10.49,-11.116,-0.719,-0.695,"Freefall"],[10.306,96.459,84.406,-2.92,-0.701,-11.509,3.95,-11.115,-0.719,-0.695,"Freefall"],[10.34,96.079,84.416,-3.287,-0.735,-11.507,-2.59,-11.118,-0.719,-0.695,"Freefall"],[10.375,95.651,84.165,-3.701,-0.701,-11.508,-9.948,-11.116,-0.719,-0.695,"Freefall"],[10.411,95.271,83.711,-4.068,-0.701,-11.509,-16.488,-11.115,-0.719,-0.695,"Freefall"],[10.446,94.891,83.039,-4.435,-0.735,-11.507,-23.028,-11.118,-0.719,-0.695,"Freefall"],[10.48,94.511,82.148,-4.803,-0.735,-11.507,-29.568,-11.118,-0.719,-0.695,"Freefall"],[10.52,94.036,80.729,-5.262,-0.735,-11.507,-37.743,-11.118,-0.719,-0.695,"Freefall"],[10.555,93.656,79.348,-5.629,-0.735,-11.507,-44.283,-11.118,-0.719,-0.695,"Freefall"],[10.591,93.228,77.535,-6.043,-0.735,-11.507,-51.64,-11.118,-0.719,-0.695,"Freefall"],[10.627,92.801,75.445,-6.456,-0.701,-11.508,-58.998,-11.116,-0.719,-0.695,"Freefall"],[10.662,92.421,73.356,-6.823,-0.735,-11.507,-65.538,-11.118,-0.719,-0.695,"Freefall"],[10.7,91.946,70.438,-7.283,-0.701,-11.508,-73.713,-11.116,-0.719,-0.695,"Freefall"],[10.735,91.566,67.858,-7.65,-0.701,-11.509,-80.252,-11.115,-0.719,-0.695,"Freefall"],[10.77,91.136,65.928,-8.065,-0.757,-11.538,-1.668,-11.143,-0.719,-0.695,"Landed"],[10.807,90.752,65.924,-8.436,-0.775,-11.51,-0.001,-11.115,-0.719,-0.695,"Landed"],[10.842,90.371,65.664,-8.809,-0.775,-11.432,-10.839,-11.195,-0.714,-0.7,"Running"],[10.876,89.991,65.568,-9.183,-0.789,-11.354,0.629,-11.274,-0.71,-0.705,"Running"],[10.915,89.523,65.588,-9.658,-0.796,-11.195,0.257,-11.431,-0.7,-0.714,"Running"],[10.95,89.151,65.593,-10.04,-0.803,-11.115,0.078,-11.509,-0.695,-0.719,"Running"],[10.986,88.736,65.594,-10.474,-0.824,-10.965,0.02,-11.652,-0.685,-0.729,"Running"],[11.022,88.333,66.037,-10.918,-0.859,-10.64,52.182,-11.95,-0.659,-0.752,"Jumping"],[11.058,87.995,67.654,-11.325,-0.889,-9.977,45.642,-12.508,-0.621,-0.784,"Freefall"],[11.097,87.606,69.368,-11.859,-0.918,-9.067,37.467,-13.183,-0.565,-0.825,"Freefall"],[11.131,87.323,70.495,-12.305,-1.002,-8.143,30.927,-13.772,-0.506,-0.863,"Freefall"],[11.166,87.061,71.501,-12.839,-1.113,-6.352,23.57,-14.684,-0.394,-0.919,"Freefall"],[11.202,86.87,72.164,-13.332,-1.162,-5.484,17.03,-15.031,-0.342,-0.94,"Freefall"],[11.237,86.701,72.609,-13.833,-1.272,-4.746,10.49,-15.279,-0.289,-0.957,"Freefall"],[11.271,86.586,72.836,-14.348,-1.454,-2.282,3.95,-15.828,-0.118,-0.993,"Freefall"],[11.305,86.562,72.831,-14.942,-1.525,0.086,-3.408,-15.999,0.007,-1,"Freefall"],[11.341,86.577,72.595,-15.47,-1.579,0.631,-9.948,-15.988,0.042,-0.999,"Freefall"],[11.375,86.605,72.141,-15.998,-1.621,1.072,-16.488,-15.964,0.07,-0.998,"Freefall"],[11.409,86.665,71.369,-16.589,-1.637,1.978,-23.845,-15.877,0.125,-0.992,"Freefall"],[11.443,86.739,70.755,-17.109,-1.699,2.267,-1.473,-15.389,0.146,-0.989,"Landed"],[11.479,86.815,70.751,-17.62,-1.724,2.36,-0.001,-15.283,0.153,-0.988,"Landed"],[11.513,86.904,70.439,-18.193,-1.731,2.366,-11.787,-15.281,0.153,-0.988,"Running"],[11.548,86.986,69.954,-18.701,-1.731,2.472,-11.124,-15.263,0.16,-0.987,"Running"],[11.585,87.079,70.002,-19.274,-1.731,2.472,3.557,-15.263,0.16,-0.987,"Running"],[11.62,87.161,70.132,-19.783,-1.731,2.472,4.003,-15.263,0.16,-0.987,"Running"],[11.654,87.261,70.284,-20.353,-1.724,2.801,4.087,-15.2,0.181,-0.984,"Running"],[11.693,87.361,70.438,-20.925,-1.745,2.684,4.114,-15.223,0.174,-0.985,"Running"],[11.727,87.45,70.576,-21.432,-1.745,2.684,4.122,-15.223,0.174,-0.985,"Running"],[11.762,87.54,70.713,-21.939,-1.745,2.684,4.13,-15.223,0.174,-0.985,"Running"],[11.799,87.641,70.868,-22.51,-1.745,2.684,4.132,-15.223,0.174,-0.985,"Running"],[11.833,87.73,71.006,-23.018,-1.745,2.684,4.133,-15.223,0.174,-0.985,"Running"],[11.868,87.831,71.16,-23.589,-1.745,2.684,4.121,-15.223,0.174,-0.985,"Running"],[11.903,87.92,71.298,-24.096,-1.745,2.684,4.131,-15.223,0.174,-0.985,"Running"],[11.938,88.021,71.453,-24.667,-1.745,2.684,4.121,-15.223,0.174,-0.985,"Running"],[11.973,88.11,71.591,-25.174,-1.745,2.684,4.121,-15.223,0.174,-0.985,"Running"],[12.008,88.2,71.728,-25.682,-1.745,2.684,4.132,-15.223,0.174,-0.985,"Running"],[12.043,88.3,71.883,-26.253,-1.745,2.684,4.125,-15.223,0.174,-0.985,"Running"],[12.076,88.39,72.021,-26.76,-1.745,2.684,4.123,-15.223,0.174,-0.985,"Running"],[12.112,88.482,72.158,-27.267,-1.752,2.79,4.133,-15.203,0.181,-0.984,"Running"],[12.145,88.586,72.313,-27.837,-1.752,2.79,4.126,-15.203,0.181,-0.984,"Running"],[12.18,88.679,72.451,-28.344,-1.752,2.79,4.13,-15.203,0.181,-0.984,"Running"],[12.215,88.773,72.589,-28.851,-1.752,2.79,4.129,-15.203,0.181,-0.984,"Running"],[12.25,88.866,72.727,-29.357,-1.752,2.79,4.137,-15.203,0.181,-0.984,"Running"],[12.285,88.97,72.882,-29.928,-1.752,2.79,4.13,-15.203,0.181,-0.984,"Running"],[12.32,89.063,73.02,-30.434,-1.752,2.79,4.137,-15.203,0.181,-0.984,"Running"],[12.356,89.168,73.175,-31.004,-1.752,2.79,4.13,-15.203,0.181,-0.984,"Running"],[12.395,89.272,73.33,-31.574,-1.752,2.79,4.137,-15.203,0.181,-0.984,"Running"],[12.429,89.366,73.468,-32.081,-1.752,2.79,4.138,-15.203,0.181,-0.984,"Running"],[12.464,89.47,73.623,-32.651,-1.752,2.79,4.127,-15.203,0.181,-0.984,"Running"],[12.5,89.563,73.761,-33.158,-1.752,2.79,4.138,-15.203,0.181,-0.984,"Running"],[12.533,89.668,73.916,-33.728,-1.752,2.79,4.128,-15.203,0.181,-0.984,"Running"],[12.569,89.761,74.053,-34.235,-1.752,2.79,4.13,-15.203,0.181,-0.984,"Running"],[12.604,89.865,74.209,-34.805,-1.752,2.79,4.128,-15.203,0.181,-0.984,"Running"],[12.639,89.947,74.329,-35.248,-1.752,2.79,4.138,-15.203,0.181,-0.984,"Running"],[12.673,90.052,74.484,-35.818,-1.752,2.79,4.13,-15.203,0.181,-0.984,"Running"],[12.709,90.145,74.622,-36.325,-1.752,2.79,4.14,-15.203,0.181,-0.984,"Running"],[12.744,90.249,74.777,-36.895,-1.752,2.79,4.13,-15.203,0.181,-0.984,"Running"],[12.784,90.365,74.949,-37.529,-1.752,2.79,4.127,-15.203,0.181,-0.984,"Running"],[12.82,90.458,75.087,-38.035,-1.752,2.79,4.138,-15.203,0.181,-0.984,"Running"],[12.861,90.575,75.261,-38.668,-1.752,2.787,4.175,-15.184,0.181,-0.984,"Running"],[12.896,90.678,75.418,-39.238,-1.745,2.683,4.192,-15.204,0.174,-0.985,"Running"],[12.931,90.763,75.558,-39.745,-1.731,2.474,4.193,-15.241,0.16,-0.987,"Running"],[12.967,90.853,75.715,-40.317,-1.717,2.359,4.213,-15.24,0.153,-0.988,"Running"],[13,90.925,75.857,-40.826,-1.696,2.056,4.24,-15.285,0.132,-0.991,"Running"],[13.034,90.986,75.999,-41.337,-1.682,1.721,4.244,-15.328,0.111,-0.994,"Running"],[13.069,91.041,76.14,-41.848,-1.669,1.519,4.267,-15.325,0.098,-0.995,"Running"],[13.103,91.097,76.302,-42.422,-1.669,1.503,4.315,-15.326,0.098,-0.995,"Running"],[13.138,91.147,76.446,-42.933,-1.669,1.503,4.33,-15.326,0.098,-0.995,"Running"],[13.175,91.198,76.592,-43.443,-1.669,1.5,4.392,-15.298,0.098,-0.995,"Running"],[13.215,91.26,76.776,-44.081,-1.669,1.5,4.423,-15.298,0.098,-0.995,"Running"],[13.249,91.31,76.924,-44.591,-1.669,1.498,4.45,-15.28,0.098,-0.995,"Running"],[13.286,91.366,77.092,-45.163,-1.669,1.497,4.503,-15.27,0.098,-0.995,"Running"],[13.32,91.416,77.243,-45.672,-1.669,1.497,4.534,-15.27,0.098,-0.995,"Running"],[13.355,91.472,77.413,-46.245,-1.669,1.497,4.53,-15.27,0.098,-0.995,"Running"],[13.389,91.522,77.564,-46.754,-1.669,1.497,4.531,-15.27,0.098,-0.995,"Running"],[13.423,91.572,77.715,-47.263,-1.669,1.497,4.531,-15.27,0.098,-0.995,"Running"],[13.457,91.622,77.866,-47.772,-1.669,1.497,4.541,-15.27,0.098,-0.995,"Running"],[13.493,91.672,78.018,-48.281,-1.669,1.497,4.54,-15.27,0.098,-0.995,"Running"],[13.527,91.728,78.188,-48.854,-1.669,1.497,4.532,-15.27,0.098,-0.995,"Running"],[13.561,91.782,78.339,-49.362,-1.689,1.705,4.539,-15.25,0.111,-0.994,"Running"],[13.597,91.843,78.49,-49.87,-1.703,1.975,4.535,-15.221,0.132,-0.991,"Running"],[13.631,91.925,78.66,-50.44,-1.738,2.429,4.505,-15.162,0.16,-0.987,"Running"],[13.666,92.018,78.809,-50.943,-1.794,3.109,4.488,-15.049,0.208,-0.978,"Running"],[13.703,92.152,78.977,-51.504,-1.836,3.883,4.45,-14.885,0.255,-0.967,"Running"],[13.738,92.29,79.124,-51.998,-1.864,4.305,4.409,-14.779,0.282,-0.959,"Running"],[13.772,92.446,79.266,-52.492,-1.913,5.11,3.829,-14.986,0.329,-0.944,"Running"],[13.812,92.686,79.369,-53.112,-1.997,6.379,1.375,-14.672,0.407,-0.914,"Running"],[13.847,92.942,79.395,-53.655,-2.032,6.999,0.36,-14.388,0.438,-0.899,"Running"],[13.883,93.182,79.388,-54.131,-2.053,7.308,-3.268,-14.233,0.457,-0.889,"Running"],[13.917,93.462,79.071,-54.662,-2.066,7.511,-11.771,-14.127,0.469,-0.883,"Running"],[13.952,93.718,78.556,-55.13,-2.08,7.791,-18.311,-13.975,0.488,-0.873,"Running"],[13.993,94.041,80.612,-55.708,-2.015,7.807,45.642,-13.966,0.488,-0.873,"Freefall"],[14.034,94.334,82.17,-56.225,-2.054,7.907,38.285,-13.91,0.494,-0.869,"Freefall"],[14.067,94.628,83.452,-56.742,-2.021,7.904,30.927,-13.911,0.494,-0.869,"Freefall"],[14.104,94.922,84.459,-57.259,-2.021,7.904,23.57,-13.911,0.494,-0.869,"Freefall"],[14.138,95.151,85.051,-57.661,-2.075,7.968,17.847,-13.875,0.5,-0.866,"Freefall"],[14.174,95.182,85.389,-57.654,-2.169,2.496,4.446,-2.664,0.593,-0.805,"Freefall"],[14.21,95.316,85.415,-57.803,-2.328,5.764,-2.097,-6.115,0.71,-0.705,"Freefall"],[14.245,95.587,85.341,-58.056,-2.501,11.572,19.718,-9.14,0.801,-0.599,"Landed"],[14.285,96.157,86.665,-58.392,-2.792,14.577,19.553,-6.601,0.914,-0.407,"Landed"],[14.32,96.671,87.022,-58.527,-3.058,15.801,5.994,-2.459,0.991,-0.132,"Running"],[14.353,97.27,87.136,-58.548,3.107,15.997,1.531,0.306,1,0.021,"Running"],[14.388,97.803,87.163,-58.522,3.079,15.975,0.454,0.892,0.998,0.056,"Running"],[14.423,98.335,87.171,-58.489,3.079,15.968,0.135,1.005,0.998,0.063,"Running"],[14.457,98.867,87.174,-58.455,3.058,15.964,0.04,1.074,0.998,0.07,"Running"],[14.493,99.464,87.174,-58.395,3.002,15.865,0.01,2.071,0.991,0.132,"Running"],[14.528,100.056,87.175,-58.295,2.911,15.681,0.002,3.179,0.98,0.201,"Running"],[14.564,100.571,88.649,-58.166,2.834,15.179,48.095,5.023,0.944,0.329,"Freefall"],[14.603,101.116,90.299,-57.928,2.693,14.278,40.737,7.218,0.889,0.457,"Freefall"],[14.639,101.64,91.674,-57.648,2.692,14.028,33.38,7.695,0.876,0.482,"Freefall"],[14.673,102.092,92.664,-57.374,2.573,13.197,26.84,9.041,0.821,0.571,"Freefall"],[14.709,102.498,93.436,-57.037,2.365,11.59,20.3,11.025,0.714,0.7,"Freefall"],[14.743,102.9,94.044,-56.598,2.35,10.548,12.942,12.031,0.659,0.752,"Freefall"],[14.777,103.242,94.352,-56.195,2.322,10.141,6.402,12.376,0.632,0.775,"Freefall"],[14.812,103.571,94.443,-55.782,2.26,9.798,-0.138,12.649,0.61,0.792,"Freefall"],[14.846,103.889,94.316,-55.359,2.232,9.497,-6.678,12.877,0.593,0.805,"Freefall"],[14.882,104.236,93.912,-54.876,2.252,9.227,-14.035,13.071,0.576,0.817,"Freefall"],[14.916,104.577,93.233,-54.389,2.238,9.13,-21.393,13.139,0.571,0.821,"Freefall"],[14.952,104.872,92.397,-53.95,2.217,8.855,-27.933,13.326,0.553,0.833,"Freefall"],[14.993,105.228,91.046,-53.394,2.203,8.572,-36.108,13.51,0.536,0.844,"Freefall"],[15.027,105.511,89.72,-52.947,2.203,8.572,-42.648,13.51,0.536,0.844,"Freefall"],[15.061,105.794,88.175,-52.501,2.203,8.572,-49.188,13.51,0.536,0.844,"Freefall"],[15.097,106.112,86.178,-51.998,2.203,8.572,-56.545,13.51,0.536,0.844,"Freefall"],[15.132,106.395,84.17,-51.552,2.17,8.57,-63.085,13.512,0.536,0.844,"Freefall"],[15.166,106.678,81.945,-51.106,2.17,8.57,-69.625,13.512,0.536,0.844,"Freefall"],[15.2,106.997,79.18,-50.603,2.203,8.572,-76.983,13.51,0.536,0.844,"Freefall"],[15.236,107.281,76.492,-50.156,2.181,8.7,-83.522,13.528,0.542,0.841,"Landed"],[15.271,107.579,75.942,-49.713,2.199,9.179,8.428,13.107,0.576,0.817,"Landed"],[15.306,107.944,76.159,-49.238,2.269,10.244,3.31,12.289,0.643,0.766,"Running"],[15.34,108.296,76.219,-48.837,2.318,10.842,1.002,11.766,0.679,0.734,"Running"],[15.375,108.662,76.237,-48.449,2.346,11.108,0.298,11.515,0.695,0.719,"Running"],[15.416,109.133,76.243,-47.977,2.374,11.427,0.066,11.199,0.714,0.7,"Running"],[15.456,109.617,76.256,-47.518,2.395,11.728,0.56,10.883,0.734,0.679,"Running"],[15.493,110.062,76.265,-47.116,2.423,12.026,0.006,10.553,0.752,0.659,"Running"],[15.529,110.469,76.265,-46.772,2.471,12.368,0,10.15,0.775,0.632,"Running"],[15.57,110.999,76.265,-46.367,2.534,12.977,0,9.359,0.813,0.582,"Running"],[15.61,111.555,76.265,-46,2.59,13.556,0,8.499,0.848,0.53,"Running"],[15.646,112.012,76.265,-45.725,2.632,13.832,0,8.042,0.866,0.5,"Running"],[15.68,112.541,76.265,-45.441,2.681,14.266,0,7.245,0.893,0.451,"Running"],[15.714,113.022,76.265,-45.211,2.716,14.559,0,6.636,0.911,0.413,"Running"],[15.75,113.51,76.265,-44.996,2.751,14.731,0,6.245,0.922,0.388,"Running"],[15.785,114.066,76.265,-44.771,2.772,14.911,0,5.802,0.932,0.362,"Running"],[15.82,114.562,77.936,-44.583,2.818,14.993,47.277,5.586,0.937,0.349,"Freefall"],[15.856,115.122,79.556,-44.383,2.887,15.144,39.92,5.165,0.947,0.322,"Freefall"],[15.896,115.752,81.031,-44.183,2.922,15.312,31.745,4.642,0.957,0.289,"Freefall"],[15.93,116.26,81.967,-44.038,2.95,15.459,25.205,4.124,0.967,0.255,"Freefall"],[15.966,116.773,82.685,-43.911,2.965,15.606,18.665,3.528,0.977,0.215,"Freefall"],[16,117.291,83.184,-43.805,2.993,15.708,12.125,3.044,0.982,0.187,"Freefall"],[16.035,117.877,83.486,-43.7,3.055,15.773,4.767,2.686,0.986,0.167,"Freefall"],[16.07,118.4,83.511,-43.62,3.021,15.915,-4.267,2.354,0.989,0.146,"Landed"],[16.111,119.061,83.1,-43.53,3.009,15.861,-13.573,2.116,0.991,0.132,"Landed"],[16.145,119.656,82.47,-43.451,3.009,15.859,-13.11,2.116,0.991,0.132,"Running"],[16.181,120.184,82.48,-43.38,3.009,15.859,2.395,2.116,0.991,0.132,"Running"],[16.216,120.713,82.53,-43.312,3.023,15.882,0.892,1.937,0.993,0.118,"Running"],[16.251,121.309,82.547,-43.246,3.044,15.922,0.231,1.579,0.995,0.098,"Running"],[16.287,121.841,82.551,-43.198,3.065,15.944,0.069,1.341,0.996,0.084,"Running"],[16.321,122.373,82.553,-43.16,3.086,15.968,0.02,1.011,0.998,0.063,"Running"],[16.355,122.972,82.553,-43.132,3.107,15.99,0.005,0.576,0.999,0.035,"Running"],[16.389,123.505,82.553,-43.115,3.114,15.994,0.002,0.448,1,0.028,"Running"],[16.423,124.038,82.553,-43.103,3.135,15.998,0.001,0.24,1,0.014,"Running"],[16.458,124.572,82.553,-43.102,-3.135,16,0.001,0,1,0,"Running"],[16.493,125.172,82.553,-43.107,-3.128,15.999,0.001,-0.208,1,-0.014,"Running"],[16.527,125.705,82.553,-43.119,-3.107,15.994,0.001,-0.446,1,-0.028,"Running"],[16.561,126.238,82.553,-43.137,-3.107,15.99,0.001,-0.558,0.999,-0.035,"Running"],[16.597,126.771,82.553,-43.156,-3.107,15.99,0.001,-0.558,0.999,-0.035,"Running"],[16.632,127.37,82.539,-43.177,-3.107,15.99,-0.882,-0.558,0.999,-0.035,"Running"],[16.667,127.903,82.535,-43.195,-3.107,15.99,-0.704,-0.558,0.999,-0.035,"Running"],[16.701,128.503,82.526,-43.216,-3.107,15.99,0.15,-0.558,0.999,-0.035,"Running"],[16.738,129.103,82.514,-43.237,-3.107,15.99,0.264,-0.558,0.999,-0.035,"Running"],[16.773,129.569,82.503,-43.254,-3.107,15.99,0.057,-0.558,0.999,-0.035,"Running"],[16.811,130.235,82.483,-43.276,-3.114,15.994,-0.085,-0.453,1,-0.028,"Running"],[16.847,130.835,82.492,-43.288,-3.135,15.998,0.183,-0.226,1,-0.014,"Running"],[16.881,131.368,82.495,-43.287,3.128,16,0.058,0.111,1,0.007,"Running"],[16.916,131.902,82.683,-43.28,3.121,15.998,53,0.223,1,0.021,"Jumping"],[16.951,132.497,84.517,-43.267,-3.097,15.996,45.642,0.336,1,0.021,"Freefall"],[16.993,133.158,86.232,-43.253,-3.096,15.997,37.467,0.337,1,0.021,"Freefall"],[17.027,133.686,87.358,-43.242,-3.096,15.997,30.927,0.336,1,0.021,"Freefall"],[17.063,134.215,88.266,-43.231,-3.129,15.997,24.387,0.339,1,0.021,"Freefall"],[17.097,134.809,89.028,-43.215,-3.11,15.991,17.03,0.543,0.999,0.035,"Freefall"],[17.133,135.337,89.473,-43.193,3.112,15.983,10.49,0.745,0.999,0.049,"Freefall"],[17.167,135.864,89.7,-43.153,3.063,15.921,3.95,1.583,0.995,0.105,"Freefall"],[17.201,136.454,89.695,-43.077,3.048,15.816,-3.408,2.421,0.988,0.153,"Freefall"],[17.238,136.974,89.458,-42.982,2.952,15.668,-9.948,3.241,0.978,0.208,"Freefall"],[17.276,137.614,88.857,-42.818,2.915,15.361,-18.123,4.476,0.959,0.282,"Freefall"],[17.311,138.118,88.13,-42.657,2.826,15.138,-24.663,5.18,0.944,0.329,"Freefall"],[17.346,138.672,87.052,-42.443,2.803,14.763,-32.02,6.168,0.922,0.388,"Freefall"],[17.382,139.154,85.862,-42.226,2.761,14.531,-38.56,6.698,0.908,0.419,"Freefall"],[17.416,139.634,85.648,-41.991,2.66,14.274,-3.008,7.241,0.889,0.457,"Landed"],[17.451,140.104,85.504,-41.74,2.625,13.995,-8.542,7.754,0.873,0.488,"Running"],[17.485,140.624,85.03,-41.44,2.604,13.803,-15.899,8.091,0.863,0.506,"Running"],[17.521,141.08,84.844,-41.164,2.576,13.594,-0.049,8.438,0.848,0.53,"Running"],[17.556,141.584,84.844,-40.839,2.548,13.337,0.018,8.839,0.833,0.553,"Running"],[17.59,142.023,84.845,-40.536,2.52,13.026,0.006,9.291,0.813,0.582,"Running"],[17.625,142.453,84.845,-40.22,2.485,12.771,0.002,9.638,0.797,0.605,"Running"],[17.66,142.925,84.845,-39.85,2.464,12.54,0.001,9.938,0.784,0.621,"Running"],[17.695,143.338,84.845,-39.512,2.443,12.284,0.001,10.252,0.766,0.643,"Running"],[17.729,143.746,84.845,-39.169,2.436,12.212,0.001,10.338,0.762,0.648,"Running"],[17.763,144.201,84.845,-38.778,2.429,12.112,0.001,10.455,0.757,0.653,"Running"],[17.799,144.605,84.84,-38.429,2.429,12.112,-0.115,10.455,0.757,0.653,"Running"],[17.833,145.009,84.842,-38.081,2.429,12.112,0.086,10.455,0.757,0.653,"Running"],[17.867,145.463,84.782,-37.689,2.429,12.112,-4.034,10.455,0.757,0.653,"Running"],[17.903,145.866,85.299,-37.341,2.443,12.112,51.365,10.455,0.757,0.653,"Freefall"],[17.938,146.267,86.889,-36.995,2.463,12.11,44.825,10.458,0.757,0.653,"Freefall"],[17.973,146.717,88.417,-36.606,2.496,12.111,37.467,10.456,0.757,0.653,"Freefall"],[18.013,147.167,89.668,-36.217,2.463,12.109,30.11,10.458,0.757,0.653,"Freefall"],[18.046,147.616,90.644,-35.828,2.489,12.048,22.752,10.528,0.752,0.659,"Freefall"],[18.084,148.011,91.28,-35.476,2.435,11.891,16.212,10.705,0.743,0.669,"Freefall"],[18.126,148.543,91.798,-34.981,2.426,11.521,7.22,11.103,0.719,0.695,"Freefall"],[18.161,148.914,91.916,-34.604,2.391,11.057,0.68,11.564,0.69,0.724,"Freefall"],[18.194,149.267,91.816,-34.211,2.336,10.399,-5.86,12.16,0.648,0.762,"Freefall"],[18.228,149.642,91.443,-33.749,2.294,9.864,-13.218,12.598,0.616,0.788,"Freefall"],[18.264,149.96,90.88,-33.327,2.266,9.508,-19.758,12.869,0.593,0.805,"Freefall"],[18.298,150.268,90.099,-32.898,2.245,9.157,-26.298,13.121,0.571,0.821,"Freefall"],[18.333,150.565,89.1,-32.46,2.177,8.798,-32.837,13.364,0.548,0.837,"Freefall"],[18.368,150.88,87.715,-31.953,2.091,8.147,-40.195,13.817,0.506,0.863,"Landed"],[18.402,151.132,87.077,-31.483,2.025,7.236,3.925,14.271,0.451,0.893,"Landed"],[18.438,151.386,87.228,-30.939,1.976,6.437,2.545,14.648,0.4,0.916,"Running"],[18.473,151.586,87.275,-30.445,1.92,5.717,0.782,14.943,0.355,0.935,"Running"],[18.507,151.754,87.289,-29.939,1.843,4.611,0.233,15.321,0.282,0.959,"Running"],[18.541,151.893,87.293,-29.424,1.808,3.85,0.069,15.529,0.235,0.972,"Running"],[18.577,152.023,87.294,-28.838,1.759,3.141,0.017,15.688,0.194,0.981,"Running"],[18.612,152.115,87.295,-28.313,1.703,2.428,0.005,15.814,0.146,0.989,"Running"],[18.646,152.187,87.295,-27.717,1.669,1.595,0,15.92,0.098,0.995,"Running"],[18.68,152.235,87.295,-27.186,1.648,1.355,0.001,15.943,0.084,0.996,"Running"],[18.714,152.272,87.295,-26.654,1.634,1.011,0,15.968,0.063,0.998,"Running"],[18.748,152.306,87.295,-26.122,1.634,1.005,0,15.968,0.063,0.998,"Running"],[18.785,152.343,87.295,-25.523,1.634,1.005,0,15.968,0.063,0.998,"Running"],[18.819,152.377,87.295,-24.991,1.634,1.005,0,15.968,0.063,0.998,"Running"],[18.855,152.414,87.295,-24.392,1.634,1.005,0,15.968,0.063,0.998,"Running"],[18.895,152.452,87.295,-23.793,1.634,1.005,0,15.968,0.063,0.998,"Running"],[18.929,152.485,87.295,-23.261,1.634,1.005,0,15.968,0.063,0.998,"Running"],[18.964,152.523,87.308,-22.662,1.634,1.005,0.679,15.968,0.063,0.998,"Running"],[18.999,152.557,87.316,-22.13,1.634,1.005,0.003,15.968,0.063,0.998,"Running"],[19.033,152.594,88.79,-21.533,1.694,1.004,48.095,15.969,0.063,0.998,"Freefall"],[19.068,152.627,90.271,-21.005,1.7,1.003,41.555,15.968,0.063,0.998,"Freefall"],[19.104,152.66,91.533,-20.478,1.667,1.001,35.015,15.969,0.063,0.998,"Freefall"],[19.139,152.697,92.693,-19.884,1.7,1.003,27.657,15.969,0.063,0.998,"Freefall"],[19.18,152.734,93.577,-19.291,1.667,1.001,20.3,15.969,0.063,0.998,"Freefall"],[19.215,152.77,94.185,-18.697,1.693,0.898,12.942,15.975,0.056,0.998,"Freefall"],[19.257,152.801,94.537,-18.037,1.639,0.665,4.767,15.986,0.042,0.999,"Freefall"],[19.293,152.819,94.573,-17.509,1.625,0.448,-1.773,15.994,0.028,1,"Freefall"],[19.327,152.824,94.354,-16.914,1.623,-0.091,-9.13,16,-0.007,1,"Freefall"],[19.362,152.812,93.927,-16.386,1.562,-0.589,-15.67,15.989,-0.042,0.999,"Freefall"],[19.402,152.77,93.086,-15.726,1.54,-1.413,-23.845,15.937,-0.091,0.996,"Freefall"],[19.437,152.711,92.169,-15.201,1.437,-2.154,-30.385,15.943,-0.139,0.99,"Landed"],[19.471,152.607,91.08,-14.609,1.355,-3.088,-7.574,15.701,-0.194,0.981,"Landed"],[19.506,152.484,91.188,-14.09,1.306,-4.05,3.804,15.479,-0.255,0.967,"Running"],[19.54,152.331,91.262,-13.58,1.25,-4.917,1.28,15.226,-0.309,0.951,"Running"],[19.575,152.129,91.286,-13.014,1.201,-5.664,0.329,14.964,-0.355,0.935,"Running"],[19.61,151.929,91.292,-12.52,1.166,-6.18,0.097,14.758,-0.388,0.922,"Running"],[19.645,151.687,92.567,-11.973,1.187,-6.693,48.912,14.533,-0.419,0.908,"Freefall"],[19.681,151.486,93.898,-11.556,1.122,-7.233,43.19,14.271,-0.457,0.889,"Freefall"],[19.715,151.2,95.365,-11.035,1.093,-8.064,35.832,13.819,-0.506,0.863,"Freefall"],[19.749,150.919,96.437,-10.587,1.018,-8.723,29.292,13.413,-0.548,0.837,"Freefall"],[19.786,150.582,97.382,-10.097,1.002,-9.377,21.935,12.964,-0.588,0.809,"Freefall"],[19.826,150.179,98.108,-9.574,0.953,-10.012,13.76,12.48,-0.627,0.779,"Freefall"],[19.862,149.842,98.444,-9.166,0.892,-10.336,7.22,12.213,-0.648,0.762,"Freefall"],[19.896,149.495,98.562,-8.768,0.864,-10.673,0.68,11.92,-0.669,0.743,"Freefall"],[19.93,149.091,98.435,-8.332,0.876,-10.952,-6.678,11.664,-0.685,0.729,"Freefall"],[19.966,148.723,98.089,-7.952,0.808,-11.247,-13.218,11.38,-0.705,0.71,"Freefall"],[20.001,148.29,97.704,-7.538,0.737,-11.804,0.329,10.824,-0.738,0.674,"Landed"],[20.042,147.837,97.757,-7.145,0.677,-12.296,1.037,10.237,-0.771,0.637,"Running"],[20.083,147.314,99.812,-6.738,0.647,-12.954,45.642,9.39,-0.813,0.582,"Freefall"],[20.124,146.767,101.527,-6.368,0.611,-13.545,37.467,8.515,-0.848,0.53,"Freefall"],[20.157,146.309,102.653,-6.103,0.515,-14.032,30.927,7.686,-0.88,0.476,"Freefall"],[20.194,145.777,103.66,-5.839,0.486,-14.513,23.57,6.736,-0.908,0.419,"Freefall"],[20.229,145.232,104.39,-5.6,0.465,-14.706,16.212,6.304,-0.919,0.394,"Freefall"],[20.265,144.744,104.808,-5.396,0.451,-14.791,9.672,6.101,-0.925,0.381,"Freefall"],[20.304,144.131,105.024,-5.15,0.444,-14.876,1.497,5.891,-0.93,0.368,"Freefall"],[20.338,143.638,104.951,-4.96,0.423,-14.989,-5.043,5.596,-0.937,0.349,"Freefall"],[20.375,143.134,104.76,-4.783,0.301,-15.194,-0.22,5.031,-0.951,0.309,"Landed"],[20.409,142.558,104.657,-4.617,0.237,-15.491,-7.231,4.002,-0.969,0.249,"Running"],[20.443,142.039,104.66,-4.495,0.216,-15.623,2.465,3.454,-0.977,0.215,"Running"],[20.479,141.517,104.706,-4.384,0.195,-15.672,2.217,3.223,-0.98,0.201,"Running"],[20.513,140.929,104.738,-4.267,0.154,-15.695,0.007,3.108,-0.986,0.167,"Running"],[20.548,140.405,104.738,-4.163,0.126,-15.695,0.001,3.108,-0.992,0.125,"Running"],[20.583,139.817,104.738,-4.047,0.105,-15.695,0.001,3.108,-0.995,0.105,"Running"],[20.62,139.292,104.687,-3.97,0.115,-15.928,-4.086,1.508,-0.996,0.091,"Freefall"],[20.654,138.699,104.38,-3.925,0.122,-15.967,-11.444,1.02,-0.998,0.063,"Freefall"],[20.695,138.105,103.798,-3.894,0.082,-15.981,-18.801,0.778,-0.999,0.049,"Freefall"],[20.729,137.582,103.048,-3.847,0.083,-15.981,-25.341,0.777,-0.999,0.049,"Freefall"],[20.763,137.017,101.945,-3.705,0.117,-15.978,-32.694,0.786,-0.999,0.049,"Freefall"],[20.799,136.52,100.733,-3.56,0.083,-15.959,-39.182,0.828,-0.999,0.049,"Freefall"],[20.835,135.957,99.113,-3.418,0.117,-15.965,-46.448,0.817,-0.999,0.049,"Freefall"],[20.876,135.394,97.22,-3.273,0.083,-15.956,-53.687,0.842,-0.999,0.049,"Freefall"],[20.916,134.764,94.798,-3.129,0.083,-15.963,-61.767,0.824,-0.999,0.049,"Freefall"],[20.951,134.258,92.979,-3.018,0.058,-15.635,-15.672,2.033,-0.999,0.049,"Landed"],[20.985,133.704,93.497,-2.925,0.055,-14.197,52.956,2.703,-0.999,0.049,"Jumping"],[21.019,133.18,95.141,-2.901,0.114,-15.977,46.417,0.785,-0.999,0.049,"Freefall"],[21.055,132.586,96.728,-2.874,0.115,-15.981,39.06,0.78,-0.999,0.049,"Freefall"],[21.089,132.058,97.908,-2.845,0.136,-15.969,32.52,0.997,-0.998,0.063,"Freefall"],[21.123,131.531,98.869,-2.803,0.164,-15.936,25.98,1.432,-0.996,0.091,"Freefall"],[21.16,131.005,99.612,-2.75,0.138,-15.913,19.44,1.667,-0.995,0.105,"Freefall"],[21.196,130.414,100.188,-2.685,0.145,-15.901,12.083,1.779,-0.994,0.111,"Freefall"],[21.237,129.692,100.517,-2.605,0.178,-15.901,3.09,1.782,-0.994,0.111,"Freefall"],[21.272,129.232,100.512,-2.553,0.145,-15.901,-2.632,1.779,-0.994,0.111,"Freefall"],[21.312,128.51,100.166,-2.473,0.178,-15.901,-11.625,1.782,-0.994,0.111,"Freefall"],[21.346,128.05,99.732,-2.421,0.145,-15.901,-17.347,1.779,-0.994,0.111,"Freefall"],[21.382,127.459,98.928,-2.355,0.145,-15.901,-24.705,1.779,-0.994,0.111,"Freefall"],[21.416,126.934,97.982,-2.297,0.145,-15.901,-31.245,1.779,-0.994,0.111,"Freefall"],[21.45,126.409,96.818,-2.238,0.145,-15.901,-37.785,1.779,-0.994,0.111,"Freefall"],[21.484,125.813,95.248,-2.171,0.114,-15.91,-45.142,1.784,-0.994,0.111,"Landed"],[21.52,125.283,95.215,-2.114,0.098,-15.912,5.83,1.673,-0.995,0.105,"Running"],[21.555,124.685,95.383,-2.057,0.091,-15.934,3.63,1.452,-0.996,0.091,"Running"],[21.59,124.154,95.406,-2.011,0.084,-15.944,-0.055,1.339,-0.996,0.084,"Running"],[21.624,123.556,95.406,-1.964,0.07,-15.953,0,1.228,-0.997,0.077,"Running"],[21.658,123.09,95.406,-1.933,0.056,-15.972,0,0.937,-0.998,0.056,"Running"],[21.694,122.491,95.406,-1.905,0.021,-15.99,0,0.575,-0.999,0.035,"Running"],[21.729,121.958,95.406,-1.902,-0.035,-15.998,0,-0.244,-1,-0.021,"Running"],[21.765,121.359,95.406,-1.939,-0.119,-15.917,0,-1.621,-0.995,-0.105,"Running"],[21.805,120.7,95.406,-2.04,-0.195,-15.723,0,-2.961,-0.982,-0.187,"Running"],[21.839,120.179,95.406,-2.151,-0.244,-15.584,0,-3.626,-0.974,-0.228,"Running"],[21.874,119.6,95.406,-2.308,-0.328,-15.299,0,-4.681,-0.955,-0.296,"Running"],[21.909,119.101,95.406,-2.496,-0.405,-14.807,0,-6.062,-0.925,-0.381,"Running"],[21.944,118.613,97.101,-2.706,-0.365,-14.575,48.095,-6.602,-0.911,-0.413,"Freefall"],[21.978,118.132,98.582,-2.925,-0.4,-14.569,41.555,-6.614,-0.911,-0.413,"Freefall"],[22.013,117.592,99.987,-3.174,-0.373,-14.524,34.197,-6.713,-0.908,-0.419,"Freefall"],[22.047,117.114,101.004,-3.401,-0.387,-14.39,27.657,-6.996,-0.899,-0.438,"Freefall"],[22.083,116.642,101.803,-3.639,-0.469,-14.134,21.117,-7.497,-0.88,-0.476,"Freefall"],[22.117,116.185,102.384,-3.904,-0.56,-13.523,14.577,-8.549,-0.841,-0.542,"Freefall"],[22.152,115.704,102.778,-4.253,-0.632,-12.507,7.22,-9.978,-0.779,-0.627,"Freefall"],[22.187,115.311,102.896,-4.606,-0.79,-11.327,0.68,-11.297,-0.7,-0.714,"Freefall"],[22.223,114.922,102.768,-5.055,-0.869,-9.833,-6.678,-12.619,-0.61,-0.792,"Freefall"],[22.258,114.626,102.423,-5.493,-1.035,-8.107,-13.218,-13.79,-0.494,-0.869,"Freefall"],[22.297,114.347,101.685,-6.091,-1.148,-5.843,-21.393,-14.894,-0.362,-0.932,"Freefall"],[22.332,114.173,100.849,-6.59,-1.197,-4.97,-27.933,-15.208,-0.309,-0.951,"Freefall"],[22.366,114.004,99.648,-7.16,-1.246,-4.213,-35.29,-15.435,-0.262,-0.965,"Freefall"],[22.401,113.88,98.608,-7.673,-1.338,-3.332,-5.652,-15.422,-0.208,-0.978,"Landed"],[22.436,113.785,98.594,-8.186,-1.417,-2.55,-0.002,-15.441,-0.16,-0.987,"Landed"],[22.471,113.707,98.377,-8.768,-1.466,-1.767,-10.152,-15.557,-0.111,-0.994,"Running"],[22.507,113.659,97.916,-9.288,-1.501,-1.224,-16.692,-15.615,-0.077,-0.997,"Running"],[22.541,113.626,97.93,-9.809,-1.515,-0.881,3.138,-15.643,-0.056,-0.998,"Running"],[22.575,113.593,98.054,-10.395,-1.515,-0.875,3.308,-15.643,-0.056,-0.998,"Running"],[22.609,113.564,98.164,-10.917,-1.515,-0.875,3.262,-15.643,-0.056,-0.998,"Running"],[22.644,113.534,98.272,-11.438,-1.515,-0.875,3.248,-15.643,-0.056,-0.998,"Running"],[22.68,113.502,98.394,-12.025,-1.515,-0.875,3.242,-15.643,-0.056,-0.998,"Running"],[22.716,113.472,98.502,-12.546,-1.515,-0.875,3.246,-15.643,-0.056,-0.998,"Running"],[22.751,113.44,98.624,-13.133,-1.515,-0.875,3.242,-15.643,-0.056,-0.998,"Running"],[22.784,113.41,98.732,-13.654,-1.515,-0.875,3.24,-15.643,-0.056,-0.998,"Running"],[22.819,113.381,98.84,-14.176,-1.515,-0.875,3.241,-15.643,-0.056,-0.998,"Running"],[22.854,113.352,98.948,-14.697,-1.515,-0.875,3.245,-15.643,-0.056,-0.998,"Running"],[22.895,113.316,100.647,-15.354,-1.483,-0.89,47.277,-15.974,-0.056,-0.998,"Freefall"],[22.929,113.283,102.266,-15.948,-1.448,-0.892,39.92,-15.975,-0.056,-0.998,"Freefall"],[22.963,113.25,103.474,-16.475,-1.434,-1.003,33.38,-15.969,-0.063,-0.998,"Freefall"],[23.002,113.206,104.573,-17.068,-1.413,-1.334,26.022,-15.944,-0.084,-0.996,"Freefall"],[23.035,113.157,105.318,-17.595,-1.399,-1.554,19.482,-15.924,-0.098,-0.995,"Freefall"],[23.071,113.1,105.844,-18.12,-1.412,-1.952,12.942,-15.88,-0.125,-0.992,"Freefall"],[23.109,113.013,106.196,-18.775,-1.365,-2.22,4.767,-15.845,-0.139,-0.99,"Freefall"],[23.145,112.931,106.222,-19.364,-1.365,-2.225,-2.59,-15.845,-0.139,-0.99,"Freefall"],[23.18,112.867,106.051,-19.822,-1.398,-2.223,-8.313,-15.845,-0.139,-0.99,"Freefall"],[23.214,112.784,105.586,-20.411,-1.365,-2.225,-15.67,-15.845,-0.139,-0.99,"Freefall"],[23.249,112.711,104.941,-20.935,-1.398,-2.223,-22.21,-15.845,-0.139,-0.99,"Freefall"],[23.285,112.628,103.955,-21.524,-1.428,-2.207,-29.568,-15.709,-0.139,-0.99,"Landed"],[23.321,112.556,103.16,-22.04,-1.431,-2.161,-3.4,-15.375,-0.139,-0.99,"Running"],[23.355,112.475,103.096,-22.617,-1.431,-2.161,-4.98,-15.374,-0.139,-0.99,"Running"],[23.389,112.403,103.028,-23.129,-1.431,-2.161,-0.018,-15.374,-0.139,-0.99,"Running"],[23.423,112.33,102.807,-23.648,-1.431,-2.184,-9.724,-15.542,-0.139,-0.99,"Running"],[23.457,112.257,102.36,-24.165,-1.431,-2.178,-16.264,-15.5,-0.139,-0.99,"Running"],[23.492,112.184,101.696,-24.682,-1.431,-2.183,-22.804,-15.53,-0.139,-0.99,"Running"],[23.526,112.102,101.223,-25.264,-1.431,-2.183,0.797,-15.53,-0.139,-0.99,"Running"],[23.561,112.033,101.299,-25.783,-1.438,-2.074,2.775,-15.545,-0.132,-0.991,"Running"],[23.597,111.958,101.408,-26.367,-1.452,-1.876,2.976,-15.598,-0.118,-0.993,"Running"],[23.631,111.896,101.508,-26.887,-1.459,-1.86,3.011,-15.6,-0.118,-0.993,"Running"],[23.667,111.83,101.621,-27.472,-1.459,-1.754,3.008,-15.633,-0.111,-0.994,"Running"],[23.708,111.764,101.733,-28.059,-1.459,-1.754,2.933,-15.637,-0.111,-0.994,"Running"],[23.742,111.706,101.83,-28.58,-1.459,-1.754,2.91,-15.637,-0.111,-0.994,"Running"],[23.777,111.64,101.939,-29.167,-1.459,-1.756,2.878,-15.657,-0.111,-0.994,"Running"],[23.813,111.582,102.033,-29.689,-1.459,-1.757,2.806,-15.661,-0.111,-0.994,"Running"],[23.848,111.516,102.138,-30.276,-1.459,-1.757,2.774,-15.661,-0.111,-0.994,"Running"],[23.882,111.457,102.23,-30.798,-1.459,-1.759,2.751,-15.68,-0.111,-0.994,"Running"],[23.916,111.399,102.32,-31.321,-1.459,-1.759,2.675,-15.683,-0.111,-0.994,"Running"],[23.951,111.333,102.42,-31.909,-1.459,-1.759,2.642,-15.683,-0.111,-0.994,"Running"],[23.986,111.274,102.508,-32.432,-1.459,-1.759,2.635,-15.683,-0.111,-0.994,"Running"],[24.021,111.208,102.606,-33.02,-1.459,-1.759,2.632,-15.683,-0.111,-0.994,"Running"],[24.056,111.149,102.694,-33.543,-1.459,-1.759,2.631,-15.683,-0.111,-0.994,"Running"],[24.09,111.091,102.782,-34.065,-1.466,-1.759,2.63,-15.683,-0.111,-0.994,"Running"],[24.125,111.038,102.87,-34.589,-1.487,-1.472,2.645,-15.707,-0.091,-0.996,"Running"],[24.165,110.984,102.981,-35.244,-1.501,-1.211,2.675,-15.724,-0.077,-0.997,"Running"],[24.201,110.952,103.07,-35.768,-1.529,-0.749,2.706,-15.743,-0.042,-0.999,"Running"],[24.235,110.933,103.173,-36.359,-1.557,-0.242,2.752,-15.749,-0.014,-1,"Running"],[24.269,110.934,103.266,-36.884,-1.592,0.212,2.801,-15.741,0.014,-1,"Running"],[24.305,110.957,103.372,-37.473,-1.641,0.967,2.863,-15.699,0.063,-0.998,"Running"],[24.34,111,103.469,-37.995,-1.676,1.512,2.922,-15.647,0.098,-0.995,"Running"],[24.375,111.063,103.566,-38.517,-1.731,2.326,2.868,-15.686,0.153,-0.988,"Running"],[24.416,111.187,103.658,-39.17,-1.801,3.49,1.397,-15.614,0.222,-0.975,"Running"],[24.451,111.335,103.685,-39.751,-1.857,4.282,0.375,-15.416,0.269,-0.963,"Running"],[24.485,111.495,103.692,-40.26,-1.899,5.119,0.111,-15.159,0.322,-0.947,"Running"],[24.521,111.673,103.694,-40.762,-1.934,5.536,0.033,-15.011,0.349,-0.937,"Running"],[24.557,111.889,103.694,-41.322,-1.948,5.875,0.009,-14.882,0.368,-0.93,"Running"],[24.59,112.086,103.623,-41.818,-1.948,5.89,-4.899,-14.876,0.368,-0.93,"Running"],[24.632,112.331,103.507,-42.438,-1.948,5.89,53,-14.876,0.368,-0.93,"Jumping"],[24.673,112.575,105.528,-43.053,-1.882,5.891,44.825,-14.876,0.368,-0.93,"Freefall"],[24.707,112.77,106.899,-43.544,-1.914,5.894,38.285,-14.875,0.368,-0.93,"Freefall"],[24.748,113.013,108.307,-44.159,-1.881,5.891,30.11,-14.876,0.368,-0.93,"Freefall"],[24.784,113.232,109.283,-44.711,-1.881,5.891,22.752,-14.876,0.368,-0.93,"Freefall"],[24.82,113.427,109.919,-45.203,-1.914,5.894,16.212,-14.875,0.368,-0.93,"Freefall"],[24.854,113.646,110.374,-45.756,-1.881,5.891,8.855,-14.876,0.368,-0.93,"Freefall"],[24.894,113.866,110.552,-46.309,-1.881,5.891,1.497,-14.876,0.368,-0.93,"Freefall"],[24.929,114.06,110.48,-46.8,-1.914,5.894,-5.043,-14.875,0.368,-0.93,"Freefall"],[24.963,114.282,110.137,-47.352,-1.895,6.082,-12.4,-14.799,0.381,-0.925,"Freefall"],[24.999,114.485,110.238,-47.844,-1.965,6.192,11.338,-14.77,0.388,-0.922,"Landed"],[25.034,114.916,110.49,-48.195,-1.99,14.861,3.64,-5.876,0.931,-0.365,"Running"],[25.07,115.415,110.555,-48.383,-2.018,15.039,1.093,-5.461,0.941,-0.339,"Running"],[25.104,115.919,110.575,-48.558,-2.032,15.151,0.324,-5.144,0.948,-0.319,"Running"],[25.138,116.488,110.581,-48.747,-2.046,15.229,0.083,-4.908,0.952,-0.306,"Running"],[25.174,116.997,111.241,-48.906,-2.08,15.296,52.182,-4.695,0.96,-0.279,"Jumping"],[25.208,117.57,113.045,-49.029,-2.104,15.041,44.825,-1.313,0.863,0.506,"Freefall"],[25.245,118.059,114.416,-48.984,-2.122,14.375,38.285,3.407,0.852,0.524,"Freefall"],[25.284,118.637,115.824,-48.712,-2.129,13.577,30.11,8.428,0.848,0.53,"Freefall"],[25.318,119.09,116.705,-48.43,-2.129,13.569,23.57,8.479,0.848,0.53,"Freefall"],[25.352,119.542,117.368,-48.147,-2.129,13.569,17.03,8.479,0.848,0.53,"Freefall"],[25.389,120.051,117.853,-47.829,-2.129,13.569,9.672,8.479,0.848,0.53,"Freefall"],[25.423,120.503,118.053,-47.546,-2.129,13.569,3.132,8.479,0.848,0.53,"Freefall"],[25.459,120.955,118.035,-47.264,-2.129,13.569,-3.408,8.479,0.848,0.53,"Freefall"],[25.499,121.577,117.654,-46.875,-2.129,13.569,-12.4,8.479,0.848,0.53,"Freefall"],[25.534,122.029,117.118,-46.593,-2.129,13.569,-18.94,8.479,0.848,0.53,"Freefall"],[25.569,122.482,116.364,-46.31,-2.129,13.569,-25.48,8.479,0.848,0.53,"Freefall"],[25.603,122.934,115.392,-46.027,-2.129,13.569,-32.02,8.479,0.848,0.53,"Freefall"],[25.638,123.386,114.202,-45.745,-2.129,13.569,-38.56,8.479,0.848,0.53,"Freefall"],[25.673,123.894,112.603,-45.426,-2.136,13.512,-45.918,8.568,0.844,0.536,"Freefall"],[25.707,124.343,110.95,-45.138,-2.143,13.449,-52.458,8.667,0.841,0.542,"Landed"],[25.743,124.845,110.386,-44.809,-2.171,13.275,2.831,8.932,0.829,0.559,"Landed"],[25.784,125.334,111.694,-44.462,-2.234,12.76,48.912,9.651,0.792,0.61,"Freefall"],[25.818,125.799,113.375,-44.082,-2.31,12.073,41.555,10.499,0.752,0.659,"Freefall"],[25.854,126.183,114.638,-43.713,-2.408,11.087,35.015,11.533,0.685,0.729,"Freefall"],[25.888,126.559,115.797,-43.246,-2.574,8.979,27.657,13.237,0.553,0.833,"Freefall"],[25.923,126.827,116.597,-42.785,-2.652,7.556,21.117,14.103,0.469,0.883,"Freefall"],[25.96,127.104,117.235,-42.253,-2.674,7.314,13.76,14.23,0.457,0.889,"Freefall"],[25.993,127.342,117.571,-41.776,-2.694,7.02,7.22,14.378,0.438,0.899,"Freefall"],[26.028,127.57,117.689,-41.294,-2.716,6.75,0.68,14.506,0.419,0.908,"Freefall"],[26.062,127.816,118.458,-40.746,-2.737,6.42,24.285,14.655,0.4,0.916,"Landed"],[26.102,128.05,118.956,-40.194,-2.744,6.2,6.948,14.75,0.388,0.922,"Running"],[26.137,128.256,119.08,-39.702,-2.744,6.2,2.074,14.75,0.388,0.922,"Running"],[26.171,128.487,119.12,-39.148,-2.758,6.098,0.529,14.792,0.381,0.925,"Running"],[26.209,128.685,119.129,-38.653,-2.765,5.891,0.157,14.876,0.368,0.93,"Running"],[26.25,128.925,119.133,-38.031,-2.786,5.683,0.16,14.957,0.355,0.935,"Running"],[26.289,129.153,119.144,-37.405,-2.806,5.278,0.311,15.104,0.329,0.944,"Running"],[26.325,129.326,119.156,-36.9,-2.82,5.091,0.422,15.168,0.316,0.949,"Running"],[26.36,129.506,119.17,-36.328,-2.883,4.346,0.411,15.398,0.269,0.963,"Running"],[26.397,129.646,119.18,-35.744,-2.932,3.456,0.139,15.622,0.215,0.977,"Running"],[26.43,129.75,119.182,-35.221,-2.974,2.901,0.042,15.735,0.181,0.984,"Running"],[26.467,129.845,119.183,-34.629,-3.002,2.45,0.01,15.811,0.153,0.988,"Running"],[26.506,129.926,119.183,-34.034,-3.023,2.021,0.002,15.872,0.125,0.992,"Running"],[26.539,129.989,119.184,-33.505,-3.023,1.895,0.001,15.887,0.118,0.993,"Running"],[26.575,130.068,119.184,-32.843,-3.023,1.894,0.001,15.887,0.118,0.993,"Running"],[26.61,130.131,119.184,-32.313,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.645,130.195,119.184,-31.784,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.68,130.258,119.184,-31.254,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.714,130.321,119.184,-30.725,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.748,130.384,119.184,-30.195,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.783,130.463,119.184,-29.533,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.819,130.526,119.184,-29.003,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.854,130.589,119.184,-28.474,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.889,130.653,119.184,-27.944,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.931,130.732,119.184,-27.282,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[26.965,130.795,119.184,-26.753,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[27.005,130.874,119.184,-26.091,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[27.039,130.937,119.184,-25.561,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[27.074,131.016,119.184,-24.899,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[27.111,131.079,119.184,-24.37,-3.023,1.894,0,15.887,0.118,0.993,"Running"],[27.147,131.142,119.197,-23.84,-3.023,1.894,0.874,15.887,0.118,0.993,"Running"],[27.181,131.205,119.236,-23.31,-3.023,1.894,1.112,15.887,0.118,0.993,"Running"],[27.214,131.268,119.29,-22.781,-3.023,1.894,1.958,15.887,0.118,0.993,"Running"],[27.248,131.332,119.36,-22.251,-3.023,1.894,2.256,15.887,0.118,0.993,"Running"],[27.284,131.395,119.416,-21.722,-3.023,1.894,1.39,15.887,0.118,0.993,"Running"],[27.318,131.474,119.458,-21.06,-3.023,1.894,0.899,15.887,0.118,0.993,"Running"],[27.359,131.537,119.476,-20.53,-3.023,1.894,0.334,15.887,0.118,0.993,"Running"],[27.394,131.583,119.482,-20.142,-3.023,0.07,0.071,0.59,0,0,"Running"],[27.428,131.583,119.483,-20.141,-3.023,0,0.02,0,0,0,"Running"],[27.465,131.583,119.483,-20.141,-3.023,0,0.006,0,0,0,"Running"],[27.5,131.583,119.483,-20.141,-3.023,0,0.002,0,0,0,"Running"],[27.535,131.583,119.484,-20.141,-3.023,0,0,0,0,0,"Running"]]]==] },
		{ name = "Lava Dash", frames = [==[[[0,169.481,27.084,10.568,1.061,0,0,0,0,0,"Running"],[0.035,169.481,27.084,10.568,1.061,0,0,0,0,0,"Running"],[0.072,169.481,27.084,10.568,1.061,0,0,0,-0.599,-0.801,"Running"],[0.106,169.173,27.084,10.157,0.942,-9.542,0,-12.832,-0.599,-0.801,"Running"],[0.14,168.933,27.084,9.837,0.885,-9.56,0,-12.843,-0.599,-0.801,"Running"],[0.173,168.534,27.084,9.303,0.814,-9.566,0,-12.832,-0.599,-0.801,"Running"],[0.209,168.215,27.084,8.876,0.772,-9.57,0,-12.826,-0.599,-0.801,"Running"],[0.243,167.895,27.084,8.449,0.74,-9.573,0,-12.822,-0.599,-0.801,"Running"],[0.277,167.536,27.084,7.968,0.642,-9.583,0,-12.813,-0.599,-0.801,"Running"],[0.312,167.216,27.084,7.541,0.642,-9.585,0,-12.811,-0.599,-0.801,"Running"],[0.347,166.857,27.084,7.061,0.642,-9.585,0,-12.811,-0.599,-0.801,"Running"],[0.381,166.538,27.084,6.634,0.642,-9.585,0,-12.811,-0.599,-0.801,"Running"],[0.416,166.218,27.084,6.207,0.642,-9.585,0,-12.811,-0.599,-0.801,"Running"],[0.452,165.896,27.084,5.782,0.663,-9.785,0,-12.659,-0.616,-0.788,"Running"],[0.487,165.522,27.084,5.312,0.691,-10.1,0,-12.409,-0.632,-0.775,"Running"],[0.523,165.181,27.084,4.903,0.698,-10.285,0,-12.256,-0.643,-0.766,"Running"],[0.558,164.793,27.084,4.445,0.712,-10.45,0,-12.116,-0.653,-0.757,"Running"],[0.592,164.442,28.78,4.043,0.726,-10.611,48.095,-11.975,-0.664,-0.748,"Freefall"],[0.626,164.088,30.26,3.645,0.726,-10.623,41.555,-11.964,-0.664,-0.748,"Freefall"],[0.661,163.734,31.523,3.246,0.726,-10.623,35.015,-11.964,-0.664,-0.748,"Freefall"],[0.701,163.291,32.794,2.747,0.726,-10.623,26.84,-11.964,-0.664,-0.748,"Freefall"],[0.736,162.893,33.648,2.299,0.726,-10.623,19.482,-11.964,-0.664,-0.748,"Freefall"],[0.772,162.539,34.174,1.9,0.726,-10.623,12.942,-11.964,-0.664,-0.748,"Freefall"],[0.807,162.14,34.506,1.451,0.726,-10.623,5.585,-11.964,-0.664,-0.748,"Freefall"],[0.842,161.786,34.57,1.052,0.726,-10.623,-0.955,-11.964,-0.664,-0.748,"Freefall"],[0.876,161.432,34.415,0.653,0.726,-10.623,-7.495,-11.964,-0.664,-0.748,"Freefall"],[0.913,161.032,33.981,0.206,0.74,-10.705,-14.853,-11.891,-0.669,-0.743,"Freefall"],[0.947,160.672,33.363,-0.187,0.754,-10.918,-21.393,-11.696,-0.685,-0.729,"Freefall"],[0.985,160.212,32.285,-0.67,0.782,-11.182,-29.568,-11.444,-0.7,-0.714,"Freefall"],[1.021,159.831,31.176,-1.043,0.823,-11.638,-36.108,-10.98,-0.729,-0.685,"Freefall"],[1.056,159.433,29.85,-1.398,0.886,-12.219,-42.648,-10.329,-0.766,-0.643,"Freefall"],[1.092,158.962,28.098,-1.769,0.949,-12.852,-50.005,-9.53,-0.805,-0.593,"Freefall"],[1.127,158.467,26.069,-2.108,1.018,-13.429,-57.363,-8.697,-0.841,-0.542,"Freefall"],[1.161,158.009,24.035,-2.381,1.068,-13.952,-63.903,-7.831,-0.873,-0.488,"Freefall"],[1.197,157.538,21.782,-2.631,1.11,-14.259,-70.443,-7.258,-0.893,-0.451,"Freefall"],[1.231,157.058,19.736,-2.864,1.145,-14.486,-14.268,-6.792,-0.908,-0.419,"Landed"],[1.266,156.51,20.041,-3.107,1.166,-14.705,7.905,-6.306,-0.919,-0.394,"Running"],[1.3,156.017,20.191,-3.312,1.187,-14.829,2.55,-6.008,-0.927,-0.375,"Running"],[1.336,155.523,20.237,-3.511,1.194,-14.861,0.761,-5.928,-0.93,-0.368,"Running"],[1.37,155.026,20.25,-3.705,1.201,-14.917,0.226,-5.786,-0.932,-0.362,"Running"],[1.403,154.494,20.254,-3.906,1.204,-11.901,0.058,-4.136,-0.937,-0.349,"Running"],[1.439,154.404,20.905,-3.8,1.2,-7.615,53.031,1.112,-0.947,-0.322,"Jumping"],[1.473,154.377,22.666,-3.623,1.229,-6.573,51.497,1.452,-0.953,-0.302,"Freefall"],[1.508,154.247,24.394,-3.536,1.276,-6.138,41.981,0.857,-0.959,-0.282,"Freefall"],[1.542,153.961,25.671,-3.548,1.291,-10.28,35.441,-1.503,-0.961,-0.276,"Freefall"],[1.578,153.479,26.847,-3.659,1.292,-14.939,28.083,-4.158,-0.961,-0.276,"Freefall"],[1.612,152.968,27.66,-3.805,1.292,-15.38,21.543,-4.409,-0.961,-0.276,"Freefall"],[1.647,152.455,28.256,-3.952,1.292,-15.38,15.003,-4.409,-0.961,-0.276,"Freefall"],[1.681,151.878,28.665,-4.118,1.292,-15.38,7.646,-4.409,-0.961,-0.276,"Freefall"],[1.717,151.366,28.797,-4.265,1.292,-15.38,1.106,-4.409,-0.961,-0.276,"Freefall"],[1.752,150.853,28.711,-4.412,1.292,-15.38,-5.434,-4.409,-0.961,-0.276,"Freefall"],[1.786,150.276,28.354,-4.577,1.292,-15.38,-12.792,-4.409,-0.961,-0.276,"Freefall"],[1.821,149.764,27.805,-4.727,1.278,-15.329,-19.332,-4.583,-0.957,-0.289,"Freefall"],[1.857,149.192,26.927,-4.906,1.25,-15.222,-26.689,-4.928,-0.951,-0.309,"Freefall"],[1.89,148.687,25.915,-5.078,1.236,-15.112,-33.229,-5.255,-0.944,-0.329,"Landed"],[1.924,148.186,25.85,-5.261,1.194,-14.93,3.293,-5.753,-0.932,-0.362,"Running"],[1.959,147.691,26.956,-5.46,1.166,-14.719,49.73,-6.271,-0.919,-0.394,"Freefall"],[1.994,147.143,28.667,-5.705,1.145,-14.572,42.372,-6.608,-0.911,-0.413,"Freefall"],[2.029,146.658,29.957,-5.925,1.145,-14.571,35.832,-6.609,-0.911,-0.413,"Freefall"],[2.063,146.172,31.029,-6.145,1.145,-14.571,29.292,-6.609,-0.911,-0.413,"Freefall"],[2.098,145.625,31.974,-6.393,1.145,-14.571,21.935,-6.609,-0.911,-0.413,"Freefall"],[2.135,145.14,32.583,-6.613,1.145,-14.571,15.395,-6.609,-0.911,-0.413,"Freefall"],[2.169,144.593,33.007,-6.861,1.145,-14.571,8.037,-6.609,-0.911,-0.413,"Freefall"],[2.206,144.108,33.152,-7.081,1.145,-14.571,1.497,-6.609,-0.911,-0.413,"Freefall"],[2.247,143.5,33.027,-7.357,1.145,-14.571,-6.678,-6.609,-0.911,-0.413,"Freefall"],[2.286,142.954,32.623,-7.605,1.145,-14.571,-14.035,-6.609,-0.911,-0.413,"Freefall"],[2.321,142.406,31.944,-7.848,1.186,-14.689,-21.393,-6.343,-0.919,-0.394,"Freefall"],[2.355,141.9,31.108,-8.014,1.464,-15.605,-27.933,-3.461,-0.985,-0.174,"Freefall"],[2.39,141.305,31.167,-7.999,1.815,-15.717,4.652,2.959,-0.981,0.194,"Landed"],[2.424,140.793,31.887,-7.851,1.92,-15.273,51.365,4.761,-0.942,0.336,"Jumping"],[2.46,140.293,33.477,-7.665,1.948,-14.932,44.825,5.746,-0.932,0.362,"Freefall"],[2.495,139.798,34.848,-7.466,1.976,-14.755,38.285,6.188,-0.922,0.388,"Freefall"],[2.536,139.125,36.378,-7.177,1.983,-14.668,29.292,6.392,-0.916,0.4,"Freefall"],[2.57,138.642,37.232,-6.951,2.072,-14.216,22.752,7.34,-0.886,0.463,"Freefall"],[2.604,138.186,37.868,-6.675,2.184,-13.247,16.212,8.97,-0.825,0.565,"Freefall"],[2.639,137.76,38.286,-6.354,2.269,-12.416,9.672,10.09,-0.77,0.637,"Freefall"],[2.673,137.308,38.495,-5.959,2.331,-11.763,2.315,10.845,-0.734,0.679,"Freefall"],[2.708,136.929,38.503,-5.585,2.388,-11.066,-0.001,11.556,-0.69,0.724,"Landed"],[2.744,136.567,38.488,-5.192,2.423,-10.66,-3.75,11.932,-0.664,0.748,"Running"],[2.779,136.176,38.139,-4.738,2.45,-10.297,-12.604,12.246,-0.643,0.766,"Running"],[2.813,135.842,37.786,-4.322,2.499,-9.801,-0.88,12.647,-0.61,0.792,"Running"],[2.847,135.527,37.797,-3.891,2.541,-9.176,0.419,13.107,-0.571,0.821,"Running"],[2.883,135.191,37.806,-3.395,2.555,-8.867,0.122,13.318,-0.553,0.833,"Running"],[2.919,134.899,37.808,-2.949,2.583,-8.68,0.036,13.441,-0.542,0.841,"Running"],[2.954,134.587,37.809,-2.436,2.625,-8.024,0.009,13.842,-0.5,0.866,"Running"],[2.994,134.268,37.838,-1.851,2.66,-7.513,0.854,14.126,-0.469,0.883,"Running"],[3.028,134.021,37.864,-1.378,2.667,-7.318,0.128,14.228,-0.457,0.889,"Running"],[3.063,133.777,37.885,-0.903,2.667,-7.313,0.745,14.231,-0.457,0.889,"Running"],[3.098,133.503,37.903,-0.37,2.667,-7.313,0.143,14.231,-0.457,0.889,"Running"],[3.134,133.259,37.903,0.105,2.667,-7.313,0,14.231,-0.457,0.889,"Running"],[3.175,132.955,39.958,0.698,2.667,-7.313,45.642,14.231,-0.457,0.889,"Freefall"],[3.21,132.711,41.357,1.172,2.674,-7.313,39.102,14.231,-0.457,0.889,"Freefall"],[3.244,132.443,42.67,1.709,2.688,-7.028,31.745,14.374,-0.438,0.899,"Freefall"],[3.279,132.214,43.605,2.191,2.715,-6.726,25.205,14.518,-0.419,0.908,"Freefall"],[3.314,131.969,44.397,2.738,2.723,-6.507,17.847,14.617,-0.407,0.914,"Freefall"],[3.349,131.754,44.87,3.226,2.73,-6.405,11.307,14.662,-0.4,0.916,"Freefall"],[3.383,131.541,45.124,3.715,2.73,-6.405,4.767,14.662,-0.4,0.916,"Freefall"],[3.418,131.327,45.16,4.204,2.73,-6.405,-1.773,14.662,-0.4,0.916,"Freefall"],[3.452,131.087,44.941,4.754,2.73,-6.405,-9.13,14.662,-0.4,0.916,"Freefall"],[3.487,130.874,44.514,5.242,2.73,-6.405,-15.67,14.662,-0.4,0.916,"Freefall"],[3.521,130.659,43.869,5.731,2.723,-6.502,-22.21,14.619,-0.407,0.914,"Freefall"],[3.557,130.413,42.882,6.278,2.709,-6.695,-29.568,14.532,-0.419,0.908,"Freefall"],[3.591,130.185,41.774,6.76,2.695,-6.912,-36.108,14.43,-0.432,0.902,"Freefall"],[3.625,129.953,40.448,7.24,2.688,-7.011,-42.648,14.382,-0.438,0.899,"Freefall"],[3.658,129.744,40.341,7.658,2.66,-6.326,-0.017,12.343,-0.457,0.889,"Landed"],[3.695,129.499,40.205,8.117,2.639,-6.664,-8.517,12.155,-0.482,0.876,"Running"],[3.73,129.271,40.131,8.519,2.604,-6.976,3.327,11.974,-0.506,0.863,"Running"],[3.765,129.001,40.34,8.963,2.569,-7.361,6.116,11.809,-0.53,0.848,"Running"],[3.801,128.746,40.513,9.35,2.534,-7.798,6.413,11.465,-0.565,0.825,"Running"],[3.835,128.479,40.821,9.728,2.506,-8.119,8.925,11.239,-0.588,0.809,"Running"],[3.87,128.166,41.083,10.143,2.471,-8.526,7.456,10.946,-0.616,0.788,"Running"],[3.903,127.874,41.312,10.502,2.437,-8.915,8.251,10.651,-0.643,0.766,"Running"],[3.938,127.571,41.511,10.853,2.416,-9.198,3.904,10.425,-0.664,0.748,"Running"],[3.973,127.219,41.651,11.238,2.381,-9.59,6.133,10.098,-0.69,0.724,"Running"],[4.009,126.891,41.892,11.567,2.332,-10.025,6.959,9.711,-0.719,0.695,"Running"],[4.043,126.505,42.173,11.922,2.283,-10.514,9.156,9.246,-0.752,0.659,"Running"],[4.077,126.192,42.755,12.185,2.22,-10.862,53,8.892,-0.788,0.616,"Jumping"],[4.11,125.734,44.62,12.527,2.165,-13.174,46.46,9.067,-0.825,0.565,"Freefall"],[4.145,125.287,46.046,12.817,2.116,-13.604,39.92,8.421,-0.852,0.524,"Freefall"],[4.182,124.767,47.389,13.117,2.06,-14.011,32.562,7.725,-0.876,0.482,"Freefall"],[4.216,124.294,48.352,13.364,2.032,-14.271,26.022,7.234,-0.893,0.451,"Freefall"],[4.251,123.814,49.097,13.596,2.011,-14.458,19.482,6.852,-0.905,0.426,"Freefall"],[4.287,123.269,49.674,13.848,1.99,-14.57,12.125,6.613,-0.911,0.413,"Freefall"],[4.328,122.658,49.992,14.113,1.969,-14.743,3.95,6.216,-0.922,0.388,"Freefall"],[4.362,122.166,50.001,14.319,1.962,-14.79,-2.59,6.103,-0.925,0.381,"Freefall"],[4.396,121.673,49.792,14.522,1.962,-14.792,-9.13,6.098,-0.925,0.381,"Freefall"],[4.431,121.179,49.365,14.725,1.962,-14.792,-15.67,6.098,-0.925,0.381,"Freefall"],[4.466,120.624,48.624,14.951,1.941,-14.87,-23.028,5.906,-0.93,0.368,"Freefall"],[4.5,120.125,47.734,15.141,1.913,-15.027,-29.568,5.494,-0.94,0.342,"Freefall"],[4.535,119.62,46.626,15.312,1.864,-15.267,-36.108,4.786,-0.955,0.296,"Freefall"],[4.569,119.043,45.119,15.477,1.823,-15.463,-43.465,4.108,-0.967,0.255,"Freefall"],[4.605,118.525,43.547,15.602,1.774,-15.622,-50.005,3.452,-0.978,0.208,"Freefall"],[4.64,117.935,41.519,15.711,1.705,-15.805,-57.363,2.487,-0.988,0.153,"Freefall"],[4.675,117.445,41.131,15.764,1.627,-14.683,-0.061,1.083,-0.998,0.07,"Landed"],[4.711,116.877,41.03,15.777,1.529,-15.439,-7.699,-0.27,-1,-0.021,"Running"],[4.745,116.355,41.984,15.742,1.425,-15.836,49.73,-1.816,-0.992,-0.125,"Freefall"],[4.786,115.767,43.695,15.627,1.292,-15.497,42.372,-3.974,-0.967,-0.255,"Freefall"],[4.819,115.195,45.131,15.448,1.209,-15.088,35.015,-5.323,-0.942,-0.335,"Freefall"],[4.854,114.701,46.176,15.247,1.139,-14.639,28.475,-6.456,-0.914,-0.407,"Freefall"],[4.892,114.164,47.09,14.979,1.048,-14.04,21.117,-7.671,-0.876,-0.482,"Freefall"],[4.925,113.709,47.671,14.701,0.978,-13.413,14.577,-8.722,-0.837,-0.548,"Freefall"],[4.961,113.217,48.065,14.357,0.916,-12.839,7.22,-9.547,-0.801,-0.599,"Freefall"],[4.994,112.804,48.183,14.021,0.846,-12.199,0.68,-10.353,-0.762,-0.648,"Freefall"],[5.028,112.41,48.438,13.661,0.81,-11.667,7.991,-10.949,-0.729,-0.685,"Landed"],[5.063,112.026,48.592,13.291,0.796,-11.443,2.652,-11.183,-0.715,-0.7,"Running"],[5.098,111.602,48.642,12.867,0.775,-11.207,0.682,-11.42,-0.7,-0.714,"Running"],[5.132,111.232,49.094,12.482,0.754,-11.046,53,-11.575,-0.69,-0.724,"Jumping"],[5.168,110.869,50.738,12.092,0.726,-10.743,46.46,-11.857,-0.669,-0.743,"Freefall"],[5.204,110.473,52.327,11.641,0.699,-10.388,39.102,-12.169,-0.648,-0.762,"Freefall"],[5.238,110.133,53.508,11.23,0.677,-10.06,32.562,-12.442,-0.627,-0.779,"Freefall"],[5.272,109.803,54.471,10.811,0.649,-9.798,26.022,-12.649,-0.61,-0.792,"Freefall"],[5.306,109.482,55.216,10.385,0.629,-9.473,19.482,-12.894,-0.588,-0.809,"Freefall"],[5.341,109.131,55.793,9.898,0.621,-9.315,12.125,-13.009,-0.582,-0.813,"Freefall"],[5.377,108.788,56.094,9.406,0.594,-9.042,4.767,-13.2,-0.565,-0.825,"Freefall"],[5.411,108.49,56.131,8.964,0.587,-8.868,-1.773,-13.318,-0.553,-0.833,"Freefall"],[5.447,108.199,55.949,8.517,0.566,-8.669,-8.313,-13.448,-0.542,-0.841,"Freefall"],[5.48,107.915,55.549,8.065,0.552,-8.391,-14.853,-13.623,-0.524,-0.852,"Freefall"],[5.515,107.639,54.931,7.609,0.531,-8.139,-21.393,-13.775,-0.506,-0.862,"Freefall"],[5.555,107.308,53.853,7.03,0.503,-7.728,-29.568,-14.01,-0.482,-0.876,"Freefall"],[5.592,107.025,52.591,6.502,0.475,-7.42,-36.925,-14.176,-0.463,-0.886,"Freefall"],[5.633,106.727,50.865,5.905,0.447,-7.017,-45.1,-14.379,-0.438,-0.899,"Freefall"],[5.668,106.5,49.239,5.423,0.426,-6.718,-51.64,-14.521,-0.419,-0.908,"Landed"],[5.702,106.283,48.41,4.935,0.405,-6.348,4.097,-14.687,-0.394,-0.919,"Landed"],[5.736,106.052,48.582,4.382,0.377,-6.001,2.946,-14.832,-0.375,-0.927,"Running"],[5.77,105.856,48.636,3.886,0.37,-5.792,0.908,-14.915,-0.362,-0.932,"Running"],[5.807,105.645,48.654,3.324,0.342,-5.4,0.232,-15.061,-0.336,-0.942,"Running"],[5.843,105.47,48.658,2.82,0.328,-5.163,0.069,-15.144,-0.322,-0.947,"Running"],[5.877,105.276,48.659,2.252,0.328,-5.157,0.018,-15.146,-0.322,-0.947,"Running"],[5.911,105.104,48.659,1.747,0.328,-5.157,0.005,-15.146,-0.322,-0.947,"Running"],[5.946,104.933,49.312,1.243,0.321,-5.157,51.365,-15.146,-0.316,-0.949,"Jumping"],[5.981,104.764,50.901,0.737,0.314,-5.051,44.825,-15.182,-0.316,-0.949,"Freefall"],[6.016,104.582,52.429,0.165,0.287,-4.643,37.467,-15.311,-0.289,-0.957,"Freefall"],[6.051,104.435,53.555,-0.348,0.259,-4.344,30.927,-15.399,-0.269,-0.963,"Freefall"],[6.09,104.266,54.656,-0.993,0.238,-3.98,22.752,-15.497,-0.249,-0.969,"Freefall"],[6.124,104.146,55.292,-1.512,0.203,-3.354,16.212,-15.644,-0.208,-0.978,"Freefall"],[6.161,104.046,55.71,-2.036,0.161,-2.754,9.672,-15.761,-0.167,-0.986,"Freefall"],[6.196,103.956,55.919,-2.629,0.133,-2.139,2.315,-15.856,-0.132,-0.991,"Freefall"],[6.231,103.881,55.853,-3.225,0.112,-1.898,-5.043,-15.887,-0.118,-0.993,"Freefall"],[6.267,103.831,55.562,-3.756,0.064,-1.251,-11.583,-15.951,-0.077,-0.997,"Freefall"],[6.306,103.807,54.975,-4.355,0,-0.277,-18.94,-15.997,-0.014,-1,"Freefall"],[6.34,103.806,54.221,-4.888,0,-0.001,-25.48,-16,0,-1,"Freefall"],[6.375,103.806,53.112,-5.488,0,-0.001,-32.837,-16,0,-1,"Freefall"],[6.411,103.806,51.895,-6.022,0,-0.001,-39.378,-16,0,-1,"Freefall"],[6.445,103.806,50.265,-6.622,0,-0.001,-46.735,-16,0,-1,"Freefall"],[6.482,103.806,48.865,-7.155,0,-0.001,-11.68,-16,0,-1,"Landed"],[6.517,103.806,49.012,-7.755,0,-0.001,4.403,-16,0,-1,"Running"],[6.558,103.806,49.106,-8.422,0.007,-0.001,1.065,-16,0,-1,"Running"],[6.592,103.801,49.091,-8.955,0.014,-0.223,-0.924,-15.998,-0.014,-1,"Running"],[6.626,103.793,48.995,-9.488,0.021,-0.224,-4.025,-15.998,-0.014,-1,"Running"],[6.66,103.781,48.856,-10.088,0.021,-0.336,-5.657,-15.996,-0.021,-1,"Running"],[6.695,103.77,50.323,-10.621,0.021,-0.336,48.912,-15.996,-0.021,-1,"Freefall"],[6.729,103.759,51.831,-11.155,0.021,-0.336,42.372,-15.996,-0.021,-1,"Freefall"],[6.764,103.748,53.121,-11.688,0.021,-0.336,35.832,-15.996,-0.021,-1,"Freefall"],[6.8,103.735,54.311,-12.288,0.021,-0.336,28.475,-15.996,-0.021,-1,"Freefall"],[6.835,103.724,55.138,-12.821,0.021,-0.336,21.935,-15.996,-0.021,-1,"Freefall"],[6.87,103.711,55.807,-13.421,0.021,-0.336,14.577,-15.996,-0.021,-1,"Freefall"],[6.904,103.7,56.171,-13.954,0.021,-0.336,8.037,-15.996,-0.021,-1,"Freefall"],[6.937,103.689,56.316,-14.487,0.021,-0.336,1.497,-15.996,-0.021,-1,"Freefall"],[6.973,103.678,56.243,-15.02,0.021,-0.336,-5.043,-15.996,-0.021,-1,"Freefall"],[7.007,103.665,55.901,-15.62,0.021,-0.336,-12.4,-15.996,-0.021,-1,"Freefall"],[7.042,103.654,55.365,-16.153,0.021,-0.336,-18.94,-15.996,-0.021,-1,"Freefall"],[7.077,103.641,54.501,-16.753,0.021,-0.336,-26.298,-15.996,-0.021,-1,"Freefall"],[7.112,103.63,53.502,-17.287,0.021,-0.336,-32.838,-15.996,-0.021,-1,"Freefall"],[7.146,103.619,52.285,-17.82,0.021,-0.336,-39.378,-15.996,-0.021,-1,"Freefall"],[7.181,103.608,50.85,-18.353,0.021,-0.336,-45.918,-15.996,-0.021,-1,"Freefall"],[7.215,103.595,48.974,-18.953,0.021,-0.336,-53.275,-15.996,-0.021,-1,"Freefall"],[7.25,103.617,47.076,-19.473,-0.027,2.44,-59.815,-14.918,0.692,-0.722,"Freefall"],[7.286,103.821,44.96,-19.922,0.016,10.719,-66.355,-11.708,0.692,-0.722,"Landed"],[7.321,104.235,44.591,-20.355,0.021,11.074,7.698,-11.549,0.692,-0.722,"Landed"],[7.362,104.694,46.486,-20.836,-0.03,11.074,46.46,-11.549,0.692,-0.722,"Freefall"],[7.396,105.06,47.912,-21.221,-0.031,11.074,39.92,-11.549,0.692,-0.722,"Freefall"],[7.432,105.471,49.256,-21.654,-0.031,11.074,32.562,-11.55,0.692,-0.722,"Freefall"],[7.473,105.882,50.324,-22.088,-0.005,11.074,25.205,-11.551,0.692,-0.722,"Freefall"],[7.514,106.339,51.186,-22.569,-0.005,11.074,17.03,-11.551,0.692,-0.722,"Freefall"],[7.549,106.75,51.672,-23.002,-0.031,11.074,9.672,-11.55,0.692,-0.722,"Freefall"],[7.584,107.161,51.881,-23.435,-0.031,11.074,2.315,-11.55,0.692,-0.722,"Freefall"],[7.62,107.526,51.836,-23.82,-0.031,11.074,-4.225,-11.55,0.692,-0.722,"Freefall"],[7.656,107.938,51.524,-24.253,-0.031,11.074,-11.583,-11.55,0.692,-0.722,"Freefall"],[7.689,108.257,51.091,-24.59,-0.005,11.074,-17.305,-11.551,0.692,-0.722,"Freefall"],[7.724,108.668,50.289,-25.023,-0.031,11.074,-24.663,-11.55,0.692,-0.722,"Freefall"],[7.765,109.081,49.211,-25.457,0.025,11.029,-32.02,-11.623,0.687,-0.727,"Landed"],[7.799,109.492,48.688,-25.895,0.035,10.912,2.9,-11.702,0.682,-0.731,"Running"],[7.834,109.856,48.773,-26.285,0.035,10.911,1.703,-11.702,0.682,-0.731,"Running"],[7.869,110.262,50.638,-26.724,-0.016,10.911,46.46,-11.703,0.682,-0.731,"Freefall"],[7.903,110.622,52.064,-27.114,-0.017,10.911,39.92,-11.703,0.682,-0.731,"Freefall"],[7.937,110.982,53.272,-27.504,-0.01,10.841,33.38,-11.768,0.677,-0.736,"Freefall"],[7.972,111.339,54.262,-27.897,0.016,10.829,26.84,-11.781,0.677,-0.736,"Freefall"],[8.006,111.739,55.115,-28.34,-0.003,10.747,19.482,-11.854,0.672,-0.741,"Freefall"],[8.043,112.056,55.644,-28.696,0.058,8.5,17.141,-9.472,0.666,-0.746,"Running"],[8.077,112.448,56.176,-29.14,0.063,10.581,7.402,-12.002,0.661,-0.75,"Running"],[8.113,112.801,56.35,-29.54,0.063,10.58,3.218,-12.002,0.661,-0.75,"Running"],[8.148,113.197,56.431,-29.99,0.063,10.58,2.632,-12.002,0.661,-0.75,"Running"],[8.187,113.594,56.535,-30.44,0.063,10.58,1.219,-12.002,0.661,-0.75,"Running"],[8.221,113.947,56.548,-30.84,0.063,10.58,0.017,-12.002,0.661,-0.75,"Running"],[8.256,114.343,56.548,-31.29,0.063,10.58,0,-12.002,0.661,-0.75,"Running"],[8.293,114.696,56.548,-31.69,0.063,10.58,0,-12.002,0.661,-0.75,"Running"],[8.334,115.137,56.548,-32.19,0.063,10.58,0,-12.002,0.661,-0.75,"Running"],[8.369,115.534,56.548,-32.64,0.063,10.58,0,-12.002,0.661,-0.75,"Running"],[8.404,115.886,56.52,-33.041,0.063,10.58,-3.072,-12.002,0.661,-0.75,"Running"],[8.439,116.239,56.447,-33.441,0.063,10.58,-0.041,-12.002,0.661,-0.75,"Running"],[8.474,116.636,56.885,-33.891,0.063,10.58,52.182,-12.002,0.661,-0.75,"Jumping"],[8.514,117.073,58.872,-34.391,0.011,10.58,44.007,-12.003,0.661,-0.75,"Freefall"],[8.548,117.378,60.06,-34.74,0.03,10.632,38.285,-11.958,0.666,-0.746,"Freefall"],[8.583,117.779,61.343,-35.183,-0.038,11.046,30.927,-11.576,0.692,-0.722,"Freefall"],[8.62,118.203,62.349,-35.604,-0.094,11.685,23.57,-10.93,0.731,-0.682,"Freefall"],[8.654,118.596,63.012,-35.96,-0.129,12.06,17.03,-10.515,0.755,-0.656,"Freefall"],[8.688,119.003,63.457,-36.301,-0.165,12.582,10.49,-9.885,0.79,-0.613,"Freefall"],[8.722,119.431,63.685,-36.616,-0.207,13.118,3.95,-9.163,0.823,-0.568,"Freefall"],[8.757,119.869,63.694,-36.915,-0.249,13.386,-2.59,-8.766,0.839,-0.545,"Freefall"],[8.793,120.376,63.443,-37.231,-0.284,13.747,-9.948,-8.189,0.861,-0.509,"Freefall"],[8.828,120.895,62.917,-37.526,-0.345,14.046,-17.305,-7.663,0.878,-0.479,"Freefall"],[8.863,121.362,62.217,-37.779,-0.359,14.15,-23.845,-7.469,0.885,-0.466,"Freefall"],[8.896,121.834,61.3,-38.022,-0.38,14.346,-30.385,-7.085,0.897,-0.442,"Freefall"],[8.93,122.374,60.957,-38.283,-0.351,14.459,-0.033,-6.864,0.903,-0.429,"Landed"],[8.965,122.859,60.888,-38.504,-0.363,14.593,-6.882,-6.56,0.912,-0.41,"Running"],[9.001,123.347,60.536,-38.72,-0.384,14.681,-13.422,-6.361,0.918,-0.397,"Running"],[9.041,123.962,59.923,-38.977,-0.405,14.808,-2.807,-6.061,0.926,-0.378,"Running"],[9.079,124.519,59.927,-39.198,-0.419,14.896,0.353,-5.839,0.931,-0.365,"Running"],[9.113,125.018,59.934,-39.388,-0.426,14.976,0.122,-5.631,0.936,-0.352,"Running"],[9.149,125.581,59.936,-39.594,-0.454,15.085,0.032,-5.332,0.943,-0.332,"Running"],[9.183,126.023,59.937,-39.745,-0.468,15.163,0.012,-5.106,0.948,-0.319,"Running"],[9.216,126.593,59.937,-39.931,-0.475,15.233,0.004,-4.894,0.952,-0.306,"Running"],[9.251,127.102,59.937,-40.091,-0.489,15.288,0.002,-4.719,0.956,-0.292,"Running"],[9.285,127.677,59.937,-40.264,-0.496,15.333,0.001,-4.572,0.958,-0.286,"Running"],[9.321,128.188,59.937,-40.416,-0.496,15.333,0.001,-4.572,0.958,-0.286,"Running"],[9.354,128.699,59.937,-40.569,-0.496,15.333,0.001,-4.572,0.958,-0.286,"Running"],[9.391,129.274,59.937,-40.74,-0.496,15.333,0.001,-4.572,0.958,-0.286,"Running"],[9.432,129.849,59.937,-40.911,-0.503,15.363,0.001,-4.47,0.96,-0.279,"Running"],[9.467,130.425,59.937,-41.078,-0.503,15.364,0.001,-4.465,0.96,-0.279,"Running"],[9.501,130.938,59.937,-41.227,-0.503,15.364,0.001,-4.465,0.96,-0.279,"Running"],[9.535,131.45,60.8,-41.376,-0.514,15.364,50.547,-4.465,0.96,-0.279,"Freefall"],[9.57,132.023,62.542,-41.545,-0.555,15.365,43.19,-4.465,0.96,-0.279,"Freefall"],[9.605,132.532,63.859,-41.696,-0.555,15.365,36.65,-4.465,0.96,-0.279,"Freefall"],[9.639,133.041,64.958,-41.847,-0.529,15.366,30.11,-4.467,0.96,-0.279,"Freefall"],[9.674,133.613,65.934,-42.016,-0.555,15.365,22.752,-4.465,0.96,-0.279,"Freefall"],[9.71,134.122,66.57,-42.167,-0.529,15.366,16.212,-4.467,0.96,-0.279,"Freefall"],[9.744,134.695,67.025,-42.337,-0.555,15.365,8.855,-4.465,0.96,-0.279,"Freefall"],[9.778,135.204,67.197,-42.487,-0.562,15.391,2.315,-4.373,0.962,-0.272,"Freefall"],[9.814,135.714,67.152,-42.634,-0.543,15.415,-4.225,-4.292,0.964,-0.266,"Freefall"],[9.851,136.291,66.84,-42.789,-0.571,15.51,-11.583,-3.934,0.969,-0.245,"Freefall"],[9.89,136.87,66.252,-42.934,-0.578,15.564,-18.94,-3.717,0.973,-0.232,"Freefall"],[9.924,137.451,65.389,-43.073,-0.618,15.59,-26.298,-3.601,0.974,-0.225,"Freefall"],[9.958,137.969,64.39,-43.191,-0.618,15.615,-32.838,-3.492,0.976,-0.218,"Freefall"],[9.994,138.486,63.173,-43.31,-0.592,15.616,-39.378,-3.493,0.976,-0.218,"Freefall"],[10.028,139.068,61.543,-43.443,-0.618,15.615,-46.735,-3.492,0.976,-0.218,"Freefall"],[10.063,139.585,60.192,-43.561,-0.59,15.569,-7.262,-3.433,0.976,-0.218,"Landed"],[10.098,140.097,60.174,-43.675,-0.573,15.28,-0.003,-3.345,0.977,-0.211,"Landed"],[10.133,140.682,61.204,-43.798,-0.621,15.675,49.73,-3.18,0.98,-0.198,"Freefall"],[10.167,141.204,62.739,-43.896,-0.673,15.766,43.19,-2.731,0.985,-0.17,"Freefall"],[10.203,141.793,64.205,-43.994,-0.687,15.818,35.832,-2.41,0.989,-0.15,"Freefall"],[10.238,142.318,65.277,-44.074,-0.715,15.85,29.292,-2.189,0.991,-0.136,"Freefall"],[10.274,142.845,66.131,-44.135,-0.738,15.935,22.752,-1.449,0.996,-0.087,"Freefall"],[10.313,143.507,66.892,-44.175,-0.787,15.992,14.577,-0.554,1,-0.031,"Freefall"],[10.347,144.038,67.255,-44.185,-0.836,16,8.037,0.144,1,0.017,"Freefall"],[10.382,144.634,67.403,-44.156,-0.945,15.934,0.68,1.444,0.996,0.094,"Freefall"],[10.416,145.162,67.303,-44.096,-0.98,15.842,-5.86,2.242,0.99,0.143,"Freefall"],[10.451,145.687,66.985,-44.02,-0.968,15.822,-12.4,2.39,0.989,0.149,"Freefall"],[10.487,146.277,66.367,-43.929,-1.002,15.788,-19.758,2.596,0.987,0.163,"Freefall"],[10.523,146.801,65.586,-43.839,-1.003,15.73,-26.298,2.934,0.983,0.184,"Freefall"],[10.557,147.387,64.446,-43.727,-1.037,15.686,-33.655,3.159,0.98,0.198,"Freefall"],[10.597,148.038,62.857,-43.598,-1.057,15.663,-41.83,3.269,0.979,0.204,"Freefall"],[10.632,148.556,61.34,-43.479,-1.054,15.543,-48.37,3.937,0.969,0.245,"Landed"],[10.666,149.071,60.812,-43.338,-1.082,15.344,1.097,4.534,0.958,0.286,"Landed"],[10.703,149.578,60.853,-43.175,-1.138,15.11,0.892,5.258,0.943,0.332,"Running"],[10.736,150.138,60.874,-42.959,-1.187,14.818,0.436,6.025,0.926,0.378,"Running"],[10.772,150.627,60.888,-42.746,-1.222,14.562,0.408,6.612,0.909,0.416,"Running"],[10.807,151.165,60.905,-42.483,-1.285,14.172,0.486,7.399,0.885,0.466,"Running"],[10.841,151.623,60.924,-42.21,-1.382,13.374,0.642,8.737,0.835,0.55,"Running"],[10.875,152.056,60.908,-41.9,-1.438,12.789,-2.701,9.605,0.799,0.602,"Running"],[10.91,152.477,62.149,-41.574,-1.494,12.473,48.912,10.021,0.777,0.629,"Freefall"],[10.946,152.937,63.83,-41.193,-1.553,12.16,41.555,10.399,0.759,0.651,"Freefall"],[10.979,153.337,65.092,-40.843,-1.574,11.865,35.015,10.734,0.741,0.672,"Freefall"],[11.014,153.732,66.137,-40.489,-1.562,11.809,28.475,10.798,0.736,0.677,"Freefall"],[11.048,154.171,67.051,-40.084,-1.595,11.703,21.117,10.911,0.731,0.682,"Freefall"],[11.084,154.557,67.633,-39.72,-1.609,11.55,14.577,11.073,0.722,0.692,"Freefall"],[11.119,154.94,67.996,-39.352,-1.59,11.473,8.037,11.154,0.717,0.697,"Freefall"],[11.153,155.366,68.144,-38.934,-1.623,11.316,0.68,11.313,0.707,0.707,"Freefall"],[11.188,155.743,68.044,-38.56,-1.597,11.317,-5.86,11.313,0.707,0.707,"Freefall"],[11.223,156.121,67.726,-38.187,-1.597,11.317,-12.4,11.313,0.707,0.707,"Freefall"],[11.258,156.544,67.108,-37.765,-1.637,11.236,-19.758,11.391,0.702,0.712,"Freefall"],[11.292,156.915,66.327,-37.386,-1.644,11.087,-26.298,11.537,0.692,0.722,"Freefall"],[11.327,157.283,65.656,-37.002,-1.604,10.994,-1.602,11.673,0.687,0.727,"Landed"],[11.361,157.695,65.652,-36.566,-1.599,10.994,0,11.625,0.687,0.727,"Landed"],[11.396,158.062,65.389,-36.178,-1.599,10.994,-10.969,11.625,0.687,0.727,"Running"],[11.433,158.474,64.824,-35.742,-1.599,10.994,-18.327,11.625,0.687,0.727,"Running"],[11.467,158.84,64.715,-35.355,-1.599,10.994,1.236,11.625,0.687,0.727,"Running"],[11.5,159.207,64.745,-34.967,-1.599,10.994,0.55,11.625,0.687,0.727,"Running"],[11.534,159.573,64.754,-34.58,-1.599,10.994,0.073,11.625,0.687,0.727,"Running"],[11.569,159.988,64.755,-34.146,-1.592,11.075,0,11.548,0.692,0.722,"Running"],[11.603,160.358,64.728,-33.762,-1.585,11.155,-1.877,11.471,0.697,0.717,"Running"],[11.638,160.73,66.399,-33.381,-1.608,11.157,47.277,11.47,0.697,0.717,"Freefall"],[11.675,161.149,68.018,-32.955,-1.637,11.156,39.92,11.47,0.697,0.717,"Freefall"],[11.711,161.521,69.226,-32.577,-1.611,11.158,33.38,11.47,0.697,0.717,"Freefall"],[11.744,161.939,70.325,-32.151,-1.637,11.156,26.022,11.47,0.697,0.717,"Freefall"],[11.785,162.358,71.148,-31.725,-1.611,11.158,18.665,11.47,0.697,0.717,"Freefall"],[11.819,162.776,71.694,-31.299,-1.637,11.156,11.307,11.47,0.697,0.717,"Freefall"],[11.855,163.148,71.948,-30.92,-1.611,11.158,4.767,11.47,0.697,0.717,"Freefall"],[11.889,163.521,71.985,-30.542,-1.611,11.158,-1.773,11.47,0.697,0.717,"Freefall"],[11.923,163.939,71.765,-30.116,-1.637,11.156,-9.13,11.47,0.697,0.717,"Freefall"],[11.958,164.313,71.338,-29.739,-1.623,11.303,-15.67,11.325,0.707,0.707,"Freefall"],[11.994,164.743,70.597,-29.325,-1.589,11.623,-23.028,10.997,0.727,0.687,"Freefall"],[12.03,165.14,69.707,-28.972,-1.513,12.092,-29.567,10.48,0.759,0.651,"Freefall"],[12.065,165.604,68.445,-28.596,-1.484,12.564,-36.925,9.908,0.786,0.618,"Freefall"],[12.105,166.089,66.907,-28.248,-1.402,13.145,-44.283,9.125,0.823,0.568,"Freefall"],[12.139,166.535,65.442,-27.96,-1.349,13.57,-18.752,8.575,0.85,0.527,"Landed"],[12.174,167.052,65.395,-27.655,-1.278,13.977,-0.003,7.789,0.875,0.485,"Landed"],[12.209,167.524,66.41,-27.407,-1.212,14.402,50.547,6.956,0.909,0.416,"Freefall"],[12.243,168.074,68.153,-27.174,-1.218,14.808,43.19,6.062,0.926,0.378,"Freefall"],[12.278,168.568,69.47,-26.981,-1.204,14.898,36.65,5.838,0.931,0.365,"Freefall"],[12.312,169.065,70.569,-26.793,-1.204,14.938,30.11,5.733,0.934,0.358,"Freefall"],[12.346,169.561,71.45,-26.606,-1.204,14.938,23.57,5.733,0.934,0.358,"Freefall"],[12.384,170.12,72.18,-26.395,-1.204,14.938,16.212,5.733,0.934,0.358,"Freefall"],[12.418,170.616,72.598,-26.207,-1.178,14.94,9.672,5.732,0.934,0.358,"Freefall"],[12.453,171.175,72.807,-25.996,-1.211,14.938,2.315,5.733,0.934,0.358,"Freefall"],[12.487,171.669,72.762,-25.802,-1.232,14.821,-4.225,6.029,0.926,0.378,"Freefall"],[12.521,172.159,72.499,-25.597,-1.26,14.648,-10.765,6.439,0.915,0.403,"Freefall"],[12.556,172.641,72.017,-25.375,-1.276,14.38,-17.305,7.018,0.897,0.441,"Freefall"],[12.59,173.171,71.215,-25.1,-1.371,13.912,-24.663,7.902,0.868,0.497,"Freefall"],[12.625,173.619,70.27,-24.816,-1.482,13.025,-31.203,9.289,0.811,0.585,"Freefall"],[12.662,174.079,68.947,-24.433,-1.607,11.526,-38.56,11.125,0.717,0.697,"Landed"],[12.696,174.425,68.343,-24.028,-1.808,9.384,4.268,12.954,0.579,0.815,"Landed"],[12.731,174.699,69.642,-23.609,-2.061,7.038,48.912,13.701,0.345,0.938,"Freefall"],[12.765,174.876,71.323,-23.047,-2.249,3.046,41.555,15.703,0.184,0.983,"Freefall"],[12.805,174.941,72.867,-22.387,-2.417,0.359,33.38,15.995,0.018,1,"Freefall"],[12.839,174.915,73.746,-21.924,-2.539,-1.894,27.657,15.886,-0.129,0.992,"Freefall"],[12.877,174.816,74.63,-21.335,-2.567,-2.939,20.3,15.73,-0.184,0.983,"Freefall"],[12.918,174.697,75.288,-20.682,-2.567,-2.941,12.125,15.729,-0.184,0.983,"Freefall"],[12.952,174.602,75.57,-20.16,-2.567,-2.941,5.585,15.729,-0.184,0.983,"Freefall"],[12.986,174.495,75.626,-19.572,-2.593,-2.942,-1.773,15.728,-0.184,0.983,"Freefall"],[13.021,174.392,75.567,-19.05,-2.604,-3.493,4.753,15.648,-0.218,0.976,"Landed"],[13.056,174.257,75.679,-18.534,-2.681,-4.644,2.084,15.31,-0.299,0.954,"Landed"],[13.09,174.049,77.167,-17.973,-2.825,-6.312,48.095,14.702,-0.397,0.918,"Freefall"],[13.126,173.818,78.648,-17.496,-2.893,-7.435,41.555,14.168,-0.466,0.885,"Freefall"],[13.159,173.573,79.91,-17.025,-2.874,-7.461,35.015,14.156,-0.466,0.885,"Freefall"],[13.195,173.293,81.07,-16.497,-2.901,-7.56,27.657,14.102,-0.473,0.881,"Freefall"],[13.23,173.045,81.869,-16.028,-2.901,-7.56,21.117,14.102,-0.473,0.881,"Freefall"],[13.264,172.766,82.508,-15.5,-2.901,-7.56,13.76,14.102,-0.473,0.881,"Freefall"],[13.3,172.516,82.844,-15.032,-2.914,-7.656,7.22,14.05,-0.479,0.878,"Freefall"],[13.334,172.26,82.962,-14.566,-2.895,-7.848,0.68,13.945,-0.491,0.871,"Freefall"],[13.369,171.998,83.164,-14.103,-2.879,-7.979,16.227,13.895,-0.497,0.868,"Landed"],[13.404,171.466,83.557,-13.884,-2.876,-15.436,5.857,4.201,-0.965,0.262,"Running"],[13.438,171.332,84.085,-13.848,-2.876,-0.391,52.182,0.106,0,0,"Jumping"],[13.473,171.331,85.889,-13.847,-2.876,0,44.825,0,0,0,"Freefall"],[13.508,171.329,87.26,-13.784,-2.92,-0.888,38.285,3.686,-0.497,0.868,"Freefall"],[13.543,171.253,88.414,-13.588,-2.882,-3.585,31.745,7.637,-0.485,0.875,"Freefall"],[13.577,171.092,89.349,-13.257,-2.819,-5.839,25.205,11.854,-0.435,0.9,"Freefall"],[13.611,170.857,90.141,-12.733,-2.81,-6.364,17.847,14.677,-0.397,0.918,"Freefall"],[13.646,170.661,90.613,-12.24,-2.762,-5.655,11.307,14.968,-0.352,0.936,"Freefall"],[13.681,170.491,90.868,-11.737,-2.686,-4.836,4.767,15.253,-0.299,0.954,"Freefall"],[13.716,170.327,90.893,-11.163,-2.65,-4.08,-2.59,15.471,-0.252,0.968,"Freefall"],[13.75,170.225,90.684,-10.643,-2.519,-2.354,-9.13,15.826,-0.143,0.99,"Freefall"],[13.785,170.198,90.189,-10.047,-2.365,0.207,-16.488,15.998,0.018,1,"Freefall"],[13.821,170.239,89.516,-9.518,-2.301,1.584,-23.028,15.922,0.101,0.995,"Freefall"],[13.855,170.303,88.626,-8.991,-2.242,1.978,-29.567,15.929,0.129,0.992,"Landed"],[13.89,170.372,87.59,-8.462,-2.227,2.06,-18.81,15.869,0.129,0.992,"Landed"],[13.924,170.449,87.613,-7.867,-2.227,2.062,2.797,15.867,0.129,0.992,"Running"],[13.959,170.519,87.668,-7.338,-2.213,2.166,0.965,15.853,0.136,0.991,"Running"],[13.993,170.613,87.687,-6.746,-2.164,2.813,0.249,15.751,0.177,0.984,"Running"],[14.029,170.714,87.598,-6.222,-2.101,3.054,-5.509,15.706,0.245,0.969,"Running"],[14.07,170.863,88.983,-5.574,-2.135,4.238,48.095,15.428,0.266,0.964,"Freefall"],[14.104,171.007,90.464,-5.063,-2.14,4.25,41.555,15.426,0.266,0.964,"Freefall"],[14.138,171.15,91.726,-4.552,-2.114,4.252,35.015,15.427,0.266,0.964,"Freefall"],[14.174,171.318,92.886,-3.979,-2.112,4.57,27.657,15.334,0.286,0.958,"Freefall"],[14.209,171.478,93.685,-3.473,-2.072,4.853,21.117,15.248,0.306,0.952,"Freefall"],[14.243,171.67,94.324,-2.907,-2.063,5.299,13.76,15.098,0.332,0.943,"Freefall"],[14.278,171.84,94.63,-2.475,-1.96,6.146,8.037,14.774,0.391,0.92,"Freefall"],[14.313,172.095,94.778,-1.936,-1.925,7.06,0.68,14.36,0.442,0.897,"Freefall"],[14.354,172.391,94.619,-1.342,-1.951,7.066,-7.495,14.356,0.442,0.897,"Freefall"],[14.388,172.628,94.247,-0.867,-1.925,7.067,-14.035,14.357,0.442,0.897,"Freefall"],[14.423,172.865,93.656,-0.392,-1.925,7.067,-20.575,14.357,0.442,0.897,"Freefall"],[14.458,173.127,92.731,0.145,-1.999,6.609,-27.933,14.571,0.41,0.912,"Freefall"],[14.494,173.326,91.678,0.637,-2.057,5.41,-34.472,15.058,0.332,0.943,"Freefall"],[14.53,173.504,90.232,1.207,-2.162,4.068,-41.83,15.474,0.245,0.969,"Freefall"],[14.571,173.609,88.751,1.864,-2.312,1.16,-3.434,15.958,0.066,0.998,"Landed"],[14.612,173.611,88.906,2.53,-2.388,-0.384,2.898,15.995,-0.024,1,"Running"],[14.646,173.591,88.96,3.063,-2.422,-0.858,0.906,15.977,-0.059,0.998,"Running"],[14.687,173.524,88.978,3.726,-2.513,-2.243,0.199,15.842,-0.143,0.99,"Running"],[14.721,173.435,88.981,4.252,-2.534,-2.816,0.059,15.75,-0.177,0.984,"Running"],[14.756,173.341,88.982,4.777,-2.534,-2.833,0.017,15.747,-0.177,0.984,"Running"],[14.79,173.235,88.983,5.368,-2.541,-2.833,0.004,15.747,-0.177,0.984,"Running"],[14.826,173.133,88.983,5.891,-2.562,-3.156,0.008,15.686,-0.198,0.98,"Running"],[14.86,173.005,88.983,6.477,-2.597,-3.674,0.009,15.572,-0.232,0.973,"Running"],[14.896,172.874,88.983,6.994,-2.625,-4.119,0.003,15.461,-0.259,0.966,"Running"],[14.931,172.732,88.983,7.509,-2.625,-4.248,0.001,15.426,-0.266,0.964,"Running"],[14.966,172.573,88.983,8.087,-2.625,-4.248,0.001,15.426,-0.266,0.964,"Running"],[15.007,172.396,89.026,8.73,-2.625,-4.248,2.221,15.426,-0.266,0.964,"Running"],[15.042,172.238,89.12,9.308,-2.793,-4.34,2.431,15.464,-0.266,0.964,"Running"],[15.077,172.096,89.184,9.822,-2.944,-4.324,1.742,15.444,-0.266,0.964,"Running"],[15.118,171.919,89.24,10.465,-3.081,-4.303,1.194,15.431,-0.266,0.964,"Running"],[15.152,171.777,89.268,10.979,3.121,-4.29,0.628,15.426,-0.266,0.964,"Running"],[15.187,171.635,89.279,11.493,3.061,-4.279,0.192,15.424,-0.266,0.964,"Running"],[15.224,171.108,89.283,11.863,2.782,-14.019,0.04,7.871,-0.869,0.494,"Running"],[15.258,170.998,89.283,11.925,2.772,-0.075,0.011,0.041,0,0,"Running"],[15.298,170.997,89.283,11.925,2.772,0,0.003,0,0,0,"Running"],[15.332,170.997,89.283,11.925,2.772,0,0.001,0,0,0,"Running"],[15.368,170.997,89.283,11.925,2.772,0,0,0,0,0,"Running"],[15.403,170.997,89.283,11.925,2.772,0,0,0,0,0,"Running"],[15.438,170.997,89.283,11.925,2.772,0,0,0,0,0,"Running"],[15.472,170.997,89.283,11.925,2.772,0,0,0,0,0,"Running"],[15.507,170.997,89.283,11.925,2.772,0,0,0,0,0,"Running"]]]==] },
		{ name = "Obstacle Course", frames = [==[[[0,172.095,23.624,-70.307,1.571,0,0,0,0,0,"Running"],[0.034,172.095,23.624,-70.307,1.571,0,0,0,0,0,"Running"],[0.068,171.581,23.581,-70.307,1.571,-15.975,0.328,0,-1,0,"Running"],[0.108,170.915,23.543,-70.307,1.571,-16,-3.23,0,-1,0,"Running"],[0.144,170.381,23.526,-70.307,1.571,-16,-1.539,0,-1,0,"Running"],[0.178,169.848,23.499,-70.307,1.571,-16,0.574,0,-1,0,"Running"],[0.214,169.315,23.516,-70.307,1.571,-16,0.4,0,-1,0,"Running"],[0.255,168.648,24.384,-70.307,1.571,-16,51.365,0,-1,0,"Jumping"],[0.29,168.115,25.973,-70.307,1.571,-16,44.825,0,-1,0,"Freefall"],[0.324,167.581,27.345,-70.307,1.571,-16,38.285,0,-1,0,"Freefall"],[0.361,166.981,28.627,-70.307,1.571,-16,30.927,0,-1,0,"Freefall"],[0.395,166.448,29.536,-70.307,1.571,-16,24.387,0,-1,0,"Freefall"],[0.429,165.915,30.226,-70.307,1.571,-16,17.847,0,-1,0,"Freefall"],[0.463,165.381,30.698,-70.307,1.571,-16,11.307,0,-1,0,"Freefall"],[0.497,164.851,31.105,-70.307,1.571,-11.829,11.198,0,-1,0,"Climbing"],[0.532,164.546,31.478,-70.307,1.571,-7.062,11.2,0,-1,0,"Climbing"],[0.566,164.4,31.852,-70.307,1.571,-2.296,11.2,0,-1,0,"Climbing"],[0.603,164.37,32.251,-70.307,1.571,-1.814,8.747,0,-1,0,"Freefall"],[0.638,164.22,32.42,-70.307,1.571,-6.581,2.207,0,-1,0,"Freefall"],[0.673,163.836,32.46,-70.307,1.571,-15.262,10.885,0,-1,0,"Landed"],[0.713,163.238,32.853,-70.307,1.571,-16,6.535,0,-1,0,"Landed"],[0.748,162.705,32.973,-70.307,1.571,-16,2.005,0,-1,0,"Running"],[0.781,162.105,33.011,-70.307,1.571,-16,0.512,0,-1,0,"Running"],[0.817,161.572,33.02,-70.307,1.571,-16,0.152,0,-1,0,"Running"],[0.854,160.972,33.013,-70.307,1.571,-16,-1.583,0,-1,0,"Running"],[0.888,160.438,33.092,-70.307,1.571,-16,53,0,-1,0,"Jumping"],[0.922,159.838,34.926,-70.307,1.571,-16,45.642,0,-1,0,"Freefall"],[0.958,159.305,36.325,-70.307,1.571,-16,39.102,0,-1,0,"Freefall"],[0.997,158.638,37.767,-70.307,1.571,-16,30.927,0,-1,0,"Freefall"],[1.033,158.105,38.675,-70.307,1.571,-16,24.387,0,-1,0,"Freefall"],[1.067,157.572,39.366,-70.307,1.571,-16,17.847,0,-1,0,"Freefall"],[1.102,156.972,39.882,-70.307,1.571,-16,10.49,0,-1,0,"Freefall"],[1.138,156.372,40.122,-70.307,1.571,-16,3.132,0,-1,0,"Freefall"],[1.173,155.838,40.104,-70.307,1.571,-16,-3.408,0,-1,0,"Freefall"],[1.207,155.305,39.867,-70.307,1.571,-16,-9.948,0,-1,0,"Freefall"],[1.241,154.772,39.413,-70.308,1.564,-16,-16.488,-0.106,-1,-0.007,"Freefall"],[1.276,154.238,38.741,-70.313,1.557,-15.999,-23.028,-0.217,-1,-0.014,"Freefall"],[1.312,153.638,37.724,-70.324,1.543,-15.997,-30.385,-0.334,-1,-0.021,"Freefall"],[1.352,152.972,36.271,-70.344,1.536,-15.99,-38.56,-0.556,-0.999,-0.035,"Freefall"],[1.387,152.439,34.863,-70.364,1.522,-15.986,-45.1,-0.669,-0.999,-0.042,"Freefall"],[1.421,151.909,34.659,-70.389,1.522,-11.816,11.14,-0.566,-0.999,-0.049,"Climbing"],[1.457,151.53,34.981,-70.408,1.515,-13.002,7.109,-0.687,-0.998,-0.056,"Freefall"],[1.492,151.024,35.095,-70.436,1.515,-15.963,0.569,-0.892,-0.998,-0.056,"Freefall"],[1.527,150.492,35.335,-70.466,1.522,-15.975,9.984,-0.893,-0.998,-0.056,"Landed"],[1.568,149.759,35.567,-70.502,1.529,-15.981,2.227,-0.782,-0.999,-0.049,"Running"],[1.602,149.226,35.607,-70.524,1.536,-15.99,0.664,-0.574,-0.999,-0.035,"Running"],[1.637,148.693,35.619,-70.541,1.543,-15.994,0.197,-0.448,-1,-0.028,"Running"],[1.672,148.094,35.473,-70.558,1.543,-15.994,-7.161,-0.447,-1,-0.028,"Running"],[1.707,147.561,35.112,-70.572,1.55,-15.994,-13.701,-0.447,-1,-0.028,"Running"],[1.742,147.028,34.838,-70.587,1.55,-15.994,53,-0.447,-1,-0.021,"Jumping"],[1.776,146.494,36.482,-70.599,1.55,-15.996,46.46,-0.335,-1,-0.021,"Freefall"],[1.817,145.828,38.23,-70.613,1.55,-15.996,38.285,-0.335,-1,-0.021,"Freefall"],[1.851,145.228,39.513,-70.625,1.55,-15.996,30.927,-0.335,-1,-0.021,"Freefall"],[1.887,144.695,40.421,-70.636,1.55,-15.996,24.387,-0.335,-1,-0.021,"Freefall"],[1.921,144.162,41.111,-70.647,1.557,-15.998,17.847,-0.265,-1,-0.014,"Freefall"],[1.955,143.562,41.627,-70.654,1.564,-16,10.49,-0.114,-1,-0.007,"Freefall"],[1.991,143.028,41.854,-70.658,1.564,-16,3.95,-0.112,-1,-0.007,"Freefall"],[2.026,142.495,41.863,-70.662,1.564,-16,-2.59,-0.112,-1,-0.007,"Freefall"],[2.06,141.895,41.613,-70.666,1.564,-16,-9.948,-0.112,-1,-0.007,"Freefall"],[2.094,141.362,41.159,-70.67,1.571,-16,-16.488,-0.112,-1,-0.007,"Freefall"],[2.129,140.828,40.486,-70.67,1.578,-16,-23.028,0.07,-1,0.007,"Freefall"],[2.164,140.228,39.47,-70.665,1.578,-16,-30.385,0.112,-1,0.007,"Freefall"],[2.2,139.695,38.334,-70.662,1.578,-16,-36.925,0.112,-1,0.007,"Freefall"],[2.235,139.132,37.79,-70.658,1.578,-13.021,10.819,0.091,-1,0.007,"Climbing"],[2.27,138.625,38.028,-70.654,1.578,-15.988,4.279,0.112,-1,0.007,"Freefall"],[2.304,138.092,38.087,-70.651,1.578,-16,6.919,0.112,-1,0.007,"Landed"],[2.338,137.492,38.486,-70.646,1.585,-16,7.143,0.112,-1,0.007,"Landed"],[2.374,136.959,38.618,-70.639,1.585,-15.998,2.214,0.223,-1,0.014,"Running"],[2.409,136.425,38.657,-70.632,1.585,-15.998,0.659,0.223,-1,0.014,"Running"],[2.443,135.825,38.637,-70.623,1.585,-15.998,-2.962,0.223,-1,0.014,"Running"],[2.478,135.292,38.416,-70.616,1.585,-15.998,-9.502,0.223,-1,0.014,"Running"],[2.519,134.625,38.418,-70.607,1.585,-15.998,53,0.223,-1,0.014,"Jumping"],[2.553,134.092,40.062,-70.599,1.585,-15.998,46.46,0.223,-1,0.014,"Freefall"],[2.586,133.559,41.488,-70.592,1.585,-15.998,39.92,0.223,-1,0.014,"Freefall"],[2.623,132.959,42.832,-70.583,1.585,-15.998,32.562,0.223,-1,0.014,"Freefall"],[2.658,132.425,43.795,-70.576,1.585,-15.998,26.022,0.223,-1,0.014,"Freefall"],[2.692,131.892,44.54,-70.568,1.585,-15.998,19.482,0.223,-1,0.014,"Freefall"],[2.727,131.292,45.117,-70.56,1.585,-15.998,12.125,0.223,-1,0.014,"Freefall"],[2.762,130.759,45.398,-70.553,1.585,-15.998,5.585,0.223,-1,0.014,"Freefall"],[2.797,130.225,45.462,-70.545,1.585,-15.998,-0.955,0.223,-1,0.014,"Freefall"],[2.833,129.625,45.273,-70.537,1.585,-15.998,-8.313,0.223,-1,0.014,"Freefall"],[2.874,128.959,44.739,-70.527,1.585,-15.998,-16.488,0.223,-1,0.014,"Freefall"],[2.908,128.425,44.067,-70.52,1.585,-15.998,-23.028,0.223,-1,0.014,"Freefall"],[2.95,127.759,42.92,-70.511,1.585,-15.998,-31.203,0.223,-1,0.014,"Freefall"],[2.984,127.159,41.597,-70.502,1.585,-15.998,-38.56,0.223,-1,0.014,"Freefall"],[3.02,126.64,40.755,-70.495,1.585,-14.211,8.36,0.198,-1,0.014,"Climbing"],[3.055,126.089,41.062,-70.487,1.585,-15.967,5.078,0.223,-1,0.014,"Freefall"],[3.089,125.623,41.114,-70.481,1.585,-15.998,-0.644,0.223,-1,0.014,"Freefall"],[3.13,124.956,41.505,-70.472,1.585,-15.998,6.44,0.223,-1,0.014,"Landed"],[3.164,124.423,41.623,-70.467,1.578,-16,1.995,0.112,-1,0.007,"Running"],[3.201,123.823,41.661,-70.462,1.578,-16,0.51,0.112,-1,0.007,"Running"],[3.235,123.223,41.661,-70.458,1.578,-16,-1.459,0.112,-1,0.007,"Running"],[3.271,122.623,41.453,-70.454,1.578,-16,-8.816,0.112,-1,0.007,"Running"],[3.306,122.089,41.036,-70.45,1.578,-16,-15.356,0.112,-1,0.007,"Running"],[3.34,121.556,42.443,-70.447,1.578,-16,48.095,0.112,-1,0.007,"Freefall"],[3.373,121.023,43.924,-70.443,1.578,-16,41.555,0.112,-1,0.007,"Freefall"],[3.409,120.489,45.186,-70.439,1.578,-16,35.015,0.112,-1,0.007,"Freefall"],[3.443,119.889,46.346,-70.435,1.578,-16,27.657,0.112,-1,0.007,"Freefall"],[3.478,119.356,47.145,-70.431,1.578,-16,21.117,0.112,-1,0.007,"Freefall"],[3.514,118.823,47.727,-70.428,1.578,-16,14.577,0.112,-1,0.007,"Freefall"],[3.548,118.223,48.12,-70.423,1.578,-16,7.22,0.112,-1,0.007,"Freefall"],[3.585,117.689,48.238,-70.42,1.578,-16,0.68,0.112,-1,0.007,"Freefall"],[3.624,117.023,48.079,-70.415,1.578,-16,-7.495,0.112,-1,0.007,"Freefall"],[3.657,116.489,47.707,-70.411,1.578,-16,-14.035,0.112,-1,0.007,"Freefall"],[3.693,115.956,47.116,-70.408,1.578,-16,-20.575,0.112,-1,0.007,"Freefall"],[3.733,115.289,46.071,-70.403,1.578,-16,-28.75,0.112,-1,0.007,"Freefall"],[3.766,114.756,44.99,-70.399,1.578,-16,-35.29,0.112,-1,0.007,"Freefall"],[3.804,114.156,43.514,-70.395,1.578,-16,-42.648,0.112,-1,0.007,"Freefall"],[3.84,113.556,42.839,-70.391,1.578,-16,4.294,0.112,-1,0.007,"Landed"],[3.875,113.023,42.961,-70.387,1.578,-16,2.402,0.112,-1,0.007,"Running"],[3.914,112.423,43.008,-70.383,1.578,-16,0.637,0.112,-1,0.007,"Running"],[3.949,111.823,43.02,-70.379,1.578,-16,0.163,0.112,-1,0.007,"Running"],[3.982,111.29,43.023,-70.373,1.585,-15.998,0.048,0.223,-1,0.014,"Running"],[4.018,110.69,44.093,-70.365,1.585,-15.998,49.73,0.223,-1,0.014,"Freefall"],[4.053,110.156,45.628,-70.357,1.585,-15.998,43.19,0.223,-1,0.014,"Freefall"],[4.088,109.623,46.945,-70.35,1.585,-15.998,36.65,0.223,-1,0.014,"Freefall"],[4.122,109.023,48.167,-70.341,1.585,-15.998,29.292,0.223,-1,0.014,"Freefall"],[4.158,108.49,49.02,-70.334,1.585,-15.998,22.752,0.223,-1,0.014,"Freefall"],[4.193,107.89,49.72,-70.325,1.585,-15.998,15.395,0.223,-1,0.014,"Freefall"],[4.227,107.357,50.111,-70.318,1.585,-15.998,8.855,0.223,-1,0.014,"Freefall"],[4.263,106.823,50.283,-70.311,1.585,-15.998,2.315,0.223,-1,0.014,"Freefall"],[4.297,106.224,50.217,-70.302,1.591,-15.998,-5.043,0.223,-1,0.014,"Freefall"],[4.334,105.69,49.926,-70.291,1.592,-15.996,-11.583,0.335,-1,0.021,"Freefall"],[4.368,105.09,49.339,-70.279,1.592,-15.996,-18.94,0.335,-1,0.021,"Freefall"],[4.401,104.557,48.585,-70.268,1.592,-15.996,-25.48,0.335,-1,0.021,"Freefall"],[4.435,104.024,47.613,-70.256,1.592,-15.996,-32.02,0.335,-1,0.021,"Freefall"],[4.471,103.491,46.423,-70.245,1.592,-15.996,-38.56,0.335,-1,0.021,"Freefall"],[4.506,102.891,44.823,-70.233,1.592,-15.996,-45.918,0.335,-1,0.021,"Freefall"],[4.54,102.358,43.17,-70.221,1.592,-15.996,-52.458,0.335,-1,0.021,"Freefall"],[4.575,101.825,41.299,-70.21,1.592,-15.996,-58.998,0.335,-1,0.021,"Freefall"],[4.616,101.158,38.653,-70.196,1.592,-15.996,-67.173,0.335,-1,0.021,"Freefall"],[4.649,100.625,36.292,-70.185,1.592,-15.996,-73.713,0.335,-1,0.021,"Freefall"],[4.685,100.025,33.374,-70.173,1.592,-15.996,-81.07,0.335,-1,0.021,"Freefall"],[4.721,99.492,30.549,-70.161,1.592,-15.996,-87.61,0.335,-1,0.021,"Freefall"],[4.755,98.959,27.506,-70.15,1.592,-15.996,-94.15,0.335,-1,0.021,"Freefall"],[4.791,98.359,23.822,-70.138,1.592,-15.996,-101.507,0.335,-1,0.021,"Freefall"],[4.825,97.826,20.316,-70.127,1.592,-15.996,-108.047,0.335,-1,0.021,"Freefall"],[4.861,97.292,17.749,-70.115,1.592,-15.996,-5.913,0.335,-1,0.021,"Landed"],[4.9,96.628,17.73,-70.101,1.606,-15.401,-0.818,0.323,-1,0.028,"Running"],[4.936,96.162,17.546,-70.092,1.62,-10.039,-8.176,0.21,-0.999,0.042,"Running"],[4.97,95.902,17.151,-70.086,1.627,-7.653,-14.716,0.23,-0.998,0.056,"Freefall"],[5.006,95.558,16.538,-70.071,1.647,-12.399,-21.256,0.669,-0.998,0.07,"Freefall"],[5.041,94.998,15.588,-70.029,1.662,-15.935,-28.613,1.332,-0.996,0.084,"Landed"],[5.076,94.467,14.841,-69.981,1.676,-15.928,-1,1.52,-0.995,0.098,"Running"],[5.116,93.804,14.986,-69.91,1.682,-15.901,2.477,1.778,-0.994,0.111,"Running"],[5.157,93.141,15.037,-69.836,1.689,-15.889,0.569,1.879,-0.993,0.118,"Running"],[5.191,92.612,15.047,-69.772,1.696,-15.887,0.169,1.894,-0.993,0.118,"Running"],[5.227,92.016,15.05,-69.697,1.703,-15.861,0.043,2.101,-0.991,0.132,"Running"],[5.261,91.488,15.051,-69.623,1.717,-15.844,0.013,2.227,-0.99,0.139,"Running"],[5.298,90.895,15.051,-69.536,1.717,-15.828,0.003,2.337,-0.989,0.146,"Running"],[5.332,90.367,15.051,-69.458,1.717,-15.828,0.001,2.337,-0.989,0.146,"Running"],[5.368,89.773,15.051,-69.37,1.717,-15.828,0,2.337,-0.989,0.146,"Running"],[5.409,89.18,15.051,-69.283,1.717,-15.828,0,2.337,-0.989,0.146,"Running"],[5.45,88.52,15.051,-69.186,1.717,-15.828,0,2.337,-0.989,0.146,"Running"],[5.483,87.927,15.051,-69.098,1.717,-15.828,0,2.337,-0.989,0.146,"Running"],[5.519,87.399,15.051,-69.02,1.717,-15.828,0,2.337,-0.989,0.146,"Running"],[5.555,86.872,15.051,-68.939,1.738,-15.801,0,2.516,-0.987,0.16,"Running"],[5.589,86.282,15.051,-68.832,1.787,-15.68,0,3.183,-0.98,0.201,"Running"],[5.623,85.765,15.051,-68.703,1.864,-15.393,0,4.362,-0.961,0.276,"Running"],[5.658,85.256,15.051,-68.541,1.913,-15.139,0,5.175,-0.944,0.329,"Running"],[5.693,84.756,15.051,-68.358,1.955,-14.91,0,5.802,-0.93,0.368,"Running"],[5.727,84.204,15.051,-68.123,2.011,-14.54,0,6.677,-0.908,0.419,"Running"],[5.761,83.725,16.121,-67.888,2.059,-14.196,49.73,7.379,-0.886,0.463,"Freefall"],[5.798,83.191,17.833,-67.654,2.058,-14.491,42.372,4.081,-0.968,-0.252,"Freefall"],[5.833,82.697,19.123,-67.602,2.111,-15.231,35.832,-0.616,-0.98,-0.198,"Freefall"],[5.868,82.177,20.195,-67.675,2.207,-15.829,29.292,-2.339,-0.99,-0.143,"Freefall"],[5.901,81.65,21.048,-67.73,2.256,-15.942,22.752,-1.376,-0.997,-0.08,"Freefall"],[5.936,81.12,21.684,-67.76,2.305,-15.988,16.212,-0.665,-0.999,-0.038,"Freefall"],[5.977,80.456,22.172,-67.766,2.347,-16.002,8.037,0.084,-1,0.01,"Freefall"],[6.013,79.859,22.32,-67.75,2.361,-15.995,0.68,0.462,-1,0.031,"Freefall"],[6.048,79.299,22.408,-67.73,2.363,-10.114,24.578,0.292,-1,0.031,"Landed"],[6.083,79.168,23.46,-67.726,2.401,-3.436,25.714,0.146,-0.999,0.045,"Landed"],[6.124,78.977,25.22,-67.715,2.388,-6.75,48.095,0.4,-0.998,0.066,"Freefall"],[6.159,78.666,26.7,-67.688,2.445,-11.499,41.555,1.001,-0.994,0.108,"Freefall"],[6.201,78.069,28.245,-67.615,2.466,-15.842,33.38,2.127,-0.991,0.136,"Freefall"],[6.234,77.561,29.235,-67.509,2.491,-14.351,26.84,4.746,-0.605,0.797,"Freefall"],[6.268,77.079,30.088,-67.235,2.492,-11.644,19.482,9.375,-0.605,0.797,"Freefall"],[6.304,76.91,30.59,-67.142,2.493,-4.949,12.045,3.364,-0.605,0.797,"Freefall"],[6.339,76.827,30.864,-67.127,2.492,-3.468,5.375,2.121,-0.605,0.797,"Freefall"],[6.38,76.775,30.93,-67.138,2.495,-0.113,0.304,0.148,-0.605,0.797,"Landed"],[6.416,76.712,31.368,-67.056,2.497,-2.028,12.48,2.646,-0.605,0.797,"Landed"],[6.451,76.645,31.826,-66.963,2.561,-2.1,13.233,3.067,-0.559,0.829,"Running"],[6.485,76.584,32.264,-66.865,2.61,-1.789,11.642,2.968,-0.512,0.859,"Running"],[6.526,76.504,33.027,-66.723,2.646,-1.902,53,3.506,-0.476,0.88,"Jumping"],[6.56,76.417,34.671,-66.56,2.66,-3.546,46.46,6.681,-0.463,0.886,"Freefall"],[6.596,76.233,36.26,-66.21,2.66,-6.004,39.103,11.447,-0.463,0.886,"Freefall"],[6.631,75.998,37.441,-65.763,2.66,-7.406,32.563,14.167,-0.463,0.886,"Freefall"],[6.666,75.72,38.509,-65.231,2.66,-7.413,25.205,14.179,-0.463,0.886,"Freefall"],[6.706,75.412,39.372,-64.64,2.66,-7.413,17.03,14.179,-0.463,0.886,"Freefall"],[6.74,75.165,39.817,-64.168,2.66,-7.413,10.49,14.179,-0.463,0.886,"Freefall"],[6.774,74.917,40.044,-63.695,2.66,-7.413,3.95,14.179,-0.463,0.886,"Freefall"],[6.809,74.64,40.039,-63.163,2.66,-7.413,-3.407,14.179,-0.463,0.886,"Freefall"],[6.845,74.392,39.802,-62.69,2.66,-7.413,-9.947,14.179,-0.463,0.886,"Freefall"],[6.879,74.145,39.348,-62.218,2.66,-7.413,-16.487,14.179,-0.463,0.886,"Freefall"],[6.914,73.898,38.676,-61.745,2.66,-7.413,-23.027,14.179,-0.463,0.886,"Freefall"],[6.949,73.62,37.659,-61.213,2.66,-7.413,-30.385,14.179,-0.463,0.886,"Freefall"],[6.983,73.373,36.524,-60.741,2.66,-7.413,-36.925,14.179,-0.463,0.886,"Freefall"],[7.019,73.126,35.285,-60.268,2.66,-7.411,-15.993,14.175,-0.463,0.886,"Landed"],[7.054,72.849,35.22,-59.737,2.66,-7.378,-3.553,14.113,-0.463,0.886,"Running"],[7.089,72.572,36.675,-59.208,2.66,-7.412,48.912,14.177,-0.463,0.886,"Freefall"],[7.123,72.325,38.182,-58.736,2.66,-7.413,42.372,14.179,-0.463,0.886,"Freefall"],[7.157,72.078,39.472,-58.263,2.66,-7.413,35.832,14.179,-0.463,0.886,"Freefall"],[7.193,71.831,40.544,-57.79,2.66,-7.413,29.292,14.179,-0.463,0.886,"Freefall"],[7.228,71.553,41.489,-57.259,2.66,-7.413,21.935,14.179,-0.463,0.886,"Freefall"],[7.263,71.275,42.159,-56.727,2.66,-7.413,14.577,14.179,-0.463,0.886,"Freefall"],[7.298,71.059,42.488,-56.313,2.66,-7.413,8.855,14.179,-0.463,0.886,"Freefall"],[7.332,70.781,42.667,-55.782,2.66,-7.413,1.497,14.179,-0.463,0.886,"Freefall"],[7.365,70.534,42.594,-55.309,2.66,-7.413,-5.043,14.179,-0.463,0.886,"Freefall"],[7.4,70.256,42.252,-54.777,2.66,-7.413,-12.4,14.179,-0.463,0.886,"Freefall"],[7.437,70.012,41.716,-54.303,2.674,-7.251,-18.94,14.262,-0.451,0.893,"Freefall"],[7.478,69.713,40.74,-53.707,2.688,-7.115,-27.115,14.331,-0.445,0.896,"Freefall"],[7.512,69.494,40.05,-53.256,2.695,-5.675,-1.645,11.842,-0.432,0.902,"Landed"],[7.548,69.282,40.046,-52.801,2.716,-5.946,0,13.073,-0.413,0.911,"Landed"],[7.582,69.08,41.047,-52.351,2.73,-6.366,49.73,14.505,-0.4,0.916,"Freefall"],[7.617,68.869,42.582,-51.862,2.744,-6.303,43.19,14.706,-0.394,0.919,"Freefall"],[7.652,68.64,44.049,-51.307,2.764,-5.907,35.832,14.869,-0.368,0.93,"Freefall"],[7.687,68.471,44.998,-50.872,2.778,-5.786,30.11,14.917,-0.362,0.932,"Freefall"],[7.726,68.234,46.066,-50.249,2.779,-5.682,21.935,14.957,-0.355,0.935,"Freefall"],[7.76,68.021,46.735,-49.688,2.779,-5.682,14.577,14.957,-0.355,0.935,"Freefall"],[7.796,67.808,47.128,-49.127,2.779,-5.682,7.22,14.957,-0.355,0.935,"Freefall"],[7.831,67.618,47.246,-48.629,2.779,-5.682,0.68,14.957,-0.355,0.935,"Freefall"],[7.866,67.429,47.146,-48.13,2.779,-5.682,-5.86,14.957,-0.355,0.935,"Freefall"],[7.901,67.241,46.828,-47.631,2.792,-5.578,-12.4,14.996,-0.349,0.937,"Freefall"],[7.936,67.039,46.21,-47.066,2.806,-5.277,-19.758,15.105,-0.329,0.944,"Freefall"],[7.972,66.868,45.429,-46.561,2.827,-5.051,-26.298,15.182,-0.316,0.949,"Freefall"],[8.011,66.661,44.146,-45.927,2.827,-4.944,-34.473,15.217,-0.309,0.951,"Freefall"],[8.046,66.496,42.874,-45.42,2.827,-4.944,-41.013,15.217,-0.309,0.951,"Freefall"],[8.088,66.295,41.107,-44.789,2.841,-4.56,-18.139,14.374,-0.302,0.953,"Landed"],[8.129,66.118,41.062,-44.218,2.841,-4.216,-0.001,13.621,-0.296,0.955,"Landed"],[8.163,65.98,40.799,-43.773,2.841,-4.062,-10.969,13.124,-0.296,0.955,"Running"],[8.2,65.829,40.857,-43.285,2.841,-3.964,5.151,12.806,-0.296,0.955,"Running"],[8.235,65.699,41.088,-42.864,2.841,-3.865,7.935,12.485,-0.296,0.955,"Running"],[8.27,65.556,41.412,-42.402,2.841,-3.763,9.06,12.155,-0.296,0.955,"Running"],[8.303,65.431,41.727,-41.999,2.841,-3.671,9.544,11.859,-0.296,0.955,"Running"],[8.339,65.295,42.099,-41.561,2.841,-3.547,10.087,11.459,-0.296,0.955,"Running"],[8.373,65.178,42.449,-41.183,2.841,-3.435,10.626,11.097,-0.296,0.955,"Running"],[8.408,65.066,42.815,-40.817,2.848,-3.251,11.045,10.73,-0.289,0.957,"Running"],[8.442,64.959,43.366,-40.464,2.848,-3.13,53,10.368,-0.289,0.957,"Jumping"],[8.477,64.823,45.2,-40.008,2.855,-4.249,45.642,14.386,-0.282,0.959,"Freefall"],[8.512,64.673,46.599,-39.499,2.855,-4.517,39.102,15.349,-0.282,0.959,"Freefall"],[8.548,64.523,47.78,-38.988,2.855,-4.517,32.562,15.349,-0.282,0.959,"Freefall"],[8.583,64.356,48.848,-38.411,2.862,-4.41,25.205,15.38,-0.276,0.961,"Freefall"],[8.622,64.177,49.71,-37.769,2.876,-4.21,17.03,15.436,-0.262,0.965,"Freefall"],[8.658,64.041,50.156,-37.253,2.897,-3.985,10.49,15.496,-0.249,0.969,"Freefall"],[8.692,63.915,50.383,-36.735,2.918,-3.592,3.95,15.591,-0.222,0.975,"Freefall"],[8.727,63.81,50.413,-36.255,2.953,-2.414,-0.007,11.896,-0.194,0.981,"Landed"],[8.767,63.724,50.398,-35.755,2.995,-1.946,-3.75,12.908,-0.146,0.989,"Running"],[8.803,63.655,50.364,-35.247,3.023,-1.754,2.379,13.832,-0.125,0.992,"Running"],[8.839,63.602,50.548,-34.745,3.072,-1.359,8.059,15.553,-0.084,0.996,"Running"],[8.873,63.565,50.697,-34.227,3.093,-0.957,0.701,13.686,-0.049,0.999,"Running"],[8.915,63.537,52.752,-33.586,3.127,-0.463,45.642,15.992,-0.028,1,"Freefall"],[8.95,63.534,54.151,-33.053,-3.128,0.195,39.102,15.999,0.014,1,"Freefall"],[8.983,63.544,55.332,-32.519,-3.107,0.474,32.562,15.993,0.035,0.999,"Freefall"],[9.018,63.572,56.399,-31.92,-3.079,0.986,25.205,15.97,0.063,0.998,"Freefall"],[9.054,63.611,57.117,-31.388,-3.058,1.296,18.665,15.947,0.084,0.996,"Freefall"],[9.095,63.67,57.707,-30.724,-3.037,1.558,10.49,15.924,0.098,0.995,"Freefall"],[9.131,63.735,57.947,-30.128,-3.023,1.877,3.132,15.889,0.118,0.993,"Freefall"],[9.165,63.802,57.929,-29.598,-3.009,2.113,-3.408,15.86,0.132,0.991,"Freefall"],[9.205,63.896,57.6,-28.939,-2.988,2.431,-11.583,15.814,0.153,0.988,"Freefall"],[9.239,63.982,57.091,-28.412,-2.974,2.653,-18.123,15.779,0.167,0.986,"Freefall"],[9.275,64.07,56.364,-27.886,-2.967,2.668,-24.663,15.776,0.167,0.986,"Freefall"],[9.311,64.174,55.286,-27.295,-2.967,2.778,-32.02,15.757,0.174,0.985,"Freefall"],[9.346,64.267,54.096,-26.77,-2.967,2.778,-38.56,15.757,0.174,0.985,"Freefall"],[9.381,64.371,52.497,-26.179,-2.967,2.778,-45.918,15.757,0.174,0.985,"Freefall"],[9.414,64.464,50.844,-25.654,-2.967,2.778,-52.458,15.757,0.174,0.985,"Freefall"],[9.449,64.556,48.973,-25.129,-2.967,2.778,-58.998,15.757,0.174,0.985,"Freefall"],[9.485,64.66,46.607,-24.538,-2.967,2.778,-66.355,15.757,0.174,0.985,"Freefall"],[9.525,64.765,43.965,-23.947,-2.967,2.778,-73.713,15.757,0.174,0.985,"Freefall"],[9.559,64.869,41.048,-23.356,-2.967,2.778,-81.07,15.757,0.174,0.985,"Freefall"],[9.594,64.961,38.223,-22.831,-2.967,2.778,-87.61,15.757,0.174,0.985,"Freefall"],[9.629,65.053,35.18,-22.305,-2.974,2.674,-94.15,15.775,0.167,0.986,"Freefall"],[9.663,65.153,31.496,-21.714,-2.974,2.668,-101.507,15.776,0.167,0.986,"Freefall"],[9.701,65.242,27.99,-21.188,-2.981,2.599,-108.047,15.787,0.16,0.987,"Freefall"],[9.735,65.337,23.785,-20.596,-2.988,2.464,-115.405,15.809,0.153,0.988,"Landed"],[9.771,65.416,20.971,-20.068,-2.995,2.338,-3.098,15.828,0.146,0.989,"Landed"],[9.809,65.503,21.477,-19.474,-3.002,2.229,10.456,15.844,0.139,0.99,"Running"],[9.844,65.586,21.687,-18.88,-3.002,2.227,2.908,15.844,0.139,0.99,"Running"],[9.878,65.66,23.191,-18.352,-3.002,2.227,48.912,15.844,0.139,0.99,"Freefall"],[9.915,65.742,24.872,-17.758,-3.016,2.118,41.555,15.859,0.132,0.991,"Freefall"],[9.949,65.808,26.134,-17.228,-3.03,1.805,35.015,15.898,0.111,0.994,"Freefall"],[9.983,65.866,27.179,-16.698,-3.05,1.678,28.475,15.912,0.105,0.995,"Freefall"],[10.018,65.914,28.093,-16.1,-3.078,1.037,21.117,15.966,0.063,0.998,"Freefall"],[10.053,65.946,28.675,-15.568,-3.086,0.894,14.577,15.975,0.056,0.998,"Freefall"],[10.087,65.976,29.068,-14.969,-3.099,0.782,7.22,15.981,0.049,0.999,"Freefall"],[10.124,65.996,29.186,-14.436,-3.107,0.559,0.68,15.99,0.035,0.999,"Freefall"],[10.159,66.015,29.086,-13.903,-3.107,0.558,-5.86,15.99,0.035,0.999,"Freefall"],[10.192,66.034,28.768,-13.37,-3.107,0.558,-12.4,15.99,0.035,0.999,"Freefall"],[10.226,66.055,28.15,-12.77,-3.107,0.558,-19.758,15.99,0.035,0.999,"Freefall"],[10.261,66.073,27.369,-12.237,-3.107,0.558,-26.298,15.99,0.035,0.999,"Freefall"],[10.297,66.094,26.229,-11.637,-3.107,0.558,-33.655,15.99,0.035,0.999,"Freefall"],[10.332,66.113,24.985,-11.104,-3.107,0.558,-40.195,15.99,0.035,0.999,"Freefall"],[10.367,66.134,25.039,-10.505,-3.107,0.558,6.119,15.99,0.035,0.999,"Landed"],[10.406,66.155,25.171,-9.905,-3.107,0.558,1.887,15.99,0.035,0.999,"Running"],[10.44,66.174,25.205,-9.372,-3.1,0.664,0.565,15.986,0.042,0.999,"Running"],[10.474,66.197,25.215,-8.839,-3.1,0.67,0.168,15.986,0.042,0.999,"Running"],[10.512,66.224,25.208,-8.24,-3.093,0.779,-1.577,15.981,0.049,0.999,"Running"],[10.547,66.251,25.211,-7.707,-3.086,0.887,0.294,15.975,0.056,0.998,"Running"],[10.582,66.285,25.206,-7.108,-3.079,0.989,0.359,15.969,0.063,0.998,"Running"],[10.623,66.329,26.684,-6.443,-3.065,1.211,48.912,15.954,0.077,0.997,"Freefall"],[10.657,66.373,28.192,-5.912,-3.044,1.443,42.372,15.935,0.091,0.996,"Freefall"],[10.693,66.427,29.482,-5.381,-3.037,1.672,35.832,15.912,0.105,0.995,"Freefall"],[10.727,66.494,30.672,-4.785,-3.023,1.879,28.475,15.889,0.118,0.993,"Freefall"],[10.761,66.563,31.499,-4.256,-2.995,2.225,21.935,15.845,0.139,0.99,"Freefall"],[10.797,66.655,32.168,-3.663,-2.981,2.556,14.577,15.795,0.16,0.987,"Freefall"],[10.831,66.746,32.531,-3.137,-2.947,2.961,8.037,15.723,0.187,0.982,"Freefall"],[10.867,66.861,32.677,-2.617,-2.87,3.884,1.497,15.521,0.249,0.969,"Freefall"],[10.901,67.029,32.58,-2.041,-2.821,4.817,-5.86,15.257,0.302,0.953,"Freefall"],[10.935,67.206,32.262,-1.538,-2.772,5.559,-12.4,15.003,0.349,0.937,"Freefall"],[10.969,67.409,31.726,-1.045,-2.71,6.466,-18.94,14.635,0.407,0.914,"Freefall"],[11.004,67.645,30.972,-0.567,-2.632,7.614,-25.48,14.071,0.482,0.876,"Freefall"],[11.038,67.947,29.863,-0.048,-2.583,8.354,-32.838,13.646,0.524,0.852,"Landed"],[11.074,68.233,28.855,0.402,-2.562,8.665,-8.403,13.45,0.542,0.841,"Landed"],[11.109,68.528,28.953,0.846,-2.548,8.912,3.678,13.288,0.559,0.829,"Running"],[11.143,68.826,29.025,1.289,-2.548,8.947,1.245,13.265,0.559,0.829,"Running"],[11.177,69.164,29.047,1.784,-2.541,9.039,0.366,13.202,0.565,0.825,"Running"],[11.214,69.465,29.041,2.224,-2.541,9.039,-0.615,13.202,0.565,0.825,"Running"],[11.248,69.806,30.113,2.718,-2.534,9.131,49.73,13.139,0.571,0.821,"Freefall"],[11.282,70.112,31.648,3.155,-2.527,9.222,43.19,13.075,0.576,0.817,"Freefall"],[11.316,70.422,32.965,3.589,-2.514,9.313,36.65,13.01,0.582,0.813,"Freefall"],[11.351,70.736,34.064,4.02,-2.499,9.549,30.11,12.838,0.599,0.801,"Freefall"],[11.386,71.099,35.04,4.498,-2.479,9.758,22.752,12.68,0.61,0.792,"Freefall"],[11.421,71.428,35.676,4.917,-2.458,9.988,16.212,12.499,0.627,0.779,"Freefall"],[11.456,71.766,36.094,5.33,-2.444,10.251,9.672,12.285,0.643,0.766,"Freefall"],[11.491,72.155,36.303,5.787,-2.423,10.45,2.315,12.116,0.653,0.757,"Freefall"],[11.526,72.508,36.258,6.187,-2.416,10.622,-4.225,11.965,0.664,0.748,"Freefall"],[11.56,72.908,35.946,6.634,-2.409,10.706,-11.583,11.89,0.669,0.743,"Freefall"],[11.596,73.267,35.437,7.029,-2.402,10.788,-18.123,11.816,0.674,0.738,"Freefall"],[11.631,73.671,34.605,7.472,-2.402,10.789,-25.48,11.815,0.674,0.738,"Freefall"],[11.667,74.031,33.633,7.865,-2.395,10.789,-32.02,11.815,0.674,0.738,"Freefall"],[11.704,74.439,32.279,8.306,-2.388,10.922,-39.378,11.692,0.685,0.729,"Landed"],[11.739,74.851,31.858,8.742,-2.381,11.033,4.665,11.587,0.69,0.724,"Running"],[11.775,75.222,31.968,9.125,-2.36,11.24,2.129,11.387,0.705,0.71,"Running"],[11.812,75.648,32.01,9.547,-2.332,11.497,0.568,11.127,0.719,0.695,"Running"],[11.846,76.037,32.02,9.912,-2.311,11.783,0.169,10.824,0.738,0.674,"Running"],[11.882,76.483,32.023,10.313,-2.29,11.963,0.043,10.625,0.748,0.664,"Running"],[11.922,76.936,32.013,10.707,-2.276,12.157,0.312,10.402,0.762,0.648,"Running"],[11.963,77.445,31.979,11.138,-2.262,12.255,-3.024,10.286,0.766,0.643,"Running"],[11.998,77.905,32.738,11.523,-2.262,12.318,51.365,10.211,0.771,0.637,"Freefall"],[12.033,78.318,34.328,11.861,-2.255,12.399,44.825,10.113,0.775,0.632,"Freefall"],[12.067,78.731,35.699,12.198,-2.255,12.399,38.285,10.112,0.775,0.632,"Freefall"],[12.103,79.196,36.982,12.577,-2.255,12.399,30.927,10.112,0.775,0.632,"Freefall"],[12.137,79.609,37.89,12.914,-2.248,12.399,24.387,10.112,0.775,0.632,"Freefall"],[12.171,80.025,38.58,13.247,-2.234,12.535,17.847,9.943,0.784,0.621,"Freefall"],[12.206,80.499,39.096,13.616,-2.227,12.667,10.49,9.775,0.792,0.61,"Freefall"],[12.24,80.924,39.323,13.938,-2.206,12.811,3.95,9.585,0.801,0.599,"Freefall"],[12.274,81.353,39.332,14.255,-2.199,12.878,-2.59,9.495,0.805,0.593,"Freefall"],[12.309,81.841,39.082,14.604,-2.185,13.073,-9.948,9.225,0.817,0.576,"Freefall"],[12.345,82.28,38.628,14.907,-2.157,13.241,-16.488,8.983,0.829,0.559,"Freefall"],[12.379,82.727,37.956,15.198,-2.136,13.486,-23.028,8.61,0.844,0.536,"Freefall"],[12.414,83.237,36.939,15.515,-2.109,13.677,-30.385,8.302,0.855,0.518,"Freefall"],[12.448,83.694,35.803,15.788,-2.101,13.743,-36.925,8.193,0.859,0.512,"Landed"],[12.482,84.213,35.562,16.089,-2.087,13.909,3.459,7.909,0.869,0.494,"Running"],[12.52,84.679,35.638,16.348,-2.066,14.064,1.392,7.629,0.88,0.476,"Running"],[12.554,85.151,35.662,16.597,-2.039,14.211,0.447,7.352,0.889,0.457,"Running"],[12.589,85.628,35.665,16.835,-2.011,14.407,0.124,6.958,0.902,0.432,"Running"],[12.624,86.173,35.659,17.087,-1.99,14.608,0.383,6.528,0.914,0.407,"Running"],[12.658,86.66,35.549,17.304,-1.962,14.617,-6.157,6.508,0.919,0.394,"Running"],[12.692,87.153,37.22,17.507,-1.941,14.874,47.277,5.897,0.93,0.368,"Freefall"],[12.728,87.714,38.84,17.722,-1.914,14.991,39.92,5.593,0.937,0.349,"Freefall"],[12.763,88.217,40.048,17.898,-1.885,15.155,33.38,5.131,0.949,0.316,"Freefall"],[12.797,88.725,41.038,18.06,-1.857,15.303,26.84,4.671,0.957,0.289,"Freefall"],[12.831,89.301,41.891,18.227,-1.837,15.406,19.482,4.319,0.963,0.269,"Freefall"],[12.872,89.946,42.516,18.397,-1.822,15.497,11.307,3.98,0.969,0.249,"Freefall"],[12.907,90.463,42.77,18.526,-1.808,15.548,4.767,3.778,0.972,0.235,"Freefall"],[12.943,90.982,42.806,18.652,-1.808,15.551,-1.773,3.762,0.972,0.235,"Freefall"],[12.977,91.565,42.587,18.793,-1.808,15.551,-9.13,3.762,0.972,0.235,"Freefall"],[13.012,92.083,42.16,18.918,-1.808,15.551,-15.67,3.762,0.972,0.235,"Freefall"],[13.048,92.666,41.419,19.059,-1.808,15.551,-23.028,3.762,0.972,0.235,"Freefall"],[13.082,93.186,40.529,19.181,-1.794,15.599,-29.568,3.56,0.975,0.222,"Freefall"],[13.122,93.771,39.267,19.312,-1.78,15.641,-36.925,3.37,0.978,0.208,"Landed"],[13.156,94.359,38.512,19.434,-1.766,15.692,3.903,3.123,0.981,0.194,"Running"],[13.19,94.882,38.649,19.534,-1.745,15.734,2.827,2.904,0.984,0.181,"Running"],[13.227,95.474,38.705,19.637,-1.738,15.776,0.757,2.67,0.986,0.167,"Running"],[13.261,96,38.713,19.723,-1.724,15.809,0.285,2.464,0.988,0.153,"Running"],[13.297,96.593,38.7,19.813,-1.717,15.828,-1.278,2.338,0.989,0.146,"Running"],[13.332,97.121,38.534,19.891,-1.696,15.828,-7.818,2.337,0.992,0.125,"Running"],[13.368,97.716,40.399,19.964,-1.676,15.91,46.46,1.691,0.995,0.105,"Freefall"],[13.407,98.313,41.988,20.024,-1.662,15.924,39.102,1.562,0.995,0.098,"Freefall"],[13.443,98.844,43.169,20.072,-1.648,15.949,32.562,1.275,0.997,0.077,"Freefall"],[13.476,99.443,44.237,20.117,-1.641,15.96,25.205,1.132,0.998,0.07,"Freefall"],[13.51,99.975,44.954,20.154,-1.641,15.961,18.665,1.116,0.998,0.07,"Freefall"],[13.544,100.507,45.454,20.19,-1.634,15.968,12.125,1.011,0.998,0.063,"Freefall"],[13.58,101.039,45.735,20.224,-1.634,15.968,5.585,1.005,0.998,0.063,"Freefall"],[13.616,101.638,45.792,20.259,-1.627,15.975,-1.773,0.894,0.998,0.056,"Freefall"],[13.65,102.171,45.61,20.288,-1.62,15.981,-8.313,0.784,0.999,0.049,"Freefall"],[13.686,102.77,45.145,20.312,-1.599,15.993,-15.67,0.465,1,0.028,"Freefall"],[13.72,103.303,44.5,20.323,-1.571,15.999,-22.21,0.134,1,0.007,"Freefall"],[13.754,103.837,43.637,20.319,-1.543,15.997,-28.75,-0.313,1,-0.021,"Freefall"],[13.789,104.436,42.405,20.298,-1.515,15.982,-36.108,-0.763,0.999,-0.049,"Freefall"],[13.824,104.968,41.302,20.263,-1.487,15.946,-9.658,-1.316,0.996,-0.084,"Landed"],[13.859,105.499,41.39,20.212,-1.452,15.905,3.561,-1.735,0.994,-0.111,"Running"],[13.893,106.029,41.463,20.147,-1.438,15.865,1.294,-2.072,0.991,-0.132,"Running"],[13.927,106.623,41.488,20.064,-1.424,15.829,0.335,-2.331,0.989,-0.146,"Running"],[13.963,107.15,41.494,19.986,-1.424,15.828,0.1,-2.337,0.989,-0.146,"Running"],[13.999,107.744,41.487,19.898,-1.424,15.828,0.321,-2.337,0.989,-0.146,"Running"],[14.033,108.271,42.962,19.82,-1.424,15.828,48.095,-2.337,0.989,-0.146,"Freefall"],[14.067,108.799,44.443,19.742,-1.424,15.828,41.555,-2.337,0.989,-0.146,"Freefall"],[14.103,109.393,45.848,19.655,-1.424,15.828,34.197,-2.337,0.989,-0.146,"Freefall"],[14.138,109.92,46.865,19.577,-1.424,15.828,27.657,-2.337,0.989,-0.146,"Freefall"],[14.172,110.514,47.749,19.489,-1.424,15.828,20.3,-2.337,0.989,-0.146,"Freefall"],[14.206,111.041,48.303,19.411,-1.424,15.828,13.76,-2.337,0.989,-0.146,"Freefall"],[14.246,111.635,48.666,19.323,-1.431,15.828,6.402,-2.337,0.989,-0.146,"Freefall"],[14.281,112.162,48.756,19.252,-1.462,15.591,-0.138,-2.463,0.624,-0.782,"Freefall"],[14.317,112.748,48.563,19.033,-1.483,12.83,-8.313,-7.73,0.672,-0.741,"Freefall"],[14.352,113.145,48.164,18.705,-1.566,11.606,-14.853,-10.986,0.727,-0.687,"Freefall"],[14.387,113.553,47.546,18.367,-1.725,12.773,-21.393,-9.636,0.807,-0.591,"Freefall"],[14.421,114.004,46.71,18.087,-1.844,13.942,-27.933,-7.853,0.875,-0.485,"Freefall"],[14.456,114.479,45.656,17.851,-1.921,14.508,-34.473,-6.75,0.909,-0.416,"Freefall"],[14.49,115.036,44.21,17.637,-2.019,15.211,-41.83,-4.963,0.952,-0.306,"Freefall"],[14.525,115.551,42.694,17.512,-2.165,15.701,-48.37,-3.086,0.983,-0.184,"Freefall"],[14.559,116.077,40.959,17.441,-2.235,15.902,-54.91,-1.782,0.994,-0.108,"Freefall"],[14.596,116.673,38.746,17.398,-2.305,15.986,-62.268,-0.715,0.999,-0.038,"Freefall"],[14.63,117.203,36.548,17.397,-2.354,16,-68.808,0.228,1,0.017,"Freefall"],[14.666,117.8,33.814,17.418,-2.356,15.985,-76.165,0.695,0.999,0.045,"Freefall"],[14.706,118.418,30.453,17.323,-2.419,14.115,-84.34,-4.911,0.784,-0.621,"Freefall"],[14.74,118.864,27.52,17.079,-2.489,13.209,-90.88,-8.94,0.825,-0.565,"Freefall"],[14.774,119.311,24.368,16.798,-2.551,13.78,-97.42,-8.13,0.863,-0.506,"Freefall"],[14.81,119.832,20.561,16.512,-2.614,14.221,-104.777,-7.333,0.889,-0.457,"Freefall"],[14.846,120.313,16.946,16.29,-2.738,14.795,-111.317,-6.319,0.922,-0.388,"Landed"],[14.881,120.873,14.265,16.074,-2.792,15.031,8.109,-5.49,0.94,-0.342,"Landed"],[14.921,121.439,14.764,15.874,-2.82,15.144,9.001,-5.163,0.947,-0.322,"Running"],[14.956,122.009,14.94,15.688,-2.834,15.246,2.402,-4.853,0.953,-0.302,"Running"],[14.99,122.518,14.983,15.528,-2.841,15.283,0.714,-4.737,0.955,-0.296,"Running"],[15.026,123.028,14.996,15.373,-2.848,15.317,0.212,-4.625,0.957,-0.289,"Running"],[15.061,123.606,15,15.211,-2.876,15.44,0.054,-4.195,0.965,-0.262,"Running"],[15.096,124.12,15.001,15.071,-2.876,15.44,0.016,-4.195,0.965,-0.262,"Running"],[15.137,124.764,15.001,14.896,-2.876,15.44,0.004,-4.195,0.965,-0.262,"Running"],[15.17,125.278,15.001,14.756,-2.876,15.44,0.001,-4.195,0.965,-0.262,"Running"],[15.209,125.857,15.001,14.599,-2.876,15.44,0,-4.195,0.965,-0.262,"Running"],[15.242,126.436,15.001,14.442,-2.876,15.44,0,-4.195,0.965,-0.262,"Running"],[15.279,126.951,15.001,14.302,-2.876,15.44,0,-4.195,0.965,-0.262,"Running"],[15.316,127.53,15.003,14.145,-2.876,15.44,0.21,-4.195,0.965,-0.262,"Running"],[15.35,128.045,15.018,14.005,-2.876,15.44,0.584,-4.195,0.965,-0.262,"Running"],[15.394,128.752,15.043,13.812,-2.876,15.44,0.322,-4.195,0.965,-0.262,"Running"],[15.428,129.267,15.049,13.673,-2.876,15.44,0.099,-4.195,0.965,-0.262,"Running"],[15.463,129.846,15.051,13.515,-2.869,15.44,0.025,-4.195,0.965,-0.262,"Running"],[15.499,130.294,15.051,13.386,-2.862,15.35,0.009,-4.515,0.959,-0.282,"Running"],[15.539,130.936,15.051,13.207,-2.876,15.44,0.002,-4.196,0.965,-0.262,"Running"],[15.574,131.515,15.051,13.05,-2.876,15.44,0.001,-4.195,0.965,-0.262,"Running"],[15.61,132.094,15.051,12.892,-2.876,15.44,0,-4.195,0.965,-0.262,"Running"],[15.645,132.609,15.051,12.752,-2.876,15.44,0,-4.195,0.965,-0.262,"Running"],[15.679,133.124,15.051,12.613,-2.869,15.44,0,-4.195,0.965,-0.262,"Running"],[15.72,133.765,15.051,12.43,-2.855,15.353,0,-4.502,0.959,-0.282,"Running"],[15.754,134.276,15.051,12.278,-2.848,15.319,0,-4.619,0.957,-0.289,"Running"],[15.788,134.851,15.051,12.105,-2.848,15.317,0,-4.625,0.957,-0.289,"Running"],[15.823,135.362,15.051,11.955,-2.869,15.38,0,-4.412,0.961,-0.276,"Running"],[15.858,135.876,15.051,11.812,-2.876,15.436,0,-4.21,0.965,-0.262,"Running"],[15.893,136.455,15.051,11.655,-2.876,15.44,0,-4.195,0.965,-0.262,"Running"],[15.93,136.971,15.051,11.518,-2.883,15.469,0,-4.087,0.967,-0.255,"Running"],[15.964,137.486,15.051,11.382,-2.883,15.469,0,-4.087,0.967,-0.255,"Running"],[15.998,138.067,15.051,11.231,-2.89,15.497,0,-3.979,0.969,-0.249,"Running"],[16.033,138.584,15.051,11.099,-2.89,15.497,0,-3.979,0.969,-0.249,"Running"],[16.067,139.165,15.051,10.949,-2.89,15.497,0,-3.979,0.969,-0.249,"Running"],[16.101,139.617,15.051,10.833,-2.89,15.497,0,-3.979,0.969,-0.249,"Running"],[16.136,140.198,15.051,10.684,-2.89,15.497,0,-3.979,0.969,-0.249,"Running"],[16.169,140.715,15.051,10.552,-2.89,15.497,0,-3.979,0.969,-0.249,"Running"],[16.206,141.296,15.051,10.402,-2.89,15.497,0,-3.979,0.969,-0.249,"Running"],[16.24,141.813,15.051,10.27,-2.89,15.497,0,-3.979,0.969,-0.249,"Running"],[16.274,142.329,15.051,10.136,-2.876,15.471,0,-4.081,0.967,-0.255,"Running"],[16.311,142.907,15.051,9.975,-2.855,15.381,0,-4.407,0.961,-0.276,"Running"],[16.351,143.543,15.051,9.775,-2.806,15.183,0,-5.047,0.949,-0.316,"Running"],[16.387,144.043,15.051,9.592,-2.744,14.857,0,-5.938,0.927,-0.375,"Running"],[16.42,144.53,15.051,9.374,-2.688,14.446,0,-6.878,0.902,-0.432,"Running"],[16.456,145.008,15.051,9.137,-2.667,14.25,0,-7.275,0.889,-0.457,"Running"],[16.491,145.541,15.051,8.862,-2.667,14.231,0,-7.314,0.889,-0.457,"Running"],[16.525,146.016,15.051,8.619,-2.667,14.231,0,-7.314,0.889,-0.457,"Running"],[16.561,146.549,15.051,8.344,-2.667,14.231,0,-7.314,0.889,-0.457,"Running"],[16.595,147.024,15.051,8.101,-2.667,14.231,0,-7.314,0.889,-0.457,"Running"],[16.63,147.498,15.051,7.857,-2.667,14.231,0,-7.314,0.889,-0.457,"Running"],[16.665,148.03,15.051,7.58,-2.66,14.179,0,-7.413,0.886,-0.463,"Running"],[16.699,148.505,15.051,7.337,-2.681,14.28,0,-7.216,0.893,-0.451,"Running"],[16.734,148.984,15.051,7.103,-2.702,14.427,0,-6.919,0.902,-0.432,"Running"],[16.768,149.529,15.051,6.851,-2.73,14.609,0,-6.525,0.914,-0.407,"Running"],[16.803,150.02,15.051,6.644,-2.758,14.828,0,-6.011,0.927,-0.375,"Running"],[16.839,150.517,15.051,6.448,-2.779,14.917,0,-5.787,0.932,-0.362,"Running"],[16.872,151.079,15.051,6.24,-2.806,15.067,0,-5.384,0.942,-0.335,"Running"],[16.906,151.584,15.051,6.067,-2.82,15.177,0,-5.066,0.949,-0.316,"Running"],[16.941,152.09,15.051,5.899,-2.834,15.215,0,-4.95,0.951,-0.309,"Running"],[16.975,152.598,15.051,5.738,-2.841,15.251,0,-4.838,0.953,-0.302,"Running"],[17.01,153.172,15.051,5.563,-2.855,15.347,0,-4.524,0.959,-0.282,"Running"],[17.046,153.749,15.051,5.397,-2.876,15.406,0,-4.318,0.963,-0.269,"Running"],[17.08,154.264,15.051,5.261,-2.904,15.542,0,-3.799,0.972,-0.235,"Running"],[17.115,154.784,15.051,5.141,-2.932,15.645,0,-3.349,0.978,-0.208,"Running"],[17.149,155.307,15.051,5.039,-2.974,15.751,0,-2.811,0.985,-0.174,"Running"],[17.185,155.9,15.051,4.946,-3.009,15.842,0,-2.245,0.99,-0.139,"Running"],[17.22,156.429,15.051,4.88,-3.03,15.887,0,-1.897,0.993,-0.118,"Running"],[17.254,157.026,15.051,4.818,-3.058,15.932,0,-1.468,0.996,-0.091,"Running"],[17.288,157.558,15.051,4.784,-3.114,15.984,0,-0.705,0.999,-0.042,"Running"],[17.324,158.092,15.49,4.773,3.128,15.999,52.182,-0.166,1,0.007,"Jumping"],[17.358,158.621,17.106,4.786,3.112,15.985,45.642,0.695,0.999,0.049,"Freefall"],[17.392,159.213,18.665,4.835,3.083,15.904,38.285,1.749,0.994,0.111,"Freefall"],[17.428,159.729,19.818,4.923,3.017,14.878,31.745,3.95,0.579,0.815,"Freefall"],[17.463,160.173,20.754,5.13,2.959,12.316,25.205,8.003,0.55,0.835,"Freefall"],[17.496,160.568,21.546,5.522,2.936,9.219,17.847,12.413,0.515,0.857,"Freefall"],[17.532,160.83,22.017,5.971,2.866,7.208,11.445,12.936,0.473,0.881,"Climbing"],[17.566,161.424,23.523,5.28,2.845,17.289,42.313,-18.719,0.435,0.9,"Freefall"],[17.603,162.048,24.957,4.687,2.789,16.537,34.956,-13.39,0.916,0.4,"Freefall"],[17.638,162.576,25.999,4.322,2.694,14.724,28.416,-9.426,0,0,"Freefall"],[17.673,163.034,26.912,4.028,2.674,10.207,21.058,-6.534,0,0,"Freefall"],[17.713,163.375,27.548,3.712,2.641,8.293,13.701,-10.748,0.451,-0.893,"Freefall"],[17.747,163.662,27.908,3.219,2.607,7.217,6.343,-14.266,0.451,-0.893,"Freefall"],[17.782,163.907,27.997,2.745,2.607,7.213,-0.197,-14.28,0.451,-0.893,"Freefall"],[17.822,164.209,27.786,2.152,2.668,7.191,-9.139,-14.292,0.451,-0.893,"Landed"],[17.856,164.45,27.612,1.675,2.674,7.214,0.649,-14.282,0.451,-0.893,"Running"],[17.893,164.69,27.645,1.199,2.674,7.214,1.037,-14.281,0.451,-0.893,"Running"],[17.927,164.961,27.673,0.664,2.674,7.214,0.566,-14.281,0.451,-0.893,"Running"],[17.962,165.201,27.695,0.188,2.674,7.214,0.695,-14.281,0.451,-0.893,"Running"],[17.997,165.472,27.717,-0.348,2.674,7.214,0.583,-14.281,0.451,-0.893,"Running"],[18.031,165.712,27.729,-0.824,2.674,7.214,0.21,-14.281,0.451,-0.893,"Running"],[18.067,165.953,27.733,-1.3,2.674,7.214,0.063,-14.281,0.451,-0.893,"Running"],[18.102,166.223,27.734,-1.835,2.674,7.214,0.016,-14.281,0.451,-0.893,"Running"],[18.137,166.464,27.714,-2.311,2.674,7.214,-2.445,-14.281,0.451,-0.893,"Running"],[18.172,166.704,27.697,-2.787,2.674,7.214,0.127,-14.281,0.451,-0.893,"Running"],[18.212,167.001,27.667,-3.385,2.688,7.019,-0.335,-14.378,0.438,-0.899,"Running"],[18.247,167.261,27.653,-3.925,2.695,6.913,0.071,-14.429,0.432,-0.902,"Running"],[18.282,167.488,27.656,-4.408,2.709,6.717,0.079,-14.522,0.419,-0.908,"Running"],[18.316,167.709,28.079,-4.893,2.723,6.61,53,-14.571,0.407,-0.914,"Jumping"],[18.351,167.925,29.723,-5.381,2.7,6.406,46.46,-14.66,0.4,-0.916,"Freefall"],[18.386,168.166,31.312,-5.93,2.712,6.405,39.102,-14.661,0.4,-0.916,"Freefall"],[18.419,168.378,32.493,-6.419,2.79,6.405,32.562,-14.661,0.4,-0.916,"Freefall"],[18.454,168.617,33.56,-6.97,2.742,6.405,25.205,-14.661,0.4,-0.916,"Freefall"],[18.491,168.834,34.278,-7.457,2.665,6.405,18.665,-14.661,0.4,-0.916,"Freefall"],[18.526,169.077,34.825,-8.005,2.731,6.493,11.307,-14.622,0.407,-0.914,"Freefall"],[18.563,169.296,35.079,-8.491,2.724,6.595,4.767,-14.576,0.413,-0.911,"Freefall"],[18.602,169.575,35.09,-9.097,2.649,6.711,-3.408,-14.524,0.419,-0.908,"Freefall"],[18.637,169.803,34.854,-9.579,2.609,6.711,-9.948,-14.524,0.419,-0.908,"Freefall"],[18.678,170.087,34.252,-10.18,2.276,6.711,-18.123,-14.524,0.419,-0.908,"Freefall"],[18.713,170.313,33.525,-10.66,2.009,6.711,-24.663,-14.524,0.419,-0.908,"Freefall"],[18.748,170.566,32.447,-11.2,1.71,6.711,-32.02,-14.524,0.419,-0.908,"Freefall"],[18.783,170.79,31.257,-11.679,1.443,6.711,-38.56,-14.524,0.419,-0.908,"Freefall"],[18.817,171.013,29.849,-12.159,1.168,6.743,-45.1,-14.607,0.419,-0.908,"Landed"],[18.851,171.236,28.926,-12.643,0.785,6.842,2.913,-14.674,0.419,-0.908,"Landed"],[18.887,171.516,29.152,-13.249,0.417,6.837,4.108,-14.588,0.419,-0.908,"Running"],[18.928,171.796,29.257,-13.854,0.158,6.808,1.57,-14.543,0.419,-0.908,"Running"],[18.961,172.02,29.297,-14.338,0.009,6.784,0.834,-14.527,0.419,-0.908,"Running"],[18.997,172.22,29.313,-14.772,-0.081,1.809,0.225,-3.847,0,0,"Running"],[19.031,172.225,29.317,-14.782,-0.083,0.001,0.067,-0.001,0,0,"Running"],[19.066,172.225,29.319,-14.782,-0.083,0,0.02,0,0,0,"Running"],[19.101,172.225,29.319,-14.782,-0.083,0,0.005,0,0,0,"Running"],[19.137,172.225,29.319,-14.782,-0.083,0,0.001,0,0,0,"Running"],[19.177,172.225,29.319,-14.782,-0.083,0,0,0,0,0,"Running"],[19.212,172.225,29.319,-14.782,-0.083,0,0,0,0,0,"Running"],[19.246,172.225,29.319,-14.782,-0.083,0,0,0,0,0,"Running"],[19.281,172.225,29.319,-14.782,-0.083,0,0,0,0,0,"Running"],[19.317,172.225,29.319,-14.782,-0.083,0,0,0,0,0,"Running"]]]==] },
		{ name = "Pond Pier", frames = [==[[[0,193.075,16.001,-28.251,1.557,0,0,0,0,0,"Running"],[0.033,192.827,16.001,-28.229,1.575,-14.669,0,1.347,-0.996,0.091,"Running"],[0.068,192.298,16.001,-28.18,1.596,-15.933,0,1.461,-0.996,0.091,"Running"],[0.103,191.767,15.935,-28.132,1.612,-15.934,-2.37,1.458,-0.996,0.091,"Running"],[0.139,191.103,15.887,-28.072,1.627,-15.934,-0.507,1.456,-0.996,0.091,"Running"],[0.174,190.572,15.857,-28.023,1.635,-15.934,-1.392,1.454,-0.996,0.091,"Running"],[0.214,189.908,15.841,-27.963,1.643,-15.934,0.533,1.453,-0.996,0.091,"Running"],[0.247,189.376,15.851,-27.914,1.648,-15.934,0.189,1.452,-0.996,0.091,"Running"],[0.283,188.845,15.839,-27.866,1.651,-15.934,-0.158,1.452,-0.996,0.091,"Running"],[0.319,188.248,15.81,-27.812,1.662,-15.934,-3.502,1.45,-0.996,0.091,"Running"],[0.354,187.717,15.571,-27.763,1.662,-15.934,-10.042,1.45,-0.996,0.091,"Running"],[0.39,187.186,15.18,-27.715,1.662,-15.934,-5.625,1.45,-0.996,0.091,"Running"],[0.424,186.588,15.196,-27.661,1.662,-15.934,1.026,1.45,-0.996,0.091,"Running"],[0.458,186.057,15.217,-27.612,1.662,-15.934,0.348,1.45,-0.996,0.091,"Running"],[0.492,185.459,15.223,-27.558,1.662,-15.934,0.09,1.45,-0.996,0.091,"Running"],[0.527,184.995,15.217,-27.516,1.662,-15.934,-0.679,1.45,-0.996,0.091,"Running"],[0.56,184.464,15.219,-27.467,1.662,-15.934,0.133,1.45,-0.996,0.091,"Running"],[0.595,183.866,15.219,-27.413,1.662,-15.934,0.175,1.45,-0.996,0.091,"Running"],[0.632,183.269,15.223,-27.359,1.662,-15.934,0.076,1.45,-0.996,0.091,"Running"],[0.673,182.671,15.22,-27.304,1.669,-15.928,0.123,1.52,-0.995,0.098,"Running"],[0.708,182.074,15.22,-27.245,1.669,-15.924,0.192,1.561,-0.995,0.098,"Running"],[0.742,181.544,15.218,-27.19,1.703,-15.89,0.131,1.872,-0.993,0.118,"Running"],[0.777,181.016,15.217,-27.114,1.738,-15.802,-0.084,2.51,-0.987,0.16,"Running"],[0.812,180.425,15.222,-27.009,1.759,-15.721,0.122,2.977,-0.982,0.187,"Running"],[0.847,179.902,15.22,-26.904,1.78,-15.673,0.169,3.217,-0.98,0.201,"Running"],[0.882,179.315,15.219,-26.78,1.78,-15.65,0.122,3.327,-0.978,0.208,"Running"],[0.916,178.793,15.223,-26.669,1.78,-15.65,0.092,3.327,-0.978,0.208,"Running"],[0.95,178.271,15.211,-26.558,1.78,-15.65,0.076,3.327,-0.978,0.208,"Running"],[0.984,177.75,15.219,-26.447,1.78,-15.65,0.16,3.327,-0.978,0.208,"Running"],[1.02,177.097,15.218,-26.314,1.759,-15.695,0.175,3.11,-0.981,0.194,"Running"],[1.055,176.571,15.221,-26.22,1.731,-15.775,0.131,2.671,-0.986,0.167,"Running"],[1.091,176.044,15.218,-26.14,1.703,-15.841,0.081,2.248,-0.99,0.139,"Running"],[1.124,175.515,15.217,-26.073,1.676,-15.898,0.072,1.802,-0.994,0.111,"Running"],[1.158,174.985,15.221,-26.017,1.676,-15.912,0.13,1.673,-0.995,0.105,"Running"],[1.192,174.454,15.211,-25.961,1.676,-15.912,-0.694,1.672,-0.995,0.105,"Running"],[1.227,173.924,15.218,-25.905,1.676,-15.912,0.273,1.672,-0.995,0.105,"Running"],[1.261,173.327,15.213,-25.843,1.682,-15.912,-1.527,1.672,-0.995,0.105,"Running"],[1.295,172.798,15.216,-25.779,1.703,-15.862,0.19,2.094,-0.991,0.132,"Running"],[1.332,172.204,15.222,-25.694,1.724,-15.814,0.119,2.431,-0.988,0.153,"Running"],[1.367,171.678,15.212,-25.608,1.745,-15.776,0.239,2.667,-0.986,0.167,"Running"],[1.401,171.153,15.22,-25.514,1.759,-15.725,0.129,2.951,-0.982,0.187,"Running"],[1.437,170.564,16.716,-25.399,1.787,-15.656,48.912,3.299,-0.978,0.208,"Freefall"],[1.471,170.043,18.223,-25.284,1.794,-15.612,42.372,3.504,-0.975,0.222,"Freefall"],[1.512,169.393,19.802,-25.134,1.815,-15.553,34.197,3.756,-0.972,0.235,"Freefall"],[1.546,168.812,20.931,-24.987,1.829,-15.474,26.84,4.07,-0.967,0.255,"Freefall"],[1.58,168.297,21.703,-24.848,1.836,-15.44,20.3,4.195,-0.965,0.262,"Freefall"],[1.617,167.783,22.257,-24.706,1.843,-15.411,13.76,4.302,-0.963,0.269,"Freefall"],[1.653,167.206,22.62,-24.541,1.864,-15.326,6.402,4.594,-0.957,0.289,"Freefall"],[1.687,166.697,22.71,-24.38,1.898,-15.189,-0.138,5.029,-0.949,0.316,"Freefall"],[1.722,166.194,22.583,-24.203,1.934,-15.013,-6.678,5.531,-0.937,0.349,"Freefall"],[1.763,165.576,22.118,-23.954,2.003,-14.653,-14.853,6.423,-0.914,0.407,"Freefall"],[1.798,165.038,21.407,-23.689,2.066,-14.189,-22.21,7.394,-0.886,0.463,"Freefall"],[1.832,164.574,20.544,-23.427,2.122,-13.763,-28.75,8.159,-0.859,0.512,"Freefall"],[1.867,164.124,19.463,-23.14,2.178,-13.256,-35.29,8.959,-0.825,0.565,"Freefall"],[1.908,163.591,17.806,-22.74,2.282,-12.362,-43.465,10.157,-0.771,0.637,"Freefall"],[1.943,163.194,16.234,-22.384,2.359,-11.576,-50.005,11.044,-0.719,0.695,"Freefall"],[1.978,162.782,14.959,-21.948,2.436,-10.569,1.347,12.011,-0.659,0.752,"Landed"],[2.014,162.448,15.72,-21.532,2.513,-9.644,51.365,12.764,-0.593,0.805,"Freefall"],[2.049,162.107,17.493,-21.039,2.582,-8.699,44.007,13.428,-0.542,0.841,"Freefall"],[2.084,161.834,18.837,-20.581,2.646,-7.793,37.467,13.973,-0.482,0.876,"Freefall"],[2.118,161.586,19.964,-20.109,2.674,-7.315,30.927,14.23,-0.457,0.889,"Freefall"],[2.153,161.317,20.97,-19.572,2.694,-7.03,23.57,14.373,-0.438,0.899,"Freefall"],[2.187,161.094,21.633,-19.088,2.75,-6.425,17.03,14.653,-0.4,0.916,"Freefall"],[2.228,160.859,22.155,-18.464,2.82,-5.177,8.855,15.139,-0.322,0.947,"Freefall"],[2.263,160.701,22.328,-17.955,2.876,-4.396,2.315,15.384,-0.269,0.963,"Freefall"],[2.305,160.526,22.209,-17.243,2.938,-3.362,-6.678,15.643,-0.208,0.978,"Freefall"],[2.34,160.426,21.864,-16.719,2.98,-2.696,-13.218,15.771,-0.167,0.986,"Freefall"],[2.375,160.352,21.301,-16.191,3.057,-1.728,-19.758,15.906,-0.105,0.995,"Freefall"],[2.41,160.322,20.52,-15.659,-3.128,-0.257,-26.298,15.997,-0.007,1,"Freefall"],[2.445,160.343,19.38,-15.059,-3.066,0.971,-33.655,15.97,0.063,0.998,"Freefall"],[2.486,160.414,18.849,-14.397,-2.988,2.284,-0.038,15.835,0.146,0.989,"Landed"],[2.52,160.498,19.277,-13.888,-2.946,2.456,52.182,14.603,0.187,0.982,"Jumping"],[2.554,160.599,20.894,-13.368,-2.946,3.107,45.642,15.695,0.194,0.981,"Freefall"],[2.589,160.702,22.292,-12.845,-2.946,3.108,39.102,15.695,0.194,0.981,"Freefall"],[2.625,160.822,23.605,-12.257,-2.932,3.31,31.745,15.654,0.208,0.978,"Freefall"],[2.66,160.936,24.541,-11.736,-2.904,3.607,25.205,15.588,0.228,0.974,"Freefall"],[2.694,161.081,25.333,-11.154,-2.89,3.964,17.847,15.501,0.249,0.969,"Freefall"],[2.735,161.243,25.849,-10.576,-2.828,4.679,10.49,15.3,0.296,0.955,"Freefall"],[2.769,161.417,26.076,-10.072,-2.786,5.525,3.95,15.015,0.349,0.937,"Freefall"],[2.805,161.652,26.053,-9.448,-2.779,5.682,-4.225,14.957,0.355,0.935,"Freefall"],[2.846,161.865,25.741,-8.888,-2.779,5.682,-11.583,14.957,0.355,0.935,"Freefall"],[2.882,162.078,25.154,-8.327,-2.779,5.682,-18.94,14.957,0.355,0.935,"Freefall"],[2.92,162.291,24.29,-7.766,-2.779,5.682,-26.298,14.957,0.355,0.935,"Freefall"],[2.956,162.504,23.151,-7.205,-2.779,5.682,-33.655,14.957,0.355,0.935,"Freefall"],[2.99,162.694,21.906,-6.706,-2.779,5.682,-40.195,14.957,0.355,0.935,"Freefall"],[3.028,162.907,20.246,-6.145,-2.779,5.682,-47.553,14.957,0.355,0.935,"Freefall"],[3.062,163.096,18.538,-5.647,-2.779,5.682,-54.093,14.957,0.355,0.935,"Freefall"],[3.098,163.285,16.612,-5.148,-2.779,5.682,-60.633,14.957,0.355,0.935,"Freefall"],[3.137,163.514,14.324,-4.545,-2.786,4.627,-9.446,12.18,0.355,0.935,"Landed"],[3.172,163.659,14.301,-4.152,-2.806,4.242,-0.004,11.809,0.335,0.942,"Landed"],[3.207,163.818,15.331,-3.693,-2.834,4.561,49.73,13.587,0.309,0.951,"Freefall"],[3.242,163.973,16.866,-3.19,-2.876,4.39,43.19,15.384,0.269,0.963,"Freefall"],[3.276,164.104,18.183,-2.674,-2.925,3.6,36.65,15.589,0.222,0.975,"Freefall"],[3.311,164.221,19.404,-2.085,-2.974,2.798,29.292,15.753,0.174,0.985,"Freefall"],[3.346,164.303,20.258,-1.558,-3.015,2.145,22.752,15.855,0.132,0.991,"Freefall"],[3.381,164.37,20.958,-0.962,-3.057,1.484,15.395,15.931,0.091,0.996,"Freefall"],[3.416,164.405,21.349,-0.43,-3.106,0.709,8.855,15.984,0.042,0.999,"Freefall"],[3.45,164.416,21.521,0.103,-3.141,0.049,2.315,16,0,1,"Freefall"],[3.486,164.412,21.455,0.703,3.128,-0.217,-5.043,15.999,-0.014,1,"Freefall"],[3.52,164.402,21.164,1.236,3.114,-0.334,-11.583,15.997,-0.021,1,"Freefall"],[3.555,164.386,20.655,1.77,3.1,-0.552,-18.123,15.99,-0.035,0.999,"Freefall"],[3.588,164.362,19.929,2.302,3.093,-0.781,-24.663,15.981,-0.049,0.999,"Freefall"],[3.623,164.332,18.85,2.902,3.086,-0.877,-32.02,15.976,-0.056,0.998,"Freefall"],[3.659,164.303,17.66,3.434,3.086,-0.893,-38.56,15.975,-0.056,0.998,"Freefall"],[3.694,164.264,16.061,4.033,3.065,-1.211,-45.918,15.954,-0.077,0.997,"Freefall"],[3.728,164.213,15.75,4.563,3.023,-1.75,-0.049,15.892,-0.111,0.994,"Landed"],[3.761,164.144,15.681,5.092,2.995,-2.218,-6.882,15.834,-0.139,0.99,"Running"],[3.796,164.064,15.329,5.619,2.974,-2.55,-13.422,15.784,-0.16,0.987,"Running"],[3.832,163.959,14.96,6.209,2.953,-2.978,0.126,15.709,-0.187,0.982,"Running"],[3.867,163.857,14.993,6.732,2.939,-3.105,0.996,15.684,-0.194,0.981,"Running"],[3.901,163.734,15.024,7.319,2.925,-3.417,0.715,15.619,-0.215,0.977,"Running"],[3.937,163.615,15.046,7.838,2.904,-3.742,0.636,15.545,-0.235,0.972,"Running"],[3.972,163.489,15.067,8.356,2.89,-3.862,0.61,15.515,-0.242,0.97,"Running"],[4.005,163.354,15.087,8.872,2.869,-4.151,0.601,15.441,-0.262,0.965,"Running"],[4.04,163.19,15.109,9.448,2.848,-4.499,0.596,15.343,-0.282,0.959,"Running"],[4.076,163.034,15.129,9.958,2.827,-4.794,0.592,15.254,-0.302,0.953,"Running"],[4.11,162.843,15.151,10.527,2.8,-5.243,0.587,15.105,-0.329,0.944,"Running"],[4.145,162.662,15.171,11.028,2.779,-5.558,0.583,14.992,-0.349,0.937,"Running"],[4.181,162.47,15.19,11.525,2.758,-5.88,0.578,14.869,-0.368,0.93,"Running"],[4.219,162.214,15.647,12.14,2.716,-6.322,52.182,14.687,-0.407,0.914,"Jumping"],[4.255,161.993,17.264,12.625,2.702,-6.769,45.642,14.497,-0.426,0.905,"Freefall"],[4.29,161.733,18.823,13.166,2.667,-7.183,38.285,14.297,-0.451,0.893,"Freefall"],[4.325,161.482,19.976,13.637,2.625,-7.785,31.745,13.978,-0.488,0.873,"Freefall"],[4.36,161.176,21.013,14.152,2.583,-8.461,24.387,13.58,-0.53,0.848,"Freefall"],[4.395,160.885,21.704,14.599,2.535,-9.01,17.847,13.222,-0.565,0.825,"Freefall"],[4.435,160.538,22.22,15.089,2.506,-9.37,10.49,12.969,-0.588,0.809,"Freefall"],[4.469,160.178,22.46,15.569,2.486,-9.745,3.132,12.69,-0.61,0.792,"Freefall"],[4.507,159.809,22.424,16.041,2.471,-9.937,-4.225,12.541,-0.621,0.784,"Freefall"],[4.542,159.476,22.16,16.458,2.458,-10.025,-10.765,12.47,-0.627,0.779,"Freefall"],[4.578,159.095,21.603,16.922,2.45,-10.199,-18.123,12.328,-0.637,0.771,"Freefall"],[4.616,158.708,20.771,17.38,2.423,-10.442,-25.48,12.122,-0.653,0.757,"Freefall"],[4.651,158.352,19.799,17.777,2.388,-10.835,-32.02,11.773,-0.679,0.734,"Freefall"],[4.686,157.937,18.445,18.211,2.353,-11.25,-39.378,11.377,-0.705,0.71,"Freefall"],[4.721,157.552,17.009,18.579,2.297,-11.781,-45.918,10.826,-0.738,0.674,"Freefall"],[4.755,157.147,15.356,18.927,2.241,-12.407,-52.458,10.102,-0.779,0.627,"Landed"],[4.79,156.667,15.043,19.286,2.164,-13.116,5.558,9.162,-0.821,0.571,"Running"],[4.825,156.219,16.714,19.575,2.074,-13.836,47.277,8.032,-0.869,0.494,"Freefall"],[4.859,155.684,18.334,19.845,1.977,-14.593,39.92,6.559,-0.914,0.407,"Freefall"],[4.893,155.19,19.542,20.047,1.934,-14.91,33.38,5.804,-0.932,0.362,"Freefall"],[4.928,154.69,20.532,20.233,1.913,-15.033,26.84,5.479,-0.94,0.342,"Freefall"],[4.965,154.187,21.304,20.41,1.899,-15.144,20.3,5.164,-0.947,0.322,"Freefall"],[5,153.618,21.912,20.601,1.892,-15.182,12.942,5.051,-0.949,0.316,"Freefall"],[5.04,152.986,22.264,20.812,1.892,-15.182,4.767,5.05,-0.949,0.316,"Freefall"],[5.075,152.48,22.3,20.98,1.892,-15.182,-1.773,5.05,-0.949,0.316,"Freefall"],[5.11,151.909,22.08,21.167,1.885,-15.217,-9.13,4.945,-0.951,0.309,"Freefall"],[5.144,151.401,21.653,21.327,1.857,-15.312,-15.67,4.642,-0.957,0.289,"Freefall"],[5.178,150.888,21.008,21.473,1.83,-15.434,-22.21,4.216,-0.965,0.262,"Freefall"],[5.214,150.305,20.022,21.617,1.774,-15.619,-29.567,3.471,-0.977,0.215,"Freefall"],[5.247,149.781,18.914,21.716,1.732,-15.772,-36.108,2.689,-0.986,0.167,"Freefall"],[5.282,149.253,17.588,21.792,1.69,-15.871,-42.648,2.028,-0.992,0.125,"Freefall"],[5.317,148.724,16.044,21.855,1.683,-15.895,-49.188,1.826,-0.994,0.111,"Landed"],[5.352,148.127,15.013,21.919,1.669,-15.922,3.005,1.577,-0.995,0.098,"Landed"],[5.386,147.596,15.146,21.97,1.662,-15.934,2.826,1.456,-0.996,0.091,"Running"],[5.421,147.065,15.201,22.018,1.662,-15.934,0.946,1.45,-0.996,0.091,"Running"],[5.457,146.468,15.218,22.07,1.655,-15.944,0.264,1.34,-0.996,0.084,"Running"],[5.492,145.936,15.217,22.112,1.641,-15.958,0.125,1.158,-0.998,0.07,"Running"],[5.527,145.337,15.217,22.151,1.634,-15.968,0.069,1.005,-0.998,0.063,"Running"],[5.563,144.805,15.222,22.182,1.627,-15.975,0.123,0.893,-0.998,0.056,"Running"],[5.602,144.139,15.22,22.218,1.62,-15.981,0.15,0.787,-0.999,0.049,"Running"],[5.637,143.606,15.218,22.238,1.599,-15.993,0.094,0.463,-1,0.028,"Running"],[5.672,143.073,15.217,22.253,1.599,-15.994,-0.086,0.447,-1,0.028,"Running"],[5.706,142.473,15.221,22.27,1.599,-15.994,0.148,0.447,-1,0.028,"Running"],[5.742,141.94,15.219,22.285,1.592,-15.994,0.185,0.447,-1,0.028,"Running"],[5.783,141.274,15.218,22.299,1.592,-15.996,0.124,0.335,-1,0.021,"Running"],[5.818,140.674,15.223,22.312,1.592,-15.996,0.088,0.335,-1,0.021,"Running"],[5.852,140.141,15.215,22.323,1.592,-15.996,-1.598,0.335,-1,0.021,"Running"],[5.888,139.541,15.218,22.335,1.592,-15.996,0.265,0.335,-1,0.021,"Running"],[5.922,139.074,15.217,22.345,1.585,-15.996,0.181,0.335,-1,0.021,"Running"],[5.957,138.474,15.222,22.352,1.578,-16,0.122,0.114,-1,0.007,"Running"],[5.992,137.941,15.224,22.351,1.557,-16,0.039,-0.111,-1,-0.007,"Running"],[6.025,137.341,15.225,22.343,1.557,-15.998,0.01,-0.223,-1,-0.014,"Running"],[6.061,136.874,15.225,22.336,1.557,-15.998,0.003,-0.223,-1,-0.014,"Running"],[6.102,136.141,15.225,22.326,1.557,-15.998,0.001,-0.223,-1,-0.014,"Running"],[6.138,135.608,15.225,22.319,1.557,-15.998,0,-0.223,-1,-0.014,"Running"],[6.172,135.008,15.214,22.31,1.557,-15.998,0.209,-0.223,-1,-0.014,"Running"],[6.206,134.474,15.22,22.303,1.557,-15.998,0.143,-0.223,-1,-0.014,"Running"],[6.24,133.941,15.219,22.295,1.557,-15.998,0.2,-0.223,-1,-0.014,"Running"],[6.277,133.341,15.223,22.287,1.557,-15.998,0.096,-0.223,-1,-0.014,"Running"],[6.312,132.808,15.225,22.279,1.557,-15.998,0.031,-0.223,-1,-0.014,"Running"],[6.352,132.141,15.213,22.27,1.557,-15.998,0.283,-0.223,-1,-0.014,"Running"],[6.388,131.608,15.216,22.263,1.557,-15.998,-0.261,-0.223,-1,-0.014,"Running"],[6.422,131.074,15.219,22.255,1.557,-15.998,0.122,-0.223,-1,-0.014,"Running"],[6.457,130.474,15.223,22.247,1.557,-15.998,0.078,-0.223,-1,-0.014,"Running"],[6.491,129.941,15.213,22.239,1.557,-15.998,0.21,-0.223,-1,-0.014,"Running"],[6.526,129.408,15.22,22.232,1.557,-15.998,0.169,-0.223,-1,-0.014,"Running"],[6.559,128.874,15.22,22.225,1.557,-15.998,-0.741,-0.223,-1,-0.014,"Running"],[6.595,128.274,15.222,22.216,1.557,-15.998,0.124,-0.223,-1,-0.014,"Running"],[6.631,127.741,15.218,22.208,1.55,-15.997,0.094,-0.293,-1,-0.021,"Running"],[6.666,127.141,15.223,22.195,1.543,-15.994,0.085,-0.441,-1,-0.028,"Running"],[6.7,126.608,15.212,22.176,1.522,-15.982,0.086,-0.76,-0.999,-0.049,"Running"],[6.734,126.009,15.221,22.14,1.494,-15.962,0.171,-1.1,-0.998,-0.07,"Running"],[6.77,125.479,15.219,22.087,1.431,-15.878,0.18,-1.966,-0.992,-0.125,"Running"],[6.809,124.821,15.219,21.98,1.375,-15.72,0.123,-2.978,-0.982,-0.187,"Running"],[6.845,124.3,15.217,21.867,1.326,-15.582,-0.366,-3.634,-0.974,-0.228,"Running"],[6.879,123.784,15.221,21.731,1.285,-15.388,0.15,-4.383,-0.961,-0.276,"Running"],[6.916,123.21,15.219,21.557,1.257,-15.256,0.171,-4.821,-0.953,-0.302,"Running"],[6.95,122.703,15.218,21.391,1.229,-15.153,-0.074,-5.136,-0.947,-0.322,"Running"],[6.984,122.142,15.216,21.18,1.173,-14.812,0.183,-6.049,-0.925,-0.381,"Running"],[7.02,121.656,15.217,20.96,1.11,-14.356,-0.337,-7.064,-0.896,-0.445,"Running"],[7.054,121.184,15.221,20.712,1.061,-14.032,0.158,-7.687,-0.876,-0.482,"Running"],[7.089,120.725,15.224,20.441,0.977,-13.504,0.053,-8.58,-0.841,-0.542,"Running"],[7.123,120.238,16.699,20.091,0.881,-12.556,48.095,-9.916,-0.784,-0.621,"Freefall"],[7.157,119.836,18.179,19.74,0.811,-11.705,41.555,-10.908,-0.729,-0.685,"Freefall"],[7.191,119.459,19.442,19.363,0.755,-11.051,35.015,-11.57,-0.69,-0.724,"Freefall"],[7.228,119.052,20.602,18.922,0.72,-10.648,27.657,-11.942,-0.664,-0.748,"Freefall"],[7.262,118.709,21.401,18.514,0.664,-10.045,21.117,-12.454,-0.627,-0.779,"Freefall"],[7.297,118.388,21.982,18.088,0.587,-9.273,14.577,-13.038,-0.576,-0.817,"Freefall"],[7.331,118.06,22.376,17.586,0.566,-8.577,7.22,-13.507,-0.536,-0.844,"Freefall"],[7.367,117.778,22.494,17.133,0.538,-8.239,0.68,-13.715,-0.512,-0.859,"Freefall"],[7.402,117.509,22.394,16.673,0.517,-8.001,-5.86,-13.856,-0.5,-0.866,"Freefall"],[7.442,117.147,21.9,16.035,0.517,-7.903,-14.853,-13.912,-0.494,-0.869,"Freefall"],[7.478,116.883,21.283,15.572,0.517,-7.903,-21.393,-13.912,-0.494,-0.869,"Freefall"],[7.513,116.62,20.447,15.108,0.517,-7.903,-27.933,-13.912,-0.494,-0.869,"Freefall"],[7.552,116.293,19.096,14.527,0.51,-7.806,-36.108,-13.967,-0.488,-0.873,"Freefall"],[7.588,116.033,17.769,14.061,0.51,-7.806,-42.648,-13.967,-0.488,-0.873,"Freefall"],[7.622,115.74,16.017,13.537,0.51,-7.806,-50.005,-13.967,-0.488,-0.873,"Freefall"],[7.658,115.488,14.969,13.067,0.447,-7.295,1.197,-14.24,-0.451,-0.893,"Landed"],[7.693,115.267,15.125,12.582,0.377,-6.125,3.709,-14.78,-0.375,-0.927,"Running"],[7.734,115.031,16.822,11.959,0.328,-5.375,47.277,-15.07,-0.335,-0.942,"Freefall"],[7.769,114.846,18.441,11.388,0.28,-4.645,39.92,-15.311,-0.289,-0.957,"Freefall"],[7.804,114.704,19.65,10.874,0.252,-3.998,33.38,-15.492,-0.249,-0.969,"Freefall"],[7.839,114.576,20.64,10.356,0.23,-3.695,26.84,-15.567,-0.228,-0.974,"Freefall"],[7.873,114.44,21.493,9.772,0.223,-3.56,19.482,-15.599,-0.222,-0.975,"Freefall"],[7.908,114.324,22.02,9.251,0.21,-3.343,12.942,-15.647,-0.208,-0.978,"Freefall"],[7.943,114.219,22.328,8.728,0.182,-2.936,6.402,-15.728,-0.181,-0.984,"Freefall"],[7.978,114.117,22.415,8.137,0.161,-2.561,-0.955,-15.794,-0.16,-0.987,"Freefall"],[8.012,114.037,22.145,7.61,0.14,-2.271,-11.121,-15.838,-0.139,-0.99,"Landed"],[8.046,113.967,21.728,7.081,0.112,-1.937,-4.424,-15.882,-0.118,-0.993,"Running"],[8.081,113.91,21.74,6.551,0.098,-1.604,0.881,-15.919,-0.098,-0.995,"Running"],[8.118,113.856,21.759,5.953,0.07,-1.271,0.269,-15.949,-0.077,-0.997,"Running"],[8.153,113.82,21.764,5.355,0.042,-0.702,0.069,-15.984,-0.042,-0.999,"Running"],[8.187,113.803,21.765,4.822,0.021,-0.352,0.021,-15.996,-0.021,-1,"Running"],[8.221,113.797,21.766,4.288,-0.007,-0.007,0.006,-16,0,-1,"Running"],[8.256,113.806,21.766,3.688,-0.021,0.333,0.002,-15.997,0.021,-1,"Running"],[8.292,113.817,21.766,3.155,-0.021,0.335,0.001,-15.996,0.021,-1,"Running"],[8.331,113.831,22.629,2.489,-0.021,0.335,50.547,-15.996,0.021,-1,"Freefall"],[8.364,113.842,24.191,1.955,-0.021,0.335,44.007,-15.996,0.021,-1,"Freefall"],[8.399,113.854,25.688,1.355,-0.021,0.335,36.65,-15.996,0.021,-1,"Freefall"],[8.437,113.866,26.787,0.822,-0.021,0.335,30.11,-15.996,0.021,-1,"Freefall"],[8.473,113.878,27.763,0.222,-0.021,0.335,22.752,-15.996,0.021,-1,"Freefall"],[8.513,113.891,28.463,-0.377,-0.021,0.335,15.395,-15.996,0.021,-1,"Freefall"],[8.548,113.903,28.887,-0.977,-0.021,0.335,8.037,-15.996,0.021,-1,"Freefall"],[8.583,113.914,29.032,-1.511,-0.021,0.335,1.497,-15.996,0.021,-1,"Freefall"],[8.616,113.926,28.96,-2.044,-0.021,0.335,-5.043,-15.996,0.021,-1,"Freefall"],[8.651,113.935,28.617,-2.644,-0.007,0.224,-12.4,-15.998,0.014,-1,"Freefall"],[8.686,113.937,28.081,-3.177,0.007,0.001,-18.94,-16,0,-1,"Freefall"],[8.72,113.933,27.327,-3.71,0.014,-0.217,-25.48,-15.999,-0.014,-1,"Freefall"],[8.755,113.922,26.219,-4.31,0.021,-0.334,-32.838,-15.997,-0.021,-1,"Freefall"],[8.79,113.91,25.001,-4.843,0.028,-0.441,-39.378,-15.994,-0.028,-1,"Freefall"],[8.825,113.893,23.566,-5.376,0.035,-0.558,-45.918,-15.99,-0.035,-0.999,"Freefall"],[8.861,113.872,21.913,-5.909,0.042,-0.669,-52.458,-15.986,-0.042,-0.999,"Freefall"],[8.9,113.84,20.629,-6.575,0.056,-0.887,-0.419,-15.975,-0.056,-0.998,"Landed"],[8.937,113.804,20.588,-7.174,0.07,-1.004,-5.781,-15.968,-0.063,-0.998,"Running"],[8.97,113.761,21.562,-7.706,0.104,-1.533,49.73,-15.926,-0.098,-0.995,"Freefall"],[9.004,113.701,23.097,-8.236,0.126,-1.963,43.19,-15.879,-0.125,-0.992,"Freefall"],[9.038,113.623,24.563,-8.831,0.133,-2.116,35.832,-15.859,-0.132,-0.991,"Freefall"],[9.073,113.552,25.635,-9.359,0.133,-2.116,29.292,-15.859,-0.132,-0.991,"Freefall"],[9.11,113.481,26.489,-9.888,0.14,-2.185,22.752,-15.85,-0.139,-0.99,"Freefall"],[9.144,113.398,27.189,-10.482,0.14,-2.227,15.395,-15.844,-0.139,-0.99,"Freefall"],[9.179,113.324,27.579,-11.01,0.14,-2.227,8.855,-15.844,-0.139,-0.99,"Freefall"],[9.215,113.24,27.758,-11.604,0.14,-2.227,1.497,-15.844,-0.139,-0.99,"Freefall"],[9.249,113.166,27.685,-12.132,0.14,-2.227,-5.043,-15.844,-0.139,-0.99,"Freefall"],[9.284,113.082,27.343,-12.727,0.14,-2.227,-12.4,-15.844,-0.139,-0.99,"Freefall"],[9.323,112.998,26.725,-13.321,0.147,-2.322,-19.758,-15.831,-0.146,-0.989,"Freefall"],[9.358,112.92,25.943,-13.848,0.153,-2.337,-26.298,-15.828,-0.146,-0.989,"Freefall"],[9.393,112.839,24.944,-14.375,0.154,-2.448,-32.837,-15.812,-0.153,-0.988,"Freefall"],[9.429,112.747,23.56,-14.968,0.154,-2.448,-40.195,-15.812,-0.153,-0.988,"Freefall"],[9.466,112.653,21.899,-15.561,0.161,-2.557,-47.553,-15.794,-0.16,-0.987,"Freefall"],[9.501,112.566,20.191,-16.087,0.174,-2.667,-54.093,-15.776,-0.167,-0.986,"Freefall"],[9.539,112.449,17.75,-16.743,0.181,-2.886,-62.268,-15.738,-0.181,-0.984,"Freefall"],[9.575,112.353,15.552,-17.268,0.182,-2.888,-68.808,-15.737,-0.181,-0.984,"Landed"],[9.61,112.257,14.851,-17.793,0.182,-2.888,9.583,-15.737,-0.181,-0.984,"Landed"],[9.643,112.149,15.118,-18.383,0.175,-2.794,4.152,-15.754,-0.174,-0.985,"Running"],[9.678,112.061,15.192,-18.909,0.154,-2.559,1.161,-15.794,-0.16,-0.987,"Running"],[9.715,111.973,15.217,-19.502,0.133,-2.229,0.345,-15.844,-0.139,-0.99,"Running"],[9.75,111.905,15.217,-20.031,0.119,-2.005,-0.083,-15.874,-0.125,-0.992,"Running"],[9.785,111.836,15.221,-20.627,0.105,-1.786,0.146,-15.9,-0.111,-0.994,"Running"],[9.824,111.775,15.22,-21.224,0.091,-1.467,0.15,-15.933,-0.091,-0.996,"Running"],[9.859,111.728,15.218,-21.755,0.077,-1.345,0.175,-15.943,-0.084,-0.996,"Running"],[9.894,111.684,15.223,-22.354,0.063,-1.117,0.081,-15.961,-0.07,-0.998,"Running"],[9.927,111.654,15.225,-22.886,0.049,-0.797,0.025,-15.98,-0.049,-0.999,"Running"],[9.963,111.633,15.222,-23.419,0.035,-0.559,-0.809,-15.99,-0.035,-0.999,"Running"],[9.997,111.614,15.216,-24.019,0.021,-0.447,0.083,-15.994,-0.028,-1,"Running"],[10.033,111.606,15.216,-24.552,0.007,-0.128,-0.325,-15.999,-0.007,-1,"Running"],[10.069,111.606,15.22,-25.152,-0.014,0.205,0.176,-15.999,0.014,-1,"Running"],[10.104,111.615,15.224,-25.619,-0.035,0.43,0.074,-15.994,0.028,-1,"Running"],[10.143,111.643,15.216,-26.351,-0.049,0.765,0.298,-15.982,0.049,-0.999,"Running"],[10.177,111.669,15.217,-26.884,-0.049,0.782,-0.038,-15.981,0.049,-0.999,"Running"],[10.213,111.695,15.221,-27.417,-0.049,0.782,0.133,-15.981,0.049,-0.999,"Running"],[10.249,111.724,15.21,-28.016,-0.049,0.782,0.096,-15.981,0.049,-0.999,"Running"],[10.284,111.75,15.218,-28.549,-0.049,0.782,0.166,-15.981,0.049,-0.999,"Running"],[10.324,111.783,15.218,-29.215,-0.049,0.782,0.132,-15.981,0.049,-0.999,"Running"],[10.365,111.818,15.223,-29.88,-0.063,0.893,0.093,-15.975,0.056,-0.998,"Running"],[10.399,111.862,15.211,-30.479,-0.091,1.332,-0.803,-15.944,0.084,-0.996,"Running"],[10.436,111.912,15.217,-31.01,-0.112,1.656,0.281,-15.914,0.105,-0.995,"Running"],[10.471,111.981,15.218,-31.606,-0.126,1.988,-0.372,-15.876,0.125,-0.992,"Running"],[10.512,112.063,15.222,-32.2,-0.147,2.321,0.13,-15.831,0.146,-0.989,"Running"],[10.546,112.146,15.224,-32.727,-0.161,2.557,0.042,-15.794,0.16,-0.987,"Running"],[10.581,112.234,15.225,-33.253,-0.168,2.668,0.013,-15.776,0.167,-0.986,"Running"],[10.616,112.337,15.225,-33.844,-0.188,2.976,0.003,-15.721,0.187,-0.982,"Running"],[10.652,112.439,15.225,-34.368,-0.202,3.107,0.001,-15.695,0.194,-0.981,"Running"],[10.692,112.588,15.211,-35.086,-0.209,3.324,-0.243,-15.651,0.208,-0.978,"Running"],[10.727,112.703,15.219,-35.606,-0.223,3.543,0.233,-15.603,0.222,-0.975,"Running"],[10.763,112.823,15.218,-36.126,-0.23,3.648,0.21,-15.579,0.228,-0.974,"Running"],[10.796,112.961,15.224,-36.71,-0.237,3.76,0.075,-15.552,0.235,-0.972,"Running"],[10.832,113.087,15.225,-37.228,-0.244,3.855,0.023,-15.528,0.242,-0.97,"Running"],[10.868,113.216,15.212,-37.746,-0.251,3.871,-0.75,-15.525,0.242,-0.97,"Running"],[10.903,113.349,15.217,-38.262,-0.251,3.979,0.26,-15.497,0.249,-0.969,"Running"],[10.941,113.518,15.217,-38.907,-0.265,4.18,0.079,-15.444,0.262,-0.965,"Running"],[10.974,113.662,15.221,-39.421,-0.286,4.404,0.13,-15.382,0.276,-0.961,"Running"],[11.011,113.834,15.22,-39.995,-0.3,4.716,0.163,-15.289,0.296,-0.955,"Running"],[11.047,113.994,15.218,-40.504,-0.314,4.904,0.136,-15.23,0.309,-0.951,"Running"],[11.082,114.185,15.223,-41.073,-0.342,5.246,0.091,-15.115,0.329,-0.944,"Running"],[11.123,114.418,15.216,-41.697,-0.377,5.872,0.285,-14.883,0.368,-0.93,"Running"],[11.159,114.623,15.221,-42.19,-0.419,6.36,0.13,-14.681,0.4,-0.916,"Running"],[11.193,114.872,15.22,-42.735,-0.454,6.885,0.173,-14.443,0.432,-0.902,"Running"],[11.227,115.111,15.214,-43.212,-0.489,7.394,-1.552,-14.189,0.463,-0.886,"Running"],[11.261,115.367,15.217,-43.68,-0.524,7.883,0.299,-13.923,0.494,-0.869,"Running"],[11.295,115.639,15.222,-44.139,-0.565,8.364,0.117,-13.64,0.524,-0.852,"Running"],[11.332,115.966,15.22,-44.642,-0.607,9.016,0.145,-13.218,0.565,-0.825,"Running"],[11.368,116.319,15.224,-45.127,-0.656,9.657,0.057,-12.757,0.605,-0.797,"Running"],[11.403,116.649,15.21,-45.546,-0.684,10.023,0.051,-12.471,0.627,-0.779,"Running"],[11.442,117.037,15.219,-46.004,-0.726,10.529,0.221,-12.047,0.659,-0.752,"Running"],[11.475,117.394,16.914,-46.4,-0.768,10.916,48.095,-11.698,0.685,-0.729,"Freefall"],[11.511,117.813,18.565,-46.829,-0.795,11.337,40.737,-11.29,0.71,-0.705,"Freefall"],[11.546,118.197,19.8,-47.199,-0.824,11.681,34.197,-10.934,0.734,-0.679,"Freefall"],[11.58,118.591,20.817,-47.559,-0.838,11.886,27.657,-10.711,0.743,-0.669,"Freefall"],[11.615,119.039,21.701,-47.958,-0.845,11.965,20.3,-10.623,0.748,-0.664,"Freefall"],[11.651,119.438,22.255,-48.312,-0.845,11.965,13.76,-10.623,0.748,-0.664,"Freefall"],[11.687,119.886,22.618,-48.711,-0.845,11.965,6.402,-10.623,0.748,-0.664,"Freefall"],[11.721,120.285,22.709,-49.065,-0.845,11.965,-0.138,-10.623,0.748,-0.664,"Freefall"],[11.755,120.684,22.582,-49.419,-0.845,11.965,-6.678,-10.623,0.748,-0.664,"Freefall"],[11.789,121.132,22.178,-49.817,-0.845,11.965,-14.035,-10.623,0.748,-0.664,"Freefall"],[11.824,121.533,21.587,-50.17,-0.858,12.038,-20.575,-10.54,0.752,-0.659,"Freefall"],[11.86,121.938,20.779,-50.516,-0.873,12.229,-27.115,-10.317,0.766,-0.643,"Freefall"],[11.894,122.401,19.609,-50.898,-0.893,12.399,-34.473,-10.113,0.775,-0.632,"Freefall"],[11.928,122.819,18.337,-51.229,-0.921,12.669,-41.013,-9.772,0.792,-0.61,"Freefall"],[11.964,123.246,16.847,-51.549,-0.942,12.853,-47.553,-9.529,0.805,-0.593,"Freefall"],[11.998,123.732,15.022,-51.9,-0.963,13.064,-28.229,-9.238,0.817,-0.576,"Landed"],[12.034,124.226,15.088,-52.24,-0.984,13.256,4.838,-8.96,0.829,-0.559,"Running"],[12.07,124.673,15.182,-52.533,-0.998,13.44,1.671,-8.681,0.841,-0.542,"Running"],[12.103,125.124,15.213,-52.817,-1.019,13.619,0.506,-8.398,0.852,-0.524,"Running"],[12.143,125.694,15.223,-53.163,-1.04,13.742,0.111,-8.195,0.859,-0.512,"Running"],[12.177,126.154,15.225,-53.433,-1.047,13.8,0.033,-8.097,0.863,-0.506,"Running"],[12.215,126.673,15.214,-53.732,-1.061,13.904,0.197,-7.917,0.869,-0.494,"Running"],[12.25,127.139,15.221,-53.993,-1.061,13.967,0.16,-7.806,0.873,-0.488,"Running"],[12.284,127.663,15.219,-54.286,-1.061,13.967,0.17,-7.806,0.873,-0.488,"Running"],[12.323,128.186,15.224,-54.578,-1.061,13.967,0.066,-7.806,0.873,-0.488,"Running"],[12.357,128.652,15.225,-54.839,-1.061,13.967,0.02,-7.806,0.873,-0.488,"Running"],[12.392,129.118,15.212,-55.099,-1.061,13.967,0.209,-7.806,0.873,-0.488,"Running"],[12.429,129.641,15.219,-55.391,-1.061,13.967,0.142,-7.806,0.873,-0.488,"Running"],[12.464,130.107,15.217,-55.652,-1.061,13.967,0.146,-7.806,0.873,-0.488,"Running"],[12.499,130.631,15.222,-55.944,-1.061,13.967,0.115,-7.806,0.873,-0.488,"Running"],[12.533,131.095,15.224,-56.206,-1.054,13.913,0.041,-7.901,0.869,-0.494,"Running"],[12.574,131.675,15.216,-56.535,-1.054,13.912,0.09,-7.903,0.869,-0.494,"Running"],[12.608,132.139,15.222,-56.799,-1.054,13.912,0.137,-7.903,0.869,-0.494,"Running"],[12.643,132.658,15.219,-57.099,-1.033,13.801,0.102,-8.096,0.863,-0.506,"Running"],[12.679,133.115,15.218,-57.374,-1.019,13.639,0.217,-8.365,0.852,-0.524,"Running"],[12.714,133.625,15.217,-57.691,-1.005,13.518,0.054,-8.56,0.844,-0.536,"Running"],[12.749,134.072,15.222,-57.981,-0.984,13.336,0.118,-8.84,0.833,-0.553,"Running"],[12.784,134.515,15.211,-58.278,-0.97,13.226,-0.714,-9.004,0.825,-0.565,"Running"],[12.818,134.953,15.217,-58.582,-0.949,13.099,0.268,-9.188,0.817,-0.576,"Running"],[12.852,135.44,15.217,-58.933,-0.935,12.888,0.091,-9.481,0.805,-0.593,"Running"],[12.887,135.869,15.217,-59.25,-0.929,12.878,-0.031,-9.495,0.805,-0.593,"Running"],[12.921,136.295,15.222,-59.571,-0.922,12.745,0.133,-9.673,0.797,-0.605,"Running"],[12.955,136.717,15.224,-59.897,-0.894,12.547,0.043,-9.929,0.784,-0.621,"Running"],[12.991,137.183,15.225,-60.275,-0.873,12.33,0.011,-10.196,0.771,-0.637,"Running"],[13.027,137.638,15.213,-60.666,-0.852,12.041,0.279,-10.537,0.752,-0.659,"Running"],[13.063,138.037,15.208,-61.02,-0.831,11.894,-0.575,-10.702,0.743,-0.669,"Running"],[13.098,138.429,15.202,-61.382,-0.817,11.692,0.353,-10.922,0.729,-0.685,"Running"],[13.136,138.909,15.212,-61.845,-0.782,11.365,0.164,-11.262,0.71,-0.705,"Running"],[13.171,139.283,15.407,-62.224,-0.775,11.196,53,-11.43,0.7,-0.714,"Jumping"],[13.208,139.701,17.241,-62.655,-0.761,11.115,45.642,-11.509,0.695,-0.719,"Freefall"],[13.242,140.066,18.64,-63.043,-0.747,10.902,39.102,-11.711,0.679,-0.734,"Freefall"],[13.276,140.471,19.953,-63.486,-0.726,10.708,31.745,-11.889,0.669,-0.743,"Freefall"],[13.311,140.778,20.784,-63.837,-0.705,10.408,26.022,-12.152,0.648,-0.762,"Freefall"],[13.351,141.205,21.681,-64.349,-0.684,10.117,17.847,-12.395,0.632,-0.775,"Freefall"],[13.385,141.582,22.197,-64.816,-0.677,10.026,10.49,-12.469,0.627,-0.779,"Freefall"],[13.421,141.958,22.437,-65.284,-0.677,10.026,3.132,-12.469,0.627,-0.779,"Freefall"],[13.457,142.292,22.419,-65.7,-0.677,10.026,-3.408,-12.469,0.627,-0.779,"Freefall"],[13.492,142.627,22.182,-66.115,-0.677,10.026,-9.948,-12.469,0.627,-0.779,"Freefall"],[13.526,143.003,21.656,-66.583,-0.677,10.026,-17.305,-12.469,0.627,-0.779,"Freefall"],[13.561,143.337,20.957,-66.998,-0.677,10.026,-23.845,-12.469,0.627,-0.779,"Freefall"],[13.595,143.671,20.039,-67.414,-0.677,10.026,-30.385,-12.469,0.627,-0.779,"Freefall"],[13.629,144.005,18.904,-67.83,-0.67,9.951,-36.925,-12.529,0.621,-0.784,"Freefall"],[13.663,144.333,17.55,-68.251,-0.649,9.712,-43.465,-12.715,0.605,-0.797,"Freefall"],[13.696,144.687,15.767,-68.735,-0.587,9.162,-50.823,-13.117,0.571,-0.821,"Landed"],[13.734,144.97,14.959,-69.187,-0.489,7.933,4.632,-13.893,0.488,-0.873,"Landed"],[13.77,145.239,15.142,-69.723,-0.412,6.643,2.963,-14.555,0.413,-0.911,"Running"],[13.804,145.44,15.199,-70.217,-0.321,5.444,0.895,-15.044,0.335,-0.942,"Running"],[13.838,145.593,15.216,-70.727,-0.223,4.008,0.331,-15.489,0.242,-0.97,"Running"],[13.871,145.701,15.218,-71.249,-0.147,2.695,-0.681,-15.77,0.16,-0.987,"Running"],[13.908,145.773,15.213,-71.845,-0.063,1.289,-0.079,-15.947,0.077,-0.997,"Running"],[13.942,145.793,15.219,-72.377,0.007,0.142,0.181,-15.999,0.007,-1,"Running"],[13.976,145.781,15.218,-72.977,0.056,-0.648,0.089,-15.987,-0.042,-0.999,"Running"],[14.015,145.743,15.222,-73.509,0.112,-1.506,0.118,-15.929,-0.098,-0.995,"Running"],[14.055,145.659,15.221,-74.17,0.175,-2.496,0.144,-15.804,-0.16,-0.987,"Running"],[14.09,145.54,15.218,-74.758,0.244,-3.624,0.065,-15.584,-0.228,-0.974,"Running"],[14.13,145.377,15.223,-75.336,0.335,-4.851,0.087,-15.246,-0.309,-0.951,"Running"],[14.164,145.193,15.219,-75.836,0.398,-6.002,0.015,-14.831,-0.381,-0.925,"Running"],[14.206,144.926,15.212,-76.447,0.447,-6.666,-0.012,-14.545,-0.419,-0.908,"Running"],[14.241,144.66,15.207,-76.985,0.489,-7.387,0.222,-14.192,-0.463,-0.886,"Running"],[14.282,144.339,15.214,-77.569,0.517,-7.889,0.298,-13.92,-0.494,-0.869,"Running"],[14.317,144.071,15.218,-78.03,0.552,-8.246,-0.645,-13.711,-0.518,-0.855,"Running"],[14.351,143.75,16.677,-78.537,0.586,-8.837,48.095,-13.338,-0.553,-0.833,"Freefall"],[14.388,143.452,18.157,-78.979,0.6,-9.005,41.555,-13.225,-0.565,-0.825,"Freefall"],[14.429,143.072,19.702,-79.527,0.621,-9.221,33.38,-13.076,-0.576,-0.817,"Freefall"],[14.463,142.759,20.692,-79.958,0.649,-9.546,26.84,-12.84,-0.599,-0.801,"Freefall"],[14.497,142.389,21.545,-80.431,0.691,-10.097,19.482,-12.411,-0.632,-0.775,"Freefall"],[14.534,142.044,22.072,-80.838,0.726,-10.502,12.942,-12.07,-0.659,-0.752,"Freefall"],[14.568,141.645,22.404,-81.285,0.733,-10.705,5.585,-11.891,-0.669,-0.743,"Freefall"],[14.603,141.331,22.471,-81.631,0.754,-10.839,-0.138,-11.77,-0.679,-0.734,"Freefall"],[14.642,140.827,22.24,-82.164,0.761,-11.034,-9.13,-11.587,-0.69,-0.724,"Freefall"],[14.677,140.459,21.813,-82.55,0.761,-11.034,-15.67,-11.587,-0.69,-0.724,"Freefall"],[14.713,140.091,21.168,-82.936,0.761,-11.034,-22.21,-11.587,-0.69,-0.724,"Freefall"],[14.748,139.724,20.305,-83.322,0.761,-11.034,-28.75,-11.587,-0.69,-0.724,"Freefall"],[14.782,139.31,19.074,-83.757,0.768,-11.034,-36.108,-11.587,-0.69,-0.724,"Freefall"],[14.818,138.939,17.748,-84.14,0.789,-11.24,-42.648,-11.387,-0.705,-0.71,"Freefall"],[14.852,138.507,15.995,-84.556,0.83,-11.724,-50.005,-10.888,-0.734,-0.679,"Freefall"],[14.886,138.11,14.953,-84.912,0.866,-12.09,1.64,-10.48,-0.757,-0.653,"Landed"],[14.921,137.698,15.119,-85.251,0.915,-12.509,3.914,-9.977,-0.784,-0.621,"Running"],[14.956,137.272,15.193,-85.572,0.942,-12.873,1.184,-9.502,-0.805,-0.593,"Running"],[14.99,136.783,15.216,-85.92,0.963,-13.137,0.318,-9.134,-0.821,-0.571,"Running"],[15.027,136.344,15.222,-86.222,0.977,-13.241,0.126,-8.982,-0.829,-0.559,"Running"],[15.062,135.845,15.221,-86.555,0.991,-13.379,0.161,-8.775,-0.837,-0.548,"Running"],[15.098,135.396,15.219,-86.843,1.019,-13.546,0.085,-8.515,-0.848,-0.53,"Running"],[15.137,134.825,15.217,-87.187,1.047,-13.799,0.056,-8.099,-0.863,-0.506,"Running"],[15.17,134.361,15.221,-87.45,1.061,-13.964,0.14,-7.811,-0.873,-0.488,"Running"],[15.207,133.833,15.219,-87.736,1.089,-14.126,0.153,-7.514,-0.883,-0.469,"Running"],[15.24,133.358,15.218,-87.978,1.11,-14.324,0.141,-7.129,-0.896,-0.445,"Running"],[15.274,132.878,15.217,-88.21,1.138,-14.474,-0.341,-6.819,-0.905,-0.426,"Running"],[15.31,132.333,15.216,-88.461,1.152,-14.57,0.21,-6.612,-0.911,-0.413,"Running"],[15.345,131.845,15.217,-88.675,1.166,-14.662,0.259,-6.406,-0.916,-0.4,"Running"],[15.381,131.292,16.714,-88.909,1.187,-14.791,48.912,-6.101,-0.925,-0.381,"Freefall"],[15.415,130.798,18.221,-89.109,1.187,-14.835,42.372,-5.994,-0.927,-0.375,"Freefall"],[15.449,130.303,19.511,-89.309,1.187,-14.835,35.832,-5.994,-0.927,-0.375,"Freefall"],[15.484,129.808,20.583,-89.506,1.201,-14.902,29.292,-5.825,-0.932,-0.362,"Freefall"],[15.519,129.248,21.528,-89.723,1.201,-14.917,21.935,-5.786,-0.932,-0.362,"Freefall"],[15.553,128.75,22.137,-89.913,1.208,-14.957,15.395,-5.682,-0.935,-0.355,"Freefall"],[15.588,128.251,22.527,-90.103,1.208,-14.957,8.855,-5.682,-0.935,-0.355,"Freefall"],[15.623,127.69,22.706,-90.314,1.215,-14.996,1.497,-5.579,-0.937,-0.349,"Freefall"],[15.658,127.19,22.633,-90.5,1.222,-14.997,-5.043,-5.577,-0.937,-0.349,"Freefall"],[15.692,126.689,22.343,-90.683,1.229,-15.035,-11.583,-5.472,-0.94,-0.342,"Freefall"],[15.728,126.123,21.755,-90.882,1.236,-15.11,-18.94,-5.263,-0.944,-0.329,"Freefall"],[15.77,125.491,20.778,-91.095,1.27,-15.245,-27.115,-4.856,-0.953,-0.302,"Freefall"],[15.81,124.851,19.461,-91.28,1.326,-15.464,-35.29,-4.106,-0.967,-0.255,"Freefall"],[15.844,124.332,18.162,-91.403,1.361,-15.623,-41.83,-3.453,-0.977,-0.215,"Freefall"],[15.879,123.808,16.645,-91.504,1.41,-15.766,-48.37,-2.722,-0.986,-0.167,"Freefall"],[15.914,123.281,15.188,-91.582,1.452,-15.867,-13.756,-2.055,-0.992,-0.125,"Landed"],[15.949,122.684,15.284,-91.642,1.508,-15.95,3.631,-1.262,-0.997,-0.077,"Running"],[15.983,122.151,15.354,-91.669,1.557,-15.992,1.204,-0.501,-1,-0.028,"Running"],[16.019,121.551,15.377,-91.673,1.585,-16,0.31,0.094,-1,0.007,"Running"],[16.054,121.018,15.382,-91.664,1.606,-15.994,0.092,0.425,-1,0.028,"Running"],[16.09,120.419,15.384,-91.64,1.62,-15.982,0.023,0.766,-0.999,0.049,"Running"],[16.129,119.82,15.384,-91.605,1.648,-15.964,0.006,1.073,-0.998,0.07,"Running"],[16.164,119.288,15.385,-91.559,1.682,-15.917,0.002,1.623,-0.995,0.105,"Running"],[16.199,118.693,15.385,-91.487,1.71,-15.86,0,2.112,-0.991,0.132,"Running"],[16.234,118.165,15.385,-91.409,1.738,-15.802,0,2.51,-0.987,0.16,"Running"],[16.269,117.641,15.385,-91.312,1.78,-15.669,0,3.236,-0.978,0.208,"Running"],[16.303,117.055,17.249,-91.181,1.815,-15.553,46.46,3.757,-0.972,0.235,"Freefall"],[16.339,116.474,18.838,-91.031,1.829,-15.469,39.102,4.087,-0.967,0.255,"Freefall"],[16.373,115.959,20.019,-90.895,1.836,-15.469,32.562,4.087,-0.967,0.255,"Freefall"],[16.407,115.444,20.982,-90.755,1.836,-15.44,26.022,4.195,-0.965,0.262,"Freefall"],[16.442,114.929,21.727,-90.615,1.836,-15.44,19.482,4.195,-0.965,0.262,"Freefall"],[16.476,114.35,22.304,-90.458,1.836,-15.44,12.125,4.195,-0.965,0.262,"Freefall"],[16.512,113.836,22.586,-90.318,1.836,-15.44,5.585,4.195,-0.965,0.262,"Freefall"],[16.546,113.321,22.649,-90.178,1.836,-15.44,-0.955,4.195,-0.965,0.262,"Freefall"],[16.581,112.742,22.46,-90.021,1.836,-15.44,-8.313,4.195,-0.965,0.262,"Freefall"],[16.616,112.228,22.06,-89.881,1.836,-15.44,-14.853,4.195,-0.965,0.262,"Freefall"],[16.651,111.712,21.443,-89.743,1.829,-15.469,-21.393,4.088,-0.967,0.255,"Freefall"],[16.686,111.132,20.487,-89.59,1.829,-15.469,-28.75,4.087,-0.967,0.255,"Freefall"],[16.72,110.616,19.406,-89.455,1.815,-15.497,-35.29,3.981,-0.969,0.249,"Freefall"],[16.754,110.099,18.107,-89.326,1.808,-15.525,-41.83,3.871,-0.97,0.242,"Freefall"],[16.79,109.58,16.59,-89.204,1.794,-15.601,-48.37,3.551,-0.975,0.222,"Landed"],[16.825,108.994,16.039,-89.073,1.787,-15.627,4.369,3.437,-0.977,0.215,"Landed"],[16.86,108.408,16.155,-88.946,1.78,-15.65,1.783,3.327,-0.978,0.208,"Running"],[16.895,107.886,16.188,-88.835,1.78,-15.65,0.541,3.327,-0.978,0.208,"Running"],[16.935,107.299,16.198,-88.711,1.78,-15.65,0.138,3.327,-0.978,0.208,"Running"],[16.976,106.647,16.201,-88.572,1.78,-15.65,0.03,3.327,-0.978,0.208,"Running"],[17.011,106.06,16.201,-88.447,1.78,-15.65,0.008,3.327,-0.978,0.208,"Running"],[17.046,105.539,17.872,-88.336,1.78,-15.65,47.277,3.327,-0.978,0.208,"Freefall"],[17.081,105.017,19.326,-88.225,1.78,-15.65,40.737,3.327,-0.978,0.208,"Freefall"],[17.116,104.43,20.7,-88.101,1.773,-15.67,33.38,3.233,-0.98,0.201,"Freefall"],[17.151,103.907,21.69,-87.997,1.759,-15.715,26.84,3.005,-0.982,0.187,"Freefall"],[17.185,103.316,22.543,-87.892,1.732,-15.791,19.482,2.575,-0.987,0.16,"Freefall"],[17.218,102.789,23.07,-87.811,1.717,-15.828,12.942,2.339,-0.989,0.146,"Freefall"],[17.255,102.261,23.379,-87.737,1.703,-15.859,6.402,2.122,-0.991,0.132,"Freefall"],[17.295,101.6,23.458,-87.649,1.703,-15.859,-1.773,2.116,-0.991,0.132,"Freefall"],[17.332,101.005,23.239,-87.569,1.703,-15.859,-9.13,2.116,-0.991,0.132,"Freefall"],[17.373,100.345,22.671,-87.481,1.703,-15.859,-17.305,2.116,-0.991,0.132,"Freefall"],[17.413,99.684,21.762,-87.393,1.703,-15.859,-25.48,2.116,-0.991,0.132,"Freefall"],[17.448,99.155,20.79,-87.322,1.703,-15.859,-32.02,2.116,-0.991,0.132,"Freefall"],[17.483,98.627,19.601,-87.252,1.703,-15.859,-38.56,2.116,-0.991,0.132,"Freefall"],[17.52,98.032,18.001,-87.172,1.703,-15.859,-45.918,2.116,-0.991,0.132,"Freefall"],[17.555,97.503,16.348,-87.102,1.703,-15.859,-52.458,2.116,-0.991,0.132,"Freefall"],[17.59,96.908,14.995,-87.022,1.71,-15.859,0.015,2.116,-0.991,0.132,"Landed"],[17.63,96.315,15.144,-86.933,1.745,-15.784,2.975,2.619,-0.986,0.167,"Running"],[17.665,95.726,15.203,-86.821,1.794,-15.656,0.856,3.299,-0.978,0.208,"Running"],[17.699,95.209,15.219,-86.69,1.864,-15.365,0.261,4.459,-0.959,0.282,"Running"],[17.733,94.703,15.219,-86.522,1.934,-15.045,0.202,5.444,-0.94,0.342,"Running"],[17.767,94.207,15.216,-86.326,1.969,-14.76,-0.158,6.176,-0.922,0.388,"Running"],[17.804,93.657,15.221,-86.087,2.004,-14.579,0.142,6.592,-0.911,0.413,"Running"],[17.846,93.055,15.221,-85.8,2.039,-14.297,0.154,7.183,-0.893,0.451,"Running"],[17.887,92.464,15.224,-85.492,2.066,-14.128,0.039,7.509,-0.883,0.469,"Running"],[17.922,91.997,15.211,-85.233,2.094,-13.881,0.059,7.958,-0.866,0.5,"Running"],[17.957,91.482,15.217,-84.925,2.136,-13.581,-0.683,8.459,-0.848,0.53,"Running"],[17.992,91.036,15.214,-84.633,2.185,-13.193,-0.251,9.052,-0.821,0.571,"Running"],[18.026,90.553,15.221,-84.278,2.241,-12.631,0.168,9.82,-0.788,0.616,"Running"],[18.061,90.139,15.87,-83.941,2.304,-12.342,51.365,10.182,-0.752,0.659,"Jumping"],[18.096,89.748,17.46,-83.579,2.352,-11.541,44.825,11.082,-0.719,0.695,"Freefall"],[18.136,89.279,19.14,-83.105,2.38,-11.126,36.65,11.498,-0.695,0.719,"Freefall"],[18.172,88.916,20.239,-82.715,2.408,-10.739,30.11,11.861,-0.669,0.743,"Freefall"],[18.206,88.562,21.12,-82.316,2.422,-10.544,23.57,12.035,-0.659,0.752,"Freefall"],[18.241,88.166,21.851,-81.864,2.423,-10.539,16.212,12.039,-0.659,0.752,"Freefall"],[18.274,87.815,22.269,-81.463,2.423,-10.539,9.672,12.039,-0.659,0.752,"Freefall"],[18.312,87.42,22.478,-81.012,2.423,-10.539,2.315,12.039,-0.659,0.752,"Freefall"],[18.346,87.069,22.433,-80.61,2.436,-10.486,-4.225,12.084,-0.653,0.757,"Freefall"],[18.381,86.68,22.121,-80.153,2.443,-10.297,-11.583,12.247,-0.643,0.766,"Freefall"],[18.42,86.295,21.533,-79.693,2.45,-10.211,-18.94,12.318,-0.637,0.771,"Freefall"],[18.456,85.915,20.67,-79.229,2.464,-10.039,-26.298,12.459,-0.627,0.779,"Freefall"],[18.49,85.582,19.67,-78.812,2.478,-9.939,-32.838,12.539,-0.621,0.784,"Freefall"],[18.524,85.258,18.453,-78.388,2.506,-9.59,-39.378,12.807,-0.599,0.801,"Freefall"],[18.558,84.946,17.018,-77.956,2.534,-9.236,-45.918,13.065,-0.576,0.817,"Freefall"],[18.595,84.612,15.143,-77.458,2.59,-8.604,-53.275,13.49,-0.536,0.844,"Landed"],[18.63,84.339,15.047,-76.999,2.639,-7.946,5.396,13.887,-0.494,0.869,"Running"],[18.664,84.054,15.173,-76.471,2.667,-7.429,1.98,14.171,-0.463,0.886,"Running"],[18.7,83.819,15.207,-75.993,2.716,-6.793,0.531,14.486,-0.419,0.908,"Running"],[18.735,83.603,15.22,-75.505,2.751,-6.247,0.228,14.73,-0.388,0.922,"Running"],[18.769,83.377,15.219,-74.949,2.772,-5.905,0.124,14.87,-0.368,0.93,"Running"],[18.804,83.187,15.223,-74.451,2.793,-5.583,0.092,14.994,-0.349,0.937,"Running"],[18.839,83.006,15.21,-73.949,2.8,-5.368,0.102,15.073,-0.335,0.942,"Running"],[18.874,82.806,15.218,-73.384,2.806,-5.277,0.094,15.105,-0.329,0.944,"Running"],[18.907,82.63,16.889,-72.88,2.813,-5.262,47.277,15.11,-0.329,0.944,"Freefall"],[18.942,82.462,18.343,-72.374,2.834,-4.884,40.737,15.236,-0.302,0.953,"Freefall"],[18.977,82.288,19.717,-71.8,2.869,-4.428,33.38,15.375,-0.276,0.961,"Freefall"],[19.012,82.148,20.707,-71.285,2.897,-4.01,26.84,15.489,-0.249,0.969,"Freefall"],[19.045,82.028,21.479,-70.766,2.952,-3.145,20.3,15.687,-0.194,0.981,"Freefall"],[19.081,81.935,22.033,-70.241,2.981,-2.601,13.76,15.787,-0.16,0.987,"Freefall"],[19.117,81.845,22.396,-69.647,3.016,-2.231,6.402,15.844,-0.139,0.99,"Freefall"],[19.151,81.774,22.483,-69.052,3.043,-1.69,-0.955,15.91,-0.105,0.995,"Freefall"],[19.192,81.723,22.163,-68.454,3.072,-1.16,-11.938,15.958,-0.07,0.998,"Landed"],[19.226,81.692,21.643,-67.922,3.107,-0.684,-18.478,15.985,-0.042,0.999,"Running"],[19.261,81.68,21.339,-67.322,-3.135,-0.032,1.828,16,0,1,"Running"],[19.304,81.691,21.397,-66.655,-3.107,0.444,0.748,15.994,0.028,1,"Running"],[19.339,81.717,21.411,-66.056,-3.086,0.876,0.195,15.976,0.056,0.998,"Running"],[19.374,81.746,21.414,-65.523,-3.086,0.893,0.058,15.975,0.056,0.998,"Running"],[19.408,81.776,21.415,-64.991,-3.086,0.893,0.017,15.975,0.056,0.998,"Running"],[19.443,81.806,21.416,-64.458,-3.086,0.893,0.005,15.975,0.056,0.998,"Running"],[19.478,81.84,21.416,-63.859,-3.086,0.893,0.001,15.975,0.056,0.998,"Running"],[19.512,81.869,21.416,-63.326,-3.1,0.797,0,15.98,0.049,0.999,"Running"],[19.548,81.886,21.416,-62.727,3.142,0.242,0,15.998,0.014,1,"Running"],[19.589,81.873,21.416,-62.06,3.093,-0.651,0,15.987,-0.042,0.999,"Running"],[19.623,81.843,22.289,-61.528,3.072,-0.954,51.365,15.971,-0.07,0.998,"Jumping"],[19.658,81.806,23.878,-60.996,3.072,-1.116,44.825,15.961,-0.07,0.998,"Freefall"],[19.691,81.767,25.25,-60.464,3.065,-1.227,38.285,15.953,-0.077,0.997,"Freefall"],[19.727,81.726,26.404,-59.932,3.065,-1.228,31.745,15.953,-0.077,0.997,"Freefall"],[19.762,81.68,27.441,-59.334,3.065,-1.228,24.387,15.953,-0.077,0.997,"Freefall"],[19.797,81.639,28.131,-58.802,3.065,-1.228,17.847,15.953,-0.077,0.997,"Freefall"],[19.833,81.593,28.647,-58.204,3.065,-1.228,10.49,15.953,-0.077,0.997,"Freefall"],[19.867,81.552,28.874,-57.672,3.065,-1.228,3.95,15.953,-0.077,0.997,"Freefall"],[19.903,81.512,28.883,-57.14,3.065,-1.228,-2.59,15.953,-0.077,0.997,"Freefall"],[19.941,81.46,28.588,-56.476,3.065,-1.228,-10.765,15.953,-0.077,0.997,"Freefall"],[19.975,81.42,28.106,-55.944,3.065,-1.228,-17.305,15.953,-0.077,0.997,"Freefall"],[20.011,81.374,27.304,-55.346,3.065,-1.228,-24.663,15.953,-0.077,0.997,"Freefall"],[20.047,81.328,26.226,-54.747,3.065,-1.228,-32.02,15.953,-0.077,0.997,"Freefall"],[20.088,81.276,24.705,-54.083,3.065,-1.228,-40.195,15.953,-0.077,0.997,"Freefall"],[20.123,81.241,23.437,-53.617,3.065,-1.228,-45.918,15.953,-0.077,0.997,"Freefall"],[20.157,81.195,21.562,-53.019,3.065,-1.228,-53.275,15.953,-0.077,0.997,"Freefall"],[20.191,81.154,20.265,-52.487,3.065,-1.228,-3.025,15.953,-0.077,0.997,"Landed"],[20.226,81.108,20.257,-51.889,3.065,-1.228,0,15.953,-0.077,0.997,"Landed"],[20.262,81.067,19.994,-51.357,3.065,-1.228,-10.969,15.953,-0.077,0.997,"Running"],[20.296,81.026,20.907,-50.826,3.065,-1.228,49.73,15.953,-0.077,0.997,"Freefall"],[20.331,80.98,22.619,-50.227,3.065,-1.228,42.372,15.953,-0.077,0.997,"Freefall"],[20.365,80.939,23.908,-49.696,3.065,-1.228,35.832,15.953,-0.077,0.997,"Freefall"],[20.4,80.898,24.98,-49.164,3.065,-1.228,29.292,15.953,-0.077,0.997,"Freefall"],[20.435,80.857,25.834,-48.632,3.065,-1.228,22.752,15.953,-0.077,0.997,"Freefall"],[20.477,80.806,26.595,-47.967,3.065,-1.228,14.577,15.953,-0.077,0.997,"Freefall"],[20.513,80.76,26.988,-47.369,3.065,-1.228,7.22,15.953,-0.077,0.997,"Freefall"],[20.546,80.713,27.105,-46.771,3.058,-1.323,-0.138,15.945,-0.084,0.996,"Freefall"],[20.584,80.667,26.978,-46.24,3.051,-1.449,-6.678,15.934,-0.091,0.996,"Freefall"],[20.623,80.601,26.513,-45.576,3.037,-1.67,-14.853,15.913,-0.105,0.995,"Freefall"],[20.657,80.542,25.895,-45.046,3.023,-1.879,-21.393,15.889,-0.118,0.993,"Freefall"],[20.692,80.472,25.059,-44.517,2.988,-2.289,-27.933,15.835,-0.146,0.989,"Freefall"],[20.727,80.374,23.858,-43.926,2.954,-2.866,-35.29,15.741,-0.181,0.984,"Freefall"],[20.763,80.268,22.56,-43.403,2.912,-3.393,-41.83,15.636,-0.215,0.977,"Freefall"],[20.798,80.142,21.043,-42.885,2.87,-4.104,-48.37,15.464,-0.262,0.965,"Freefall"],[20.832,79.991,19.308,-42.373,2.821,-4.861,-54.91,15.243,-0.309,0.951,"Freefall"],[20.873,79.771,16.832,-41.744,2.772,-5.599,-63.085,14.988,-0.355,0.935,"Freefall"],[20.907,79.569,14.961,-41.251,2.709,-6.454,-17.253,14.64,-0.407,0.914,"Landed"],[20.949,79.244,15.125,-40.593,2.639,-7.493,3.767,14.137,-0.469,0.883,"Running"],[20.989,78.913,15.202,-40.015,2.59,-8.259,0.903,13.704,-0.518,0.855,"Running"],[21.026,78.59,15.219,-39.51,2.541,-8.919,0.128,13.283,-0.559,0.829,"Running"],[21.062,78.282,15.223,-39.074,2.499,-9.471,0.092,12.895,-0.593,0.805,"Running"],[21.097,77.958,15.21,-38.65,2.457,-9.982,0.178,12.504,-0.627,0.779,"Running"],[21.131,77.613,15.219,-38.244,2.395,-10.662,0.231,11.929,-0.669,0.743,"Running"],[21.165,77.201,15.218,-37.808,2.353,-11.18,-0.378,11.446,-0.7,0.714,"Running"],[21.2,76.816,15.22,-37.438,2.304,-11.789,0.161,10.817,-0.738,0.674,"Running"],[21.234,76.414,15.224,-37.089,2.248,-12.293,0.071,10.241,-0.771,0.637,"Running"],[21.268,75.938,15.211,-36.722,2.192,-12.867,0.205,9.51,-0.805,0.593,"Running"],[21.302,75.504,16.882,-36.414,2.158,-13.199,47.277,9.044,-0.825,0.565,"Freefall"],[21.338,75.057,18.335,-36.122,2.123,-13.54,40.737,8.524,-0.848,0.53,"Freefall"],[21.372,74.6,19.571,-35.847,2.088,-13.831,34.197,8.043,-0.866,0.5,"Freefall"],[21.408,74.075,20.7,-35.558,2.046,-14.125,26.84,7.516,-0.883,0.469,"Freefall"],[21.448,73.478,21.631,-35.261,2.011,-14.422,18.665,6.928,-0.902,0.432,"Freefall"],[21.482,72.993,22.13,-35.038,1.997,-14.568,12.125,6.615,-0.911,0.413,"Freefall"],[21.52,72.444,22.432,-34.796,1.956,-14.705,4.767,6.305,-0.919,0.394,"Freefall"],[21.553,71.947,22.468,-34.603,1.913,-15.025,-1.773,5.499,-0.94,0.342,"Freefall"],[21.589,71.38,22.248,-34.408,1.878,-15.207,-9.13,4.974,-0.951,0.309,"Freefall"],[21.622,70.87,21.821,-34.251,1.844,-15.37,-15.67,4.443,-0.961,0.276,"Freefall"],[21.657,70.354,21.176,-34.117,1.802,-15.546,-22.21,3.784,-0.972,0.235,"Freefall"],[21.691,69.834,20.313,-33.998,1.794,-15.602,-28.75,3.545,-0.975,0.222,"Freefall"],[21.726,69.314,19.232,-33.879,1.794,-15.602,-35.29,3.545,-0.975,0.222,"Freefall"],[21.76,68.729,17.756,-33.748,1.787,-15.626,-42.648,3.438,-0.977,0.215,"Freefall"],[21.795,68.208,16.211,-33.633,1.787,-15.627,-49.188,3.436,-0.977,0.215,"Freefall"],[21.832,67.621,14.958,-33.507,1.78,-15.65,1.469,3.327,-0.978,0.208,"Landed"],[21.872,66.969,15.147,-33.368,1.78,-15.65,2.98,3.327,-0.978,0.208,"Running"],[21.908,66.447,15.202,-33.257,1.78,-15.65,0.92,3.327,-0.978,0.208,"Running"],[21.944,65.926,15.218,-33.146,1.78,-15.65,0.274,3.327,-0.978,0.208,"Running"],[21.98,65.339,15.218,-33.021,1.78,-15.65,0.133,3.327,-0.978,0.208,"Running"],[22.018,64.687,15.217,-32.883,1.78,-15.65,0.073,3.327,-0.978,0.208,"Running"],[22.054,64.165,15.221,-32.772,1.78,-15.65,0.131,3.327,-0.978,0.208,"Running"],[22.094,63.513,15.22,-32.633,1.78,-15.65,0.165,3.327,-0.978,0.208,"Running"],[22.13,62.991,15.219,-32.523,1.766,-15.672,0.116,3.223,-0.98,0.201,"Running"],[22.171,62.271,15.219,-32.387,1.738,-15.754,0.188,2.794,-0.985,0.174,"Running"],[22.212,61.678,15.218,-32.291,1.724,-15.811,0.19,2.449,-0.988,0.153,"Running"],[22.246,61.151,15.222,-32.209,1.724,-15.812,0.116,2.448,-0.988,0.153,"Running"],[22.281,60.624,15.21,-32.128,1.724,-15.812,-0.202,2.448,-0.988,0.153,"Running"],[22.317,60.031,15.219,-32.036,1.724,-15.812,0.235,2.448,-0.988,0.153,"Running"],[22.352,59.438,15.214,-31.944,1.724,-15.812,-1.542,2.448,-0.988,0.153,"Running"],[22.388,58.911,15.216,-31.863,1.724,-15.812,0.288,2.448,-0.988,0.153,"Running"],[22.426,58.253,15.209,-31.761,1.724,-15.812,-1.494,2.448,-0.988,0.153,"Running"],[22.462,57.725,15.215,-31.679,1.724,-15.812,0.321,2.448,-0.988,0.153,"Running"],[22.497,57.067,15.223,-31.577,1.724,-15.812,0.099,2.448,-0.988,0.153,"Running"],[22.533,56.54,15.225,-31.495,1.724,-15.812,0.029,2.448,-0.988,0.153,"Running"],[22.567,56.013,15.288,-31.414,1.724,-15.812,2.41,2.448,-0.988,0.153,"Running"],[22.603,55.486,15.432,-31.332,1.724,-15.812,5.157,2.448,-0.988,0.153,"Running"],[22.637,54.958,15.597,-31.251,1.724,-15.812,4.665,2.448,-0.988,0.153,"Running"],[22.671,54.431,15.747,-31.169,1.724,-15.812,3.92,2.448,-0.988,0.153,"Running"],[22.705,53.838,15.827,-31.077,1.724,-15.812,1.106,2.448,-0.988,0.153,"Running"],[22.74,53.311,15.847,-30.996,1.724,-15.812,0.33,2.448,-0.988,0.153,"Running"],[22.775,52.784,15.853,-30.914,1.724,-15.812,0.098,2.448,-0.988,0.153,"Running"],[22.811,52.191,15.854,-30.822,1.724,-15.812,0.025,2.448,-0.988,0.153,"Running"],[22.846,51.664,15.855,-30.741,1.724,-15.812,0.007,2.448,-0.988,0.153,"Running"],[22.88,51.005,15.855,-30.639,1.724,-15.812,0.002,2.448,-0.988,0.153,"Running"],[22.915,50.61,15.855,-30.578,1.724,-15.812,0.001,2.448,-0.988,0.153,"Running"],[22.948,49.951,15.855,-30.476,1.724,-15.812,0,2.448,-0.988,0.153,"Running"],[22.982,49.424,15.855,-30.394,1.724,-15.812,0,2.448,-0.988,0.153,"Running"],[23.017,48.897,15.855,-30.312,1.724,-15.812,0,2.448,-0.988,0.153,"Running"],[23.053,48.37,15.875,-30.231,1.724,-15.812,0.757,2.448,-0.988,0.153,"Running"],[23.095,47.711,15.933,-30.129,1.724,-15.812,1.517,2.448,-0.988,0.153,"Running"],[23.13,47.184,15.993,-30.047,1.724,-15.812,1.86,2.448,-0.988,0.153,"Running"],[23.164,46.525,16.074,-29.945,1.724,-15.812,1.488,2.448,-0.988,0.153,"Running"],[23.2,45.998,16.113,-29.864,1.724,-15.812,1.072,2.448,-0.988,0.153,"Running"],[23.233,45.471,16.139,-29.782,1.724,-15.812,0.59,2.448,-0.988,0.153,"Running"],[23.269,44.993,16.149,-29.708,1.724,-9.995,0.182,1.547,0,0,"Running"],[23.304,44.952,16.152,-29.702,1.724,-0.012,0.052,0.002,0,0,"Running"],[23.344,44.952,16.153,-29.702,1.724,0,0.011,0,0,0,"Running"]]]==] },
		{ name = "Rickity Rails", frames = [==[[[0,181.876,15.043,-63.065,2.911,0,0,0,0,0,"Running"],[0.041,181.865,15.043,-63.017,2.911,-1.344,0,5.731,-0.228,0.974,"Running"],[0.075,181.752,15.035,-62.538,2.911,-3.651,-0.109,15.566,-0.228,0.974,"Running"],[0.11,181.631,15.04,-62.019,2.911,-3.654,0.124,15.577,-0.228,0.974,"Running"],[0.144,181.509,15.042,-61.499,2.911,-3.654,0.039,15.577,-0.228,0.974,"Running"],[0.178,181.387,15.043,-60.98,2.911,-3.654,0.011,15.577,-0.228,0.974,"Running"],[0.212,181.265,15.043,-60.461,2.911,-3.654,0.003,15.577,-0.228,0.974,"Running"],[0.247,181.113,15.043,-59.812,2.911,-3.654,0.001,15.577,-0.228,0.974,"Running"],[0.281,181.006,15.043,-59.358,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.318,180.884,15.043,-58.838,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.352,180.763,15.043,-58.319,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.387,180.626,15.043,-57.735,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.423,180.504,15.043,-57.216,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.458,180.367,15.043,-56.632,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.493,180.245,15.043,-56.112,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.532,180.093,15.043,-55.463,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.567,179.971,15.043,-54.944,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.609,179.803,15.043,-54.23,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.643,179.681,15.043,-53.711,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.679,179.56,15.043,-53.192,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.715,179.422,15.043,-52.608,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.755,179.27,15.043,-51.959,2.911,-3.654,0,15.577,-0.228,0.974,"Running"],[0.791,179.149,15.043,-51.439,2.918,-3.551,0,15.601,-0.222,0.975,"Running"],[0.832,179.006,15.043,-50.788,2.939,-3.329,0,15.65,-0.208,0.978,"Running"],[0.866,178.9,15.043,-50.265,2.953,-3.114,0,15.694,-0.194,0.981,"Running"],[0.901,178.802,15.043,-49.741,2.967,-2.89,0,15.737,-0.181,0.984,"Running"],[0.935,178.7,15.043,-49.15,2.974,-2.669,0,15.776,-0.167,0.986,"Running"],[0.97,178.614,15.043,-48.624,2.988,-2.559,0,15.794,-0.16,0.987,"Running"],[1.004,178.532,15.043,-48.097,2.988,-2.448,0,15.812,-0.153,0.988,"Running"],[1.039,178.44,15.043,-47.504,2.988,-2.448,0,15.812,-0.153,0.988,"Running"],[1.074,178.358,15.043,-46.977,2.988,-2.448,0,15.812,-0.153,0.988,"Running"],[1.11,178.264,15.043,-46.384,2.981,-2.558,0,15.794,-0.16,0.987,"Running"],[1.145,178.177,15.043,-45.858,2.974,-2.663,0,15.777,-0.167,0.986,"Running"],[1.179,178.075,15.043,-45.267,2.967,-2.778,0,15.757,-0.174,0.985,"Running"],[1.214,177.991,15.043,-44.808,2.96,-2.888,0,15.737,-0.181,0.984,"Running"],[1.248,177.883,15.043,-44.217,2.96,-2.889,0,15.737,-0.181,0.984,"Running"],[1.282,177.787,15.043,-43.693,2.96,-2.889,0,15.737,-0.181,0.984,"Running"],[1.317,177.69,15.264,-43.168,2.96,-2.889,53,15.737,-0.181,0.984,"Jumping"],[1.351,177.594,16.908,-42.644,2.967,-2.82,46.46,15.749,-0.174,0.985,"Freefall"],[1.387,177.491,18.497,-42.053,2.974,-2.684,39.102,15.773,-0.167,0.986,"Freefall"],[1.421,177.404,19.678,-41.526,2.981,-2.559,32.562,15.794,-0.16,0.987,"Freefall"],[1.455,177.311,20.746,-40.934,2.995,-2.448,25.205,15.812,-0.153,0.988,"Freefall"],[1.491,177.233,21.463,-40.406,2.995,-2.338,18.665,15.828,-0.146,0.989,"Freefall"],[1.526,177.156,21.963,-39.878,3.002,-2.233,12.125,15.843,-0.139,0.99,"Freefall"],[1.561,177.075,22.264,-39.284,3.016,-2.022,4.767,15.872,-0.125,0.992,"Freefall"],[1.596,177.008,22.3,-38.755,3.016,-2.006,-1.773,15.874,-0.125,0.992,"Freefall"],[1.63,176.941,22.119,-38.226,3.016,-2.006,-8.313,15.874,-0.125,0.992,"Freefall"],[1.671,176.858,21.585,-37.564,3.023,-2.006,-16.488,15.874,-0.125,0.992,"Freefall"],[1.705,176.786,20.813,-36.968,3.023,-1.895,-23.845,15.887,-0.118,0.993,"Freefall"],[1.741,176.723,19.896,-36.439,3.023,-1.895,-30.385,15.887,-0.118,0.993,"Freefall"],[1.777,176.661,19.13,-35.915,3.023,-1.837,-1.818,15.399,-0.118,0.993,"Landed"],[1.81,176.589,19.126,-35.339,3.002,-2.026,0,15.301,-0.132,0.991,"Landed"],[1.844,176.514,18.863,-34.832,2.974,-2.435,-10.969,15.135,-0.16,0.987,"Running"],[1.88,176.423,18.375,-34.332,2.946,-2.845,-17.509,14.947,-0.187,0.982,"Running"],[1.916,176.306,18.632,-33.76,2.925,-3.298,52.182,15.592,-0.208,0.978,"Jumping"],[1.95,176.175,20.436,-33.175,2.918,-3.545,44.825,15.602,-0.222,0.975,"Freefall"],[1.987,176.054,21.807,-32.655,2.904,-3.654,38.285,15.577,-0.228,0.974,"Freefall"],[2.025,175.913,23.09,-32.072,2.904,-3.763,30.927,15.551,-0.235,0.972,"Freefall"],[2.059,175.772,24.096,-31.489,2.904,-3.763,23.57,15.551,-0.235,0.972,"Freefall"],[2.093,175.647,24.759,-30.971,2.904,-3.763,17.03,15.551,-0.235,0.972,"Freefall"],[2.129,175.521,25.204,-30.452,2.904,-3.763,10.49,15.551,-0.235,0.972,"Freefall"],[2.164,175.38,25.444,-29.869,2.904,-3.763,3.132,15.551,-0.235,0.972,"Freefall"],[2.198,175.255,25.426,-29.351,2.904,-3.763,-3.408,15.551,-0.235,0.972,"Freefall"],[2.235,175.13,25.19,-28.832,2.904,-3.763,-9.948,15.551,-0.235,0.972,"Freefall"],[2.271,174.989,24.664,-28.249,2.904,-3.763,-17.305,15.551,-0.235,0.972,"Freefall"],[2.306,174.863,23.964,-27.731,2.904,-3.763,-23.845,15.551,-0.235,0.972,"Freefall"],[2.344,174.706,22.783,-27.083,2.904,-3.763,-32.02,15.551,-0.235,0.972,"Freefall"],[2.38,174.581,21.593,-26.564,2.904,-3.763,-38.56,15.551,-0.235,0.972,"Freefall"],[2.416,174.437,19.994,-25.982,2.897,-3.871,-45.918,15.525,-0.242,0.97,"Freefall"],[2.45,174.304,18.341,-25.466,2.876,-4.067,-52.458,15.414,-0.255,0.967,"Landed"],[2.486,174.164,16.993,-24.955,2.862,-4.271,-4.739,15.304,-0.269,0.963,"Landed"],[2.52,173.997,17.123,-24.384,2.841,-4.582,2.459,15.184,-0.289,0.957,"Running"],[2.554,173.838,17.113,-23.88,2.82,-4.885,-2.23,15.056,-0.309,0.951,"Running"],[2.588,173.668,17.03,-23.381,2.793,-5.193,-2.565,14.915,-0.329,0.944,"Running"],[2.623,173.484,16.937,-22.89,2.758,-5.65,-2.907,14.684,-0.362,0.932,"Running"],[2.657,173.26,16.819,-22.345,2.73,-6.152,-3.285,14.4,-0.394,0.919,"Running"],[2.691,173.046,16.702,-21.872,2.695,-6.693,-3.695,14.055,-0.432,0.902,"Running"],[2.728,172.788,17.496,-21.349,2.646,-6.951,51.365,13.876,-0.463,0.886,"Jumping"],[2.762,172.528,19.086,-20.885,2.598,-8.08,44.825,13.809,-0.506,0.863,"Freefall"],[2.797,172.246,20.457,-20.432,2.548,-8.716,38.285,13.418,-0.548,0.837,"Freefall"],[2.832,171.904,21.74,-19.939,2.507,-9.311,30.927,13.012,-0.582,0.813,"Freefall"],[2.872,171.545,22.746,-19.459,2.492,-9.669,23.57,12.748,-0.605,0.797,"Freefall"],[2.909,171.181,23.477,-18.982,2.478,-9.813,16.212,12.637,-0.616,0.788,"Freefall"],[2.944,170.807,23.931,-18.513,2.444,-10.173,8.855,12.349,-0.637,0.77,"Freefall"],[2.978,170.457,24.104,-18.11,2.402,-10.689,2.315,11.905,-0.669,0.743,"Freefall"],[3.012,170.095,24.058,-17.719,2.381,-10.948,-4.225,11.667,-0.685,0.729,"Freefall"],[3.046,169.727,23.795,-17.332,2.374,-11.034,-10.765,11.587,-0.69,0.724,"Freefall"],[3.08,169.357,23.313,-16.949,2.374,-11.115,-17.305,11.509,-0.695,0.719,"Freefall"],[3.115,168.94,22.511,-16.517,2.374,-11.115,-24.663,11.509,-0.695,0.719,"Freefall"],[3.15,168.569,21.567,-16.133,2.374,-11.115,-31.203,11.509,-0.695,0.719,"Freefall"],[3.184,168.153,20.243,-15.702,2.374,-11.115,-38.56,11.509,-0.695,0.719,"Freefall"],[3.221,167.794,19.288,-15.33,2.374,-9.805,-2.249,10.153,-0.695,0.719,"Landed"],[3.255,167.384,19.242,-14.906,2.374,-10.935,-5.782,11.323,-0.695,0.719,"Landed"],[3.292,167.033,18.918,-14.543,2.374,-10.153,-12.604,10.513,-0.695,0.719,"Running"],[3.332,166.644,18.205,-14.139,2.374,-9.075,-20.779,9.397,-0.695,0.719,"Running"],[3.365,166.34,17.741,-13.827,2.36,-9.142,-4.741,9.336,-0.7,0.714,"Running"],[3.4,165.994,17.41,-13.48,2.353,-9.269,-12.099,9.223,-0.71,0.705,"Running"],[3.437,165.68,18.095,-13.167,2.353,-10.124,50.547,10.054,-0.71,0.705,"Freefall"],[3.472,165.307,19.657,-12.798,2.346,-11.401,44.007,11.223,-0.714,0.7,"Freefall"],[3.512,164.831,21.303,-12.331,2.346,-11.432,35.832,11.194,-0.714,0.7,"Freefall"],[3.548,164.449,22.375,-11.959,2.339,-11.506,29.292,11.118,-0.719,0.695,"Freefall"],[3.583,164.017,23.32,-11.542,2.332,-11.51,21.935,11.114,-0.719,0.695,"Freefall"],[3.622,163.583,23.99,-11.128,2.325,-11.635,14.577,10.983,-0.729,0.685,"Freefall"],[3.657,163.142,24.383,-10.721,2.297,-11.878,7.22,10.719,-0.743,0.669,"Freefall"],[3.691,162.741,24.501,-10.37,2.276,-12.17,0.68,10.387,-0.762,0.648,"Freefall"],[3.728,162.283,24.373,-9.981,2.269,-12.247,-6.678,10.296,-0.766,0.643,"Freefall"],[3.763,161.87,24.028,-9.644,2.227,-12.574,-13.218,9.893,-0.788,0.616,"Freefall"],[3.797,161.389,23.379,-9.286,2.186,-12.999,-20.575,9.329,-0.813,0.582,"Freefall"],[3.832,160.948,22.571,-8.986,2.137,-13.375,-27.115,8.78,-0.837,0.548,"Freefall"],[3.868,160.494,21.544,-8.706,2.088,-13.772,-33.655,8.143,-0.863,0.506,"Freefall"],[3.902,159.968,20.129,-8.418,2.039,-14.218,-41.013,7.339,-0.889,0.457,"Freefall"],[3.942,159.428,18.438,-8.155,2.004,-14.503,-48.37,6.756,-0.908,0.419,"Freefall"],[3.977,158.881,16.47,-7.91,1.969,-14.699,-55.728,6.32,-0.919,0.394,"Freefall"],[4.011,158.386,14.806,-7.71,1.927,-14.947,-15.513,5.708,-0.935,0.355,"Landed"],[4.046,157.885,14.902,-7.53,1.885,-15.131,4.673,5.202,-0.947,0.322,"Running"],[4.079,157.312,15.001,-7.35,1.85,-15.343,1.394,4.537,-0.959,0.282,"Running"],[4.115,156.797,15.026,-7.214,1.787,-15.567,0.417,3.696,-0.974,0.228,"Running"],[4.152,156.208,15.033,-7.098,1.731,-15.77,0.106,2.704,-0.986,0.167,"Running"],[4.187,155.68,15.035,-7.021,1.682,-15.876,0.031,1.985,-0.993,0.118,"Running"],[4.229,155.017,15.036,-6.962,1.627,-15.967,0.007,1.024,-0.998,0.063,"Running"],[4.263,154.484,15.036,-6.941,1.578,-15.996,0.002,0.348,-1,0.021,"Running"],[4.298,153.884,15.038,-6.943,1.543,-15.997,0.093,-0.315,-1,-0.021,"Running"],[4.332,153.351,15.042,-6.972,1.48,-15.954,0.104,-1.206,-0.997,-0.077,"Running"],[4.366,152.821,15.046,-7.03,1.424,-15.85,0.085,-2.182,-0.99,-0.139,"Running"],[4.401,152.295,15.049,-7.118,1.368,-15.712,0.07,-3.018,-0.981,-0.194,"Running"],[4.435,151.71,15.05,-7.249,1.319,-15.533,0.018,-3.837,-0.97,-0.242,"Running"],[4.471,151.196,15.051,-7.392,1.264,-15.328,0.005,-4.588,-0.957,-0.289,"Running"],[4.504,150.691,15.051,-7.563,1.208,-15.029,0.001,-5.487,-0.937,-0.349,"Running"],[4.54,150.194,15.271,-7.756,1.173,-14.843,53,-5.973,-0.925,-0.381,"Jumping"],[4.574,149.642,17.106,-7.991,1.139,-14.624,45.642,-6.491,-0.914,-0.407,"Freefall"],[4.609,149.161,18.504,-8.222,1.089,-14.272,39.102,-7.232,-0.889,-0.457,"Freefall"],[4.644,148.631,19.818,-8.504,1.068,-14.075,31.745,-7.608,-0.88,-0.476,"Freefall"],[4.679,148.165,20.753,-8.763,1.047,-13.881,25.205,-7.957,-0.866,-0.5,"Freefall"],[4.713,147.705,21.471,-9.032,1.04,-13.8,18.665,-8.097,-0.863,-0.506,"Freefall"],[4.748,147.187,22.017,-9.335,1.033,-13.8,11.307,-8.097,-0.863,-0.506,"Freefall"],[4.783,146.729,22.272,-9.608,1.033,-13.743,4.767,-8.193,-0.859,-0.512,"Freefall"],[4.817,146.271,22.308,-9.881,1.033,-13.743,-1.773,-8.193,-0.859,-0.512,"Freefall"],[4.851,145.813,22.126,-10.154,1.026,-13.743,-8.313,-8.193,-0.859,-0.512,"Freefall"],[4.885,145.358,21.726,-10.434,0.992,-13.496,-14.853,-8.593,-0.841,-0.542,"Freefall"],[4.921,144.859,21.016,-10.766,0.964,-13.206,-22.21,-9.034,-0.825,-0.565,"Freefall"],[4.956,144.368,20.03,-11.111,0.95,-13.019,-29.568,-9.301,-0.813,-0.582,"Freefall"],[4.991,143.937,18.922,-11.425,0.929,-12.824,-36.108,-9.567,-0.801,-0.599,"Freefall"],[5.026,143.515,18.354,-11.744,0.922,-12.726,-0.286,-9.659,-0.797,-0.605,"Landed"],[5.06,143.037,18.314,-12.107,0.922,-12.743,-5.781,-9.673,-0.797,-0.605,"Running"],[5.095,142.613,17.989,-12.431,0.908,-12.618,-12.604,-9.831,-0.788,-0.616,"Running"],[5.13,142.146,17.363,-12.807,0.88,-12.327,-19.962,-10.177,-0.77,-0.637,"Running"],[5.165,141.737,16.844,-13.148,0.866,-12.242,-0.593,-10.272,-0.766,-0.643,"Running"],[5.201,141.331,16.851,-13.493,0.866,-12.167,0.497,-10.355,-0.762,-0.648,"Running"],[5.234,140.926,16.873,-13.838,0.866,-12.167,0.757,-10.355,-0.762,-0.648,"Running"],[5.276,140.419,18.928,-14.271,0.859,-12.115,45.642,-10.451,-0.757,-0.653,"Freefall"],[5.311,139.965,20.486,-14.663,0.859,-12.112,38.285,-10.455,-0.757,-0.653,"Freefall"],[5.354,139.46,21.894,-15.098,0.859,-12.112,30.11,-10.455,-0.757,-0.653,"Freefall"],[5.388,139.006,22.87,-15.49,0.859,-12.112,22.752,-10.455,-0.757,-0.653,"Freefall"],[5.422,138.653,23.438,-15.795,0.859,-12.112,17.03,-10.455,-0.757,-0.653,"Freefall"],[5.456,138.198,23.923,-16.187,0.859,-12.112,9.672,-10.455,-0.757,-0.653,"Freefall"],[5.49,137.795,24.123,-16.536,0.859,-12.112,3.132,-10.455,-0.757,-0.653,"Freefall"],[5.526,137.391,24.105,-16.884,0.859,-12.112,-3.408,-10.455,-0.757,-0.653,"Freefall"],[5.56,136.937,23.824,-17.276,0.859,-12.112,-10.765,-10.455,-0.757,-0.653,"Freefall"],[5.595,136.533,23.343,-17.625,0.859,-12.112,-17.305,-10.455,-0.757,-0.653,"Freefall"],[5.63,136.079,22.54,-18.017,0.859,-12.112,-24.663,-10.455,-0.757,-0.653,"Freefall"],[5.667,135.625,21.462,-18.409,0.859,-12.112,-32.02,-10.455,-0.757,-0.653,"Freefall"],[5.701,135.272,20.433,-18.714,0.859,-12.112,-37.743,-10.455,-0.757,-0.653,"Freefall"],[5.741,134.767,18.673,-19.15,0.852,-12.112,-45.918,-10.455,-0.757,-0.653,"Freefall"],[5.782,134.473,18.059,-19.58,0.782,-0.655,-7.848,-14.944,-0.01,-1,"Landed"],[5.819,134.483,18.717,-20.147,0.67,0.435,51.365,-15.09,0.08,-0.997,"Jumping"],[5.853,134.562,20.307,-20.667,0.494,3.51,44.825,-15.607,0.225,-0.974,"Freefall"],[5.888,134.72,21.834,-21.243,0.409,4.854,37.467,-15.246,0.306,-0.952,"Freefall"],[5.927,134.926,23.086,-21.803,0.332,6.018,30.11,-14.825,0.378,-0.926,"Freefall"],[5.964,135.141,23.967,-22.289,0.309,6.818,23.57,-14.476,0.429,-0.903,"Freefall"],[6.005,135.434,24.762,-22.884,0.281,7.325,15.395,-14.227,0.46,-0.888,"Freefall"],[6.04,135.711,25.186,-23.413,0.234,7.645,8.037,-14.056,0.479,-0.878,"Freefall"],[6.074,135.963,25.331,-23.88,0.234,7.659,1.497,-14.048,0.479,-0.878,"Freefall"],[6.108,136.217,25.258,-24.346,0.213,7.84,-5.043,-13.948,0.491,-0.871,"Freefall"],[6.143,136.516,24.916,-24.863,0.185,8.237,-12.4,-13.718,0.515,-0.857,"Freefall"],[6.179,136.794,24.38,-25.316,0.171,8.513,-18.94,-13.548,0.533,-0.846,"Freefall"],[6.213,137.113,23.517,-25.82,0.157,8.712,-26.298,-13.421,0.545,-0.839,"Freefall"],[6.248,137.404,22.517,-26.264,0.136,8.899,-32.838,-13.298,0.556,-0.831,"Freefall"],[6.283,137.7,21.3,-26.705,0.129,9.073,-39.378,-13.18,0.568,-0.823,"Freefall"],[6.318,138.039,19.67,-27.197,0.115,9.177,-46.735,-13.107,0.574,-0.819,"Freefall"],[6.353,138.349,17.99,-27.627,0.088,9.537,-53.275,-12.848,0.596,-0.803,"Freefall"],[6.387,138.668,16.091,-28.051,0.073,9.794,-59.815,-12.653,0.613,-0.79,"Freefall"],[6.429,139.077,15.942,-28.578,0.126,9.808,-0.003,-12.643,0.613,-0.79,"Landed"],[6.463,139.407,16.5,-28.998,0.098,9.893,52.182,-12.575,0.629,-0.777,"Jumping"],[6.505,139.83,18.487,-29.51,0.058,10.327,44.007,-12.224,0.645,-0.764,"Freefall"],[6.54,140.213,19.984,-29.968,0.031,10.328,36.65,-12.221,0.645,-0.764,"Freefall"],[6.575,140.556,21.083,-30.373,0.044,10.465,30.11,-12.105,0.656,-0.755,"Freefall"],[6.609,140.904,21.964,-30.774,0.03,10.581,23.57,-12.004,0.661,-0.75,"Freefall"],[6.644,141.301,22.695,-31.22,-0.01,10.747,16.212,-11.854,0.672,-0.741,"Freefall"],[6.678,141.659,23.113,-31.611,-0.024,10.912,9.672,-11.703,0.682,-0.731,"Freefall"],[6.714,142.022,23.313,-31.999,0.002,10.994,3.132,-11.627,0.687,-0.727,"Freefall"],[6.749,142.429,23.326,-32.431,0.007,10.781,1.284,-11.215,0.692,-0.722,"Landed"],[6.783,142.778,23.554,-32.795,0.021,9.941,7.754,-10.365,0.692,-0.722,"Landed"],[6.818,143.134,23.68,-33.166,0.021,10.725,1.386,-11.183,0.692,-0.722,"Running"],[6.851,143.536,23.739,-33.585,0.021,10.725,1.625,-11.184,0.692,-0.722,"Running"],[6.887,143.893,23.833,-33.958,0.021,10.725,2.918,-11.184,0.692,-0.722,"Running"],[6.922,144.296,23.938,-34.377,0.021,10.725,2.975,-11.184,0.692,-0.722,"Running"],[6.959,144.656,24.02,-34.753,0.021,10.741,6.333,-11.2,0.692,-0.722,"Running"],[6.994,145.058,24.275,-35.173,0.028,10.659,5.812,-11.249,0.687,-0.727,"Running"],[7.032,145.457,24.41,-35.601,0.042,10.506,2.061,-11.402,0.677,-0.736,"Running"],[7.072,145.849,24.512,-36.03,0.049,10.415,3.266,-11.485,0.672,-0.741,"Running"],[7.11,146.38,24.662,-36.306,0.056,15.492,3.728,-0.961,0.998,-0.056,"Running"],[7.146,146.899,24.818,-36.34,0.084,15.52,5.42,-1.083,0.998,-0.07,"Running"],[7.179,147.479,24.943,-36.397,0.126,15.429,3.221,-1.819,0.993,-0.118,"Running"],[7.213,147.927,25.044,-36.461,0.181,15.317,3.613,-2.497,0.986,-0.167,"Running"],[7.247,148.373,25.202,-36.547,0.223,14.984,7.077,-3.241,0.977,-0.215,"Running"],[7.282,148.947,27.067,-36.684,0.194,15.501,46.46,-3.962,0.969,-0.249,"Freefall"],[7.317,149.456,28.493,-36.825,0.26,15.381,39.92,-4.408,0.961,-0.276,"Freefall"],[7.351,150.024,29.837,-37.003,0.254,15.218,32.562,-4.942,0.951,-0.309,"Freefall"],[7.386,150.525,30.8,-37.172,0.261,15.146,26.022,-5.156,0.947,-0.322,"Freefall"],[7.422,151.025,31.544,-37.342,0.295,15.145,19.482,-5.16,0.947,-0.322,"Freefall"],[7.456,151.588,32.122,-37.534,0.261,15.146,12.125,-5.157,0.947,-0.322,"Freefall"],[7.491,152.089,32.403,-37.703,0.234,15.211,5.585,-4.962,0.951,-0.309,"Freefall"],[7.526,152.596,32.471,-37.849,0.218,15.26,-0.052,-3.983,0.969,-0.249,"Landed"],[7.566,153.125,32.48,-38.142,0.216,8.542,2.314,-12.891,0.539,-0.842,"Landed"],[7.601,153.447,32.616,-38.628,0.181,8.73,3.75,-12.873,0.562,-0.827,"Running"],[7.636,153.746,33.149,-39.051,0.154,9.058,52.182,-12.631,0.585,-0.811,"Jumping"],[7.671,154.057,34.766,-39.48,0.128,9.45,45.642,-12.913,0.591,-0.807,"Freefall"],[7.707,154.412,36.324,-39.961,0.074,9.704,38.285,-12.722,0.607,-0.794,"Freefall"],[7.748,154.821,37.732,-40.484,0.052,10.067,30.11,-12.437,0.629,-0.777,"Freefall"],[7.782,155.154,38.613,-40.897,0.045,10.154,23.57,-12.366,0.635,-0.773,"Freefall"],[7.817,155.489,39.276,-41.309,0.072,10.156,17.03,-12.366,0.635,-0.773,"Freefall"],[7.854,155.865,39.762,-41.772,0.045,10.156,9.672,-12.364,0.635,-0.773,"Freefall"],[7.895,156.285,39.977,-42.287,0.032,10.23,1.497,-12.303,0.64,-0.768,"Freefall"],[7.928,156.63,39.905,-42.69,-0.01,10.65,-5.043,-11.941,0.667,-0.745,"Freefall"],[7.962,156.996,39.614,-43.074,-0.073,11.432,-11.583,-11.194,0.717,-0.697,"Freefall"],[7.998,157.435,39.026,-43.479,-0.122,12,-18.94,-10.584,0.75,-0.661,"Freefall"],[8.033,157.837,38.272,-43.826,-0.143,12.22,-25.48,-10.328,0.764,-0.645,"Freefall"],[8.067,158.247,37.3,-44.163,-0.145,12.544,-32.02,-9.935,0.786,-0.618,"Freefall"],[8.101,158.714,35.946,-44.535,-0.171,12.574,-39.378,-9.895,0.786,-0.618,"Freefall"],[8.137,159.129,34.511,-44.865,-0.171,12.574,-45.918,-9.895,0.786,-0.618,"Freefall"],[8.172,159.597,32.636,-45.237,-0.171,12.574,-53.275,-9.895,0.786,-0.618,"Freefall"],[8.212,160.064,30.485,-45.608,-0.171,12.574,-60.633,-9.895,0.786,-0.618,"Freefall"],[8.246,160.471,30.333,-45.928,-0.119,12.158,-0.024,-9.564,0.786,-0.618,"Landed"],[8.281,160.876,30.197,-46.247,-0.119,12.154,-8.517,-9.564,0.786,-0.618,"Running"],[8.317,161.336,29.725,-46.609,-0.119,12.288,-15.874,-9.67,0.786,-0.618,"Running"],[8.353,161.791,29.76,-46.969,-0.105,12.089,3.092,-9.647,0.782,-0.624,"Running"],[8.394,161.977,29.938,-47.549,-0.077,1.345,4.411,-15.684,0.084,-0.996,"Running"],[8.43,162.015,30.028,-48.075,-0.056,1.001,1.619,-15.795,0.063,-0.998,"Running"],[8.464,162.042,30.515,-48.668,-0.028,0.576,52.182,-15.83,0.028,-1,"Jumping"],[8.498,162.05,32.131,-49.201,0,0.115,45.642,-16,0.007,-1,"Freefall"],[8.532,162.049,33.53,-49.734,0.007,-0.096,39.102,-16,-0.007,-1,"Freefall"],[8.573,162.037,34.843,-50.334,0.049,-0.617,31.745,-15.988,-0.042,-0.999,"Freefall"],[8.61,162,35.88,-50.933,0.097,-1.289,24.387,-15.948,-0.084,-0.996,"Freefall"],[8.651,161.925,36.709,-51.595,0.146,-2.177,16.212,-15.851,-0.139,-0.99,"Freefall"],[8.685,161.828,37.164,-52.187,0.188,-2.856,8.855,-15.743,-0.18,-0.984,"Freefall"],[8.72,161.722,37.336,-52.71,0.223,-3.416,2.315,-15.631,-0.215,-0.977,"Freefall"],[8.754,161.594,37.329,-53.227,0.272,-4.148,-0.093,-15.416,-0.262,-0.965,"Landed"],[8.788,161.44,37.329,-53.736,0.37,-5.187,0,-15.111,-0.335,-0.942,"Landed"],[8.825,161.196,37.55,-54.283,0.607,-7.188,52.182,-14.288,-0.512,-0.859,"Jumping"],[8.859,160.882,39.167,-54.71,0.892,-11.036,45.642,-11.495,-0.743,-0.669,"Freefall"],[8.893,160.401,40.725,-55.064,1.079,-13.749,38.285,-8.178,-0.863,-0.506,"Freefall"],[8.93,159.916,41.879,-55.283,1.311,-15.08,31.745,-5.316,-0.953,-0.302,"Freefall"],[8.965,159.329,42.916,-55.4,1.478,-15.892,24.387,-1.848,-0.994,-0.111,"Freefall"],[8.999,158.797,43.606,-55.434,1.549,-15.991,17.847,-0.503,-1,-0.028,"Freefall"],[9.039,158.197,44.122,-55.425,1.64,-15.98,10.49,0.792,-0.998,0.056,"Freefall"],[9.072,157.599,44.362,-55.375,1.689,-15.914,3.132,1.652,-0.995,0.105,"Freefall"],[9.108,157.072,44.344,-55.296,1.787,-15.722,-3.408,2.964,-0.981,0.194,"Freefall"],[9.142,156.557,44.108,-55.158,1.94,-15.163,-9.948,5.1,-0.944,0.329,"Freefall"],[9.177,156.012,43.582,-54.91,2.106,-14.005,-17.305,7.733,-0.873,0.488,"Freefall"],[9.212,155.564,42.882,-54.621,2.213,-13.094,-23.845,9.192,-0.813,0.582,"Landed"],[9.247,155.095,42,-54.247,2.304,-12.137,-6.684,10.425,-0.757,0.653,"Landed"],[9.281,154.707,42.074,-53.881,2.367,-11.374,2.819,11.253,-0.71,0.705,"Running"],[9.317,154.335,42.129,-53.499,2.374,-11.115,0.956,11.509,-0.695,0.719,"Running"],[9.352,153.919,43.005,-53.067,2.374,-11.115,50.547,11.509,-0.695,0.719,"Freefall"],[9.387,153.553,44.567,-52.68,2.401,-10.876,44.007,11.735,-0.679,0.734,"Freefall"],[9.422,153.198,45.911,-52.281,2.457,-10.359,37.467,12.193,-0.643,0.766,"Freefall"],[9.457,152.832,47.163,-51.807,2.533,-9.345,30.11,12.987,-0.582,0.813,"Freefall"],[9.492,152.498,48.139,-51.308,2.596,-8.602,22.752,13.49,-0.536,0.844,"Freefall"],[9.532,152.2,48.839,-50.787,2.666,-7.544,15.395,14.11,-0.469,0.883,"Freefall"],[9.566,151.966,49.23,-50.308,2.715,-6.737,8.855,14.512,-0.419,0.908,"Freefall"],[9.601,151.726,49.408,-49.758,2.757,-6.129,1.497,14.779,-0.381,0.925,"Freefall"],[9.636,151.532,49.336,-49.261,2.785,-5.599,-5.043,14.988,-0.349,0.937,"Freefall"],[9.67,151.352,49.045,-48.759,2.813,-5.178,-11.583,15.139,-0.322,0.947,"Freefall"],[9.706,151.186,48.536,-48.253,2.841,-4.845,-18.123,15.249,-0.302,0.953,"Freefall"],[9.74,151.01,47.703,-47.679,2.855,-4.626,-25.48,15.317,-0.289,0.957,"Freefall"],[9.774,150.859,46.731,-47.167,2.855,-4.518,-32.02,15.349,-0.282,0.959,"Freefall"],[9.81,150.708,45.541,-46.656,2.855,-4.518,-38.56,15.349,-0.282,0.959,"Landed"],[9.845,150.539,45.542,-46.08,2.855,-4.518,4.822,15.349,-0.282,0.959,"Running"],[9.88,150.388,45.639,-45.569,2.855,-4.518,1.692,15.349,-0.282,0.959,"Running"],[9.914,150.238,45.67,-45.057,2.855,-4.518,0.508,15.349,-0.282,0.959,"Running"],[9.948,150.07,45.679,-44.481,2.876,-4.324,0.127,15.405,-0.269,0.963,"Running"],[9.984,149.938,45.681,-43.964,2.925,-3.702,0.035,15.566,-0.228,0.974,"Running"],[10.019,149.818,46.124,-43.376,2.981,-2.932,53,15.729,-0.174,0.985,"Jumping"],[10.053,149.745,47.768,-42.848,3.043,-1.708,46.46,15.908,-0.105,0.995,"Freefall"],[10.087,149.701,49.194,-42.317,3.092,-1.028,39.92,15.967,-0.063,0.998,"Freefall"],[10.123,149.678,50.537,-41.717,3.127,-0.355,32.562,15.996,-0.021,1,"Freefall"],[10.156,149.676,51.5,-41.184,-3.135,0.095,26.022,16,0.007,1,"Freefall"],[10.191,149.68,52.245,-40.651,-3.128,0.217,19.482,15.999,0.014,1,"Freefall"],[10.228,149.696,52.822,-40.051,-3.093,0.743,12.125,15.982,0.049,0.999,"Freefall"],[10.263,149.734,53.104,-39.519,-3.03,1.575,5.585,15.922,0.105,0.995,"Freefall"],[10.298,149.811,53.16,-38.924,-2.982,2.419,-1.773,15.816,0.153,0.988,"Freefall"],[10.337,149.918,52.94,-38.334,-2.933,3.189,-9.13,15.679,0.201,0.98,"Freefall"],[10.372,150.035,52.513,-37.814,-2.884,3.816,-15.67,15.538,0.242,0.97,"Freefall"],[10.408,150.195,51.772,-37.235,-2.856,4.499,-23.028,15.354,0.282,0.959,"Landed"],[10.443,150.348,50.882,-36.724,-2.841,4.69,-29.568,15.297,0.296,0.955,"Landed"],[10.477,150.53,50.885,-36.153,-2.827,4.942,3.741,15.218,0.309,0.951,"Running"],[10.512,150.695,51.593,-35.645,-2.82,4.944,51.365,15.217,0.316,0.949,"Jumping"],[10.548,150.865,53.183,-35.14,-2.814,5.155,44.825,15.147,0.322,0.947,"Freefall"],[10.582,151.058,54.71,-34.572,-2.813,5.156,37.467,15.147,0.322,0.947,"Freefall"],[10.622,151.273,56.084,-33.941,-2.813,5.156,29.292,15.147,0.322,0.947,"Freefall"],[10.657,151.445,56.938,-33.436,-2.813,5.156,22.752,15.147,0.322,0.947,"Freefall"],[10.691,151.617,57.574,-32.931,-2.813,5.156,16.212,15.147,0.322,0.947,"Freefall"],[10.726,151.789,57.992,-32.426,-2.813,5.156,9.672,15.147,0.322,0.947,"Freefall"],[10.761,151.982,58.201,-31.858,-2.813,5.156,2.315,15.147,0.322,0.947,"Freefall"],[10.795,152.154,58.156,-31.353,-2.813,5.156,-4.225,15.147,0.322,0.947,"Freefall"],[10.83,152.326,57.892,-30.848,-2.813,5.156,-10.765,15.147,0.322,0.947,"Freefall"],[10.866,152.519,57.335,-30.28,-2.813,5.156,-18.123,15.147,0.322,0.947,"Freefall"],[10.9,152.691,56.608,-29.775,-2.813,5.156,-24.663,15.147,0.322,0.947,"Freefall"],[10.935,152.863,55.664,-29.271,-2.813,5.156,-31.203,15.147,0.322,0.947,"Freefall"],[10.969,153.056,54.34,-28.703,-2.813,5.156,-38.56,15.147,0.322,0.947,"Landed"],[11.004,153.228,53.906,-28.198,-2.813,5.156,4.026,15.147,0.322,0.947,"Running"],[11.039,153.4,54.018,-27.693,-2.813,5.156,2.21,15.147,0.322,0.947,"Running"],[11.075,153.593,55.115,-27.125,-2.813,5.156,49.73,15.147,0.322,0.947,"Freefall"],[11.108,153.765,56.65,-26.62,-2.813,5.156,43.19,15.147,0.322,0.947,"Freefall"],[11.143,153.85,58.116,-26.06,-2.865,-0.191,35.832,14.811,-0.442,0.897,"Freefall"],[11.178,153.788,59.066,-25.659,-2.847,-3.746,30.11,12.809,-0.947,0.322,"Freefall"],[11.213,153.56,60.042,-25.242,-2.847,-8.182,22.752,9.855,-0.947,0.322,"Freefall"],[11.248,153.166,60.742,-24.936,-2.88,-12.61,15.395,6.882,-0.947,0.322,"Freefall"],[11.282,152.689,61.132,-24.749,-2.88,-15.135,8.855,5.165,-0.947,0.322,"Freefall"],[11.318,152.133,61.311,-24.559,-2.844,-14.015,1.497,4.782,0,0,"Freefall"],[11.359,151.903,61.128,-24.481,-2.814,4.75,-9.486,-1.613,0.947,-0.322,"Landed"],[11.393,152.399,61.195,-24.65,-2.813,15.094,52.182,-5.138,0.947,-0.322,"Jumping"],[11.428,152.9,62.811,-24.82,-2.748,15.147,45.642,-5.155,0.947,-0.322,"Freefall"],[11.468,153.525,64.526,-25.033,-2.747,15.147,37.467,-5.154,0.947,-0.322,"Freefall"],[11.504,154.026,65.652,-25.203,-2.787,15.149,30.927,-5.151,0.947,-0.322,"Freefall"],[11.54,154.529,66.561,-25.366,-2.808,15.271,24.387,-4.773,0.955,-0.296,"Freefall"],[11.575,155.099,67.322,-25.536,-2.803,15.376,17.03,-4.425,0.961,-0.276,"Freefall"],[11.608,155.61,67.767,-25.67,-2.913,15.58,10.49,-3.639,0.975,-0.222,"Freefall"],[11.642,156.117,67.994,-25.725,-3.01,14.902,3.95,0.342,0.79,0.613,"Freefall"],[11.678,156.641,67.989,-25.603,-3.115,13.357,-3.408,5.513,0.707,0.707,"Freefall"],[11.712,157.021,67.752,-25.361,2.998,9.674,-9.948,8.404,-0.132,0.991,"Freefall"],[11.746,157.266,67.298,-25.036,2.849,5.525,-16.488,10.747,-0.255,0.967,"Freefall"],[11.782,157.111,66.527,-24.502,2.632,-7.073,-23.845,14.342,-0.451,0.893,"Landed"],[11.817,156.853,66.8,-24.175,2.614,-7.156,53.015,3.333,-0.593,0.805,"Jumping"],[11.852,156.633,68.788,-24.307,2.474,-7.496,53.061,3.441,-0.695,0.719,"Jumping"],[11.887,156.339,70.393,-24.418,2.189,-8.936,44.213,0.858,-0.809,0.588,"Freefall"],[11.922,155.988,71.744,-24.32,2.095,-11.467,37.672,4.891,-0.863,0.506,"Freefall"],[11.963,155.438,73.126,-24.028,2.074,-13.96,29.497,7.805,-0.873,0.488,"Freefall"],[11.997,154.912,74.079,-23.739,2.073,-14.021,22.139,7.708,-0.876,0.482,"Freefall"],[12.032,154.445,74.694,-23.482,2.073,-14.021,15.599,7.708,-0.876,0.482,"Freefall"],[12.066,153.978,75.092,-23.225,2.073,-14.021,9.059,7.708,-0.876,0.482,"Freefall"],[12.101,153.51,75.271,-22.968,2.073,-14.021,2.519,7.708,-0.876,0.482,"Freefall"],[12.136,152.985,75.212,-22.677,2.08,-13.968,-4.838,7.803,-0.873,0.488,"Freefall"],[12.171,152.52,74.928,-22.417,2.08,-13.967,-11.378,7.805,-0.873,0.488,"Freefall"],[12.206,152.054,74.426,-22.157,2.08,-13.967,-17.918,7.805,-0.873,0.488,"Freefall"],[12.24,151.53,73.601,-21.864,2.08,-13.967,-25.276,7.805,-0.873,0.488,"Freefall"],[12.274,151.065,72.636,-21.604,2.08,-13.967,-31.816,7.805,-0.873,0.488,"Landed"],[12.309,150.541,71.809,-21.312,2.08,-13.967,1.403,7.805,-0.873,0.488,"Landed"],[12.343,150.075,71.928,-21.051,2.08,-13.967,2.743,7.805,-0.873,0.488,"Running"],[12.378,149.61,71.979,-20.791,2.08,-13.967,0.876,7.805,-0.873,0.488,"Running"],[12.415,149.086,71.996,-20.498,2.08,-13.967,0.222,7.805,-0.873,0.488,"Running"],[12.449,148.62,71.867,-20.238,2.08,-13.967,-8.176,7.805,-0.873,0.488,"Running"],[12.484,148.097,71.407,-19.946,2.08,-13.967,-15.534,7.805,-0.873,0.488,"Running"],[12.519,147.631,70.962,-19.685,2.08,-13.967,-1.647,7.805,-0.873,0.488,"Running"],[12.553,147.165,71.009,-19.425,2.08,-13.967,1.429,7.805,-0.873,0.488,"Running"],[12.589,146.698,71.037,-19.168,2.073,-14.021,0.471,7.708,-0.876,0.482,"Running"],[12.622,146.171,71.013,-18.881,2.066,-14.075,-3.048,7.61,-0.88,0.476,"Running"],[12.656,145.702,70.977,-18.628,2.066,-14.075,-1.432,7.61,-0.88,0.476,"Running"],[12.692,145.233,70.92,-18.374,2.066,-14.075,-0.998,7.61,-0.88,0.476,"Running"],[12.728,144.705,70.823,-18.089,2.066,-14.075,-0.898,7.61,-0.88,0.476,"Running"],[12.762,144.236,70.836,-17.835,2.066,-14.075,0.455,7.61,-0.88,0.476,"Running"],[12.797,143.708,70.846,-17.55,2.066,-14.075,0.132,7.61,-0.88,0.476,"Running"],[12.838,143.181,72.541,-17.264,2.066,-14.075,48.095,7.61,-0.88,0.476,"Freefall"],[12.872,142.711,74.022,-17.01,2.066,-14.075,41.555,7.61,-0.88,0.476,"Freefall"],[12.907,142.184,75.427,-16.725,2.066,-14.075,34.197,7.61,-0.88,0.476,"Freefall"],[12.944,141.713,76.444,-16.474,2.059,-14.127,27.657,7.511,-0.883,0.469,"Freefall"],[12.978,141.183,77.328,-16.194,2.053,-14.179,20.3,7.413,-0.886,0.463,"Freefall"],[13.019,140.59,77.986,-15.889,2.039,-14.274,12.125,7.228,-0.893,0.451,"Freefall"],[13.053,140.111,78.268,-15.653,2.004,-14.422,5.585,6.928,-0.902,0.432,"Freefall"],[13.088,139.564,78.324,-15.407,1.976,-14.698,-1.773,6.321,-0.919,0.394,"Freefall"],[13.123,139.134,78.177,-15.227,1.948,-14.83,-7.495,6.006,-0.927,0.375,"Freefall"],[13.164,138.511,77.677,-14.989,1.906,-15.02,-15.67,5.512,-0.94,0.342,"Freefall"],[13.2,137.943,76.937,-14.795,1.872,-15.213,-23.028,4.956,-0.951,0.309,"Freefall"],[13.233,137.433,76.046,-14.641,1.843,-15.367,-29.568,4.456,-0.961,0.276,"Freefall"],[13.27,136.853,74.784,-14.486,1.802,-15.519,-36.925,3.892,-0.97,0.242,"Freefall"],[13.304,136.332,73.431,-14.373,1.746,-15.709,-43.465,3.036,-0.982,0.187,"Freefall"],[13.338,135.806,71.859,-14.285,1.718,-15.81,-50.005,2.459,-0.988,0.153,"Freefall"],[13.374,135.22,69.831,-14.205,1.669,-15.118,-57.363,1.733,-0.994,0.111,"Landed"],[13.413,134.637,69.464,-14.161,1.592,-15.284,0.62,0.697,-0.999,0.042,"Landed"],[13.446,134.125,69.319,-14.157,1.543,-15.069,-7.584,-0.161,-1,-0.014,"Running"],[13.482,133.556,69.032,-14.179,1.494,-15.213,-5.613,-0.93,-0.998,-0.063,"Running"],[13.519,133.046,68.967,-14.228,1.438,-15.077,-1.621,-1.814,-0.992,-0.125,"Running"],[13.554,132.478,68.793,-14.315,1.382,-15.093,-4.658,-2.732,-0.984,-0.181,"Running"],[13.594,131.857,68.668,-14.446,1.333,-14.765,-5.248,-3.445,-0.974,-0.228,"Running"],[13.63,131.367,68.495,-14.574,1.285,-14.663,-4.875,-4.15,-0.961,-0.276,"Running"],[13.665,130.819,68.317,-14.742,1.25,-14.559,-4.671,-4.712,-0.951,-0.309,"Running"],[13.699,130.341,68.116,-14.911,1.208,-14.201,-5.915,-5.259,-0.937,-0.349,"Running"],[13.734,129.875,67.847,-15.099,1.152,-14.13,-5.168,-6.115,-0.916,-0.4,"Running"],[13.768,129.347,67.696,-15.34,1.131,-14.185,-3.23,-6.656,-0.905,-0.426,"Running"],[13.803,128.878,67.579,-15.57,1.096,-13.823,-4.293,-7.063,-0.889,-0.457,"Running"],[13.838,128.411,67.518,-15.817,1.061,-13.897,-0.154,-7.703,-0.873,-0.488,"Running"],[13.873,127.897,67.479,-16.111,1.04,-13.594,-2.742,-7.957,-0.863,-0.506,"Running"],[13.907,127.449,67.372,-16.379,1.012,-13.365,-3.18,-8.202,-0.852,-0.524,"Running"],[13.942,127.001,69.067,-16.661,0.985,-13.413,48.095,-8.718,-0.837,-0.548,"Freefall"],[13.976,126.503,70.718,-16.995,0.971,-13.211,40.737,-9.026,-0.825,-0.565,"Freefall"],[14.011,126.065,71.953,-17.3,0.95,-13.022,34.197,-9.297,-0.813,-0.582,"Freefall"],[14.045,125.634,72.97,-17.614,0.929,-12.882,27.657,-9.49,-0.805,-0.593,"Freefall"],[14.08,125.208,73.77,-17.935,0.915,-12.745,21.117,-9.673,-0.797,-0.605,"Freefall"],[14.116,124.733,74.408,-18.301,0.915,-12.676,13.76,-9.763,-0.792,-0.61,"Freefall"],[14.151,124.31,74.744,-18.626,0.915,-12.676,7.22,-9.763,-0.792,-0.61,"Freefall"],[14.185,123.889,74.862,-18.953,0.908,-12.609,0.68,-9.849,-0.788,-0.616,"Freefall"],[14.222,123.416,74.734,-19.322,0.908,-12.608,-6.678,-9.851,-0.788,-0.616,"Freefall"],[14.263,122.89,74.269,-19.733,0.908,-12.608,-14.853,-9.851,-0.788,-0.616,"Freefall"],[14.298,122.47,73.651,-20.061,0.908,-12.608,-21.393,-9.851,-0.788,-0.616,"Freefall"],[14.338,121.946,72.572,-20.473,0.901,-12.539,-29.568,-9.938,-0.784,-0.621,"Freefall"],[14.372,121.528,71.464,-20.805,0.901,-12.539,-36.108,-9.939,-0.784,-0.621,"Freefall"],[14.407,121.058,69.957,-21.177,0.901,-12.539,-43.465,-9.939,-0.784,-0.621,"Freefall"],[14.441,120.64,68.386,-21.509,0.901,-12.539,-50.005,-9.939,-0.784,-0.621,"Freefall"],[14.478,120.171,66.357,-21.881,0.901,-12.425,-57.363,-9.849,-0.784,-0.621,"Landed"],[14.519,119.703,65.436,-22.246,0.915,-12.527,3.64,-9.655,-0.792,-0.61,"Landed"],[14.552,119.231,65.526,-22.604,0.935,-12.7,0.802,-9.386,-0.805,-0.593,"Running"],[14.587,118.804,65.482,-22.911,0.963,-12.879,-1.456,-9.094,-0.817,-0.576,"Running"],[14.623,118.314,65.41,-23.24,1.005,-13.197,-4.904,-8.528,-0.841,-0.542,"Running"],[14.658,117.87,65.264,-23.516,1.033,-13.398,-0.278,-8.134,-0.855,-0.518,"Running"],[14.692,117.419,65.122,-23.778,1.068,-13.617,-4.652,-7.665,-0.873,-0.488,"Running"],[14.726,116.961,65.078,-24.025,1.096,-13.79,0.855,-7.257,-0.886,-0.463,"Running"],[14.76,116.442,64.973,-24.289,1.11,-13.918,-6.223,-6.927,-0.896,-0.445,"Running"],[14.795,115.973,64.787,-24.516,1.131,-14.034,-2.25,-6.622,-0.905,-0.426,"Running"],[14.83,115.444,64.577,-24.757,1.159,-14.141,-4.628,-6.299,-0.914,-0.407,"Running"],[14.865,114.967,64.536,-24.96,1.18,-14.672,0.125,-6.065,-0.925,-0.381,"Running"],[14.901,114.49,64.405,-25.154,1.194,-14.318,-6.909,-5.713,-0.93,-0.368,"Running"],[14.935,113.951,64.061,-25.361,1.222,-14.411,-8.831,-5.363,-0.937,-0.349,"Running"],[14.97,113.469,64.022,-25.534,1.229,-14.462,-2.091,-5.151,-0.942,-0.335,"Running"],[15.005,112.984,63.85,-25.705,1.236,-14.49,-6.283,-5.047,-0.944,-0.329,"Running"],[15.044,112.381,63.682,-25.915,1.243,-14.487,-0.569,-5.045,-0.944,-0.329,"Running"],[15.079,111.897,63.546,-26.079,1.25,-14.525,-6.758,-4.875,-0.949,-0.316,"Running"],[15.115,111.352,63.315,-26.261,1.25,-14.534,-8.755,-4.835,-0.949,-0.316,"Running"],[15.152,110.806,63.148,-26.439,1.264,-14.574,-1.104,-4.639,-0.953,-0.302,"Running"],[15.186,110.316,63.019,-26.589,1.285,-14.642,-4.049,-4.328,-0.959,-0.282,"Running"],[15.22,109.818,62.858,-26.731,1.312,-15.31,-7.246,-4.182,-0.965,-0.262,"Running"],[15.255,109.326,62.642,-26.861,1.319,-14.715,-2.551,-3.82,-0.969,-0.249,"Running"],[15.289,108.833,62.614,-26.988,1.326,-15.222,-0.566,-3.837,-0.97,-0.242,"Running"],[15.323,108.272,62.405,-27.123,1.347,-14.86,-9.062,-3.488,-0.974,-0.228,"Running"],[15.358,107.779,62.075,-27.234,1.361,-14.791,-7.119,-3.191,-0.978,-0.208,"Running"],[15.393,107.284,61.986,-27.336,1.389,-15.378,0.065,-2.98,-0.982,-0.187,"Running"],[15.427,106.726,61.92,-27.434,1.41,-14.849,-5.811,-2.426,-0.987,-0.16,"Running"],[15.462,106.227,61.595,-27.51,1.431,-14.947,-12.62,-2.122,-0.99,-0.139,"Running"],[15.496,105.725,61.052,-27.577,1.459,-15.312,-19.16,-1.873,-0.993,-0.118,"Running"],[15.532,105.16,60.959,-27.636,1.487,-14.885,6.529,-1.371,-0.996,-0.091,"Running"],[15.566,104.655,61.004,-27.673,1.515,-15.209,-5.517,-0.964,-0.998,-0.063,"Running"],[15.601,104.15,60.848,-27.7,1.529,-15.478,-6.83,-0.759,-0.999,-0.049,"Running"],[15.635,103.585,61.782,-27.723,1.543,-15.786,49.73,-0.479,-1,-0.028,"Freefall"],[15.67,103.053,63.317,-27.729,1.584,-16,43.19,0.084,-1,0.007,"Freefall"],[15.704,102.453,64.784,-27.712,1.626,-15.982,35.832,0.761,-0.999,0.049,"Freefall"],[15.741,101.921,65.856,-27.672,1.668,-15.936,29.292,1.431,-0.996,0.091,"Freefall"],[15.775,101.391,66.709,-27.613,1.71,-15.864,22.752,2.078,-0.991,0.132,"Freefall"],[15.809,100.864,67.345,-27.531,1.752,-15.753,16.212,2.797,-0.984,0.18,"Freefall"],[15.843,100.276,67.8,-27.411,1.801,-15.588,8.855,3.605,-0.974,0.228,"Freefall"],[15.878,99.76,67.972,-27.277,1.87,-15.361,2.315,4.473,-0.959,0.282,"Freefall"],[15.915,99.192,67.906,-27.086,1.933,-15.009,-5.043,5.542,-0.937,0.349,"Freefall"],[15.955,98.576,67.508,-26.831,2.01,-14.586,-13.218,6.576,-0.911,0.413,"Freefall"],[15.991,98.098,66.945,-26.594,2.066,-14.148,-19.758,7.471,-0.883,0.469,"Freefall"],[16.025,97.635,66.164,-26.33,2.122,-13.696,-26.298,8.269,-0.852,0.524,"Freefall"],[16.06,97.186,65.165,-26.043,2.178,-13.259,-32.837,8.955,-0.825,0.565,"Freefall"],[16.095,96.732,63.78,-25.724,2.199,-11.631,-40.195,8.319,-0.813,0.582,"Landed"],[16.13,96.347,63.264,-25.443,2.206,-11.512,0.177,8.481,-0.805,0.593,"Running"],[16.164,95.917,63.118,-25.123,2.22,-11.399,-7.181,8.634,-0.797,0.605,"Running"],[16.2,95.538,63.305,-24.833,2.234,-11.334,52.182,8.721,-0.788,0.616,"Jumping"],[16.234,95.127,64.922,-24.506,2.262,-12.358,45.642,10.16,-0.771,0.637,"Freefall"],[16.268,94.716,66.32,-24.166,2.262,-12.328,39.102,10.198,-0.771,0.637,"Freefall"],[16.302,94.256,67.633,-23.781,2.269,-12.257,31.745,10.284,-0.766,0.643,"Freefall"],[16.339,93.796,68.671,-23.396,2.269,-12.257,24.387,10.284,-0.766,0.643,"Freefall"],[16.374,93.388,69.361,-23.053,2.269,-12.257,17.847,10.284,-0.766,0.643,"Freefall"],[16.412,92.928,69.877,-22.667,2.269,-12.257,10.49,10.284,-0.766,0.643,"Freefall"],[16.446,92.468,70.117,-22.282,2.269,-12.257,3.132,10.284,-0.766,0.643,"Freefall"],[16.481,92.06,70.099,-21.939,2.269,-12.257,-3.408,10.284,-0.766,0.643,"Freefall"],[16.52,91.651,69.863,-21.596,2.269,-12.257,-9.948,10.284,-0.766,0.643,"Freefall"],[16.554,91.191,69.336,-21.21,2.269,-12.257,-17.305,10.284,-0.766,0.643,"Freefall"],[16.59,90.732,68.534,-20.825,2.269,-12.257,-24.663,10.284,-0.766,0.643,"Freefall"],[16.63,90.272,67.456,-20.439,2.269,-12.257,-32.02,10.284,-0.766,0.643,"Freefall"],[16.664,89.864,66.266,-20.096,2.269,-12.257,-38.56,10.284,-0.766,0.643,"Freefall"],[16.698,89.404,64.667,-19.711,2.269,-12.257,-45.918,10.284,-0.766,0.643,"Freefall"],[16.734,88.995,63.013,-19.368,2.269,-12.257,-52.458,10.284,-0.766,0.643,"Freefall"],[16.775,88.485,60.64,-18.939,2.269,-12.257,-60.633,10.284,-0.766,0.643,"Freefall"],[16.809,88.076,58.497,-18.596,2.269,-12.257,-67.173,10.284,-0.766,0.643,"Freefall"],[16.844,87.616,55.824,-18.212,2.262,-12.325,-74.53,10.203,-0.771,0.637,"Freefall"],[16.877,87.203,53.218,-17.874,2.248,-12.459,-81.07,10.038,-0.779,0.627,"Freefall"],[16.915,86.732,50.024,-17.503,2.227,-12.667,-88.427,9.775,-0.792,0.61,"Freefall"],[16.949,86.305,46.954,-17.183,2.193,-12.877,-94.967,9.497,-0.805,0.593,"Freefall"],[16.984,85.873,43.666,-16.877,2.157,-12.377,-101.507,8.459,-0.829,0.559,"Landed"],[17.019,85.419,41.156,-16.583,2.129,-12.164,4.982,7.722,-0.844,0.536,"Landed"],[17.053,85.006,41.375,-16.325,2.122,-12.377,2.198,7.631,-0.852,0.524,"Running"],[17.088,84.597,41.36,-16.073,2.122,-12.281,-0.816,7.555,-0.852,0.524,"Running"],[17.129,84.085,41.24,-15.759,2.122,-12.281,-6.45,7.555,-0.852,0.524,"Running"],[17.162,83.665,40.903,-15.5,2.122,-12.284,-12.99,7.557,-0.852,0.524,"Running"],[17.198,83.197,40.262,-15.205,2.15,-12.216,-20.348,7.972,-0.837,0.548,"Running"],[17.234,82.798,40.113,-14.937,2.185,-11.833,1.75,8.17,-0.821,0.571,"Running"],[17.27,82.36,40.15,-14.623,2.206,-11.571,-0.226,8.506,-0.805,0.593,"Running"],[17.304,81.976,40.019,-14.338,2.213,-11.496,-6.824,8.599,-0.801,0.599,"Running"],[17.338,81.586,39.669,-14.043,2.22,-11.8,-13.364,8.955,-0.797,0.605,"Running"],[17.372,81.197,39.101,-13.748,2.22,-11.471,-19.904,8.707,-0.797,0.605,"Running"],[17.413,80.72,38.743,-13.387,2.22,-11.432,-2.618,8.677,-0.797,0.605,"Running"],[17.447,80.286,38.706,-13.049,2.248,-11.248,-4.179,8.911,-0.784,0.621,"Running"],[17.482,79.91,38.463,-12.735,2.297,-11.608,-6.022,10.115,-0.752,0.659,"Running"],[17.519,79.486,39.888,-12.346,2.366,-11.434,48.095,11.15,-0.714,0.7,"Freefall"],[17.554,79.121,41.369,-11.957,2.415,-10.717,41.555,11.881,-0.669,0.743,"Freefall"],[17.589,78.726,42.774,-11.506,2.436,-10.457,34.197,12.11,-0.653,0.757,"Freefall"],[17.627,78.34,43.903,-11.047,2.457,-10.204,26.84,12.324,-0.637,0.77,"Freefall"],[17.662,78.005,44.675,-10.631,2.478,-9.944,20.3,12.535,-0.621,0.784,"Freefall"],[17.697,77.641,45.283,-10.155,2.499,-9.598,12.942,12.802,-0.599,0.801,"Freefall"],[17.733,77.324,45.592,-9.726,2.52,-9.41,6.402,12.94,-0.588,0.809,"Freefall"],[17.769,76.974,45.679,-9.238,2.527,-9.314,-0.955,13.009,-0.582,0.813,"Freefall"],[17.803,76.667,45.524,-8.802,2.527,-9.223,-7.495,13.074,-0.576,0.817,"Freefall"],[17.838,76.321,45.09,-8.312,2.527,-9.223,-14.853,13.074,-0.576,0.817,"Freefall"],[17.873,76.013,44.472,-7.876,2.527,-9.223,-21.393,13.074,-0.576,0.817,"Landed"],[17.907,75.705,43.636,-7.441,2.52,-9.301,-27.933,13.018,-0.582,0.813,"Landed"],[17.942,75.391,44.614,-7.01,2.486,-9.601,49.73,12.798,-0.605,0.797,"Freefall"],[17.976,75.012,46.326,-6.545,2.376,-10.653,42.372,11.937,-0.669,0.743,"Freefall"],[18.012,74.612,47.615,-6.194,2.099,-13.075,35.832,9.2,-0.829,0.559,"Freefall"],[18.047,74.135,48.687,-5.964,1.768,-15.161,29.292,5.012,-0.963,0.269,"Freefall"],[18.082,73.544,49.632,-5.886,1.483,-15.965,21.935,-0.266,-0.998,-0.056,"Freefall"],[18.122,72.892,50.359,-6.012,1.265,-15.338,13.76,-4.55,-0.957,-0.289,"Freefall"],[18.156,72.389,50.695,-6.189,1.181,-14.93,7.22,-5.751,-0.932,-0.362,"Freefall"],[18.19,71.906,50.813,-6.414,1.049,-14.161,0.68,-7.445,-0.883,-0.469,"Freefall"],[18.226,71.404,50.685,-6.741,0.902,-12.854,-6.678,-9.525,-0.801,-0.599,"Freefall"],[18.261,70.999,50.34,-7.088,0.797,-11.702,-13.218,-10.91,-0.729,-0.685,"Freefall"],[18.295,70.631,49.777,-7.474,0.684,-10.506,-19.758,-12.066,-0.653,-0.757,"Landed"],[18.329,70.311,49.05,-7.9,0.579,-8.976,-13.174,-13.243,-0.553,-0.833,"Running"],[18.365,69.995,49.092,-8.409,0.524,-8.196,2.266,-13.741,-0.512,-0.859,"Running"],[18.399,69.737,49.136,-8.876,0.468,-7.353,0.765,-14.21,-0.457,-0.889,"Running"],[18.434,69.498,49.169,-9.353,0.454,-7.053,1.05,-14.361,-0.438,-0.899,"Running"],[18.469,69.235,49.214,-9.892,0.454,-7.014,1.129,-14.381,-0.438,-0.899,"Running"],[18.505,69.001,49.251,-10.371,0.454,-7.014,1.315,-14.381,-0.438,-0.899,"Running"],[18.538,68.738,49.29,-10.911,0.454,-7.014,0.608,-14.381,-0.438,-0.899,"Running"],[18.574,68.504,49.301,-11.39,0.454,-7.014,0.185,-14.381,-0.438,-0.899,"Running"],[18.609,68.27,49.304,-11.869,0.454,-7.014,0.055,-14.381,-0.438,-0.899,"Running"],[18.643,68.007,49.305,-12.409,0.454,-7.014,0.014,-14.381,-0.438,-0.899,"Running"],[18.679,67.774,49.305,-12.888,0.454,-7.014,0.004,-14.381,-0.438,-0.899,"Running"],[18.718,67.481,49.305,-13.487,0.454,-7.014,0.001,-14.381,-0.438,-0.899,"Running"],[18.754,67.248,49.305,-13.967,0.454,-7.014,0,-14.381,-0.438,-0.899,"Running"],[18.788,67.014,49.305,-14.446,0.454,-7.014,0,-14.381,-0.438,-0.899,"Running"],[18.824,66.751,50.78,-14.985,0.454,-7.014,48.095,-14.381,-0.438,-0.899,"Freefall"],[18.859,66.517,52.26,-15.465,0.454,-7.014,41.555,-14.381,-0.438,-0.899,"Freefall"],[18.895,66.254,53.665,-16.004,0.454,-7.014,34.197,-14.381,-0.438,-0.899,"Freefall"],[18.929,66.02,54.683,-16.483,0.454,-7.014,27.657,-14.381,-0.438,-0.899,"Freefall"],[18.97,65.728,55.648,-17.082,0.454,-7.014,19.482,-14.381,-0.438,-0.899,"Freefall"],[19.004,65.494,56.174,-17.562,0.454,-7.014,12.942,-14.381,-0.438,-0.899,"Freefall"],[19.044,65.198,56.526,-18.159,0.474,-7.212,4.767,-14.283,-0.451,-0.893,"Freefall"],[19.08,64.951,56.563,-18.632,0.496,-7.506,-1.773,-14.13,-0.469,-0.883,"Freefall"],[19.116,64.666,56.343,-19.16,0.496,-7.61,-9.13,-14.075,-0.476,-0.88,"Freefall"],[19.15,64.412,55.916,-19.629,0.496,-7.61,-15.67,-14.075,-0.476,-0.88,"Freefall"],[19.185,64.157,55.271,-20.097,0.503,-7.703,-22.21,-14.024,-0.482,-0.876,"Freefall"],[19.225,63.836,54.158,-20.681,0.503,-7.708,-30.385,-14.021,-0.482,-0.876,"Freefall"],[19.26,63.547,52.866,-21.207,0.503,-7.708,-37.743,-14.021,-0.482,-0.876,"Freefall"],[19.295,63.29,51.485,-21.675,0.503,-7.708,-44.283,-14.021,-0.482,-0.876,"Freefall"],[19.33,63.033,49.886,-22.142,0.503,-7.708,-50.823,-14.021,-0.482,-0.876,"Freefall"],[19.365,62.744,47.827,-22.668,0.503,-7.708,-58.18,-14.021,-0.482,-0.876,"Freefall"],[19.4,62.487,46.35,-23.135,0.503,-7.708,-4.225,-14.021,-0.482,-0.876,"Landed"],[19.435,62.231,46.526,-23.603,0.503,-7.708,5.009,-14.021,-0.482,-0.876,"Running"],[19.474,61.909,46.633,-24.187,0.503,-7.708,1.216,-14.021,-0.482,-0.876,"Running"],[19.51,61.62,46.656,-24.713,0.503,-7.708,0.311,-14.021,-0.482,-0.876,"Running"],[19.546,61.363,46.662,-25.18,0.503,-7.708,0.092,-14.021,-0.482,-0.876,"Running"],[19.58,61.106,46.663,-25.647,0.503,-7.708,0.027,-14.021,-0.482,-0.876,"Running"],[19.615,60.817,46.664,-26.173,0.503,-7.708,0.007,-14.021,-0.482,-0.876,"Running"],[19.65,60.56,46.664,-26.641,0.503,-7.708,0.002,-14.021,-0.482,-0.876,"Running"],[19.685,60.304,46.671,-27.108,0.503,-7.708,1.715,-14.021,-0.482,-0.876,"Running"],[19.721,60.015,46.778,-27.634,0.503,-7.708,3.292,-14.021,-0.482,-0.876,"Running"],[19.755,59.761,47.127,-28.103,0.468,-7.526,53,-14.12,-0.463,-0.886,"Jumping"],[19.791,59.493,48.961,-28.64,0.433,-6.831,45.642,-14.469,-0.426,-0.905,"Freefall"],[19.83,59.22,50.675,-29.248,0.412,-6.407,37.467,-14.661,-0.4,-0.916,"Freefall"],[19.865,59.01,51.802,-29.738,0.398,-6.303,30.927,-14.706,-0.394,-0.919,"Freefall"],[19.899,58.808,52.71,-30.232,0.364,-5.811,24.387,-14.907,-0.362,-0.932,"Freefall"],[19.935,58.625,53.4,-30.733,0.335,-5.303,17.847,-15.096,-0.329,-0.944,"Freefall"],[19.968,58.432,53.916,-31.301,0.321,-5.052,10.49,-15.181,-0.316,-0.949,"Freefall"],[20.002,58.268,54.143,-31.808,0.294,-4.761,3.95,-15.275,-0.296,-0.955,"Freefall"],[20.039,58.123,54.152,-32.321,0.238,-4.066,-2.59,-15.474,-0.249,-0.969,"Freefall"],[20.08,57.976,53.857,-32.972,0.189,-3.225,-10.765,-15.672,-0.201,-0.98,"Freefall"],[20.116,57.871,53.3,-33.562,0.126,-2.381,-18.123,-15.821,-0.146,-0.989,"Landed"],[20.151,57.816,52.624,-34.092,0.042,-1.143,-12.404,-15.958,-0.063,-0.998,"Running"],[20.187,57.798,52.66,-34.692,0,-0.14,2.04,-15.999,-0.007,-1,"Running"],[20.225,57.805,52.702,-35.292,-0.035,0.399,0.595,-15.995,0.028,-1,"Running"],[20.26,57.831,52.709,-35.825,-0.091,1.1,-0.611,-15.962,0.084,-0.996,"Running"],[20.294,57.873,52.533,-36.423,-0.119,1.116,-7.968,-15.961,0.118,-0.993,"Running"],[20.329,57.91,52.145,-36.955,-0.133,1.116,-14.508,-15.961,0.132,-0.991,"Running"],[20.364,57.947,51.539,-37.487,-0.133,1.116,-21.048,-15.961,0.132,-0.991,"Running"],[20.398,58.024,50.596,-38.082,-0.139,2.116,-28.406,-15.859,0.132,-0.991,"Freefall"],[20.435,58.1,49.527,-38.61,-0.147,2.337,-34.946,-15.828,0.146,-0.989,"Freefall"],[20.469,58.194,48.063,-39.203,-0.181,2.757,-42.303,-15.761,0.174,-0.985,"Freefall"],[20.504,58.294,46.53,-39.727,-0.195,3.067,-48.843,-15.703,0.194,-0.981,"Landed"],[20.546,58.429,46.321,-40.379,-0.223,3.429,6.146,-15.628,0.215,-0.977,"Running"],[20.586,58.582,46.459,-41.028,-0.244,3.855,1.604,-15.529,0.242,-0.97,"Running"],[20.621,58.711,46.488,-41.546,-0.244,3.871,0.479,-15.525,0.242,-0.97,"Running"],[20.656,58.856,46.497,-42.128,-0.244,3.871,0.122,-15.525,0.242,-0.97,"Running"],[20.69,58.985,46.499,-42.645,-0.244,3.871,0.036,-15.525,0.242,-0.97,"Running"],[20.726,59.116,46.5,-43.162,-0.258,4.046,0.011,-15.48,0.255,-0.967,"Running"],[20.767,59.29,46.428,-43.806,-0.272,4.195,-4.899,-15.44,0.269,-0.963,"Running"],[20.802,59.445,46.091,-44.366,-0.279,4.116,-12.257,-14.74,0.276,-0.961,"Running"],[20.839,59.591,47.342,-44.869,-0.293,4.516,48.912,-15.344,0.282,-0.959,"Freefall"],[20.873,59.766,49.023,-45.443,-0.307,4.73,41.555,-15.285,0.296,-0.955,"Freefall"],[20.908,59.927,50.285,-45.951,-0.307,4.838,35.015,-15.251,0.302,-0.953,"Freefall"],[20.943,60.088,51.33,-46.459,-0.307,4.838,28.475,-15.251,0.302,-0.953,"Freefall"],[20.984,60.29,52.329,-47.095,-0.307,4.838,20.3,-15.251,0.302,-0.953,"Freefall"],[21.018,60.471,52.937,-47.667,-0.307,4.838,12.942,-15.251,0.302,-0.953,"Freefall"],[21.052,60.612,53.219,-48.112,-0.307,4.838,7.22,-15.251,0.302,-0.953,"Freefall"],[21.086,60.794,53.337,-48.683,-0.307,4.838,-0.138,-15.251,0.302,-0.953,"Freefall"],[21.121,60.955,53.209,-49.192,-0.307,4.838,-6.678,-15.251,0.302,-0.953,"Freefall"],[21.156,61.136,52.806,-49.764,-0.307,4.838,-14.035,-15.251,0.302,-0.953,"Freefall"],[21.189,61.298,52.215,-50.272,-0.307,4.838,-20.575,-15.251,0.302,-0.953,"Freefall"],[21.227,61.479,51.29,-50.844,-0.307,4.838,-27.933,-15.251,0.302,-0.953,"Freefall"],[21.262,61.64,50.237,-51.352,-0.307,4.838,-34.473,-15.251,0.302,-0.953,"Freefall"],[21.296,61.822,48.791,-51.924,-0.307,4.838,-41.83,-15.251,0.302,-0.953,"Freefall"],[21.331,61.963,47.475,-52.369,-0.307,4.838,-47.553,-15.251,0.302,-0.953,"Freefall"],[21.365,62.144,45.539,-52.941,-0.307,4.838,-54.91,-15.251,0.302,-0.953,"Freefall"],[21.399,62.306,43.586,-53.449,-0.307,4.838,-61.45,-15.251,0.302,-0.953,"Freefall"],[21.435,62.487,41.128,-54.021,-0.307,4.838,-68.808,-15.251,0.302,-0.953,"Freefall"],[21.469,62.648,38.712,-54.53,-0.307,4.838,-75.348,-15.251,0.302,-0.953,"Freefall"],[21.504,62.81,36.078,-55.038,-0.307,4.838,-81.887,-15.251,0.302,-0.953,"Freefall"],[21.538,62.971,33.226,-55.546,-0.307,4.838,-88.427,-15.251,0.302,-0.953,"Freefall"],[21.573,63.132,30.155,-56.055,-0.307,4.772,-94.967,-15.272,0.296,-0.955,"Freefall"],[21.609,63.31,26.441,-56.628,-0.305,4.732,-102.325,-15.284,0.296,-0.955,"Freefall"],[21.643,63.48,22.45,-57.203,-0.301,4.518,-109.682,-15.349,0.282,-0.959,"Freefall"],[21.679,63.631,18.672,-57.715,-0.297,4.518,-116.222,-15.349,0.282,-0.959,"Freefall"],[21.718,63.819,17.398,-58.354,-0.294,4.516,-0.046,-15.349,0.255,-0.967,"Landed"],[21.753,63.959,17.347,-58.83,-0.292,3.675,-4.09,-12.491,0.235,-0.972,"Running"],[21.787,64.057,17.088,-59.161,-0.292,2.33,-10.63,-7.919,0.222,-0.975,"Running"],[21.823,64.143,16.536,-59.486,-0.278,2.622,-17.987,-10.898,0.208,-0.978,"Freefall"],[21.858,64.244,15.814,-59.941,-0.261,3.305,-24.527,-15.557,0.208,-0.978,"Landed"],[21.893,64.355,14.939,-60.462,-0.248,3.321,-15.36,-15.652,0.208,-0.978,"Landed"],[21.933,64.508,15.03,-61.18,-0.235,3.323,2.291,-15.651,0.208,-0.978,"Running"],[21.967,64.619,15.069,-61.701,-0.229,3.324,0.705,-15.651,0.208,-0.978,"Running"],[22.002,64.729,15.081,-62.223,-0.224,3.325,0.204,-15.651,0.208,-0.978,"Running"],[22.038,64.84,15.084,-62.745,-0.221,3.325,0.058,-15.651,0.208,-0.978,"Running"],[22.073,64.979,15.085,-63.397,-0.217,3.326,0.012,-15.651,0.208,-0.978,"Running"],[22.109,65.09,15.085,-63.919,-0.215,3.326,0.004,-15.65,0.208,-0.978,"Running"],[22.144,65.201,15.085,-64.44,-0.214,3.326,0.001,-15.65,0.208,-0.978,"Running"],[22.179,65.312,15.085,-64.962,-0.213,3.326,0,-15.65,0.208,-0.978,"Running"],[22.219,65.45,15.085,-65.614,-0.212,3.327,0,-15.65,0.208,-0.978,"Running"],[22.253,65.561,15.085,-66.136,-0.211,3.327,0,-15.65,0.208,-0.978,"Running"],[22.288,65.672,15.085,-66.657,-0.211,3.327,0,-15.65,0.208,-0.978,"Running"],[22.323,65.811,15.085,-67.309,-0.21,3.327,0,-15.65,0.208,-0.978,"Running"],[22.357,65.922,15.085,-67.831,-0.21,3.327,0,-15.65,0.208,-0.978,"Running"],[22.391,66.033,15.08,-68.353,-0.21,3.327,0.164,-15.65,0.208,-0.978,"Running"],[22.428,66.143,15.084,-68.874,-0.21,3.327,0.072,-15.65,0.208,-0.978,"Running"],[22.462,66.254,15.085,-69.396,-0.21,3.327,0.021,-15.65,0.208,-0.978,"Running"],[22.498,66.393,15.085,-70.048,-0.21,3.327,0.004,-15.65,0.208,-0.978,"Running"],[22.538,66.504,15.085,-70.57,-0.21,3.327,0.001,-15.65,0.208,-0.978,"Running"],[22.572,66.642,15.1,-71.222,-0.21,3.327,0.575,-15.65,0.208,-0.978,"Running"],[22.609,66.753,15.135,-71.744,-0.21,3.327,1.232,-15.65,0.208,-0.978,"Running"],[22.643,66.864,15.18,-72.265,-0.21,3.327,1.59,-15.65,0.208,-0.978,"Running"],[22.679,66.975,15.238,-72.787,-0.21,3.327,1.743,-15.65,0.208,-0.978,"Running"],[22.718,67.114,15.288,-73.439,-0.209,3.327,0.995,-15.65,0.208,-0.978,"Running"],[22.754,67.194,15.317,-73.817,-0.209,0.879,0.732,-4.135,0,0,"Running"],[22.794,67.195,15.332,-73.822,-0.209,0,0.177,0,0,0,"Running"]]]==] },
		{ name = "Rockwall", frames = [==[[[0,173.869,15.869,11.506,0.901,0,0,0,0,0,"Running"],[0.033,173.723,15.869,11.39,0.901,-11.297,0,-8.954,-0.784,-0.621,"Running"],[0.069,173.203,15.869,10.978,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.109,172.785,15.869,10.646,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.142,172.367,15.869,10.315,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.177,171.844,15.869,9.901,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.212,171.426,15.869,9.57,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.247,171.008,15.869,9.238,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.282,170.59,15.869,8.907,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.319,170.068,15.869,8.493,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.353,169.65,15.869,8.162,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.388,169.336,15.869,7.913,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.422,168.814,15.869,7.499,0.901,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.456,168.395,15.869,7.17,0.908,-12.608,0,-9.851,-0.788,-0.616,"Running"],[0.491,167.922,15.869,6.8,0.908,-12.608,0,-9.851,-0.788,-0.616,"Running"],[0.525,167.502,15.869,6.472,0.908,-12.608,0,-9.851,-0.788,-0.616,"Running"],[0.561,167.081,15.869,6.143,0.908,-12.608,0,-9.851,-0.788,-0.616,"Running"],[0.596,166.608,15.869,5.774,0.908,-12.608,0,-9.851,-0.788,-0.616,"Running"],[0.631,166.188,15.869,5.446,0.908,-12.608,0,-9.851,-0.788,-0.616,"Running"],[0.667,165.711,15.869,5.082,0.935,-12.81,0,-9.587,-0.801,-0.599,"Running"],[0.701,165.28,15.869,4.767,0.949,-12.944,0,-9.405,-0.809,-0.588,"Running"],[0.735,164.845,15.869,4.459,0.963,-13.135,0,-9.137,-0.821,-0.571,"Running"],[0.77,164.351,15.869,4.119,0.97,-13.202,0,-9.04,-0.825,-0.565,"Running"],[0.81,163.854,15.869,3.783,0.977,-13.265,0,-8.947,-0.829,-0.559,"Running"],[0.844,163.412,15.869,3.485,0.977,-13.265,0,-8.947,-0.829,-0.559,"Running"],[0.879,162.914,15.869,3.149,0.977,-13.265,0,-8.947,-0.829,-0.559,"Running"],[0.914,162.471,15.869,2.852,0.984,-13.323,0,-8.859,-0.833,-0.553,"Running"],[0.95,162.027,15.869,2.557,0.984,-13.327,0,-8.854,-0.833,-0.553,"Running"],[0.986,161.527,15.869,2.225,0.984,-13.327,0,-8.854,-0.833,-0.553,"Running"],[1.02,161.028,15.869,1.893,0.984,-13.327,0,-8.854,-0.833,-0.553,"Running"],[1.054,160.583,15.869,1.598,0.984,-13.327,0,-8.854,-0.833,-0.553,"Running"],[1.089,160.139,15.869,1.302,0.984,-13.327,0,-8.854,-0.833,-0.553,"Running"],[1.129,159.584,15.869,0.933,0.977,-13.327,0,-8.854,-0.833,-0.553,"Running"],[1.164,159.142,15.869,0.635,0.977,-13.265,0,-8.947,-0.829,-0.559,"Running"],[1.198,158.645,15.869,0.298,0.963,-13.202,0,-9.039,-0.825,-0.565,"Running"],[1.232,158.207,15.869,-0.006,0.963,-13.138,0,-9.131,-0.821,-0.571,"Running"],[1.269,157.771,15.869,-0.313,0.956,-13.074,0,-9.223,-0.817,-0.576,"Running"],[1.305,157.281,15.869,-0.659,0.956,-13.074,0,-9.223,-0.817,-0.576,"Running"],[1.339,156.845,15.869,-0.966,0.956,-13.074,0,-9.223,-0.817,-0.576,"Running"],[1.375,156.355,15.869,-1.312,0.956,-13.074,0,-9.223,-0.817,-0.576,"Running"],[1.413,155.865,15.869,-1.658,0.956,-13.074,0,-9.223,-0.817,-0.576,"Running"],[1.447,155.429,15.869,-1.966,0.949,-13.019,0,-9.301,-0.813,-0.582,"Running"],[1.484,154.943,15.869,-2.317,0.942,-12.944,0,-9.404,-0.809,-0.588,"Running"],[1.518,154.511,15.869,-2.63,0.942,-12.944,0,-9.405,-0.809,-0.588,"Running"],[1.552,154.026,15.869,-2.983,0.942,-12.944,0,-9.405,-0.809,-0.588,"Running"],[1.589,153.594,15.869,-3.297,0.942,-12.944,0,-9.405,-0.809,-0.588,"Running"],[1.624,153.163,15.869,-3.61,0.949,-12.985,0,-9.348,-0.813,-0.582,"Running"],[1.658,152.675,15.869,-3.959,0.949,-13.01,0,-9.314,-0.813,-0.582,"Running"],[1.693,152.239,15.869,-4.267,0.963,-13.129,0,-9.144,-0.821,-0.571,"Running"],[1.728,151.801,15.869,-4.571,0.97,-13.178,0,-9.074,-0.825,-0.565,"Running"],[1.763,151.303,15.869,-4.906,0.991,-13.325,0,-8.856,-0.833,-0.553,"Running"],[1.797,150.856,15.869,-5.197,1.005,-13.449,0,-8.668,-0.841,-0.542,"Running"],[1.83,150.406,15.869,-5.482,1.012,-13.56,0,-8.492,-0.848,-0.53,"Running"],[1.865,149.953,15.869,-5.764,1.019,-13.625,0,-8.389,-0.852,-0.524,"Running"],[1.899,149.44,15.869,-6.076,1.033,-13.735,0,-8.207,-0.859,-0.512,"Running"],[1.935,148.981,15.869,-6.347,1.04,-13.8,0,-8.097,-0.863,-0.506,"Running"],[1.969,148.521,15.869,-6.617,1.04,-13.8,0,-8.097,-0.863,-0.506,"Running"],[2.006,148.002,15.869,-6.919,1.054,-13.856,0,-8.001,-0.866,-0.5,"Running"],[2.041,147.479,15.869,-7.212,1.075,-14.019,0,-7.711,-0.876,-0.482,"Running"],[2.077,147.01,15.869,-7.466,1.089,-14.107,0,-7.548,-0.883,-0.469,"Running"],[2.115,146.476,16.939,-7.739,1.124,-14.357,49.73,-7.062,-0.899,-0.438,"Freefall"],[2.149,145.932,18.651,-7.993,1.158,-14.569,42.372,-6.613,-0.911,-0.413,"Freefall"],[2.186,145.44,19.94,-8.197,1.214,-14.897,35.832,-5.837,-0.932,-0.362,"Freefall"],[2.22,144.874,21.131,-8.396,1.263,-15.21,28.475,-4.964,-0.951,-0.309,"Freefall"],[2.255,144.364,21.957,-8.555,1.271,-15.284,21.935,-4.731,-0.955,-0.296,"Freefall"],[2.291,143.853,22.566,-8.706,1.319,-15.426,15.395,-4.248,-0.965,-0.262,"Freefall"],[2.326,143.267,22.99,-8.831,1.443,-15.801,8.037,-2.508,-0.988,-0.153,"Freefall"],[2.367,142.603,23.138,-8.896,1.501,-15.952,-0.138,-1.233,-0.997,-0.077,"Freefall"],[2.402,142.153,23.432,-8.926,1.536,-6.091,12.508,-0.39,0,0,"Landed"],[2.436,142.418,23.682,-8.928,1.613,15.671,4.374,-0.307,1,-0.028,"Running"],[2.471,143.016,23.732,-8.961,1.669,15.968,-1.682,-1.004,0.996,-0.091,"Running"],[2.507,143.548,23.808,-8.995,1.71,15.968,53,-1.005,0.991,-0.132,"Jumping"],[2.541,144.091,25.642,-9.069,1.762,12.299,45.642,-1.713,0,0,"Freefall"],[2.574,144.412,27.041,-9.113,1.766,7.588,39.102,-0.992,-0.981,0.194,"Freefall"],[2.609,144.577,28.222,-9.131,1.766,2.894,32.562,-0.166,-0.981,0.194,"Freefall"],[2.65,144.563,29.391,-9.114,1.766,-2.974,24.387,0.868,-0.981,0.194,"Freefall"],[2.686,144.381,30.066,-9.07,1.766,-6.501,13.999,1.46,-0.981,0.194,"Climbing"],[2.721,144.252,30.446,-9.041,1.766,-1.85,11.201,0.416,-0.981,0.194,"Climbing"],[2.756,144.239,30.863,-9.039,1.829,-0.58,10.382,0.145,-0.97,0.242,"Running"],[2.791,144.134,31.086,-9.01,1.864,-5.167,3.842,1.44,-0.959,0.282,"Freefall"],[2.825,143.834,31.077,-8.92,1.919,-10.222,-3.515,3.222,-0.944,0.329,"Freefall"],[2.861,143.459,30.937,-8.781,1.979,-9.429,1.787,4.098,-0.919,0.394,"Freefall"],[2.901,142.92,31.861,-8.544,1.99,-14.4,37.222,6.57,-0.914,0.407,"Landed"],[2.935,142.373,32.649,-8.299,1.99,-14.656,11.159,6.495,-0.914,0.407,"Running"],[2.971,141.886,32.849,-8.083,1.99,-14.61,3.338,6.51,-0.914,0.407,"Running"],[3.01,141.277,32.916,-7.811,1.99,-14.617,0.731,6.508,-0.914,0.407,"Running"],[3.045,140.786,32.929,-7.602,1.934,-14.856,0.217,5.94,-0.93,0.368,"Running"],[3.081,140.278,32.932,-7.443,1.724,-15.596,0.064,3.542,-0.98,0.201,"Running"],[3.117,139.683,34.017,-7.372,1.564,-15.961,50.547,0.709,-1,0.007,"Freefall"],[3.153,139.15,35.579,-7.388,1.487,-15.972,44.007,-0.948,-0.998,-0.063,"Freefall"],[3.192,138.487,37.225,-7.456,1.432,-15.877,35.832,-1.983,-0.992,-0.125,"Freefall"],[3.228,137.96,38.297,-7.537,1.376,-15.766,29.292,-2.724,-0.985,-0.174,"Freefall"],[3.262,137.44,39.151,-7.653,1.285,-15.475,22.752,-4.059,-0.965,-0.262,"Freefall"],[3.297,136.869,39.851,-7.839,1.181,-14.975,15.395,-5.632,-0.935,-0.355,"Freefall"],[3.332,136.322,40.275,-8.084,1.111,-14.391,8.037,-6.993,-0.899,-0.438,"Freefall"],[3.367,135.85,40.42,-8.332,1.062,-14.031,1.497,-7.689,-0.876,-0.482,"Freefall"],[3.402,135.385,40.348,-8.594,1.054,-13.912,-5.043,-7.903,-0.869,-0.494,"Freefall"],[3.436,134.921,40.057,-8.857,1.054,-13.912,-11.583,-7.903,-0.869,-0.494,"Freefall"],[3.471,134.404,39.469,-9.161,1.026,-13.688,-18.94,-8.284,-0.855,-0.518,"Freefall"],[3.506,134.018,38.715,-9.487,1,-9.858,-25.48,-11.113,-0.239,-0.971,"Freefall"],[3.54,133.765,37.743,-9.912,1.011,-4.79,-32.02,-14.865,-0.239,-0.971,"Landed"],[3.581,133.603,36.599,-10.558,1.026,-3.816,-1.147,-15.539,-0.239,-0.971,"Landed"],[3.617,133.46,38.101,-11.139,0.982,-3.817,48.095,-15.538,-0.239,-0.971,"Freefall"],[3.65,133.33,39.582,-11.654,0.974,-3.817,41.555,-15.539,-0.239,-0.971,"Freefall"],[3.685,133.201,40.844,-12.169,1,-3.819,35.015,-15.54,-0.239,-0.971,"Freefall"],[3.719,133.072,41.889,-12.684,0.986,-3.75,28.475,-15.556,-0.232,-0.973,"Freefall"],[3.753,132.932,42.406,-13.159,0.963,-3.192,-3.842,-10.985,-0.198,-0.98,"Landed"],[3.791,132.834,42.396,-13.741,0.914,-2.496,0.126,-15.573,-0.143,-0.99,"Landed"],[3.825,132.77,42.399,-14.269,0.88,-1.674,0.051,-15.986,-0.108,-0.994,"Running"],[3.861,132.731,42.4,-14.801,0.803,-0.718,0.015,-15.976,-0.038,-0.999,"Running"],[3.899,132.735,42.4,-15.468,0.761,0.389,0.003,-15.996,0.024,-1,"Running"],[3.933,132.748,42.401,-16.001,0.761,0.391,0.001,-15.995,0.024,-1,"Running"],[3.969,132.74,42.401,-16.534,0.901,-1.188,0,-15.953,-0.087,-0.996,"Running"],[4.005,132.625,42.839,-17.107,0.963,-5.168,52.182,-14.105,-0.817,-0.576,"Jumping"],[4.04,132.337,44.642,-17.575,1.046,-9.646,44.825,-11.158,-0.855,-0.518,"Freefall"],[4.074,132.27,45.927,-17.671,1.232,-1.054,33.307,0.466,-0.915,0.404,"Freefall"],[4.11,132.298,46.876,-17.505,1.412,-0.978,25.175,6.507,-0.839,0.545,"Freefall"],[4.144,132.175,47.593,-17.272,1.408,-5.677,18.635,7.416,-0.831,0.556,"Freefall"],[4.179,131.956,48.084,-16.961,1.456,-6.341,11.465,11.786,-0.803,0.596,"Freefall"],[4.219,131.645,48.368,-16.427,1.485,-9.042,3.087,12.406,-0.782,0.624,"Freefall"],[4.254,131.251,48.549,-16.011,1.423,-10.999,8.399,10.57,-0.782,0.624,"Landed"],[4.29,130.948,48.726,-15.615,1.418,-11.018,3.247,10.284,-0.782,0.624,"Running"],[4.325,130.739,48.793,-15.097,1.456,-1.936,1.018,15.741,-0.111,0.994,"Running"],[4.359,130.674,49.886,-14.569,1.453,-2.272,50.547,15.834,-0.146,0.989,"Freefall"],[4.4,130.761,51.591,-14.421,1.431,2.38,34.489,-0.126,-0.827,0.562,"Freefall"],[4.434,130.803,52.607,-14.364,1.443,1.997,26.814,1.35,-0.187,0.982,"Freefall"],[4.47,130.883,53.359,-14.311,1.415,3.083,19.508,1.995,-0.187,0.982,"Freefall"],[4.506,130.955,53.937,-14.14,1.449,0.882,12.15,6.895,-0.187,0.982,"Freefall"],[4.54,130.943,54.24,-13.785,1.449,-1.304,4.792,11.804,-0.187,0.982,"Freefall"],[4.575,130.865,54.425,-13.316,1.413,-2.977,19.753,15.712,-0.187,0.982,"Landed"],[4.61,130.699,55.031,-12.836,1.39,-11.199,12.149,10.364,-0.823,0.568,"Landed"],[4.644,130.212,55.268,-12.489,1.396,-13.106,3.233,9.177,-0.819,0.574,"Running"],[4.679,129.83,55.322,-12.222,1.396,-13.106,1.119,9.177,-0.819,0.574,"Running"],[4.712,129.338,55.343,-11.878,1.396,-13.106,0.285,9.177,-0.819,0.574,"Running"],[4.747,128.901,55.348,-11.572,1.389,-13.161,0.085,9.098,-0.823,0.568,"Running"],[4.782,128.458,56.009,-11.275,1.306,-13.337,52.182,8.839,-0.857,0.515,"Jumping"],[4.818,127.934,57.812,-11,1.25,-14.255,44.825,5.812,-0.951,-0.309,"Freefall"],[4.859,127.332,59.492,-10.894,1.125,-14.508,36.65,-0.139,-0.908,-0.419,"Freefall"],[4.894,126.851,60.591,-10.988,1.089,-14.32,30.11,-4.901,-0.886,-0.463,"Freefall"],[4.93,126.32,61.567,-11.25,1.062,-14.039,22.752,-7.673,-0.876,-0.482,"Freefall"],[4.964,125.863,62.203,-11.524,0.985,-13.416,16.212,-8.717,-0.837,-0.548,"Freefall"],[4.997,125.421,62.621,-11.823,0.97,-13.202,9.672,-9.038,-0.825,-0.565,"Freefall"],[5.032,124.981,62.821,-12.124,0.97,-13.202,3.132,-9.039,-0.825,-0.565,"Freefall"],[5.066,124.543,62.802,-12.428,0.929,-12.998,-3.408,-9.33,-0.809,-0.588,"Freefall"],[5.102,124.074,62.521,-12.803,0.824,-12.057,-10.765,-10.516,-0.748,-0.664,"Freefall"],[5.137,123.644,61.964,-13.221,0.768,-11.21,-18.123,-11.417,-0.7,-0.714,"Freefall"],[5.173,123.274,61.238,-13.605,0.754,-10.987,-24.663,-11.631,-0.685,-0.729,"Freefall"],[5.207,123.034,60.293,-13.861,0.754,-1.085,-31.203,-1.155,0,0,"Landed"],[5.241,123.031,59.638,-13.863,0.754,0,1.845,0,0,0,"Running"],[5.275,123.036,61.144,-13.875,0.713,0.439,48.095,-1.6,0.031,-1,"Freefall"],[5.31,123.046,62.625,-14.015,0.739,-0.085,41.555,-6.061,-0.685,-0.729,"Freefall"],[5.344,122.963,63.887,-14.257,0.754,-4.323,35.015,-8.246,-0.685,-0.729,"Freefall"],[5.378,122.702,65.047,-14.618,0.754,-9.09,27.657,-10.703,-0.685,-0.729,"Freefall"],[5.413,122.353,65.847,-15.006,0.706,-10.565,21.117,-12.012,-0.659,-0.752,"Freefall"],[5.448,122.061,66.485,-15.488,0.598,-5.451,13.76,-13.61,0.136,-0.991,"Freefall"],[5.483,121.962,66.821,-15.965,0.583,-0.882,7.22,-14.943,0.143,-0.99,"Freefall"],[5.517,122.005,66.939,-16.482,0.583,2.371,0.68,-15.815,0.15,-0.989,"Freefall"],[5.553,122.071,66.932,-17.005,0.634,-0.794,-0.003,-15.039,-0.593,-0.805,"Landed"],[5.588,122.11,66.718,-17.094,0.642,0.417,-9.972,0.395,0,0,"Running"],[5.624,122.114,66.217,-17.09,0.636,0.064,-11.642,0.034,0,0,"Running"],[5.659,122.114,66.201,-17.09,0.635,-0.004,1.318,-0.003,0,0,"Running"],[5.692,122.122,67.299,-17.084,0.635,0,50.548,0,0,0,"Freefall"],[5.729,122.122,69.041,-17.084,0.635,0,43.19,0,0,0,"Freefall"],[5.764,122.14,70.356,-17.079,0.615,2.461,35.997,0.412,0.805,-0.593,"Freefall"],[5.802,122.309,71.552,-17.139,0.602,6.334,28.64,-3.306,0.805,-0.593,"Freefall"],[5.836,122.623,72.473,-17.337,0.569,10.22,21.282,-7.01,0.805,-0.593,"Freefall"],[5.871,123.019,73.06,-17.624,0.569,12.852,14.742,-9.472,0.805,-0.593,"Freefall"],[5.907,123.498,73.459,-17.977,0.569,12.877,7.385,-9.496,0.805,-0.593,"Freefall"],[5.942,123.923,73.583,-18.291,0.569,12.878,0.845,-9.496,0.805,-0.593,"Freefall"],[5.978,124.352,73.4,-18.607,0.634,12.89,-9.46,-9.505,0.805,-0.593,"Landed"],[6.017,124.887,72.818,-19.004,0.656,12.758,-17.635,-9.656,0.797,-0.605,"Running"],[6.053,125.136,73.975,-19.192,0.67,6.072,48.912,-4.596,0,0,"Freefall"],[6.087,125.158,75.594,-19.168,0.708,-0.392,39.261,0.586,0,0,"Freefall"],[6.123,125.157,76.772,-19.162,0.689,-0.118,31.788,0.721,0.757,-0.653,"Freefall"],[6.157,125.181,77.797,-19.121,0.647,1.505,23.76,0.983,0.757,-0.653,"Freefall"],[6.193,125.236,78.387,-19.093,0.685,0.851,17.124,3.104,0.757,-0.653,"Freefall"],[6.232,125.317,78.913,-19.076,0.693,2.085,8.949,-2.321,0.066,-0.998,"Freefall"],[6.267,125.384,79.096,-19.272,0.667,1.672,1.591,-7.686,0.066,-0.998,"Freefall"],[6.304,125.429,79.931,-19.783,0.717,1.066,25.96,-15.959,0.066,-0.998,"Landed"],[6.338,125.465,80.431,-20.315,0.719,1.061,8.612,-15.965,0.066,-0.998,"Running"],[6.374,125.496,80.586,-20.848,0.789,0.534,2.577,-15.99,0.024,-1,"Running"],[6.414,125.471,80.637,-21.514,0.852,-1.043,0.564,-15.966,-0.066,-0.998,"Running"],[6.449,125.433,81.932,-22.044,0.842,-1.596,49.73,-15.702,-0.752,-0.659,"Freefall"],[6.492,125.213,83.986,-22.691,0.879,-7.458,40.737,-12.771,-0.766,-0.643,"Freefall"],[6.526,124.886,85.222,-23.073,0.921,-11.602,34.197,-10.418,-0.792,-0.61,"Freefall"],[6.561,124.464,86.239,-23.397,0.929,-12.811,27.657,-9.585,-0.801,-0.599,"Freefall"],[6.602,123.929,87.204,-23.794,0.935,-12.878,19.482,-9.495,-0.805,-0.593,"Freefall"],[6.636,123.5,87.731,-24.111,0.935,-12.878,12.942,-9.495,-0.805,-0.593,"Freefall"],[6.672,123.017,88.063,-24.467,0.935,-12.878,5.585,-9.495,-0.805,-0.593,"Freefall"],[6.705,122.587,88.126,-24.783,0.935,-12.878,-0.955,-9.495,-0.805,-0.593,"Freefall"],[6.739,122.158,87.972,-25.1,0.935,-12.878,-7.495,-9.495,-0.805,-0.593,"Freefall"],[6.774,121.675,87.537,-25.456,0.935,-12.878,-14.853,-9.495,-0.805,-0.593,"Freefall"],[6.811,121.246,86.92,-25.772,0.935,-12.878,-21.393,-9.495,-0.805,-0.593,"Freefall"],[6.846,120.763,85.964,-26.128,0.935,-12.878,-28.75,-9.495,-0.805,-0.593,"Freefall"],[6.882,120.334,84.883,-26.445,0.935,-12.878,-35.29,-9.495,-0.805,-0.593,"Freefall"],[6.92,119.797,83.639,-26.84,0.935,-12.878,-0.768,-9.495,-0.805,-0.593,"Landed"],[6.955,119.368,83.806,-27.157,0.935,-12.878,4.249,-9.495,-0.805,-0.593,"Running"],[6.99,118.939,83.886,-27.473,0.935,-12.878,1.367,-9.495,-0.805,-0.593,"Running"],[7.025,118.456,83.912,-27.829,0.935,-12.878,0.35,-9.495,-0.805,-0.593,"Running"],[7.059,118.027,83.918,-28.146,0.935,-12.878,0.104,-9.495,-0.805,-0.593,"Running"],[7.095,117.544,83.92,-28.502,0.935,-12.878,0.026,-9.495,-0.805,-0.593,"Running"],[7.13,117.114,83.921,-28.818,0.935,-12.878,0.008,-9.495,-0.805,-0.593,"Running"],[7.165,116.685,83.921,-29.135,0.935,-12.878,0.002,-9.495,-0.805,-0.593,"Running"],[7.2,116.202,83.921,-29.491,0.935,-12.878,0.001,-9.495,-0.805,-0.593,"Running"],[7.234,115.773,83.921,-29.807,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.271,115.344,83.921,-30.124,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.309,114.807,83.921,-30.52,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.345,114.378,83.921,-30.836,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.378,113.841,83.921,-31.232,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.416,113.412,83.921,-31.548,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.451,112.982,83.921,-31.865,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.489,112.446,83.921,-32.26,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.524,112.017,83.921,-32.577,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.56,111.587,83.921,-32.893,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.595,111.158,83.921,-33.21,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.629,110.621,83.921,-33.605,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.665,110.192,83.921,-33.922,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.701,109.763,83.921,-34.238,0.935,-12.878,0,-9.495,-0.805,-0.593,"Running"],[7.735,109.333,83.924,-34.555,0.935,-12.878,0.127,-9.495,-0.805,-0.593,"Running"],[7.771,108.797,83.934,-34.95,0.935,-12.878,0.255,-9.495,-0.805,-0.593,"Running"],[7.809,108.368,83.955,-35.267,0.935,-12.878,0.758,-9.495,-0.805,-0.593,"Running"],[7.843,107.938,83.986,-35.583,0.935,-12.878,0.972,-9.495,-0.805,-0.593,"Running"],[7.879,107.52,84.022,-35.892,0.935,-3.403,0.817,-2.509,0,0,"Running"],[7.913,107.516,84.038,-35.895,0.935,-0.001,0.311,-0.001,0,0,"Running"],[7.947,107.516,84.043,-35.895,0.935,0,0.091,0,0,0,"Running"],[7.982,107.516,84.045,-35.895,0.935,0,0.026,0,0,0,"Running"],[8.019,107.516,84.045,-35.895,0.935,0,0.008,0,0,0,"Running"]]]==] },
		{ name = "Tightrope", frames = [==[[[0,67.123,15.869,20.599,-0.785,0,0,0,0,0,"Running"],[0.034,67.123,15.869,20.599,-0.785,0,0,0,0,0,"Running"],[0.07,67.421,15.869,20.491,-0.863,14.881,0,-5.304,0.941,-0.339,"Running"],[0.104,67.923,15.869,20.311,-0.951,15.081,0,-5.384,0.941,-0.339,"Running"],[0.138,68.425,15.869,20.13,-1.018,15.073,0,-5.391,0.941,-0.339,"Running"],[0.174,68.926,15.869,19.95,-1.069,15.067,0,-5.398,0.941,-0.339,"Running"],[0.208,69.428,15.869,19.769,-1.107,15.063,0,-5.403,0.941,-0.339,"Running"],[0.242,70.056,15.869,19.543,-1.142,15.06,0,-5.408,0.941,-0.339,"Running"],[0.277,70.557,15.869,19.362,-1.162,15.025,0,-5.501,0.938,-0.345,"Running"],[0.311,70.993,15.869,19.196,0.376,14.926,0,-5.729,0.934,-0.358,"Running"],[0.347,71.489,15.869,18.998,0.401,14.789,0,-6.105,0.923,-0.384,"Running"],[0.381,72.039,15.869,18.758,0.436,14.559,0,-6.636,0.909,-0.416,"Running"],[0.415,72.519,15.869,18.527,0.471,14.316,0,-7.144,0.894,-0.448,"Running"],[0.451,73.05,15.869,18.248,0.506,14.056,0,-7.643,0.878,-0.479,"Running"],[0.485,73.514,15.869,17.985,0.534,13.836,0,-8.034,0.864,-0.503,"Running"],[0.521,73.971,15.869,17.71,0.555,13.657,0,-8.336,0.854,-0.521,"Running"],[0.555,74.423,15.869,17.427,0.569,13.483,0,-8.614,0.842,-0.539,"Running"],[0.592,74.926,15.869,17.099,0.59,13.319,0,-8.866,0.831,-0.556,"Running"],[0.626,75.367,16.939,16.802,0.57,13.236,49.73,-8.99,0.827,-0.562,"Freefall"],[0.662,75.855,18.651,16.462,0.599,13,42.372,-9.328,0.811,-0.585,"Freefall"],[0.701,76.332,20.086,16.106,0.619,12.733,35.015,-9.688,0.794,-0.607,"Freefall"],[0.735,76.802,21.246,15.742,0.6,12.583,27.657,-9.883,0.786,-0.618,"Freefall"],[0.769,77.216,22.045,15.413,0.614,12.437,21.117,-10.065,0.777,-0.629,"Freefall"],[0.805,77.625,22.627,15.079,0.654,12.362,14.577,-10.158,0.773,-0.635,"Freefall"],[0.84,78.085,23.02,14.701,0.628,12.362,7.22,-10.157,0.773,-0.635,"Freefall"],[0.875,78.489,23.138,14.361,0.682,12.173,0.68,-10.384,0.759,-0.651,"Freefall"],[0.91,78.937,23.01,13.97,0.656,12.002,-6.678,-10.581,0.75,-0.661,"Freefall"],[0.944,79.333,22.665,13.619,0.663,11.93,-13.218,-10.662,0.745,-0.667,"Freefall"],[0.978,79.724,22.102,13.264,0.684,11.78,-19.758,-10.827,0.736,-0.677,"Freefall"],[1.015,80.154,21.208,12.852,0.748,11.361,-27.115,-11.18,0.712,-0.702,"Landed"],[1.05,80.479,21.14,12.525,0.813,9.937,-0.011,-10.166,0.697,-0.717,"Landed"],[1.084,80.847,20.923,12.121,0.869,9.47,-10.152,-10.864,0.656,-0.755,"Running"],[1.118,81.133,20.531,11.771,0.925,9.793,-15.874,-12.588,0.607,-0.794,"Running"],[1.152,81.482,20.309,11.294,0.981,8.968,-1.991,-12.934,0.568,-0.823,"Running"],[1.187,81.764,20.212,10.852,1.044,8.077,-3.052,-13.469,0.509,-0.861,"Running"],[1.222,82.015,20.107,10.393,1.121,7.07,-3.227,-13.985,0.448,-0.894,"Running"],[1.258,82.266,20.678,9.863,1.155,6.633,51.365,-14.182,0.41,-0.912,"Jumping"],[1.298,82.531,22.63,9.258,1.096,6.353,43.19,-14.685,0.397,-0.918,"Freefall"],[1.34,82.793,24.243,8.651,1.096,6.352,35.015,-14.685,0.397,-0.918,"Freefall"],[1.373,83.003,25.287,8.166,1.096,6.353,28.475,-14.685,0.397,-0.918,"Freefall"],[1.408,83.239,26.202,7.62,1.096,6.352,21.117,-14.685,0.397,-0.918,"Freefall"],[1.444,83.449,26.783,7.135,1.089,6.353,14.577,-14.685,0.397,-0.918,"Freefall"],[1.478,83.664,27.146,6.652,1.068,6.644,8.037,-14.555,0.416,-0.909,"Freefall"],[1.513,83.922,27.294,6.116,1.033,7.146,0.68,-14.316,0.448,-0.894,"Freefall"],[1.549,84.17,27.194,5.649,0.977,7.821,-5.86,-13.958,0.491,-0.871,"Freefall"],[1.59,84.523,27.18,5.083,0.953,9.051,0,-13.196,0.568,-0.823,"Landed"],[1.624,84.847,27.005,4.66,0.848,10.212,-9.334,-12.316,0.64,-0.768,"Running"],[1.658,85.21,26.571,4.27,0.785,11.197,-15.874,-11.429,0.702,-0.712,"Running"],[1.693,85.638,26.035,3.849,0.758,11.536,-1.149,-11.087,0.722,-0.692,"Running"],[1.728,86.025,26.035,3.482,0.73,11.625,0,-10.994,0.736,-0.677,"Running"],[1.764,86.461,26.035,3.07,0.73,11.625,0.001,-10.994,0.745,-0.667,"Running"],[1.799,86.854,27.706,2.715,0.665,11.926,47.277,-10.666,0.745,-0.667,"Freefall"],[1.834,87.248,29.159,2.362,0.696,11.925,40.737,-10.668,0.745,-0.667,"Freefall"],[1.868,87.691,30.534,1.965,0.67,11.926,33.38,-10.666,0.745,-0.667,"Freefall"],[1.901,88.081,31.524,1.608,0.691,11.705,26.84,-10.909,0.731,-0.682,"Freefall"],[1.936,88.462,32.296,1.243,0.705,11.474,20.3,-11.151,0.717,-0.697,"Freefall"],[1.971,88.839,32.85,0.872,0.752,11.34,13.76,-11.287,0.707,-0.707,"Freefall"],[2.007,89.258,33.212,0.449,0.733,11.233,6.402,-11.394,0.702,-0.712,"Freefall"],[2.041,89.625,33.303,0.069,0.74,11.077,-0.138,-11.545,0.692,-0.722,"Freefall"],[2.076,90.037,33.145,-0.36,0.74,11.073,-7.495,-11.55,0.692,-0.722,"Freefall"],[2.111,90.403,32.772,-0.742,0.74,11.073,-14.035,-11.549,0.692,-0.722,"Freefall"],[2.148,90.768,32.182,-1.123,0.773,11.071,-20.575,-11.552,0.692,-0.722,"Freefall"],[2.182,91.18,31.257,-1.553,0.74,11.073,-27.933,-11.55,0.692,-0.722,"Freefall"],[2.222,91.591,30.056,-1.982,0.773,11.071,-35.29,-11.551,0.692,-0.722,"Freefall"],[2.257,92.003,28.58,-2.412,0.74,11.073,-42.648,-11.549,0.692,-0.722,"Freefall"],[2.291,92.372,28.743,-2.797,0.806,11.077,10.088,-11.553,0.692,-0.722,"Landed"],[2.326,92.787,28.963,-3.23,0.806,11.074,3.35,-11.549,0.692,-0.722,"Running"],[2.36,93.156,29.024,-3.615,0.806,11.074,1.025,-11.549,0.692,-0.722,"Running"],[2.395,93.526,29.042,-4,0.806,11.074,0.305,-11.549,0.692,-0.722,"Running"],[2.429,93.893,29.048,-4.387,0.813,10.993,0.09,-11.625,0.687,-0.727,"Running"],[2.464,94.257,29.049,-4.776,0.82,10.912,0.027,-11.702,0.682,-0.731,"Running"],[2.5,94.665,29.05,-5.216,0.834,10.83,0.007,-11.777,0.677,-0.736,"Running"],[2.536,95.066,29.05,-5.662,0.855,10.593,0.002,-11.991,0.661,-0.75,"Running"],[2.577,95.502,29.05,-6.167,0.862,10.412,0,-12.149,0.651,-0.759,"Running"],[2.617,95.931,29.05,-6.678,0.883,10.168,0,-12.354,0.635,-0.773,"Running"],[2.652,96.267,29.05,-7.092,0.89,10.069,0,-12.435,0.629,-0.777,"Running"],[2.687,96.603,29.066,-7.506,0.89,10.069,0.642,-12.435,0.629,-0.777,"Running"],[2.721,96.938,29.079,-7.92,0.89,10.069,0.223,-12.435,0.629,-0.777,"Running"],[2.756,97.316,29.018,-8.387,0.89,10.069,0.005,-12.435,0.629,-0.777,"Running"],[2.79,97.652,29.028,-8.801,0.883,10.069,0.236,-12.435,0.629,-0.777,"Running"],[2.826,97.991,29.032,-9.212,0.876,10.241,0.076,-12.293,0.64,-0.768,"Running"],[2.861,98.333,28.962,-9.622,0.862,10.241,-4.849,-12.293,0.651,-0.759,"Running"],[2.895,98.721,30.827,-10.075,0.823,10.493,46.46,-12.079,0.656,-0.755,"Freefall"],[2.932,99.07,32.253,-10.472,0.801,10.66,39.92,-11.932,0.667,-0.746,"Freefall"],[2.966,99.473,33.597,-10.91,0.74,10.976,32.562,-11.641,0.687,-0.727,"Freefall"],[3,99.84,34.56,-11.29,0.759,11.201,26.022,-11.425,0.702,-0.712,"Freefall"],[3.034,100.258,35.382,-11.713,0.726,11.233,18.665,-11.394,0.702,-0.712,"Freefall"],[3.069,100.583,35.831,-12.042,0.752,11.309,12.942,-11.319,0.707,-0.707,"Freefall"],[3.105,101.004,36.164,-12.463,0.752,11.31,5.585,-11.317,0.707,-0.707,"Freefall"],[3.139,101.424,36.22,-12.883,0.719,11.312,-1.773,-11.315,0.707,-0.707,"Freefall"],[3.173,101.798,36.038,-13.257,0.719,11.312,-8.313,-11.315,0.707,-0.707,"Freefall"],[3.207,102.171,35.638,-13.631,0.719,11.312,-14.853,-11.315,0.707,-0.707,"Freefall"],[3.242,102.545,35.021,-14.005,0.752,11.311,-21.393,-11.317,0.707,-0.707,"Freefall"],[3.277,102.966,34.065,-14.425,0.712,11.389,-28.75,-11.238,0.712,-0.702,"Freefall"],[3.313,103.345,32.984,-14.794,0.731,11.54,-35.29,-11.083,0.722,-0.692,"Freefall"],[3.348,103.778,32.896,-15.21,0.764,11.55,-0.005,-11.077,0.722,-0.692,"Landed"],[3.383,104.163,32.76,-15.579,0.764,11.548,-8.517,-11.075,0.722,-0.692,"Running"],[3.425,104.644,32.218,-16.04,0.764,11.548,-16.692,-11.075,0.722,-0.692,"Running"],[3.466,105.125,31.962,-16.502,0.764,11.548,0.773,-11.075,0.722,-0.692,"Running"],[3.5,105.51,31.964,-16.871,0.764,11.548,0.001,-11.075,0.722,-0.692,"Running"],[3.534,105.894,32.827,-17.239,0.738,11.547,50.547,-11.076,0.722,-0.692,"Freefall"],[3.569,106.323,34.569,-17.651,0.698,11.547,43.19,-11.076,0.722,-0.692,"Freefall"],[3.604,106.705,35.886,-18.017,0.731,11.545,36.65,-11.078,0.722,-0.692,"Freefall"],[3.639,107.086,36.985,-18.383,0.731,11.545,30.11,-11.078,0.722,-0.692,"Freefall"],[3.679,107.611,38.14,-18.887,0.705,11.547,21.117,-11.076,0.722,-0.692,"Freefall"],[3.716,107.989,38.722,-19.256,0.712,11.402,14.577,-11.225,0.712,-0.702,"Freefall"],[3.752,108.411,39.115,-19.675,0.719,11.314,7.22,-11.314,0.707,-0.707,"Freefall"],[3.79,108.831,39.232,-20.096,0.726,11.244,-0.138,-11.383,0.702,-0.712,"Freefall"],[3.826,109.201,39.105,-20.473,0.766,11.156,-6.678,-11.47,0.697,-0.717,"Freefall"],[3.86,109.616,38.702,-20.9,0.733,11.153,-14.035,-11.472,0.697,-0.717,"Freefall"],[3.893,109.984,38.111,-21.279,0.733,11.153,-20.575,-11.472,0.697,-0.717,"Freefall"],[3.929,110.352,37.303,-21.658,0.766,11.151,-27.115,-11.474,0.697,-0.717,"Freefall"],[3.964,110.721,36.276,-22.037,0.766,11.151,-33.655,-11.474,0.697,-0.717,"Freefall"],[3.999,111.135,34.861,-22.464,0.733,11.153,-41.013,-11.472,0.697,-0.717,"Freefall"],[4.035,111.506,33.496,-22.845,0.797,11.171,-17.526,-11.49,0.697,-0.717,"Landed"],[4.069,111.924,33.433,-23.275,0.799,11.155,-2.823,-11.471,0.697,-0.717,"Running"],[4.104,112.296,33.306,-23.658,0.799,11.154,-0.364,-11.471,0.697,-0.717,"Running"],[4.139,112.668,33.306,-24.04,0.799,11.154,0,-11.471,0.697,-0.717,"Running"],[4.174,113.086,33.306,-24.47,0.799,11.154,0,-11.471,0.697,-0.717,"Running"],[4.208,113.458,33.306,-24.853,0.799,11.154,0,-11.471,0.697,-0.717,"Running"],[4.242,113.83,33.306,-25.235,0.799,11.154,0,-11.471,0.697,-0.717,"Running"],[4.278,114.248,33.306,-25.665,0.799,11.154,0,-11.471,0.697,-0.717,"Running"],[4.313,114.667,33.306,-26.095,0.799,11.154,0,-11.471,0.697,-0.717,"Running"],[4.349,115.038,33.31,-26.478,0.799,11.154,0.603,-11.471,0.697,-0.717,"Running"],[4.383,115.41,33.361,-26.86,0.799,11.154,1.172,-11.471,0.697,-0.717,"Running"],[4.417,115.782,33.378,-27.243,0.799,11.154,0.031,-11.471,0.697,-0.717,"Running"],[4.452,116.2,33.32,-27.673,0.799,11.154,-4.45,-11.471,0.697,-0.717,"Running"],[4.486,116.572,33.275,-28.055,0.799,11.154,0.736,-11.471,0.697,-0.717,"Running"],[4.52,116.944,33.72,-28.437,0.799,11.154,52.182,-11.471,0.697,-0.717,"Jumping"],[4.556,117.313,35.337,-28.817,0.767,11.152,45.642,-11.474,0.697,-0.717,"Freefall"],[4.59,117.727,36.895,-29.244,0.733,11.153,38.285,-11.472,0.697,-0.717,"Freefall"],[4.625,118.096,38.049,-29.623,0.766,11.151,31.745,-11.474,0.697,-0.717,"Freefall"],[4.659,118.464,38.984,-30.002,0.766,11.151,25.205,-11.474,0.697,-0.717,"Freefall"],[4.693,118.878,39.776,-30.429,0.733,11.153,17.847,-11.472,0.697,-0.717,"Freefall"],[4.728,119.247,40.248,-30.808,0.733,11.153,11.307,-11.472,0.697,-0.717,"Freefall"],[4.762,119.615,40.503,-31.187,0.766,11.151,4.767,-11.474,0.697,-0.717,"Freefall"],[4.797,120.03,40.528,-31.613,0.733,11.153,-2.59,-11.472,0.697,-0.717,"Freefall"],[4.831,120.398,40.319,-31.993,0.733,11.153,-9.13,-11.472,0.697,-0.717,"Freefall"],[4.867,120.766,39.892,-32.372,0.766,11.151,-15.67,-11.474,0.697,-0.717,"Freefall"],[4.903,121.181,39.151,-32.798,0.733,11.153,-23.028,-11.472,0.697,-0.717,"Freefall"],[4.938,121.549,38.261,-33.177,0.766,11.151,-29.567,-11.474,0.697,-0.717,"Freefall"],[4.972,121.963,36.999,-33.604,0.733,11.153,-36.925,-11.472,0.697,-0.717,"Freefall"],[5.006,122.332,35.646,-33.982,0.726,11.229,-43.465,-11.398,0.702,-0.712,"Freefall"],[5.041,122.705,34.074,-34.357,0.719,11.312,-50.005,-11.316,0.707,-0.707,"Freefall"],[5.074,123.081,32.285,-34.729,0.738,11.463,-56.545,-11.163,0.717,-0.697,"Freefall"],[5.11,123.436,30.395,-35.072,0.758,6.559,-33.199,-6.292,0.722,-0.692,"Landed"],[5.144,123.645,29.165,-35.272,0.764,5.551,-39.739,-5.324,0.722,-0.692,"Running"],[5.179,123.855,30.861,-35.474,0.733,7.696,48.095,-7.393,0.722,-0.692,"Freefall"],[5.215,124.22,32.511,-35.825,0.698,11.393,40.737,-10.932,0.722,-0.692,"Freefall"],[5.251,124.601,33.746,-36.19,0.731,11.545,34.197,-11.078,0.722,-0.692,"Freefall"],[5.285,124.982,34.763,-36.556,0.731,11.546,27.657,-11.077,0.722,-0.692,"Freefall"],[5.324,125.457,35.728,-37.016,0.705,11.469,19.482,-11.156,0.717,-0.697,"Freefall"],[5.36,125.883,36.306,-37.431,0.705,11.469,12.125,-11.156,0.717,-0.697,"Freefall"],[5.396,126.262,36.587,-37.8,0.738,11.467,5.585,-11.158,0.717,-0.697,"Freefall"],[5.431,126.688,36.643,-38.215,0.705,11.469,-1.773,-11.156,0.717,-0.697,"Freefall"],[5.466,127.067,36.462,-38.583,0.705,11.469,-8.313,-11.156,0.717,-0.697,"Freefall"],[5.5,127.446,36.062,-38.952,0.738,11.467,-14.853,-11.158,0.717,-0.697,"Freefall"],[5.536,127.87,35.352,-39.369,0.712,11.391,-22.21,-11.236,0.712,-0.702,"Freefall"],[5.57,128.246,34.489,-39.74,0.712,11.391,-28.75,-11.236,0.712,-0.702,"Freefall"],[5.61,128.719,34.163,-40.209,0.784,11.318,-0.012,-11.317,0.707,-0.707,"Landed"],[5.65,129.143,34.027,-40.633,0.785,11.313,-8.517,-11.314,0.707,-0.707,"Running"],[5.685,129.567,33.555,-41.058,0.785,11.313,-15.874,-11.314,0.707,-0.707,"Running"],[5.721,129.992,33.291,-41.482,0.785,11.313,0.098,-11.314,0.707,-0.707,"Running"],[5.756,130.369,33.297,-41.859,0.785,11.313,0.145,-11.314,0.707,-0.707,"Running"],[5.792,130.746,33.3,-42.236,0.785,11.313,0.046,-11.314,0.707,-0.707,"Running"],[5.826,131.17,33.301,-42.66,0.778,11.381,0.012,-11.246,0.712,-0.702,"Running"],[5.862,131.552,33.335,-43.033,0.771,11.47,1.796,-11.156,0.717,-0.697,"Running"],[5.896,131.936,33.374,-43.403,0.758,11.548,0.708,-11.075,0.722,-0.692,"Running"],[5.936,132.422,33.355,-43.859,0.744,11.766,-2.83,-10.842,0.736,-0.677,"Running"],[5.972,132.817,33.257,-44.218,0.737,11.852,1.021,-10.748,0.741,-0.672,"Running"],[6.005,133.262,33.281,-44.62,0.73,11.926,0.153,-10.667,0.745,-0.667,"Running"],[6.04,133.659,33.902,-44.975,0.694,11.927,51.365,-10.665,0.745,-0.667,"Freefall"],[6.075,134.053,35.491,-45.328,0.696,11.925,44.825,-10.668,0.745,-0.667,"Freefall"],[6.11,134.497,37.019,-45.724,0.663,11.926,37.467,-10.666,0.745,-0.667,"Freefall"],[6.145,134.89,38.145,-46.077,0.696,11.925,30.927,-10.668,0.745,-0.667,"Freefall"],[6.18,135.333,39.152,-46.473,0.663,11.926,23.57,-10.666,0.745,-0.667,"Freefall"],[6.215,135.727,39.815,-46.826,0.663,11.926,17.03,-10.666,0.745,-0.667,"Freefall"],[6.251,136.121,40.26,-47.178,0.703,11.924,10.49,-10.668,0.745,-0.667,"Freefall"],[6.285,136.513,40.487,-47.533,0.703,11.85,3.95,-10.751,0.741,-0.672,"Freefall"],[6.326,137.001,40.464,-47.979,0.71,11.776,-4.225,-10.832,0.736,-0.677,"Freefall"],[6.36,137.439,40.152,-48.381,0.684,11.776,-11.583,-10.832,0.736,-0.677,"Freefall"],[6.394,137.825,39.644,-48.742,0.684,11.7,-18.123,-10.913,0.731,-0.682,"Freefall"],[6.431,138.26,38.811,-49.148,0.684,11.7,-25.48,-10.914,0.731,-0.682,"Freefall"],[6.466,138.644,37.839,-49.511,0.691,11.624,-32.02,-10.995,0.727,-0.687,"Freefall"],[6.499,139.028,36.649,-49.874,0.698,11.624,-38.56,-10.995,0.727,-0.687,"Freefall"],[6.534,139.457,35.05,-50.286,0.705,11.48,-45.918,-11.145,0.717,-0.697,"Freefall"],[6.569,139.836,33.396,-50.655,0.712,11.469,-52.458,-11.156,0.717,-0.697,"Freefall"],[6.603,140.212,31.525,-51.026,0.719,11.391,-58.998,-11.236,0.712,-0.702,"Freefall"],[6.639,140.584,29.608,-51.401,0.78,10.976,-24.27,-11.232,0.697,-0.717,"Landed"],[6.679,140.891,30.544,-51.718,0.813,4.788,20.321,-4.993,0.687,-0.727,"Landed"],[6.715,141.06,32.1,-51.896,0.767,6.383,48.095,-6.765,0.682,-0.731,"Freefall"],[6.749,141.328,33.58,-52.186,0.768,9.485,41.555,-10.387,0.672,-0.741,"Freefall"],[6.785,141.676,34.843,-52.57,0.808,10.743,35.015,-11.855,0.672,-0.741,"Freefall"],[6.825,142.116,36.114,-53.063,0.815,10.661,26.84,-11.931,0.667,-0.746,"Freefall"],[6.86,142.466,36.886,-53.459,0.815,10.578,20.3,-12.005,0.661,-0.75,"Freefall"],[6.895,142.859,37.494,-53.905,0.815,10.577,12.942,-12.006,0.661,-0.75,"Freefall"],[6.931,143.252,37.826,-54.352,0.782,10.58,5.585,-12.003,0.661,-0.75,"Freefall"],[6.966,143.601,37.89,-54.748,0.815,10.578,-0.955,-12.005,0.661,-0.75,"Freefall"],[7.006,144.038,37.663,-55.244,0.782,10.579,-9.13,-12.003,0.661,-0.75,"Freefall"],[7.042,144.387,37.236,-55.641,0.815,10.578,-15.67,-12.005,0.661,-0.75,"Freefall"],[7.082,144.824,36.396,-56.137,0.782,10.58,-23.845,-12.003,0.661,-0.75,"Freefall"],[7.118,145.173,35.478,-56.534,0.815,10.578,-30.385,-12.005,0.661,-0.75,"Freefall"],[7.152,145.567,34.185,-56.979,0.775,10.651,-37.743,-11.939,0.667,-0.746,"Freefall"],[7.186,145.923,34.091,-57.377,0.833,10.739,-0.015,-11.868,0.672,-0.741,"Landed"],[7.221,146.282,33.955,-57.772,0.827,10.799,-8.517,-11.806,0.677,-0.736,"Running"],[7.255,146.643,33.549,-58.165,0.827,10.83,-15.057,-11.778,0.677,-0.736,"Running"],[7.292,147.05,33.287,-58.605,0.82,10.911,1.421,-11.703,0.682,-0.731,"Running"],[7.326,147.415,33.329,-58.994,0.813,10.989,0.847,-11.63,0.687,-0.727,"Running"],[7.36,147.827,33.346,-59.43,0.813,10.993,0.225,-11.626,0.687,-0.727,"Running"],[7.397,148.193,33.357,-59.818,0.813,10.993,0.97,-11.626,0.687,-0.727,"Running"],[7.431,148.606,33.391,-60.254,0.813,10.993,0.558,-11.626,0.687,-0.727,"Running"],[7.465,148.972,33.369,-60.641,0.813,10.993,-0.335,-11.626,0.687,-0.727,"Running"],[7.5,149.339,33.251,-61.029,0.813,10.993,-3.031,-11.626,0.687,-0.727,"Running"],[7.534,149.705,34.119,-61.416,0.799,10.993,50.547,-11.626,0.687,-0.727,"Freefall"],[7.57,150.114,35.861,-61.849,0.747,10.992,43.19,-11.627,0.687,-0.727,"Freefall"],[7.604,150.477,37.178,-62.233,0.78,10.99,36.65,-11.629,0.687,-0.727,"Freefall"],[7.638,150.885,38.399,-62.665,0.747,10.992,29.292,-11.627,0.687,-0.727,"Freefall"],[7.672,151.248,39.253,-63.049,0.747,10.992,22.752,-11.627,0.687,-0.727,"Freefall"],[7.708,151.611,39.888,-63.434,0.747,10.992,16.212,-11.627,0.687,-0.727,"Freefall"],[7.742,151.974,40.306,-63.818,0.78,10.99,9.672,-11.629,0.687,-0.727,"Freefall"],[7.776,152.337,40.506,-64.202,0.78,10.99,3.132,-11.629,0.687,-0.727,"Freefall"],[7.812,152.746,40.47,-64.635,0.78,10.989,-4.225,-11.63,0.687,-0.727,"Freefall"],[7.846,153.154,40.159,-65.067,0.58,10.993,-11.583,-11.626,0.687,-0.727,"Freefall"],[7.887,153.561,39.571,-65.501,0.28,10.993,-18.94,-11.626,0.687,-0.727,"Freefall"],[7.923,153.969,38.707,-65.936,-0.001,10.993,-26.298,-11.626,0.687,-0.727,"Freefall"],[7.958,154.332,37.708,-66.324,-0.191,10.993,-32.838,-11.626,0.687,-0.727,"Freefall"],[7.992,154.696,36.491,-66.712,-0.334,10.993,-39.378,-11.626,0.687,-0.727,"Freefall"],[8.027,155.106,34.861,-67.149,-0.452,10.993,-46.735,-11.626,0.687,-0.727,"Freefall"],[8.063,155.471,33.181,-67.537,-0.529,10.993,-53.275,-11.626,0.687,-0.727,"Freefall"],[8.097,155.883,31.029,-67.974,-0.593,10.993,-60.633,-11.626,0.687,-0.727,"Freefall"],[8.139,156.34,28.316,-68.458,-0.643,10.993,-68.808,-11.626,0.687,-0.727,"Freefall"],[8.179,156.752,25.582,-68.895,-0.675,10.993,-76.165,-11.626,0.687,-0.727,"Freefall"],[8.214,157.164,22.573,-69.331,-0.698,10.993,-83.522,-11.626,0.687,-0.727,"Freefall"],[8.248,157.53,19.666,-69.719,-0.713,10.993,-90.062,-11.626,0.687,-0.727,"Freefall"],[8.283,157.942,16.135,-70.155,-0.725,10.996,-97.42,-11.623,0.687,-0.727,"Landed"],[8.32,158.309,15.506,-70.542,-0.733,10.996,10.174,-11.623,0.687,-0.727,"Landed"],[8.354,158.675,15.747,-70.93,-0.739,10.995,4.608,-11.624,0.687,-0.727,"Running"],[8.39,159.087,15.837,-71.366,-0.744,10.995,1.237,-11.624,0.687,-0.727,"Running"],[8.424,159.454,15.86,-71.753,-0.748,10.994,0.368,-11.625,0.687,-0.727,"Running"],[8.459,159.82,15.866,-72.141,-0.75,10.994,0.109,-11.625,0.687,-0.727,"Running"],[8.492,160.187,15.868,-72.528,-0.752,10.994,0.032,-11.625,0.687,-0.727,"Running"],[8.528,160.599,15.869,-72.964,-0.754,10.993,0.008,-11.625,0.687,-0.727,"Running"],[8.568,161.057,15.869,-73.449,-0.755,10.993,0.002,-11.625,0.687,-0.727,"Running"],[8.604,161.469,15.869,-73.885,-0.755,10.993,0,-11.625,0.687,-0.727,"Running"],[8.639,161.836,15.869,-74.272,-0.756,10.993,0,-11.625,0.687,-0.727,"Running"],[8.678,162.294,15.869,-74.757,-0.756,10.993,0,-11.626,0.687,-0.727,"Running"],[8.714,162.66,15.869,-75.144,-0.757,10.993,0,-11.626,0.687,-0.727,"Running"],[8.749,163.027,15.869,-75.532,-0.757,10.993,0,-11.626,0.687,-0.727,"Running"],[8.783,163.348,15.869,-75.872,-0.757,5.601,0,-5.923,0,0,"Running"],[8.818,163.359,15.869,-75.883,-0.757,0,0,0,0,0,"Running"],[8.853,163.359,15.869,-75.883,-0.757,0,0,0,0,0,"Running"]]]==] },
		{ name = "Unstable Savannah", frames = [==[[[0,171.885,15.869,-30.17,1.04,0,0,0,0,0,"Running"],[0.034,171.843,15.869,-30.195,1.04,-6.769,0,-3.972,-0.863,-0.506,"Running"],[0.069,171.407,15.869,-30.451,1.04,-13.796,0,-8.094,-0.863,-0.506,"Running"],[0.104,170.89,15.869,-30.754,1.04,-13.8,0,-8.097,-0.863,-0.506,"Running"],[0.139,170.43,15.869,-31.024,1.04,-13.8,0,-8.097,-0.863,-0.506,"Running"],[0.179,169.913,15.869,-31.329,1.033,-13.746,0,-8.188,-0.859,-0.512,"Running"],[0.212,169.398,15.869,-31.637,1.026,-13.694,0,-8.275,-0.855,-0.518,"Running"],[0.248,168.943,15.869,-31.916,1.005,-13.535,0,-8.532,-0.844,-0.536,"Running"],[0.283,168.495,15.869,-32.205,0.984,-13.333,0,-8.844,-0.833,-0.553,"Running"],[0.318,167.996,15.869,-32.538,0.977,-13.273,0,-8.934,-0.829,-0.559,"Running"],[0.355,167.556,15.869,-32.839,0.963,-13.142,0,-9.126,-0.821,-0.571,"Running"],[0.389,167.065,15.869,-33.184,0.949,-13.019,0,-9.3,-0.813,-0.582,"Running"],[0.425,166.631,15.869,-33.494,0.949,-13.01,0,-9.314,-0.813,-0.582,"Running"],[0.465,166.09,15.869,-33.883,0.942,-12.953,0,-9.392,-0.809,-0.588,"Running"],[0.498,165.66,15.869,-34.2,0.922,-12.815,0,-9.58,-0.801,-0.599,"Running"],[0.533,165.184,15.869,-34.564,0.908,-12.618,0,-9.837,-0.788,-0.616,"Running"],[0.569,164.766,15.869,-34.895,0.894,-12.539,0,-9.938,-0.784,-0.621,"Running"],[0.603,164.35,15.869,-35.229,0.894,-12.469,0,-10.026,-0.779,-0.627,"Running"],[0.64,163.883,15.869,-35.607,0.88,-12.4,0,-10.112,-0.775,-0.632,"Running"],[0.674,163.474,15.869,-35.948,0.873,-12.257,0,-10.284,-0.766,-0.643,"Running"],[0.708,163.014,17.343,-36.334,0.873,-12.257,48.095,-10.285,-0.766,-0.643,"Freefall"],[0.748,162.554,18.994,-36.719,0.873,-12.257,40.737,-10.285,-0.766,-0.643,"Freefall"],[0.784,162.094,20.368,-37.104,0.88,-12.318,33.38,-10.211,-0.771,-0.637,"Freefall"],[0.818,161.682,21.358,-37.443,0.893,-12.399,26.84,-10.113,-0.775,-0.632,"Freefall"],[0.853,161.264,22.13,-37.774,0.921,-12.647,20.3,-9.8,-0.792,-0.61,"Freefall"],[0.888,160.837,22.684,-38.093,0.942,-12.918,13.76,-9.44,-0.809,-0.588,"Freefall"],[0.923,160.349,23.047,-38.442,0.963,-13.073,6.402,-9.225,-0.817,-0.576,"Freefall"],[0.957,159.909,23.138,-38.744,0.991,-13.3,-0.138,-8.895,-0.833,-0.553,"Freefall"],[0.991,159.461,24.025,-39.033,1.026,-13.597,36.912,-8.431,-0.852,-0.524,"Landed"],[1.027,158.946,24.853,-39.34,1.047,-13.834,12.939,-8.037,-0.866,-0.5,"Running"],[1.063,158.483,25.097,-39.605,1.061,-13.911,3.703,-7.903,-0.869,-0.494,"Running"],[1.097,157.957,25.181,-39.894,1.096,-14.161,1.541,-7.446,-0.886,-0.463,"Running"],[1.133,157.48,25.856,-40.132,1.138,-14.434,51.365,-6.901,-0.905,-0.426,"Freefall"],[1.171,156.867,27.809,-40.395,1.214,-14.868,43.19,-5.91,-0.93,-0.368,"Freefall"],[1.207,156.358,29.126,-40.55,1.429,-15.608,36.65,-3.475,-0.982,-0.187,"Freefall"],[1.243,155.762,30.347,-40.575,1.789,-15.877,29.292,1.685,-0.989,0.146,"Freefall"],[1.277,155.253,31.201,-40.431,2.159,-14.583,22.752,6.254,-0.866,0.5,"Freefall"],[1.314,154.764,31.9,-40.101,2.488,-11.643,15.395,10.712,-0.653,0.757,"Freefall"],[1.353,154.412,32.325,-39.627,2.826,-7.426,8.037,13.985,-0.362,0.932,"Freefall"],[1.387,154.236,32.473,-39.06,3.055,-2.441,0.68,15.785,-0.132,0.991,"Freefall"],[1.423,154.226,33.373,-38.528,-3.058,0.905,28.118,15.972,0.063,0.998,"Landed"],[1.457,154.278,33.915,-37.997,-3.023,1.844,9.312,15.893,0.118,0.993,"Running"],[1.493,154.342,34.693,-37.467,-3.016,1.964,51.365,15.879,0.125,0.992,"Freefall"],[1.527,154.423,36.466,-36.873,-2.988,2.331,44.007,15.829,0.146,0.989,"Freefall"],[1.561,154.517,37.963,-36.28,-2.981,2.558,36.65,15.794,0.16,0.987,"Freefall"],[1.596,154.604,39.062,-35.754,-2.967,2.667,30.11,15.776,0.167,0.986,"Freefall"],[1.63,154.696,39.943,-35.229,-2.967,2.778,23.57,15.757,0.174,0.985,"Freefall"],[1.667,154.789,40.607,-34.704,-2.967,2.778,17.03,15.757,0.174,0.985,"Freefall"],[1.708,154.905,41.129,-34.047,-2.967,2.778,8.855,15.757,0.174,0.985,"Freefall"],[1.743,155.008,41.308,-33.456,-2.974,2.684,1.497,15.773,0.167,0.986,"Freefall"],[1.783,155.116,41.183,-32.798,-2.988,2.463,-6.678,15.809,0.153,0.988,"Freefall"],[1.819,155.191,40.837,-32.27,-3.022,2.025,-13.218,15.871,0.125,0.992,"Freefall"],[1.853,155.249,40.274,-31.74,-3.051,1.504,-19.758,15.929,0.091,0.996,"Freefall"],[1.889,155.293,39.38,-31.142,-3.099,0.816,-27.115,15.979,0.049,0.999,"Freefall"],[1.93,155.312,38.063,-30.475,-3.127,0.24,-35.29,15.998,0.014,1,"Freefall"],[1.964,155.319,36.764,-29.942,-3.128,0.223,-41.83,15.998,0.014,1,"Freefall"],[1.998,155.327,35.247,-29.409,-3.134,0.223,-48.37,15.998,0.014,1,"Freefall"],[2.033,155.327,33.79,-28.809,3.135,-0.096,-3.002,15.976,-0.007,1,"Landed"],[2.068,155.324,34.347,-28.277,3.135,-0.111,52.182,15.976,-0.007,1,"Jumping"],[2.104,155.32,35.964,-27.744,3.135,-0.112,45.642,16,-0.007,1,"Freefall"],[2.138,155.316,37.522,-27.144,3.135,-0.112,38.285,16,-0.007,1,"Freefall"],[2.172,155.312,38.676,-26.61,3.135,-0.112,31.745,16,-0.007,1,"Freefall"],[2.208,155.308,39.713,-26.01,3.135,-0.112,24.387,16,-0.007,1,"Freefall"],[2.243,155.305,40.403,-25.477,3.135,-0.112,17.847,16,-0.007,1,"Freefall"],[2.277,155.301,40.876,-24.944,3.135,-0.112,11.307,16,-0.007,1,"Freefall"],[2.313,155.297,41.13,-24.41,3.135,-0.112,4.767,16,-0.007,1,"Freefall"],[2.348,155.293,41.156,-23.81,3.135,-0.112,-2.59,16,-0.007,1,"Freefall"],[2.383,155.289,40.947,-23.277,3.135,-0.112,-9.13,16,-0.007,1,"Freefall"],[2.424,155.285,40.379,-22.61,3.135,-0.112,-17.305,16,-0.007,1,"Freefall"],[2.464,155.28,39.47,-21.944,3.135,-0.112,-25.48,16,-0.007,1,"Freefall"],[2.499,155.277,38.499,-21.41,3.135,-0.112,-32.02,16,-0.007,1,"Freefall"],[2.533,155.273,37.309,-20.877,3.135,-0.112,-38.56,16,-0.007,1,"Freefall"],[2.567,155.269,35.709,-20.277,3.135,-0.112,-45.918,16,-0.007,1,"Freefall"],[2.602,155.265,34.056,-19.744,3.135,-0.112,-52.458,15.977,-0.007,1,"Landed"],[2.638,155.259,33.28,-19.145,3.128,-0.222,6.941,15.974,-0.014,1,"Landed"],[2.673,155.25,33.45,-18.613,3.114,-0.334,2.927,15.972,-0.021,1,"Running"],[2.707,155.231,33.49,-18.08,3.086,-0.732,0.285,15.959,-0.049,0.999,"Running"],[2.742,155.189,33.46,-17.483,3.051,-1.32,-0.893,15.92,-0.084,0.996,"Running"],[2.776,155.137,33.43,-16.953,3.037,-1.664,-0.897,15.888,-0.105,0.995,"Running"],[2.812,155.07,33.396,-16.358,3.023,-1.889,-0.9,15.863,-0.118,0.993,"Running"],[2.846,155.002,33.366,-15.829,2.995,-2.205,-0.903,15.821,-0.139,0.99,"Running"],[2.88,154.919,33.336,-15.304,2.974,-2.648,-0.907,15.753,-0.167,0.986,"Running"],[2.915,154.827,33.306,-14.779,2.967,-2.774,-0.908,15.732,-0.174,0.985,"Running"],[2.95,154.723,33.272,-14.189,2.96,-2.774,-0.908,15.732,-0.174,0.985,"Running"],[2.985,154.624,33.241,-13.666,2.939,-3.18,-0.91,15.654,-0.201,0.98,"Running"],[3.019,154.517,33.211,-13.144,2.939,-3.212,-0.911,15.648,-0.201,0.98,"Running"],[3.054,154.394,33.174,-12.558,2.925,-3.415,-0.755,15.614,-0.215,0.977,"Running"],[3.09,154.276,33.135,-12.038,2.904,-3.679,-1.479,15.566,-0.235,0.972,"Running"],[3.124,154.148,33.098,-11.521,2.883,-3.973,-2.864,15.497,-0.249,0.969,"Running"],[3.159,153.99,33.04,-10.942,2.862,-4.3,0.319,15.411,-0.269,0.963,"Running"],[3.194,153.837,33.041,-10.431,2.827,-4.807,-0.01,15.261,-0.302,0.953,"Running"],[3.228,153.644,33.027,-9.863,2.793,-5.452,-0.009,15.042,-0.342,0.94,"Running"],[3.262,153.479,33.001,-9.426,2.751,-5.908,-1.289,14.869,-0.375,0.927,"Running"],[3.303,153.201,32.998,-8.821,2.639,-7.418,0.014,14.175,-0.469,0.883,"Running"],[3.34,152.903,32.999,-8.3,2.583,-8.241,0.023,13.714,-0.518,0.855,"Running"],[3.381,152.536,32.988,-7.744,2.506,-9.272,-1.699,13.039,-0.582,0.813,"Running"],[3.416,152.21,32.961,-7.322,2.43,-10.176,-2.658,12.345,-0.643,0.766,"Running"],[3.449,151.814,32.932,-6.871,2.381,-10.623,0.033,11.965,-0.685,0.729,"Running"],[3.487,151.46,32.933,-6.472,2.367,-10.623,0.053,11.965,-0.695,0.719,"Running"],[3.527,151.003,34.208,-5.987,2.332,-11.488,48.912,11.136,-0.719,0.695,"Freefall"],[3.561,150.617,35.716,-5.62,2.325,-11.635,42.372,10.983,-0.729,0.685,"Freefall"],[3.595,150.179,37.152,-5.209,2.318,-11.729,35.015,10.883,-0.734,0.679,"Freefall"],[3.631,149.788,38.196,-4.847,2.318,-11.74,28.475,10.871,-0.734,0.679,"Freefall"],[3.666,149.396,39.023,-4.485,2.311,-11.811,21.935,10.793,-0.738,0.674,"Freefall"],[3.7,148.953,39.692,-4.081,2.311,-11.815,14.577,10.789,-0.738,0.674,"Freefall"],[3.735,148.558,40.055,-3.722,2.304,-11.886,8.037,10.71,-0.743,0.669,"Freefall"],[3.771,148.162,40.201,-3.365,2.304,-11.89,1.497,10.706,-0.743,0.669,"Freefall"],[3.805,147.764,40.128,-3.009,2.297,-11.961,-5.043,10.627,-0.748,0.664,"Freefall"],[3.84,147.315,39.786,-2.611,2.29,-12.028,-12.4,10.551,-0.752,0.659,"Freefall"],[3.874,146.914,39.25,-2.26,2.283,-12.084,-18.94,10.486,-0.757,0.653,"Freefall"],[3.908,146.508,38.496,-1.914,2.269,-12.229,-25.48,10.317,-0.766,0.643,"Freefall"],[3.944,146.049,37.387,-1.528,2.262,-12.257,-32.838,10.285,-0.766,0.643,"Freefall"],[3.985,145.534,35.831,-1.105,2.248,-12.459,-41.013,10.039,-0.779,0.627,"Freefall"],[4.02,145.117,34.467,-0.773,2.234,-12.506,-17.526,9.825,-0.788,0.616,"Landed"],[4.055,144.647,34.423,-0.409,2.227,-12.54,-0.003,9.658,-0.792,0.61,"Landed"],[4.089,144.228,35.491,-0.088,2.213,-12.774,50.547,9.595,-0.801,0.599,"Freefall"],[4.126,143.745,37.233,0.269,2.199,-12.935,43.19,9.417,-0.809,0.588,"Freefall"],[4.159,143.367,38.398,0.542,2.185,-13.049,37.467,9.259,-0.817,0.576,"Freefall"],[4.193,142.876,39.649,0.887,2.172,-13.135,30.11,9.136,-0.821,0.571,"Freefall"],[4.228,142.434,40.53,1.186,2.157,-13.303,23.57,8.889,-0.833,0.553,"Freefall"],[4.263,141.933,41.261,1.516,2.144,-13.388,16.212,8.762,-0.837,0.548,"Freefall"],[4.299,141.485,41.679,1.805,2.136,-13.506,9.672,8.578,-0.844,0.536,"Freefall"],[4.333,141.033,41.878,2.089,2.129,-13.568,3.132,8.481,-0.848,0.53,"Freefall"],[4.375,140.468,41.822,2.442,2.129,-13.569,-5.043,8.479,-0.848,0.53,"Freefall"],[4.408,140.016,41.531,2.725,2.129,-13.569,-11.583,8.479,-0.848,0.53,"Freefall"],[4.444,139.507,40.943,3.043,2.129,-13.569,-18.94,8.479,-0.848,0.53,"Freefall"],[4.478,138.998,40.08,3.361,2.123,-13.569,-26.298,8.479,-0.848,0.53,"Freefall"],[4.513,138.544,39.081,3.641,2.122,-13.628,-32.838,8.384,-0.852,0.524,"Freefall"],[4.547,138.09,37.863,3.92,2.122,-13.628,-39.378,8.384,-0.852,0.524,"Freefall"],[4.582,137.636,36.549,4.198,2.115,-13.478,-16.913,8.17,-0.855,0.518,"Landed"],[4.616,137.135,36.507,4.501,2.115,-13.345,-0.002,8.082,-0.855,0.518,"Landed"],[4.652,136.69,37.311,4.771,2.115,-13.339,51.365,8.078,-0.855,0.518,"Jumping"],[4.686,136.235,38.901,5.046,2.115,-13.686,44.825,8.288,-0.855,0.518,"Freefall"],[4.722,135.722,40.429,5.357,2.115,-13.686,37.467,8.288,-0.855,0.518,"Freefall"],[4.756,135.266,41.555,5.634,2.115,-13.686,30.927,8.288,-0.855,0.518,"Freefall"],[4.791,134.752,42.561,5.944,2.115,-13.686,23.57,8.288,-0.855,0.518,"Freefall"],[4.826,134.296,43.224,6.221,2.115,-13.686,17.03,8.288,-0.855,0.518,"Freefall"],[4.867,133.726,43.747,6.566,2.115,-13.686,8.855,8.288,-0.855,0.518,"Freefall"],[4.901,133.27,43.919,6.842,2.115,-13.686,2.315,8.288,-0.855,0.518,"Freefall"],[4.936,132.814,43.874,7.119,2.115,-13.686,-4.225,8.288,-0.855,0.518,"Freefall"],[4.971,132.3,43.562,7.429,2.109,-13.735,-11.583,8.206,-0.859,0.512,"Freefall"],[5.006,131.84,43.053,7.699,2.094,-13.848,-18.123,8.014,-0.866,0.5,"Freefall"],[5.04,131.317,42.221,7.992,2.06,-14.066,-25.48,7.626,-0.88,0.476,"Freefall"],[5.076,130.843,41.249,8.237,2.025,-14.278,-32.02,7.22,-0.893,0.451,"Freefall"],[5.11,130.361,40.059,8.465,1.983,-14.601,-38.56,6.543,-0.914,0.407,"Freefall"],[5.145,129.87,38.769,8.668,1.927,-14.54,-16.606,5.658,-0.932,0.362,"Landed"],[5.179,129.325,38.728,8.865,1.885,-14.623,-0.002,4.998,-0.947,0.322,"Landed"],[5.214,128.832,38.511,9.014,1.829,-14.948,-10.152,4.195,-0.963,0.269,"Running"],[5.249,128.329,38.229,9.133,1.759,-15.206,0.389,3.182,-0.98,0.201,"Running"],[5.285,127.752,38.339,9.232,1.703,-15.566,4.984,2.318,-0.989,0.146,"Running"],[5.32,127.23,38.517,9.296,1.662,-15.724,5.135,1.701,-0.995,0.105,"Running"],[5.354,126.701,38.696,9.341,1.634,-15.922,5.318,1.161,-0.998,0.07,"Running"],[5.389,126.102,38.869,9.374,1.613,-15.984,3.221,0.702,-0.999,0.042,"Running"],[5.423,125.569,38.93,9.393,1.592,-15.993,1.118,0.453,-1,0.028,"Running"],[5.457,125.036,38.954,9.403,1.578,-15.998,0.528,0.154,-1,0.007,"Running"],[5.491,124.439,38.959,9.403,1.564,-15.996,0.271,-0.109,-1,-0.007,"Running"],[5.526,123.906,38.969,9.395,1.55,-15.996,0.227,-0.329,-1,-0.021,"Running"],[5.561,123.373,38.977,9.381,1.529,-15.99,0.165,-0.552,-0.999,-0.035,"Running"],[5.594,122.84,38.982,9.359,1.529,-15.985,0.169,-0.67,-0.999,-0.042,"Running"],[5.629,122.241,38.986,9.333,1.529,-15.985,0.021,-0.67,-0.999,-0.042,"Running"],[5.665,121.641,38.988,9.308,1.529,-15.985,0.019,-0.67,-0.999,-0.042,"Running"],[5.699,121.108,39.838,9.286,1.529,-15.986,50.547,-0.67,-0.999,-0.042,"Freefall"],[5.737,120.576,41.4,9.264,1.536,-15.986,44.007,-0.67,-0.999,-0.042,"Freefall"],[5.778,119.909,43.047,9.24,1.536,-15.99,35.832,-0.558,-0.999,-0.035,"Freefall"],[5.812,119.376,44.118,9.222,1.543,-15.992,29.292,-0.489,-1,-0.028,"Freefall"],[5.847,118.776,45.064,9.208,1.55,-15.996,21.935,-0.335,-1,-0.021,"Freefall"],[5.888,118.11,45.79,9.196,1.557,-15.998,13.76,-0.224,-1,-0.014,"Freefall"],[5.921,117.577,46.126,9.193,1.571,-16,7.22,-0.006,-1,0,"Freefall"],[5.959,117.043,46.244,9.195,1.578,-16,0.68,0.111,-1,0.007,"Freefall"],[5.999,116.377,46.085,9.204,1.592,-15.997,-7.495,0.329,-1,0.021,"Freefall"],[6.034,115.777,45.651,9.217,1.592,-15.996,-14.853,0.335,-1,0.021,"Freefall"],[6.068,115.244,45.033,9.228,1.592,-15.996,-21.393,0.335,-1,0.021,"Freefall"],[6.103,114.71,44.198,9.239,1.592,-15.996,-27.933,0.335,-1,0.021,"Freefall"],[6.138,114.11,42.997,9.251,1.592,-15.996,-35.29,0.335,-1,0.021,"Freefall"],[6.172,113.577,41.698,9.256,1.551,-16,-41.83,-0.089,-1,-0.007,"Freefall"],[6.207,112.978,39.976,9.232,1.488,-15.97,-49.188,-0.97,-0.998,-0.063,"Freefall"],[6.242,112.514,38.446,9.179,1.389,-15.807,-54.91,-2.463,-0.986,-0.167,"Landed"],[6.275,111.929,38.306,9.049,1.271,-15.399,3.545,-4.338,-0.961,-0.276,"Running"],[6.31,111.363,38.393,8.85,1.194,-14.921,1.838,-5.775,-0.932,-0.362,"Running"],[6.345,110.93,38.41,8.676,1.187,-14.835,0.354,-5.993,-0.927,-0.375,"Running"],[6.38,110.374,38.418,8.451,1.187,-14.835,0.006,-5.994,-0.927,-0.375,"Running"],[6.415,109.879,38.438,8.252,1.187,-14.835,0.483,-5.994,-0.927,-0.375,"Running"],[6.451,109.323,38.448,8.027,1.187,-14.835,0.134,-5.994,-0.927,-0.375,"Running"],[6.486,108.829,38.45,7.827,1.187,-14.835,0.04,-5.994,-0.927,-0.375,"Running"],[6.521,108.272,38.451,7.602,1.187,-14.835,0.011,-5.994,-0.927,-0.375,"Running"],[6.555,107.778,38.451,7.403,1.187,-14.835,0.003,-5.994,-0.927,-0.375,"Running"],[6.596,107.221,38.451,7.178,1.187,-14.835,0.001,-5.994,-0.927,-0.375,"Running"],[6.63,106.665,38.451,6.953,1.187,-14.835,0,-5.994,-0.927,-0.375,"Running"],[6.665,106.17,38.429,6.754,1.194,-14.874,-2.571,-5.895,-0.93,-0.368,"Running"],[6.701,105.611,38.378,6.536,1.208,-14.917,-2.173,-5.786,-0.932,-0.362,"Running"],[6.742,105.049,38.319,6.326,1.236,-15.057,-0.013,-5.412,-0.942,-0.335,"Running"],[6.775,104.483,38.319,6.128,1.257,-15.11,0,-5.262,-0.949,-0.316,"Running"],[6.811,103.977,39.389,5.958,1.277,-15.275,49.73,-4.759,-0.955,-0.296,"Freefall"],[6.847,103.401,41.1,5.79,1.298,-15.38,42.372,-4.411,-0.961,-0.276,"Freefall"],[6.888,102.759,42.679,5.61,1.299,-15.411,34.197,-4.303,-0.963,-0.269,"Freefall"],[6.923,102.246,43.696,5.467,1.299,-15.411,27.657,-4.303,-0.963,-0.269,"Freefall"],[6.957,101.668,44.58,5.306,1.299,-15.411,20.3,-4.303,-0.963,-0.269,"Freefall"],[6.991,101.154,45.134,5.162,1.299,-15.411,13.76,-4.303,-0.963,-0.269,"Freefall"],[7.026,100.64,45.47,5.019,1.299,-15.411,7.22,-4.303,-0.963,-0.269,"Freefall"],[7.061,100.127,45.588,4.875,1.299,-15.411,0.68,-4.303,-0.963,-0.269,"Freefall"],[7.096,99.549,45.46,4.714,1.299,-15.411,-6.678,-4.303,-0.963,-0.269,"Freefall"],[7.131,99.035,45.115,4.571,1.299,-15.411,-13.218,-4.303,-0.963,-0.269,"Freefall"],[7.165,98.522,44.552,4.427,1.292,-15.392,-19.758,-4.37,-0.961,-0.276,"Freefall"],[7.199,98.009,43.77,4.279,1.285,-15.351,-26.298,-4.512,-0.959,-0.282,"Freefall"],[7.233,97.434,42.631,4.107,1.278,-15.317,-33.655,-4.624,-0.957,-0.289,"Freefall"],[7.269,96.925,41.387,3.949,1.264,-15.253,-40.195,-4.832,-0.953,-0.302,"Freefall"],[7.304,96.354,39.726,3.765,1.25,-15.187,-47.553,-5.035,-0.949,-0.316,"Freefall"],[7.34,95.848,38.018,3.595,1.243,-15.147,-54.093,-5.155,-0.947,-0.322,"Freefall"],[7.376,95.281,35.836,3.399,1.229,-15.11,-61.45,-5.262,-0.944,-0.329,"Freefall"],[7.409,94.779,33.666,3.22,1.222,-15.037,-67.99,-5.467,-0.94,-0.342,"Freefall"],[7.442,94.28,31.277,3.032,1.201,-14.92,-74.53,-5.778,-0.932,-0.362,"Freefall"],[7.477,93.784,28.67,2.836,1.18,-14.837,-81.07,-5.988,-0.927,-0.375,"Freefall"],[7.511,93.292,25.845,2.629,1.152,-14.653,-87.61,-6.425,-0.914,-0.407,"Freefall"],[7.55,92.747,22.406,2.379,1.117,-14.45,-94.967,-6.869,-0.902,-0.432,"Freefall"],[7.583,92.228,19.324,2.119,1.082,-11.805,-14.16,-6.15,-0.886,-0.463,"Landed"],[7.619,91.794,19.289,1.881,1.054,-13.036,-0.006,-7.381,-0.869,-0.494,"Landed"],[7.659,91.225,19.026,1.547,1.012,-13.481,-10.969,-8.256,-0.852,-0.524,"Running"],[7.694,90.802,18.538,1.277,0.984,-12.023,-17.509,-7.963,-0.833,-0.553,"Running"],[7.733,90.365,17.621,0.978,0.963,-10.175,-25.684,-7.071,-0.821,-0.571,"Running"],[7.768,89.996,19.316,0.72,0.956,-12.567,48.095,-8.846,-0.817,-0.576,"Freefall"],[7.804,89.507,20.966,0.375,0.956,-13.074,40.737,-9.223,-0.817,-0.576,"Freefall"],[7.839,89.071,22.202,0.068,0.956,-13.074,34.197,-9.223,-0.817,-0.576,"Freefall"],[7.873,88.635,23.219,-0.24,0.956,-13.074,27.657,-9.223,-0.817,-0.576,"Freefall"],[7.909,88.145,24.103,-0.586,0.956,-13.074,20.3,-9.223,-0.817,-0.576,"Freefall"],[7.943,87.709,24.657,-0.893,0.956,-13.074,13.76,-9.223,-0.817,-0.576,"Freefall"],[7.978,87.273,24.993,-1.201,0.956,-13.074,7.22,-9.223,-0.817,-0.576,"Freefall"],[8.013,86.783,25.11,-1.546,0.956,-13.074,-0.138,-9.223,-0.817,-0.576,"Freefall"],[8.048,86.349,24.983,-1.856,0.949,-13.01,-6.678,-9.314,-0.813,-0.582,"Freefall"],[8.084,85.861,24.58,-2.206,0.943,-13.01,-14.035,-9.314,-0.813,-0.582,"Freefall"],[8.125,85.322,23.807,-2.599,0.936,-12.88,-22.21,-9.493,-0.805,-0.593,"Freefall"],[8.16,84.948,23.064,-2.877,0.915,-12.771,-27.933,-9.638,-0.797,-0.605,"Freefall"],[8.2,84.371,21.559,-3.33,0.88,-12.411,-36.925,-10.098,-0.775,-0.632,"Freefall"],[8.235,83.965,20.206,-3.675,0.838,-12.053,-43.465,-10.522,-0.752,-0.659,"Freefall"],[8.269,83.525,18.737,-4.079,0.81,-11.414,-6.917,-10.714,-0.729,-0.685,"Landed"],[8.303,83.149,18.72,-4.437,0.81,-11.279,-0.003,-10.741,-0.724,-0.69,"Landed"],[8.338,82.773,18.502,-4.796,0.796,-11.2,-10.152,-10.794,-0.719,-0.695,"Running"],[8.373,82.404,18.041,-5.165,0.768,-11.055,-16.692,-11.28,-0.7,-0.714,"Running"],[8.408,81.989,18.037,-5.595,0.761,-11.098,1.497,-11.492,-0.695,-0.719,"Running"],[8.442,81.628,18.027,-5.983,0.726,-10.552,-2.565,-11.686,-0.669,-0.743,"Running"],[8.477,81.286,17.906,-6.373,0.712,-9.962,-5.486,-11.518,-0.653,-0.757,"Running"],[8.512,80.955,17.668,-6.756,0.712,-9.931,-5.24,-11.506,-0.653,-0.757,"Running"],[8.547,80.581,17.47,-7.193,0.691,-9.768,-6.101,-11.616,-0.643,-0.766,"Running"],[8.583,80.225,17.292,-7.632,0.67,-9.341,-1.518,-11.761,-0.621,-0.784,"Running"],[8.617,79.91,17.104,-8.031,0.663,-9.588,-8.808,-12.097,-0.621,-0.784,"Running"],[8.651,79.586,18.799,-8.444,0.65,-9.773,48.095,-12.663,-0.61,-0.792,"Freefall"],[8.685,79.272,20.279,-8.875,0.601,-9.152,41.555,-13.124,-0.571,-0.821,"Freefall"],[8.721,78.937,21.684,-9.373,0.58,-8.775,34.197,-13.379,-0.548,-0.837,"Freefall"],[8.756,78.648,22.702,-9.821,0.559,-8.587,27.657,-13.5,-0.536,-0.844,"Freefall"],[8.79,78.369,23.501,-10.275,0.531,-8.23,21.117,-13.721,-0.512,-0.859,"Freefall"],[8.825,78.099,24.082,-10.735,0.531,-8.097,14.577,-13.8,-0.506,-0.863,"Freefall"],[8.859,77.795,24.475,-11.253,0.531,-8.097,7.22,-13.8,-0.506,-0.863,"Freefall"],[8.894,77.525,24.594,-11.713,0.531,-8.097,0.68,-13.8,-0.506,-0.863,"Freefall"],[8.928,77.255,24.494,-12.173,0.531,-8.097,-5.86,-13.8,-0.506,-0.863,"Freefall"],[8.965,76.954,24.121,-12.692,0.524,-8,-13.218,-13.856,-0.5,-0.866,"Freefall"],[9.002,76.654,23.472,-13.211,0.524,-8,-20.575,-13.856,-0.5,-0.866,"Freefall"],[9.036,76.433,22.776,-13.622,0.363,-6.917,-26.298,-14.425,-0.4,-0.916,"Freefall"],[9.074,76.179,21.346,-14.31,0.342,-5.367,-35.29,-15.073,-0.335,-0.942,"Landed"],[9.109,76.001,20.69,-14.812,0.342,-5.367,2.233,-15.073,-0.335,-0.942,"Running"],[9.145,75.822,20.959,-15.315,0.342,-5.367,6.367,-15.073,-0.335,-0.942,"Running"],[9.179,75.62,21.086,-15.88,0.342,-5.367,1.747,-15.073,-0.335,-0.942,"Running"],[9.213,75.442,21.117,-16.382,0.342,-5.367,0.52,-15.073,-0.335,-0.942,"Running"],[9.248,75.263,21.126,-16.885,0.342,-5.367,0.154,-15.073,-0.335,-0.942,"Running"],[9.283,75.061,21.129,-17.45,0.342,-5.367,0.039,-15.073,-0.335,-0.942,"Running"],[9.318,74.883,21.782,-17.953,0.342,-5.367,51.365,-15.073,-0.335,-0.942,"Jumping"],[9.353,74.704,23.372,-18.455,0.342,-5.367,44.825,-15.073,-0.335,-0.942,"Freefall"],[9.389,74.5,24.899,-19.019,0.349,-5.57,37.467,-14.999,-0.349,-0.937,"Freefall"],[9.423,74.318,26.026,-19.521,0.349,-5.472,30.927,-15.035,-0.342,-0.94,"Freefall"],[9.458,74.135,26.934,-20.022,0.349,-5.472,24.387,-15.035,-0.342,-0.94,"Freefall"],[9.492,73.93,27.695,-20.586,0.349,-5.472,17.03,-15.035,-0.342,-0.94,"Freefall"],[9.527,73.747,28.14,-21.087,0.349,-5.472,10.49,-15.035,-0.342,-0.94,"Freefall"],[9.561,73.565,28.367,-21.588,0.349,-5.472,3.95,-15.035,-0.342,-0.94,"Freefall"],[9.595,73.383,28.376,-22.089,0.349,-5.472,-2.59,-15.035,-0.342,-0.94,"Freefall"],[9.629,73.2,28.167,-22.59,0.342,-5.407,-9.13,-15.059,-0.335,-0.942,"Freefall"],[9.665,72.977,27.6,-23.218,0.342,-5.367,-17.305,-15.073,-0.335,-0.942,"Freefall"],[9.7,72.798,26.9,-23.721,0.342,-5.367,-23.845,-15.073,-0.335,-0.942,"Freefall"],[9.735,72.619,25.983,-24.223,0.342,-5.367,-30.385,-15.073,-0.335,-0.942,"Freefall"],[9.77,72.44,24.847,-24.726,0.342,-5.367,-36.925,-15.073,-0.335,-0.942,"Freefall"],[9.805,72.239,23.309,-25.291,0.342,-5.367,-44.283,-15.073,-0.335,-0.942,"Freefall"],[9.846,71.978,21.277,-25.885,0.392,-8.021,-52.458,-12.681,-0.903,-0.429,"Freefall"],[9.881,71.648,19.406,-26.249,0.394,-11.559,-58.998,-9.498,-0.903,-0.429,"Freefall"],[9.914,71.222,17.316,-26.501,0.356,-12.677,-65.538,-6.033,-0.903,-0.429,"Landed"],[9.95,70.768,15.669,-26.716,0.342,-13.682,-4.332,-6.496,-0.903,-0.429,"Landed"],[9.984,70.257,17.189,-26.96,0.38,-14.378,48.912,-6.827,-0.903,-0.429,"Freefall"],[10.019,69.779,18.697,-27.19,0.394,-14.454,42.372,-6.864,-0.903,-0.429,"Freefall"],[10.055,69.241,20.132,-27.449,0.394,-14.454,35.015,-6.864,-0.903,-0.429,"Freefall"],[10.091,68.762,21.177,-27.679,0.368,-14.454,28.475,-6.865,-0.903,-0.429,"Freefall"],[10.126,68.284,22.003,-27.909,0.368,-14.454,21.935,-6.865,-0.903,-0.429,"Freefall"],[10.167,67.686,22.73,-28.197,0.368,-14.454,13.76,-6.865,-0.903,-0.429,"Freefall"],[10.201,67.148,23.093,-28.456,0.394,-14.454,6.402,-6.864,-0.903,-0.429,"Freefall"],[10.235,66.669,23.184,-28.686,0.394,-14.454,-0.138,-6.864,-0.903,-0.429,"Freefall"],[10.27,66.191,23.056,-28.916,0.368,-14.454,-6.678,-6.865,-0.903,-0.429,"Freefall"],[10.305,65.653,22.653,-29.175,0.394,-14.454,-14.035,-6.864,-0.903,-0.429,"Freefall"],[10.34,65.174,22.062,-29.405,0.352,-14.475,-20.575,-6.928,-0.9,-0.435,"Landed"],[10.375,64.698,21.254,-29.646,0.293,-14.177,-27.115,-7.418,-0.885,-0.466,"Landed"],[10.409,64.172,21.01,-29.935,0.258,-13.894,3.668,-7.935,-0.868,-0.497,"Running"],[10.443,63.713,21.722,-30.206,0.216,-13.773,51.365,-8.142,-0.85,-0.527,"Jumping"],[10.478,63.269,23.312,-30.498,0.194,-13.202,44.825,-9.043,-0.823,-0.568,"Freefall"],[10.512,62.845,24.684,-30.817,0.124,-12.565,38.285,-9.908,-0.782,-0.624,"Freefall"],[10.547,62.393,25.966,-31.207,0.088,-11.873,30.927,-10.727,-0.741,-0.672,"Freefall"],[10.583,61.968,26.972,-31.626,0.032,-11.179,23.57,-11.447,-0.697,-0.717,"Freefall"],[10.617,61.61,27.635,-32.019,-0.01,-10.602,17.03,-11.984,-0.661,-0.75,"Freefall"],[10.652,61.267,28.081,-32.423,-0.045,-10.332,10.49,-12.218,-0.645,-0.764,"Freefall"],[10.686,60.934,28.308,-32.837,-0.106,-9.878,3.95,-12.588,-0.613,-0.79,"Freefall"],[10.72,60.619,28.317,-33.264,-0.155,-9.256,-2.59,-13.053,-0.574,-0.819,"Freefall"],[10.755,60.292,28.066,-33.763,-0.184,-8.465,-9.948,-13.578,-0.527,-0.85,"Freefall"],[10.791,59.993,27.54,-34.28,-0.233,-7.786,-17.305,-13.978,-0.485,-0.875,"Freefall"],[10.826,59.748,26.84,-34.751,-0.275,-7.189,-23.845,-14.294,-0.448,-0.894,"Freefall"],[10.866,59.47,25.66,-35.353,-0.324,-6.474,-32.02,-14.632,-0.404,-0.915,"Freefall"],[10.902,59.269,24.47,-35.844,-0.366,-5.87,-38.56,-14.885,-0.365,-0.931,"Freefall"],[10.936,59.089,23.062,-36.344,-0.441,-5.189,-45.1,-15.137,-0.319,-0.948,"Freefall"],[10.97,58.915,21.217,-36.915,-0.47,-4.378,-52.458,-15.39,-0.272,-0.962,"Freefall"],[11.006,58.792,19.346,-37.431,-0.547,-3.417,-58.998,-15.632,-0.211,-0.977,"Freefall"],[11.04,58.708,17.257,-37.955,-0.644,-2.155,-65.538,-15.856,-0.129,-0.992,"Freefall"],[11.074,58.605,15.583,-38.529,-0.731,-8.345,0.07,-12.414,-0.752,-0.659,"Landed"],[11.109,58.231,15.754,-38.904,-0.824,-11.142,4.24,-11.482,-0.695,-0.719,"Running"],[11.144,57.881,15.834,-39.306,-0.915,-9.991,1.362,-12.496,-0.621,-0.784,"Running"],[11.177,57.564,15.859,-39.735,-0.97,-9.177,0.407,-13.106,-0.571,-0.821,"Running"],[11.212,57.233,15.866,-40.236,-1.019,-8.511,0.104,-13.548,-0.53,-0.848,"Running"],[11.249,56.961,15.868,-40.694,-1.061,-7.946,0.031,-13.887,-0.494,-0.869,"Running"],[11.283,56.674,15.869,-41.221,-1.089,-7.514,0.008,-14.126,-0.469,-0.883,"Running"],[11.318,56.43,15.869,-41.695,-1.11,-7.217,0.002,-14.28,-0.451,-0.893,"Running"],[11.352,56.197,15.869,-42.175,-1.145,-6.823,0.001,-14.472,-0.426,-0.905,"Running"],[11.386,55.982,15.869,-42.663,-1.18,-6.213,0,-14.744,-0.388,-0.922,"Running"],[11.42,55.754,15.869,-43.218,-1.187,-5.996,0,-14.834,-0.375,-0.927,"Running"],[11.456,55.556,15.869,-43.714,-1.201,-5.806,0,-14.909,-0.362,-0.932,"Running"],[11.492,55.364,16.732,-44.211,-1.194,-5.721,50.547,-14.942,-0.355,-0.935,"Freefall"],[11.527,55.154,18.474,-44.768,-1.149,-5.578,43.19,-14.996,-0.349,-0.937,"Freefall"],[11.562,54.97,19.791,-45.263,-1.181,-5.573,36.65,-14.998,-0.349,-0.937,"Freefall"],[11.603,54.809,21.131,-45.881,-1.195,-1.383,28.475,-14.842,0.423,-0.906,"Freefall"],[11.637,54.871,22.045,-46.429,-1.176,3.996,21.117,-14.596,0.429,-0.903,"Freefall"],[11.671,55.077,22.627,-46.908,-1.176,6.854,14.577,-14.454,0.429,-0.903,"Freefall"],[11.707,55.307,22.99,-47.386,-1.203,6.865,8.037,-14.454,0.429,-0.903,"Freefall"],[11.749,55.595,23.138,-47.984,-1.203,6.865,-0.138,-14.454,0.429,-0.903,"Freefall"],[11.784,55.806,23.651,-48.43,-1.228,6.108,12.478,-12.87,0.429,-0.903,"Landed"],[11.824,56.071,23.991,-48.986,-1.229,6.27,3.509,-13.205,0.429,-0.903,"Running"],[11.859,56.311,24.091,-49.494,-1.229,6.415,0.345,-13.509,0.429,-0.903,"Running"],[11.895,56.536,24.218,-49.967,-1.229,6.772,3.983,-14.261,0.429,-0.903,"Running"],[11.93,57.048,24.396,-50.222,-1.229,15.068,3.909,-5.372,0.942,-0.335,"Running"],[11.97,57.613,24.474,-50.424,-1.229,15.073,1.077,-5.367,0.942,-0.335,"Running"],[12.005,58.178,25.351,-50.626,-1.222,15.04,50.547,-5.458,0.94,-0.342,"Freefall"],[12.042,58.741,27.093,-50.834,-1.208,14.963,43.19,-5.667,0.935,-0.355,"Freefall"],[12.075,59.238,28.41,-51.027,-1.194,14.879,36.65,-5.884,0.93,-0.368,"Freefall"],[12.111,59.734,29.509,-51.223,-1.194,14.876,30.11,-5.89,0.93,-0.368,"Freefall"],[12.151,60.292,30.485,-51.444,-1.194,14.876,22.752,-5.89,0.93,-0.368,"Freefall"],[12.185,60.85,31.185,-51.665,-1.194,14.876,15.395,-5.89,0.93,-0.368,"Freefall"],[12.218,61.345,31.576,-51.861,-1.201,14.876,8.855,-5.89,0.93,-0.368,"Freefall"],[12.255,61.909,31.754,-52.066,-1.249,15.17,1.497,-5.084,0.949,-0.316,"Freefall"],[12.29,62.418,31.682,-52.226,-1.284,15.315,-5.043,-4.631,0.957,-0.289,"Freefall"],[12.324,62.93,31.444,-52.375,-1.305,15.399,1.192,-4.344,0.963,-0.269,"Landed"],[12.36,63.51,31.813,-52.529,-1.34,15.469,7.696,-4.087,0.972,-0.235,"Landed"],[12.395,64.03,31.96,-52.649,-1.354,15.625,2.833,-3.443,0.977,-0.215,"Running"],[12.43,64.616,32.052,-52.778,-1.354,15.627,1.802,-3.436,0.977,-0.215,"Running"],[12.471,65.202,32.096,-52.907,-1.354,15.627,0.78,-3.436,0.977,-0.215,"Running"],[12.505,65.722,32.131,-53.021,-1.354,15.627,0.752,-3.436,0.977,-0.215,"Running"],[12.541,66.374,32.147,-53.165,-1.354,15.627,0.175,-3.436,0.977,-0.215,"Running"],[12.577,66.893,32.138,-53.284,-1.319,15.556,-1.629,-3.741,0.972,-0.235,"Running"],[12.611,67.471,34.003,-53.444,-1.244,15.233,46.46,-4.893,0.951,-0.309,"Freefall"],[12.651,68.033,35.592,-53.655,-1.174,14.807,39.102,-6.063,0.925,-0.381,"Freefall"],[12.684,68.521,36.773,-53.87,-1.125,14.533,32.562,-6.692,0.908,-0.419,"Freefall"],[12.72,68.999,37.736,-54.107,-1.082,14.204,26.022,-7.364,0.886,-0.463,"Freefall"],[12.755,69.525,38.558,-54.394,-1.041,13.875,18.665,-7.967,0.866,-0.5,"Freefall"],[12.789,69.979,39.058,-54.675,-0.978,13.404,12.125,-8.736,0.837,-0.548,"Freefall"],[12.825,70.418,39.339,-54.978,-0.943,13.037,5.585,-9.276,0.813,-0.582,"Freefall"],[12.859,70.898,39.395,-55.337,-0.901,12.622,-1.773,-9.832,0.788,-0.616,"Freefall"],[12.895,71.307,39.214,-55.679,-0.831,12.028,-8.313,-10.55,0.748,-0.664,"Freefall"],[12.929,71.693,38.814,-56.047,-0.754,11.188,-14.853,-11.437,0.695,-0.719,"Freefall"],[12.963,72.091,38.104,-56.496,-0.685,10.228,-22.21,-12.304,0.637,-0.771,"Freefall"],[12.999,72.466,37.118,-56.964,-0.664,9.939,-29.568,-12.539,0.621,-0.784,"Freefall"],[13.034,72.754,36.16,-57.332,-0.663,9.851,-35.29,-12.608,0.616,-0.788,"Freefall"],[13.074,73.205,34.318,-57.91,-0.663,9.851,-44.283,-12.608,0.616,-0.788,"Freefall"],[13.108,73.534,33.184,-58.33,-0.663,9.851,-2.672,-12.608,0.616,-0.788,"Landed"],[13.145,73.862,33.336,-58.75,-0.663,9.851,4.18,-12.608,0.616,-0.788,"Running"],[13.186,74.272,33.425,-59.276,-0.663,9.851,1.01,-12.608,0.616,-0.788,"Running"],[13.222,74.644,33.444,-59.747,-0.677,10.013,0.259,-12.48,0.627,-0.779,"Running"],[13.256,74.982,33.449,-60.159,-0.698,10.268,0.077,-12.271,0.643,-0.766,"Running"],[13.291,75.373,33.45,-60.614,-0.726,10.537,0.02,-12.04,0.659,-0.752,"Running"],[13.325,75.733,33.451,-61.007,-0.768,11.019,0.006,-11.601,0.69,-0.724,"Running"],[13.36,76.111,33.451,-61.384,-0.817,11.567,0.002,-11.054,0.724,-0.69,"Running"],[13.393,76.505,33.451,-61.743,-0.859,12.02,0,-10.56,0.752,-0.659,"Running"],[13.427,76.915,33.451,-62.085,-0.908,12.514,0,-9.969,0.784,-0.621,"Running"],[13.463,77.393,33.451,-62.446,-0.956,12.989,0,-9.343,0.813,-0.582,"Running"],[13.499,77.89,33.451,-62.783,-1.005,13.43,0,-8.696,0.841,-0.542,"Running"],[13.534,78.288,33.451,-63.026,-1.054,13.828,0,-8.049,0.866,-0.5,"Running"],[13.569,78.816,33.451,-63.311,-1.11,14.263,0,-7.249,0.893,-0.451,"Running"],[13.603,79.297,33.425,-63.542,-1.152,14.55,-0.964,-6.656,0.911,-0.413,"Running"],[13.638,79.787,33.348,-63.751,-1.208,14.854,-1.824,-5.944,0.93,-0.368,"Running"],[13.677,80.413,34.624,-63.981,-1.242,15.107,48.912,-5.269,0.944,-0.329,"Freefall"],[13.712,80.919,36.131,-64.149,-1.27,15.237,42.372,-4.88,0.953,-0.302,"Freefall"],[13.748,81.494,37.567,-64.322,-1.298,15.374,35.015,-4.431,0.961,-0.276,"Freefall"],[13.782,82.008,38.612,-64.464,-1.312,15.457,28.475,-4.133,0.967,-0.255,"Freefall"],[13.816,82.589,39.526,-64.614,-1.326,15.521,21.117,-3.886,0.97,-0.242,"Freefall"],[13.853,83.106,40.107,-64.743,-1.326,15.525,14.577,-3.871,0.97,-0.242,"Freefall"],[13.887,83.624,40.471,-64.872,-1.326,15.525,8.037,-3.871,0.97,-0.242,"Freefall"],[13.922,84.206,40.619,-65.017,-1.326,15.525,0.68,-3.871,0.97,-0.242,"Freefall"],[13.956,84.724,40.519,-65.146,-1.326,15.525,-5.86,-3.871,0.97,-0.242,"Freefall"],[13.992,85.241,40.201,-65.275,-1.326,15.525,-12.4,-3.871,0.97,-0.242,"Freefall"],[14.027,85.823,39.583,-65.42,-1.326,15.525,-19.758,-3.871,0.97,-0.242,"Freefall"],[14.061,86.341,38.801,-65.549,-1.326,15.525,-26.298,-3.871,0.97,-0.242,"Freefall"],[14.095,86.923,37.662,-65.695,-1.326,15.525,-33.655,-3.871,0.97,-0.242,"Freefall"],[14.13,87.376,36.585,-65.807,-1.326,15.525,-39.378,-3.871,0.97,-0.242,"Freefall"],[14.166,87.958,34.955,-65.953,-1.326,15.525,-46.735,-3.871,0.97,-0.242,"Freefall"],[14.206,88.604,34.434,-66.118,-1.306,15.471,-0.019,-4.081,0.967,-0.255,"Landed"],[14.241,89.181,34.298,-66.282,-1.264,15.322,-8.517,-4.606,0.957,-0.289,"Running"],[14.276,89.686,33.892,-66.452,-1.222,15.08,-15.057,-5.348,0.942,-0.335,"Running"],[14.311,90.186,33.854,-66.64,-1.194,14.92,-0.006,-5.78,0.932,-0.362,"Running"],[14.346,90.741,33.854,-66.867,-1.159,14.714,0,-6.284,0.919,-0.394,"Running"],[14.381,91.227,33.854,-67.085,-1.124,14.487,0,-6.791,0.905,-0.426,"Running"],[14.416,91.763,33.854,-67.355,-1.068,14.137,0,-7.493,0.883,-0.469,"Running"],[14.449,92.224,33.854,-67.623,-1.012,13.646,0,-8.353,0.852,-0.524,"Running"],[14.484,92.671,33.854,-67.915,-0.956,13.267,0,-8.944,0.829,-0.559,"Running"],[14.517,93.101,33.854,-68.229,-0.901,12.694,0,-9.739,0.792,-0.61,"Running"],[14.553,93.512,33.854,-68.569,-0.831,12.075,0,-10.497,0.752,-0.659,"Running"],[14.588,93.948,33.854,-68.981,-0.775,11.368,0,-11.258,0.71,-0.705,"Running"],[14.622,94.319,33.854,-69.365,-0.747,10.969,0,-11.648,0.685,-0.729,"Running"],[14.659,94.681,35.549,-69.756,-0.726,10.739,48.095,-11.86,0.669,-0.743,"Freefall"],[14.694,95.079,37.2,-70.205,-0.726,10.623,40.737,-11.965,0.664,-0.748,"Freefall"],[14.729,95.433,38.435,-70.604,-0.726,10.623,34.197,-11.965,0.664,-0.748,"Freefall"],[14.768,95.876,39.673,-71.102,-0.726,10.623,26.022,-11.965,0.664,-0.748,"Freefall"],[14.802,96.23,40.417,-71.501,-0.726,10.623,19.482,-11.965,0.664,-0.748,"Freefall"],[14.836,96.628,40.995,-71.95,-0.726,10.623,12.125,-11.965,0.664,-0.748,"Freefall"],[14.874,97.027,41.296,-72.398,-0.726,10.623,4.767,-11.965,0.664,-0.748,"Freefall"],[14.91,97.381,41.332,-72.797,-0.726,10.623,-1.773,-11.965,0.664,-0.748,"Freefall"],[14.951,97.823,41.071,-73.296,-0.726,10.623,-9.948,-11.965,0.664,-0.748,"Freefall"],[14.986,98.177,40.617,-73.694,-0.726,10.623,-16.488,-11.965,0.664,-0.748,"Freefall"],[15.027,98.62,39.743,-74.193,-0.726,10.623,-24.663,-11.965,0.664,-0.748,"Freefall"],[15.066,99.062,38.528,-74.691,-0.726,10.623,-32.838,-11.965,0.664,-0.748,"Freefall"],[15.102,99.417,37.554,-75.09,-0.726,10.623,-5.308,-11.965,0.664,-0.748,"Landed"],[15.135,99.815,37.268,-75.539,-0.726,10.623,-11.285,-11.965,0.664,-0.748,"Running"],[15.172,100.17,37.729,-75.936,-0.747,10.694,51.365,-11.901,0.674,-0.738,"Jumping"],[15.208,100.585,39.502,-76.37,-0.795,11.26,44.007,-11.367,0.705,-0.71,"Freefall"],[15.243,100.979,40.847,-76.73,-0.885,12.15,37.467,-10.41,0.762,-0.648,"Freefall"],[15.278,101.4,41.973,-77.056,-0.97,12.992,30.927,-9.336,0.817,-0.576,"Freefall"],[15.32,101.96,43.074,-77.418,-1.061,13.75,22.752,-8.181,0.863,-0.506,"Freefall"],[15.358,102.489,43.774,-77.7,-1.131,14.354,15.395,-7.067,0.899,-0.438,"Freefall"],[15.393,103.036,44.198,-77.947,-1.179,14.698,8.037,-6.321,0.919,-0.394,"Freefall"],[15.428,103.53,44.343,-78.148,-1.201,14.899,1.497,-5.831,0.932,-0.362,"Freefall"],[15.464,104.155,44.219,-78.381,-1.228,15.07,-6.678,-5.375,0.942,-0.335,"Freefall"],[15.5,104.659,43.873,-78.554,-1.249,15.177,-13.218,-5.066,0.949,-0.316,"Freefall"],[15.535,105.103,43.392,-78.699,-1.264,15.238,-18.94,-4.878,0.953,-0.302,"Freefall"],[15.573,105.739,42.416,-78.897,-1.284,15.315,-27.115,-4.63,0.957,-0.289,"Freefall"],[15.609,106.252,41.389,-79.042,-1.312,15.456,-33.655,-4.134,0.967,-0.255,"Freefall"],[15.645,106.833,39.974,-79.194,-1.319,15.497,-41.013,-3.98,0.969,-0.249,"Freefall"],[15.68,107.415,38.283,-79.341,-1.326,15.525,-48.37,-3.872,0.97,-0.242,"Freefall"],[15.716,107.932,36.548,-79.47,-1.326,15.525,-54.91,-3.871,0.97,-0.242,"Freefall"],[15.756,108.579,34.666,-79.631,-1.326,15.525,-1.855,-3.871,0.97,-0.242,"Landed"],[15.791,109.096,34.894,-79.761,-1.312,15.501,5.949,-3.964,0.969,-0.249,"Running"],[15.825,109.612,35.007,-79.898,-1.299,15.426,1.926,-4.247,0.963,-0.269,"Running"],[15.859,110.189,35.044,-80.062,-1.285,15.353,0.494,-4.502,0.959,-0.282,"Running"],[15.895,110.699,35.053,-80.217,-1.264,15.265,0.147,-4.792,0.953,-0.302,"Running"],[15.936,111.332,35.056,-80.426,-1.215,15.101,0.032,-5.287,0.942,-0.335,"Running"],[15.971,111.893,35.056,-80.64,-1.187,14.843,0.008,-5.974,0.927,-0.375,"Running"],[16.007,112.385,35.056,-80.846,-1.173,14.75,0.002,-6.2,0.922,-0.388,"Running"],[16.047,112.999,35.056,-81.104,-1.173,14.75,0,-6.2,0.922,-0.388,"Running"],[16.082,113.552,35.052,-81.336,-1.173,14.75,0.095,-6.2,0.922,-0.388,"Running"],[16.116,114.043,35.054,-81.546,-1.166,14.706,0.037,-6.303,0.919,-0.394,"Running"],[16.152,114.533,35.928,-81.756,-1.166,14.706,51.365,-6.303,0.919,-0.394,"Jumping"],[16.185,115.023,37.517,-81.966,-1.166,14.706,44.825,-6.303,0.919,-0.394,"Freefall"],[16.22,115.514,38.889,-82.176,-1.166,14.706,38.285,-6.303,0.919,-0.394,"Freefall"],[16.255,116.065,40.171,-82.412,-1.166,14.706,30.927,-6.303,0.919,-0.394,"Freefall"],[16.291,116.555,41.08,-82.622,-1.166,14.706,24.387,-6.303,0.919,-0.394,"Freefall"],[16.331,117.229,41.972,-82.911,-1.166,14.706,15.395,-6.303,0.919,-0.394,"Freefall"],[16.367,117.72,42.363,-83.121,-1.166,14.706,8.855,-6.303,0.919,-0.394,"Freefall"],[16.401,118.21,42.536,-83.331,-1.166,14.706,2.315,-6.303,0.919,-0.394,"Freefall"],[16.438,118.7,42.49,-83.542,-1.173,14.706,-4.225,-6.303,0.919,-0.394,"Freefall"],[16.476,119.316,42.127,-83.797,-1.187,14.829,-12.4,-6.009,0.927,-0.375,"Freefall"],[16.51,119.812,41.591,-83.993,-1.208,14.949,-18.94,-5.702,0.935,-0.355,"Freefall"],[16.548,120.375,40.727,-84.2,-1.235,15.071,-26.298,-5.374,0.942,-0.335,"Freefall"],[16.582,120.943,39.588,-84.392,-1.264,15.245,-33.655,-4.858,0.953,-0.302,"Landed"],[16.618,121.454,39.781,-84.547,-1.306,15.343,52.182,-4.539,0.961,-0.276,"Jumping"],[16.658,122.036,41.584,-84.693,-1.361,15.615,44.825,-3.49,0.977,-0.215,"Freefall"],[16.692,122.623,43.112,-84.813,-1.389,15.712,37.467,-3.019,0.982,-0.187,"Freefall"],[16.728,123.149,44.238,-84.902,-1.445,15.83,30.927,-2.322,0.99,-0.139,"Freefall"],[16.762,123.68,45.147,-84.958,-1.528,15.958,24.387,-1.145,0.998,-0.063,"Freefall"],[16.797,124.213,45.837,-84.965,-1.633,15.99,17.847,0.515,0.999,0.042,"Freefall"],[16.839,124.943,46.43,-84.901,-1.71,15.877,8.855,1.981,0.992,0.125,"Freefall"],[16.874,125.469,46.603,-84.816,-1.78,15.727,2.315,2.943,0.982,0.187,"Freefall"],[16.908,126.055,46.466,-84.685,-1.801,15.578,-8.668,3.651,0.974,0.228,"Landed"],[16.943,126.574,46.055,-84.563,-1.801,15.577,-15.208,3.654,0.974,0.228,"Running"],[16.983,127.223,45.227,-84.411,-1.801,15.577,-23.383,3.654,0.974,0.228,"Running"],[17.018,127.807,44.815,-84.274,-1.801,15.577,4.72,3.654,0.974,0.228,"Running"],[17.053,128.391,44.954,-84.137,-1.801,15.577,2.21,3.654,0.974,0.228,"Running"],[17.088,128.911,44.995,-84.015,-1.801,15.577,0.673,3.654,0.974,0.228,"Running"],[17.123,129.43,45.028,-83.894,-1.801,15.577,0.857,3.654,0.974,0.228,"Running"],[17.158,130.014,45.083,-83.757,-1.801,15.577,1.583,3.654,0.974,0.228,"Running"],[17.193,130.533,45.136,-83.635,-1.801,15.577,1.773,3.654,0.974,0.228,"Running"],[17.23,131.118,45.212,-83.498,-1.801,15.577,1.583,3.654,0.974,0.228,"Running"],[17.263,131.702,45.259,-83.361,-1.801,15.577,1.063,3.654,0.974,0.228,"Running"],[17.298,132.221,45.289,-83.239,-1.801,15.577,0.746,3.654,0.974,0.228,"Running"],[17.332,132.74,45.303,-83.117,-1.801,15.577,0.245,3.654,0.974,0.228,"Running"],[17.367,132.991,45.307,-83.058,-1.801,0.579,0.071,0.136,0,0,"Running"],[17.401,132.992,45.308,-83.058,-1.801,0,0.021,0,0,0,"Running"],[17.443,132.992,45.308,-83.058,-1.801,0,0.004,0,0,0,"Running"],[17.477,132.992,45.308,-83.058,-1.801,0,0.001,0,0,0,"Running"],[17.511,132.992,45.308,-83.058,-1.801,0,0,0,0,0,"Running"],[17.546,132.992,45.308,-83.058,-1.801,0,0,0,0,0,"Running"],[17.581,132.992,45.308,-83.058,-1.801,0,0,0,0,0,"Running"]]]==] },
	}

	local StopBtn = Instance.new("TextButton")
	StopBtn.Size = UDim2.new(1, -16, 0, 30)
	StopBtn.Position = UDim2.new(0, 8, 0, 4)
	StopBtn.BackgroundColor3 = Color3.fromRGB(58, 63, 78)
	StopBtn.Text = "Stop Autoplay"
	StopBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
	StopBtn.TextSize = 13
	StopBtn.Font = Enum.Font.GothamBold
	StopBtn.Parent = AutoplayPage
	addCorner(StopBtn, 6)

	local Status = Instance.new("TextLabel")
	Status.Size = UDim2.new(1, -16, 0, 18)
	Status.Position = UDim2.new(0, 8, 0, 74)
	Status.BackgroundTransparency = 1
	Status.Text = "Stand at the obby's start, then pick it"

	local Notice = Instance.new("TextLabel")
	Notice.Size = UDim2.new(1, -16, 0, 34)
	Notice.Position = UDim2.new(0, 8, 0, 38)
	Notice.BackgroundColor3 = Color3.fromRGB(90, 66, 20)
	Notice.BorderSizePixel = 0
	Notice.Text = "CLICK WHATEVER AUTOPLAY U NEED RIGHT WHEN THE COUNTDOWN HITS 0 ON THE CHALLENGE IT DOES NOT AUTO RUN THE RECORDINGS FOR U"
	Notice.TextColor3 = Color3.fromRGB(255, 225, 120)
	Notice.TextSize = 11
	Notice.TextWrapped = true
	Notice.Font = Enum.Font.GothamBold
	Notice.Parent = AutoplayPage
	addCorner(Notice, 6)
	Status.TextColor3 = Color3.fromRGB(150, 158, 178)
	Status.TextSize = 12
	Status.Font = Enum.Font.Gotham
	Status.Parent = AutoplayPage

	local List = Instance.new("ScrollingFrame")
	List.Size = UDim2.new(1, -16, 1, -100)
	List.Position = UDim2.new(0, 8, 0, 96)
	List.BackgroundTransparency = 1
	List.BorderSizePixel = 0
	List.ScrollBarThickness = 4
	List.CanvasSize = UDim2.new(0, 0, 0, 0)
	List.AutomaticCanvasSize = Enum.AutomaticSize.Y
	List.Parent = AutoplayPage

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -6, 0, 30)
	grid.CellPadding = UDim2.new(0, 6, 0, 6)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = List

	local playing = nil
	local activeHumanoid = nil

	local function stop(message)
		if not playing then
			return
		end
		playing:Disconnect()
		playing = nil
		if activeHumanoid and activeHumanoid.Parent then
			activeHumanoid.AutoRotate = true
			activeHumanoid:Move(Vector3.zero)
		end
		Status.Text = message
	end

	-- At the end of a run, make sure the teleporter you're standing on notices you
	local function touchEndPad(root, humanoid)
		root.AssemblyLinearVelocity = Vector3.zero
		if firetouchinterest then
			local nearby = Workspace:GetPartBoundsInBox(root.CFrame - Vector3.new(0, 2, 0), Vector3.new(4, 4, 4))
			for _, part in ipairs(nearby) do
				if part:FindFirstChildWhichIsA("TouchTransmitter") and not part:IsDescendantOf(root.Parent) then
					pcall(firetouchinterest, root, part, 0)
					pcall(firetouchinterest, root, part, 1)
				end
			end
		else
			humanoid.Jump = true
		end
	end

	local function play(recording)
		stop("Stopped")
		local character = LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or humanoid.Health <= 0 then
			Status.Text = "Your character isn't loaded"
			return
		end

		local frames = HttpService:JSONDecode(recording.frames)
		local elapsed, index, lastState, lastSet = 0, 1, nil, nil
		activeHumanoid = humanoid
		humanoid.AutoRotate = false
		Status.Text = "Playing " .. recording.name .. "..."

		playing = RunService.Heartbeat:Connect(function(delta)
			if not root.Parent or humanoid.Health <= 0 then
				stop("You died, so playback stopped")
				return
			end
			-- Moved far away by something else: a teleporter fired, so let it happen
			if lastSet and (root.Position - lastSet).Magnitude > 15 then
				stop("Teleported, so playback stopped")
				return
			end

			elapsed += delta
			while index < #frames - 1 and frames[index + 1][1] <= elapsed do
				index += 1
			end
			local a, b = frames[index], frames[index + 1]
			local alpha = math.clamp((elapsed - a[1]) / math.max(b[1] - a[1], 0.001), 0, 1)

			local from = CFrame.new(a[2], a[3], a[4]) * CFrame.Angles(0, a[5], 0)
			local to = CFrame.new(b[2], b[3], b[4]) * CFrame.Angles(0, b[5], 0)
			root.CFrame = from:Lerp(to, alpha)
			lastSet = root.Position
			root.AssemblyLinearVelocity = Vector3.new(a[6], a[7], a[8])
			humanoid:Move(Vector3.new(a[9], 0, a[10]))

			-- "Freefall" with no vertical speed is really walking, so keep the arms down
			local state = a[11]
			if state == "Freefall" and math.abs(a[7]) < 1.5 and math.abs(b[7]) < 1.5 then
				state = "Running"
			end

			local current = humanoid:GetState()
			if state == "Running" or state == "RunningNoPhysics" or state == "Landed" then
				if current == Enum.HumanoidStateType.Freefall or current == Enum.HumanoidStateType.Jumping
					or current == Enum.HumanoidStateType.Climbing then
					humanoid:ChangeState(Enum.HumanoidStateType.Running)
				end
				root.AssemblyLinearVelocity = Vector3.new(a[6], 0, a[8])
			elseif state ~= lastState and (state == "Jumping" or state == "Climbing" or state == "Freefall") then
				humanoid:ChangeState(Enum.HumanoidStateType[state])
			end
			lastState = state

			if elapsed >= frames[#frames][1] then
				stop("Finished " .. recording.name)
				touchEndPad(root, humanoid)
			end
		end)
	end

	for order, recording in ipairs(RECORDINGS) do
		local button = Instance.new("TextButton")
		button.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		button.Text = recording.name
		button.TextColor3 = Color3.fromRGB(240, 244, 255)
		button.TextSize = 13
		button.Font = Enum.Font.GothamBold
		button.LayoutOrder = order
		button.Parent = List
		addCorner(button, 6)
		button.MouseButton1Click:Connect(function()
			play(recording)
		end)
	end

	StopBtn.MouseButton1Click:Connect(function()
		stop("Stopped")
	end)
	StopBtn.Destroying:Connect(function()
		stop("Stopped")
	end)
end

task.wait()

-- ========================
-- SEARCH BAR AND HOVER EFFECTS
-- ========================
do
	local SearchBox = Instance.new("TextBox")
	SearchBox.Size = UDim2.new(1, -234, 0, 26)
	SearchBox.Position = UDim2.new(0, 120, 0.5, -13)
	SearchBox.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
	SearchBox.BorderSizePixel = 0
	SearchBox.PlaceholderText = "Search buttons..."
	SearchBox.Text = ""
	SearchBox.ClearTextOnFocus = false
	SearchBox.TextColor3 = Color3.fromRGB(240, 244, 255)
	SearchBox.TextSize = 13
	SearchBox.Font = Enum.Font.Gotham
	SearchBox.Parent = TopBar
	addCorner(SearchBox, 8)

	local Results = Instance.new("ScrollingFrame")
	Results.Size = UDim2.new(1, -120, 1, 0)
	Results.Position = UDim2.new(0, 120, 0, 0)
	Results.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
	Results.BorderSizePixel = 0
	Results.ScrollBarThickness = 4
	Results.CanvasSize = UDim2.new(0, 0, 0, 0)
	Results.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Results.Active = true
	Results.Visible = false
	Results.ZIndex = 10
	Results.Parent = ContentFrame

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.Parent = Results

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = Results

	local pages = {
		{ "Main", MainPage }, { "Autoplay", AutoplayPage },
		{ "Skins", SkinsPage }, { "Avatar", AvatarPage }, { "Name", NamePage },
		{ "Teamers", TeamersPage }, { "Notify Votes", LogsPage }, { "Settings", SettingsPage },
	}

	local function highlight(object)
		local ring = Instance.new("UIStroke")
		ring.Color = Color3.fromRGB(255, 225, 120)
		ring.Thickness = 2
		ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ring.Parent = object
		task.delay(1.5, function()
			ring:Destroy()
		end)
	end

	local function goTo(tabName, object)
		SearchBox.Text = ""
		showTab(tabName)
		if not object or not object.Parent then
			return
		end

		local node = object
		while node and node ~= ContentFrame do
			if SearchReveal[node] then
				SearchReveal[node]()
			end
			node = node.Parent
		end

		-- Scroll the result into view if it's inside a list
		local scroll = object:FindFirstAncestorOfClass("ScrollingFrame")
		if scroll then
			task.defer(function()
				local y = object.AbsolutePosition.Y - scroll.AbsolutePosition.Y + scroll.CanvasPosition.Y
				scroll.CanvasPosition = Vector2.new(0, math.max(0, y - 8))
			end)
		end
		highlight(object)
	end

	local function addResult(label, tabName, object, order)
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, 0, 0, 30)
		row.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		row.BorderSizePixel = 0
		row.Text = "  " .. label .. "   -   " .. tabName
		row.TextColor3 = Color3.fromRGB(240, 244, 255)
		row.TextSize = 13
		row.Font = Enum.Font.GothamBold
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.TextTruncate = Enum.TextTruncate.AtEnd
		row.LayoutOrder = order
		row.ZIndex = 11
		row.Parent = Results
		addCorner(row, 7)
		row.MouseButton1Click:Connect(function()
			goTo(tabName, object)
		end)
	end

	local function search()
		for _, child in ipairs(Results:GetChildren()) do
			if child:IsA("TextButton") or child:IsA("TextLabel") then
				child:Destroy()
			end
		end

		local query = SearchBox.Text:lower():match("^%s*(.-)%s*$")
		Results.Visible = query ~= ""
		if query == "" then
			return
		end

		local count, seen = 0, {}
		local function consider(label, tabName, object)
			local key = tabName .. "/" .. label
			if count < 30 and not seen[key] and label:lower():find(query, 1, true) then
				seen[key] = true
				count += 1
				addResult(label, tabName, object, count)
			end
		end

		for _, entry in ipairs(pages) do
			consider(entry[1] .. " tab", entry[1], nil)
		end
		for _, entry in ipairs(pages) do
			for _, object in ipairs(entry[2]:GetDescendants()) do
				local label = nil
				if object:IsA("TextButton") then
					label = object.Text
				elseif object:IsA("TextBox") then
					label = object.PlaceholderText
				end
				if label and #label > 1 then
					consider(label, entry[1], object)
				end
			end
		end

		if count == 0 then
			local empty = Instance.new("TextLabel")
			empty.Size = UDim2.new(1, 0, 0, 30)
			empty.BackgroundTransparency = 1
			empty.Text = "Nothing found"
			empty.TextColor3 = Color3.fromRGB(150, 158, 178)
			empty.TextSize = 13
			empty.Font = Enum.Font.Gotham
			empty.ZIndex = 11
			empty.Parent = Results
		end
	end

	SearchBox:GetPropertyChangedSignal("Text"):Connect(search)
	MinimizeBtn.MouseButton1Click:Connect(function()
		SearchBox.Text = ""
	end)

	-- Outline buttons while the mouse is over them
	local function addHover(button)
		if not button:IsA("TextButton") or button:FindFirstChildOfClass("UIStroke") then
			return
		end
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(130, 142, 255)
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Transparency = 1
		stroke.Parent = button
		button.MouseEnter:Connect(function()
			stroke.Transparency = 0.2
		end)
		button.MouseLeave:Connect(function()
			stroke.Transparency = 1
		end)
	end

	for index, object in ipairs(MainFrame:GetDescendants()) do
		addHover(object)
		if index % 200 == 0 then
			task.wait()
		end
	end
	MainFrame.DescendantAdded:Connect(function(object)
		task.defer(addHover, object)
	end)
end

-- Initialize both ESP buttons
local statueESP = createESPController({
	name = "Statue ESP",
	label = "STATUE",
	highlightName = "TRDStatueHighlight",
	boxName = "TRDStatueBox",
	tagName = "TRDStatueTag",
	color = Color3.fromRGB(0, 255, 140),
	activeBg = Color3.fromRGB(28, 74, 52),
	button = EspBtn,
	stroke = EspStroke,
	finder = findStatueTarget,
})

local bagESP = createMultiBagESPController()

-- ========================
-- BRING BAG (same method as the statue, one bag only)
-- ========================
local function findBagTarget()
	for _, target in ipairs(findBagTargets()) do
		if getPrimaryPart(target) then
			-- If BagScript sits in one piece of a model, move the whole bag
			local model = target.Parent
			if target:IsA("BasePart") and model and model:IsA("Model") and model.Name ~= "MainMap" then
				local count = 0
				for _, desc in ipairs(model:GetDescendants()) do
					if desc.Name == "BagScript" and desc:IsA("LuaSourceContainer") then
						count += 1
					end
				end
				-- A model with several BagScripts is a group of bags, not one bag
				if count == 1 then
					return model
				end
			end
			return target
		end
	end
	return nil
end

BringBagBtn.MouseButton1Click:Connect(function()
	bringToMe(findBagTarget(), "bag")
end)

ScreenGui.Destroying:Connect(function()
	if scanned.connection then
		scanned.connection:Disconnect()
	end
	statueESP.destroy()
	bagESP.destroy()
end)

task.spawn(startVoteWatcher)

-- ========================
-- INTRO: logo, blizzard and music in a window that turns into the menu
-- ========================
local function playIntro(showMenu)
	local ContentProvider = game:GetService("ContentProvider")
	local LENGTH, FADE_AT = 5, 4.35
	local ASPECT = 2671 / 2297

	local function decode(text)
		local alphabet, values = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", {}
		for index = 1, 64 do
			values[string.byte(alphabet, index)] = index - 1
		end
		local bytes, bits, count = {}, 0, 0
		for index = 1, #text do
			local value = values[string.byte(text, index)]
			if value then
				bits = bits * 64 + value
				count += 6
				if count >= 8 then
					count -= 8
					local byte = math.floor(bits / 2 ^ count)
					bits -= byte * 2 ^ count
					table.insert(bytes, string.char(byte))
				end
			end
		end
		return table.concat(bytes)
	end

	-- Saves a picture in the executor's folder so Roblox can show it
	local function loadPicture(fileName, data)
		local ok, image = pcall(function()
			writefile(fileName, decode(data))
			return getcustomasset(fileName)
		end)
		return ok and image or nil
	end

	-- Your logo and the night picture, stored as text so everyone who runs this has them
	local LOGO_DATA = [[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]]
	local NIGHT_DATA = [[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]]

	local gui = Instance.new("ScreenGui")
	gui.Name = "TRDIntroGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 1000
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = guiParent

	local function make(class, parent, zIndex)
		local object = Instance.new(class)
		object.BorderSizePixel = 0
		object.BackgroundTransparency = 1
		object.Size = UDim2.new(1, 0, 1, 0)
		object.ZIndex = zIndex
		object.Parent = parent
		return object
	end

	-- Same size and spot as the menu
	local WIDE, TALL = MainFrame.Size.X.Offset, MainFrame.Size.Y.Offset
	local Window = make("Frame", gui, 1)
	Window.Position = MainFrame.Position
	Window.Size = MainFrame.Size
	Window.ClipsDescendants = true

	local Backdrop = make("Frame", Window, 1)
	Backdrop.BackgroundColor3 = Color3.fromRGB(7, 12, 22)

	local Border = Instance.new("UIStroke")
	Border.Color = Color3.fromRGB(205, 228, 255)
	Border.Thickness = 2
	Border.Transparency = 1
	Border.Parent = Window

	-- Everything on the stage is placed as a fraction of the original picture
	local Stage = make("Frame", Window, 2)
	Stage.AnchorPoint = Vector2.new(0.5, 0.5)

	local nightImage = loadPicture("Blizzard_intro_night.jpg", NIGHT_DATA)
	local logoImage = loadPicture("Blizzard_intro_logo.png", LOGO_DATA)

	local Night = make("ImageLabel", Stage, 1)
	Night.Image = nightImage or ""
	Night.ImageTransparency = 1

	-- Logo letters: where each one starts in the logo picture (900 x 186)
	local CUTS = { 0, 116, 236, 294, 418, 541, 658, 776, 900 }
	local WORD = "BLIZZARD"
	local Logo = make("Frame", Stage, 2)
	Logo.AnchorPoint = Vector2.new(0.5, 0.5)

	-- Without file support the logo is drawn with Roblox fonts instead
	local function makeText(parent, text, font)
		local label = make("TextLabel", parent, 1)
		label.Text = text
		label.Font = font
		label.TextScaled = true
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextTransparency = 1
		return label
	end

	local letters = {}
	for index = 1, #WORD do
		local left, right = CUTS[index], CUTS[index + 1]
		local letter
		if logoImage then
			letter = make("ImageLabel", Logo, 1)
			letter.Image = logoImage
			letter.ImageRectOffset = Vector2.new(left, 0)
			letter.ImageRectSize = Vector2.new(right - left, 186)
			letter.ImageTransparency = 1
		else
			letter = makeText(Logo, WORD:sub(index, index), Enum.Font.LuckiestGuy)
		end
		letter.AnchorPoint = Vector2.new(0.5, 0.5)
		letter.Size = UDim2.new((right - left) / 900, 0, 1, 0)
		table.insert(letters, { object = letter, x = (left + right) / 1800, size = letter.Size })
	end

	-- "TRD Script" is uncovered from left to right
	local Curtain = make("Frame", Stage, 3)
	Curtain.Position = UDim2.new(0.3482, 0, 0.5207, 0)
	Curtain.ClipsDescendants = true
	local Subtitle
	if logoImage then
		Subtitle = make("ImageLabel", Curtain, 1)
		Subtitle.Image = logoImage
		Subtitle.ImageRectOffset = Vector2.new(0, 190)
		Subtitle.ImageRectSize = Vector2.new(443, 102)
	else
		Subtitle = makeText(Curtain, "TRD Script", Enum.Font.IndieFlower)
	end

	local flakes = {}
	for index = 1, 60 do
		local size = math.random(2, 4)
		local flake = make("Frame", Window, 3)
		flake.Size = UDim2.new(0, size, 0, size)
		flake.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		addCorner(flake, 2)
		table.insert(flakes, { object = flake, size = size, x = math.random(), y = math.random(), speed = size / 14 + 0.06, clear = 0.8 - size * 0.15 })
	end

	local Flash = make("Frame", Window, 4)
	Flash.BackgroundColor3 = Color3.fromRGB(205, 228, 255)

	local SkipLabel = make("TextLabel", Window, 5)
	SkipLabel.Position = UDim2.new(1, -78, 1, -24)
	SkipLabel.Size = UDim2.new(0, 72, 0, 18)
	SkipLabel.Text = "Tap to skip"
	SkipLabel.TextSize = 11
	SkipLabel.Font = Enum.Font.GothamMedium
	SkipLabel.TextColor3 = Color3.fromRGB(190, 205, 225)

	local music = Instance.new("Sound")
	music.Name = "TRDIntroMusic"
	music.SoundId = "rbxassetid://" .. INTRO_MUSIC
	music.Volume = 0.8
	music.Parent = gui

	-- ---- Animation ----

	-- How far along something is, from 0 to 1
	local function progress(now, start, length)
		return math.clamp((now - start) / length, 0, 1)
	end

	local function bounce(p)
		if p < 1 / 2.75 then
			return 7.5625 * p * p
		elseif p < 2 / 2.75 then
			return 7.5625 * (p - 1.5 / 2.75) ^ 2 + 0.75
		elseif p < 2.5 / 2.75 then
			return 7.5625 * (p - 2.25 / 2.75) ^ 2 + 0.9375
		end
		return 7.5625 * (p - 2.625 / 2.75) ^ 2 + 0.984375
	end

	local SLAM = 1.5
	-- time stays at 0 while things load. clock always runs, so snow keeps falling.
	local time, clock, started, finished = 0, 0, false, false

	local function draw(delta)
		local shown = 1 - progress(time, FADE_AT, LENGTH - FADE_AT)
		local slam = progress(time, SLAM, 0.45)

		Backdrop.BackgroundTransparency = 1 - progress(clock, 0, 0.3) * shown
		Border.Transparency = 1 - progress(clock, 0, 0.3) * shown

		-- Slow zoom, a shake when the logo lands and a push towards you at the end
		local width = math.max(WIDE, TALL * ASPECT) * 1.15
		width *= 1 + 0.06 * time / LENGTH + 0.25 * (1 - shown) ^ 2
		local shake = time >= SLAM and (1 - slam) * 6 or 0
		Stage.Size = UDim2.new(0, width, 0, width / ASPECT)
		Stage.Position = UDim2.new(0.5, math.sin(clock * 70) * shake, 0.5, math.cos(clock * 57) * shake)

		Night.ImageTransparency = 1 - progress(time, SLAM - 0.05, 0.25) * shown

		local pulse = time >= SLAM and 1 + 0.1 * (1 - slam) ^ 2 or 1
		Logo.Position = UDim2.new(0.4918, 0, 0.4258, 0)
		Logo.Size = UDim2.new(0.6144 * pulse, 0, 0.148 * pulse, 0)
		for index, letter in ipairs(letters) do
			local fall = progress(time, 0.15 + (index - 1) * 0.12, 0.5)
			local wave = math.sin(progress(time, 2.9 + index * 0.07, 0.35) * math.pi)
			local object = letter.object
			object.Position = UDim2.new(letter.x, 0, 0.5 - (1 - bounce(fall)) * 1.3 - wave * 0.16, 0)
			object.Rotation = (1 - bounce(fall)) * (index % 2 == 0 and 16 or -16)
			local clear = 1 - math.min(fall * 4, 1) * shown
			if logoImage then
				object.ImageTransparency = clear
			else
				object.TextTransparency = clear
			end
		end

		local written = progress(time, 1.95, 0.7)
		Curtain.Size = UDim2.new(0.3021 * written, 0, 0.0805, 0)
		Subtitle.Size = UDim2.new(1 / math.max(written, 0.01), 0, 1, 0)
		if logoImage then
			Subtitle.ImageTransparency = 1 - shown
		else
			Subtitle.TextTransparency = 1 - shown
		end

		-- The wind picks up when the logo lands
		local gust = 1 + 9 * math.sin(progress(time, SLAM - 0.1, 1.5) * math.pi)
		for _, flake in ipairs(flakes) do
			flake.x = (flake.x + delta * flake.speed * 0.35 * gust) % 1.1
			flake.y = (flake.y + delta * flake.speed * (1 + gust * 0.12)) % 1.1
			-- Flakes stretch into streaks in the strong wind
			flake.object.Size = UDim2.new(0, flake.size * (1 + (gust - 1) * 0.35), 0, flake.size)
			flake.object.Position = UDim2.new(flake.x - 0.05, 0, flake.y - 0.05, 0)
			flake.object.BackgroundTransparency = 1 - (1 - flake.clear) * shown
		end

		Flash.BackgroundTransparency = time >= SLAM and 1 - 0.6 * (1 - slam) ^ 2 or 1
		SkipLabel.TextTransparency = 1 - 0.7 * shown
		music.Volume = 0.8 * shown
	end

	local connection
	connection = RunService.RenderStepped:Connect(function(delta)
		clock += delta
		if started then
			time = math.min(time + delta, LENGTH)
		end
		-- The menu waits underneath while the intro fades away
		if time >= FADE_AT then
			showMenu()
		end
		if not gui.Parent or time >= LENGTH then
			finished = true
			connection:Disconnect()
			return
		end
		draw(delta)
	end)

	local SkipBtn = make("TextButton", Window, 6)
	SkipBtn.Text = ""
	SkipBtn.AutoButtonColor = false
	SkipBtn.MouseButton1Click:Connect(function()
		started = true
		time = math.max(time, FADE_AT)
	end)

	-- Give the pictures and music a moment to load, but never wait long
	local function waitFor(seconds, check)
		local limit = tick() + seconds
		while tick() < limit and not started and not check() do
			task.wait()
		end
	end
	local loaded = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ Night, letters[1].object, music })
		end)
		loaded = true
	end)
	waitFor(3, function()
		return loaded
	end)
	waitFor(0.5, function()
		return music.IsLoaded
	end)
	music:Play()
	started = true
	local limit = tick() + LENGTH + 1
	while not finished and tick() < limit do
		task.wait()
	end
	connection:Disconnect()
	gui:Destroy()
end

MainFrame.Visible = true

if INTRO then
	local menuShown = false
	MainFrame.Visible = false

	local function showMenu()
		if menuShown or not ScreenGui.Parent then
			return
		end
		menuShown = true
		MainFrame.Visible = true
	end

	-- The menu opens no matter what happens to the intro
	task.delay(12, showMenu)
	task.spawn(function()
		local ok, problem = pcall(playIntro, showMenu)
		if not ok then
			local leftover = guiParent:FindFirstChild("TRDIntroGui")
			if leftover then
				leftover:Destroy()
			end
			addLog("Intro failed: " .. tostring(problem), Color3.fromRGB(255, 120, 120))
		end
		showMenu()
	end)
end
