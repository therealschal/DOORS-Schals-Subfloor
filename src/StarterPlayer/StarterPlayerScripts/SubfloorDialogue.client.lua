-- Client-side dialogue UI for the Subfloor post-collapse scene.
-- Character dialogue is intentionally in English.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("SubfloorDialogueEvent")

local dialogue = {
	{speaker = "PLAYER", text = "Can we PLEASE have one normal day?"},
	{speaker = "SCHAL", text = "No."},
	{speaker = "MOONLIGHT", text = "Schal..."},
	{speaker = "SCHAL", text = "What?"},
}

local gui = Instance.new("ScreenGui")
gui.Name = "SubfloorDialogueGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "DialoguePanel"
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 0.94, 0)
panel.Size = UDim2.new(0.82, 0, 0, 132)
panel.BackgroundColor3 = Color3.fromRGB(9, 18, 33)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(111, 178, 232)
stroke.Thickness = 1.5
stroke.Transparency = 0.2
stroke.Parent = panel

local speaker = Instance.new("TextLabel")
speaker.Name = "Speaker"
speaker.BackgroundTransparency = 1
speaker.Position = UDim2.fromOffset(18, 12)
speaker.Size = UDim2.new(1, -36, 0, 24)
speaker.Font = Enum.Font.GothamBold
speaker.TextSize = 15
speaker.TextXAlignment = Enum.TextXAlignment.Left
speaker.TextColor3 = Color3.fromRGB(135, 205, 255)
speaker.Parent = panel

local line = Instance.new("TextLabel")
line.Name = "Line"
line.BackgroundTransparency = 1
line.Position = UDim2.fromOffset(18, 40)
line.Size = UDim2.new(1, -36, 0, 54)
line.Font = Enum.Font.Gotham
line.TextSize = 20
line.TextWrapped = true
line.TextXAlignment = Enum.TextXAlignment.Left
line.TextYAlignment = Enum.TextYAlignment.Center
line.TextColor3 = Color3.fromRGB(238, 246, 255)
line.Parent = panel

local continueButton = Instance.new("TextButton")
continueButton.Name = "Continue"
continueButton.AnchorPoint = Vector2.new(1, 1)
continueButton.Position = UDim2.new(1, -14, 1, -10)
continueButton.Size = UDim2.fromOffset(112, 28)
continueButton.BackgroundColor3 = Color3.fromRGB(36, 83, 125)
continueButton.TextColor3 = Color3.fromRGB(255, 255, 255)
continueButton.Font = Enum.Font.GothamBold
continueButton.TextSize = 13
continueButton.Text = "Continue  ›"
continueButton.AutoButtonColor = true
continueButton.Parent = panel

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = continueButton

local running = false
local currentIndex = 0
local typing = false
local skipTyping = false

local function typeLine(text)
	typing = true
	skipTyping = false
	line.Text = ""
	for i = 1, #text do
		if skipTyping then
			break
		end
		line.Text = string.sub(text, 1, i)
		task.wait(0.022)
	end
	line.Text = text
	typing = false
end

local function showLine()
	currentIndex += 1
	local entry = dialogue[currentIndex]
	if not entry then
		running = false
		local fade = TweenService:Create(panel, TweenInfo.new(0.25), {BackgroundTransparency = 1})
		fade:Play()
		fade.Completed:Wait()
		gui.Enabled = false
		panel.BackgroundTransparency = 0.08
		return
	end

	speaker.Text = entry.speaker
	if entry.speaker == "MOONLIGHT" then
		speaker.TextColor3 = Color3.fromRGB(157, 224, 255)
	elseif entry.speaker == "SCHAL" then
		speaker.TextColor3 = Color3.fromRGB(120, 173, 255)
	else
		speaker.TextColor3 = Color3.fromRGB(215, 225, 240)
	end
	typeLine(entry.text)
end

continueButton.Activated:Connect(function()
	if not running then
		return
	end
	if typing then
		skipTyping = true
		return
	end
	showLine()
end)

remote.OnClientEvent:Connect(function(sceneName)
	if sceneName ~= "PostCollapseBanter" or running then
		return
	end
	running = true
	currentIndex = 0
	gui.Enabled = true
	showLine()
end)
