local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Teddik"
ScreenGui.Parent = game.CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 350)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -175)
MainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.Text = "Teddik Hub"
Title.TextSize = 14
Title.Parent = MainFrame

local NoclipEnabled = false
local FlyEnabled = false
local InfiniteJumpEnabled = false

local flySpeed = 50
local BV, BG

RunService.Stepped:Connect(function()
    if NoclipEnabled and LocalPlayer.Character then
        for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end
end)

local function ToggleNoclip()
    NoclipEnabled = not NoclipEnabled
end

UIS.JumpRequest:Connect(function()
    if InfiniteJumpEnabled then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

local function ToggleFly()
    FlyEnabled = not FlyEnabled

    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        return
    end

    if FlyEnabled then
        BV = Instance.new("BodyVelocity")
        BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        BV.Velocity = Vector3.zero
        BV.Parent = char.HumanoidRootPart

        BG = Instance.new("BodyGyro")
        BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        BG.CFrame = char.HumanoidRootPart.CFrame
        BG.Parent = char.HumanoidRootPart

        RunService.RenderStepped:Connect(function()
            if not FlyEnabled then return end

            local cam = workspace.CurrentCamera
            local move = Vector3.zero

            if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.new(0, 1, 0) end

            BV.Velocity = move * flySpeed
            BG.CFrame = cam.CFrame
        end)
    else
        if BV then BV:Destroy() end
        if BG then BG:Destroy() end
    end
end

local function TeleportToRandom()
    local players = Players:GetPlayers()
    if #players <= 1 then return end

    local target
    repeat
        target = players[math.random(1, #players)]
    until target ~= LocalPlayer and target.Character and target.Character:FindFirstChild("HumanoidRootPart")

    LocalPlayer.Character:MoveTo(target.Character.HumanoidRootPart.Position)
end

local buttons = {
    {"Noclip", ToggleNoclip},
    {"Fly", ToggleFly},
    {"Infinity Jump", function() InfiniteJumpEnabled = not InfiniteJumpEnabled end},
    {"Teleport to Random", TeleportToRandom}
}

for i, data in ipairs(buttons) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.8, 0, 0, 40)
    btn.Position = UDim2.new(0.1, 0, 0.1 + i * 0.15, 0)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.Text = data[1]
    btn.Parent = MainFrame
    btn.MouseButton1Click:Connect(data[2])
end

print("Loaded")