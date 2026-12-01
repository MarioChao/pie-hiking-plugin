--!strict

-- Client Main


---------- Validate container ----------

-- Replicated storage
if not script:FindFirstAncestorWhichIsA("ReplicatedStorage") then
	return
end


---------- Services ----------

local ReplicatedStorage = game:GetService("ReplicatedStorage")

---------- Imports ----------

local _PieMapKit_SharedStorage = ReplicatedStorage:WaitForChild("PieMapKit_SharedStorage")
local _MapKit_Systems = _PieMapKit_SharedStorage:WaitForChild("MapKit_Systems")
local ClientCollisionGroup = require(_MapKit_Systems:WaitForChild("ClientCollisionGroup"))
local ClientMapSystem = require(_MapKit_Systems:WaitForChild("ClientMapSystem"))
local LightingSystem = require(_MapKit_Systems:WaitForChild("LightingSystem"))
local MapObjects = require(_MapKit_Systems:WaitForChild("MapObjects"))
local MusicSystem = require(_MapKit_Systems:WaitForChild("MusicSystem"))


---------- Local functions ----------

----- Main -----

local function main()
    -- Set up music system
    MusicSystem.start()

    -- Set up lighting system
    LightingSystem.setUp()

    -- Set up collision group
    ClientCollisionGroup.setUp()

    -- Set up map objects
    MapObjects.start()

    -- Set up map loading
    ClientMapSystem.start()
end


---------- Calling function ----------

main()
