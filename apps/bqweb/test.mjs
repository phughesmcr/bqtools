// Plays a level in bqweb.wasm without a browser: node apps/bqweb/test.mjs bqweb.wasm PROGRAM LEVEL HORDE
//
// It needs no files of Quake. Any compiled program and level will do, such as those of examples/horde. HORDE is the archive that the
// page has that game in.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

// Older versions of Node take a `.js` for something else than a module, unless it comes like this.
const page = await readFile(new URL("bqweb.js", import.meta.url), "utf8");
const { Game } = await import(`data:text/javascript,${encodeURIComponent(page)}`);

const [wasm, program, level, horde] = await Promise.all(process.argv.slice(2, 6).map(path => readFile(path)));
const module = await WebAssembly.compile(wasm);
assert.deepEqual(WebAssembly.Module.imports(module), [], "the module asks the page for nothing");

const FRAME = 1 / 60;
const VIEW = 0;

/// Starts the level, with a palette from black to white. `kept` is what the player has from another time.
async function start(kept = []) {
    const game = await Game.load(module);
    game.put("/quake/id1/progs.dat", new Uint8Array(program));
    game.put("/quake/id1/maps/test.bsp", new Uint8Array(level));
    game.put("/quake/id1/gfx/palette.lmp", Uint8Array.from({ length: 768 }, (_, i) => i / 3));
    for (const [path, bytes] of kept) game.put(path, bytes);
    return game;
}

let now = 0;
const goOn = (game, pictures) => {
    let shown;
    for (let i = 0; i < pictures; i++) shown = game.goOn(640, 400, FRAME, true, now += FRAME);
    return shown;
};
const press = (game, place, text = "") => { for (const kind of [0, 2]) game.call("key", game.table, kind, place, text, 0, now); };

const game = await start();
assert.throws(() => game.start([], "nowhere", now), /nowhere/, "a level that isn't there says so");
game.start([], "test", now);

const first = game.goOn(640, 400, 0, true, now);
const view = first.sheets.find(({ sheet }) => sheet === VIEW);
assert.ok(view?.isNew && first.wantsMouse && !first.isOver, "the level shows, and wants the mouse");
assert.ok(new Set(new Uint32Array(game.pixels(view).slice().buffer)).size > 8, "the view has something in it");
assert.equal(game.listen(800).length, 1600);

// With a graphics card, the page gets steps instead of pixels. There's none in Node to take them.
assert.ok(first.samples === 0 && game.text("shader", 0, 0).startsWith("#version 300 es") && game.text("shader", 99, 0) === "");
game.call("card", game.table, "", now);
assert.ok(goOn(game, 1).samples === 1 && game.list(0, steps => steps.length) % 17 === 0 && game.list(1, world => world.length) > 0);
assert.ok(goOn(game, 1).samples === 1 && game.list(1, world => world.length) === 0, "the world comes once");
game.call("card", game.table, "it fell out", now);
assert.ok(goOn(game, 1).samples === 0, "without the card the pixels come again");

// The player looks around, which makes another picture.
goOn(game, 60);
game.call("aim", game.table, 200, 0, now);
assert.ok(goOn(game, 1).sheets.find(({ sheet }) => sheet === VIEW).isNew, "the view turns with the mouse");

// What the game's letters lack comes with its place, and the page writes it.
press(game, "KeyT", "t");
press(game, "KeyE", "é");
const said = goOn(game, 1).sheets.find(({ hasStrays }) => hasStrays);
assert.ok(said && game.pixels(said).length === said.width * said.height * 4, "that sheet has all of the window's pixels");
const [stray, ...others] = game.strays(said);
assert.ok(others.length === 0 && stray.letter === "é" && stray.width === stray.height && stray.x > stray.y, "one letter is missing");
press(game, "Escape");
assert.ok(!goOn(game, 1).sheets.some(({ hasStrays }) => hasStrays));

press(game, "F6");
goOn(game, 2);
const kept = [...game.kept(now)];
assert.ok(kept.some(([path, bytes]) => path === "/saves/bqtools/id1/quick.sav" && bytes.length > 0), "the page gets the save");
assert.deepEqual([...game.kept(now)], [], "and gets it once");

assert.ok(!game.goOn(640, 400, FRAME, false, now += FRAME).wantsMouse, "the game waits for a player who's away");
assert.ok(goOn(game, 1).wantsMouse, "and goes on after that");

// Another time, the save is there again.
const later = await start(kept);
later.start([], "test", now);
press(later, "F9");
assert.ok(!goOn(later, 2).isOver);
press(later, "Backquote", "`");
assert.ok(!goOn(later, 2).wantsMouse, "the console gives the mouse back");
assert.ok(later.text("copy", later.table).length > 0, "and its text can be copied");
for (const letter of "quit") press(later, `Key${letter.toUpperCase()}`, letter);
press(later, "Enter");
assert.ok(goOn(later, 2).isOver, "quit ends the game");

// Our own game begins as soon as it's there, without a menu.
const own = await Game.load(module);
own.put("/quake/horde/pak0.pk3", new Uint8Array(horde));
own.start([], "", now);
const begun = goOn(own, 60);
assert.ok(begun.wantsMouse && !begun.isOver && begun.sheets.some(({ sheet }) => sheet === VIEW), "Horde begins");
press(own, "F6");
goOn(own, 2);
assert.ok([...own.kept(now)].some(([path]) => path === "/saves/bqtools/horde/quick.sav"), "and keeps its saves apart");

assert.deepEqual(game.sort(["Quake/id1/pak0.pak", "Quake/quake.exe", "new.bsp"]), ["id1/pak0.pak", "", "id1/maps/new.bsp"]);
assert.equal(game.base(new Uint8Array(level.subarray(0, 160))), "id1");
assert.deepEqual(game.sort(["new.bsp", "new.wad"], "valve"), ["valve/maps/new.bsp", "valve/new.wad"]);
console.log("bqweb.wasm plays");
