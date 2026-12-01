--!strict

-- Damage Api


---------- Services ----------

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")


---------- Constants ----------

local Constants = {}

do
    local PieMapKit_SharedStorage = ReplicatedStorage:WaitForChild("PieMapKit_SharedStorage")
    local MapKit_Events = PieMapKit_SharedStorage:WaitForChild("MapKit_Events")
    Constants.damageBindable = MapKit_Events:WaitForChild("DamageBindable")
    Constants.damageRemote = MapKit_Events:WaitForChild("DamageRemote")
end

table.freeze(Constants)


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.damagePlayer_client(character: Model, amount: number)
    if not RunService:IsClient() then
        warn(`[DamageApi]: damagePlayer_client should be called from the client!`)
        return
    end
    Constants.damageRemote:FireServer("DamagePlayer", character, amount)
end

function Module.damagePlayer_server(player: Player, character: Model, amount: number)
    if not RunService:IsServer() then
        warn(`[DamageApi]: damagePlayer_server should be called from the server!`)
        return
    end
    Constants.damageBindable:Fire("DamagePlayer", player, character, amount)
end

function Module.damageNpc_server(character: Model, amount: number)
    if not RunService:IsServer() then
        warn(`[DamageApi]: damageNpc_server should be called from the server!`)
        return
    end
    Constants.damageBindable:Fire("DamageNpc", character, amount)
end


---------- Return module ----------

table.freeze(Module)
return Module
