local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Window = Rayfield:CreateWindow({Name = "Universal Script Hub", Theme = "Default"})
local MainTab = Window:CreateTab("Main", "star")

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Settings = {
    Speed = 16, Jump = 50, InfJump = false,
    Aimbot = false, FovRadius = 100,
    ESP = false, Env = false
}

-- [1] Movement Logic (Sử dụng Heartbeat để ghi đè liên tục)
RunService.Heartbeat:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local hum = LocalPlayer.Character.Humanoid
        hum.WalkSpeed = Settings.Speed
        hum.UseJumpPower = true
        hum.JumpPower = Settings.Jump
    end
end)

MainTab:CreateSection("Movement")
MainTab:CreateSlider({Name = "Walk Speed", Range = {16, 250}, Increment = 5, CurrentValue = 16, Callback = function(v) Settings.Speed = v end})
MainTab:CreateSlider({Name = "Jump Power", Range = {50, 250}, Increment = 5, CurrentValue = 50, Callback = function(v) Settings.Jump = v end})
MainTab:CreateToggle({Name = "Infinite Jump", Callback = function(v) Settings.InfJump = v end})

game:GetService("UserInputService").JumpRequest:Connect(function()
    if Settings.InfJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- [2] Combat (Aimbot & Green FOV)
MainTab:CreateSection("Combat")
MainTab:CreateToggle({Name = "Enable Aimbot", Callback = function(v) Settings.Aimbot = v end})
MainTab:CreateSlider({Name = "FOV Radius", Range = {1, 300}, Increment = 1, CurrentValue = 100, Callback = function(v) Settings.FovRadius = v end})

local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1
fovCircle.Filled = false
fovCircle.Color = Color3.fromRGB(0, 255, 0) -- Màu xanh lá cây

RunService.RenderStepped:Connect(function()
    fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    fovCircle.Radius = Settings.FovRadius
    fovCircle.Visible = Settings.Aimbot
    
    if Settings.Aimbot and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head") then
        local nearest, dist = nil, Settings.FovRadius
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") and p.Character.Humanoid.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
                local d = (Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2) - Vector2.new(pos.X, pos.Y)).Magnitude
                if onScreen and d < dist then dist, nearest = d, p.Character.Head end
            end
        end
        if nearest then Camera.CFrame = CFrame.new(Camera.CFrame.Position, nearest.Position) end
    end
end)

-- [3] Visuals (Blue ESP & Smaller Names)
MainTab:CreateSection("Visuals & Environment")
MainTab:CreateToggle({Name = "Enable ESP (Blue)", Callback = function(v) Settings.ESP = v end})
MainTab:CreateToggle({Name = "Fullbright & No Fog", Callback = function(v) Settings.Env = v end})

RunService.RenderStepped:Connect(function()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
            local head = p.Character.Head
            if Settings.ESP then
                if not head:FindFirstChild("EspInfo") then
                    -- Highlight màu xanh dương
                    local h = Instance.new("Highlight", p.Character)
                    h.Name = "EspHighlight"
                    h.FillColor = Color3.fromRGB(0, 120, 255)
                    
                    -- Billboard tên nhỏ lại (TextSize = 18)
                    local b = Instance.new("BillboardGui", head)
                    b.Name = "EspInfo"
                    b.Size = UDim2.new(0, 200, 0, 50)
                    b.StudsOffset = Vector3.new(0, 2.5, 0)
                    b.AlwaysOnTop = true
                    local t = Instance.new("TextLabel", b)
                    t.Size, t.Text, t.BackgroundTransparency = UDim2.new(1,0,1,0), p.Name, 1
                    t.TextSize = 18 -- Chỉnh nhỏ lại ở đây
                    t.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
            else
                if p.Character:FindFirstChild("EspHighlight") then p.Character.EspHighlight:Destroy() end
                if head:FindFirstChild("EspInfo") then head.EspInfo:Destroy() end
            end
        end
    end
    
    game.Lighting.FogEnd = Settings.Env and 999999 or 100
    game.Lighting.Brightness = Settings.Env and 2 or 1
    game.Lighting.GlobalShadows = not Settings.Env
end)