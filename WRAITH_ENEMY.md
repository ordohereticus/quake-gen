# The Wraith - Custom Quake 1 Enemy

![Enemy Type: Mid-Tier Melee/Special]

## Overview

The **Wraith** is a spectral enemy designed to add tactical depth to Quake 1 combat encounters. It combines aggressive melee combat with defensive phase abilities and health-draining attacks, creating dynamic gameplay that rewards skillful play and punishes reckless aggression.

**Entity Classname:** `monster_wraith`

---

## Design Philosophy

### Goals
1. **Tactical Engagement:** Reward players who manage their damage output and positioning
2. **Visual Distinction:** Create a memorable enemy through spectral aesthetics
3. **Fair Counter-play:** All abilities have clear tells and can be outplayed
4. **Balance:** Fill the mid-tier gap between Ogres and Hell Knights

### Inspirations
- Classic gothic horror (spectral undead, chain-bound souls)
- Tactical combat games (ability cooldowns, status effects)
- Dark Souls' aggressive-yet-punishable enemy design

---

## Statistics

| Attribute | Value | Comparison |
|-----------|-------|------------|
| **Health** | 100 HP | = Ogre, < Hell Knight (250) |
| **Speed** | 350 u/s | 1.3x Knight speed |
| **Size** | 32×32×56 | Human-sized |
| **Melee Damage** | 15 + 5 DoT | Comparable to Knight (20) |
| **Soul Drain** | 10 damage/heal | Unique mechanic |
| **Alert Range** | 768 units | Higher than average (512) |

---

## Abilities & Behaviors

### 1. Spectral Slash (Primary Attack)

**Type:** Melee
**Range:** 100 units
**Cooldown:** 1.2 seconds

**Damage:**
- Instant: 15 HP
- Curse Debuff: 5 HP over 3 seconds (1.67 HP/s)

**Mechanics:**
- Standard melee swing with ghostly particle trail
- Applies "Curse" debuff that deals damage over time
- Multiple curses stack if hit repeatedly
- Purple damage indicators for cursed players

**Counter-play:**
- Backpedal while shooting to avoid curse stacking
- Use knockback weapons (shotgun, super shotgun) to maintain distance
- Curse expires after 3 seconds if you avoid further hits

---

### 2. Soul Drain (Secondary Attack)

**Type:** Channeled ranged attack
**Range:** 256 units
**Cooldown:** 8 seconds
**Channel Time:** 1 second

**Conditions:**
- Only uses when Wraith health < Player health
- Requires line of sight
- Interruptible by dealing damage during channel

**Effects:**
- Drains 10 HP from player
- Heals Wraith for 10 HP
- Visual: Particle stream from player to Wraith
- Audio: Vacuum-like inhale sound, player hears heartbeat

**Counter-play:**
- Rush the Wraith to interrupt the channel
- Break line of sight behind cover
- Kill quickly before it can heal
- Stay at full health to prevent usage

---

### 3. Phase Shift (Defensive Ability)

**Type:** Reactive defense
**Duration:** 3 seconds
**Cooldown:** 12 seconds after effect ends (15 seconds total)

**Trigger:**
- Activates when taking 30+ damage in a single hit
- Won't activate if on cooldown

**Effects:**
- Becomes 70% transparent (alpha = 0.3)
- Takes 50% reduced damage
- Can pass through players (no collision)
- Visual: Smoke particles, flickering appearance
- Audio: Ethereal "whoosh" sound

**Counter-play:**
- Use rapid-fire weapons (nailgun) to avoid triggering
- Don't use rockets/grenades while phase is off cooldown
- Wait out the 3 seconds, then burst it down
- Trap it in corners where phasing doesn't help

---

### 4. Combat Teleport (Mobility)

**Type:** Active movement
**Range:** 256 units toward enemy
**Cooldown:** 8 seconds

**Conditions:**
- Only uses when player is 512+ units away
- Requires clear path (no wall blocking)

**Effects:**
- Teleports 256 units closer to player
- Teleport effects at start and end positions
- Standard Quake teleport sounds
- Smoke particle effects

**Counter-play:**
- Stay in mid-range (256-512 units) to prevent teleports
- Use closed rooms where there's no space to teleport
- Expect teleport when fighting at long range

---

## AI Behavior

### State Machine

```
PATROL → ALERT → COMBAT ⇄ RETREAT → COMBAT
```

### 1. Patrol Mode
- Floats along waypoints at walking speed
- Emits quiet whispers periodically
- Alert radius: 768 units (larger than most enemies)
- Searches for players more actively than typical enemies

### 2. Alert Mode
**Distance > 512 units:**
- Teleports 256 units closer
- Continues until in combat range

**Distance 128-512 units:**
- Glides toward player at full speed (350 u/s)
- Faces player while moving

**Distance < 128 units:**
- Enters combat mode

### 3. Combat Mode
**Melee Range (< 100 units):**
- Spectral Slash attacks
- Circle strafes around player
- Dodges grenades/rockets by sidestepping

**Mid Range (100-256 units):**
- Closes distance
- May use Soul Drain if wounded

**Long Range (> 256 units):**
- Returns to alert mode behavior
- Teleports closer

### 4. Retreat Mode
**Trigger:** Health < 25% (25 HP)

**Behavior:**
- Teleports behind nearest cover
- Attempts Soul Drain to recover health
- Rejoins combat when health > 40% (40 HP)

---

## Encounter Design

### Best Uses

**1. Mixed Encounters** ⭐⭐⭐⭐⭐
```
Wraith + Grunts + Ogre
```
- Wraith pressures close range
- Grunts provide ranged fire
- Ogre denies cover with grenades
- Player must prioritize targets carefully

**2. Ambush Rooms** ⭐⭐⭐⭐
```
2-3 Wraiths in a confined space
```
- Curse damage stacks quickly
- Phase ability makes them hard to burst down
- Creates intense pressure

**3. Pursuit Enemy** ⭐⭐⭐⭐
```
Single Wraith in winding corridors
```
- Teleport makes it hard to escape
- Creates tension as player navigates
- Can phase through player to cut them off

**4. Boss Support** ⭐⭐⭐
```
Shambler + 2 Wraiths
```
- Wraiths distract player
- Shambler deals heavy damage
- Healing from Soul Drain extends fight

### Worst Uses

**❌ Open Arenas**
- Player can easily maintain optimal distance
- Wraith's mobility doesn't help
- Easy to kite and kill

**❌ Solo in Large Room**
- Too easy to avoid
- Phase ability wasted
- Doesn't present enough threat

**❌ Water Areas**
- Movement speed reduced
- Teleport less effective
- Breaks spectral theme

---

## Counter Strategies

### Weapon Effectiveness

| Weapon | Rating | Notes |
|--------|--------|-------|
| **Nailgun** | ⭐⭐⭐⭐⭐ | Perfect - steady DPS avoids phase trigger |
| **Super Nailgun** | ⭐⭐⭐⭐⭐ | Perfect - melts Wraiths |
| **Shotgun** | ⭐⭐⭐⭐ | Good - knockback maintains distance |
| **Super Shotgun** | ⭐⭐⭐ | Okay - triggers phase, but high DPS |
| **Rocket Launcher** | ⭐⭐ | Poor - triggers phase, Wraith dodges |
| **Grenade Launcher** | ⭐ | Very poor - slow projectiles, phase trigger |
| **Thunderbolt** | ⭐⭐⭐⭐ | Good - hitscan, continuous damage |

### Tactical Tips

1. **Don't Burst Too Hard**
   - Keep damage per hit under 30 to avoid phase
   - Use rapid-fire weapons over explosive

2. **Manage Curse Stacks**
   - Avoid trading blows in melee
   - Kite and shoot to avoid curse buildup

3. **Interrupt Soul Drain**
   - Rush when you see the channel start
   - Any damage interrupts the channel

4. **Use Cover**
   - Break line of sight to prevent Soul Drain
   - Force Wraith to come to you

5. **Kill Quickly**
   - Focus fire before it can heal
   - Don't let health drain extend fight

---

## Technical Implementation

### Map Integration

The Wraith is automatically integrated into the map generators:

**mapgen.py (Line 417):**
```python
'monsters': [
    # ... other monsters
    'monster_wraith',  # Available in all spawn modes
]
```

**mapgen2.py (Line 86):**
```python
'melee': ['monster_knight', 'monster_dog', 'monster_demon1', 'monster_wraith']
```

### Spawning

Use standard Quake entity format in .map files:

```
// entity N
{
"classname" "monster_wraith"
"origin" "X Y Z"
"angle" "0"  // 0=east, 90=north, 180=west, 270=south
}
```

### Spawn Modes

The Wraith appears in these procedural spawn modes:

- **minimal:** 50% chance single spawn
- **normal:** Mixed with other entities
- **ambush:** 2-3 Wraiths with 2.5x multiplier
- **horde:** 5-8 mixed with other melee enemies
- **boss:** 2-4 as tough enemy support

---

## QuakeC Implementation

### Required Files

**wraith.qc** (included in this repository)
- Complete AI implementation
- All ability systems
- Animation frames
- Sound hooks

### Required Assets

**Model:** `progs/wraith.mdl`
- Floating humanoid with tattered robes
- Translucent texture with glow
- Animation frames: float, attack, drain, phase, pain, death

**Sounds:**
- `wraith/idle.wav` - Whispers, chains
- `wraith/sight.wav` - Ghostly shriek
- `wraith/attack.wav` - Soul-rending scream
- `wraith/drain.wav` - Vacuum inhale
- `wraith/phase.wav` - Ethereal whoosh
- `wraith/pain.wav` - Hollow grunt
- `wraith/death.wav` - Dissipating wail

### Integration Steps

1. **Add wraith.qc to mod:**
   ```
   // In progs.src
   wraith.qc
   ```

2. **Call precache in worldspawn:**
   ```c
   // In world.qc
   precache_model("progs/wraith.mdl");
   // ... sounds
   ```

3. **Compile mod:**
   ```bash
   fteqcc -src progs.src
   ```

4. **Test in game:**
   ```
   map your_map
   developer 1
   impulse 9  // Check for yellow diamonds (errors)
   ```

---

## Balance Tuning

If the Wraith is too strong/weak, adjust these values in wraith.qc:

### Too Strong?
- **Reduce health:** Line 598: `self.health = 75;` (from 100)
- **Increase cooldowns:** Lines 595-597: Add +4 seconds to each
- **Reduce phase duration:** Line 103: `time + 2.0` (from 3.0)
- **Lower damage:** Line 285: `damage = 12;` (from 15)

### Too Weak?
- **Increase health:** Line 598: `self.health = 125;` (from 100)
- **Reduce cooldowns:** Lines 595-597: Subtract 2 seconds from each
- **Increase phase duration:** Line 103: `time + 4.0` (from 3.0)
- **Higher damage:** Line 285: `damage = 18;` (from 15)

### Difficulty Scaling

Implement skill-based variants:

```c
void() monster_wraith =
{
    // ... existing code

    // Skill-based health scaling
    if (skill == 0)  // Easy
        self.health = 75;
    else if (skill == 1)  // Normal
        self.health = 100;
    else if (skill == 2)  // Hard
        self.health = 125;
    else  // Nightmare
        self.health = 150;

    // ... rest of code
}
```

---

## Playtesting Notes

### What to Test

1. **Solo Combat**
   - Can player kill one Wraith with basic weapons?
   - Does curse damage feel fair?
   - Is phase ability triggering too often/rarely?

2. **Group Combat**
   - How does Wraith play with other enemies?
   - Are mixed encounters too hard?
   - Does Soul Drain make fights too long?

3. **Different Weapons**
   - Is there a clear "best" weapon?
   - Do all weapons feel viable?
   - Are rockets completely useless?

4. **Player Skill Levels**
   - Can beginners handle Wraiths?
   - Do veterans find them challenging?
   - Is there a skill ceiling to fighting them?

5. **Map Geometry**
   - Do Wraiths work in tight corridors?
   - How about large arenas?
   - Does teleport cause navigation issues?

### Known Issues

⚠️ **Model Required:** The Wraith needs a custom 3D model (`wraith.mdl`) to function. Until created, you can:
- Use a placeholder model (e.g., `progs/knight.mdl`)
- Commission a 3D artist to create the model
- Use AI generation tools for textures

⚠️ **Sound Effects:** Custom sounds needed. Placeholder options:
- Use modified existing sounds
- Generate with sound libraries
- Record and edit custom sounds

⚠️ **Engine Limitations:** Some features require engine support:
- Alpha transparency (not in vanilla Quake)
- May need FitzQuake, QuakeSpasm, or Darkplaces

---

## Future Enhancements

### Possible Variants

**1. Wraith Lord (Boss Variant)**
- Health: 250 HP
- Spawns 2 lesser Wraiths when reaching 50% HP
- Faster ability cooldowns
- Larger model, more intimidating

**2. Lesser Wraith (Weak Variant)**
- Health: 50 HP
- No Soul Drain ability
- Longer phase cooldown (20 seconds)
- Spawns in groups of 4-6

**3. Elemental Variants**
- **Ice Wraith:** Slows player instead of cursing
- **Fire Wraith:** Burns environment, leaves fire trails
- **Shadow Wraith:** Becomes invisible during phase

### Advanced Features

1. **Wraith Resurrection**
   - 25% chance to revive at 50% HP if killed by certain weapons
   - Creates risk/reward for weapon choice

2. **Possession Mechanic**
   - Can possess corpses of other monsters
   - Animates dead knights/ogres for one attack

3. **Territorial Behavior**
   - Guards specific areas of map
   - Returns to patrol zone if pulled too far

4. **Pack Tactics**
   - Multiple Wraiths coordinate attacks
   - Take turns using Soul Drain for sustained healing

---

## Credits

**Design:** Claude AI
**Implementation:** QuakeC code provided
**Date:** November 5, 2025
**License:** Open source - use freely in your Quake mods

---

## Feedback & Iteration

If you implement this enemy in your mod, please consider:

1. **Share gameplay footage** - See how players react
2. **Collect balance data** - Kill times, death counts, player feedback
3. **Iterate on design** - Adjust numbers based on actual play
4. **Share improvements** - Help the community with your findings

---

## Quick Reference Card

```
╔═══════════════════════════════════════════════════════════╗
║                    WRAITH QUICK STATS                     ║
╠═══════════════════════════════════════════════════════════╣
║ Entity:    monster_wraith                                 ║
║ Health:    100 HP                                         ║
║ Speed:     350 u/s (Fast)                                 ║
║ Category:  Mid-tier Melee                                 ║
╠═══════════════════════════════════════════════════════════╣
║ ATTACKS                                                   ║
║ • Spectral Slash:  15 dmg + 5 DoT over 3s                ║
║ • Soul Drain:      10 dmg, heals 10 HP (8s CD)           ║
║ • Phase Shift:     50% dmg reduction (3s, 12s CD)        ║
║ • Teleport:        Closes 256 units (8s CD)              ║
╠═══════════════════════════════════════════════════════════╣
║ COUNTER STRATEGY                                          ║
║ ✓ Use nailgun/super nailgun                             ║
║ ✓ Keep damage under 30/hit to avoid phase               ║
║ ✓ Interrupt Soul Drain channels                         ║
║ ✗ Don't use rockets/grenades                            ║
║ ✗ Don't trade hits in melee                             ║
╚═══════════════════════════════════════════════════════════╝
```

---

**End of Documentation**
