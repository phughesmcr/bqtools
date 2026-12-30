// A player who walks, jumps, swims, climbs out of water and fires rockets. The numbers are those of Quake's game.


void() PutClientInServer =
{
	self.classname = "player";
	self.health = 100;
	self.solid = SOLID_SLIDEBOX;
	self.movetype = MOVETYPE_WALK;
	self.view_ofs = '0 0 22';
	setsize(self, '-16 -16 -24', '16 16 32');
	setorigin(self, '0 0 25');
};

// Everyone near is thrown away from the rocket, the harder the nearer.
void() rocket_touch =
{
	local entity who;
	local float force;
	if (other == self.owner) return;
	for (who = findradius(self.origin, 160); who; who = who.chain)
	{
		if (who.movetype != MOVETYPE_WALK) continue;
		force = 120 - 0.5 * vlen(self.origin - (who.origin + (who.mins + who.maxs) * 0.5));
		if (who == self.owner) force = force * 0.5;
		if (force > 0) who.velocity += normalize(who.origin - self.origin) * force * 8;
	}
	remove(self);
};

// Where the rockets of a player go, from up and down to the side.
.vector aim;

void() fire_rocket =
{
	local entity rocket = spawn();
	makevectors(self.aim);
	rocket.owner = self;
	rocket.classname = "rocket";
	rocket.movetype = MOVETYPE_FLYMISSILE;
	rocket.solid = SOLID_BBOX;
	rocket.velocity = v_forward * 1000;
	rocket.touch = rocket_touch;
	setsize(rocket, '0 0 0', '0 0 0');
	setorigin(rocket, self.origin + v_forward * 8 + '0 0 16');
};

// Swims against a wall that ends just above the water, and climbs over it.
void() climb_out =
{
	local vector from = self.origin + '0 0 8';
	makevectors([0, self.angles_y, 0]);
	traceline(from, from + v_forward * 24, TRUE, self);
	if (trace_fraction == 1) return;
	self.movedir = trace_plane_normal * -50;
	from_z += 24;
	traceline(from, from + v_forward * 24, TRUE, self);
	if (trace_fraction < 1) return;
	self.flags = (self.flags | FL_WATERJUMP) & ~FL_JUMPRELEASED;
	self.velocity_z = 225;
	self.teleport_time = time + 2;
};

// Whether a player jumps, or swims up.
.float wants_up;

void() PlayerPreThink =
{
	if (self.waterlevel == 2) climb_out();
	if (self.flags & FL_WATERJUMP) return;
	if (!self.wants_up)
	{
		self.flags |= FL_JUMPRELEASED;
		return;
	}
	if (self.waterlevel >= 2)
	{
		self.velocity_z = 100;
		return;
	}
	if (!(self.flags & FL_ONGROUND) || !(self.flags & FL_JUMPRELEASED)) return;
	self.flags &= ~(FL_JUMPRELEASED | FL_ONGROUND);
	self.velocity_z += 270;
};

void() PlayerPostThink = {};

void() ClientKill = {};
void() ClientConnect = {};
void() ClientDisconnect = {};
void() SetNewParms = {};
void() SetChangeParms = {};
