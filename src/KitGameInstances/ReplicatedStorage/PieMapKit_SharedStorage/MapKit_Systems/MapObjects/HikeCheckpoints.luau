--!strict

-- Hike Checkpoints Module


---------- Services ----------

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")


---------- Globals ----------

local Globals = {}

Globals.player_characterAddedConnection = {} :: {[Player]: RBXScriptConnection}

Globals.part_taggedConnections = {} :: {[BasePart]: {RBXScriptConnection}}
Globals.player_checkpointPart = {} :: {[Player]: BasePart}


---------- Local functions ----------

local playCheckpointEffect: (part: BasePart) -> ()
local onCheckpointTouched: (checkpointPart: BasePart, otherPart: BasePart) -> ()
local setUpObject: (part: BasePart) -> ()
local cleanUpObject: (part: BasePart) -> ()

local onCharacterAdded: (character: Model, player: Player) -> ()
local onPlayerAdded: (player: Player) -> ()
local onPlayerRemoving: (player: Player) -> ()
local allPlayerEvents: () -> ()


----- Checkpoint -----

playCheckpointEffect = function(part: BasePart)
	local sparkle = Instance.new("Sparkles")
	sparkle.Parent = part
	Debris:AddItem(sparkle, 2)
end

onCheckpointTouched = function(checkpointPart: BasePart, otherPart: BasePart)
	-- Validate player
	local character = otherPart.Parent
	local player = Players:GetPlayerFromCharacter(character)
	if not (character and player) then
		return
	end

	-- Validate humanoid alive
	local humanoid = character:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	if not (humanoid and humanoid.Health > 0) then
		return
	end

	-- Validate new checkpoint
	if not (Globals.player_checkpointPart[player] ~= checkpointPart) then
		return
	end

	-- Set checkpoint
	Globals.player_checkpointPart[player] = checkpointPart

	-- Checkpoint effect
	playCheckpointEffect(checkpointPart)
end


----- Mechanic -----

setUpObject = function(part: BasePart)
	-- Set up connections
	local connections = {}
	Globals.part_taggedConnections[part] = connections

	-- Create connections
	table.insert(connections, part.Touched:Connect(function(otherPart: BasePart)
		onCheckpointTouched(part, otherPart)
	end))
end

cleanUpObject = function(part: BasePart)
	-- Disconnect and remove stored connections
	if Globals.part_taggedConnections[part] then
		for _, connection in Globals.part_taggedConnections[part] do
			connection:Disconnect()
		end
		Globals.part_taggedConnections[part] = nil
	end

	-- Remove checkpoints containing part
	for player, checkpoint in Globals.player_checkpointPart do
		if part == checkpoint then
			Globals.player_checkpointPart[player] = nil
		end
	end
end


----- Player events -----

onCharacterAdded = function(character: Model, player: Player)
	-- Validate existing checkpoint
	local checkpointPart = Globals.player_checkpointPart[player]
	if not checkpointPart then
		return
	end

	-- Validate humanoid root part
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5) :: BasePart
	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if not (humanoidRootPart and humanoid) then
		return
	end

	-- Delay to allow Roblox default spawn position to process
	local hasWaited = false
	while not character:IsDescendantOf(workspace) do
		if player.Character ~= character then
			warn(`[Hike Checkpoints]: Character removed while waiting.`)
			return
		end
		if not hasWaited then
			print(`[Hike Checkpoints]: Waiting for character under workspace.`)
			hasWaited = true
		end
		task.wait()
	end
	task.wait()

	-- Move player to checkpoint
	local targetCFrame = checkpointPart.CFrame
	targetCFrame += Vector3.new(0, checkpointPart.Size.Y / 2, 0)
	targetCFrame += Vector3.new(0, humanoid.HipHeight, 0)
	humanoidRootPart:PivotTo(targetCFrame)
end

onPlayerAdded = function(player: Player)
	if Globals.player_characterAddedConnection[player] then
		Globals.player_characterAddedConnection[player]:Disconnect()
	end
	Globals.player_characterAddedConnection[player] = player.CharacterAdded:Connect(function(character: Model)
		onCharacterAdded(character, player)
	end)
end

onPlayerRemoving = function(player: Player)
	Globals.player_checkpointPart[player] = nil

	-- Clean up character added
	if Globals.player_characterAddedConnection[player] then
		Globals.player_characterAddedConnection[player]:Disconnect()
	end
	Globals.player_characterAddedConnection[player] = nil
end

allPlayerEvents = function()
	local players = Players:GetPlayers()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in players do
		task.defer(onPlayerAdded, player)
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
	if Globals.part_taggedConnections[object] then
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
		-- For local player
		onPlayerAdded(Players.LocalPlayer)
	elseif RunService:IsServer() then
		-- For all players (not used)
		-- allPlayerEvents()
	end
end

function Module.terminate()
	if RunService:IsClient() then
		onPlayerRemoving(Players.LocalPlayer)
	end
end


---------- Return module ----------

table.freeze(Module)
return Module
