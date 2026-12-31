// What a level is like for a game: what's where, what gets in the way, and which places see each other.
// `course.txt` has what this says in FTEQW about course.map as ericw-tools builds it.

float(string extension) checkextension = #99;
float(vector from, entity e) checkpvs = #240;

.float count;
.vector mangle;

// A letter for each place in a flat cut through the level, north up and 32 units apart.
void(float height) show_cut =
{
	local vector at;
	print(sprintf("cut %g\n", height));
	at_z = height;
	for (at_y = 789; at_y > -290; at_y -= 32)
	{
		for (at_x = -283; at_x < 960; at_x += 32) print(letter(pointcontents(at)));
		print("\n");
	}
};

.entity following;
entity first_spot;

void(string name, vector at) add_spot =
{
	local entity e = spawn();
	e.classname = "spot";
	e.netname = name;
	setorigin(e, at);
	setmodel(e, "*1");
	setsize(e, '-1 -1 -1', '1 1 1');
	e.following = first_spot;
	first_spot = e;
};

void() show_sight =
{
	local entity from, to;
	for (from = first_spot; from; from = from.following)
	{
		print("from ", from.netname);
		for (to = first_spot; to; to = to.following)
			print(sprintf(" %s:%g", to.netname, checkpvs(from.origin, to)));
		print("\n");
	}
};

void(string name) show_things =
{
	local entity e;
	for (e = world; (e = find(e, classname, name)); )
	{
		print(sprintf("%s at %s, angles %s, ", name, spelled(e.origin), spelled(e.angles)));
		print(sprintf("box %s to %s, ", spelled(e.absmin), spelled(e.absmax)));
		print(sprintf("speed %g, count %g, says <%s>, is <%s>\n", e.speed, e.count, e.message, e.targetname));
	}
};

float() answers =
{
	// The block is turned, and without this only its picture would be.
	checkextension("DP_SV_ROTATINGBMODEL");
	print(sprintf("the level is called <%s>\n", world.message));
	show_things("func_block");
	show_things("trigger_hop");
	show_things("info_note");
	show_things("light");
	show_cut(5);
	show_cut(60);
	show_cut(100);
	show_cut(210);
	// Along the floor of room A, onto the two boxes, and into what only players run into.
	show_traces('0 0 40', '-250 0 40');
	show_traces('-100 -190 60', '-160 -190 -20');
	show_traces('-224 -190 90', '-224 -190 -20');
	show_traces('-48 0 40', '-48 250 40');
	show_traces('96 -100 40', '96 -250 40');
	// Through the door, against its side, and up to the frame.
	show_traces('0 0 40', '380 0 40');
	show_traces('0 50 40', '380 50 40');
	show_traces('0 0 40', '380 0 200');
	// Up the stairs, up the ramp, down onto both, and over the edge between them.
	show_traces('300 -128 40', '700 -128 40');
	show_traces('300 128 40', '700 128 40');
	show_traces('480 -128 200', '480 -128 0');
	show_traces('480 128 200', '480 128 0');
	show_traces('500 100 180', '510 -40 30');
	// The passage, round its corner, the liquids, and the pool with the sky above.
	show_traces('700 180 140', '900 180 140');
	show_traces('864 0 160', '864 -240 40');
	show_traces('864 700 140', '300 650 100');
	show_traces('400 500 120', '400 500 -100');
	show_traces('400 500 120', '460 420 400');
	add_spot("A", '-150 0 60');
	add_spot("B", '450 -100 200');
	add_spot("D", '864 400 200');
	add_spot("C", '400 500 120');
	add_spot("pool", '400 500 0');
	add_spot("slime", '864 -100 60');
	show_sight();
	return TRUE;
};
