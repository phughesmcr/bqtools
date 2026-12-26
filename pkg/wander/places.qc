// SPDX-License-Identifier: GPL-2.0-or-later
// Follows world.qc and triggers.qc in Quake's QuakeC, and g_spawn.c, g_misc.c and g_trigger.c in Quake 2.
// Copyright id Software and others: see COPYRIGHT.

// What else there is in a level: walls that can go away, water, ladders, teleporters and ways out.

.string map, landmark;
.float style;

// The mark by which a player leaves for the next level.
.entity left_by;

// The ladder that a player holds on to: until when, and which way it is.
.float ladder_until;
.vector ladder_way;

// Someone who has just come in stands in the way out at times. It works again once they have left it.
.float no_exit_until;

void() worldspawn =
{
	is_half_life = infokey(world, "*bspversion") == "30";
	spot = strzone(infokey(world, "spot"));
	forceinfokey(world, "spot", "");

	// The light styles that every level of these games counts on.
	lightstyle(0, "m");
	lightstyle(1, "mmnmmommommnonmmonqnmmo");
	lightstyle(2, "abcdefghijklmnopqrstuvwxyzyxwvutsrqponmlkjihgfedcba");
	lightstyle(3, "mmmmmaaaaammmmmaaaaaabcdefgabcdefg");
	lightstyle(4, "mamamamamama");
	lightstyle(5, "jklmnopqrstuvwxyzyxwvutsrqponmlkj");
	lightstyle(6, "nmonqnmomnmomomno");
	lightstyle(7, "mmmaaaabcdefgmmmmaaaammmaamm");
	lightstyle(8, "mmmaaammmaaammmabcdefaaaammmmabcdefmmmaaaa");
	lightstyle(9, "aaaaaaaazzzzzzzz");
	lightstyle(10, "mmamammmmammamamaaamammma");
	lightstyle(11, "abcdefghijklmnopqrrqponmlkjihgfedcba");
	lightstyle(12, "mmnnmmnnnmmnn");
	lightstyle(63, "a");
};

// A lamp with a switch has a style of its own.
void() light =
{
	if (self.style >= 32)
	{
		if (self.spawnflags & 1)
			lightstyle(self.style, "a");
		else
			lightstyle(self.style, "m");
	}
	remove(self);
};
void() light_spot = { light(); };

void() info_player_start = {};
void() info_landmark = {};
void() info_teleport_destination = {};
void() misc_teleporter_dest = {};

// Breaks what's in front of whoever fires.
.float breaks;

void() func_breakable =
{
	be_solid();
	self.breaks = TRUE;
};

void() func_explosive =
{
	// This one comes later in the game.
	if (self.spawnflags & 1)
	{
		remove(self);
		return;
	}
	func_breakable();
};

void() func_wall =
{
	// One with a switch is there from the start, or isn't.
	if (!is_half_life && self.spawnflags & 7 && !(self.spawnflags & 4))
	{
		remove(self);
		return;
	}
	be_solid();
};

void() func_object =
{
	if (self.spawnflags & 7 && !(self.spawnflags & 4))
	{
		remove(self);
		return;
	}
	func_breakable();
};

void() func_wall_toggle =
{
	if (self.spawnflags & 1)
	{
		remove(self);
		return;
	}
	be_solid();
};

void() func_illusionary =
{
	self.solid = SOLID_NOT;
	self.movetype = MOVETYPE_NONE;
	self.angles = '0 0 0';
	show();
};

// In the game it rises or falls when something calls for it. Here it stays where it starts.
void() func_water =
{
	set_movedir();
	be_solid();
	if (self.spawnflags & START_OPEN)
		setorigin(self, self.origin + self.movedir * own_way());
	if (self.skin < 0)
		return;
	self.skin = CONTENT_WATER;
	if (self.sounds == 2)
		self.skin = CONTENT_LAVA;
};

// Makes a trigger of `self`: as big as its model, which doesn't show.
void() be_trigger =
{
	setmodel(self, self.model);
	self.modelindex = 0;
	self.model = "";
	self.solid = SOLID_TRIGGER;
	self.movetype = MOVETYPE_NONE;
};

void() hold_ladder =
{
	local vector way;

	if (!(other.flags & FL_CLIENT))
		return;
	// A ladder is thinner than it is wide, and is climbed on that side.
	way = (self.absmin + self.absmax) * 0.5 - other.origin;
	way_z = 0;
	if (self.size_x < self.size_y)
		way_y = 0;
	else
		way_x = 0;
	other.ladder_way = normalize(way);
	other.ladder_until = time + 0.15;
};

void() func_ladder =
{
	be_trigger();
	self.touch = hold_ladder;
};

void(entity e, entity to) teleport =
{
	setorigin(e, to.origin + '0 0 1');
	e.angles = e.v_angle = to.angles;
	e.fixangle = TRUE;
	e.velocity = '0 0 0';
	e.flags = e.flags - (e.flags & FL_ONGROUND);
};

void() teleport_touch =
{
	local entity to;

	if (!(other.flags & FL_CLIENT))
		return;
	to = find(world, targetname, self.target);
	if (to != world)
		teleport(other, to);
};

void() trigger_teleport =
{
	be_trigger();
	self.touch = teleport_touch;
};

void() misc_teleporter =
{
	self.solid = SOLID_TRIGGER;
	self.touch = teleport_touch;
	setsize(self, '-8 -8 8', '8 8 24');
};

void() push_touch =
{
	local float lacks;

	if (!(other.flags & FL_CLIENT))
		return;
	lacks = self.speed - other.velocity * self.movedir;
	if (lacks <= 0)
		return;
	other.velocity = other.velocity + self.movedir * lacks;
	if (other.velocity_z > 0)
		other.flags = other.flags - (other.flags & FL_ONGROUND);
};

void() trigger_push =
{
	set_movedir();
	be_trigger();
	if (!self.speed)
	{
		self.speed = 1000;
		if (is_half_life)
			self.speed = 100;
	}
	else if (!is_half_life)
		self.speed = self.speed * 10;
	self.touch = push_touch;
};

// Goes to another level. In Half-Life both have a mark in the same place, and players keep how far they are from it.
void() leave =
{
	local entity mark;

	if (!(other.flags & FL_CLIENT) || self.map == "")
		return;
	if (time < other.no_exit_until)
	{
		other.no_exit_until = time + 0.3;
		return;
	}
	if (self.landmark != "")
	{
		forceinfokey(world, "spot", self.landmark);
		mark = find(world, targetname, self.landmark);
		if (mark != world)
			other.left_by = mark;
	}
	else
		forceinfokey(world, "spot", self.netname);
	changelevel(self.map);
};

void() trigger_changelevel =
{
	be_trigger();
	self.touch = leave;
};

// What calls it in the game leads out here.
void() find_ways_out =
{
	local entity e;

	if (self.targetname != "")
	{
		for (e = find(world, target, self.targetname); e != world; e = find(e, target, self.targetname))
		{
			e.map = self.map;
			e.netname = self.netname;
			e.touch = leave;
			if (e.solid == SOLID_NOT)
				e.solid = SOLID_TRIGGER;
			setorigin(e, e.origin);
		}
	}
	remove(self);
};

// Quake II writes `*unit$spot`, where the star is for a new unit, and can have a film before a `+`.
void() target_changelevel =
{
	local string to;
	local float at;

	to = self.map;
	at = strstrofs(to, "+");
	if (at >= 0)
		to = strzone(substring(to, at + 1, strlen(to)));
	if (substring(to, 0, 1) == "*")
		to = strzone(substring(to, 1, strlen(to)));
	at = strstrofs(to, "$");
	if (at >= 0)
	{
		self.netname = strzone(substring(to, at + 1, strlen(to)));
		to = strzone(substring(to, 0, at));
	}
	// The last one leads to a film or to a picture.
	if (strstrofs(to, ".") >= 0)
	{
		remove(self);
		return;
	}
	self.map = to;
	self.think = find_ways_out;
	self.nextthink = time + 0.3;
};

float(string name, string start) begins = { return substring(name, 0, strlen(start)) == start; };

// All that has no function above. A wall is a wall whatever else it does, and what has no model isn't there.
void() SV_OnEntityNoSpawnFunction =
{
	if (substring(self.model, 0, 1) != "*")
	{
		remove(self);
		return;
	}
	if (begins(self.classname, "trigger_"))
	{
		// It may turn out to lead to another level.
		if (self.target == "")
		{
			remove(self);
			return;
		}
		be_trigger();
		self.solid = SOLID_NOT;
		return;
	}
	// The rest that a mapper sees and a player doesn't.
	if (begins(self.classname, "env_") || begins(self.classname, "func_areaportal") || begins(self.classname, "func_killbox")
		|| begins(self.classname, "func_mortar") || begins(self.classname, "func_monsterclip") || begins(self.classname, "func_friction")
		|| begins(self.classname, "func_bomb") || begins(self.classname, "func_buyzone") || begins(self.classname, "func_hostage")
		|| begins(self.classname, "func_escape") || begins(self.classname, "func_vip"))
	{
		remove(self);
		return;
	}
	be_solid();
};
