-- Initializing Services
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

-- Cleanup
if playerGui:FindFirstChild("MinaHub") then playerGui.MinaHub:Destroy() end

-- Create GUI (Persistent)
local gui = Instance.new("ScreenGui", playerGui)
gui.Name = "MinaHub"
gui.ResetOnSpawn = false

local main = Instance.new("Frame", gui)
main.Name = "MainFrame"
main.Size = UDim2.new(0, 500, 0, 320)
main.Position = UDim2.new(0.5, -250, 0.5, -160)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
main.Active = true
main.Visible = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
local stroke = Instance.new("UIStroke", main); stroke.Thickness = 2

-- Draggable
local dragging, dragStart, startPos
main.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; dragStart = input.Position; startPos = main.Position end end)
UserInputService.InputChanged:Connect(function(input) if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + (input.Position - dragStart).X, startPos.Y.Scale, startPos.Y.Offset + (input.Position - dragStart).Y) end end)
UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)

-- Sidebar & Content
local sidebar = Instance.new("Frame", main); sidebar.Size = UDim2.new(0, 120, 1, 0); sidebar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
local content = Instance.new("Frame", main); content.Position = UDim2.new(0, 120, 0, 0); content.Size = UDim2.new(1, -120, 1, 0); content.BackgroundTransparency = 1
Instance.new("UIPadding", sidebar).PaddingTop = UDim.new(0, 40)
Instance.new("UIListLayout", sidebar).Padding = UDim.new(0, 5)

-- Tabs
local pages = {}
local function createPage(name)
local btn = Instance.new("TextButton", sidebar); btn.Text = name; btn.Size = UDim2.new(1,0,0,30); btn.BackgroundColor3 = Color3.fromRGB(40,40,45); btn.TextColor3 = Color3.new(1,1,1)
local page = Instance.new("ScrollingFrame", content); page.Size = UDim2.new(1,0,1,0); page.BackgroundTransparency = 1; page.Visible = false; page.ScrollBarThickness = 0
Instance.new("UIListLayout", page).Padding = UDim.new(0, 5)
btn.MouseButton1Click:Connect(function() for _,p in pairs(pages) do p.Visible = false end; page.Visible = true end)
pages[name] = page; return page
end

local pAll = createPage("All"); local pMove = createPage("Movement"); local pCombat = createPage("Combat")

-- Helpers
local function createSlider(parent, name, min, max, callback)
local box = Instance.new("TextBox", parent); box.Size = UDim2.new(0.9, 0, 0, 30); box.PlaceholderText = name; box.BackgroundColor3 = Color3.fromRGB(50,50,55); box.TextColor3 = Color3.new(1,1,1)
box.FocusLost:Connect(function() local v = tonumber(box.Text) if v then callback(math.clamp(v, min, max)) end end)
end
local function createBtn(parent, name, callback)
local btn = Instance.new("TextButton", parent); btn.Size = UDim2.new(0.9, 0, 0, 30); btn.Text = name; btn.BackgroundColor3 = Color3.fromRGB(60,60,65); btn.TextColor3 = Color3.new(1,1,1)
btn.MouseButton1Click:Connect(callback)
end

-- Features
local spinSpeed = 0; createSlider(pAll, "Spin Speed", 0, 100, function(v) spinSpeed = v end)
local infJump = false; createBtn(pAll, "Inf Jump", function() infJump = not infJump end)
UserInputService.JumpRequest:Connect(function() if infJump then player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end end)

createSlider(pMove, "WalkSpeed", 16, 500, function(v) player.Character.Humanoid.WalkSpeed = v end)
createSlider(pMove, "JumpPower", 50, 200, function(v) player.Character.Humanoid.UseJumpPower = true; player.Character.Humanoid.JumpPower = v end)

local aimbot = false; local aimFov = 100; createSlider(pCombat, "Aim FOV", 10, 300, function(v) aimFov = v; fovCircle.Size = UDim2.new(0, v2, 0, v2) end)
createBtn(pCombat, "Toggle Aimbot", function() aimbot = not aimbot end)
local killAura = false; createSlider(pCombat, "Kill Aura Range", 0, 50, function(v) auraRange = v end)
createBtn(pCombat, "Toggle Kill Aura", function() killAura = not killAura end)
createBtn(pCombat, "Toggle ESP/Name", function() espEnabled = not espEnabled end)

-- FOV Circle
local fovCircle = Instance.new("Frame", gui); fovCircle.AnchorPoint = Vector2.new(0.5, 0.5); fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0); fovCircle.BackgroundTransparency = 1
local circ = Instance.new("UIStroke", fovCircle); circ.Color = Color3.new(1,1,1)

-- Loop Logic
local auraRange = 10; espEnabled = false
RunService.RenderStepped:Connect(function()
stroke.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1)
fovCircle.Visible = aimbot
if spinSpeed > 0 and player.Character then player.Character.HumanoidRootPart.CFrame *= CFrame.Angles(0, math.rad(spinSpeed), 0) end
if aimbot then
local closest, dist = nil, aimFov
for _, p in pairs(Players:GetPlayers()) do
if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
local pos, onScreen = camera:WorldToViewportPoint(p.Character.Head.Position)
local mag = (Vector2.new(pos.X, pos.Y) - camera.ViewportSize/2).Magnitude
if onScreen and mag < dist then closest = p.Character.Head; dist = mag end
end
end
if closest then camera.CFrame = CFrame.new(camera.CFrame.Position, closest.Position) end
end
if killAura and player.Character then
for _, p in pairs(Players:GetPlayers()) do
if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and (p.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude < auraRange then
-- Add attack logic here
end
end
end
if espEnabled then
for _, p in pairs(Players:GetPlayers()) do
if p ~= player and p.Character then
local h = p.Character:FindFirstChild("ESP") or Instance.new("Highlight", p.Character); h.Name = "ESP"
end
end
end
end)

UserInputService.InputBegan:Connect(function(i, g) if not g and i.KeyCode == Enum.KeyCode.G then main.Visible = not main.Visible end end)