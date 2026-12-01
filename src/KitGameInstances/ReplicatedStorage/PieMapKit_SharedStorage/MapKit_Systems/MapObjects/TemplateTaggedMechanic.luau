--!strict

-- Template Tagged Mechanic


---------- Services ----------

local RunService = game:GetService("RunService")


---------- Imports ----------

local _PieMapKit_SharedStorage = script.Parent.Parent.Parent
local _OtherModules = _PieMapKit_SharedStorage:WaitForChild("OtherModules")


---------- Types ----------

type TemplateInfo = {}


---------- Constants ----------

local Constants = {}

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.heartbeatConnection = nil :: RBXScriptConnection?


---------- Local functions ----------

local onLoopIteration: () -> ()


----- Iteration -----

onLoopIteration = function()
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.addInstance(object: Instance)
    -- No need to do anything
end

function Module.removeInstance(object: Instance)
    -- No need to do anything
end

function Module.start()
	if RunService:IsClient() then
		-- Heartbeat process
		if Globals.heartbeatConnection then
			Globals.heartbeatConnection:Disconnect()
		end
		Globals.heartbeatConnection = RunService.Heartbeat:Connect(onLoopIteration)
	elseif RunService:IsServer() then
		-- Do nothing
	end
end

function Module.terminate()
	if Globals.heartbeatConnection then
		Globals.heartbeatConnection:Disconnect()
		Globals.heartbeatConnection = nil
	end
end


---------- Return module ----------

table.freeze(Module)
return Module
