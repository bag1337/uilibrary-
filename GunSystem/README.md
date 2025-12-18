# Roblox Gun System

A comprehensive, production-ready gun system for Roblox games featuring client-side prediction, server-side validation, customizable weapons, and anti-cheat measures.

## Features

- **Multiple Gun Types**: Assault Rifle, Pistol, Sniper Rifle, SMG, Shotgun (easily extendable)
- **Client-Side Prediction**: Smooth, responsive shooting experience
- **Server-Side Validation**: Prevents cheating and exploits
- **Customizable Configurations**: Easy-to-modify gun stats and properties
- **Realistic Mechanics**:
  - Recoil system with recovery
  - Reload mechanics
  - Headshot multipliers
  - Magazine and reserve ammo system
  - Fire rate control (semi-automatic & automatic)
- **Visual Effects**:
  - Muzzle flash
  - Bullet trails
  - Hit markers
  - Blood splatter particles
- **Ammo UI**: Clean, modern ammo counter display
- **Anti-Cheat**: Server validates all shots, fire rate, and ammo counts
- **Modular Architecture**: Easy to extend and customize

## Installation

### Step 1: Setup Folder Structure

1. Open Roblox Studio and your game
2. In **ReplicatedStorage**, create a folder named `GunSystem`
3. Inside the `GunSystem` folder, create all the ModuleScripts from the `src/` directory:
   - [`GunConfig.lua`](src/GunConfig.lua)
   - [`GunClient.lua`](src/GunClient.lua)
   - [`GunServer.lua`](src/GunServer.lua)
   - [`GunRemotes.lua`](src/GunRemotes.lua)

### Step 2: Initialize Server

1. In **ServerScriptService**, create a new **Script** (not LocalScript)
2. Copy the contents of [`ServerInit.lua`](src/ServerInit.lua) into this script
3. This initializes the gun system and sets up remote events

### Step 3: Create a Gun Tool

1. Follow the detailed guide in [`examples/GunToolSetup.md`](examples/GunToolSetup.md)
2. Quick version:
   - Create a **Tool** in ReplicatedStorage or StarterPack
   - Add a **Part** named "Handle" inside the Tool
   - Add a **LocalScript** inside the Tool
   - Copy the contents of [`ToolScript.lua`](src/ToolScript.lua) into the LocalScript
   - Set the `GUN_TYPE` variable in the LocalScript

### Step 4: Test

1. Click **Play** in Roblox Studio
2. Equip the gun from your inventory
3. Left-click to fire, press R to reload
4. Check the Output window for any errors

## File Structure

```
GunSystem/
├── src/
│   ├── GunConfig.lua        # Gun configurations and stats
│   ├── GunClient.lua        # Client-side gun handling
│   ├── GunServer.lua        # Server-side validation
│   ├── GunRemotes.lua       # Remote events setup
│   ├── ToolScript.lua       # Tool initialization script
│   └── ServerInit.lua       # Server initialization
├── examples/
│   └── GunToolSetup.md      # Detailed setup guide
└── README.md                # This file
```

## Usage

### Basic Controls

- **Left Click**: Fire weapon
- **R Key**: Reload weapon
- **Equip/Unequip**: Use Roblox's default tool system

### Creating Custom Guns

Edit [`GunConfig.lua`](src/GunConfig.lua) to add new gun types:

```lua
["MyCustomGun"] = {
    Damage = 35,
    HeadshotMultiplier = 2.0,
    Range = 700,
    FireRate = 0.1,
    MagazineSize = 25,
    MaxAmmo = 100,
    ReloadTime = 2.0,
    RecoilX = 0.6,
    RecoilY = 1.0,
    Automatic = true,
},
```

### Available Gun Types

- **AssaultRifle**: Balanced automatic rifle
- **Pistol**: Low damage, fast reload, semi-automatic
- **SniperRifle**: High damage, slow fire rate, long range
- **SMG**: Fast fire rate, low damage, close range
- **Shotgun**: High damage, spread pattern, close range

## Configuration Reference

### Gun Properties

| Property | Type | Description |
|----------|------|-------------|
| `Damage` | number | Base damage per shot |
| `HeadshotMultiplier` | number | Damage multiplier for headshots |
| `Range` | number | Maximum bullet range in studs |
| `FireRate` | number | Time between shots in seconds |
| `MagazineSize` | number | Bullets per magazine |
| `MaxAmmo` | number | Maximum total ammo (magazine + reserve) |
| `ReloadTime` | number | Time to reload in seconds |
| `RecoilX` | number | Horizontal recoil amount |
| `RecoilY` | number | Vertical recoil amount |
| `RecoilRecoverySpeed` | number | How fast recoil recovers |
| `Automatic` | boolean | True for automatic, false for semi-auto |
| `BurstCount` | number | Bullets per burst (1 for normal) |
| `BurstDelay` | number | Delay between burst shots |
| `MuzzleFlashColor` | Color3 | Color of muzzle flash |
| `BulletTrailColor` | Color3 | Color of bullet trail |
| `FireSound` | string | Sound asset ID for firing |
| `ReloadSound` | string | Sound asset ID for reloading |

### Shotgun-Specific Properties

| Property | Type | Description |
|----------|------|-------------|
| `PelletCount` | number | Number of pellets per shot |
| `Spread` | number | Spread angle in degrees |

## API Reference

### GunConfig

```lua
local GunConfig = require(ReplicatedStorage.GunSystem.GunConfig)

-- Get gun configuration
local config = GunConfig.GetConfig("AssaultRifle")

-- Create custom configuration
local customConfig = GunConfig.CreateCustomConfig("Pistol", {
    Damage = 30,
    FireRate = 0.1
})
```

### GunClient

```lua
local GunClient = require(ReplicatedStorage.GunSystem.GunClient)

-- Create gun client instance
local gunClient = GunClient.new(tool, "AssaultRifle")

-- Methods
gunClient:Fire()              -- Fire the gun
gunClient:Reload()            -- Reload the gun
gunClient:UpdateAmmoUI()      -- Update ammo display
gunClient:Destroy()           -- Cleanup
```

### GunServer

```lua
local GunServer = require(ReplicatedStorage.GunSystem.GunServer)

-- Initialize player data
GunServer.InitializePlayer(player, "AssaultRifle")

-- Create gun server instance
local gunServer = GunServer.new(player, "AssaultRifle")

-- Methods
gunServer:ProcessFire(targetPos)    -- Process fire request
gunServer:ProcessReload()           -- Process reload request
gunServer:GetAmmo()                 -- Get current ammo
gunServer:GiveAmmo(amount)          -- Give ammo to player
gunServer:ResetAmmo()               -- Reset ammo to full
```

### GunRemotes

```lua
local GunRemotes = require(ReplicatedStorage.GunSystem.GunRemotes)

-- Get remote events
local fireEvent = GunRemotes.GetRemoteEvent("FireGun")
local reloadEvent = GunRemotes.GetRemoteEvent("ReloadGun")
```

## Advanced Features

### Ammo Pickups

Example implementation in [`ServerInit.lua`](src/ServerInit.lua):

```lua
local function createAmmoPickup(position, ammoAmount)
    local ammoPart = Instance.new("Part")
    -- Setup part properties...
    
    ammoPart.Touched:Connect(function(otherPart)
        -- Give ammo to player
    end)
end
```

### Team Damage

The system automatically prevents team damage if teams are enabled. Modify the team check in [`GunServer.lua`](src/GunServer.lua):

```lua
if self.Player.Team and hitPlayer.Team and self.Player.Team == hitPlayer.Team then
    return false -- No team damage
end
```

### Kill Feed System

Hook into the hit confirmation event on the client:

```lua
local hitEvent = GunRemotes.GetRemoteEvent("HitConfirm")
hitEvent.OnClientEvent:Connect(function(hitPlayer, damage, isHeadshot)
    -- Display kill feed message
end)
```

## Anti-Cheat Features

The system includes several anti-cheat measures:

1. **Fire Rate Validation**: Server checks time between shots
2. **Ammo Validation**: Server tracks ammo count independently
3. **Reload Validation**: Server validates reload timing
4. **Raycast Verification**: Server performs its own raycasts
5. **Range Checking**: Shots beyond gun range are ignored

## Troubleshooting

### Common Issues

**Gun doesn't appear in inventory**
- Check that the Tool is in StarterPack or given to the player via script
- Verify the Tool has RequiresHandle set to true

**Shots don't register**
- Check Output window for errors
- Verify ServerInit.lua is running
- Check that GunRemotes initialized properly
- Ensure target has a Humanoid

**Ammo UI doesn't show**
- Verify GunClient module exists in ReplicatedStorage
- Check for errors in Output window
- Ensure the LocalScript is running

**High ping/lag issues**
- Gun system uses client-side prediction for smooth gameplay
- Server validates all actions to prevent cheating
- Consider reducing visual effect complexity for lower-end devices

### Debug Mode

Add print statements in the code to debug:

```lua
-- In GunClient.lua Fire function
print("[Debug] Firing gun, ammo:", self.CurrentAmmo)

-- In GunServer.lua ProcessFire function
print("[Debug] Server processing fire from:", self.Player.Name)
```

## Performance Considerations

- Visual effects (muzzle flash, trails) are lightweight and clean up automatically
- Raycasts are optimized with proper filtering
- UI updates only when ammo changes
- Remote events are used efficiently to minimize network traffic

## Customization Examples

### Creating a Burst-Fire Rifle

```lua
["BurstRifle"] = {
    Damage = 25,
    Range = 500,
    FireRate = 0.08,
    BurstCount = 3,
    BurstDelay = 0.08,
    Automatic = false, -- Requires click per burst
    -- ... other properties
},
```

### Creating a High-Damage Revolver

```lua
["Revolver"] = {
    Damage = 50,
    HeadshotMultiplier = 3.0,
    Range = 400,
    FireRate = 0.5,
    MagazineSize = 6,
    MaxAmmo = 30,
    ReloadTime = 2.5,
    Automatic = false,
    -- ... other properties
},
```

## Contributing

Contributions are welcome! Areas for improvement:

- Additional gun types
- More visual effects
- Animation system integration
- Weapon attachment system
- Inventory management
- Kill tracking and statistics
- Multiplayer synchronization improvements

## Credits

Created by the Roblox Gun System Team

## License

This gun system is provided as-is for use in Roblox games. Feel free to modify and extend it for your projects.

## Support

For issues, questions, or suggestions:
1. Check the troubleshooting section
2. Review the example setup guide
3. Check the Roblox DevForum for similar issues
4. Submit an issue on the repository

## Changelog

### Version 1.0.0
- Initial release
- Core gun system with client-server architecture
- 5 pre-configured gun types
- Ammo system with UI
- Recoil system
- Visual effects (muzzle flash, trails, hit markers)
- Anti-cheat measures
- Comprehensive documentation

---

**Happy Shooting!** 🎯
