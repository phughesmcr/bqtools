.float state;

void() lamp_flicker =
{
	self.frame = 1 - self.frame;
	self.nextthink = time + 0.1 + random () * 0.4;
};

// Lights every lamp that this switch is wired to.
void() switch_use =
{
	local entity lamp;

	lamp = find (world, targetname, self.target);
	while (lamp)
	{
		if (!lamp.state)
		{
			lamp.state = TRUE;
			lamp.think = lamp_flicker;
			lamp.nextthink = time + 1 + random ();
		}
		lamp = find (lamp, targetname, self.target);
	}
	sound (self, CHAN_VOICE, "switches/on.wav", 1, ATTN_NORM);
};

/*QUAKED func_switch (0 .5 .8) ?
Lights the lamps named by its target.
*/
void() func_switch =
{
	self.use = switch_use;
};
