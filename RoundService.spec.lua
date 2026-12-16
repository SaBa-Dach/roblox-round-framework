-- Unit tests for the state machine core.
-- Run with a Luau test runner (e.g. jest-lua / Lune) in CI.

local Constants = require("../src/shared/Constants")

local function copyTransitions()
	local out = {}
	for from, tos in pairs(Constants.AllowedTransitions) do
		out[from] = {}
		for _, to in ipairs(tos) do table.insert(out[from], to) end
	end
	return out
end

local function canTransition(transitions, from, to)
	for _, allowed in ipairs(transitions[from] or {}) do
		if allowed == to then return true end
	end
	return false
end

local tests = {}

function tests.legalTransitionsSucceed()
	local t = copyTransitions()
	assert(canTransition(t, "Lobby", "Intermission"))
	assert(canTransition(t, "Intermission", "InProgress"))
	assert(canTransition(t, "InProgress", "Results"))
	assert(canTransition(t, "Results", "Lobby"))
end

function tests.illegalTransitionsRejected()
	local t = copyTransitions()
	assert(not canTransition(t, "Lobby", "InProgress"))
	assert(not canTransition(t, "InProgress", "Lobby"))
	assert(not canTransition(t, "Results", "Intermission"))
end

function tests.cycleReturnsToLobby()
	local t = copyTransitions()
	local state = "Lobby"
	local path = { "Intermission", "InProgress", "Results", "Lobby" }
	for _, nextState in ipairs(path) do
		assert(canTransition(t, state, nextState))
		state = nextState
	end
	assert(state == "Lobby")
end

function tests.configIsSane()
	assert(Constants.Timings.MinPlayersToStart >= 2)
	assert(Constants.Attack.Cooldown > 0)
	assert(Constants.Attack.Range > 0)
end

return tests
