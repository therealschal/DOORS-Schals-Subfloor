-- Studio-only developer panel for DOORS: Schal's Subfloor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
	return
end

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("SubfloorDevCommand")

local gui = Instance.new("ScreenGui")
gui.Name = "SubfloorDevPanel"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = player:WaitForChild("PlayerGui")

local toggle = Instance.new("TextButton")
toggle.Name = "Toggle"
toggle.Size = UDim2.fromOffset(130, 34)
toggle.Position = UDim2.fromOffset(16, 16)
toggle.BackgroundColor3 = Color3.fromRGB(24, 35, 52)
toggle.TextColor3 = Color3.fromRGB(190, 235, 255)
toggle.Text = "DEV PANEL  [F4]"
toggle.TextSize = 14
toggle.Font = Enum.Font.GothamBold
toggle.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(230, 310)
panel.Position = UDim2.fromOffset(16, 58)
panel.BackgroundColor3 = Color3.fromRGB(18, 25, 38)
panel.BorderSizePixel = 0
panel.Visible = true
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 38)
title.Position = UDim2.fromOffset(10, 4)
title.BackgroundTransparency = 1
title.Text = "SCHAL'S SUBFLOOR"
title.TextColor3 = Color3.fromRGB(120, 210, 255)
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 20)
subtitle.Position = UDim2.fromOffset(10, 34)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Developer tools • Studio only"
subtitle.TextColor3 = Color3.fromRGB(155, 165, 180)
subtitle.TextSize = 11
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = panel

local commands = {
	{label = "Give Crucifix", command = "Crucifix"},
	{label = "Give Flashlight", command = "Flashlight"},
	{label = "Give Vitamins", command = "Vitamins"},
	{label = "Heal", command = "Heal"},
	{label = "Reset Character", command = "Reset"},
	{label = "Teleport to Seek Chase", command = "TeleportSeek"},
}

for index, entry in ipairs(commands) do
	local button = Instance.new("TextButton")
	button.Name = entry.command .. "Button"
	button.Size = UDim2.new(1, -20, 0, 34)
	button.Position = UDim2.fromOffset(10, 62 + (index - 1) * 39)
	button.BackgroundColor3 = Color3.fromRGB(39, 57, 78)
	button.TextColor3 = Color3.fromRGB(235, 242, 250)
	button.Text = entry.label
	button.TextSize = 13
	button.Font = Enum.Font.GothamMedium
	button.AutoButtonColor = true
	button.Parent = panel

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 6)
	buttonCorner.Parent = button

	button.Activated:Connect(function()
		remote:FireServer(entry.command)
	end)
end

toggle.Activated:Connect(function()
	panel.Visible = not panel.Visible
end)

local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F4 then
		panel.Visible = not panel.Visible
	end
end)
