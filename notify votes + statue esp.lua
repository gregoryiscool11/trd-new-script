-- Total Roblox Drama - Combined Vote Logger & Statue ESP GUI
-- Votes: workspace.Chart.ChartGui.Store.Players.<Username>.Votes.<1..10>.Value (voter from .char)
-- Statue ESP: workspace.MainMap > [any descendant] > StatueScript (no hardcoded "tlkrsuliwe")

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

local oldHighlight = Workspace:FindFirstChild("TRDStatueHighlight")
if oldHighlight then
	oldHighlight:Destroy()
end

-- Build Combined GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TRDCombinedGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 380, 0, 300)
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
TitleLabel.Text = "TRD Hub — Votes & Statue ESP"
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

-- Controls Row (Statue ESP Toggle)
local ControlsBar = Instance.new("Frame")
ControlsBar.Size = UDim2.new(1, -16, 0, 36)
ControlsBar.Position = UDim2.new(0, 8, 0, 8)
ControlsBar.BackgroundTransparency = 1
ControlsBar.Parent = ContentFrame

local EspBtn = Instance.new("TextButton")
EspBtn.Name = "StatueESPBtn"
EspBtn.Size = UDim2.new(1, 0, 1, 0)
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

-- Vote Log ScrollingFrame
local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Name = "LogScroll"
LogScroll.Size = UDim2.new(1, -16, 1, -60)
LogScroll.Position = UDim2.new(0, 8, 0, 52)
LogScroll.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
LogScroll.BorderSizePixel = 0
LogScroll.ScrollBarThickness = 5
LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogScroll.Parent = ContentFrame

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

	task.defer(function()
		LogScroll.CanvasPosition = Vector2.new(0, math.max(0, LogScroll.AbsoluteCanvasSize.Y))
	end)
end

ClearBtn.MouseButton1Click:Connect(function()
	for _, child in ipairs(LogScroll:GetChildren()) do
		if child:IsA("TextLabel") then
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

	addLog(string.format("[R%s] %s voted for %s", roundName, voterChar, target), Color3.fromRGB(165, 235, 185))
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
-- STATUE ESP MODULE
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

local highlight = Instance.new("Highlight")
highlight.Name = "TRDStatueHighlight"
highlight.FillColor = Color3.fromRGB(0, 255, 140)
highlight.FillTransparency = 0.35
highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
highlight.OutlineTransparency = 0
highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
highlight.Enabled = false
highlight.Parent = Workspace

local box = Instance.new("SelectionBox")
box.Name = "TRDStatueBox"
box.Color3 = Color3.fromRGB(0, 255, 140)
box.LineThickness = 0.06
box.SurfaceTransparency = 0.75
box.SurfaceColor3 = Color3.fromRGB(0, 255, 140)
box.Visible = false
box.Parent = guiParent

local billboard = Instance.new("BillboardGui")
billboard.Name = "TRDStatueTag"
billboard.Size = UDim2.new(0, 140, 0, 34)
billboard.StudsOffset = Vector3.new(0, 3, 0)
billboard.AlwaysOnTop = true
billboard.Enabled = false
billboard.Parent = guiParent

local tagLabel = Instance.new("TextLabel")
tagLabel.Size = UDim2.new(1, 0, 1, 0)
tagLabel.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
tagLabel.BackgroundTransparency = 0.25
tagLabel.TextColor3 = Color3.fromRGB(0, 255, 140)
tagLabel.TextStrokeTransparency = 0.2
tagLabel.Font = Enum.Font.GothamBold
tagLabel.TextSize = 13
tagLabel.Text = "STATUE"
tagLabel.Parent = billboard

local tagCorner = Instance.new("UICorner")
tagCorner.CornerRadius = UDim.new(0, 6)
tagCorner.Parent = tagLabel

local espEnabled = false
local espConn = nil
local lastScan = 0
local currentTarget = nil
local currentPart = nil

local function clearESP()
	currentTarget = nil
	currentPart = nil
	highlight.Enabled = false
	highlight.Adornee = nil
	box.Visible = false
	box.Adornee = nil
	billboard.Enabled = false
	billboard.Adornee = nil
end

local function attachESP(target)
	local part = getPrimaryPart(target)
	if not target or not part then
		clearESP()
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

local function stopESP()
	espEnabled = false
	if espConn then
		espConn:Disconnect()
		espConn = nil
	end
	clearESP()
	EspBtn.Text = "Statue ESP: OFF"
	EspBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
	EspStroke.Color = Color3.fromRGB(75, 83, 104)
end

local function startESP()
	espEnabled = true
	lastScan = 0
	EspBtn.Text = "Statue ESP: ON"
	EspBtn.BackgroundColor3 = Color3.fromRGB(28, 74, 52)
	EspStroke.Color = Color3.fromRGB(0, 255, 140)

	espConn = RunService.RenderStepped:Connect(function()
		if not espEnabled then
			return
		end

		if (not currentTarget or not currentTarget.Parent or not currentPart or not currentPart.Parent) and (tick() - lastScan >= 0.75) then
			lastScan = tick()
			attachESP(findStatueTarget())
		end

		if currentPart and currentPart.Parent then
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local dist = math.floor((currentPart.Position - root.Position).Magnitude)
				tagLabel.Text = string.format("STATUE [%dm]", dist)
			else
				tagLabel.Text = "STATUE"
			end
		end
	end)
end

EspBtn.MouseButton1Click:Connect(function()
	if espEnabled then
		stopESP()
	else
		startESP()
	end
end)

ScreenGui.Destroying:Connect(function()
	stopESP()
	highlight:Destroy()
	box:Destroy()
	billboard:Destroy()
end)

task.spawn(startVoteWatcher)
