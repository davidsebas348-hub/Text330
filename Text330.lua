local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- =====================
-- TOGGLE REAL
-- =====================
if _G.TeleportPlayerGUI then
	_G.TeleportPlayerGUI:Destroy()
	_G.TeleportPlayerGUI = nil
	return
end

-- =====================
-- GUI
-- =====================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TeleportPlayerGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

_G.TeleportPlayerGUI = ScreenGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 250, 0, 120)
Frame.Position = UDim2.new(0.4, 0, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
Frame.Active = true
Frame.Parent = ScreenGui

local UICorner = Instance.new("UICorner", Frame)

local TextBox = Instance.new("TextBox")
TextBox.Size = UDim2.new(0, 220, 0, 40)
TextBox.Position = UDim2.new(0, 15, 0, 15)
TextBox.PlaceholderText = "Nombre del jugador..."
TextBox.Text = ""
TextBox.TextColor3 = Color3.new(1,1,1)
TextBox.BackgroundColor3 = Color3.fromRGB(40,40,40)
TextBox.Parent = Frame

local Button = Instance.new("TextButton")
Button.Size = UDim2.new(0, 220, 0, 40)
Button.Position = UDim2.new(0, 15, 0, 65)
Button.Text = "Teleport"
Button.BackgroundColor3 = Color3.fromRGB(60,60,60)
Button.TextColor3 = Color3.new(1,1,1)
Button.Parent = Frame

-- =====================
-- DRAG SYSTEM (Mobile + PC)
-- =====================

local dragging = false
local dragInput
local dragStart
local startPos

local function update(input)
	local delta = input.Position - dragStart
	Frame.Position = UDim2.new(
		startPos.X.Scale,
		startPos.X.Offset + delta.X,
		startPos.Y.Scale,
		startPos.Y.Offset + delta.Y
	)
end

Frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		
		dragging = true
		dragStart = input.Position
		startPos = Frame.Position
		
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

Frame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement
	or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		update(input)
	end
end)

-- =====================
-- BUSCAR JUGADOR
-- =====================

local function findPlayerByText(text)
	text = string.lower(text)

	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			
			local username = string.lower(player.Name)
			local display = string.lower(player.DisplayName)
			
			if string.find(username, text) or string.find(display, text) then
				return player
			end
		end
	end
	
	return nil
end

-- =====================
-- TELEPORT
-- =====================

Button.MouseButton1Click:Connect(function()
	local targetPlayer = findPlayerByText(TextBox.Text)
	
	if not targetPlayer then
		return
	end
	
	if targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
		
		local myCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		local myRoot = myCharacter:WaitForChild("HumanoidRootPart")
		
		local targetRoot = targetPlayer.Character.HumanoidRootPart
		
		myRoot.CFrame = targetRoot.CFrame * CFrame.new(0,0,1)
	end
end)
