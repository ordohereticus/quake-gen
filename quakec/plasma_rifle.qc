/*
==============================================================================
PLASMA RIFLE - Custom Weapon for Quake 1
==============================================================================

A high-tech energy weapon that fires plasma projectiles.

Stats:
- Damage: 30 + random(0-10) per shot
- Ammo Type: Cells
- Ammo Consumption: 2 cells per shot
- Fire Rate: 0.2 seconds between shots
- Projectile: Blue plasma ball with splash damage
- Splash Damage: 15 damage in 80 unit radius

Installation:
1. Add this file to your QuakeC project
2. Add models and sounds (see PLASMA_RIFLE_README.md)
3. Include in progs.src compilation list
4. Add #include "plasma_rifle.qc" to defs.qc or main compile file
5. Compile with qcc

==============================================================================
*/

// Constants
float IT_PLASMA = 8192;            // Weapon bit flag
float PLASMA_DAMAGE = 30;          // Base damage
float PLASMA_DAMAGE_RANDOM = 10;   // Random damage addition
float PLASMA_AMMO_COST = 2;        // Cells consumed per shot
float PLASMA_SPLASH_DAMAGE = 15;   // Splash damage
float PLASMA_SPLASH_RADIUS = 80;   // Splash radius
float PLASMA_REFIRE_TIME = 0.2;    // Time between shots

/*
==============================================================================
PLASMA PROJECTILE
==============================================================================
*/

void() PlasmaExplode =
{
    // Create explosion effect
    self.velocity = '0 0 0';
    self.touch = SUB_Null;

    // Particle effect (blue particles)
    WriteByte (MSG_BROADCAST, SVC_TEMPENTITY);
    WriteByte (MSG_BROADCAST, TE_EXPLOSION);
    WriteCoord (MSG_BROADCAST, self.origin_x);
    WriteCoord (MSG_BROADCAST, self.origin_y);
    WriteCoord (MSG_BROADCAST, self.origin_z);

    // Splash damage to nearby entities
    T_RadiusDamage (self, self.owner, PLASMA_SPLASH_DAMAGE, world);

    // Impact sound
    sound (self, CHAN_WEAPON, "weapons/r_exp3.wav", 1, ATTN_NORM);

    // Remove projectile
    remove(self);
};

void() plasma_touch =
{
    local float damg;

    if (other == self.owner)
        return; // Don't hit the player who shot it

    if (pointcontents(self.origin) == CONTENT_SKY)
    {
        remove(self);
        return;
    }

    // Calculate damage
    damg = PLASMA_DAMAGE + random() * PLASMA_DAMAGE_RANDOM;

    // Deal direct hit damage
    if (other.health)
    {
        if (other.takedamage)
        {
            T_Damage (other, self, self.owner, damg);
        }
    }

    // Explode with splash damage
    PlasmaExplode();
};

void() W_FirePlasma =
{
    local entity plasma;
    local vector dir;

    // Check ammo
    if (self.currentammo < PLASMA_AMMO_COST)
    {
        self.weapon = W_BestWeapon ();
        W_SetCurrentAmmo ();
        return;
    }

    // Consume ammo
    self.currentammo = self.currentammo - PLASMA_AMMO_COST;

    // Update attack finished time
    self.attack_finished = time + PLASMA_REFIRE_TIME;

    // Muzzle flash
    self.effects = self.effects | EF_MUZZLEFLASH;

    // Fire sound
    sound (self, CHAN_WEAPON, "weapons/lhit.wav", 1, ATTN_NORM);

    // Create projectile
    plasma = spawn();
    plasma.owner = self;
    plasma.movetype = MOVETYPE_FLY;
    plasma.solid = SOLID_BBOX;
    plasma.classname = "plasma";

    // Set projectile model (using spike model as placeholder)
    setmodel (plasma, "progs/spike.mdl");
    setsize (plasma, '0 0 0', '0 0 0');

    // Set color effect (blue glow)
    plasma.effects = EF_BLUE;

    // Calculate direction
    makevectors (self.v_angle);
    dir = aim (self, 1000);

    // Set velocity (900 units/sec - between rocket and shaft)
    plasma.velocity = dir * 900;
    plasma.angles = vectoangles(plasma.velocity);

    // Set touch function
    plasma.touch = plasma_touch;

    // Think function for timed removal (10 second lifetime)
    plasma.nextthink = time + 10;
    plasma.think = SUB_Remove;

    // Set origin
    setorigin (plasma, self.origin + v_forward * 16 + '0 0 16');
};

/*
==============================================================================
WEAPON ANIMATIONS & BEHAVIOR
==============================================================================
*/

void() plasma_fire =
{
    W_FirePlasma();
};

void() plasma_fire1 =  [1, plasma_fire2] {self.weaponframe = 1; W_FirePlasma();};
void() plasma_fire2 =  [2, plasma_fire3] {self.weaponframe = 2;};
void() plasma_fire3 =  [3, plasma_fire4] {self.weaponframe = 3;};
void() plasma_fire4 =  [4, plasma_fire1] {self.weaponframe = 0;};

/*
==============================================================================
WEAPON SELECTION & SWITCHING
==============================================================================
*/

// Add this to player_plasma1 animation
$frame plasma1 plasma2 plasma3 plasma4

void() W_PlasmaAttack =
{
    plasma_fire1();
};

/*
==============================================================================
PICKUP ITEM
==============================================================================
*/

void() weapon_plasma =
{
    // Precache
    precache_sound ("weapons/lhit.wav");
    precache_sound ("weapons/r_exp3.wav");
    precache_model ("progs/spike.mdl");  // Placeholder model

    // Setup pickup
    self.touch = weapon_touch;
    self.weapon = IT_PLASMA;
    self.netname = "Plasma Rifle";

    // Item properties
    setmodel (self, "progs/g_shot.mdl");  // Placeholder: use shotgun model
    self.flags = FL_ITEM;
    setsize (self, '-16 -16 0', '16 16 56');

    StartItem ();
};

/*
==============================================================================
AMMO PICKUP (Uses existing cells)
==============================================================================
*/

// Plasma rifle uses cells, so no new ammo type needed
// Players pick up item_cells for ammo

/*
==============================================================================
INTEGRATION NOTES
==============================================================================

To fully integrate this weapon into Quake, you need to modify:

1. defs.qc - Add IT_PLASMA constant
2. weapons.qc - Add W_FirePlasma() and plasma animations
3. items.qc - Add weapon_plasma() entity
4. world.qc - Add precache calls in worldspawn()
5. client.qc - Add weapon switching logic for IT_PLASMA
6. player.qc - Add plasma rifle animations

Minimal integration (for testing):
- Just add weapon_plasma entity to maps
- Players can pick it up and it will use closest existing weapon behavior
- Full functionality requires above integrations

For use with map generator:
- Add 'weapon_plasma' to entities list
- Place in rooms like other weapons
- Ensure proper z-height (usually floor + 24 units)

==============================================================================
*/
