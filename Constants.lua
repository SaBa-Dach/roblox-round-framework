-- Tunable values and state names shared by server and client.
-- Keep this file free of Roblox service calls so it can be required anywhere.

local Constants = {}

Constants.States = {
	Lobby = "Lobby",
	Intermission = "Intermission",
	InProgress = "InProgress",
	Results = "Results",
}

Constants.AllowedTransitions = {
	[Constants.States.Lobby] = { Constants.States.Intermission },
	[Constants.States.Intermission] = { Constants.States.InProgress },
	[Constants.States.InProgress] = { Constants.States.Results },
	[Constants.States.Results] = { Constants.States.Lobby },
}

Constants.Timings = {
	IntermissionSeconds = 15,
	ResultsSeconds = 10,
	MinPlayersToStart = 2,
}

Constants.Attack = {
	Range = 6,
	Cooldown = 0.6,
	Damage = 15,
}

return Constants
