// Whole numbers, those of 64 bits, places in memory and text: what only FTEQW's instructions do. `whole.txt` has the
// answers of fteqcc and FTEQW.
#pragma target fte_6614

int(string s) stoi = #259;
string(int i) itos = #260;
int(string s) stoh = #261;
string(int i) htos = #262;
int(float f) ftoi = #0:ftoi;

void(string what, float x) say = { print(what, " ", sprintf("%.9g", x), "\n"); };
void(string what, int x) say_whole = { print(what, " ", sprintf("%i", x), "\n"); };
void(string what, __uint x) say_unsigned = { print(what, " ", sprintf("%lu", x), "\n"); };
void(string what, __int64 x) say_long = { print(what, " ", sprintf("%qi", x), "\n"); };
void(string what, __uint64 x) say_long_unsigned = { print(what, " ", sprintf("%lqu", x), "\n"); };
void(string what, __double x) say_double = { print(what, " ", sprintf("%.17qg", x), "\n"); };
void(string what, string s) say_text = { print(what, " <", s, ">\n"); };

.int amount;

var int five = 5, minus = -7, most = 2147483647i, bits = 0x0ff0i;

void() whole_numbers =
{
	local int i;
	local float f;
	say_whole("5/2", 5i / 2i);
	say_whole("minus/2", minus / 2i);
	say_whole("minus%4", minus % 4i);
	say_whole("-7/2", -7i / 2i);
	say_whole("most+1", most + 1i);
	say_whole("most*2", most * 2i);
	say_whole("minus>>1", minus >> 1i);
	say_whole("1<<five", 1i << five);
	say_whole("bits&", bits & 0x3ci);
	say_whole("bits|", bits | 0xfi);
	say_whole("bits xor", bits ^ 0xffffi);
	say_whole("~bits", ~bits);
	say_whole("!five", !five);
	say_whole("-minus", -minus);
	i = 7.9;
	say_whole("i=7.9", i);
	f = -7.9;
	i = f;
	say_whole("i=-7.9", i);
	i = (int)f * 2i;
	say_whole("(int)f*2", i);
	f = five / 2i;
	say("f=five/2i", f);
	f = five / 2;
	say("f=five/2", f);
	f = five * 1.5;
	say("five*1.5", f);
	f = most;
	say("f=most", f);
	say("five>4.5", five > 4.5);
	say_whole("five==5", five == 5);
	i = five;
	i += 3i;
	say_whole("i+=3", i);
	i /= 3i;
	say_whole("i/=3", i);
	i <<= 4i;
	say_whole("i<<=4", i);
	i++;
	say_whole("i++", i++);
	say_whole("--i", --i);
	say_whole("minus<five", minus < five);
	say_whole("five&&0", five && 0i);
	say_whole("five?:", five ? minus : five);
	if (five) say("if five", 1);
	if (!five) say("if !five", 1);
};

void() unsigned_numbers =
{
	local __uint a, b;
	a = 7u;
	b = 9u;
	say_unsigned("a-b", a - b);
	say_whole("a-b>0", (a - b) > 0u);
	say_unsigned("a/2", a / 2u);
	say_unsigned("(a-b)/2", (a - b) / 2u);
	say_unsigned("(a-b)>>28", (a - b) >> 28i);
	say_unsigned("(a-b)%10", (a - b) % 10u);
	say_unsigned("a*b", a * b);
};

void() long_numbers =
{
	local __int64 a, b;
	local __uint64 c;
	local int i;
	a = 5000000000l;
	b = -3l;
	say_long("a", a);
	say_long("a+b", a + b);
	say_long("a-b", a - b);
	say_long("a*b", a * b);
	say_long("a/b", a / b);
	say_long("a<<4", a << 4i);
	say_long("a>>4", a >> 4i);
	say_long("a&", a & 0xffffl);
	say_long("a|", a | 1l);
	say_long("a xor", a ^ 0xffl);
	say_whole("a>b", a > b);
	say_whole("a<b", a < b);
	say_whole("a==a", a == 5000000000l);
	i = a;
	say_whole("i=a", i);
	a = five;
	say_long("a=five", a);
	a = minus;
	say_long("a=minus", a);
	c = 18446744073709551615ul;
	say_long_unsigned("c", c);
	say_long_unsigned("c>>60", c >> 60i);
	say_whole("c>1", c > 1ul);
};

void() doubles =
{
	local __double d;
	local float f;
	d = 0.1d;
	say_double("0.1d", d);
	say_double("d+0.2d", d + 0.2d);
	say_double("d*d", d * d);
	say_double("d/3", d / 3.0d);
	f = d;
	say("f=d", f);
	d = f;
	say_double("d=f", d);
	say_whole("d>0.1", d > 0.1d);
};

struct pose { int number; vector place; float list[3]; string name; };
pose poses[2];

void(int *what, int by) add_to = { *what += by; };
int(int *all, int count) sum_of = { local int i, sum = 0i; for (i = 0i; i < count; i++) sum += all[i]; return sum; };

void() places =
{
	local int numbers[4], i, *p;
	local pose *one;
	local entity e;
	local float *f;
	for (i = 0i; i < 4i; i++) numbers[i] = i * i;
	say_whole("sum_of", sum_of(numbers, 4i));
	add_to(&numbers[2i], 10i);
	say_whole("numbers[2]", numbers[2i]);
	p = &numbers[1i];
	say_whole("*p", *p);
	p++;
	say_whole("*++p", *p);
	say_whole("p[1]", p[1i]);
	say_whole("p-numbers", p - &numbers[0i]);
	one = &poses[1i];
	one->number = 4i;
	one->place = '1 2 3';
	one->place.y = 20;
	one->list[2i] = 6;
	one->name = "pose";
	say_whole("number", poses[1i].number);
	say("place", poses[1i].place * '1 1 1');
	say("list", poses[1i].list[2i]);
	say_text("name", poses[1i].name);
	poses[0i] = *one;
	say_whole("copied", poses[0i].number);
	say_whole("poses apart", (int)one - (int)&poses[0i]);
	e = spawn();
	e.amount = 3i;
	add_to(&e.amount, 4i);
	say_whole("e.amount", e.amount);
	f = &e.health;
	*f = 2.5;
	*f *= 3;
	say("e.health", e.health);
};

int(int x) chosen =
{
	switch (x)
	{
	case 1i: return 10i;
	case 2i..4i: return 24i;
	case -1i: return -10i;
	}
	return 0i;
};

void() choices =
{
	local int i;
	for (i = -2i; i < 6i; i++) say_whole("chosen", chosen(i));
};

void() texts =
{
	local string s;
	say_text("%5.2f", sprintf("%5.2f|%-6g|%06.2f", 3.14159, 2.5, 7.125));
	say_text("%x", sprintf("%x %X %#x %o", 255, 255, 255, 8));
	say_text("%i", sprintf("%5i|%-5i|%05i|%+i", 42i, 42i, 42i, 42i));
	say_text("%s", sprintf("%s|%8s|%-8s|%.2s", "text", "text", "text", "text"));
	say_text("%v", sprintf("%v", '1 2.5 -3'));
	say_text("%c%%", sprintf("%c%%", 65));
	say_text("%2$s", sprintf("%2$s %1$s", "a", "b"));
	say_text("%*g", sprintf("%*g", 6, 1.5));
	say_text("itos", itos(-12i));
	say_whole("stoi", stoi("-12abc"));
	say_whole("stoh", stoh("ff"));
	say_text("htos", htos(255i));
	s = "word";
	say_whole("s[1]", s[1i]);
};

float() answers =
{
	whole_numbers();
	unsigned_numbers();
	long_numbers();
	doubles();
	places();
	choices();
	texts();
	return TRUE;
};
