-- Owns the round lifecycle. The only module allowed to change round state.
-- Clients never decide outcomes; they send intents and this service validates.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerState = require(script.Parent.PlayerState)

local RoundService = {}

local currentState = Constants.States.Lobby
local playersReady = {}
local stateChanged = Instance.new("BindableEvent")
local attackRequest = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild(Remotes.AttackRequest)
local readyRequest = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild(Remotes.ReadyRequest)

function RoundService:GetState()
	return currentState
end

function RoundService:Transition(nextState)
	local allowed = Constants.AllowedTransitions[currentState]
	if not allowed then
		warn("[RoundService] No transitions defined for " .. tostring(currentState))
		return false
	end

	local legal = false
	for _, state in ipairs(allowed) do
		if state == nextState then legal = true break end
	end

	if not legal then
		warn("[RoundService] Illegal transition: " .. tostring(currentState) .. " -> " .. tostring(nextState))
		return false
	end

	local previous = currentState
	currentState = nextState
	stateChanged:Fire(nextState, previous)
	return true
end

function RoundService:OnStateChanged(callback)
	return stateChanged.Event:Connect(callback)
end

function RoundService:Start()
	for _, player in ipairs(Players:GetPlayers()) do
		PlayerState.new(player)
	end

	Players.PlayerAdded:Connect(function(player)
		PlayerState.new(player)
	end)

	readyRequest.OnServerEvent:Connect(function(player)
		local state = PlayerState:Get(player)
		if not state then return end
		if currentState ~= Constants.States.Intermission then return end
		state:SetReady(true)
		playersReady[player] = true
	end)

	attackRequest.OnServerEvent:Connect(function(player, target)
		local state = PlayerState:Get(player)
		if not state then return end
		if currentState ~= Constants.States.InProgress then return end
		if typeof(target) ~= "Instance" or not target:IsA("Player") then return end

		local now = os.clock()
		if not state:CanAttack(now) then return end

		local attackerRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local targetRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if not attackerRoot or not targetRoot then return end
		if (attackerRoot.Position - targetRoot.Position).Magnitude > Constants.Attack.Range then return end

		state:MarkAttacked(now)
		local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid:TakeDamage(Constants.Attack.Damage) end
	end)

	task.spawn(function()
		while true do
			if currentState == Constants.States.Lobby then
				local count = #Players:GetPlayers()
				if count >= Constants.Timings.MinPlayersToStart then
					self:Transition(Constants.States.Intermission)
				end
			elseif currentState == Constants.States.Intermission then
				task.wait(Constants.Timings.IntermissionSeconds)
				self:Transition(Constants.States.InProgress)
			elseif currentState == Constants.States.InProgress then
				task.wait(Constants.Timings.IntermissionSeconds * 2)
				self:Transition(Constants.States.Results)
			elseif currentState == Constants.States.Results then
				task.wait(Constants.Timings.ResultsSeconds)
				for _, player in ipairs(Players:GetPlayers()) do
					local state = PlayerState:Get(player)
					if state then state:ResetForRound() end
				end
				playersReady = {}
				self:Transition(Constants.States.Lobby)
			end
			task.wait(0.5)
		end
	end)
end

return RoundService
