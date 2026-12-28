// SPDX-License-Identifier: GPL-2.0-or-later
// Follows g_func.c and g_target.c in Quake 2. Copyright id Software and others: see COPYRIGHT.

// What one hears of what moves. The sounds are the player's own, and one that isn't there stays silent.

// A mover's sound as it sets off is apart from the one as it goes on, which the one as it comes to rest ends.
float CHAN_GOES = 1;
float CHAN_STARTS = 2;

// How `sound` plays, as in FTEQW.
float REPEATS = 2;
float FOLLOWS = 64;
float YIELDS = 128;

.string starts_with, goes_with, stops_with;
.float loudness, fades;
.float is_heard;

// What Half-Life's levels say about it: the numbers of the sounds. Quake II's have `sounds` and `noise`.
.float movesnd, stopsnd;
.float volume, attenuation;

// The sound of this name, if the player's game has it, and nothing otherwise.
string(string name) known_sound =
{
	if (soundlength(name) <= 0)
		return "";
	name = strzone(name);
	precache_sound(name);
	return name;
};

string(string start, float number, float last) numbered_sound =
{
	if (number < 1 || number > last)
		return "";
	return known_sound(strcat(start, ftos(number), ".wav"));
};

// The sound that a level of Quake II names, with or without its ending.
string(string name) named_sound =
{
	if (name == "")
		return "";
	if (strstrofs(name, ".wav") < 0)
		name = strcat(name, ".wav");
	return known_sound(name);
};

// Has a mover be heard from now on, or still.
void() sets_off =
{
	local float how;

	how = FOLLOWS;
	// Half-Life's files say themselves whether they repeat.
	if (!is_half_life)
		how = how | REPEATS;
	if (self.is_heard)
		how = how | YIELDS;
	else
		sound(self, CHAN_STARTS, self.starts_with, self.loudness, self.fades, 100, FOLLOWS);
	self.is_heard = TRUE;
	sound(self, CHAN_GOES, self.goes_with, self.loudness, self.fades, 100, how);
};

void() comes_to_rest =
{
	if (!self.is_heard)
		return;
	self.is_heard = FALSE;
	if (self.stops_with != "")
		sound(self, CHAN_GOES, self.stops_with, self.loudness, self.fades, 100, FOLLOWS);
	else
		// Only another sound ends one that repeats. Nobody hears this one.
		sound(self, CHAN_GOES, self.goes_with, 0, self.fades, 100, FOLLOWS);
};

// Whether a mover belongs to one that came before it. In Quake II only the first of a team is heard.
float() is_in_team =
{
	local entity e;

	if (!self.team)
		return FALSE;
	for (e = nextent(world); e != self; e = nextent(e))
		if (e.team == self.team && e.movetype == MOVETYPE_PUSH)
			return TRUE;
	return FALSE;
};

// Quake II's movers fade as fast as Quake's torches.
void(string start, string goes, string stops) sound_like =
{
	if (is_in_team())
		return;
	self.loudness = 1;
	self.fades = 3;
	self.starts_with = known_sound(start);
	self.goes_with = known_sound(goes);
	self.stops_with = known_sound(stops);
};

void() door_sounds =
{
	if (!is_half_life)
	{
		if (self.sounds != 1 || self.classname == "func_door_secret")
			sound_like("doors/dr1_strt.wav", "doors/dr1_mid.wav", "doors/dr1_end.wav");
		return;
	}
	self.loudness = self.fades = 1;
	if (self.classname == "momentary_rot_button")
	{
		self.starts_with = numbered_sound("buttons/lever", self.sounds - 20, 5);
		return;
	}
	self.goes_with = numbered_sound("doors/doormove", self.movesnd, 10);
	self.stops_with = numbered_sound("doors/doorstop", self.stopsnd, 8);
};

// The names behind the numbers of Half-Life's lifts and trains, as the guides for its level editor list them.
string(float number) lift_goes_with =
{
	if (number == 1) return "bigmove1";
	if (number == 2) return "bigmove2";
	if (number == 3) return "elevmove1";
	if (number == 4) return "elevmove2";
	if (number == 5) return "elevmove3";
	if (number == 6) return "freightmove1";
	if (number == 7) return "freightmove2";
	if (number == 8) return "heavymove1";
	if (number == 9) return "rackmove1";
	if (number == 10) return "railmove1";
	if (number == 11) return "squeekmove1";
	if (number == 12) return "talkmove1";
	if (number == 13) return "talkmove2";
	return "";
};

// It isn't clear which files 4 and 8 stand for, so those are silent.
string(float number) lift_stops_with =
{
	if (number == 1) return "bigstop1";
	if (number == 2) return "bigstop2";
	if (number == 3) return "freightstop1";
	if (number == 5) return "rackstop1";
	if (number == 6) return "railstop1";
	if (number == 7) return "squeekstop1";
	return "";
};

void() numbered_lift_sounds =
{
	self.fades = 1;
	self.loudness = self.volume;
	if (self.loudness <= 0 || self.loudness > 1)
		self.loudness = 0.85;
	self.goes_with = known_sound(strcat("plats/", lift_goes_with(self.movesnd), ".wav"));
	self.stops_with = known_sound(strcat("plats/", lift_stops_with(self.stopsnd), ".wav"));
};

void() plat_sounds =
{
	if (is_half_life)
		numbered_lift_sounds();
	else
		sound_like("plats/pt1_strt.wav", "plats/pt1_mid.wav", "plats/pt1_end.wav");
};

void() train_sounds =
{
	if (is_half_life)
	{
		numbered_lift_sounds();
		return;
	}
	if (is_in_team())
		return;
	self.loudness = 1;
	self.fades = 3;
	self.goes_with = named_sound(self.noise);
};

// Half-Life's railway cars. There's no fifth file, and the last number is for the seventh.
void() car_sounds =
{
	if (self.sounds < 1 || self.sounds > 6)
		return;
	self.fades = 1;
	self.loudness = self.volume / 10;
	if (self.loudness <= 0 || self.loudness > 1)
		self.loudness = 1;
	if (self.sounds > 4)
		self.sounds = self.sounds + 1;
	self.starts_with = known_sound("plats/ttrain_start1.wav");
	self.goes_with = numbered_sound("plats/ttrain", self.sounds, 7);
	self.stops_with = known_sound("plats/ttrain_brake1.wav");
};

// The name of the part of a WAV file that has its cue points, "cue ", as a whole number.
int CUE = 0x20657563i;

// Whether a sound of Half-Life goes on and on, which its file says and not the level: it has a cue point then.
float(string name) repeats =
{
	local float file, does;
	local int at;
	local int chunk[2];

	file = fopen(strcat("sound/", name), 0);
	if (file < 0)
		return FALSE;
	does = FALSE;
	at = 12;
	fseek(file, at);
	while (!does && fread(file, &chunk[0], 8) == 8 && chunk[1] >= 0)
	{
		does = chunk[0] == CUE;
		// The next one starts at an even place.
		at = at + 8 + chunk[1] + (chunk[1] & 1);
		fseek(file, at);
	}
	fclose(file);
	return does;
};

// Has a sound of Half-Life go on and on in a place. It's as loud as the level says, from 0 to 10, and heard this far.
void(vector at, string name, float loud, float reach) goes_on_at =
{
	// The star is for a long file that isn't kept in memory.
	if (substring(name, 0, 1) == "*")
		name = substring(name, 1, strlen(name));
	if (name == "" || loud <= 0 || !repeats(name))
		return;
	name = known_sound(name);
	if (name == "")
		return;
	if (loud > 10)
		loud = 10;
	if (reach)
		reach = 1000 / reach;
	ambientsound(at, name, loud / 10, reach);
};

// A fan of Half-Life that turns from the start. The numbers of its sounds are those of the files.
void() fan_sounds =
{
	local string name;
	local float reach;

	name = self.message;
	if (name == "" && self.sounds >= 1 && self.sounds <= 5)
		name = strcat("fans/fan", ftos(self.sounds), ".wav");
	reach = 1536;
	if (self.spawnflags & 128)
		reach = 384;
	else if (self.spawnflags & 256)
		reach = 768;
	if (!self.volume)
		self.volume = 10;
	goes_on_at(self.origin + (self.mins + self.maxs) * 0.5, name, self.volume, reach);
};

// Quake II's sounds that go on and on. The others wait to be called.
void() target_speaker =
{
	local string name;

	if (self.spawnflags & 1)
	{
		name = named_sound(self.noise);
		if (!self.volume)
			self.volume = 1;
		// Quake II's sounds carry twice as far as Quake's, but not those that fade the fastest.
		if (!self.attenuation)
			self.attenuation = 3;
		else if (self.attenuation < 0)
			self.attenuation = 0;
		else if (self.attenuation < 3)
			self.attenuation = self.attenuation / 2;
		if (name != "")
			ambientsound(self.origin, name, self.volume, self.attenuation);
	}
	remove(self);
};
