--!strict

-- Map Objects Module


---------- Imports ----------

local PieMapKit_SharedStorage = script.Parent.Parent

local _OtherModules = PieMapKit_SharedStorage:WaitForChild("OtherModules")
local ScopedCollection = require(_OtherModules:WaitForChild("ScopedCollection"))

local BurnBricks = require(script:WaitForChild("BurnBricks"))
local DamageBricks = require(script:WaitForChild("DamageBricks"))
local HikeCheckpoints = require(script:WaitForChild("HikeCheckpoints"))
local Invisible = require(script:WaitForChild("Invisible"))
local PositionTeleporters = require(script:WaitForChild("PositionTeleporters"))
local MusicZones = require(script:WaitForChild("MusicZones"))
local LightingZones = require(script:WaitForChild("LightingZones"))
local SyncedSpinnerConstraints = require(script:WaitForChild("SyncedSpinnerConstraints"))

local LegacyLightingZones = require(script:WaitForChild("LegacyLightingZones"))
local LegacyMusicZones = require(script:WaitForChild("LegacyMusicZones"))


---------- Types ----------

type ObjectModule = {
    addInstance: (Instance) -> any,
    removeInstance: (Instance) -> any,
    start: () -> any,
    terminate: () -> any,
}


---------- Constants ----------

local Constants = {}

do
    local objectTag_module: {[string]: ObjectModule} = {
        ["BurnBrick"] = BurnBricks,
        ["DamageBrick"] = DamageBricks,
        ["HikeCheckpoint"] = HikeCheckpoints,
        ["PositionTeleporter"] = PositionTeleporters,
        ["Invisible"] = Invisible,
        ["SyncedSpinnerConstraint"] = SyncedSpinnerConstraints,

        -- Container mechanics
        ["MusicZoneConfig"] = MusicZones,
        ["LightingZoneConfig"] = LightingZones,
    
        -- Legacy objects
        ["MusicZone"] = LegacyMusicZones,
        ["LightingZone"] = LegacyLightingZones,
    }
    table.freeze(objectTag_module)
    Constants.objectTag_module = objectTag_module
end

Constants.validAncestors = {workspace}

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.collections = {} :: {typeof(ScopedCollection.new("", {}))}


---------- Local functions ----------

local setUpMapObjects


----- Set up tags -----

setUpMapObjects = function()
    for tagName, module in Constants.objectTag_module do
        -- Create collection
        local collection = ScopedCollection.new(tagName, Constants.validAncestors)
        table.insert(Globals.collections, collection)

        -- Connect addInstance & removeInstance
        collection:setFunction_onLoaded(module.addInstance)
        collection:setFunction_onUnloaded(module.removeInstance)
        collection:start()

        -- Start the module
        local pcallSuccess, pcallResult = pcall(function()
            module.start()
        end)
        if not pcallSuccess then
            warn(`[Map Objects]: Module '{tagName}' start failed. {pcallResult}`)
        end
    end
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.start()
    -- Terminate existing
    Module.terminate()

    -- Set up map objects
    setUpMapObjects()
end

function Module.terminate()
    -- Terminate modules
    for _, module in Constants.objectTag_module do
        module.terminate()
    end

    -- Terminate collections
    for _, collection in Globals.collections do
        collection:terminate()
    end
    table.clear(Globals.collections)
end


---------- Return module ----------

table.freeze(Module)
return Module
