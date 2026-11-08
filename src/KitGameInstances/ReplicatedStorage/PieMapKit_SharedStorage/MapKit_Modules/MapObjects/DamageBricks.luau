--!strict

-- Damage Bricks Module


---------- Services ----------

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local PieMapKit_SharedStorage = script.Parent.Parent.Parent


---------- Types ----------

type DamageBrickAttributes = {
	Damage: number,
	DamagesNpc: boolean,
	DamagesPlayer: boolean,
}


---------- Constants ----------

local Constants = {}

do
	local _MapKit_Events = PieMapKit_SharedStorage:WaitForChild("MapKit_Events")
	Constants.damageBindable = _MapKit_Events.DamageBindable
	Constants.damageRemote = _MapKit_Events.DamageRemote
end

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.taggedConnections = {} :: {[BasePart]: {RBXScriptConnection}}


---------- Local functions ----------

local getAndValidateCharacterFromPart: (part: BasePart) -> Model?

local _damagePlayerClient: (amount: number) -> ()
local _damageNpcServer: (character: Model, amount: number) -> ()
local damagePlayer: (player: Player, amount: number) -> ()
local damageNpc: (character: Model, amount: number) -> ()
local onDamageBrickTouched: (brickAttributes: DamageBrickAttributes, otherPart: BasePart) -> ()

local setUpObject: (part: BasePart) -> ()
local cleanUpObject: (part: BasePart) -> ()


----- Helper functions -----

-- Get the part's parent, checking if it is a character model with a `Humanoid`
getAndValidateCharacterFromPart = function(part: BasePart): Model?
	-- Validate part
	if not part:IsA("BasePart") then
		return nil
	end

	-- Validate character
	local character = part.Parent
	if not (character and character:IsA("Model")) then
		return nil
	end

	-- Validate humanoid
	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if not humanoid then
		return nil
	end

	-- Return
	return character
end


----- Damage functions -----

_damagePlayerClient = function(amount: number)
	-- Fire event to deal damage on server
	Constants.damageRemote:FireServer("DamagePlayer", amount)
end

_damageNpcServer = function(character: Model, amount: number)
	-- Fire event
	Constants.damageBindable:Fire("DamageNpc", character, amount)
end

damagePlayer = function(player: Player, amount: number)
	-- Validate client environment
	if not RunService:IsClient() then
		return
	end

	-- Validate player
	if player ~= Players.LocalPlayer then
		return
	end

	-- Fire damage event
	_damagePlayerClient(amount)
end

damageNpc = function(character: Model, amount: number)
	-- Validate server environment
	if not RunService:IsServer() then
		return
	end

	-- Fire damage event
	_damageNpcServer(character, amount)
end

onDamageBrickTouched = function(brickAttributes: DamageBrickAttributes, otherPart: BasePart)
	-- Validate character
	local character = getAndValidateCharacterFromPart(otherPart)
	if not character then
		return
	end

	-- Check player or Npc
	local player = Players:GetPlayerFromCharacter(character)
	if player then
		-- Validate configuration
		if not brickAttributes["DamagesPlayer"] then
			return
		end

		-- Damage
		damagePlayer(player, brickAttributes["Damage"])
	else
		-- Validate configuration
		if not brickAttributes["DamagesNpc"] then
			return
		end

		-- Damage
		damageNpc(character, brickAttributes["Damage"])
	end
end


----- Mechanic -----

setUpObject = function(part: BasePart)
	-- Get attributes
	local attributes = {
		Damage = tonumber(part:GetAttribute("Damage")) or 10,
		DamagesPlayer = part:GetAttribute("DamagesPlayer") == true,
		DamagesNpc = part:GetAttribute("DamagesNpc") == true,
	}

	-- Set up connections
	local connections = {}
	Globals.taggedConnections[part] = connections

	-- Create connections
	table.insert(connections, part.Touched:Connect(function(otherPart: BasePart)
		onDamageBrickTouched(attributes, otherPart)
	end))
end

cleanUpObject = function(part: BasePart)
	-- Disconnect and remove stored connections
	if Globals.taggedConnections[part] then
		for _, connection in Globals.taggedConnections[part] do
			connection:Disconnect()
		end
		Globals.taggedConnections[part] = nil
	end
end


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.addInstance(object: Instance)
	-- Validate object
	if not object:IsA("BasePart") then
		return
	end

	-- Validate unique
	if Globals.taggedConnections[object] then
		return
	end

	-- Set up object
	setUpObject(object)
end

function Module.removeInstance(object: Instance)
	-- Validate object
	if not object:IsA("BasePart") then
		return
	end

	-- Clean up object
	cleanUpObject(object)
end

function Module.start()
	-- No need to do anything
end

function Module.terminate()
	-- No need to do anything
end


---------- Return module ----------

table.freeze(Module)
return Module
