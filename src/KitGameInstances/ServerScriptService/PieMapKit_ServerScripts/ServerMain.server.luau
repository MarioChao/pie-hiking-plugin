--!strict

-- Server Main


---------- Validate container ----------

-- Server script service
if not script:FindFirstAncestorWhichIsA("ServerScriptService") then
    return
end


---------- Services ----------

local ReplicatedStorage = game:GetService("ReplicatedStorage")


---------- Imports ----------

local _PieMapKit_ServerScripts = script.Parent
local _MapKit_ServerSystems = _PieMapKit_ServerScripts.MapKit_ServerSystems
local CheckpointRespawnSystem = require(_MapKit_ServerSystems.CheckpointRespawnSystem)
local CollisionGroups = require(_MapKit_ServerSystems.CollisionGroups)
local DamageSystem = require(_MapKit_ServerSystems.DamageSystem)
local LoadLightingSystem = require(_MapKit_ServerSystems.LoadLightingSystem)
local MapLoadingSystem = require(_MapKit_ServerSystems.MapLoadingSystem)

local _PieMapKit_SharedStorage = ReplicatedStorage:WaitForChild("PieMapKit_SharedStorage")
local _MapKit_Systems = _PieMapKit_SharedStorage.MapKit_Systems
local MapObjects = require(_MapKit_Systems.MapObjects)


---------- Local functions ----------

----- Main -----

local function main()
    -- Set up collision group
    CollisionGroups.setUp()

    -- Set up gameplay
    CheckpointRespawnSystem.start()
    DamageSystem.start()
    LoadLightingSystem.start()

    -- Set up map objects
    MapObjects.start()

    -- Set up map loading
    MapLoadingSystem.start()
end


---------- Calling function ----------

main()
