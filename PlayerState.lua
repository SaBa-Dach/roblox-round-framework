-- Per-player state owned by the server.
-- Tracks readiness, cooldowns and role for the current round.

local Players = game:GetService("Players")
local Constants = require(game.ReplicatedStorage.Shared.Constants)

local PlayerState = {}
PlayerState.__index = PlayerState

local states = {}

function PlayerState.new(player)
	local self = setmetatable({
		player = player,
		ready = false,
		role = nil,
		lastAttack = 0,
		isAlive = true,
	}, PlayerState)
	states[player] = self
	return self
end

function PlayerState:Get(player)
	return states[player]
end

function PlayerState:SetReady(value)
	self.ready = value == true
end

function PlayerState:CanAttack(now)
	return (now - self.lastAttack) >= Constants.Attack.Cooldown
end

function PlayerState:MarkAttacked(now)
	self.lastAttack = now
end

function PlayerState:ResetForRound()
	self.ready = false
	self.role = nil
	self.lastAttack = 0
	self.isAlive = true
end

Players.PlayerRemoving:Connect(function(player)
	states[player] = nil
end)

return PlayerState
