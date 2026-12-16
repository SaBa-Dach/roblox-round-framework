-- Client side: listens for state changes and renders UI.
-- Sends intents only. Never decides outcomes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Constants = require(ReplicatedStorage.Shared.Constants)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local RoundController = {}

local function getStatusLabel()
	local screen = playerGui:FindFirstChild("RoundHud")
	return screen and screen:FindFirstChild("StatusLabel")
end

local function renderState(state)
	local label = getStatusLabel()
	if not label then return end

	if state == Constants.States.Lobby then
		label.Text = "Waiting for players..."
	elseif state == Constants.States.Intermission then
		label.Text = "Starting soon - click Ready"
	elseif state == Constants.States.InProgress then
		label.Text = "Round in progress"
	elseif state == Constants.States.Results then
		label.Text = "Round over"
	end
end

function RoundController:Start()
	ReplicatedStorage.Remotes[Remotes.StateChanged].OnClientEvent:Connect(function(state)
		renderState(state)
	end)

	-- Intent: the client asks, the server validates.
	local readyButton = playerGui:FindFirstChild("RoundHud")
	if readyButton then
		local button = readyButton:FindFirstChild("ReadyButton")
		if button then
			button.MouseButton1Click:Connect(function()
				ReplicatedStorage.Remotes[Remotes.ReadyRequest]:FireServer()
			end)
		end
	end
end

return RoundController
