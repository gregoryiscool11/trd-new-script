-- Total Roblox Drama - Combined Vote Logger, Statue ESP & Bag ESP GUI
-- Votes: workspace.Chart.ChartGui.Store.Players.<Username>.Votes.<1..10>.Value (voter from .char)
-- Statue ESP: workspace.MainMap > [any descendant] > StatueScript
-- Bag ESP: workspace.MainMap > [any descendant] matching "BagScript" or "bag"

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
for _, name in ipairs({ "TRDVoteLoggerGui", "TRDStatueTracerGui", "TRDStatueHighlightGui", "TRDStatueESPGui", "TRDCombinedGui" }) do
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
MainFrame.Size = UDim2.new(0, 380, 0, 318)
MainFrame.Position = UDim2.new(0.5, -190, 0.22, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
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
TopCorner.CornerRadius = UDim.new(0, 8)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -120, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Blizzard"
TitleLabel.TextColor3 = Color3.fromRGB(240, 244, 255)
TitleLabel.TextSize = 14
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

-- Footer
local FooterLabel = Instance.new("TextLabel")
FooterLabel.Size = UDim2.new(1, -16, 0, 16)
FooterLabel.Position = UDim2.new(0, 8, 1, -18)
FooterLabel.BackgroundTransparency = 1
FooterLabel.Text = "TikTok: gregstrd"
FooterLabel.TextColor3 = Color3.fromRGB(140, 148, 170)
FooterLabel.TextSize = 11
FooterLabel.Font = Enum.Font.Gotham
FooterLabel.Parent = ContentFrame

-- Tabs
local function addCorner(object, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = object
end

local function makeTabButton(text, position)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1 / 3, -11, 0, 28)
	button.Position = position
	button.BorderSizePixel = 0
	button.Text = text
	button.TextSize = 13
	button.Font = Enum.Font.GothamBold
	button.Parent = ContentFrame
	addCorner(button, 6)
	return button
end

local function makePage()
	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, 0, 1, -62)
	page.Position = UDim2.new(0, 0, 0, 44)
	page.BackgroundTransparency = 1
	page.Parent = ContentFrame
	return page
end

local MainTabBtn = makeTabButton("Main", UDim2.new(0, 8, 0, 8))
local TeamersTabBtn = makeTabButton("Teamers", UDim2.new(1 / 3, 5, 0, 8))
local LogsTabBtn = makeTabButton("Logs", UDim2.new(2 / 3, 3, 0, 8))
local MainPage = makePage()
local LogsPage = makePage()
local TeamersPage = makePage()

local unreadVotes = 0

local function showTab(name)
	local onLogs = name == "Logs"
	MainPage.Visible = name == "Main"
	TeamersPage.Visible = name == "Teamers"
	LogsPage.Visible = onLogs
	ClearBtn.Visible = onLogs

	for button, active in pairs({ [MainTabBtn] = name == "Main", [TeamersTabBtn] = name == "Teamers", [LogsTabBtn] = onLogs }) do
		button.BackgroundColor3 = active and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(34, 38, 48)
		button.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 158, 178)
	end

	if onLogs then
		unreadVotes = 0
		LogsTabBtn.Text = "Logs"
	end
end

TeamersTabBtn.MouseButton1Click:Connect(function()
	showTab("Teamers")
end)
MainTabBtn.MouseButton1Click:Connect(function()
	showTab("Main")
end)
LogsTabBtn.MouseButton1Click:Connect(function()
	showTab("Logs")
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

local function addLog(text, color)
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
	entry.Parent = LogScroll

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

	if not LogsPage.Visible then
		unreadVotes += 1
		LogsTabBtn.Text = "Logs (" .. unreadVotes .. ")"
	end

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
	table.clear(lastLoggedKey)
end)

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

local function recordVote(playerEntry, roundName, votedCharacterName)
	local target = tostring(votedCharacterName or ""):match("^%s*(.-)%s*$")
	if target == "" or target:lower() == "none" or target:lower() == "nil" then
		return
	end

	local voterChar = getVoterCharacterName(playerEntry)
	local key = playerEntry.Name .. ":" .. roundName .. ":" .. target:lower()
	if lastLoggedKey[key] then
		return
	end
	lastLoggedKey[key] = true

	addVote(roundName, voterChar, target)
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
		recordVote(playerEntry, roundNode.Name, valObj.Value)
		table.insert(conns, valObj.Changed:Connect(function(newVal)
			recordVote(playerEntry, roundNode.Name, newVal)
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
	return num ~= nil and num >= 1 and num <= 10 and math.floor(num) == num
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
		addLog("Vote watcher: could not find ChartGui.Store.Players", Color3.fromRGB(255, 120, 120))
		return
	end

	addLog("Watching votes (using char names)...", Color3.fromRGB(140, 195, 255))

	for _, entry in ipairs(storePlayers:GetChildren()) do
		watchPlayerEntry(entry)
	end

	storePlayers.ChildAdded:Connect(function(entry)
		watchPlayerEntry(entry)
	end)
end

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

-- ========================
-- FINDERS
-- ========================
local function findStatueTarget()
	local mainMap = Workspace:FindFirstChild("MainMap")
	if not mainMap then
		return nil
	end

	for _, desc in ipairs(mainMap:GetDescendants()) do
		if desc.Name == "StatueScript" and desc:IsA("LuaSourceContainer") and desc.Parent then
			return desc.Parent
		end
	end

	return nil
end

local function findBagTargets()
	local mainMap = Workspace:FindFirstChild("MainMap")
	if not mainMap then
		return {}
	end

	local targets = {}
	local seen = {}

	-- Match the Statue finder: use the parent of each matching script.
	-- Unlike the Statue finder, keep every unique BagScript parent.
	for _, desc in ipairs(mainMap:GetDescendants()) do
		if desc.Name == "BagScript" and desc:IsA("LuaSourceContainer") and desc.Parent then
			local target = desc.Parent
			if not seen[target] then
				seen[target] = true
				table.insert(targets, target)
			end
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
	statueESP.destroy()
	bagESP.destroy()
end)

task.spawn(startVoteWatcher)
