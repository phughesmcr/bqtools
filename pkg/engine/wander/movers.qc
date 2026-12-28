// SPDX-License-Identifier: GPL-2.0-or-later
// Follows subs.qc, doors.qc, plats.qc and misc.qc in Quake's QuakeC, and g_func.c in Quake 2.
// Copyright id Software and others: see COPYRIGHT.

// Doors, lifts and trains. In the game a button, a trigger or a monster's death starts most of them, and here nothing of that
// goes on. So a door opens for whoever comes near.

.float speed, lip, height, wait, distance;
.float rendermode, renderamt;

float START_OPEN = 1;

// Breaks what's in front of whoever fires.
.float breaks;

float SHUT = 0;
float OPENING = 1;
float OPEN = 2;
float CLOSING = 3;

.float state;
.vector shut_at, open_at, goes_to;
// Whether it turns, so that the three above are angles.
.float turns;
// When a door may shut again.
.float held_until;
.void() arrive;
// Whether it goes on at once from where it arrives.
.float goes_through;

// Shows a brush model the way that Half-Life's keys say. All but the plain way can hide it.
void() show =
{
	setmodel(self, self.model);
	if (self.rendermode == 0)
		return;
	if (self.renderamt <= 0)
	{
		self.alpha = -1;
		return;
	}
	if (self.rendermode == 4)
		return;
	self.alpha = self.renderamt / 255;
	if (self.rendermode == 3 || self.rendermode == 5)
		self.effects = self.effects | EF_ADDITIVE;
};

// What most of them have as their angles is where they move to, or nothing.
void() be_solid =
{
	self.angles = '0 0 0';
	self.solid = SOLID_BSP;
	self.movetype = MOVETYPE_PUSH;
	show();
};

void() travel_done =
{
	self.velocity = self.avelocity = '0 0 0';
	if (self.turns)
		self.angles = self.goes_to;
	else
		setorigin(self, self.goes_to);
	self.nextthink = -1;
	if (!self.goes_through)
		comes_to_rest();
	self.arrive();
};

// Takes `self` to a place, or to angles if it turns.
void(vector to, void() then) travel =
{
	local vector way;
	local float takes;

	self.goes_to = to;
	self.arrive = then;
	self.think = travel_done;
	if (self.turns)
		way = to - self.angles;
	else
		way = to - self.origin;
	takes = vlen(way) / self.speed;
	if (takes < 0.05)
	{
		self.velocity = self.avelocity = '0 0 0';
		self.nextthink = self.ltime + 0.05;
		return;
	}
	if (self.turns)
		self.avelocity = way * (1 / takes);
	else
		self.velocity = way * (1 / takes);
	self.nextthink = self.ltime + takes;
	sets_off();
};

void() door_is_shut = { self.state = SHUT; };

void() door_shuts =
{
	if (time < self.held_until)
	{
		self.nextthink = self.ltime + 0.2;
		return;
	}
	self.state = CLOSING;
	travel(self.shut_at, door_is_shut);
};

void() door_is_open =
{
	self.state = OPEN;
	if (self.wait < 0)
		return;
	self.think = door_shuts;
	self.nextthink = self.ltime + 0.2;
};

void() door_opens =
{
	if (self.state == OPEN || self.state == OPENING)
		return;
	self.state = OPENING;
	travel(self.open_at, door_is_open);
};

// One that opens waits for whoever is in its way, and one that shuts opens again.
void() door_blocked =
{
	if (self.state == CLOSING)
		door_opens();
};

void() near_door =
{
	if (!(other.flags & FL_CLIENT))
		return;
	self = self.owner;
	self.held_until = time + 2;
	door_opens();
};

// Looks out for who comes into a space.
void(vector low, vector high, void() then) watch =
{
	local entity field;

	field = spawn();
	field.owner = self;
	field.solid = SOLID_TRIGGER;
	field.touch = then;
	setorigin(field, '0 0 0');
	setsize(field, low, high);
};

float(entity a, entity b) go_together =
{
	if (a.team && a.team == b.team)
		return TRUE;
	return a.absmin_x <= b.absmax_x + 1 && a.absmin_y <= b.absmax_y + 1 && a.absmin_z <= b.absmax_z + 1
		&& a.absmax_x + 1 >= b.absmin_x && a.absmax_y + 1 >= b.absmin_y && a.absmax_z + 1 >= b.absmin_z;
};

// Whether a door belongs to one that the search has found so far.
.float is_found;

// Doors that touch open together, so each has the space around all of them to look out for.
void() watch_door =
{
	local entity e, found;
	local vector low, high;
	local float is_more;

	for (e = nextent(world); e != world; e = nextent(e))
		e.is_found = e == self;
	low = self.absmin;
	high = self.absmax;
	do
	{
		is_more = FALSE;
		for (found = nextent(world); found != world; found = nextent(found))
		{
			if (!found.is_found)
				continue;
			for (e = find(world, classname, self.classname); e != world; e = find(e, classname, self.classname))
			{
				if (e.is_found || !go_together(found, e))
					continue;
				e.is_found = is_more = TRUE;
				if (e.absmin_x < low_x) low_x = e.absmin_x;
				if (e.absmin_y < low_y) low_y = e.absmin_y;
				if (e.absmin_z < low_z) low_z = e.absmin_z;
				if (e.absmax_x > high_x) high_x = e.absmax_x;
				if (e.absmax_y > high_y) high_y = e.absmax_y;
				if (e.absmax_z > high_z) high_z = e.absmax_z;
			}
		}
	} while (is_more);

	watch(low - '60 60 8', high + '60 60 8', near_door);
};

// A door as wide as a room that goes up or down is a lift. It doesn't wait by the way that players come, but goes to its other
// end when somebody steps on it, and stays there. Once it has carried someone, it also comes to whoever waits at an end.
.float is_lift, has_carried;
// Whether it runs on rails and knows where.
.float is_car;

void() lift_is_open = { self.state = OPEN; };

void() lift_goes =
{
	if (self.state == SHUT || self.state == CLOSING)
	{
		self.state = OPENING;
		travel(self.open_at, lift_is_open);
		return;
	}
	self.state = CLOSING;
	travel(self.shut_at, door_is_shut);
};

// Whether two are parts of one lift.
float(entity a, entity b) is_same_lift =
{
	if (a == b)
		return TRUE;
	return a.is_lift && b.is_lift && a.targetname != "" && a.targetname == b.targetname;
};

// Sends all parts of a lift that stands still.
void(entity lift) send_lift =
{
	local entity e;

	if (lift.state == OPENING || lift.state == CLOSING)
		return;
	for (e = find(world, classname, "func_door"); e != world; e = find(e, classname, "func_door"))
	{
		if (!is_same_lift(lift, e))
			continue;
		self = e;
		lift_goes();
	}
};

// Whoever pushes against it may just want to get past.
void() lift_touch =
{
	if (other.flags & FL_CLIENT && !is_same_lift(other.groundentity, self))
		send_lift(self);
};

void() call_lift =
{
	if (other.flags & FL_CLIENT && self.owner.has_carried && self.owner.state != self.state && !is_same_lift(other.groundentity, self.owner))
		send_lift(self.owner);
};

// The space in which someone waits at one end of a lift.
void(vector at, float end) watch_lift =
{
	local entity field;

	field = spawn();
	field.owner = self;
	field.state = end;
	field.solid = SOLID_TRIGGER;
	field.touch = call_lift;
	at = at - self.origin;
	setorigin(field, '0 0 0');
	setsize(field, at + self.absmin - '60 60 0', at + self.absmax + '60 60 0' + '0 0 1' * (72 - self.size_z));
};

void() start_lift =
{
	self.is_lift = TRUE;
	self.touch = lift_touch;
	self.blocked = lift_goes;
	// The two spaces have to be apart.
	if (vlen(self.open_at - self.shut_at) > 80)
	{
		watch_lift(self.shut_at, SHUT);
		watch_lift(self.open_at, OPEN);
	}
	if (self.spawnflags & START_OPEN)
	{
		self.state = OPEN;
		setorigin(self, self.open_at);
	}
};

// A door that is open from the start only ever shuts for a reason, so it stays.
void() start_door =
{
	self.state = SHUT;
	self.blocked = door_blocked;
	if (self.speed <= 0)
		self.speed = 100;
	if (self.classname == "func_door" && self.solid == SOLID_BSP && self.open_at_z != self.shut_at_z && self.size_x >= 64 && self.size_y >= 64)
	{
		door_sounds();
		start_lift();
		return;
	}
	if (self.spawnflags & START_OPEN)
	{
		if (self.turns)
			self.angles = self.open_at;
		else
			setorigin(self, self.open_at);
		return;
	}
	door_sounds();
	self.think = watch_door;
	self.nextthink = self.ltime + 0.2;
};

// How far one gets that moves by its own size.
float() own_way = { return fabs(self.movedir_x * self.size_x) + fabs(self.movedir_y * self.size_y) + fabs(self.movedir_z * self.size_z) - self.lip; };

void() func_door =
{
	set_movedir();
	be_solid();
	// Half-Life makes water that rises this way.
	if (self.skin < 0)
		return;
	if (is_half_life && self.spawnflags & 8)
		self.solid = SOLID_NOT;
	if (!is_half_life && !self.lip)
		self.lip = 8;
	self.shut_at = self.origin;
	self.open_at = self.origin + self.movedir * own_way();
	start_door();
};

// What most of them turn about, as their keys say.
vector() turning_axis =
{
	if (self.spawnflags & 64)
		return '0 0 1';
	if (self.spawnflags & 128)
		return '1 0 0';
	return '0 1 0';
};

void() func_door_rotating =
{
	local vector axis, from;

	from = self.angles;
	be_solid();
	self.angles = from;
	if (is_half_life && self.spawnflags & 8)
		self.solid = SOLID_NOT;
	axis = turning_axis();
	if (self.spawnflags & 2)
		axis = axis * -1;
	if (!self.distance)
		self.distance = 90;
	self.turns = TRUE;
	// What the story tips over, such as a pillar. A shot clears the way.
	if (is_half_life && self.classname == "func_door_rotating" && self.targetname != "" && self.wait < 0 && self.spawnflags & 192
		&& !(self.spawnflags & START_OPEN))
	{
		self.breaks = TRUE;
		return;
	}
	self.shut_at = self.angles;
	self.open_at = self.angles + axis * self.distance;
	start_door();
};

// This one follows a wheel that somebody turns. Here it opens as any other.
void() momentary_door = { func_door(); };

// Turns a wheel, and what else has its name with it.
void() near_wheel =
{
	local entity e, wheel;

	if (!(other.flags & FL_CLIENT))
		return;
	wheel = self.owner;
	for (e = find(world, classname, wheel.classname); e != world; e = find(e, classname, wheel.classname))
	{
		if (e != wheel && (wheel.targetname == "" || e.targetname != wheel.targetname))
			continue;
		self = e;
		door_opens();
	}
};

void() watch_wheel = { watch(self.absmin - '40 40 8', self.absmax + '40 40 8', near_wheel); };

// A wheel to turn, or something large that turns with one, such as a bridge. It stays as it is then, so that there's a way across.
void() momentary_rot_button =
{
	local float only_follows;

	only_follows = self.spawnflags & 1;
	self.spawnflags = self.spawnflags & 194;
	func_door_rotating();
	self.wait = -1;
	self.think = watch_wheel;
	if (only_follows)
		self.nextthink = -1;
};

// In the game it goes back first and to the side then. Here it goes there at once.
void() func_door_secret =
{
	local float side, far;

	makevectors(self.angles);
	be_solid();
	side = 1;
	if (self.spawnflags & 2)
		side = -1;
	if (self.spawnflags & 4)
	{
		v_right = v_up * -1;
		side = 1;
	}
	far = fabs(v_right * self.size);
	self.shut_at = self.origin;
	self.open_at = self.origin + v_forward * fabs(v_forward * self.size) + v_right * side * far;
	self.spawnflags = 0;
	start_door();
};

void() plat_is_down = { self.state = SHUT; };

void() plat_goes_down =
{
	self.state = CLOSING;
	travel(self.shut_at, plat_is_down);
};

void() plat_is_up =
{
	self.state = OPEN;
	self.think = plat_goes_down;
	self.nextthink = self.ltime + 3;
};

void() plat_goes_up =
{
	self.state = OPENING;
	travel(self.open_at, plat_is_up);
};

void() plat_blocked =
{
	if (self.state == CLOSING)
		plat_goes_up();
	else if (self.state == OPENING)
		plat_goes_down();
};

void() on_plat =
{
	if (!(other.flags & FL_CLIENT))
		return;
	self = self.owner;
	if (self.state == SHUT)
		plat_goes_up();
	else if (self.state == OPEN)
		self.nextthink = self.ltime + 1;
};

void() func_plat =
{
	local entity field;
	local vector low, high;

	be_solid();
	if (!is_half_life && !self.lip)
		self.lip = 8;
	if (is_half_life && !self.height)
		self.lip = 8;
	if (!self.height)
		self.height = self.size_z - self.lip;
	if (self.speed <= 0)
		self.speed = 200;
	self.open_at = self.shut_at = self.origin;
	self.shut_at_z = self.origin_z - self.height;
	self.blocked = plat_blocked;
	plat_sounds();
	setorigin(self, self.shut_at);

	// Whoever steps on it below, or stands on it above, is in this. The part that doesn't go up may be a cabin.
	low = self.absmin + '25 25 0';
	high = self.absmax - '25 25 0';
	low_z = self.absmax_z - 8;
	if (self.lip > 8)
		low_z = self.absmax_z - self.lip;
	high_z = self.absmax_z + self.height + 8;
	if (high_x <= low_x)
	{
		low_x = (self.absmin_x + self.absmax_x) / 2;
		high_x = low_x + 1;
	}
	if (high_y <= low_y)
	{
		low_y = (self.absmin_y + self.absmax_y) / 2;
		high_y = low_y + 1;
	}
	field = spawn();
	field.owner = self;
	field.solid = SOLID_TRIGGER;
	field.touch = on_plat;
	setorigin(field, '0 0 0');
	setsize(field, low, high);
};

void() func_platrot = { func_plat(); };

// Where a train has to be at a corner. Half-Life takes its middle there.
vector(entity corner) train_place =
{
	if (is_half_life)
		return corner.origin - (self.mins + self.maxs) * 0.5;
	return corner.origin - self.mins;
};

// Whether it never leaves its first corner.
.float stays;

void() train_goes_on =
{
	local entity corner;

	corner = find(world, targetname, self.target);
	if (self.target == "" || corner == world)
	{
		comes_to_rest();
		return;
	}
	self.target = corner.target;
	self.wait = corner.wait;
	self.goes_through = !self.wait;
	if (corner.speed > 0)
		self.speed = corner.speed;
	travel(train_place(corner), train_arrives);
};

void() train_arrives =
{
	self.think = train_goes_on;
	// Some wait to be called, which nobody does.
	if (self.wait < 0)
		self.wait = 3;
	self.nextthink = self.ltime + 0.05 + self.wait;
};

void() train_starts =
{
	local entity corner;

	corner = find(world, targetname, self.target);
	if (self.target == "" || corner == world)
		return;
	self.target = corner.target;
	setorigin(self, train_place(corner));
	if (!self.stays)
		train_goes_on();
};

// Whether anything in the level calls something of that name.
float(string name) is_called;

// One with a name waits for that in the game, and here it starts by itself. But one that nobody ever calls stays where
// it is, such as the lift in which Half-Life's training starts. Quake II has a flag for those that don't wait.
void() train_looks_out =
{
	if (self.targetname != "" && (is_half_life || !(self.spawnflags & 1)))
		self.stays = !is_called(self.targetname);
	self.think = train_starts;
	self.nextthink = self.ltime + 0.2;
};

void() func_train =
{
	be_solid();
	if (self.speed <= 0)
		self.speed = 100;
	train_sounds();
	self.think = train_looks_out;
	self.nextthink = self.ltime + 0.1;
};

void() path_corner = {};
void() path_track = {};

// The next stop of a railway car, or the one before if it goes back.
.float goes_back;
entity(entity stop, float back) next_stop =
{
	local entity before;

	if (back)
	{
		// The car itself also names its first stop.
		for (before = find(world, target, stop.targetname); before != world; before = find(before, target, stop.targetname))
			if (before.classname == "path_track")
				return before;
		return world;
	}
	if (stop.target == "")
		return world;
	return find(world, targetname, stop.target);
};

vector(entity stop) car_place = { return stop.origin + '0 0 1' * self.height; };

// Which way a car stands at a stop. They are made facing west.
vector(entity stop) car_angles =
{
	local entity ahead;
	local vector way, to;

	ahead = next_stop(stop, FALSE);
	way = ahead.origin - stop.origin;
	if (ahead == world)
		way = stop.origin - next_stop(stop, TRUE).origin;
	to = '0 0 0';
	to_y = vectoyaw(way) + 180;
	return to;
};

.entity stop;

void() car_goes_on =
{
	local entity to;
	local vector way, turn;
	local float takes;

	setorigin(self, car_place(self.stop));
	self.angles = car_angles(self.stop);
	self.velocity = self.avelocity = '0 0 0';
	to = next_stop(self.stop, self.goes_back);
	if (to == world)
	{
		self.goes_back = !self.goes_back;
		self.state = SHUT;
		comes_to_rest();
		return;
	}
	sets_off();
	self.stop = to;
	way = car_place(to) - self.origin;
	turn = car_angles(to) - self.angles;
	if (turn_y > 180)
		turn_y = turn_y - 360;
	else if (turn_y < -180)
		turn_y = turn_y + 360;
	takes = vlen(way) / self.speed;
	if (takes < 0.05)
		takes = 0.05;
	self.velocity = way * (1 / takes);
	self.avelocity = turn * (1 / takes);
	self.think = car_goes_on;
	self.nextthink = self.ltime + takes;
};

void() car_starts =
{
	self.stop = find(world, targetname, self.target);
	if (self.target == "" || self.stop == world)
		return;
	setorigin(self, car_place(self.stop));
	self.angles = car_angles(self.stop);
	self.is_car = TRUE;
};

// A railway car. In the game a player drives it. Here it goes to the end of its track with whoever steps on it, and back the next
// time.
void() func_tracktrain =
{
	be_solid();
	if (self.spawnflags & 8)
		self.solid = SOLID_NOT;
	if (self.speed <= 0)
		self.speed = 100;
	car_sounds();
	self.think = car_starts;
	self.nextthink = self.ltime + 0.3;
};

// Swings about `open_at`, fastest there.
void() swing =
{
	local float step;

	step = self.speed * self.speed / fabs(self.distance) * 0.1;
	if ((self.open_at - self.angles) * self.movedir < 0)
		step = -step;
	self.avelocity = self.avelocity + self.movedir * step;
	self.nextthink = self.ltime + 0.1;
};

// Swings if it does so from the start, and for good.
.float damp;
void() func_pendulum =
{
	local vector from;

	from = self.angles;
	be_solid();
	self.angles = from;
	if (self.spawnflags & 8)
		self.solid = SOLID_NOT;
	self.movedir = turning_axis();
	self.open_at = from + self.movedir * self.distance * 0.5;
	if (!(self.spawnflags & 1) || self.damp || !self.distance)
		return;
	if (!self.speed)
		self.speed = 100;
	self.think = swing;
	self.nextthink = self.ltime + 0.1;
};

void() keep_turning = { self.nextthink = self.ltime + 1000; };

// Turns if it does so from the start.
void() func_rotating =
{
	local vector axis, from;

	from = self.angles;
	be_solid();
	self.angles = from;
	if (is_half_life && self.spawnflags & 64)
		self.solid = SOLID_NOT;
	axis = '0 1 0';
	if (self.spawnflags & 4)
		axis = '0 0 1';
	else if (self.spawnflags & 8)
		axis = '1 0 0';
	if (self.spawnflags & 2)
		axis = axis * -1;
	if (!(self.spawnflags & 1))
		return;
	if (self.speed <= 0)
		self.speed = 100;
	self.avelocity = axis * self.speed;
	if (is_half_life)
		fan_sounds();
	self.think = keep_turning;
	self.nextthink = self.ltime + 1000;
};
