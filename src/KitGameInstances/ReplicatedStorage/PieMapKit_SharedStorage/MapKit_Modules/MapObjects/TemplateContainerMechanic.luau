--!strict

-- Template Container Mechanic


---------- Services ----------

local RunService = game:GetService("RunService")


---------- Imports ----------

local _PieMapKit_SharedStorage = script.Parent.Parent.Parent
local _OtherModules = _PieMapKit_SharedStorage:WaitForChild("OtherModules")
local ContainerMechanic = require(_OtherModules:WaitForChild("ContainerMechanic"))


---------- Types ----------

type MechanicConfig = {}


---------- Constants ----------

local Constants = {}

Constants.configTagName = "TemplateMechanicConfig"

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.mechanic = nil :: typeof(ContainerMechanic.new(""))?

Globals.heartbeatConnection = nil :: RBXScriptConnection?


---------- Local functions ----------

local onLoopIteration: () -> ()

local getConfigFromInstance: (configInstance: Instance) -> MechanicConfig
local setUpContainer: (container: Instance, config: MechanicConfig) -> ()
local cleanUpContainer: (container: Instance) -> ()


----- Iteration -----

onLoopIteration = function()
end


----- Container mechanic -----

getConfigFromInstance = function(configInstance: Instance): MechanicConfig
	-- Return config
	return {}
end

setUpContainer = function(container: Instance, config: MechanicConfig)
	-- Set up
end

cleanUpContainer = function(container: Instance)
	-- Clean up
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
		-- Set up container mechanic
		local mechanic = ContainerMechanic.new(Constants.configTagName)
		Globals.mechanic = mechanic
		mechanic:setFunction_getConfigFromInstance(getConfigFromInstance)
		mechanic:setFunction_setUpContainer(setUpContainer)
		mechanic:setFunction_cleanUpContainer(cleanUpContainer)
		mechanic:setValidAncestors({workspace})
		mechanic:run()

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
	if Globals.mechanic then
		Globals.mechanic:terminate()
		Globals.mechanic = nil
	end
	if Globals.heartbeatConnection then
		Globals.heartbeatConnection:Disconnect()
		Globals.heartbeatConnection = nil
	end
end


---------- Return module ----------

table.freeze(Module)
return Module
