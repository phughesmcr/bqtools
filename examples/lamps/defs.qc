// SPDX-License-Identifier: GPL-2.0-or-later
// Follows defs.qc in Quake's QuakeC, version 1.06. Copyright id Software and others: see COPYRIGHT.

// What the lamps need of the engine. Id's own engines refuse a program without all of their fields.
#pragma warning disable Q208
entity self, other, world;
float time;
void end_sys_globals;

.string classname, model, target, targetname;
.float frame, nextthink;
.void() think, use;
void end_sys_fields;

float TRUE = 1;
float CHAN_VOICE = 2;
float ATTN_NORM = 1;

float() random = #7;
void(entity e, float chan, string samp, float vol, float atten) sound = #8;
entity(entity start, .string fld, string match) find = #18;
