--[[
	GunClient.lua
	Client-side gun handler
	Author: Roblox Gun System
	
	This script handles all client-side gun functionality including:
	- Input handling
	- Visual effects
	- Sound effects
	- Camera recoil
	- UI updates
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local GunConfig = require(script.Parent.GunConfig)

local GunClient = {}
GunClient.__index = GunClient

-- Constructor
function GunClient.new(tool, gunType)
	local self = setmetatable({}, GunClient)
	
	self.Tool = tool
	self.GunType = gunType or "AssaultRifle"
	self.Config = GunConfig.GetConfig(self.GunType)
	
	-- State
	self.CurrentAmmo = self.Config.MagazineSize
	self.ReserveAmmo = self.Config.MaxAmmo - self.Config.MagazineSize
	self.IsReloading = false
	self.CanFire = true
	self.IsEquipped = false
	self.MouseDown = false
	
	-- Recoil tracking
	self.RecoilOffset = Vector2.new(0, 0)
	self.TargetRecoil = Vector2.new(0, 0)
	
	-- References
	self.Player = Players.LocalPlayer
	self.Character = self.Player.Character or self.Player.CharacterAdded:Wait()
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.Camera = workspace.CurrentCamera
	
	-- Remote events (should be created on server)
	self.RemoteEvent = ReplicatedStorage:WaitForChild("GunRemotes"):WaitForChild("FireGun")
	self.ReloadEvent = ReplicatedStorage:WaitForChild("GunRemotes"):WaitForChild("ReloadGun")
	self.HitEvent = ReplicatedStorage:WaitForChild("GunRemotes"):WaitForChild("HitConfirm")
	
	-- UI
	self:CreateAmmoUI()
	
	-- Setup connections
	self:SetupConnections()
	
	return self
end

-- Create ammo display UI
function GunClient:CreateAmmoUI()
	local playerGui = self.Player:WaitForChild("PlayerGui")
	
	-- Check if UI already exists
	local existingUI = playerGui:FindFirstChild("AmmoDisplay")
	if existingUI then
		self.AmmoUI = existingUI
		return
	end
	
	-- Create new UI
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AmmoDisplay"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui
	
	local frame = Instance.new("Frame")
	frame.Name = "AmmoFrame"
	frame.Size = UDim2.new(0, 200, 0, 80)
	frame.Position = UDim2.new(1, -220, 1, -100)
	frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	frame.BackgroundTransparency = 0.3
	frame.BorderSizePixel = 0
	frame.Parent = screenGui
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame
	
	local currentAmmoLabel = Instance.new("TextLabel")
	currentAmmoLabel.Name = "CurrentAmmo"
	currentAmmoLabel.Size = UDim2.new(0.5, 0, 1, 0)
	currentAmmoLabel.Position = UDim2.new(0, 0, 0, 0)
	currentAmmoLabel.BackgroundTransparency = 1
	currentAmmoLabel.Text = tostring(self.CurrentAmmo)
	currentAmmoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	currentAmmoLabel.TextScaled = true
	currentAmmoLabel.Font = Enum.Font.GothamBold
	currentAmmoLabel.Parent = frame
	
	local separator = Instance.new("TextLabel")
	separator.Name = "Separator"
	separator.Size = UDim2.new(0, 20, 1, 0)
	separator.Position = UDim2.new(0.5, -10, 0, 0)
	separator.BackgroundTransparency = 1
	separator.Text = "/"
	separator.TextColor3 = Color3.fromRGB(200, 200, 200)
	separator.TextScaled = true
	separator.Font = Enum.Font.Gotham
	separator.Parent = frame
	
	local reserveAmmoLabel = Instance.new("TextLabel")
	reserveAmmoLabel.Name = "ReserveAmmo"
	reserveAmmoLabel.Size = UDim2.new(0.5, 0, 1, 0)
	reserveAmmoLabel.Position = UDim2.new(0.5, 0, 0, 0)
	reserveAmmoLabel.BackgroundTransparency = 1
	reserveAmmoLabel.Text = tostring(self.ReserveAmmo)
	reserveAmmoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	reserveAmmoLabel.TextScaled = true
	reserveAmmoLabel.Font = Enum.Font.Gotham
	reserveAmmoLabel.Parent = frame
	
	self.AmmoUI = screenGui
end

-- Update ammo display
function GunClient:UpdateAmmoUI()
	if not self.AmmoUI then return end
	
	local frame = self.AmmoUI:FindFirstChild("AmmoFrame")
	if not frame then return end
	
	local currentAmmoLabel = frame:FindFirstChild("CurrentAmmo")
	local reserveAmmoLabel = frame:FindFirstChild("ReserveAmmo")
	
	if currentAmmoLabel then
		currentAmmoLabel.Text = tostring(self.CurrentAmmo)
	end
	if reserveAmmoLabel then
		reserveAmmoLabel.Text = tostring(self.ReserveAmmo)
	end
end

-- Setup input and tool connections
function GunClient:SetupConnections()
	-- Tool equipped
	self.Tool.Equipped:Connect(function()
		self:OnEquipped()
	end)
	
	-- Tool unequipped
	self.Tool.Unequipped:Connect(function()
		self:OnUnequipped()
	end)
	
	-- Mouse input
	self.Tool.Activated:Connect(function()
		self:OnMouseDown()
	end)
	
	self.Tool.Deactivated:Connect(function()
		self:OnMouseUp()
	end)
	
	-- Reload input
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if not self.IsEquipped then return end
		
		if input.KeyCode == Enum.KeyCode.R then
			self:Reload()
		end
	end)
	
	-- Recoil update
	RunService.RenderStepped:Connect(function(deltaTime)
		self:UpdateRecoil(deltaTime)
	end)
end

-- When tool is equipped
function GunClient:OnEquipped()
	self.IsEquipped = true
	if self.AmmoUI then
		self.AmmoUI.Enabled = true
	end
	self:UpdateAmmoUI()
end

-- When tool is unequipped
function GunClient:OnUnequipped()
	self.IsEquipped = false
	self.MouseDown = false
	if self.AmmoUI then
		self.AmmoUI.Enabled = false
	end
end

-- Mouse down event
function GunClient:OnMouseDown()
	self.MouseDown = true
	
	if self.Config.Automatic then
		-- Automatic fire
		while self.MouseDown and self.IsEquipped do
			self:Fire()
			task.wait(self.Config.FireRate)
		end
	else
		-- Semi-automatic fire
		self:Fire()
	end
end

-- Mouse up event
function GunClient:OnMouseUp()
	self.MouseDown = false
end

-- Fire the gun
function GunClient:Fire()
	if not self.CanFire then return end
	if self.IsReloading then return end
	if self.CurrentAmmo <= 0 then
		-- Play empty click sound
		self:Reload()
		return
	end
	
	self.CanFire = false
	self.CurrentAmmo = self.CurrentAmmo - 1
	self:UpdateAmmoUI()
	
	-- Get target position
	local mouse = self.Player:GetMouse()
	local targetPos = mouse.Hit.Position
	
	-- Apply recoil
	self:ApplyRecoil()
	
	-- Visual effects
	self:CreateMuzzleFlash()
	self:CreateBulletTrail(targetPos)
	
	-- Play fire sound
	self:PlaySound(self.Config.FireSound)
	
	-- Send to server for validation
	self.RemoteEvent:FireServer(targetPos)
	
	-- Reset fire cooldown
	task.wait(self.Config.FireRate)
	self.CanFire = true
end

-- Reload the gun
function GunClient:Reload()
	if self.IsReloading then return end
	if self.CurrentAmmo >= self.Config.MagazineSize then return end
	if self.ReserveAmmo <= 0 then return end
	
	self.IsReloading = true
	
	-- Play reload sound
	self:PlaySound(self.Config.ReloadSound)
	
	-- Wait for reload time
	task.wait(self.Config.ReloadTime)
	
	-- Calculate ammo to reload
	local ammoNeeded = self.Config.MagazineSize - self.CurrentAmmo
	local ammoToReload = math.min(ammoNeeded, self.ReserveAmmo)
	
	self.CurrentAmmo = self.CurrentAmmo + ammoToReload
	self.ReserveAmmo = self.ReserveAmmo - ammoToReload
	
	self.IsReloading = false
	self:UpdateAmmoUI()
	
	-- Notify server
	self.ReloadEvent:FireServer(self.CurrentAmmo, self.ReserveAmmo)
end

-- Apply camera recoil
function GunClient:ApplyRecoil()
	local recoilX = (math.random() - 0.5) * self.Config.RecoilX * 2
	local recoilY = self.Config.RecoilY
	
	self.TargetRecoil = self.TargetRecoil + Vector2.new(recoilX, recoilY)
end

-- Update recoil over time
function GunClient:UpdateRecoil(deltaTime)
	if not self.IsEquipped then return end
	
	-- Lerp towards target recoil
	self.RecoilOffset = self.RecoilOffset:Lerp(self.TargetRecoil, deltaTime * 10)
	
	-- Apply recoil to camera
	local humanoidRootPart = self.Character:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart then
		self.Camera.CFrame = self.Camera.CFrame * CFrame.Angles(
			math.rad(-self.RecoilOffset.Y * 0.5),
			math.rad(-self.RecoilOffset.X * 0.5),
			0
		)
	end
	
	-- Recover recoil
	self.TargetRecoil = self.TargetRecoil:Lerp(Vector2.new(0, 0), deltaTime * self.Config.RecoilRecoverySpeed)
end

-- Create muzzle flash effect
function GunClient:CreateMuzzleFlash()
	local handle = self.Tool:FindFirstChild("Handle")
	if not handle then return end
	
	local light = Instance.new("PointLight")
	light.Brightness = 5
	light.Color = self.Config.MuzzleFlashColor
	light.Range = 10
	light.Parent = handle
	
	task.delay(0.05, function()
		light:Destroy()
	end)
end

-- Create bullet trail effect
function GunClient:CreateBulletTrail(targetPos)
	local handle = self.Tool:FindFirstChild("Handle")
	if not handle then return end
	
	local attachment0 = Instance.new("Attachment")
	attachment0.Parent = handle
	
	local attachment1 = Instance.new("Attachment")
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(0.1, 0.1, 0.1)
	part.Position = targetPos
	part.Parent = workspace
	attachment1.Parent = part
	
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment0
	beam.Attachment1 = attachment1
	beam.Color = ColorSequence.new(self.Config.BulletTrailColor)
	beam.FaceCamera = true
	beam.Width0 = 0.1
	beam.Width1 = 0.1
	beam.Transparency = NumberSequence.new(0.5)
	beam.Parent = handle
	
	task.delay(0.1, function()
		beam:Destroy()
		attachment0:Destroy()
		attachment1:Destroy()
		part:Destroy()
	end)
end

-- Play sound
function GunClient:PlaySound(soundId)
	if not soundId or soundId == "" then return end
	
	local handle = self.Tool:FindFirstChild("Handle")
	if not handle then return end
	
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = 0.5
	sound.Parent = handle
	sound:Play()
	
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
end

-- Cleanup
function GunClient:Destroy()
	if self.AmmoUI then
		self.AmmoUI:Destroy()
	end
	
	-- Disconnect all connections
	for _, connection in pairs(self.Connections or {}) do
		connection:Disconnect()
	end
end

return GunClient
