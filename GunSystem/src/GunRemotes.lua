--[[
	GunRemotes.lua
	Remote events setup for gun system
	Author: Roblox Gun System
	
	This script creates and manages all remote events needed for
	client-server communication in the gun system.
	
	INSTALLATION: Place this script in ReplicatedStorage as a ModuleScript
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")

local GunRemotes = {}

-- Check if we're on server or client
local IsServer = RunService:IsServer()

-- Remote events folder
local RemotesFolder

-- Initialize remote events
function GunRemotes.Initialize()
	if IsServer then
		-- Server creates the remotes
		RemotesFolder = ReplicatedStorage:FindFirstChild("GunRemotes")
		if not RemotesFolder then
			RemotesFolder = Instance.new("Folder")
			RemotesFolder.Name = "GunRemotes"
			RemotesFolder.Parent = ReplicatedStorage
		end
		
		-- Create remote events
		GunRemotes.CreateRemoteEvent("FireGun")
		GunRemotes.CreateRemoteEvent("ReloadGun")
		GunRemotes.CreateRemoteEvent("HitConfirm")
		GunRemotes.CreateRemoteEvent("SyncAmmo")
		GunRemotes.CreateRemoteEvent("GiveAmmo")
		
		print("[GunSystem] Remote events initialized on server")
		
		-- Setup server handlers
		GunRemotes.SetupServerHandlers()
	else
		-- Client waits for remotes
		RemotesFolder = ReplicatedStorage:WaitForChild("GunRemotes", 10)
		if RemotesFolder then
			print("[GunSystem] Remote events found on client")
		else
			warn("[GunSystem] Failed to find GunRemotes folder!")
		end
	end
end

-- Create a remote event
function GunRemotes.CreateRemoteEvent(name)
	if not IsServer then
		warn("Cannot create remote events on client!")
		return
	end
	
	local existingEvent = RemotesFolder:FindFirstChild(name)
	if existingEvent then
		return existingEvent
	end
	
	local remoteEvent = Instance.new("RemoteEvent")
	remoteEvent.Name = name
	remoteEvent.Parent = RemotesFolder
	
	return remoteEvent
end

-- Get a remote event
function GunRemotes.GetRemoteEvent(name)
	if not RemotesFolder then
		warn("RemotesFolder not initialized!")
		return nil
	end
	
	return RemotesFolder:FindFirstChild(name)
end

-- Setup server-side event handlers
function GunRemotes.SetupServerHandlers()
	if not IsServer then return end
	
	local GunServer = require(script.Parent.GunServer)
	local Players = game:GetService("Players")
	
	-- Fire gun handler
	local fireGunEvent = GunRemotes.GetRemoteEvent("FireGun")
	if fireGunEvent then
		fireGunEvent.OnServerEvent:Connect(function(player, targetPos)
			-- Get player's gun data
			local playerData = GunServer.GetPlayerData(player)
			if not playerData then
				warn("No gun data for player: " .. player.Name)
				return
			end
			
			-- Create gun server instance
			local gunServer = GunServer.new(player, playerData.GunType)
			
			-- Process fire
			local success, hitPlayer, damage, isHeadshot = gunServer:ProcessFire(targetPos)
			
			if success then
				-- Send hit confirmation to client
				local hitConfirmEvent = GunRemotes.GetRemoteEvent("HitConfirm")
				if hitConfirmEvent then
					hitConfirmEvent:FireClient(player, hitPlayer, damage, isHeadshot)
				end
			end
		end)
	end
	
	-- Reload gun handler
	local reloadGunEvent = GunRemotes.GetRemoteEvent("ReloadGun")
	if reloadGunEvent then
		reloadGunEvent.OnServerEvent:Connect(function(player, clientCurrentAmmo, clientReserveAmmo)
			-- Get player's gun data
			local playerData = GunServer.GetPlayerData(player)
			if not playerData then
				warn("No gun data for player: " .. player.Name)
				return
			end
			
			-- Create gun server instance
			local gunServer = GunServer.new(player, playerData.GunType)
			
			-- Process reload
			local success, currentAmmo, reserveAmmo = gunServer:ProcessReload()
			
			if success then
				-- Sync ammo back to client
				local syncAmmoEvent = GunRemotes.GetRemoteEvent("SyncAmmo")
				if syncAmmoEvent then
					syncAmmoEvent:FireClient(player, currentAmmo, reserveAmmo)
				end
			end
		end)
	end
	
	-- Give ammo handler (for ammo pickups, etc.)
	local giveAmmoEvent = GunRemotes.GetRemoteEvent("GiveAmmo")
	if giveAmmoEvent then
		giveAmmoEvent.OnServerEvent:Connect(function(player, amount)
			-- Get player's gun data
			local playerData = GunServer.GetPlayerData(player)
			if not playerData then
				warn("No gun data for player: " .. player.Name)
				return
			end
			
			-- Create gun server instance
			local gunServer = GunServer.new(player, playerData.GunType)
			
			-- Give ammo
			local newReserveAmmo = gunServer:GiveAmmo(amount)
			
			-- Sync ammo back to client
			local syncAmmoEvent = GunRemotes.GetRemoteEvent("SyncAmmo")
			if syncAmmoEvent then
				local currentAmmo, reserveAmmo = gunServer:GetAmmo()
				syncAmmoEvent:FireClient(player, currentAmmo, reserveAmmo)
			end
		end)
	end
	
	-- Player added handler
	Players.PlayerAdded:Connect(function(player)
		-- Initialize player data when they join
		GunServer.InitializePlayer(player, "AssaultRifle") -- Default gun
	end)
	
	-- Player removing handler
	Players.PlayerRemoving:Connect(function(player)
		-- Cleanup player data when they leave
		GunServer.CleanupPlayer(player)
	end)
	
	print("[GunSystem] Server handlers setup complete")
end

-- Auto-initialize if this module is required
if IsServer then
	-- Initialize on server immediately
	task.defer(function()
		GunRemotes.Initialize()
	end)
else
	-- Initialize on client immediately
	GunRemotes.Initialize()
end

return GunRemotes
