--[[
	ToolScript.lua
	Main tool script for gun instances
	Author: Roblox Gun System
	
	This is a LocalScript that should be placed inside a Tool object.
	It initializes the gun client and handles all client-side functionality.
	
	INSTALLATION:
	1. Create a Tool in ReplicatedStorage or StarterPack
	2. Add a LocalScript to the Tool
	3. Copy this code into that LocalScript
	4. Set the GUN_TYPE value below to match your desired gun configuration
]]

local Tool = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- CONFIGURATION: Change this to match your gun type
local GUN_TYPE = "AssaultRifle" -- Options: AssaultRifle, Pistol, SniperRifle, SMG, Shotgun

-- Wait for gun system modules
local GunSystemFolder = ReplicatedStorage:WaitForChild("GunSystem", 10)
if not GunSystemFolder then
	error("[GunSystem] GunSystem folder not found in ReplicatedStorage!")
end

local GunClient = require(GunSystemFolder:WaitForChild("GunClient"))
local GunRemotes = require(GunSystemFolder:WaitForChild("GunRemotes"))

-- Gun client instance
local gunClient

-- Tool equipped
Tool.Equipped:Connect(function()
	-- Create gun client instance
	if not gunClient then
		gunClient = GunClient.new(Tool, GUN_TYPE)
		print("[GunSystem] Gun equipped: " .. GUN_TYPE)
	end
end)

-- Tool unequipped
Tool.Unequipped:Connect(function()
	-- Cleanup is handled by the gun client
	print("[GunSystem] Gun unequipped")
end)

-- Cleanup when tool is destroyed
Tool.Destroying:Connect(function()
	if gunClient then
		gunClient:Destroy()
		gunClient = nil
	end
end)
