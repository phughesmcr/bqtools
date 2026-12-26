// A pad that throws players into the air, as hard as its `speed` says.

void() hop_touch =
{
	if (other.classname != "player")
		return;
	// On the ground, the engine would slow the player down at once.
	if (other.flags & FL_ONGROUND)
		other.flags = other.flags - FL_ONGROUND;
	other.velocity_z = self.speed;
};

// The engine calls this for each `trigger_hop` in a map.
void() trigger_hop =
{
	if (!self.speed)
		self.speed = 600;
	InitTrigger ();
	self.touch = hop_touch;
};
