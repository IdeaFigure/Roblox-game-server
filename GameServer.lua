local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local dataStore = DataStoreService:GetDataStore("PlayerData_v1")

local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "Remotes"
remotesFolder.Parent = ReplicatedStorage

local purchaseEvent = Instance.new("RemoteEvent")
purchaseEvent.Name = "Purchase"
purchaseEvent.Parent = remotesFolder

local roundEvent = Instance.new("RemoteEvent")
roundEvent.Name = "RoundState"
roundEvent.Parent = remotesFolder

local roundActive = false
local intermissionTime = 15
local roundTime = 120

local function createLeaderstats(player, data)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = data.Coins or 100
	coins.Parent = leaderstats

	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Value = data.Wins or 0
	wins.Parent = leaderstats
end

local function loadData(player)
	local data
	local success, result = pcall(function()
		return dataStore:GetAsync(player.UserId)
	end)

	if success and result then
		data = result
	else
		data = {Coins = 100, Wins = 0}
	end

	createLeaderstats(player, data)
end

local function saveData(player)
	if not player:FindFirstChild("leaderstats") then return end

	local data = {
		Coins = player.leaderstats.Coins.Value,
		Wins = player.leaderstats.Wins.Value
	}

	pcall(function()
		dataStore:SetAsync(player.UserId, data)
	end)
end

Players.PlayerAdded:Connect(function(player)
	loadData(player)
end)

Players.PlayerRemoving:Connect(function(player)
	saveData(player)
end)

purchaseEvent.OnServerEvent:Connect(function(player, itemName, cost)
	if not player:FindFirstChild("leaderstats") then return end
	if player.leaderstats.Coins.Value < cost then return end

	player.leaderstats.Coins.Value -= cost
end)

local function startRound()
	roundActive = true
	roundEvent:FireAllClients("START", roundTime)

	for i = roundTime, 0, -1 do
		if not roundActive then break end
		task.wait(1)
	end

	roundActive = false
end

local function endRound()
	for _, player in ipairs(Players:GetPlayers()) do
		if player:FindFirstChild("leaderstats") then
			player.leaderstats.Wins.Value += 1
			player.leaderstats.Coins.Value += 50
		end
	end
end

task.spawn(function()
	while true do
		roundEvent:FireAllClients("INTERMISSION", intermissionTime)

		for i = intermissionTime, 0, -1 do
			task.wait(1)
		end

		startRound()
		endRound()
	end
end)

if RunService:IsStudio() then
	print("Game server running")
end
