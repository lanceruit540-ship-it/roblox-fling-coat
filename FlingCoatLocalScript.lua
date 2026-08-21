local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local character = player.Character or player.CharacterAdded:Wait()

-- Admin command key (change this to your desired key)
local ACTIVATION_KEY = Enum.KeyCode.F

-- Settings
local FLING_ENABLED = false
local FLING_POWER = 100
local FLING_HEIGHT = 50

-- Track if player is in fling mode
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == ACTIVATION_KEY then
        FLING_ENABLED = not FLING_ENABLED
        print("Fling Mode: " .. (FLING_ENABLED and "ENABLED" or "DISABLED"))
    end
end)

-- Continuously check for collisions
RunService.Touched:Connect(function()
    if not FLING_ENABLED then return end
    
    local myHRP = character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    
    -- Get all players in the game
    for _, targetPlayer in pairs(Players:GetPlayers()) do
        if targetPlayer ~= player then
            local targetCharacter = targetPlayer.Character
            if targetCharacter then
                local targetHRP = targetCharacter:FindFirstChild("HumanoidRootPart")
                local targetHumanoid = targetCharacter:FindFirstChild("Humanoid")
                
                if targetHRP and targetHumanoid and targetHumanoid.Health > 0 then
                    -- Check distance between players
                    local distance = (myHRP.Position - targetHRP.Position).Magnitude
                    
                    if distance < 10 then -- Collision range (adjust as needed)
                        -- Fling the player
                        local flingVelocity = (targetHRP.CFrame.LookVector * FLING_POWER) + Vector3.new(0, FLING_HEIGHT, 0)
                        
                        -- Create BodyVelocity for fling effect
                        local bodyVelocity = Instance.new("BodyVelocity")
                        bodyVelocity.Velocity = flingVelocity
                        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        bodyVelocity.Parent = targetHRP
                        
                        -- Remove after short duration
                        game:GetService("Debris"):AddItem(bodyVelocity, 0.15)
                        
                        print("Flinged: " .. targetPlayer.Name)
                    end
                end
            end
        end
    end
end)

-- Reconnect when character respawns
player.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    print("Character respawned. Fling Mode still: " .. (FLING_ENABLED and "ENABLED" or "DISABLED"))
end)

print("Fling Coat Script Loaded!")
print("Press F to toggle fling mode")
print("Walk into players to fling them!")
