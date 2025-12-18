--[[
	GunServer.lua
	Server-side gun handler
	Author: Roblox Gun System
	
	This script handles all server-side gun functionality including:
	- Hit validation
	- Damage application
	- Anti-cheat measures
	- Ammo synchronization
	- Player state management
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GunConfig = require(script.Parent.GunConfig)

local GunServer = {}
GunServer.__index = GunServer

-- Player data storage
local PlayerData = {}

-- Constructor
function GunServer.new(player, gunType)
	local self = setmetatable({}, GunServer)
	
	self.Player = player
	self.GunType = gunType or "AssaultRifle"
	self.Config = GunConfig.GetConfig(self.GunType)
	
	-- Initialize player data if not exists
	if not PlayerData[player.UserId] then
		PlayerData[player.UserId] = {
			CurrentAmmo = self.Config.MagazineSize,
			ReserveAmmo = self.Config.MaxAmmo - self.Config.MagazineSize,
			LastFireTime = 0,
			LastReloadTime = 0,
		}
	end
	
	self.Data = PlayerData[player.UserId]
	
	return self
end

-- Get player data
function GunServer.GetPlayerData(player)
	return PlayerData[player.UserId]
end

-- Initialize player data
function GunServer.InitializePlayer(player, gunType)
	gunType = gunType or "AssaultRifle"
	local config = GunConfig.GetConfig(gunType)
	
	PlayerData[player.UserId] = {
		CurrentAmmo = config.MagazineSize,
		ReserveAmmo = config.MaxAmmo - config.MagazineSize,
		LastFireTime = 0,
		LastReloadTime = 0,
		GunType = gunType,
	}
end

-- Clean up player data
function GunServer.CleanupPlayer(player)
	PlayerData[player.UserId] = nil
end

-- Validate fire request (anti-cheat)
function GunServer:ValidateFire()
	local currentTime = tick()
	local timeSinceLastFire = currentTime - self.Data.LastFireTime
	
	-- Check fire rate
	if timeSinceLastFire < self.Config.FireRate * 0.9 then -- 10% tolerance
		warn("Player " .. self.Player.Name .. " is firing too fast!")
		return false
	end
	
	-- Check ammo
	if self.Data.CurrentAmmo <= 0 then
		warn("Player " .. self.Player.Name .. " has no ammo!")
		return false
	end
	
	return true
end

-- Process fire request
function GunServer:ProcessFire(targetPos)
	if not self:ValidateFire() then
		return false
	end
	
	-- Update fire time
	self.Data.LastFireTime = tick()
	
	-- Deduct ammo
	self.Data.CurrentAmmo = self.Data.CurrentAmmo - 1
	
	-- Perform raycast
	local character = self.Player.Character
	if not character then return false end
	
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	local head = character:FindFirstChild("Head")
	if not humanoidRootPart or not head then return false end
	
	-- Calculate ray origin (from player's head/camera position)
	local rayOrigin = head.Position
	local rayDirection = (targetPos - rayOrigin).Unit * self.Config.Range
	
	-- Create raycast params
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
	raycastParams.FilterDescendantsInstances = {character}
	raycastParams.IgnoreWater = true
	
	-- Perform raycast
	local raycastResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
	
	if raycastResult then
		return self:ProcessHit(raycastResult)
	end
	
	return false
end

-- Process hit on target
function GunServer:ProcessHit(raycastResult)
	local hitPart = raycastResult.Instance
	local hitPosition = raycastResult.Position
	local hitNormal = raycastResult.Normal
	
	-- Check if we hit a player
	local hitCharacter = hitPart:FindFirstAncestorOfClass("Model")
	if not hitCharacter then return false end
	
	local hitHumanoid = hitCharacter:FindFirstChildOfClass("Humanoid")
	if not hitHumanoid then return false end
	
	-- Don't damage yourself or teammates (if teams are enabled)
	local hitPlayer = Players:GetPlayerFromCharacter(hitCharacter)
	if hitPlayer == self.Player then return false end
	
	-- Check team damage (optional)
	if self.Player.Team and hitPlayer.Team and self.Player.Team == hitPlayer.Team then
		return false
	end
	
	-- Calculate damage
	local damage = self.Config.Damage
	local isHeadshot = hitPart.Name == "Head"
	
	if isHeadshot then
		damage = damage * self.Config.HeadshotMultiplier
	end
	
	-- Apply damage
	hitHumanoid:TakeDamage(damage)
	
	-- Create hit marker effect
	self:CreateHitEffect(hitPosition, hitNormal, isHeadshot)
	
	-- Log hit for debugging
	print(string.format(
		"%s hit %s for %d damage%s",
		self.Player.Name,
		hitPlayer.Name,
		damage,
		isHeadshot and " (HEADSHOT)" or ""
	))
	
	return true, hitPlayer, damage, isHeadshot
end

-- Create hit effect
function GunServer:CreateHitEffect(position, normal, isHeadshot)
	-- Create blood splatter or hit particle
	local hitEffect = Instance.new("Part")
	hitEffect.Size = Vector3.new(0.5, 0.5, 0.5)
	hitEffect.Position = position
	hitEffect.Anchored = true
	hitEffect.CanCollide = false
	hitEffect.Transparency = 1
	hitEffect.Parent = workspace
	
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 0, 0))
	particleEmitter.Size = NumberSequence.new(0.2)
	particleEmitter.Lifetime = NumberRange.new(0.2, 0.5)
	particleEmitter.Rate = 100
	particleEmitter.Speed = NumberRange.new(5, 10)
	particleEmitter.SpreadAngle = Vector2.new(30, 30)
	particleEmitter.Parent = hitEffect
	particleEmitter.Enabled = true
	
	-- Emit particles
	task.delay(0.1, function()
		particleEmitter.Enabled = false
		task.wait(1)
		hitEffect:Destroy()
	end)
	
	-- Create impact sound
	local impactSound = Instance.new("Sound")
	impactSound.SoundId = "rbxassetid://1210852193" -- Default impact sound
	impactSound.Volume = 0.3
	impactSound.Parent = hitEffect
	impactSound:Play()
end

-- Validate reload request
function GunServer:ValidateReload()
	local currentTime = tick()
	local timeSinceLastReload = currentTime - self.Data.LastReloadTime
	
	-- Check if enough time has passed since last reload
	if timeSinceLastReload < self.Config.ReloadTime * 0.9 then -- 10% tolerance
		warn("Player " .. self.Player.Name .. " is reloading too fast!")
		return false
	end
	
	-- Check if reload is needed
	if self.Data.CurrentAmmo >= self.Config.MagazineSize then
		return false
	end
	
	-- Check if there's reserve ammo
	if self.Data.ReserveAmmo <= 0 then
		return false
	end
	
	return true
end

-- Process reload request
function GunServer:ProcessReload()
	if not self:ValidateReload() then
		return false
	end
	
	-- Update reload time
	self.Data.LastReloadTime = tick()
	
	-- Calculate ammo to reload
	local ammoNeeded = self.Config.MagazineSize - self.Data.CurrentAmmo
	local ammoToReload = math.min(ammoNeeded, self.Data.ReserveAmmo)
	
	self.Data.CurrentAmmo = self.Data.CurrentAmmo + ammoToReload
	self.Data.ReserveAmmo = self.Data.ReserveAmmo - ammoToReload
	
	return true, self.Data.CurrentAmmo, self.Data.ReserveAmmo
end

-- Sync ammo with client (server authoritative)
function GunServer:SyncAmmo(clientCurrentAmmo, clientReserveAmmo)
	-- Server is authoritative, only update if values match
	-- This prevents client-side ammo cheats
	local ammoMatch = math.abs(self.Data.CurrentAmmo - clientCurrentAmmo) <= 1
	local reserveMatch = math.abs(self.Data.ReserveAmmo - clientReserveAmmo) <= 1
	
	if not ammoMatch or not reserveMatch then
		warn("Ammo mismatch for player " .. self.Player.Name)
		-- Force sync server values to client
		return self.Data.CurrentAmmo, self.Data.ReserveAmmo
	end
	
	return clientCurrentAmmo, clientReserveAmmo
end

-- Give ammo to player
function GunServer:GiveAmmo(amount)
	local maxReserve = self.Config.MaxAmmo - self.Config.MagazineSize
	self.Data.ReserveAmmo = math.min(self.Data.ReserveAmmo + amount, maxReserve)
	return self.Data.ReserveAmmo
end

-- Reset ammo to full
function GunServer:ResetAmmo()
	self.Data.CurrentAmmo = self.Config.MagazineSize
	self.Data.ReserveAmmo = self.Config.MaxAmmo - self.Config.MagazineSize
	return self.Data.CurrentAmmo, self.Data.ReserveAmmo
end

-- Get current ammo
function GunServer:GetAmmo()
	return self.Data.CurrentAmmo, self.Data.ReserveAmmo
end

-- Cleanup
function GunServer:Destroy()
	-- Cleanup is handled by CleanupPlayer function
end

return GunServer
