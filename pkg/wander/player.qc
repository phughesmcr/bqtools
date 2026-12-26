// SPDX-License-Identifier: GPL-2.0-or-later
// Follows client.qc and player.qc in Quake's QuakeC, and pmove.c in Quake 2. Copyright id Software and others: see COPYRIGHT.

// Whoever looks around. Nothing hurts them.

vector stands_low, stands_high, crouches_low, crouches_high;
float stands_eyes, crouches_eyes;

.float is_crouched;

void() set_sizes =
{
	if (is_half_life)
	{
		stands_low = '-16 -16 -36';
		stands_high = '16 16 36';
		stands_eyes = 28;
		crouches_low = '-16 -16 -18';
		crouches_high = '16 16 18';
		crouches_eyes = 12;
		return;
	}
	stands_low = crouches_low = '-16 -16 -24';
	stands_high = '16 16 32';
	stands_eyes = 22;
	crouches_high = '16 16 4';
	crouches_eyes = -2;
};

void() stand =
{
	self.is_crouched = FALSE;
	self.maxspeed = 0;
	self.view_ofs = '0 0 0';
	self.view_ofs_z = stands_eyes;
	setsize(self, stands_low, stands_high);
};

void() crouch =
{
	if (self.is_crouched)
		return;
	self.is_crouched = TRUE;
	self.maxspeed = 107;
	self.view_ofs_z = crouches_eyes;
	setsize(self, crouches_low, crouches_high);
	// The feet stay on the floor, and come up in the air.
	if (self.flags & FL_ONGROUND)
		setorigin(self, self.origin - '0 0 1' * (crouches_low_z - stands_low_z));
};

void() SetNewParms = { parm1 = 0; };

void() SetChangeParms =
{
	local vector from;

	parm1 = 0;
	if (self.left_by == world)
		return;
	from = self.origin - self.left_by.origin;
	parm1 = 1;
	parm2 = from_x;
	parm3 = from_y;
	parm4 = from_z;
	parm5 = self.v_angle_y;
	parm6 = self.is_crouched;
};

// The start with the name that the last level gave, or else one without a name, or any at all.
entity() find_start =
{
	local entity e, any;

	any = world;
	for (e = find(world, classname, "info_player_start"); e != world; e = find(e, classname, "info_player_start"))
	{
		if (e.targetname == spot)
			return e;
		if (any == world || (any.targetname != "" && e.targetname == ""))
			any = e;
	}
	return any;
};

void() PutClientInServer =
{
	local entity start;
	local vector at;

	set_sizes();
	self.classname = "player";
	self.health = self.max_health = 100;
	self.solid = SOLID_SLIDEBOX;
	self.movetype = MOVETYPE_WALK;
	self.flags = FL_CLIENT;
	self.no_exit_until = time + 0.3;
	self.stood_on = self;
	stand();

	start = world;
	if (parm1 && spot != "")
		start = find_mark(spot);
	if (start != world)
	{
		at_x = parm2;
		at_y = parm3;
		at_z = parm4;
		at = at + start.origin;
		if (parm6)
			crouch();
		tracebox(at, self.mins, self.maxs, at, FALSE, self);
		if (!trace_startsolid)
		{
			setorigin(self, at);
			self.angles = '0 0 0';
			self.angles_y = parm5;
			self.v_angle = self.angles;
			self.fixangle = TRUE;
			return;
		}
	}
	stand();
	start = find_start();
	setorigin(self, start.origin + '0 0 1');
	self.angles = self.v_angle = start.angles;
	self.fixangle = TRUE;
};

void() ClientConnect = { centerprint(self, "This level is for looking around.\nThere's no game in it."); };
void() ClientDisconnect = {};
void() ClientKill = { PutClientInServer(); };
void() StartFrame = {};

void() get_up =
{
	local vector to;

	if (!self.is_crouched)
		return;
	to = self.origin;
	if (self.flags & FL_ONGROUND)
		to_z = to_z + crouches_low_z - stands_low_z;
	tracebox(to, stands_low, stands_high, to, FALSE, self);
	if (trace_startsolid)
		return;
	stand();
	setorigin(self, to);
};

void() jump =
{
	if (self.waterlevel >= 2)
	{
		self.velocity_z = 100;
		return;
	}
	if (!(self.flags & FL_ONGROUND) || !(self.flags & FL_JUMPRELEASED))
		return;
	self.flags = self.flags - FL_JUMPRELEASED - FL_ONGROUND;
	self.velocity_z = self.velocity_z + 270;
};

// Climbs out of the water where there's a wall at the waist and none at the eyes.
void() climb_out =
{
	local vector from, to;

	makevectors(self.angles);
	from = self.origin;
	from_z = from_z + 8;
	v_forward_z = 0;
	v_forward = normalize(v_forward);
	to = from + v_forward * 24;
	traceline(from, to, TRUE, self);
	if (trace_fraction == 1)
		return;
	from_z = from_z + self.maxs_z - 8;
	to = from + v_forward * 24;
	self.movedir = trace_plane_normal * -50;
	traceline(from, to, TRUE, self);
	if (trace_fraction < 1)
		return;
	self.flags = self.flags | FL_WATERJUMP;
	self.velocity_z = 225;
	self.flags = self.flags - (self.flags & FL_JUMPRELEASED);
	self.teleport_time = time + 2;
};

// Quake II's ladders are in the walls of the world, and the player has to look at them.
void() look_for_ladder =
{
	local vector ahead, turn;

	turn = '0 0 0';
	turn_y = self.v_angle_y;
	makevectors(turn);
	ahead = self.origin + v_forward * 20;
	if (pointcontents(ahead) != CONTENT_LADDER)
	{
		ahead_z = ahead_z + self.mins_z + 2;
		if (pointcontents(ahead) != CONTENT_LADDER)
			return;
	}
	self.ladder_way = v_forward;
	self.ladder_until = time + 0.05;
};

// Climbs with the keys for walking: towards the ladder is up, and away from it is down. It's the other way round for whoever
// looks down.
void() climb =
{
	local vector turn, wish;
	local float up;

	turn = '0 0 0';
	turn_y = self.v_angle_y;
	makevectors(turn);
	wish = v_forward * self.movement_x + v_right * self.movement_y;
	up = wish * self.ladder_way;
	wish = (wish - self.ladder_way * up) * (100 / (vlen(wish) + 1));
	if (self.v_angle_x > 30)
		up = -up;
	up = up + self.movement_z;

	// Whoever stands below it can walk away.
	if (up <= 0)
	{
		tracebox(self.origin, self.mins, self.maxs, self.origin - '0 0 2', FALSE, self);
		if (trace_fraction < 1)
		{
			self.movetype = MOVETYPE_WALK;
			return;
		}
	}
	self.movetype = MOVETYPE_FLY;
	self.flags = self.flags - (self.flags & FL_ONGROUND);
	if (self.button2 && self.flags & FL_JUMPRELEASED)
	{
		self.flags = self.flags - FL_JUMPRELEASED;
		self.movetype = MOVETYPE_WALK;
		self.velocity = self.ladder_way * -200 + '0 0 100';
		self.ladder_until = 0;
		self.held_until = time + 0.4;
		return;
	}
	self.velocity = wish + self.ladder_way * 25;
	if (up > 20)
		self.velocity_z = 200;
	else if (up < -20)
		self.velocity_z = -200;
	else
		self.velocity = wish;
};

// Whether this program has the player fly, on a ladder. A cheat can do so too.
.float is_climbing;

void() break_things =
{
	local vector from;

	makevectors(self.v_angle);
	from = self.origin + self.view_ofs;
	traceline(from, from + v_forward * 128, FALSE, self);
	if (trace_ent.breaks)
		remove(trace_ent);
};

// What a player stood on last.
.entity stood_on;

// Sends the lift that a player steps on. One that they come in on waits until they have been off it.
void() step_on_lift =
{
	local entity before, player;

	if (!(self.flags & FL_ONGROUND) || self.groundentity == self.stood_on)
		return;
	before = self.stood_on;
	self.stood_on = self.groundentity;
	if (self.groundentity.is_car && self.groundentity.state == SHUT)
	{
		player = self;
		self = self.groundentity;
		self.state = OPENING;
		car_goes_on();
		self = player;
		return;
	}
	if (!self.groundentity.is_lift)
		return;
	self.groundentity.has_carried = TRUE;
	if (before == self || is_same_lift(before, self.groundentity))
		return;
	player = self;
	send_lift(self.groundentity);
	self = player;
};

void() PlayerPreThink =
{
	// Out of the level, there's nothing to land on.
	if (self.velocity_z < -3000)
	{
		self.velocity = '0 0 0';
		PutClientInServer();
		return;
	}
	step_on_lift();
	if (self.button0)
		break_things();
	if (self.movement_z < 0 && self.waterlevel < 2)
		crouch();
	else
		get_up();

	if (self.is_climbing)
	{
		self.is_climbing = FALSE;
		if (self.movetype == MOVETYPE_FLY)
			self.movetype = MOVETYPE_WALK;
	}
	if (self.movetype != MOVETYPE_WALK)
		return;
	if (self.waterlevel == 2 && !(self.flags & FL_WATERJUMP))
		climb_out();
	if (!is_half_life)
		look_for_ladder();
	if (time < self.ladder_until && time >= self.held_until)
	{
		climb();
		self.is_climbing = self.movetype == MOVETYPE_FLY;
		if (self.is_climbing)
			return;
	}
	if (self.button2)
		jump();
	else
		self.flags = self.flags | FL_JUMPRELEASED;
};

void() PlayerPostThink = {};
