--!strict

-- Lighting System


---------- Services ----------

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsClient() then
    warn('[Lighting System]: Module should only be required from the client!')
end


---------- Imports ----------

local _PieMapKit_SharedStorage = ReplicatedStorage:WaitForChild("PieMapKit_SharedStorage")
local _LightingModules = _PieMapKit_SharedStorage:WaitForChild("LightingModules")
local LightingTypes = require(_LightingModules:WaitForChild("Types"))
local UpdateLighting = require(_LightingModules:WaitForChild("UpdateLighting"))

local _OtherModules = _PieMapKit_SharedStorage:WaitForChild("OtherModules")
local BelovedRemote = require(_OtherModules:WaitForChild("BelovedRemote"))


---------- Constants ----------

local Constants = {}
table.freeze(Constants)


---------- Local functions ----------

local onUpdateLighting


----- Lighting -----

onUpdateLighting = function(lightingConfig: LightingTypes.LightingConfigType)
    UpdateLighting.applyLightingConfig(lightingConfig, nil)
end


---------- Module ----------

local Module = {}

function Module.setUp()
    BelovedRemote.connect_toClient("Update Lighting", onUpdateLighting)
    BelovedRemote.belovePlayer_RE_toServer("Update Lighting")
end


---------- Return module ----------

table.freeze(Module)
return Module
