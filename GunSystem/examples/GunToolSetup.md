# Gun Tool Setup Guide

This guide will walk you through creating a gun tool in Roblox Studio using the Gun System.

## Prerequisites

Make sure you have completed the installation steps in the main README.

## Creating a Gun Tool

### Step 1: Create the Tool Structure

1. In Roblox Studio, go to **ReplicatedStorage** or **StarterPack**
2. Insert a new **Tool** object (Right-click → Insert Object → Tool)
3. Name it appropriately (e.g., "AssaultRifle", "Pistol", etc.)

### Step 2: Add the Handle

1. Inside the Tool, create a **Part** named "Handle"
2. Customize the Handle's appearance:
   - Resize it to look like a gun
   - Change the color/material
   - Add meshes or textures if desired
3. The Handle is what the player will hold

### Step 3: Add the LocalScript

1. Inside the Tool, insert a **LocalScript**
2. Copy the code from [`ToolScript.lua`](../src/ToolScript.lua)
3. Change the `GUN_TYPE` variable to match your desired gun configuration:
   ```lua
   local GUN_TYPE = "AssaultRifle" -- or "Pistol", "SniperRifle", "SMG", "Shotgun"
   ```

### Step 4: Configure Tool Properties

Select the Tool and configure these properties in the Properties panel:

- **CanBeDropped**: true/false (whether players can drop the gun)
- **RequiresHandle**: true (important!)
- **ToolTip**: A description of the gun (e.g., "Assault Rifle - Press R to reload")

## Example Tool Configurations

### Assault Rifle Example

```
Tool: AssaultRifle
├─ Handle (Part)
│  ├─ Size: (0.5, 0.5, 2)
│  ├─ Color: Dark Gray
│  └─ Material: Metal
└─ LocalScript
   └─ GUN_TYPE = "AssaultRifle"
```

### Pistol Example

```
Tool: Pistol
├─ Handle (Part)
│  ├─ Size: (0.3, 0.4, 1)
│  ├─ Color: Black
│  └─ Material: Metal
└─ LocalScript
   └─ GUN_TYPE = "Pistol"
```

### Sniper Rifle Example

```
Tool: SniperRifle
├─ Handle (Part)
│  ├─ Size: (0.4, 0.4, 3)
│  ├─ Color: Green
│  └─ Material: Metal
└─ LocalScript
   └─ GUN_TYPE = "SniperRifle"
```

## Advanced Customization

### Custom Gun Configuration

If you want to create a custom gun with specific stats, modify the [`GunConfig.lua`](../src/GunConfig.lua) file:

```lua
-- Add this to the Configs table in GunConfig.lua
["MyCustomGun"] = {
    Damage = 30,
    HeadshotMultiplier = 2.5,
    Range = 800,
    FireRate = 0.12,
    MagazineSize = 40,
    MaxAmmo = 200,
    ReloadTime = 2.5,
    RecoilX = 0.5,
    RecoilY = 1.2,
    Automatic = true,
},
```

Then use it in your tool:
```lua
local GUN_TYPE = "MyCustomGun"
```

### Adding Visual Models

For better-looking guns:

1. Import a gun mesh/model from the Roblox library or create your own
2. Place it inside the Tool (alongside Handle)
3. Weld the model parts to the Handle
4. The Handle should still be the primary part that the player grips

### Adding Sound Effects

Replace the default sound IDs in [`GunConfig.lua`](../src/GunConfig.lua):

```lua
FireSound = "rbxassetid://YOUR_FIRE_SOUND_ID",
ReloadSound = "rbxassetid://YOUR_RELOAD_SOUND_ID",
```

You can find sound assets in:
- Roblox Creator Marketplace
- Your own uploaded audio files
- Free sound effect websites (upload to Roblox first)

### Adding Animations

Replace the animation IDs in [`GunConfig.lua`](../src/GunConfig.lua):

```lua
EquipAnimationId = "rbxassetid://YOUR_EQUIP_ANIMATION_ID",
FireAnimationId = "rbxassetid://YOUR_FIRE_ANIMATION_ID",
ReloadAnimationId = "rbxassetid://YOUR_RELOAD_ANIMATION_ID",
```

## Testing Your Gun

1. Place the Tool in **StarterPack** (players spawn with it) or **ReplicatedStorage** (give it via script)
2. Click **Play** in Roblox Studio
3. The gun should appear in your inventory
4. Equip it and test:
   - Left-click to fire
   - Press R to reload
   - Check the ammo counter (bottom-right of screen)

## Troubleshooting

### Gun doesn't fire
- Check that the Tool has a Handle part
- Verify the LocalScript is inside the Tool
- Check the Output window for errors
- Ensure GunRemotes initialized properly (check Output)

### No ammo display
- Check that the GunSystem folder is in ReplicatedStorage
- Verify the GunClient module exists
- Look for errors in Output window

### Hits don't register
- Ensure ServerInit.lua is running in ServerScriptService
- Check that GunRemotes is initializing on the server
- Verify RemoteEvents exist in ReplicatedStorage/GunRemotes

### Shots go through players
- Check that the target has a Humanoid
- Verify the Character model structure is correct
- Check raycast range isn't too short

## Next Steps

- Customize gun stats in GunConfig.lua
- Add custom models and animations
- Create ammo pickups (see ServerInit.lua example)
- Add kill feed system
- Implement team system
- Add weapon switching system
