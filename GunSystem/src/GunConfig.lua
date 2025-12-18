--[[
	GunConfig.lua
	Configuration module for gun properties
	Author: Roblox Gun System
	
	This module contains all configurable properties for different gun types.
	You can easily create new gun configurations by adding entries to the Configs table.
]]

local GunConfig = {}

-- Default configuration that all guns inherit from
GunConfig.Default = {
	-- Weapon Properties
	Damage = 20,
	HeadshotMultiplier = 2.0,
	Range = 500,
	FireRate = 0.1, -- Time between shots in seconds
	
	-- Ammo Properties
	MagazineSize = 30,
	MaxAmmo = 120,
	ReloadTime = 2.0,
	
	-- Recoil Properties
	RecoilX = 0.5, -- Horizontal recoil
	RecoilY = 1.0, -- Vertical recoil
	RecoilRecoverySpeed = 0.2,
	
	-- Weapon Behavior
	Automatic = false, -- True for automatic, false for semi-automatic
	BurstCount = 1, -- Number of bullets per burst (1 for normal)
	BurstDelay = 0.05, -- Delay between burst shots
	
	-- Visual/Audio
	MuzzleFlashColor = Color3.fromRGB(255, 200, 0),
	BulletTrailColor = Color3.fromRGB(255, 255, 0),
	FireSound = "rbxassetid://YOUR_SOUND_ID", -- Replace with actual sound asset
	ReloadSound = "rbxassetid://YOUR_SOUND_ID",
	
	-- Animation
	EquipAnimationId = "rbxassetid://YOUR_ANIM_ID",
	FireAnimationId = "rbxassetid://YOUR_ANIM_ID",
	ReloadAnimationId = "rbxassetid://YOUR_ANIM_ID",
}

-- Predefined gun configurations
GunConfig.Configs = {
	-- Assault Rifle
	["AssaultRifle"] = {
		Damage = 25,
		HeadshotMultiplier = 1.8,
		Range = 600,
		FireRate = 0.08,
		MagazineSize = 30,
		MaxAmmo = 150,
		ReloadTime = 2.2,
		RecoilX = 0.4,
		RecoilY = 0.8,
		Automatic = true,
	},
	
	-- Pistol
	["Pistol"] = {
		Damage = 20,
		HeadshotMultiplier = 2.2,
		Range = 300,
		FireRate = 0.15,
		MagazineSize = 12,
		MaxAmmo = 60,
		ReloadTime = 1.5,
		RecoilX = 0.3,
		RecoilY = 1.2,
		Automatic = false,
	},
	
	-- Sniper Rifle
	["SniperRifle"] = {
		Damage = 80,
		HeadshotMultiplier = 3.0,
		Range = 1500,
		FireRate = 1.0,
		MagazineSize = 5,
		MaxAmmo = 25,
		ReloadTime = 3.0,
		RecoilX = 0.8,
		RecoilY = 3.0,
		Automatic = false,
	},
	
	-- Submachine Gun (SMG)
	["SMG"] = {
		Damage = 15,
		HeadshotMultiplier = 1.5,
		Range = 250,
		FireRate = 0.06,
		MagazineSize = 25,
		MaxAmmo = 125,
		ReloadTime = 1.8,
		RecoilX = 0.6,
		RecoilY = 0.6,
		Automatic = true,
	},
	
	-- Shotgun
	["Shotgun"] = {
		Damage = 12, -- Per pellet
		HeadshotMultiplier = 1.5,
		Range = 100,
		FireRate = 0.8,
		MagazineSize = 6,
		MaxAmmo = 30,
		ReloadTime = 0.5, -- Per shell
		RecoilX = 1.0,
		RecoilY = 2.5,
		Automatic = false,
		PelletCount = 8, -- Shotgun specific
		Spread = 5, -- Shotgun specific
	},
}

-- Get gun configuration by name, merging with default values
function GunConfig.GetConfig(gunType)
	local config = GunConfig.Configs[gunType]
	if not config then
		warn("Gun type '" .. tostring(gunType) .. "' not found. Using default config.")
		return GunConfig.Default
	end
	
	-- Merge config with default values
	local mergedConfig = {}
	for key, value in pairs(GunConfig.Default) do
		mergedConfig[key] = value
	end
	for key, value in pairs(config) do
		mergedConfig[key] = value
	end
	
	return mergedConfig
end

-- Create a custom gun configuration
function GunConfig.CreateCustomConfig(baseType, customProperties)
	local baseConfig = GunConfig.GetConfig(baseType)
	
	-- Merge custom properties
	for key, value in pairs(customProperties) do
		baseConfig[key] = value
	end
	
	return baseConfig
end

return GunConfig
