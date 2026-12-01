--!strict

-- Client Collision Group


---------- Services ----------

local Players = game:GetService("Players")


---------- Constants ----------

local Constants = {}

Constants.localPlayer = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait() :: Player

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.part_parentConnection = {} :: {[BasePart]: RBXScriptConnection}


---------- Local functions ----------

local getIsDescendantOfPlayerCharacter
local connectUnparentSetDefault
local onOtherCharacterDescendantAdded
local onOtherCharacterAdded
local onOtherPlayerAdded
local onLocalCharacterDescendantAdded
local onLocalCharacterAdded
local onLocalPlayerAdded


----- Unparent -----

getIsDescendantOfPlayerCharacter = function(object: Instance)
    for _, player in Players:GetPlayers() do
        local character = player.Character
        if character then
            if object:IsDescendantOf(character) then
                return true
            end
        end
    end
    return false
end

connectUnparentSetDefault = function(part: Instance)
    if part:IsA("BasePart") then
        if Globals.part_parentConnection[part] then
            Globals.part_parentConnection[part]:Disconnect()
        end
        Globals.part_parentConnection[part] = part.AncestryChanged:Connect(function()
            if table.find({"LocalPlayer", "OtherPlayers"}, part.CollisionGroup) then
                if not getIsDescendantOfPlayerCharacter(part) then
                    part.CollisionGroup = "Default"
                    Globals.part_parentConnection[part]:Disconnect()
                    Globals.part_parentConnection[part] = nil
                end
            end
        end)
    end
end


----- Other players -----

onOtherCharacterDescendantAdded = function(object: Instance)
    -- Set collision group
    if object:IsA("BasePart") and table.find({"Default", "LocalPlayer"}, object.CollisionGroup) then
        object.CollisionGroup = "OtherPlayers"
        connectUnparentSetDefault(object)
    end
end

onOtherCharacterAdded = function(character: Model)
    -- Set up descendent added
    local children = character:GetDescendants()
    character.DescendantAdded:Connect(onOtherCharacterDescendantAdded)
    for _, object in children do
        onOtherCharacterDescendantAdded(object)
    end
end

onOtherPlayerAdded = function(player: Player)
    -- Set up character added
    local character = player.Character
    player.CharacterAdded:Connect(onOtherCharacterAdded)
    if character then
        onOtherCharacterAdded(character)
    end
end


------- Local player -----

onLocalCharacterDescendantAdded = function(object: Instance)
    -- Set collision group
    if object:IsA("BasePart") and table.find({"Default", "OtherPlayers"}, object.CollisionGroup) then
        if object.Parent == Constants.localPlayer.Character then
            object.CollisionGroup = "LocalPlayer"
            connectUnparentSetDefault(object)
        else
            object.CollisionGroup = "Default"
        end
    end
end

onLocalCharacterAdded = function(character: Model)
    -- Set up descendent added
    local children = character:GetDescendants()
    character.DescendantAdded:Connect(onLocalCharacterDescendantAdded)
    for _, object in children do
        onLocalCharacterDescendantAdded(object)
    end
end

onLocalPlayerAdded = function()
    -- Set up character added
    local character = Constants.localPlayer.Character
    Constants.localPlayer.CharacterAdded:Connect(onLocalCharacterAdded)
    if character then
        onLocalCharacterAdded(character)
    end
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.setUp()
    -- Other players
    local initialPlayers = Players:GetPlayers()
    Players.PlayerAdded:Connect(onOtherPlayerAdded)
    for _, player in initialPlayers do
        if player ~= Players.LocalPlayer then
            task.defer(onOtherPlayerAdded, player)
        end
    end

    -- Local player
    onLocalPlayerAdded()
end


---------- Return module ----------

table.freeze(Module)
return Module
