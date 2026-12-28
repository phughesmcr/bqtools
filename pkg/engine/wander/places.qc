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

// Quake and Quake II leave some things out by how hard the game is. In Half-Life the same flags say something else.
void(void() makes) CheckSpawn =
{
	local float hardness, leaves_out;

	hardness = cvar("skill");
	leaves_out = 512;
	if (hardness < 0.5)
		leaves_out = 256;
	else if (hardness > 1.5)
		leaves_out = 1024;
	if (!is_half_life && self.spawnflags & leaves_out)
		remove(self);
	else
		makes();
};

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
	local vector at;

	at = to.origin + '0 0 1';
	// In Half-Life that's the place for the feet, and not for the middle.
	if (is_half_life)
		at_z = at_z - e.mins_z;
	setorigin(e, at);
	e.angles = e.v_angle = to.angles;
	e.fixangle = TRUE;
	e.velocity = '0 0 0';
	e.flags = e.flags - (e.flags & FL_ONGROUND);
};

// These two only tell others what to do. The first may wait for what the player does in another level.
void() trigger_auto = {};
.string globalstate;
.string calls;
void() multi_manager = { self.calls = strzone(__fullspawndata); };

// Whether the start of a level calls something itself, and doesn't wait for what another level does.
float(string name) comes_at_start =
{
	local entity e;

	for (e = find(world, classname, "trigger_auto"); e != world; e = find(e, classname, "trigger_auto"))
		if (e.target == name && e.globalstate == "")
			return TRUE;
	return FALSE;
};

// Whether it does so itself or through others. Those have a key for each that they call.
float(string name, float steps) comes_by_itself =
{
	local entity e;
	local string key;

	if (steps > 8)
		return FALSE;
	if (comes_at_start(name))
		return TRUE;
	key = strcat("\t\"", name, "\" ");
	for (e = find(world, classname, "multi_manager"); e != world; e = find(e, classname, "multi_manager"))
		if (e.targetname != "" && strstrofs(e.calls, key) >= 0)
			if (comes_by_itself(e.targetname, steps + 1))
				return TRUE;
	return FALSE;
};

void() goes_away = { remove(self); };

// Half-Life's sounds of a place. One that's silent at first is heard if the start of the level turns it on.
void() ambient_starts =
{
	local float reach;

	if (!(self.spawnflags & 16) || (self.targetname != "" && comes_at_start(self.targetname)))
	{
		reach = 768;
		if (self.spawnflags & 1)
			reach = 0;
		else if (self.spawnflags & 2)
			reach = 512;
		else if (self.spawnflags & 8)
			reach = 1280;
		goes_on_at(self.origin, self.message, self.health, reach);
	}
	remove(self);
};

void() ambient_generic =
{
	self.think = ambient_starts;
	self.nextthink = time + 0.2;
	// It plays once each time that something calls it.
	if (self.spawnflags & 32)
		self.think = goes_away;
};

// What else has names of what it calls, for when a monster dies, a train gets somewhere or a door shuts.
.string pathtarget, deathtarget, combattarget, TriggerTarget;

float(string name) is_called =
{
	local entity e;
	local string key;

	key = strcat("\t\"", name, "\" ");
	for (e = nextent(world); e != world; e = nextent(e))
	{
		if (e.target == name || e.pathtarget == name || e.deathtarget == name || e.combattarget == name)
			return TRUE;
		if (e.TriggerTarget == name || e.message == name || e.netname == name)
			return TRUE;
		if (e.calls != "" && strstrofs(e.calls, key) >= 0)
			return TRUE;
	}
	return FALSE;
};

// Half-Life's teleporters can wait for others to turn them on. That may be the end of the game, which doesn't come here.
.string master;

void() teleport_touch =
{
	local entity to;

	if (!(other.flags & FL_CLIENT))
		return;
	if (self.master != "")
	{
		if (!comes_by_itself(self.master, 0))
		{
			remove(self);
			return;
		}
		self.master = "";
	}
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

// In the game they move for whoever pushes them. Here a shot gets them out of the way.
void() func_pushable = { func_breakable(); };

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
	if (is_half_life && self.spawnflags & 2)
		return;
	self.touch = push_touch;
};

// The mark of this name. What goes to the other level with the player has the name too.
entity(string name) find_mark =
{
	local entity mark;

	for (mark = find(world, targetname, name); mark != world; mark = find(mark, targetname, name))
		if (mark.classname == "info_landmark")
			return mark;
	return world;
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
		mark = find_mark(self.landmark);
		if (mark != world)
			other.left_by = mark;
	}
	else
		forceinfokey(world, "spot", self.netname);
	changelevel(self.map);
};

void() trigger_transition = { be_trigger(); };

// Half-Life's lifts between two levels: the way out is somewhere in the ceiling, for a button to call. The space that goes to the
// other level with the player is the cabin, and leads there at once.
void() find_cabin =
{
	local entity e;

	for (e = find(world, classname, "trigger_transition"); e != world; e = find(e, classname, "trigger_transition"))
	{
		if (e.targetname != self.landmark || vlen(e.size) > 600)
			continue;
		e.map = self.map;
		e.landmark = self.landmark;
		e.touch = leave;
		remove(self);
		return;
	}
};

void() trigger_changelevel =
{
	be_trigger();
	self.touch = leave;
	if (!is_half_life)
		return;
	if (self.targetname != "" && self.landmark != "")
	{
		self.think = find_cabin;
		self.nextthink = time + 0.3;
		return;
	}
	// It waits to be called, but has no name.
	if (self.spawnflags & 2)
		remove(self);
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

// All that has no function above. A wall is a wall whatever else it does, and what has no model isn't there, once the
// trains have looked for what calls them.
void() SV_OnEntityNoSpawnFunction =
{
	if (substring(self.model, 0, 1) != "*")
	{
		self.think = goes_away;
		self.nextthink = time + 0.2;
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
