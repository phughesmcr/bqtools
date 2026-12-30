// How bright the floors are, from 0 to 255. `brightness.txt` has what this says about course.map as ericw-tools builds
// and lights it. FTEQW's server knows nothing of light, so that text comes from ours: see ../README.md.

vector(vector v) getlight = #92;

// The floors below a flat grid of places, north up and 48 units apart.
void(string name, vector from, vector to) show_floor =
{
	local vector at, light;
	print(name, "\n");
	at = from;
	for (at_y = to_y; at_y >= from_y; at_y -= 48)
	{
		for (at_x = from_x; at_x <= to_x; at_x += 48)
		{
			light = getlight(at);
			print(sprintf("%4.0f", light_x));
		}
		print("\n");
	}
};

float() answers =
{
	show_floor("room A", '-232 -232 120', '248 248 120');
	show_floor("room B", '296 -232 200', '776 248 200');
	show_floor("the passage", '824 -232 200', '920 776 200');
	show_floor("the pool", '312 312 200', '648 776 200');
	return TRUE;
};
