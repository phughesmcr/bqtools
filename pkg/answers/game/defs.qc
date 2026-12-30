// SPDX-License-Identifier: GPL-2.0-or-later
// Follows defs.qc in Quake's QuakeC, version 1.06. Copyright id Software and others: see COPYRIGHT.

// What the engine shares with this program.
entity self, other, world;
float time, frametime;
string mapname;
float deathmatch, coop, serverflags;
float parm1, parm2, parm3, parm4, parm5, parm6;
vector v_forward, v_up, v_right;
float trace_allsolid, trace_startsolid, trace_fraction;
vector trace_endpos, trace_plane_normal;
float trace_plane_dist;
entity trace_ent;
float trace_inopen, trace_inwater;
entity msg_entity;
void end_sys_globals;

.float modelindex;
.vector absmin, absmax;
.float ltime, movetype, solid;
.vector origin, oldorigin, velocity, angles, avelocity, punchangle;
.string classname, model;
.float frame, skin, effects;
.vector mins, maxs, size;
.void() touch, use, think, blocked;
.float nextthink;
.entity groundentity;
.float health, frags, weapon;
.string weaponmodel;
.float weaponframe, currentammo;
.float ammo_shells, ammo_nails, ammo_rockets, ammo_cells;
.float items, takedamage;
.entity chain;
.float deadflag;
.vector view_ofs;
.float button0, button1, button2, impulse;
.float fixangle;
.vector v_angle;
.float idealpitch;
.string netname;
.entity enemy;
.float flags, colormap, team, max_health, teleport_time, armortype, armorvalue, waterlevel, watertype;
.float ideal_yaw, yaw_speed;
.entity aiment, goalentity;
.float spawnflags;
.string target, targetname;
.float dmg_take, dmg_save;
.entity dmg_inflictor;
.entity owner;
.vector movedir;
.string message;
.float sounds;
.string noise;
void end_sys_fields;

// FTEQW added these: how fast a player wants to go forward, to the right and up, and may go.
.vector movement;
.float maxspeed;

// What course.map says about some things.
.float speed;

float FALSE = 0;
float TRUE = 1;
float FL_CLIENT = 8;
float FL_ONGROUND = 512;
float FL_WATERJUMP = 2048;
float FL_JUMPRELEASED = 4096;
float MOVETYPE_NONE = 0;
float MOVETYPE_WALK = 3;
float MOVETYPE_PUSH = 7;
float MOVETYPE_FLYMISSILE = 9;
float MOVETYPE_BOUNCE = 10;
float SOLID_NOT = 0;
float SOLID_TRIGGER = 1;
float SOLID_BBOX = 2;
float SOLID_SLIDEBOX = 3;
float SOLID_BSP = 4;
float CHAN_VOICE = 2;
float ATTN_NORM = 1;
float MSG_BROADCAST = 0;
float SVC_TEMPENTITY = 23;
float TE_EXPLOSION = 3;

void(entity e, vector o) setorigin = #2;
void(entity e, string m) setmodel = #3;
void(entity e, vector low, vector high) setsize = #4;
void(entity e, float channel, string sample, float volume, float attenuation) sound = #8;
entity() spawn = #14;
void(entity e) remove = #15;
void(vector from, vector to, float nomonsters, entity ignored) traceline = #16;
entity(entity start, .string fld, string match) find = #18;
string(string s) precache_sound = #19;
string(string s) precache_model = #20;
entity(vector around, float radius) findradius = #22;
void(string s) bprint = #23;
void(float style, string value) lightstyle = #35;
float(float v) floor = #37;
void(string s) localcmd = #46;
float(vector v) pointcontents = #41;
void(vector v) makevectors = #1;
vector(vector v) normalize = #9;
float(vector v) vlen = #12;
void(float to, float value) WriteByte = #52;
void(float to, float value) WriteCoord = #56;
void(entity client, string s) centerprint = #73;
float(string s, ...) print = #339;
string(string form, ...) sprintf = #627;
