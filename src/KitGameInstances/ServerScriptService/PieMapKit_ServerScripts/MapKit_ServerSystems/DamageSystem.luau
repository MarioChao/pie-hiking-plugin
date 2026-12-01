--!strict

-- Damage System


---------- Services ----------

local ReplicatedStorage = game:GetService("ReplicatedStorage")


---------- Constants ----------

local Constants = {}

Constants.defaultDamageThrottle = 0.2

do
    local _PieMapKit_SharedStorage = ReplicatedStorage:WaitForChild("PieMapKit_SharedStorage")
    local _MapKit_Events = _PieMapKit_SharedStorage.MapKit_Events
    Constants.damageBindable = _MapKit_Events.DamageBindable
    Constants.damageRemote = _MapKit_Events.DamageRemote
end

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.characterThrottle = {} :: {[Model]: boolean}

Globals.bindableConnection = nil :: RBXScriptConnection?
Globals.remoteConnection = nil :: RBXScriptConnection?


---------- Local functions ----------

local onDamagePlayer
local onDamageNpc


----- Damage -----

onDamagePlayer = function(player: Player, character: Model, amount: number)
    -- Validate positive
    if amount < 0 then
        return
    end

    -- Validate character
    if not (character and character.Parent and character == player.Character) then
        return
    end

    -- Validate humanoid
    local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
    if not humanoid then
        return
    end

    -- Validate throttle
    if Globals.characterThrottle[character] then
        return
    end
    Globals.characterThrottle[character] = true
    task.delay(Constants.defaultDamageThrottle, function()
        Globals.characterThrottle[character] = nil
    end)

    -- Deal damage
    humanoid:TakeDamage(amount)
end

onDamageNpc = function(character: Model, amount: number)
    -- Validate humanoid
    local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
    if not humanoid then
        return
    end

    -- Deal damage
    humanoid:TakeDamage(amount)
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.start()
    -- Terminate existing
    Module.terminate()

    -- Bindable event
    Globals.bindableConnection = Constants.damageBindable.Event:Connect(function(action: string, ...)
        if action == "DamagePlayer" then
            onDamagePlayer(...)
        elseif action == "DamageNpc" then
            onDamageNpc(...)
        end
    end)

    -- Remote event
    Globals.remoteConnection = Constants.damageRemote.OnServerEvent:Connect(function(caller: Player, action: string, ...)
        if action == "DamagePlayer" then
            onDamagePlayer(caller, ...)
        end
    end)
end

function Module.terminate()
    -- Disconnect bindable event connection
    if Globals.bindableConnection then
        Globals.bindableConnection:Disconnect()
        Globals.bindableConnection = nil
    end

    -- Disconnect remote event connection
    if Globals.remoteConnection then
        Globals.remoteConnection:Disconnect()
        Globals.remoteConnection = nil
    end
end


---------- Return module ----------

table.freeze(Module)
return Module
