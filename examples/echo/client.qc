// Echo: four bells play a tune, and you play it after them. Each time it gets one note longer.
//
// It has a font and sounds of its own, and a menu of its own on Escape.

// Has `a && b ? x : y` mean what it does in C. Without this, `&&` counts last.
#pragma flag enable cpriority

float time;

float() random = #7;
string(float number) ftos = #26;
float(float x) floor = #37;
void(string command) localcmd = #46;
float(string name) cvar = #45;
void(string name, string value) cvar_set = #72;
float(string name, string value, float flags) registercvar = #93;
float(string text, float has_colours, vector size) stringwidth = #327;
void(vector corner, vector size, vector colour, float alpha) drawfill = #323;
void(vector corner, string text, vector size, vector colour, float alpha, float flag) drawstring = #326;
float(string name, string files, string sizes) loadfont = #357;
void(string file) localsound = #177;
string(string first, ...) strcat = #115;
float(float least, float number, float most) bound = #96;

const float FALSE = 0;
const float TRUE = 1;

float drawfont;

// What CSQC_InputEvent is told about.
enum { KEY_DOWN, KEY_UP };
// The numbers that Quake has for keys without a letter.
const float K_ENTER = 13;
const float K_ESCAPE = 27;
const float K_UP = 128;
const float K_DOWN = 129;
const float K_LEFT = 130;
const float K_RIGHT = 131;

const float BELLS = 4;
const float LONGEST = 64;
// Seconds from one note of the tune to the next, and for how long a bell stays lit.
const float PACE = 0.5;
const float GLOW = 0.35;

// What goes on. WAITING is before the first game and after each.
enum { WAITING, LISTENING, ANSWERING };
float phase;
float tune[LONGEST];
// How many notes the tune has, and which is next: for the bells to play, or for you.
float length, place;
// When the bells go on.
float next_note;
float lit_bell, lit_until;

enum { GO_ON, START_AGAIN, LEAVE, CHOICES };
float is_paused, choice;
// The time of the game. It stands still behind the menu, and `seen` is the engine's when it was last told.
float clock, seen;

vector page;

void(float bell) ring = {
    lit_bell = bell;
    lit_until = clock + GLOW;
    localsound(strcat("bell", ftos(bell + 1), ".mp3"));
};

// Adds a note, and has the bells play the tune from the start.
void() lengthen = {
    // Some engines have `random` give 1 too.
    tune[length] = bound(0, floor(random() * BELLS), BELLS - 1);
    length = length + 1;
    place = 0;
    phase = LISTENING;
    next_note = clock + PACE * 2;
};

void() start = {
    length = 0;
    lengthen();
};

// The notes that you got right the last time, and the most so far, which the engine keeps.
float() score = { return length ? length - 1 : 0; };

void() lose = {
    phase = WAITING;
    if (score() > cvar("echo_best")) cvar_set("echo_best", ftos(score()));
};

void(float bell) answer = {
    ring(bell);
    if (bell != tune[place]) {
        lose();
        return;
    }
    place = place + 1;
    if (place < length) return;
    if (length == LONGEST) lose();
    else lengthen();
};

void() advance = {
    if (!is_paused) clock = clock + bound(0, time - seen, 0.1);
    seen = time;
    if (is_paused || phase != LISTENING || clock < next_note) return;
    if (place == length) {
        phase = ANSWERING;
        place = 0;
        return;
    }
    ring(tune[place]);
    place = place + 1;
    next_note = clock + PACE;
};

// Keys.

float(float key) bell_of = {
    switch (key) {
    case K_LEFT: return 0;
    case K_UP: return 1;
    case K_DOWN: return 2;
    case K_RIGHT: return 3;
    }
    return key >= '1' && key < '1' + BELLS ? key - '1' : -1;
};

void() choose = {
    is_paused = FALSE;
    if (choice == START_AGAIN) start();
    if (choice == LEAVE) localcmd("disconnect\n");
};

void(float key) press_in_menu = {
    if (key == K_ESCAPE) is_paused = FALSE;
    if (key == K_UP) choice = choice ? choice - 1 : CHOICES - 1;
    if (key == K_DOWN) choice = choice + 1 < CHOICES ? choice + 1 : 0;
    if (key == K_ENTER) choose();
};

void(float key) press = {
    if (key == K_ESCAPE) {
        is_paused = TRUE;
        choice = GO_ON;
    } else if (phase == WAITING) {
        if (key == K_ENTER) start();
    } else if (phase == ANSWERING) {
        float bell = bell_of(key);
        if (bell >= 0) answer(bell);
    }
};

// Escape is the game's own, as it returns true for it: the engine's menu stays shut unless somebody holds the key.
// So are all the keys that it knows. The others, such as the one for the console, stay the engine's.
float(float kind, float key, float character) CSQC_InputEvent = {
    if (kind != KEY_DOWN && kind != KEY_UP) return FALSE;
    if (key != K_ESCAPE && key != K_ENTER && bell_of(key) < 0) return FALSE;
    if (kind == KEY_DOWN) {
        if (is_paused) press_in_menu(key);
        else press(key);
    }
    return TRUE;
};

// The picture.

void(string text, float y, float size, vector colour) write = {
    vector letters = [size, size];
    drawstring([(page_x - stringwidth(text, FALSE, letters)) / 2, y], text, letters, colour, 1, 0);
};

vector(float bell) colour_of = {
    switch (bell) {
    case 0: return '0.66 0.2 0.16';
    case 1: return '0.68 0.48 0.12';
    case 2: return '0.17 0.52 0.27';
    }
    return '0.16 0.34 0.68';
};

void() draw_bells = {
    float width = page_x / 6;
    for (float i = 0; i < BELLS; i++) {
        float is_lit = i == lit_bell && clock < lit_until;
        vector corner = [page_x / 2 + (i - BELLS / 2) * width * 1.1 + width * 0.05, page_y * 0.36];
        // A bell that rings hangs a little lower.
        if (is_lit) corner_y = corner_y + width * 0.05;
        drawfill(corner, [width, width], colour_of(i) * (is_lit ? 1 : 0.35), 1);
        string digit = ftos(i + 1);
        vector letters = [width * 0.5, width * 0.5];
        corner_x = corner_x + (width - stringwidth(digit, FALSE, letters)) / 2;
        corner_y = corner_y + width * 0.25;
        drawstring(corner, digit, letters, is_lit ? '1 1 1' : '0.5 0.5 0.5', 1, 0);
    }
};

void() draw_menu = {
    write("PAUSED", page_y * 0.15, page_y * 0.14, '1 1 1');
    string names[CHOICES] = { "Go on", "Start again", "Leave" };
    for (float i = 0; i < CHOICES; i++) {
        float y = page_y * (0.45 + 0.12 * i);
        write(names[i], y, page_y * 0.07, i == choice ? '0.7 0.5 0.12' : '0.4 0.42 0.48');
    }
};

void(float width, float height, float has_no_menu) CSQC_UpdateView = {
    page = [width, height];
    drawfill('0 0', page, '0.03 0.035 0.06', 1);
    // The game waits while the engine's menu is open, and leaves the page to it.
    if (!has_no_menu) is_paused = TRUE;
    advance();
    if (!has_no_menu) return;
    if (is_paused) {
        draw_menu();
        return;
    }
    write("ECHO", height * 0.07, height * 0.16, '1 1 1');
    draw_bells();
    string line = "Enter to start";
    if (phase == LISTENING) line = "Listen";
    if (phase == ANSWERING) line = "Your turn: 1 2 3 4";
    write(line, height * 0.74, height * 0.06, '0.6 0.62 0.68');
    string so_far = strcat("Notes: ", ftos(score()), "   Best: ", ftos(cvar("echo_best")));
    write(so_far, height * 0.86, height * 0.04, '0.35 0.37 0.43');
};

void(float version, string engine, float number) CSQC_Init = {
    drawfont = loadfont("echo", "fonts/echo.ttf", "");
    // 1 has the engine keep it from one day to the next.
    registercvar("echo_best", "0", 1);
};
