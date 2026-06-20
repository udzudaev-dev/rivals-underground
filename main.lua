-- Grok-Подземный Бог Rivals Ultra Safe Mobile + Wallcheck + Fixed 2026
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("Rivals Underground • Mobile SAFE 2026", "Ocean")

local CombatTab = Window:NewTab("⚔ Combat")
local AimSection = CombatTab:NewSection("Silent Aimbot • Anti-Ban + Wallcheck")

getgenv().Settings = {
    Enabled = false,
    FOV = 100,
    Smooth = 3.8,
    HitPart = "Head",
    Prediction = 0.135,
    TeamCheck = true,
    MaxDistance = 150,
    AutoDisableTime = 15,
    Randomization = true,
    WallCheck = true
}

AimSection:NewToggle("Enable Safe Aimbot", "Humanized + Wallcheck", function(s)
    getgenv().Settings.Enabled = s
    if s then
        spawn(function()
            task.wait(getgenv().Settings.AutoDisableTime * 60)
            getgenv().Settings.Enabled = false
            print("🛡️ Auto-disable")
        end)
    end
end, {ToggleColor = Color3.fromRGB(0, 255, 120)})

AimSection:NewSlider("FOV", "Поле зрения", 180, 60, 180, function(v) getgenv().Settings.FOV = v end)
AimSection:NewSlider("Smoothness", "Human speed", 12, 2, 12, function(v) getgenv().Settings.Smooth = v / 2.5 end)
AimSection:NewDropdown("Hitpart", "Цель", {"Head", "UpperTorso"}, function(c) getgenv().Settings.HitPart = c end)
AimSection:NewToggle("Team Check", "", function(s) getgenv().Settings.TeamCheck = s end)
AimSection:NewToggle("Randomization", "Jitter", function(s) getgenv().Settings.Randomization = s end)
AimSection:NewToggle("WallCheck", "Через стены не целиться", function(s) getgenv().Settings.WallCheck = s end, {ToggleColor = Color3.fromRGB(255, 200, 0)})

local VisualsTab = Window:NewTab("👁 Visuals")
local ESPSection = VisualsTab:NewSection("Fixed ESP")
ESPSection:NewToggle("Highlight ESP", "Красивые обводки (fixed)", function(s) getgenv().BoxESP = s end, {ToggleColor = Color3.fromRGB(255, 80, 80)})

local Camera = workspace.CurrentCamera
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInput = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local function IsWallBetween(origin, targetPos)
    if not getgenv().Settings.WallCheck then return true end
    local direction = (targetPos - origin).Unit
    local distance = (targetPos - origin).Magnitude
    local ray = Ray.new(origin, direction * (distance - 2))
    local hit, _ = Workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
    return not hit
end

local function GetClosest()
    local closest, dist = nil, math.huge
    local lpRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not lpRoot then return end
    local lpPos = lpRoot.Position
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
            if getgenv().Settings.TeamCheck and plr.Team == LocalPlayer.Team then continue end
            local targetPart = plr.Character:FindFirstChild(getgenv().Settings.HitPart) or plr.Character:FindFirstChild("UpperTorso")
            if targetPart then
                local dist3d = (targetPart.Position - lpPos).Magnitude
                if dist3d > getgenv().Settings.MaxDistance then continue end
                if not IsWallBetween(lpPos, targetPart.Position) then continue end
                
                local predicted = targetPart.Position + targetPart.Velocity * getgenv().Settings.Prediction
                local screenPos, onScreen = Camera:WorldToViewportPoint(predicted)
                if onScreen then
                    local mousePos = UserInput:GetMouseLocation()
                    local magnitude = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if magnitude < dist and magnitude < getgenv().Settings.FOV then
                        dist = magnitude
                        closest = targetPart
                    end
                end
            end
        end
    end
    return closest
end

RunService.Heartbeat:Connect(function()
    if not getgenv().Settings.Enabled then return end
    local target = GetClosest()
    if target then
        local predictedPos = target.Position + target.Velocity * getgenv().Settings.Prediction
        local targetPos = Camera:WorldToViewportPoint(predictedPos)
        local mouseLoc = UserInput:GetMouseLocation()
        local moveX = (targetPos.X - mouseLoc.X) / getgenv().Settings.Smooth
        local moveY = (targetPos.Y - mouseLoc.Y) / getgenv().Settings.Smooth
        if getgenv().Settings.Randomization then
            moveX = moveX + math.random(-6, 6) / 100
            moveY = moveY + math.random(-6, 6) / 100
        end
        mousemoverel(moveX, moveY)
    end
end)

spawn(function()
    while task.wait(0.3) do
        if getgenv().BoxESP then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    pcall(function()
                        local hl = plr.Character:FindFirstChild("SafeHL") or Instance.new("Highlight")
                        hl.Name = "SafeHL"
                        hl.Parent = plr.Character
                        hl.FillColor = Color3.fromRGB(80, 200, 255)
                        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        hl.FillTransparency = 0.75
                        hl.OutlineTransparency = 0.3
                    end)
                end
            end
        end
    end
end)

print("✅ GitHub Loadstring Rivals Safe 2026 loaded. Underground.")
