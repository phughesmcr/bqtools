// SPDX-License-Identifier: GPL-2.0-or-later
// Follows defs.qc in Quake's QuakeC, version 1.06. Copyright id Software and others: see COPYRIGHT.

// `repeats` counts in whole numbers, which takes what FTEQW added.
#pragma target fte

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

// These came after id's engine.
.float alpha;
.vector movement;
.float maxspeed;

float FALSE = 0;
float TRUE = 1;

float FL_ONGROUND = 512;
float FL_JUMPRELEASED = 4096;
float FL_WATERJUMP = 2048;
float FL_CLIENT = 8;

float MOVETYPE_NONE = 0;
float MOVETYPE_WALK = 3;
float MOVETYPE_FLY = 5;
float MOVETYPE_PUSH = 7;

float SOLID_NOT = 0;
float SOLID_TRIGGER = 1;
float SOLID_SLIDEBOX = 3;
float SOLID_BSP = 4;

float CONTENT_WATER = -3;
float CONTENT_LAVA = -5;
float CONTENT_LADDER = -16;

float EF_ADDITIVE = 32;

void(vector angles) makevectors = #1;
void(entity e, vector to) setorigin = #2;
void(entity e, string name) setmodel = #3;
void(entity e, vector low, vector high) setsize = #4;
void(entity e, float channel, string name, float volume, float attenuation, float speed, float flags) sound = #8;
vector(vector v) normalize = #9;
float(vector v) vlen = #12;
float(vector v) vectoyaw = #13;
entity() spawn = #14;
void(entity e) remove = #15;
void(vector from, vector to, float past_monsters, entity passes) traceline = #16;
entity(entity after, .string field, string text) find = #18;
string(string name) precache_sound = #19;
string(float x) ftos = #26;
void(float style, string pattern) lightstyle = #35;
float(float x) fabs = #43;
float(vector at) pointcontents = #41;
float(string setting) cvar = #45;
entity(entity after) nextent = #47;
void(string map) changelevel = #70;
void(entity to, string text) centerprint = #73;
void(vector at, string name, float volume, float attenuation) ambientsound = #74;
string(entity e, string key) infokey = #80;
void(vector from, vector low, vector high, vector to, float past_monsters, entity passes) tracebox = #90;
string(string text, ...) strzone = #118;
string(string text, ...) strcat = #115;
string(string text, float from, float count) substring = #116;
float(string text) strlen = #114;
float(string text, string part) strstrofs = #221;
float(string name, float how) fopen = #110;
void(float file) fclose = #111;
int(float file, void *into, int size) fread = #0:fread;
int(float file, int to) fseek = #0:fseek;
void(entity e, string key, string value) forceinfokey = #213;
float(string name) soundlength = #534;

// All that the level says about the thing that comes next.
var string __fullspawndata;

// Which game the level is from.
float is_half_life;

// Where the player came in, if the last level said so.
string spot;

// Turns `angles` into the way that something moves, as in all these games: -1 is up, and -2 is down.
void() set_movedir =
{
	if (self.angles == '0 -1 0')
		self.movedir = '0 0 1';
	else if (self.angles == '0 -2 0')
		self.movedir = '0 0 -1';
	else
	{
		makevectors(self.angles);
		self.movedir = v_forward;
	}
	self.angles = '0 0 0';
};
