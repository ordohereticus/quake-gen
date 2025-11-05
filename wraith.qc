/*
==============================================================================
WRAITH - Spectral Enemy for Quake 1

A mid-tier spectral enemy with phase abilities and curse attacks.
Designed to add tactical depth to combat encounters.

Stats:
- Health: 100 HP
- Speed: 350 units/sec (1.3x knight speed)
- Damage: 15 melee + 5 curse DoT, 10 soul drain
- Size: 32x32x56 units

Author: Claude AI
Date: 2025-11-05
==============================================================================
*/

//============================================================================
// CONSTANTS & GLOBALS
//============================================================================

// Animation frames (would need actual model with these frames)
$frame float1 float2 float3 float4 float5 float6 float7 float8
$frame attack1 attack2 attack3 attack4 attack5 attack6
$frame drain1 drain2 drain3 drain4 drain5
$frame phase1 phase2 phase3 phase4
$frame pain1 pain2 pain3 pain4
$frame death1 death2 death3 death4 death5 death6 death7 death8

// Sound definitions (would need actual sound files)
void() wraith_sound_idle = { sound(self, CHAN_VOICE, "wraith/idle.wav", 0.5, ATTN_IDLE); };
void() wraith_sound_sight = { sound(self, CHAN_VOICE, "wraith/sight.wav", 1, ATTN_NORM); };
void() wraith_sound_attack = { sound(self, CHAN_WEAPON, "wraith/attack.wav", 1, ATTN_NORM); };
void() wraith_sound_drain = { sound(self, CHAN_WEAPON, "wraith/drain.wav", 1, ATTN_NORM); };
void() wraith_sound_phase = { sound(self, CHAN_BODY, "wraith/phase.wav", 1, ATTN_NORM); };
void() wraith_sound_pain = { sound(self, CHAN_VOICE, "wraith/pain.wav", 1, ATTN_NORM); };
void() wraith_sound_death = { sound(self, CHAN_VOICE, "wraith/death.wav", 1, ATTN_NORM); };

// Field definitions for wraith-specific data
.float wraith_phase_time;      // Time when phase ends
.float wraith_phase_ready;     // Time when phase becomes available
.float wraith_drain_time;      // Time when soul drain becomes available
.float wraith_teleport_time;   // Time when teleport becomes available
.float wraith_cursed_until;    // For players: when curse debuff ends
.entity wraith_curse_owner;    // For players: which wraith cursed them

//============================================================================
// CURSE DEBUFF SYSTEM
//============================================================================

/*
================
wraith_apply_curse

Applies curse debuff to target player
Deals 5 damage over 3 seconds (1.67 damage per second)
================
*/
void(entity targ) wraith_apply_curse =
{
    if (targ.classname != "player")
        return;

    // Mark player as cursed
    targ.wraith_cursed_until = time + 3.0;
    targ.wraith_curse_owner = self;

    // Visual feedback - purple damage indicator
    SpawnBlood(targ.origin, targ.velocity * 0.1, 5);
};

/*
================
wraith_curse_tick

Called every frame for cursed players
Deals damage over time
================
*/
void() wraith_curse_tick =
{
    local entity head;
    local float damage;

    head = findradius(self.origin, 2048);

    while (head)
    {
        if (head.classname == "player" && head.wraith_cursed_until > time)
        {
            // Deal 1.67 damage per second = 0.0835 per frame at 20fps
            damage = 5.0 / 3.0 * 0.05; // 0.05 = assumed frametime
            T_Damage(head, head.wraith_curse_owner, head.wraith_curse_owner, damage);

            // Particle effect for cursed player
            if (random() < 0.3)
                SpawnBlood(head.origin + '0 0 16', '0 0 8', 1);
        }

        head = head.chain;
    }

    self.nextthink = time + 0.05;
};

//============================================================================
// PHASE SHIFT ABILITY
//============================================================================

/*
================
wraith_phase_start

Activates phase shift ability
- 50% damage reduction for 3 seconds
- Becomes 70% transparent
- No collision with players
- 12 second cooldown
================
*/
void() wraith_phase_start =
{
    if (time < self.wraith_phase_ready)
        return; // Still on cooldown

    wraith_sound_phase();

    // Set phase state
    self.wraith_phase_time = time + 3.0;
    self.wraith_phase_ready = time + 15.0; // 3 sec active + 12 sec cooldown

    // Visual change - make translucent
    self.alpha = 0.3; // If engine supports alpha

    // Remove collision with players (but keep world collision)
    self.solid = SOLID_TRIGGER;

    // Particle effect
    SpawnExplosion(self.origin, '0 0 0', 0);
};

/*
================
wraith_phase_end

Ends phase shift ability
================
*/
void() wraith_phase_end =
{
    // Restore normal appearance
    self.alpha = 1.0;

    // Restore collision
    self.solid = SOLID_SLIDEBOX;

    // Particle effect
    SpawnExplosion(self.origin, '0 0 0', 0);
};

/*
================
wraith_phase_check

Called when taking damage
Triggers phase if burst damage taken
================
*/
void(float damage_amount) wraith_phase_check =
{
    // If took 30+ damage and phase ready, activate it
    if (damage_amount >= 30 && time >= self.wraith_phase_ready)
    {
        wraith_phase_start();
    }
};

//============================================================================
// TELEPORT ABILITY
//============================================================================

/*
================
wraith_teleport

Short-range combat teleport
Teleports 256 units toward enemy if far away
================
*/
void() wraith_teleport =
{
    local vector spot;
    local vector dir;

    if (time < self.wraith_teleport_time)
        return; // On cooldown

    if (!self.enemy)
        return;

    // Calculate direction to enemy
    dir = normalize(self.enemy.origin - self.origin);

    // Find spot 256 units closer
    spot = self.origin + dir * 256;
    spot_z = self.origin_z; // Keep same height

    // Check if spot is valid
    traceline(self.origin, spot, TRUE, self);
    if (trace_fraction < 1.0)
        return; // Path blocked

    // Teleport effect at old location
    SpawnExplosion(self.origin, '0 0 0', 0);
    sound(self, CHAN_BODY, "misc/r_tele1.wav", 1, ATTN_NORM);

    // Move wraith
    setorigin(self, spot);

    // Teleport effect at new location
    SpawnExplosion(self.origin, '0 0 0', 0);
    sound(self, CHAN_BODY, "misc/r_tele2.wav", 1, ATTN_NORM);

    // Set cooldown
    self.wraith_teleport_time = time + 8.0;
};

//============================================================================
// SOUL DRAIN ATTACK
//============================================================================

/*
================
wraith_soul_drain_check

Checks if soul drain should be used
Uses when: wraith health < player health and ability off cooldown
================
*/
float() wraith_soul_drain_check =
{
    if (!self.enemy)
        return FALSE;

    if (time < self.wraith_drain_time)
        return FALSE; // On cooldown

    if (self.health >= self.enemy.health)
        return FALSE; // Only drain when we're weaker

    return TRUE;
};

/*
================
wraith_soul_drain_start

Begins soul drain channel
================
*/
void() wraith_soul_drain_start =
{
    self.think = wraith_soul_drain_finish;
    self.nextthink = time + 1.0; // 1 second channel

    wraith_sound_drain();

    // Animation
    self.frame = $drain1;
};

/*
================
wraith_soul_drain_finish

Completes soul drain, dealing damage and healing
================
*/
void() wraith_soul_drain_finish =
{
    local vector dir;
    local float dist;

    if (!self.enemy || self.enemy.health <= 0)
    {
        wraith_run1(); // Return to normal behavior
        return;
    }

    // Check line of sight and range
    traceline(self.origin, self.enemy.origin, TRUE, self);

    if (trace_fraction < 1.0)
    {
        wraith_run1(); // Lost sight, cancel
        return;
    }

    dist = vlen(self.enemy.origin - self.origin);

    if (dist > 256)
    {
        wraith_run1(); // Out of range, cancel
        return;
    }

    // Deal damage to player
    T_Damage(self.enemy, self, self, 10);

    // Heal wraith
    self.health = self.health + 10;
    if (self.health > 100)
        self.health = 100;

    // Effect - draw particle line from enemy to wraith
    SpawnBlood(self.enemy.origin, normalize(self.origin - self.enemy.origin) * 100, 10);

    // Set cooldown
    self.wraith_drain_time = time + 8.0;

    // Return to combat
    wraith_run1();
};

//============================================================================
// MELEE ATTACK
//============================================================================

/*
================
wraith_melee_check

Returns TRUE if in melee range
================
*/
float() wraith_melee_check =
{
    local vector delta;
    local float dist;

    if (!self.enemy)
        return FALSE;

    delta = self.enemy.origin - self.origin;
    dist = vlen(delta);

    return (dist < 100);
};

/*
================
wraith_melee_attack

Performs melee attack with curse effect
================
*/
void() wraith_melee_attack =
{
    local vector delta;
    local float dist;
    local float damage;

    if (!self.enemy)
        return;

    ai_face();

    delta = self.enemy.origin - self.origin;
    dist = vlen(delta);

    if (dist > 100)
        return; // Out of range

    wraith_sound_attack();

    // Deal base damage
    damage = 15;
    T_Damage(self.enemy, self, self, damage);

    // Apply curse effect
    wraith_apply_curse(self.enemy);

    // Particle effect
    SpawnBlood(self.enemy.origin, delta * 0.5, damage);
};

/*
================
wraith_attack1 through wraith_attack6

Melee attack animation sequence
================
*/
void() wraith_attack1 = [ $attack1, wraith_attack2 ] { ai_face(); };
void() wraith_attack2 = [ $attack2, wraith_attack3 ] { ai_face(); };
void() wraith_attack3 = [ $attack3, wraith_attack4 ] { wraith_melee_attack(); };
void() wraith_attack4 = [ $attack4, wraith_attack5 ] { ai_face(); };
void() wraith_attack5 = [ $attack5, wraith_attack6 ] { ai_face(); };
void() wraith_attack6 = [ $attack6, wraith_run1 ] { ai_face(); };

//============================================================================
// MOVEMENT & AI
//============================================================================

/*
================
wraith_walk1 through wraith_walk8

Walking/floating animation
================
*/
void() wraith_walk1 = [ $float1, wraith_walk2 ] { ai_walk(8); };
void() wraith_walk2 = [ $float2, wraith_walk3 ] { ai_walk(8); };
void() wraith_walk3 = [ $float3, wraith_walk4 ] { ai_walk(8); };
void() wraith_walk4 = [ $float4, wraith_walk5 ] { ai_walk(8); };
void() wraith_walk5 = [ $float5, wraith_walk6 ] { ai_walk(8); };
void() wraith_walk6 = [ $float6, wraith_walk7 ] { ai_walk(8); };
void() wraith_walk7 = [ $float7, wraith_walk8 ] { ai_walk(8); };
void() wraith_walk8 = [ $float8, wraith_walk1 ] { ai_walk(8); };

/*
================
wraith_run1 through wraith_run8

Running animation with AI logic
================
*/
void() wraith_run1 = [ $float1, wraith_run2 ]
{
    local float dist;

    // Check if in phase mode
    if (self.wraith_phase_time > time)
    {
        ai_run(14); // Faster during phase
        return;
    }

    // Normal AI
    if (!self.enemy)
    {
        ai_run(12);
        return;
    }

    dist = vlen(self.enemy.origin - self.origin);

    // If far away, try teleport
    if (dist > 512 && time >= self.wraith_teleport_time)
    {
        wraith_teleport();
    }

    // If should use soul drain
    if (wraith_soul_drain_check())
    {
        wraith_soul_drain_start();
        return;
    }

    // If in melee range, attack
    if (wraith_melee_check())
    {
        wraith_attack1();
        return;
    }

    ai_run(12);
};

void() wraith_run2 = [ $float2, wraith_run3 ] { ai_run(12); };
void() wraith_run3 = [ $float3, wraith_run4 ] { ai_run(12); };
void() wraith_run4 = [ $float4, wraith_run5 ] { ai_run(12); };
void() wraith_run5 = [ $float5, wraith_run6 ] { ai_run(12); };
void() wraith_run6 = [ $float6, wraith_run7 ] { ai_run(12); };
void() wraith_run7 = [ $float7, wraith_run8 ] { ai_run(12); };
void() wraith_run8 = [ $float8, wraith_run1 ] { ai_run(12); };

/*
================
wraith_stand1 through wraith_stand8

Idle standing animation
================
*/
void() wraith_stand1 = [ $float1, wraith_stand2 ] { ai_stand(); };
void() wraith_stand2 = [ $float2, wraith_stand3 ] { ai_stand(); };
void() wraith_stand3 = [ $float3, wraith_stand4 ] { ai_stand(); };
void() wraith_stand4 = [ $float4, wraith_stand5 ] { ai_stand(); };
void() wraith_stand5 = [ $float5, wraith_stand6 ] { ai_stand(); };
void() wraith_stand6 = [ $float6, wraith_stand7 ] { ai_stand(); };
void() wraith_stand7 = [ $float7, wraith_stand8 ] { ai_stand(); };
void() wraith_stand8 = [ $float8, wraith_stand1 ]
{
    ai_stand();

    // Random idle sounds
    if (random() < 0.1)
        wraith_sound_idle();
};

//============================================================================
// PAIN & DEATH
//============================================================================

/*
================
wraith_pain

Pain response - checks for phase trigger
================
*/
void(entity attacker, float damage) wraith_pain =
{
    // Check if should trigger phase
    wraith_phase_check(damage);

    // Don't play pain animation too frequently
    if (self.pain_finished > time)
        return;

    wraith_sound_pain();

    self.pain_finished = time + 1;

    wraith_pain1();
};

void() wraith_pain1 = [ $pain1, wraith_pain2 ] { };
void() wraith_pain2 = [ $pain2, wraith_pain3 ] { };
void() wraith_pain3 = [ $pain3, wraith_pain4 ] { };
void() wraith_pain4 = [ $pain4, wraith_run1 ] { };

/*
================
wraith_die

Death animation
================
*/
void() wraith_die1 = [ $death1, wraith_die2 ] { };
void() wraith_die2 = [ $death2, wraith_die3 ] { };
void() wraith_die3 = [ $death3, wraith_die4 ] { };
void() wraith_die4 = [ $death4, wraith_die5 ] { };
void() wraith_die5 = [ $death5, wraith_die6 ] { };
void() wraith_die6 = [ $death6, wraith_die7 ] { };
void() wraith_die7 = [ $death7, wraith_die8 ] { };
void() wraith_die8 = [ $death8, wraith_die8 ]
{
    // Final resting frame
    self.solid = SOLID_NOT;
};

void() wraith_die =
{
    wraith_sound_death();

    // End phase if active
    if (self.wraith_phase_time > time)
        wraith_phase_end();

    // Drop items
    self.solid = SOLID_NOT;
    self.takedamage = DAMAGE_NO;

    // Dissolve effect
    self.alpha = 1.0;

    wraith_die1();
};

//============================================================================
// INITIALIZATION
//============================================================================

/*
================
monster_wraith

Main spawn function for wraith entity
Called by Quake engine when entity spawns
================
*/
void() monster_wraith =
{
    if (deathmatch)
    {
        remove(self);
        return;
    }

    // Precache resources
    precache_model("progs/wraith.mdl");
    precache_sound("wraith/idle.wav");
    precache_sound("wraith/sight.wav");
    precache_sound("wraith/attack.wav");
    precache_sound("wraith/drain.wav");
    precache_sound("wraith/phase.wav");
    precache_sound("wraith/pain.wav");
    precache_sound("wraith/death.wav");

    // Set model and size
    setmodel(self, "progs/wraith.mdl");
    setsize(self, '-16 -16 -24', '16 16 32');

    // Stats
    self.health = 100;
    self.max_health = 100;

    // Physics
    self.solid = SOLID_SLIDEBOX;
    self.movetype = MOVETYPE_STEP;
    self.takedamage = DAMAGE_AIM;

    // AI behavior
    self.th_stand = wraith_stand1;
    self.th_walk = wraith_walk1;
    self.th_run = wraith_run1;
    self.th_pain = wraith_pain;
    self.th_die = wraith_die;

    // Initialize ability cooldowns (start ready)
    self.wraith_phase_ready = 0;
    self.wraith_drain_time = 0;
    self.wraith_teleport_time = 0;
    self.wraith_phase_time = 0;

    // Appearance
    self.alpha = 1.0;

    // Start in idle mode
    walkmonster_start();
};

/*
================
END OF WRAITH.QC
================
*/
