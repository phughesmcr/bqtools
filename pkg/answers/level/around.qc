// What any level is like around the places of its things. `hop.txt` and `arena.txt` have what this says in FTEQW about
// examples/hop/hop.map and examples/horde/arena.map as ericw-tools builds them.

entity(entity e) nextent = #47;

void() info_player_deathmatch = {};
void() item_armor1 = {};
void() item_armor2 = {};
void() item_health = {};
void() item_shells = {};

// A letter for each place in a flat cut through the level, north up and 32 units apart, with `middle` in the middle.
void(vector middle) show_cut =
{
	local vector at;
	local float row, column;
	at_z = middle_z;
	print(sprintf("cut %g\n", at_z));
	for (row = 20; row > -20; row--)
	{
		at_y = middle_y + row * 32 + 5;
		for (column = -20; column < 20; column++)
		{
			at_x = middle_x + column * 32 + 5;
			print(letter(pointcontents(at)));
		}
		print("\n");
	}
};

float() answers =
{
	local entity e;
	local vector start, way;
	local float yaw;
	e = find(world, classname, "info_player_start");
	start = e.origin;
	print(sprintf("starts at %s\n", spelled(start)));
	show_cut(start - '0 0 30');
	show_cut(start);
	show_cut(start + '0 0 70');
	show_cut(start + '0 0 140');
	for (e = nextent(world); e; e = nextent(e))
	{
		if (e.origin == '0 0 0') continue;
		if (e.classname == "player") continue;
		print(sprintf("%s at %s\n", e.classname, spelled(e.origin)));
		start = e.origin + '0 0 25';
		show_traces(start, start - '0 0 500');
		for (yaw = 20; yaw < 360; yaw += 90)
		{
			makevectors([0, yaw, 0]);
			way = v_forward * 700 + '0 0 90';
			// Without what's left of a sum, so that both ends are the same everywhere.
			way = [floor(way_x), floor(way_y), way_z];
			show_traces(start, start + way);
		}
	}
	return TRUE;
};
