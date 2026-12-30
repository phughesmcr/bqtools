// The odd corners of QuakeC, one line of text for each answer. `corners.txt` has those of fteqcc and FTEQW.

// For a program that any engine runs, these two do what `%` and `<<` do.
float(float a, float b) mod = #245;
float(float x, float by) bitshift = #218;

.float weight, height;
.vector place;
.entity next;
.string label;
.float(float x) act;

// Nine digits tell any two floats apart.
void(string what, float x) say = { print(what, " ", sprintf("%.9g", x), "\n"); };
void(string what, vector v) say_place = { print(what, " ", sprintf("%.9g %.9g %.9g", v_x, v_y, v_z), "\n"); };
void(string what, string s) say_text = { print(what, " <", s, ">\n"); };

float calls;
float(float x) called = { calls = calls * 10 + x; return x; };
float(float a, float b, float c) three = { return a * 100 + b * 10 + c; };

// A compiler works some of these out itself, and leaves others to the engine. Both have to say the same.
var float one = 1, two = 2, seven = 7, third = 0.1, big = 16777216;
const float HALF = 1 / 2;
const float MIXED = (3 + 4) * 2 - 10 / 4;
const float BITS = 12 | 3 & 6;

void() numbers =
{
	say("1/3", 1 / 3);
	say("one/3", one / 3);
	say("0.1+0.2", 0.1 + 0.2);
	say("third+0.2", third + 0.2);
	say("HALF", HALF);
	say("MIXED", MIXED);
	say("BITS", BITS);
	say("big+1", big + 1);
	say("16777216+1", 16777216 + 1);
	say("16777217", 16777217);
	say("1-2-3", 1 - 2 - 3);
	say("one-two-3", one - two - 3);
	say("100/10/5", 100 / 10 / 5);
	say("2-3*4+5", 2 - 3 * 4 + 5);
	say("-seven/two", -seven / two);
	say("-2*-3", -2 * -3);
	say("7-(-2)", seven - (-2));
	say("1/0.3", 1 / 0.3);
	say("5e3", 5000.0 * 1.5);
	say(".5+5.", .5 + 5.);
	say("0xff", 0xff + 0x10);
	say("'A'", 'A' + 1);
	say("(1-1)*-1", (one - one) * -1);
	say("0.1*3==0.3", 0.1 * 3 == 0.3);
	say("third*3==0.3", third * 3 == 0.3);
};

void() bits =
{
	local float x;
	say("6&3", 6 & 3);
	say("seven&2.9", seven & 2.9);
	say("6.9|1.9", 6.9 | 1.9);
	x = 6.9;
	say("x|1.9", x | 1.9);
	x = -1.5;
	say("-1.5&255", x & 255);
	say("-3|1", -3 | 1);
	say("~5", ~5);
	say("~seven", ~seven);
	say("6 xor 3", 6 ^ 3);
	say("seven xor 2", seven ^ 2);
	say("1<<4", 1 << 4);
	say("seven<<2", seven << 2);
	say("200>>3", 200 >> 3);
	x = 200;
	say("x>>3", x >> 3);
	x = 15; x (-) 5; say("x (-) 5", x);
	x = 8; x (+) 3; say("x (+) 3", x);
	x = 15; x &~= 2; say("&~=", x);
	x = 12; x &= 10; say("&=", x);
	x = 12; x ^= 10; say("xor=", x);
	x = 7.5; say("7.5|0", x | 0);
	say("4|1==1", 4 | 1 == 1);
	say("5&4==4", 5 & 4 == 4);
	say("1+2&3", 1 + 2 & 3);
	say("seven%4", seven % 4);
	say("-seven%4", -seven % 4);
	say("5.5%2", 5.5 % 2);
	x = 5.5;
	say("x%2", x % 2);
};

void() truths =
{
	local float x, zero;
	local vector v;
	local string none, empty;
	zero = 0;
	empty = "";
	say("!0", !zero);
	say("!7", !seven);
	say("!!7", !!seven);
	say("!0+1", !zero + 1);
	say("!seven==0", !seven == 0);
	say("7&&2", seven && two);
	say("7||0", seven || zero);
	say("0||0", zero || 0);
	say("1<2<3", 1 < 2 < 3);
	say("3>2>1", 3 > 2 > 1);
	say("2==2==1", two == 2 == one);
	say("1||0&&0", one || zero && zero);
	say("0&&1||1", zero && one || one);
	v = '0 0 5';
	if (v) say("if z", 1); else say("if z", 0);
	if (!v) say("if !z", 1); else say("if !z", 0);
	if (v && seven) say("z&&7", 1); else say("z&&7", 0);
	say("v==v", v == '0 0 5');
	say("v!=v", v != '0 0 5');
	if (none) say("if none", 1); else say("if none", 0);
	if (!none) say("if !none", 1); else say("if !none", 0);
	if (!empty) say("if !empty", 1); else say("if !empty", 0);
	say("none==empty", none == empty);
	none = "abc";
	say("text==text", none == "abc");
	say("text!=text", none != "abd");
	if (world) say("if world", 1); else say("if world", 0);
	if (!world) say("if !world", 1); else say("if !world", 0);
	x = 0;
	if (!x) say("if !x", 1);
	if (truths) say("if function", 1);
	x = 3 > 2 && 2 > 1;
	say("3>2&&2>1", x);
};

void() order =
{
	calls = 0;
	say("sum", called(1) - called(2) - called(3));
	say("in turn", calls);
	calls = 0;
	say("arguments", three(called(1), called(2), called(3)));
	say("in turn", calls);
	calls = 0;
	say("nested", three(called(1), three(called(2), called(3), called(4)), called(5)));
	say("in turn", calls);
	calls = 0;
	say("times", called(2) + called(3) * called(4));
	say("in turn", calls);
	calls = 0;
	say("compared", called(5) > called(4));
	say("in turn", calls);
};

void() choices =
{
	local float x, y;
	local string s;
	x = 2;
	say("?:", x > 1 ? 10 : 20);
	say("nested ?:", x == 1 ? 10 : x == 2 ? 20 : 30);
	say("1+?:", 1 + (x > 5 ? 10 : 20));
	s = x > 1 ? "more" : "less";
	say_text("text ?:", s);
	say_place("place ?:", x > 5 ? '1 2 3' : '4 5 6');
	calls = 0;
	y = x == 2 ? called(1) : called(2);
	say("one side", calls * 10 + y);
	say("?: elvis", x ?: 9);
	say("0 ?: elvis", x - 2 ?: 9);
	x += y = 5;
	say("x+=y=5", x * 10 + y);
	x = y = 3;
	say("x=y=3", x * 10 + y);
};

float(float x) chosen =
{
	switch (x)
	{
	case 1:
		return 10;
	case 2:
	case 3:
		x = x + 100;
	case 4:
		x = x + 1000;
		break;
	case 5..7:
		return 57;
	case 8.5:
		return 85;
	default:
		return -1;
	case 20:
		x = 21;
	}
	return x;
};

float(string s) named =
{
	switch (s)
	{
	case "one": return 1;
	case "two": return 2;
	case "": return 3;
	}
	return 0;
};

float(float x) falls =
{
	local float sum;
	sum = 0;
	switch (x)
	{
	default: sum += 1;
	case 1: sum += 10;
	case 2: sum += 100; break;
	case 3: sum += 1000;
	}
	return sum;
};

void() switches =
{
	local float i;
	for (i = 0; i <= 9; i++)
		say("chosen", chosen(i));
	say("chosen 5.5", chosen(5.5));
	say("chosen 7.1", chosen(7.1));
	say("chosen 8.5", chosen(8.5));
	say("chosen 20", chosen(20));
	say("named one", named("one"));
	say("named two", named("two"));
	say("named none", named(""));
	say("named three", named("three"));
	for (i = 0; i <= 4; i++)
		say("falls", falls(i));
};

void() loops =
{
	local float i, j, sum;
	sum = 0;
	for (i = 0; i < 10; i++)
	{
		if (i == 3) continue;
		if (i == 7) break;
		sum = sum * 10 + i;
	}
	say("for", sum);
	say("i after", i);
	sum = 0;
	i = 5;
	while (i--) sum = sum * 10 + i;
	say("while i--", sum);
	say("i after", i);
	sum = 0;
	i = 5;
	while (--i) sum = sum * 10 + i;
	say("while --i", sum);
	sum = 0;
	i = 0;
	do { i++; if (i == 2) continue; sum = sum * 10 + i; } while (i < 5);
	say("do", sum);
	sum = 0;
	for (i = 0, j = 9; i < j; i += 2, j--) sum = sum * 100 + i * 10 + j;
	say("two at once", sum);
	i = 3;
	sum = i++ * 10 + i;
	say("i++*10+i", sum);
	i = 3;
	sum = ++i * 10 + i;
	say("++i*10+i", sum);
	i = 3;
	sum = i-- - --i;
	say("i-- - --i", sum);
};

void() vectors =
{
	local vector v, w;
	local float x;
	v = '1 2 3';
	w = '-4 5.5 0.25';
	say_place("v+w", v + w);
	say_place("v-w", v - w);
	say("v*w", v * w);
	say_place("v*2", v * 2);
	say_place("0.1*v", 0.1 * v);
	say_place("v/3", v / 3);
	say_place("-v", -v);
	say_place("v><w", v >< w);
	say_place("v*w*v", v * w * v);
	say("v*v*2", v * v * 2);
	v_y = 9;
	say_place("v_y=9", v);
	v += '1 1 1';
	say_place("v+=", v);
	v *= 0.5;
	say_place("v*=", v);
	v_x += 3;
	v_z -= 1;
	say_place("parts", v);
	x = 3;
	w = [x, x * 2, v_y];
	say_place("[]", w);
	w = v;
	v_x = 100;
	say("a copy", w_x);
	say("[1]", v[1]);
	x = 2;
	say("[x]", v[x]);
	say_place("folded", '1 2 3' * 2 + '1 0 0');
	say("folded *", '1 2 3' * '4 5 6');
	v = w = '7 8 9';
	say_place("v=w=", v + w);
};

entity() made =
{
	local entity e;
	e = spawn();
	e.health = 5;
	e.next = world;
	return e;
};

float(float x) doubled = { return x * 2; };
float(float x) halved = { return x / 2; };

typedef .float number_field;
number_field(float x, .float a, .float b) field_or = { if (x) return a; return b; };

void() fields =
{
	local entity e, f;
	local .float which;
	local float(float x) does;
	e = made();
	f = made();
	e.next = f;
	f.next = e;
	e.next.health = 20;
	say("e.next.health", f.health);
	e.next.next.health += 7;
	say("e.next.next", e.health);
	e.place = '1 2 3';
	e.place_y = 50;
	e.place_z *= 2;
	say_place("place", e.place);
	which = height;
	e.which = 12;
	say("e.which", e.height);
	which = field_or(1, weight, height);
	e.which = 13;
	say("chosen field", e.weight);
	e.label = "text";
	say_text("label", e.label);
	say_text("no label", f.label);
	e.act = doubled;
	say("e.act(4)", e.act(4));
	does = halved;
	say("does(4)", does(4));
	does = e.act;
	say("does(4) again", does(4));
	e.health = f.health = 3;
	say("both", e.health * 10 + f.health);
	say("e==f", e == f);
	say("e.next==f", e.next == f);
	e.health++;
	--f.health;
	say("e.health++", e.health * 10 + f.health);
	calls = 0;
	made().health += called(4);
	say("made once", calls);
};

var float list[5] = {1, 2, 3};
var vector places[2] = {'1 2 3', '4 5 6'};
string words[] = {"zero", "one", "two"};
var float grid[2][3];
struct pair { float a; vector b; string c; };
var pair pairs[2] = {{1, '1 1 1', "first"}, {2, '2 2 2', "second"}};

void() arrays =
{
	local float i, sum, mine[4];
	local pair p;
	say("list[4]", list[4]);
	for (i = 0; i < 5; i++) list[i] = list[i] * 10 + i;
	for (sum = 0, i = 0; i < 5; i++) sum = sum + list[i];
	say("sum", sum);
	i = 1;
	say("list[1.9]", list[i + 0.9]);
	list[i]++;
	list[i + 1] += 5;
	say("list[1]", list[1]);
	say("list[2]", list[2]);
	say_place("places[i]", places[i]);
	places[i] = places[0] + '1 0 0';
	places[i] += '0 75 0';
	say_place("places[1]", places[1]);
	say_text("words[i+1]", words[i + 1]);
	say("words.length", words.length);
	for (i = 0; i < 3; i++)
	{
		grid[0][i] = i + 1;
		grid[1][i] = i + 4;
	}
	i = 1;
	say("grid[1][i]", grid[1][i]);
	grid[i][2] = 60;
	say("grid[1][2]", grid[1][2]);
	for (i = 0; i < 4; i++) mine[i] = i * i;
	say("mine", mine[1] * 100 + mine[2] * 10 + mine[3]);
	i = 1;
	p = pairs[i];
	say_text("p.c", p.c);
	p.a = 9;
	say("pairs[1].a", pairs[1].a);
	pairs[0] = p;
	say_place("pairs[0]", pairs[0].b * pairs[0].a);
	say("sizeof(pair)", sizeof(pair));
};

inline float(float a, float b) inlined = { a = a + 1; return a * b; };
__inline float(float a) twice_inlined = { return inlined(a, a) + inlined(1, a); };

float(float n) factorial = { if (n <= 1) return 1; return n * factorial(n - 1); };
float(float n) fibonacci = { return n < 2 ? n : fibonacci(n - 1) + fibonacci(n - 2); };
float() counted = { static float count; count++; return count; };
void(__inout float x, __out vector v) changed = { x *= 2; v = '1 1 1' * x; };
float(float a, float b = 5) with_default = { return a * 10 + b; };
float(float first, float...count) many = { return first * 100 + count + va_arg(1, float); };

void() functions =
{
	local float x, y;
	local vector v;
	x = 3;
	say("inlined", inlined(x, 2));
	say("x after", x);
	say("twice inlined", twice_inlined(x));
	say("factorial", factorial(9));
	say("fibonacci", fibonacci(12));
	counted();
	counted();
	say("counted", counted());
	changed(x, v);
	say("inout", x);
	say_place("out", v);
	say("default", with_default(1));
	say("no default", with_default(1, 2));
	say("many", many(1, 2, 3, 4));
	{
		local float x2;
		x2 = 4;
		y = x2 * 2;
	}
	say("y", y);
};

void() texts =
{
	say_text("joined", "one " "two");
	say_text("escapes", "a\tb\\c\"d");
	say_text("longer", "0123456789012345678901234567890123456789");
};

#define STEP(x) x * 2
#define SAFE(x) ((x) * 2)
#define NAME(x) #x
#define GLUE(a, b) a##b
#define EMPTY
void() macros =
{
	local float value1;
	value1 = 6;
	say("STEP(1+2)", STEP(1 + 2));
	say("SAFE(1+2)", SAFE(1 + 2));
	say_text("NAME", NAME(some words));
	say("GLUE", GLUE(value, 1) EMPTY);
#if defined(STEP) && !defined(NOTHING) && 3 > 2
	say("#if", 1);
#else
	say("#if", 0);
#endif
#ifndef STEP
	say("#ifndef", 1);
#elif defined(SAFE)
	say("#elif", 1);
#endif
#undef STEP
#ifdef STEP
	say("#undef", 0);
#endif
};

float() answers =
{
	numbers();
	bits();
	truths();
	order();
	choices();
	switches();
	loops();
	vectors();
	fields();
	arrays();
	functions();
	texts();
	macros();
	return TRUE;
};
