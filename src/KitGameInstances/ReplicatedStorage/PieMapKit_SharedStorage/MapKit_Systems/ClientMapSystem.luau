--!strict

-- Client Map System


---------- Services ----------

local ReplicatedStorage = game:GetService("ReplicatedStorage")


---------- Constants ----------

local Constants = {}

do
    local _PieMapKit_SharedStorage = ReplicatedStorage:WaitForChild("PieMapKit_SharedStorage")
    local _MapKit_Events = _PieMapKit_SharedStorage:WaitForChild("MapKit_Events")
    Constants.loadDreamRemote = _MapKit_Events:WaitForChild("LoadDreamRemote")
end

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.dreamFolder_clientMap = {} :: {[Instance]: Instance}

Globals.remoteConnection = nil :: RBXScriptConnection?


---------- Local functions ----------

local clearDream
local loadClientDream
local unloadDream


----- Dreams -----

clearDream = function(dreamFolder: Instance)
    if Globals.dreamFolder_clientMap[dreamFolder] then
        Globals.dreamFolder_clientMap[dreamFolder]:Destroy()
        Globals.dreamFolder_clientMap[dreamFolder] = nil
    end
end

loadClientDream = function(dreamFolder: Instance, mapFolder: Instance)
    -- Validate client dream
    if not dreamFolder:GetAttribute("IsClientMap") then
        return
    end

    -- Clear previous instance of the same map
    clearDream(dreamFolder)

    -- Clone a new client-sided map
    local clientMap = mapFolder:Clone()
    Globals.dreamFolder_clientMap[dreamFolder] = clientMap

    -- Load map
    clientMap.Parent = workspace
end

unloadDream = function(dreamFolder: Instance)
    -- Clear the client map of the dream
    clearDream(dreamFolder)
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.start()
    -- Terminate existing
    Module.terminate()

    -- Load dream event
    Globals.remoteConnection = Constants.loadDreamRemote.OnClientEvent:Connect(function(action: string, ...)
        if action == "LoadClientDream" then
            loadClientDream(...)
        elseif action == "UnloadDream" then
            unloadDream(...)
        end
    end)
end

function Module.terminate()
    -- Disconnect remote event connection
    if Globals.remoteConnection then
        Globals.remoteConnection:Disconnect()
        Globals.remoteConnection = nil
    end
end


---------- Return module ----------

table.freeze(Module)
return Module
