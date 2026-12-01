--!strict

-- Load Lighting System


---------- Services----------

local ReplicatedStorage = game:GetService("ReplicatedStorage")


---------- Imports ----------

local _PieMapKit_SharedStorage = ReplicatedStorage:WaitForChild("PieMapKit_SharedStorage")

local LightingModules = _PieMapKit_SharedStorage.LightingModules
local LightingTypes = require(LightingModules.Types)
local UpdateLighting = require(LightingModules.UpdateLighting)


---------- Constants ----------

local Constants = {}

do
    local _MapKit_Events = _PieMapKit_SharedStorage.MapKit_Events
    Constants.lightingBindable = _MapKit_Events.LightingBindable
end

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.bindableConnection = nil :: RBXScriptConnection?


---------- Local functions ----------

local loadLighting
local loadLightingFromDreamFolder


----- Load lighting -----

loadLighting = function(lightingConfig: LightingTypes.LightingConfigType, name: string)
    print(`[Load Lighting System]: Loading lighting configurations for '{name}'.`)
    UpdateLighting.applyLightingConfig(lightingConfig)
end

loadLightingFromDreamFolder = function(dreamFolder: Instance)
    -- Validate config
    local configModule = dreamFolder:FindFirstChild("LightingConfig")
    if not (configModule and configModule:IsA("ModuleScript")) then
        return
    end

    -- Load lighting
    local success, _ = pcall(function()
        local lightingConfig = require(configModule) :: LightingTypes.LightingConfigType
        loadLighting(lightingConfig, dreamFolder.Name)
    end)
    if not success then
        warn(`[Load Lighting System]: Load dream lighting unsuccessful.`)
    end
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.start()
    -- Terminate existing
    Module.terminate()

    -- Bindable event
    Globals.bindableConnection = Constants.lightingBindable.Event:Connect(function(action: string, ...)
        if action == "LoadDreamLighting" then
            loadLightingFromDreamFolder(...)
        end
    end)
end

function Module.terminate()
    -- Disconnect bindable event connection
    if Globals.bindableConnection then
        Globals.bindableConnection:Disconnect()
        Globals.bindableConnection = nil
    end
end


---------- Return module ----------

table.freeze(Module)
return Module
