// Says how a level is, for the games that ask about one.

void(vector from, vector low, vector high, vector to, float nomonsters, entity ignored) tracebox = #90;

// The zero is for what's left of a sign: -0 is no other place than 0.
string(vector v) spelled = { v += '0 0 0'; return sprintf("%.3f %.3f %.3f", v_x, v_y, v_z); };

string(float contents) letter =
{
	switch (contents)
	{
	case -1: return ".";
	case -2: return "#";
	case -3: return "w";
	case -4: return "s";
	case -5: return "l";
	case -6: return "y";
	}
	return "?";
};

void(string what, vector from, vector low, vector high, vector to) show_trace =
{
	tracebox(from, low, high, to, TRUE, world);
	print(sprintf("%s %s to %s: ", what, spelled(from), spelled(to)));
	if (trace_startsolid) print(trace_allsolid ? "stuck\n" : "starts in a wall\n");
	else if (trace_fraction == 1) print("free\n");
	else print(sprintf("%.4f at %s, off %s, %s\n", trace_fraction, spelled(trace_endpos), spelled(trace_plane_normal),
		trace_ent.classname));
};

// The same way for a shot, a player and a large monster, whose boxes the level has trees for.
void(vector from, vector to) show_traces =
{
	show_trace("shot", from, '0 0 0', '0 0 0', to);
	show_trace("player", from, '-16 -16 -24', '16 16 32', to);
	show_trace("shambler", from, '-32 -32 -24', '32 32 64', to);
};
