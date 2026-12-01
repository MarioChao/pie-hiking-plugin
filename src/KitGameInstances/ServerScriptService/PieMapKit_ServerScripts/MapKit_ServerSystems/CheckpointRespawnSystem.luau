--!strict

-- Checkpoint Respawn


---------- Services ----------

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")


---------- Imports ----------

local _PieMapKit_SharedStorage = ReplicatedStorage:WaitForChild("PieMapKit_SharedStorage")
local _OtherModules = _PieMapKit_SharedStorage.OtherModules
local BelovedRemote = require(_OtherModules.BelovedRemote)


---------- Globals ----------

local Globals = {}

Globals.playerAddedConnection = nil :: RBXScriptConnection?
Globals.player_characterAddedConnection = {} :: {[Player]: RBXScriptConnection?}


---------- Local functions ----------

local onPlayerCharacterAdded: (player: Player, character: Model) -> ()
local onPlayerAdded: (player: Player) -> ()


----- Player character -----

onPlayerCharacterAdded = function(player: Player, character: Model)
    -- Delay to allow Roblox default spawn position to process
    local hasWaited = false
    while not character:IsDescendantOf(workspace) do
        -- Validate character still the same
        if player.Character ~= character then
            warn(`[Checkpoint Respawn System]: Character removed while waiting.`)
            return
        end
        if not hasWaited then
            print(`[Checkpoint Respawn System]: Waiting for character under workspace.`)
            hasWaited = true
        end
        task.wait()
    end
    task.wait()

    -- Teleport to checkpoint
    BelovedRemote.fire_toClient("Character Respawned", player, player, character)
end

onPlayerAdded = function(player: Player)
    -- Disconnect existing connection
    if Globals.player_characterAddedConnection[player] then
        (Globals.player_characterAddedConnection[player] :: RBXScriptConnection):Disconnect()
    end

    -- Conenct character added
    local character = player.Character
    player.CharacterAdded:Connect(function(character: Model)
        onPlayerCharacterAdded(player, character)
    end)
    if character then
        onPlayerCharacterAdded(player, character)
    end
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.start()
    -- Terminate existing
    Module.terminate()

    -- Connect player added
    local players = Players:GetPlayers()
    Players.PlayerAdded:Connect(onPlayerAdded)
    for _, player in players do
        task.defer(onPlayerAdded, player)
    end
end

function Module.terminate()
    -- Disconnect player added connections
    if Globals.playerAddedConnection then
        Globals.playerAddedConnection:Disconnect()
        Globals.playerAddedConnection = nil
    end

    -- Disconnect character added connections
    for _, connection in Globals.player_characterAddedConnection do
        if connection then
            connection:Disconnect()
        end
    end
    table.clear(Globals.player_characterAddedConnection)
end


---------- Return module ----------

table.freeze(Module)
return Module
