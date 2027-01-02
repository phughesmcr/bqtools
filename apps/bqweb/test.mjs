// Plays a level in bqweb.wasm without a browser: node apps/bqweb/test.mjs bqweb.wasm PROGRAM LEVEL HORDE
//
// It needs no files of Quake. Any compiled program and level will do, such as those of examples/horde. HORDE is the archive that the
// page has that game in.
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { readFile } from "node:fs/promises";

// Older versions of Node take a `.js` for something else than a module, unless it comes like this.
const load = async name => import(`data:text/javascript,${encodeURIComponent(await readFile(new URL(name, import.meta.url), "utf8"))}`);
const { Game } = await load("bqweb.js");
const { PER_STEP } = await load("card.js");
const { Fingers, Sharpness, Walk, scrollAt, stickFor } = await load("touch.js");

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

/// How many lines of `world` come, in parts that follow one another.
const worldLines = game => {
    let count = 0;
    game.world((line, lines, words) => {
        assert.ok(line === count && words.length % 8192 === 0);
        count += words.length / 8192;
        assert.ok(count <= lines);
    });
    return count;
};

// With a graphics card, the page gets steps instead of pixels. There's none in Node to take them.
assert.ok(first.samples === 0 && game.text("shader", 0, 0).startsWith("#version 300 es") && game.text("shader", 99, 0) === "");
game.call("card", game.table, "", now);
assert.ok(goOn(game, 1).samples === 1 && worldLines(game) > 0);
const numbers = game.list(0, steps => steps.length);
assert.ok(numbers > 0 && numbers % PER_STEP === 0, "the page takes as many numbers for a step as the game gives it");
const texels = () => {
    const parts = [];
    while (game.texels((line, lines, words) => parts.push({ line, lines, count: words.length / 8192 })));
    return parts;
};
const parts = texels();
assert.ok(parts.length > 0 && parts.every(({ line, lines, count }, i) => Number.isInteger(count) && line + count <= lines && line === (i && parts[i - 1].line + parts[i - 1].count)), "the texels come in whole lines, one part after the other");
assert.ok(goOn(game, 1).samples === 1 && worldLines(game) === 0 && texels().length === 0, "the world comes once");
game.call("card", game.table, "it fell out", now);
assert.ok(goOn(game, 1).samples === 0, "without the card the pixels come again");

// The player looks around, which makes another picture.
goOn(game, 60);
game.call("aim", game.table, 200, 0, now);
assert.ok(goOn(game, 1).sheets.find(({ sheet }) => sheet === VIEW).isNew, "the view turns with the mouse");

// Fingers. What the game makes of a stick, as in `Stick.eased`, gives back what the stick was for.
const isNear = (a, b, most = 1e-6) => Math.abs(a - b) <= most;
const eased = ([x, y]) => {
    const out = Math.hypot(x, y);
    const share = Math.min(Math.max(out - 0.175, 0) / 0.805, 1) ** 2;
    return out === 0 ? [0, 0] : [x / out * share, y / out * share];
};
for (const [x, y] of [[0, 0], [0.01, 0], [0.3, -0.4], [0, 1]]) assert.ok(eased(stickFor(x, y)).every((share, i) => isNear(share, [x, y][i])), `a stick for ${x}, ${y}`);
assert.ok(isNear(Math.hypot(...eased(stickFor(3, 4))), 1), "no stick goes further than its edge");

// The left thumb.
const thumb = new Walk(100, 200);
thumb.move(103, 200);
assert.deepEqual(thumb.stick(), [0, 0], "a thumb that lies still walks nowhere");
thumb.move(100, 174);
assert.ok(eased(thumb.stick()).every((share, i) => isNear(share, [0, -0.5][i])), "half of the way is half as fast");
thumb.move(100, 100);
assert.ok(isNear(eased(thumb.stick())[1], -1) && isNear(thumb.y, 146), "the middle comes along");
thumb.move(100, 192);
assert.ok(isNear(eased(thumb.stick())[1], 1), "so the way back is short");

// The right thumb, through the page's own listeners and into the game. At first it's half a turn for the width of the window.
const heard = {};
const part = { classList: { toggle() {} }, style: {} };
const place = { ...part, querySelector: () => part, querySelectorAll: () => [], parentElement: { addEventListener: (name, act) => heard[name] = act } };
Object.assign(globalThis, { innerWidth: 800, innerHeight: 400 });
const phone = await start();
phone.start([], "test", now, true);
goOn(phone, 60);
const fingers = new Fingers(place, { aim: (right, down) => phone.call("aim", phone.table, right, down, now) });
fingers.follow(true);
const touch = (name, x, y, target = { closest: () => null }) => heard[name]({ preventDefault() {}, changedTouches: [{ identifier: 1, clientX: x, clientY: y, target }] });
const run = line => {
    press(phone, "Backquote", "`");
    for (const letter of line) press(phone, letter === " " ? "Space" : `Key${letter.toUpperCase()}`, letter);
    press(phone, "Enter");
    goOn(phone, 1);
    const said = phone.text("copy", phone.table);
    press(phone, "Escape");
    goOn(phone, 1);
    return said;
};
/// Which way the player looks: down, and to the left.
const gaze = () => run("viewpos").match(/setpos .*/g).at(-1).split(" ").slice(4, 6).map(Number);
/// How far to the right and down the player turns for a thumb that goes so far in so many steps.
const swipe = (right, down, steps, target) => {
    const [pitch, yaw] = gaze();
    touch("touchstart", 500, 200, target);
    for (let i = 1; i <= steps; i++) {
        touch("touchmove", 500 + right * i / steps, 200 + down * i / steps);
        goOn(phone, 1);
    }
    const [low, left] = gaze();
    touch("touchend", 500 + right, 200 + down);
    goOn(phone, 30);
    assert.deepEqual(gaze(), [low, left], "nothing runs on after a swipe");
    return [(yaw - left + 540) % 360 - 180, low - pitch];
};
const turns = (swiped, right, down) => assert.ok(isNear(swiped[0], right, 0.3) && isNear(swiped[1], down, 0.3), `${swiped} instead of ${right}, ${down}`);
turns(swipe(200, 0, 1), 45, 0);
turns(swipe(-200, 0, 60), -45, 0);
turns(swipe(40, 80, 5), 9, 18);
turns(swipe(-40, -80, 5, { closest: () => ({ dataset: { bit: 7 } }) }), -9, -18);
run("sensitivity 2");
turns(swipe(200, 0, 3), 90, 0);

assert.deepEqual([0.05, 0.5, 0.95].map(scrollAt), [-1, 0, 1], "a menu scrolls at its ends");
const sharpness = new Sharpness();
for (let i = 0; i < 60; i++) sharpness.take(i % 3 === 0 ? 0.1 : FRAME);
assert.equal(sharpness.most, 2, "a slow picture now and then changes nothing");
for (let i = 0; i < 600; i++) sharpness.take(0.03);
assert.equal(sharpness.most, 1.25, "a slow phone gets fewer pixels, but not too few");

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

// Its pictures are the same when they are unpacked one by one, however late each comes back. The page does this with threads.
const paintOf = async withJobs => {
    const game = await Game.load(module);
    game.put("/quake/horde/pak0.pk3", new Uint8Array(horde));
    game.start([], "", now);
    game.call("card", game.table, "", now);
    goOn(game, 1);
    const paint = [];
    const put = (line, lines, words) => paint.push([line, lines, words.slice()]);
    const jobs = [];
    for (;;) {
        const job = withJobs ? game.nextJob() : undefined;
        if (job) jobs.push(job); else if (!game.texels(put)) break;
    }
    assert.equal(jobs.length > 100, withJobs);
    for (const [i, job] of jobs.reverse().entries()) {
        // Now and then a thread breaks.
        const words = i % 50 === 0 ? [] : game.doJob(job.bytes);
        if (words.length > 0) {
            assert.deepEqual([...words.subarray(0, 2)], [job.line, job.lines]);
            put(words[0], words[1], words.subarray(2));
        } else {
            game.takeBack(job);
            assert.ok(game.texels(put));
        }
    }
    assert.ok(!game.texels(put) && game.nextJob() === undefined);
    return paint.sort((a, b) => a[0] - b[0]);
};
const whole = paint => {
    const hash = createHash("sha256");
    let next = 0;
    for (const [line, lines, words] of paint) {
        assert.ok(line === next && line < lines);
        next = line + words.length / 8192;
        hash.update(words);
    }
    return hash.digest("hex");
};
assert.equal(whole(await paintOf(true)), whole(await paintOf(false)), "a job makes the same texels as the game itself");

assert.deepEqual(game.sort(["Quake/id1/pak0.pak", "Quake/quake.exe", "new.bsp"]), ["id1/pak0.pak", "", "id1/maps/new.bsp"]);
assert.equal(game.base(new Uint8Array(level)), "id1");
assert.deepEqual(game.sort(["new.bsp", "new.wad"], "valve"), ["valve/maps/new.bsp", "valve/new.wad"]);
assert.deepEqual(game.sort(["new.zip"]), ["id1/new.zip"]);
console.log("bqweb.wasm plays");
