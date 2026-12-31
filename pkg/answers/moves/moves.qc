// How a player and what's thrown moves through course.map, 64 frames a second. `moves.txt` has where all of it is in
// id's own server.

// The player only ever says "forward, at 400". The rest is up to the program, so it happens in the same frame in every
// run: which way forward is, how fast a player may go, jumps and rockets.
entity who;
float tick;

// What the lines are about: the player, or what they threw.
entity watched;

// The map has it turned. In Quake that only goes for the picture, so it's in the way where it was drawn in the editor.
entity block;

void() go = { cvar_set("sv_maxspeed", "320"); };
void() stop = { cvar_set("sv_maxspeed", "0"); };

// Angles travel in 65536ths of a turn, so these are all whole numbers of those.
void(float pitch, float yaw) look =
{
	who.v_angle = who.angles = [pitch, yaw, 0];
	who.fixangle = TRUE;
};
void(float pitch, float yaw) fire =
{
	who.aim = [pitch, yaw, 0];
	self = who;
	fire_rocket();
};

// What the player does in each scene. `tick` counts the frames of it.
void() walk = {};
void() run_and_stop = { if (tick > 40) stop(); };
void() jump_and_land = { who.wants_up = (tick > 24 && tick < 30); };
void() turn_in_air =
{
	who.wants_up = tick >= 30;
	if (tick >= 30) look(0, -61.875 - (tick - 30) * 2.109375);
};
void() walk_and_hop = { who.wants_up = (tick % 32) > 28; };
void() swim = { look(tick < 80 ? 22.5 : -16.875, 0); };
void() sink = { look(tick < 40 ? 67.5 : 11.25, tick < 40 ? 0 : 90); };
void() swim_up = { who.wants_up = tick > 40; };
void() rocket_only =
{
	stop();
	if (tick == 8) fire(80, 0);
};
void() rocket_and_jump =
{
	who.wants_up = tick == 8;
	if (tick == 8) fire(80, 180);
};
void() rocket_while_running =
{
	who.wants_up = tick == 24;
	if (tick == 24) fire(45, 0);
};
void() rocket_at_wall =
{
	who.wants_up = tick >= 8;
	if (tick == 20) fire(0, 0);
};

void() throw_down =
{
	stop();
	if (tick > 0) return;
	watched = spawn();
	watched.owner = who;
	watched.movetype = MOVETYPE_BOUNCE;
	watched.solid = SOLID_BBOX;
	watched.velocity = '-250 40 200';
	setsize(watched, '0 0 0', '0 0 0');
	setorigin(watched, who.origin);
};

void() lift_stops = { self.velocity = '0 0 0'; };
void() ride =
{
	stop();
	if (tick != 8 && tick != 72) return;
	block.velocity = tick == 8 ? '0 0 100' : '0 0 -100';
	block.think = lift_stops;
	block.nextthink = block.ltime + 0.75;
};

struct scene
{
	string name;
	vector from;
	float yaw;
	void() steer;
	float ticks;
};
var scene scenes[] = {
	{"runs and stops", '-150 0 24.03125', 0, run_and_stop, 72},
	{"jumps while running", '-150 -90 24.03125', 0, jump_and_land, 96},
	{"turns in the air", '-150 -60 24.03125', 28.125, turn_in_air, 96},
	{"steps onto a box of 18", '-224 -40 24.03125', -90, walk, 64},
	{"stops at a box of 24", '-60 -190 24.03125', 180, walk, 64},
	{"jumps onto a box of 24", '-40 -190 24.03125', 180, walk_and_hop, 80},
	{"slides along a wall", '100 100 24.03125', 61.875, walk, 80},
	{"climbs the stairs", '320 -128 24.03125', 0, walk, 88},
	{"goes down the stairs", '640 -128 120.03125', 180, walk, 88},
	{"walks up the ramp", '320 128 24.03125', 0, walk, 88},
	{"walks across the ramp", '500 200 100', -90, walk, 72},
	{"stands on the ramp", '500 128 100', 0, stop, 64},
	{"runs down the ramp", '640 128 120.03125', 180, walk, 88},
	{"falls into the pool", '700 640 120.03125', 202.5, walk, 80},
	{"swims, and climbs out", '560 640 0', 0, swim, 200},
	{"dives, and swims along the bottom", '400 500 40', 0, sink, 120},
	{"comes up", '400 500 0', 45, swim_up, 100},
	{"fires at the floor", '0 0 24.03125', 0, rocket_only, 96},
	{"jumps with a rocket", '0 0 24.03125', 0, rocket_and_jump, 128},
	{"runs off, and jumps with a rocket behind", '150 20 24.03125', 180, rocket_while_running, 128},
	{"fires at a wall while in the air", '200 150 24.03125', 0, rocket_at_wall, 64},
	{"walks onto the pad that throws", '-208 60 24.03125', 90, walk, 128},
	{"rides the block up and down", '96 -192 88.03125', 0, ride, 136},
	{"throws a grenade down the stairs", '620 -128 120.03125', 180, throw_down, 136}
};
float at;

// To hundredths, without the sign of what's nearly 0.
string(vector v) rounded =
{
	return sprintf("%.2f %.2f %.2f", floor(v_x * 100 + 0.5) / 100, floor(v_y * 100 + 0.5) / 100,
		floor(v_z * 100 + 0.5) / 100);
};

float() answers =
{
	if (!who)
	{
		who = find(world, classname, "player");
		block = find(world, classname, "func_block");
	}
	if (tick > 0 && tick % 8 == 0)
	{
		print(sprintf("%3g: %s at %s", tick, rounded(watched.origin), rounded(watched.velocity)));
		if (watched.flags & FL_ONGROUND) print(", on the ground");
		if (watched == who && who.waterlevel) print(sprintf(", water %g", who.waterlevel));
		print("\n");
	}
	if (tick >= scenes[at].ticks)
	{
		at++;
		tick = 0;
		if (at == scenes.length) return TRUE;
	}
	if (tick == 0)
	{
		print(scenes[at].name, "\n");
		watched = who;
		who.velocity = '0 0 0';
		who.teleport_time = 0;
		who.flags = FL_CLIENT | FL_JUMPRELEASED;
		go();
		who.wants_up = FALSE;
		setorigin(who, scenes[at].from);
	}
	look(0, scenes[at].yaw);
	scenes[at].steer();
	tick++;
	return FALSE;
};
