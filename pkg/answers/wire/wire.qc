// One game that three listeners hear at once: a player over Quake's protocol, another over QuakeWorld's, and the server
// itself, which records all of it. What this prints is what they should have heard.
//
// The block's frame is the number of the turn, so that a listener knows which line goes with what it sees. All numbers
// are such that the protocols can say them exactly.
#pragma target fte

entity ranger, scout, block, thrown;
// How many frames both players have been there, and what the listeners count.
float frames_together, turn;

void(entity who) stand_ready =
{
	who.movetype = MOVETYPE_NONE;
	who.solid = SOLID_NOT;
	setmodel(who, "progs/player.mdl");
	setsize(who, '-16 -16 -24', '16 16 32');
};

void(entity who, vector to, vector speed) move =
{
	setorigin(who, to);
	who.velocity = speed;
	who.frame = turn * 2;
};

// Some of what happens only once.
void() happen =
{
	if (turn == 5)
	{
		sound(block, CHAN_VOICE, "ours/creak.wav", 0.5, ATTN_NORM);
		print("heard: sound ours/creak.wav at 127\n");
	}
	if (turn == 10)
	{
		WriteByte(MSG_BROADCAST, SVC_TEMPENTITY);
		WriteByte(MSG_BROADCAST, TE_EXPLOSION);
		WriteCoord(MSG_BROADCAST, -40.5);
		WriteCoord(MSG_BROADCAST, 12.5);
		WriteCoord(MSG_BROADCAST, 60.125);
		print("heard: bang at -40.5 12.5 60.125\n");
	}
	if (turn == 15)
	{
		bprint("Everyone hears this.\n");
		print("heard: text Everyone hears this.\n");
	}
	if (turn == 20)
	{
		centerprint(ranger, "In the middle");
		centerprint(scout, "In the middle");
		print("heard: center In the middle\n");
	}
	if (turn == 25)
	{
		lightstyle(3, "az");
		print("heard: style 3 az\n");
	}
	if (turn == 30) remove(thrown);
};

float() answers =
{
	if (!block)
	{
		block = find(world, classname, "func_block");
		thrown = spawn();
		setmodel(thrown, block.model);
		thrown.skin = 1;
		thrown.effects = 4;
	}
	ranger = find(world, netname, "Ranger");
	scout = find(world, netname, "Scout");
	if (!ranger || !scout) return FALSE;
	// Both are still on their way in for a while.
	if (frames_together++ < 12) return FALSE;
	if (!turn)
	{
		stand_ready(ranger);
		stand_ready(scout);
		localcmd("mvdrecord game\n");
	}
	turn++;
	move(ranger, [turn * 4 - 100, 20.5, 24.125], [80, -160, turn * 16]);
	move(scout, [50, turn * -3.5, 30], [-turn, 7, 320]);
	block.frame = turn;
	setorigin(block, [0, 0, turn * 1.125]);
	if (turn < 30) setorigin(thrown, [turn * -8, turn, 40]);
	thrown.angles = [0, turn * 45, 0];

	// Numbers about the players change now and then, as they do in a game.
	ranger.health = scout.health = 100 - floor(turn / 10);
	ranger.armorvalue = scout.armorvalue = 50 + floor(turn / 10);
	ranger.currentammo = scout.currentammo = ranger.ammo_shells = scout.ammo_shells = floor(turn / 10) * 7;
	ranger.items = scout.items = 1 + 256;
	ranger.weapon = scout.weapon = 1;
	ranger.frags = floor(turn / 20);
	scout.frags = -1;

	print(sprintf("%g: health %g armour %g shells %g", turn, ranger.health, ranger.armorvalue, ranger.ammo_shells));
	print(sprintf(" Ranger %g %g %g", ranger.origin_x, ranger.origin_y, ranger.origin_z));
	print(sprintf(" at %g %g %g frame %g", ranger.velocity_x, ranger.velocity_y, ranger.velocity_z, ranger.frame));
	print(sprintf(" Scout %g %g %g", scout.origin_x, scout.origin_y, scout.origin_z));
	print(sprintf(" at %g %g %g frame %g", scout.velocity_x, scout.velocity_y, scout.velocity_z, scout.frame));
	print(sprintf(" block %g", block.origin_z));
	if (turn < 30) print(sprintf(" thrown %g %g %g turned %g", thrown.origin_x, thrown.origin_y, 40, thrown.angles_y % 360));
	print("\n");
	happen();
	return turn >= 40;
};
