-- LocalScript (put in StarterPlayerScripts or StarterCharacterScripts)
local player = game.Players.LocalPlayer

local TARGET_DENSITY = 1.25

local function setDensity(character)
    -- Wait for the character to be fully loaded
    character:WaitForChild("Humanoid")
    character:WaitForChild("HumanoidRootPart")
    -- Small delay to ensure all body parts have replicated
    task.wait(0.5)

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            local currentProps = part.CurrentPhysicalProperties
            if currentProps then
                part.CustomPhysicalProperties = PhysicalProperties.new(
                    TARGET_DENSITY,
                    currentProps.Friction,
                    currentProps.Elasticity,
                    1, 1
                )
            else
                -- Fallback if current properties can't be read
                part.CustomPhysicalProperties = PhysicalProperties.new(TARGET_DENSITY, 0.3, 0.5, 1, 1)
            end
        end
    end
end

-- Apply on the character that already exists (e.g. if the script loads after spawn)
if player.Character then
    setDensity(player.Character)
end

-- Apply every time the character respawns
player.CharacterAdded:Connect(setDensity)
