// What a server needs of a game around `answers`, which runs in every frame once the level has settled, until it says
// that it's done.
float() answers;

void() main = {};
void() worldspawn =
{
	precache_model("progs/player.mdl");
	precache_sound("ours/creak.wav");
};
void() light = {};
void() info_note = {};
void() info_player_start = {};
void() func_block =
{
	self.solid = SOLID_BSP;
	self.movetype = MOVETYPE_PUSH;
	setmodel(self, self.model);
};
void() hop_touch =
{
	other.flags &= ~FL_ONGROUND;
	other.velocity_z = self.speed;
};
void() trigger_hop =
{
	self.solid = SOLID_TRIGGER;
	self.touch = hop_touch;
	setmodel(self, self.model);
};

float frames;
void() StartFrame =
{
	frames++;
	if (frames == 3) print("ANSWERS\n");
	// QuakeC works out both sides of an "or", so this is no place for one.
	if (frames < 3) return;
	if (!answers()) return;
	print("END\n");
	localcmd("quit\n");
	frames = -1000000;
};
