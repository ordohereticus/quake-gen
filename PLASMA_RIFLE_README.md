# Plasma Rifle - Custom Weapon for Quake 1

## Overview

The **Plasma Rifle** is a custom energy weapon added to the Quake 1 map generator. It fires blue plasma projectiles that deal both direct hit and splash damage, filling a niche between the rapid-fire weapons and heavy artillery.

## Weapon Statistics

| Property | Value |
|----------|-------|
| **Damage** | 30-40 per direct hit |
| **Splash Damage** | 15 (80 unit radius) |
| **Ammo Type** | Cells |
| **Ammo Per Shot** | 2 cells |
| **Fire Rate** | 0.2 seconds |
| **Projectile Speed** | 900 units/second |
| **Effective Range** | Medium to long |

## Design Philosophy

The Plasma Rifle is designed to:
- Fill the gap between the Super Nailgun and Rocket Launcher
- Provide a precision energy weapon with area effect
- Use existing cell ammunition (no new resource system)
- Offer tactical flexibility with splash damage
- Be visually distinct with blue plasma effects

## Implementation Status

### ✅ Completed
- QuakeC weapon code (`quakec/plasma_rifle.qc`)
- Map generator integration (spawns in arena room)
- Entity definition added to `entities.txt`
- Automatic cell ammo placement near weapon
- Complete documentation

### ⚠️ Requires Full QuakeC Mod
The weapon is **functional as a map entity** but requires a full QuakeC mod compilation to be playable. Without the mod:
- The `weapon_plasma` entity will appear in maps
- Quake will show a warning about unknown entity
- The weapon won't be pickable without QuakeC integration

## Map Integration

### Automatic Placement
The map generator (`mapgen2.py`) automatically places the Plasma Rifle:
- **Location**: Center of the large arena room (room #2)
- **Height**: 24 units above floor (standard pickup height)
- **Ammo**: Two cell pickups spawn 96 units on either side
- **Visibility**: Placed in high-traffic combat area

### Manual Placement
To manually add to existing maps, add this entity:
```
{
"classname" "weapon_plasma"
"origin" "X Y 24"
}
```

Replace X Y with desired coordinates. Add nearby cell ammo:
```
{
"classname" "item_cells"
"origin" "X Y 24"
}
```

## QuakeC Integration Guide

### Prerequisites
1. Quake 1 source code (id Software's QuakeC 1.06 or Quake Rerelease)
2. QuakeC compiler (`qcc` or `fteqcc`)
3. Access to `progs` source directory
4. Basic understanding of QuakeC programming

### Step 1: Add Source File
Copy `quakec/plasma_rifle.qc` to your QuakeC source directory:
```bash
cp quakec/plasma_rifle.qc /path/to/quake/quakec/
```

### Step 2: Update progs.src
Add plasma_rifle.qc to your `progs.src` compilation list:
```
progs.dat
defs.qc
subs.qc
fight.qc
ai.qc
combat.qc
items.qc
weapons.qc
world.qc
client.qc
player.qc
triggers.qc
misc.qc
plasma_rifle.qc    // Add this line
```

### Step 3: Modify Core Files

#### defs.qc
Add the weapon constant:
```c
// Weapon bit flags
float IT_AXE = 4096;
float IT_LIGHTNING = 1;
float IT_PLASMA = 8192;  // Add this line
```

#### weapons.qc
Add weapon selection logic:
```c
float() W_BestWeapon =
{
    // ... existing code ...

    if (self.items & IT_PLASMA && self.ammo_cells >= 2)
        return IT_PLASMA;

    // ... rest of function ...
};
```

#### client.qc
Add to weapon switching:
```c
void() W_SetCurrentAmmo =
{
    // ... existing weapons ...

    else if (self.weapon == IT_PLASMA)
    {
        self.currentammo = self.ammo_cells;
        self.weaponmodel = "progs/v_plasma.mdl";
        self.weaponframe = 0;
    }
};
```

#### world.qc
Add precache calls:
```c
void() worldspawn =
{
    // ... existing precache calls ...

    precache_sound("weapons/plasma_fire.wav");
    precache_sound("weapons/plasma_hit.wav");
    precache_model("progs/v_plasma.mdl");
    precache_model("progs/g_plasma.mdl");
    precache_model("progs/plasma.mdl");

    // ... rest of function ...
};
```

### Step 4: Create Placeholder Models (Testing)
For testing without custom models, the code uses:
- `progs/spike.mdl` for projectile (blue-colored)
- `progs/g_shot.mdl` for ground pickup
- Standard sound effects

### Step 5: Compile
```bash
cd /path/to/quake/quakec/
qcc
# or
fteqcc
```

This creates `progs.dat` which you copy to your Quake `id1` directory.

### Step 6: Test
1. Generate a map with the plasma rifle:
   ```bash
   python3 mapgen2.py --output test_plasma.map
   ```

2. Compile the map:
   ```bash
   qbsp test_plasma.map
   light test_plasma.bsp
   vis test_plasma.bsp
   ```

3. Run Quake and load your map:
   ```
   quake -game yourgame +map test_plasma
   ```

## Creating Custom Models & Sounds

### Required Assets

#### Models
1. **v_plasma.mdl** - First-person view model
   - Similar to v_rock.mdl or v_light.mdl
   - Should show weapon in player's hands
   - Dimensions: ~16x16x16 units

2. **g_plasma.mdl** - Ground pickup model
   - Rotating weapon on ground
   - Similar to g_rock.mdl
   - Dimensions: ~24x24x32 units

3. **w_plasma.mdl** - World model (on player's back)
   - Scaled down version of g_plasma
   - Dimensions: ~8x8x16 units

4. **plasma.mdl** - Projectile model
   - Small sphere or energy ball
   - Dimensions: ~4x4x4 units
   - Should be animated (spinning/pulsing)

#### Sounds
1. **weapons/plasma_fire.wav** - Firing sound
   - 11025 Hz, 8-bit, mono
   - ~0.5 seconds duration
   - Electric/energy weapon sound

2. **weapons/plasma_hit.wav** - Impact sound
   - 11025 Hz, 8-bit, mono
   - ~0.3 seconds duration
   - Electrical discharge/explosion

3. **items/plasma_pickup.wav** - Pickup sound (optional)
   - 11025 Hz, 8-bit, mono
   - ~0.5 seconds duration

### Tools for Creating Assets
- **Models**: Blender with Quake MDL export plugin, QuArK, Misfit Model 3D
- **Sounds**: Audacity, sfxr, ChipTone
- **Textures**: GIMP, Paint.NET, Aseprite

## Testing Without Full Integration

### Quick Test Method
1. Use vanilla Quake with modified map
2. Change `weapon_plasma` to `weapon_lightning` temporarily
3. Verify entity placement and positioning
4. Switch back to `weapon_plasma` when ready for full mod

### Debug Console Commands
```
map test_plasma          // Load your test map
impulse 9                // Give all weapons (won't include plasma without mod)
give h 999               // Health
give c 999               // Cells for testing
notarget                 // Disable enemy AI
god                      // Invincibility for testing
```

## Balance Considerations

### Strengths
- Good damage per shot (30-40)
- Splash damage for groups
- Fast projectile speed (harder to dodge)
- Uses common ammo type (cells)

### Weaknesses
- Higher ammo consumption (2 cells/shot vs 1 for lightning)
- Slower than lightning gun
- Less damage than rockets
- Can damage self with splash

### Recommended Ammo Placement
- 3-5 cell pickups per plasma rifle
- Place cells near combat arenas
- Balance with other cell weapons (lightning gun)

## Map Generation Usage

### Generate Map with Plasma Rifle
```bash
# Default (includes plasma rifle in arena)
python3 mapgen2.py --output my_plasma_map.map

# With different themes
python3 mapgen2.py --theme tech --output tech_plasma.map
python3 mapgen2.py --theme metal --output metal_plasma.map

# Different difficulties (affects monster count, plasma placement unchanged)
python3 mapgen2.py --difficulty hard --output hard_plasma.map
```

### Verify Placement
```bash
# Check if weapon_plasma entity exists
grep -A 3 "weapon_plasma" my_plasma_map.map
```

Expected output:
```
{
"classname" "weapon_plasma"
"origin" "2048 2304 24"
}
```

## Troubleshooting

### Issue: "Unknown entity: weapon_plasma"
**Solution**: The QuakeC mod isn't loaded. Either:
1. Compile and install the QuakeC mod (see Integration Guide)
2. Remove weapon_plasma from map (temporary workaround)

### Issue: Weapon pickup appears but can't be picked up
**Solution**:
1. Verify `progs.dat` is in correct directory
2. Check that all QuakeC integration steps were completed
3. Ensure `weapon_touch` function is properly registered

### Issue: Weapon fires but crashes game
**Solution**:
1. Missing precache calls - add all models/sounds to `worldspawn()`
2. Null pointer in projectile code - verify entity initialization
3. Check console for error messages

### Issue: No ammo for weapon
**Solution**:
1. Weapon uses cells - pick up `item_cells`
2. Map generator places cells near plasma rifle
3. Use console: `give c 100` for testing

### Issue: Projectile invisible
**Solution**:
1. Missing model precache
2. Model path incorrect
3. Use placeholder: code defaults to `progs/spike.mdl`

## Advanced Customization

### Modify Weapon Stats
Edit `quakec/plasma_rifle.qc`:

```c
// Increase damage
float PLASMA_DAMAGE = 50;  // Was 30

// Faster fire rate
float PLASMA_REFIRE_TIME = 0.1;  // Was 0.2

// Larger splash radius
float PLASMA_SPLASH_RADIUS = 120;  // Was 80
```

### Change Ammo Type
To use rockets instead of cells:

```c
// In W_FirePlasma()
if (self.currentammo < PLASMA_AMMO_COST)
    // Change to:
if (self.ammo_rockets < PLASMA_AMMO_COST)

// Update currentammo
self.ammo_rockets = self.ammo_rockets - PLASMA_AMMO_COST;
```

### Add Visual Effects
```c
// In PlasmaExplode()
// Add sprite explosion
WriteByte (MSG_BROADCAST, SVC_TEMPENTITY);
WriteByte (MSG_BROADCAST, TE_TAREXPLOSION);  // Spawn tarball explosion
WriteCoord (MSG_BROADCAST, self.origin_x);
WriteCoord (MSG_BROADCAST, self.origin_y);
WriteCoord (MSG_BROADCAST, self.origin_z);
```

### Alternative Projectile Behavior
```c
// Make projectile bounce
void() plasma_touch =
{
    if (other == self.owner)
        return;

    // Bounce instead of explode
    self.velocity = self.velocity * -0.5;
    sound (self, CHAN_WEAPON, "weapons/bounce.wav", 1, ATTN_NORM);
};
```

## Multiplayer Considerations

### Deathmatch Balance
- Place 1 plasma rifle per large map
- Limit to 2 rifles on huge maps (DM6+)
- Place in contested areas for map control
- Ensure adequate cell ammo for multiple players

### Cooperative Balance
- 1 rifle per 2 players recommended
- More cell ammo needed than deathmatch
- Place in early/mid game sections
- Balance with monster difficulty

## Future Enhancements

### Potential Additions
1. **Alternate Fire Mode**: Charged shot using 10 cells
2. **Heat Mechanic**: Weapon overheats after 10 shots
3. **Upgrade Path**: Find plasma cores to boost damage
4. **Visual Trails**: Add particle system for projectiles
5. **Model Variants**: Different skins for themes (tech/medieval)

### Compatibility
- Works with Quake Rerelease (QuakeC 1.06+)
- Compatible with most Quake engines (DarkPlaces, QuakeSpasm, etc.)
- Map format: Standard Quake 1 MAP format
- No BSP2 or engine extensions required

## Credits & License

- **Implementation**: Created for quake-gen map generator
- **QuakeC Code**: Based on id Software's Quake 1 source
- **License**: Public domain / Use freely
- **Map Generator**: quake-gen by AI

## Resources

### QuakeC Documentation
- [QuakeC Manual](https://www.gamers.org/dEngine/quake/QuakeC/QuakeC-Manual.html)
- [Inside3D QuakeC Tutorials](http://www.inside3d.com)
- [Quake Wiki - QuakeC](https://quakewiki.org/wiki/QuakeC)

### Quake Modding Tools
- **Compilers**: qcc, fteqcc, gmqcc
- **Editors**: Trenchbroom, Radiant, QuArK
- **Model Tools**: Blender, Noesis, MDL viewer
- **Sound Tools**: Audacity, sfxr

### Community
- [func_msgboard](https://www.celephais.net/board/forum.php)
- [Quake Mapping Discord](https://discord.gg/quakemapping)
- [QuakeOne Forums](https://www.quakeone.com/forums/)

## Version History

**v1.0** (Current)
- Initial implementation
- Basic plasma projectile
- Map generator integration
- Complete documentation

**Planned Updates**
- Custom 3D models
- Unique sound effects
- Alternate fire mode
- Balance tweaks based on playtesting

---

**Ready to add a plasma rifle to your Quake maps! 🔫⚡**

For questions or issues, check the troubleshooting section or consult the QuakeC documentation.
