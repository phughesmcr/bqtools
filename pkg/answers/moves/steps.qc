// The steps of a player in QuakeWorld, 13 milliseconds each, through the walls and the water of course.map. `steps.txt`
// has where FTEQW ends up. Ours has no program to run for that: the text has the controls too, and our tests read those.
//
// Each line stands for eight steps with the same controls: pitch, yaw, forward, side, up and 1 for a jump. Then where
// that ends, how fast, 1 for on the ground, and how deep in the water.
#pragma target fte

float input_timelength, input_buttons;
vector input_angles, input_movevalues;
void(entity e) runstandardplayerphysics = #347;

// Whether the player still holds the key of the last jump is in here.
.float pmove_flags;

entity who;

void(string name, vector from, vector speed) begin =
{
	who.velocity = speed;
	who.flags = who.pmove_flags = 0;
	who.teleport_time = 0;
	setorigin(who, from);
	print(sprintf("%s: %g %g %g at %g %g %g\n", name, from_x, from_y, from_z, speed_x, speed_y, speed_z));
};

void(float lines, float pitch, float yaw, vector move, float jump) steps =
{
	local float i;
	while (lines-- > 0)
	{
		for (i = 0; i < 8; i++)
		{
			input_timelength = 0.013;
			input_angles = [pitch, yaw, 0];
			input_movevalues = move;
			input_buttons = jump * 2;
			// FTEQW keeps the end of a jump out of the water as a time, rounded: "now" can look like a bit later, and
			// then the next jump out never comes.
			if (who.teleport_time <= time)
				who.teleport_time = 0;
			runstandardplayerphysics(who);
		}
		print(sprintf("%g %g %g %g %g %g ", pitch, yaw, move_x, move_y, move_z, jump));
		print(sprintf("%.3f %.3f %.3f ", who.origin_x, who.origin_y, who.origin_z));
		print(sprintf("%.3f %.3f %.3f ", who.velocity_x, who.velocity_y, who.velocity_z));
		print(sprintf("%g %g\n", (who.flags & FL_ONGROUND) ? 1 : 0, who.waterlevel));
	}
};

float() answers =
{
	who = spawn();
	who.movetype = MOVETYPE_WALK;
	who.solid = SOLID_SLIDEBOX;
	who.health = 100;
	setsize(who, '-16 -16 -24', '16 16 32');

	begin("runs and stops", '-150 0 30', '0 0 0');
	steps(6, 0, 0, '400 0 0', 0);
	steps(5, 0, 0, '0 0 0', 0);

	begin("jumps, and once more only after letting go", '-150 20 24.03125', '0 0 0');
	steps(3, 0, 0, '400 0 0', 0);
	steps(9, 0, 0, '400 0 0', 1);
	steps(1, 0, 0, '400 0 0', 0);
	steps(6, 0, 0, '400 0 0', 1);

	begin("steers in the air", '-200 -60 24.03125', '320 0 0');
	steps(1, 0, 0, '400 0 0', 1);
	steps(1, 0, -11.25, '0 400 0', 1);
	steps(1, 0, -22.5, '0 400 0', 1);
	steps(1, 0, -45, '0 400 0', 1);
	steps(2, 0, 56.25, '0 -400 0', 1);

	begin("climbs the stairs and runs down again", '320 -128 24.03125', '0 0 0');
	steps(10, 0, 0, '400 0 0', 0);
	steps(12, 0, 180, '400 0 0', 0);

	begin("climbs the ramp, and stands on it", '320 128 24.03125', '0 0 0');
	steps(5, 0, 0, '400 0 0', 0);
	steps(5, 0, 0, '0 0 0', 0);

	begin("slides along a wall into a corner", '100 150 24.03125', '0 0 0');
	steps(9, 0, 56.25, '400 -100 0', 0);

	begin("falls into the pool, dives and comes up", '620 640 120', '-300 0 0');
	steps(4, 0, 180, '400 0 0', 0);
	steps(6, 56.25, 180, '400 0 0', 0);
	steps(3, 0, 90, '200 0 -200', 0);
	steps(8, 0, 90, '0 0 0', 1);
	steps(4, 0, 90, '0 0 0', 0);

	begin("climbs out of the pool", '600 640 40', '0 0 0');
	steps(16, -11.25, 0, '400 0 0', 1);

	begin("is thrown up by a rocket", '0 0 24.03125', '-200 0 600');
	steps(14, 0, 90, '400 0 0', 0);

	begin("is thrown at a step in the air", '320 -128 40', '700 0 100');
	steps(6, 0, 0, '400 0 0', 0);
	return TRUE;
};
