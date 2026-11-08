--!strict

-- Burn Bricks Module


---------- Services ----------

local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local PieMapKit_SharedStorage = script.Parent.Parent.Parent


---------- Types ----------

type BurnBrickAttributes = {
	BurnColor: Color3,
	BurnSeconds: number,
}


---------- Constants ----------

local Constants = {}

do
	local _MapKit_Events = PieMapKit_SharedStorage:WaitForChild("MapKit_Events")
	Constants.burnPieRemote = _MapKit_Events.BurnPieRemote
end

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.burnPieRemoteEventConnection = nil :: RBXScriptConnection?

Globals.taggedConnections = {} :: {[BasePart]: {RBXScriptConnection}}


---------- Local functions ----------

local getPieModel: (instance: Instance?) -> Model?
local validatePieOwner: (pie: Model, player: Player) -> boolean
local assureColor3: (value: any, default: Color3) -> Color3

local burnPieAction: (pie: Model, burnColor: Color3) -> ()
local destroyPie: (pie: Model, delaySeconds: number) -> ()
local burnPieServer: (pie: Model, brickAttributes: BurnBrickAttributes) -> ()
local onBurnBrickTouched: (brickAttributes: BurnBrickAttributes, otherPart: BasePart) -> ()

local setUpObject: (part: BasePart) -> ()
local cleanUpObject: (part: BasePart) -> ()

local onBurnPieServerEvent: (caller: Player, action: string, pie: Model, ...any) -> ()


----- Helper functions -----

getPieModel = function(instance: Instance?): Model?
	-- Find a pie model by looking through the parent instances
	local loopCount = 0
	while instance and loopCount < 20 do
		-- Check if instance is a pie model
		if instance:IsA("Model") and instance.Name == "PieModel" and instance:FindFirstChild("MainPart") then
			return instance
		end

		-- Update variables
		local parent: Instance? = instance:FindFirstAncestorWhichIsA("Model")
		instance = parent
		loopCount += 1
	end
	return nil
end

validatePieOwner = function(pie: Model, player: Player): boolean
	-- Validate parameters
	if not (pie and typeof(pie) == "Instance") then
		return false
	end

	-- Validate creator
	local creatorObjectValue = pie:FindFirstChild("Creator")
	local creator = creatorObjectValue and creatorObjectValue:IsA("ObjectValue") and creatorObjectValue.Value
	if not creator then
		return false
	end

	-- Check player match
	return creator == player
end

assureColor3 = function(value: any, default: Color3): Color3
	if typeof(value) == "Color3" then
		return value
	else
		return default
	end
end


----- Burn functions -----

burnPieAction = function(pie: Model, burnColor: Color3)
	-- Validate main part
	local mainPart = pie:FindFirstChild("MainPart") or pie:FindFirstChildWhichIsA("BasePart")
	if not mainPart then
		return
	end

	-- Burn
	local fire = Instance.new("Fire")
	fire.Parent = mainPart

	-- Color parts & meshes
	for _, object in pie:GetDescendants() do
		if object:IsA("BasePart") then
			object.Color = burnColor
		elseif object:IsA("DataModelMesh") then
			object.VertexColor = Vector3.new(burnColor.R, burnColor.G, burnColor.B)
		elseif object:IsA("Fire") then
			-- object.Color = burnColor
		end
	end
end

destroyPie = function(pie: Model, delaySeconds: number)
	Debris:AddItem(pie, delaySeconds)
end

burnPieServer = function(pie: Model, brickAttributes: BurnBrickAttributes)
	-- Get burn info
	local burnColor = brickAttributes["BurnColor"] or Color3.new()
	local burnSeconds = brickAttributes["BurnSeconds"] or 1

	-- Validate color
	if typeof(burnColor) == "BrickColor" then
		burnColor = (burnColor :: BrickColor).Color
	end

	-- Burn & destroy pie
	task.defer(function()
		burnPieAction(pie, burnColor)
	end)
	destroyPie(pie, burnSeconds)
end

onBurnBrickTouched = function(brickAttributes: BurnBrickAttributes, otherPart: BasePart)
	-- Validate pie
	local pieModel = getPieModel(otherPart)
	if not pieModel then
		return
	end

	-- Get burn info
	local burnColor = brickAttributes["BurnColor"] or Color3.new()
	local burnSeconds = brickAttributes["BurnSeconds"] or 1

	-- Validate color
	if typeof(burnColor) == "BrickColor" then
		burnColor = (burnColor :: BrickColor).Color
	end

	-- Burn & destroy pie
	task.defer(function()
		burnPieAction(pieModel, burnColor)
	end)
	destroyPie(pieModel, burnSeconds)

	-- Check environment
	if RunService:IsClient() then
		-- Burn pie on server
		Constants.burnPieRemote:FireServer("BurnPie", pieModel, brickAttributes)
	end
end

setUpObject = function(part: BasePart)
	-- Get attributes
	local attributes = {
		BurnColor = assureColor3(part:GetAttribute("BurnColor"), Color3.new(0, 0, 0)),
		BurnSeconds = tonumber(part:GetAttribute("BurnSeconds")) or 1,
	}

	-- Set up connections
	local connections = {}
	Globals.taggedConnections[part] = connections

	-- Create connections
	table.insert(connections, part.TouchEnded:Connect(function(otherPart: BasePart)
		onBurnBrickTouched(attributes, otherPart)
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


----- Events -----

onBurnPieServerEvent = function(caller: Player, action: string, pie: Model, ...)
	-- Validate player
	if not validatePieOwner(pie, caller) then
		return
	end

	-- Actions
	if action == "BurnPie" then
		burnPieServer(pie, ...)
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
	if RunService:IsClient() then
	elseif RunService:IsServer() then
		if Globals.burnPieRemoteEventConnection then
			Globals.burnPieRemoteEventConnection:Disconnect()
		end
		Globals.burnPieRemoteEventConnection = Constants.burnPieRemote.OnServerEvent:Connect(onBurnPieServerEvent)
	end
end

function Module.terminate()
	if Globals.burnPieRemoteEventConnection then
		Globals.burnPieRemoteEventConnection:Disconnect()
	end
	Globals.burnPieRemoteEventConnection = nil
end


---------- Return module ----------

table.freeze(Module)
return Module
