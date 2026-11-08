--!strict

-- Synced Spinner Constraints Module


---------- Services ----------

local RunService = game:GetService("RunService")


---------- Imports ----------

local _PieMapKit_SharedStorage = script.Parent.Parent.Parent
local _OtherModules = _PieMapKit_SharedStorage:WaitForChild("OtherModules")


---------- Types ----------

type SpinnerConstraintInfo = {
	initialAngularActuatorType: Enum.ActuatorType,
	initialAngularVelocity: number,
	initialAngle_deg: number,
}

type SpinnerConstraint = CylindricalConstraint | HingeConstraint


---------- Constants ----------

local Constants = {}

Constants.timeFn = time

-- primitive PID controller
Constants.angularVelocity_kP = 0.1
Constants.maxVelocityChange = math.pi / 4

Constants.initialAngleAttribute = "SpinnerInitialAngle"

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.heartbeatConnection = nil :: RBXScriptConnection?

Globals.constraint_info = {} :: {[Instance]: SpinnerConstraintInfo}
Globals.startTime = 0


---------- Local functions ----------

local onLoopIteration: (deltaTime: number) -> ()

local getInitialAngle_deg: (spinnerConstraint: SpinnerConstraint) -> number


----- Iteration -----

onLoopIteration = function(deltaTime: number)
	-- Adjust velocity of each constraint
	for constraint, constraintInfo in Globals.constraint_info do
		-- Check constraint type
		if not (constraint:IsA("CylindricalConstraint") or constraint:IsA("HingeConstraint")) then
			return
		end

		-- Validate motor
		if constraintInfo.initialAngularActuatorType ~= Enum.ActuatorType.Motor then
			continue
		end

		-- Calculate target angle
		local totalDeltaTime = Constants.timeFn() - Globals.startTime
		local targetAngle_deg = constraintInfo.initialAngle_deg + math.deg(constraintInfo.initialAngularVelocity * totalDeltaTime)

		-- Calculate adjusted velocity
		local angleError_raw = targetAngle_deg - constraint.CurrentAngle
		local angleError_mod = (angleError_raw % 360 + 180) % 360 - 180
		local addedAngularVelocity = math.clamp(angleError_mod * Constants.angularVelocity_kP, -Constants.maxVelocityChange, Constants.maxVelocityChange)
		local adjustedAngularVelocity = constraintInfo.initialAngularVelocity + addedAngularVelocity

		-- Set velocity
		if constraint:IsA("CylindricalConstraint") then
			constraint.AngularVelocity = adjustedAngularVelocity
		elseif constraint:IsA("HingeConstraint") then
			constraint.AngularVelocity = adjustedAngularVelocity
		end
	end
end

getInitialAngle_deg = function(spinnerConstraint: SpinnerConstraint)
	-- Get from attribute
	local attributeValue = spinnerConstraint:GetAttribute(Constants.initialAngleAttribute)
	if type(attributeValue) == "number" then
		return attributeValue
	end

	-- Get from current angle
	local currentAngle = spinnerConstraint.CurrentAngle
	spinnerConstraint:SetAttribute(Constants.initialAngleAttribute, currentAngle)
	return currentAngle
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.addInstance(object: Instance)
    if object:IsA("CylindricalConstraint") then
		Globals.constraint_info[object] = {
			initialAngularActuatorType = object.AngularActuatorType,
			initialAngularVelocity = object.AngularVelocity,
			initialAngle_deg = getInitialAngle_deg(object),
		}
	elseif object:IsA("HingeConstraint") then
		Globals.constraint_info[object] = {
			initialAngularActuatorType = object.ActuatorType,
			initialAngularVelocity = object.AngularVelocity,
			initialAngle_deg = getInitialAngle_deg(object),
		}
	end
end

function Module.removeInstance(object: Instance)
	if object:IsA("CylindricalConstraint") then
		local constraintInfo = Globals.constraint_info[object]
		if constraintInfo then
			object.AngularActuatorType = constraintInfo.initialAngularActuatorType
			object.AngularVelocity = constraintInfo.initialAngularVelocity
		end
		Globals.constraint_info[object] = nil
	elseif object:IsA("HingeConstraint") then
		local constraintInfo = Globals.constraint_info[object]
		if Globals.constraint_info[object] then
			object.ActuatorType = constraintInfo.initialAngularActuatorType
			object.AngularVelocity = constraintInfo.initialAngularVelocity
		end
		Globals.constraint_info[object] = nil
	end
end

function Module.start()
	if RunService:IsClient() then
		-- Heartbeat process
		Globals.startTime = Constants.timeFn()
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
