--!strict

-- Hike Checkpoints Module


---------- Services ----------

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")


---------- Imports ----------

local _PieMapKit_SharedStorage = ReplicatedStorage:WaitForChild("PieMapKit_SharedStorage")
local _OtherModules = _PieMapKit_SharedStorage:WaitForChild("OtherModules")
local BelovedRemote = require(_OtherModules:WaitForChild("BelovedRemote"))


---------- Globals ----------

local Globals = {}

Globals.part_taggedConnections = {} :: {[BasePart]: {RBXScriptConnection}}
Globals.player_checkpointPart = {} :: {[Player]: BasePart?}

Globals.isModuleStarted = false


---------- Local functions ----------

local playCheckpointEffect: (part: BasePart) -> ()
local onCheckpointTouched: (checkpointPart: BasePart, otherPart: BasePart) -> ()
local setUpObject: (part: BasePart) -> ()
local cleanUpObject: (part: BasePart) -> ()

local onCharacterRespawned: (player: Player, character: Model) -> ()


----- Checkpoint -----

playCheckpointEffect = function(part: BasePart)
    local sparkle = Instance.new("Sparkles")
    sparkle.Parent = part
    Debris:AddItem(sparkle, 2)
end

onCheckpointTouched = function(checkpointPart: BasePart, otherPart: BasePart)
    -- Validate player
    local character = otherPart.Parent
    local player = Players:GetPlayerFromCharacter(character)
    if not (character and player) then
        return
    end

    -- Validate humanoid alive
    local humanoid = character:FindFirstChildWhichIsA("Humanoid") :: Humanoid
    if not (humanoid and humanoid.Health > 0) then
        return
    end

    -- Validate new checkpoint
    if Globals.player_checkpointPart[player] == checkpointPart then
        return
    end

    -- Set checkpoint
    Globals.player_checkpointPart[player] = checkpointPart

    -- Checkpoint effect
    playCheckpointEffect(checkpointPart)
end


----- Mechanic -----

setUpObject = function(part: BasePart)
    -- Set up connections
    local connections = {}
    Globals.part_taggedConnections[part] = connections

    -- Create connections
    table.insert(connections, part.Touched:Connect(function(otherPart: BasePart)
        onCheckpointTouched(part, otherPart)
    end))
end

cleanUpObject = function(part: BasePart)
    -- Disconnect and remove stored connections
    if Globals.part_taggedConnections[part] then
        for _, connection in Globals.part_taggedConnections[part] do
            connection:Disconnect()
        end
        Globals.part_taggedConnections[part] = nil
    end

    -- Remove checkpoints containing part
    for player, checkpoint in Globals.player_checkpointPart do
        if part == checkpoint then
            Globals.player_checkpointPart[player] = nil
        end
    end
end


----- Player respawn -----

onCharacterRespawned = function(player: Player, character: Model)
    -- Validate existing checkpoint
    local checkpointPart = Globals.player_checkpointPart[player]
    if not checkpointPart then
        return
    end

    -- Validate humanoid root part
    local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5) :: BasePart
    local humanoid = character:FindFirstChildWhichIsA("Humanoid")
    if not (humanoidRootPart and humanoid) then
        return
    end

    -- Move player to checkpoint
    local targetCFrame = checkpointPart.CFrame
    targetCFrame += Vector3.new(0, checkpointPart.Size.Y / 2, 0)
    targetCFrame += Vector3.new(0, humanoid.HipHeight, 0)
    humanoidRootPart:PivotTo(targetCFrame)
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.addInstance(object: Instance)
    -- Validate object
    if not object:IsA("BasePart") then
        return
    end

    -- Validate unique
    if Globals.part_taggedConnections[object] then
        return
    end

    -- Set up object
    setUpObject(object)
end

function Module.removeInstance(object: Instance)
    -- Validate object
    if not object:IsA("BasePart") then
        return
    end

    -- Clean up object
    cleanUpObject(object)
end

function Module.start()
    if RunService:IsClient() then
        -- Ensure module only starts once
        if Globals.isModuleStarted then return end
        Globals.isModuleStarted = true

        -- Set up player character respawned
        Players.LocalPlayer.CharacterAdded:Connect(function(character: Model)
            onCharacterRespawned(Players.LocalPlayer, character)
        end)
        BelovedRemote.connect_toClient("Character Respawned", onCharacterRespawned)
        BelovedRemote.belovePlayer_RE_toServer("Character Respawned")
    end
end

function Module.terminate()
    if RunService:IsClient() then
        Globals.player_checkpointPart[Players.LocalPlayer] = nil
    end
end


---------- Return module ----------

table.freeze(Module)
return Module
