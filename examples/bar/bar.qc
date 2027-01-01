// A status line along the bottom of the picture: health, armour and ammunition.
//
// An engine runs this on the player's own machine, beside the game's program. It can ask about the game and draw.

// The file that an engine looks for.
#pragma PROGS_DAT "csprogs.dat"

string(float number) ftos = #26;
string(string first, ...) strcat = #115;
void(vector corner, vector size, vector colour, float alpha) drawfill = #323;
void(vector corner, string text, vector size, vector colour, float alpha, float flag) drawstring = #326;
float(float number) getstatf = #331;

// What `getstatf` can be asked. Engines have given these numbers since 1996.
const float STAT_HEALTH = 0;
const float STAT_AMMO = 3;
const float STAT_ARMOUR = 4;

// Health below this is red.
const float LOW = 25;
// How high the line is, and how large a letter.
const float HEIGHT = 32;
const vector LETTER = '16 16';

// Writes a name and its number into the line, so far from the left.
void(float left, float top, string name, float number, vector colour) show =
{
	drawstring([left, top + 8], strcat(name, " ", ftos(number)), LETTER, colour, 1, 0);
};

// The engine calls this for every picture, once it has drawn the level. `page` is how large the picture is.
void(vector page, float shows_scores) CSQC_DrawHud =
{
	float top = page_y - HEIGHT;
	float health = getstatf(STAT_HEALTH);
	vector colour = '1 1 1';
	if (health < LOW)
		colour = '1 0.3 0.2';

	drawfill([0, top], [page_x, HEIGHT], '0 0 0', 0.5);
	show(16, top, "Health", health, colour);
	show(page_x / 3, top, "Armour", getstatf(STAT_ARMOUR), '1 1 1');
	show(page_x * 2 / 3, top, "Ammo", getstatf(STAT_AMMO), '1 1 1');
};
