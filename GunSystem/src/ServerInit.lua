--[[
	ServerInit.lua
	Server initialization script for gun system
	Author: Roblox Gun System
	
	This script initializes the gun system on the server side.
	It should be placed in ServerScriptService.
	
	INSTALLATION:
	1. Place this script in ServerScriptService as a Script (not LocalScript)
	2. Make sure all gun system modules are in ReplicatedStorage/GunSystem
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Wait for gun system folder
local GunSystemFolder = ReplicatedStorage:WaitForChild("GunSystem", 10)
if not GunSystemFolder then
	error("[GunSystem] GunSystem folder not found in ReplicatedStorage!")
end

-- Require modules
local GunRemotes = require(GunSystemFolder:WaitForChild("GunRemotes"))
local GunServer = require(GunSystemFolder:WaitForChild("GunServer"))
local GunConfig = require(GunSystemFolder:WaitForChild("GunConfig"))

print("[GunSystem] Server initialized successfully")
print("[GunSystem] Available gun types:")
for gunType, _ in pairs(GunConfig.Configs) do
	print("  - " .. gunType)
end

-- Optional: Add ammo pickup functionality
-- This is an example of how you could implement ammo pickups

local function createAmmoPickup(position, ammoAmount)
	local ammoPart = Instance.new("Part")
	ammoPart.Name = "AmmoPickup"
	ammoPart.Size = Vector3.new(2, 2, 2)
	ammoPart.Position = position
	ammoPart.Anchored = true
	ammoPart.CanCollide = false
	ammoPart.BrickColor = BrickColor.new("Bright yellow")
	ammoPart.Material = Enum.Material.Neon
	ammoPart.Parent = workspace
	
	-- Add touched event
	ammoPart.Touched:Connect(function(otherPart)
		local character = otherPart.Parent
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local player = game:GetService("Players"):GetPlayerFromCharacter(character)
			if player then
				-- Give ammo via remote event
				local giveAmmoEvent = GunRemotes.GetRemoteEvent("GiveAmmo")
				if giveAmmoEvent then
					giveAmmoEvent:FireServer(player, ammoAmount)
					ammoPart:Destroy()
					print("[GunSystem] Player " .. player.Name .. " picked up " .. ammoAmount .. " ammo")
				end
			end
		end
	end)
	
	return ammoPart
end

-- Example: Create an ammo pickup at a specific location
-- Uncomment to test:
-- createAmmoPickup(Vector3.new(0, 5, 0), 30)

print("[GunSystem] Ready for gameplay")
