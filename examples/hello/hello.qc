// Id's own engines refuse a program without all of their fields.
#pragma warning disable Q208
entity self, other, world;
float time;
void end_sys_globals;
.float nextthink;
void end_sys_fields;
void(string s) dprint = #25;
string(float f) ftos = #26;
string(vector v) vtos = #27;
float(vector v) vlen = #12;

float(float n) fact =
{
	local float rest;
	if (n <= 1) return 1;
	rest = fact(n - 1);
	return n * rest;
};

void() main =
{
	local vector v;
	dprint("6 * 7 = "); dprint(ftos(6 * 7)); dprint("\n");
	dprint("10! = "); dprint(ftos(fact(10))); dprint("\n");
	v = '3 4 0' * 2;
	dprint("vlen("); dprint(vtos(v)); dprint(") = "); dprint(ftos(vlen(v))); dprint("\n");
};
