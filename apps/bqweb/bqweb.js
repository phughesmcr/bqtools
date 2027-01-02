// The page around bqweb.wasm. This one file does for four places: in a page it's the page, in its audio worklet it plays the
// sound, in its workers it unpacks pictures, and Node takes only `Game` from it, for the tests.

const RATE = 48000;

/// How far ahead sound is made, in seconds. A picture can take a while, and the sound mustn't stop for it.
const AHEAD = 0.08;

/// The sheets that `canvas.blood` numbers.
const SHEETS = 17;
const VIEW = 0;
const HEAD = 5;
const PER_SHEET = 9;

/// How many numbers a line of the card's textures has, and how many lines of `world` come at a time: 4 MiB.
const PER_LINE = 8192;
const WORLD_LINES = 128;

/// Twice as many made no start faster on a Mac with 8 fast cores, and each takes some 30 MB while it's there.
const MOST_HELPERS = 4;
/// A phone closes a page that takes too much memory.
const MOST_ON_PHONES = 2;

/// The bits of a sheet.
const IS_NEW = 1;
const HAS_STRAYS = 2;

const IS_OVER = 1;
const WANTS_MOUSE = 2;
const WANTS_SCREEN = 4;

/// The games that lie beside the page: our own, and LibreQuake if whoever made the page had one. It plays without its music too.
const HORDE = { name: "Horde", shelf: "horde", files: ["horde/pak0.pk3"], music: [] };
const LIBREQUAKE = {
    name: "LibreQuake",
    shelf: "free",
    files: ["id1/pak0.pak", "id1/pak1.pak"],
    music: [2, 3, 4, 5, 6, 7, 8, 9, 10, 11].map(track => `id1/music/track${String(track).padStart(2, "0")}.ogg`),
};

/// Writes a letter that the game's font lacks in the middle of its place, with a shadow, as the game's have a dark edge.
function write(context, { x, y, width, height, colour, letter }) {
    context.font = `bold ${height * 9 / 8}px system-ui, sans-serif`;
    context.textAlign = "center";
    context.textBaseline = "alphabetic";
    for (const [off, style] of [[height * 0.075, "#0a0c12"], [0, colour]]) {
        context.fillStyle = style;
        context.fillText(letter, x + width / 2 + off, y + height * 7 / 8 + off);
    }
}

/// The module, with text and bytes instead of numbers. Its memory moves when it grows, so nothing keeps a view of it.
export class Game {
    static async load(program) { return new Game((await WebAssembly.instantiate(program, {})).exports); }

    constructor(exports) {
        this.exports = exports;
        exports.__wasm_call_ctors?.();
        this.table = exports.bqweb_new();
        this.room = { at: 0, size: 0 };
    }

    /// Calls `bqweb_NAME`. Text and bytes go into the module's memory for as long as that takes.
    call(name, ...values) {
        const lent = [];
        const numbers = values.flatMap(value => {
            if (typeof value === "string") value = new TextEncoder().encode(value);
            if (!(value instanceof Uint8Array)) return [value];
            const at = this.lend(value.length);
            new Uint8Array(this.exports.memory.buffer, at, value.length).set(value);
            lent.push([at, value.length]);
            return [at, value.length];
        });
        try {
            return this.exports[`bqweb_${name}`](...numbers);
        } finally {
            for (const [at, size] of lent) this.exports.blood_free(at, Math.max(size, 1));
        }
    }

    lend(size) {
        const at = this.exports.blood_alloc(Math.max(size, 1), 16) >>> 0;
        if (at === 0) throw new Error("There isn't enough memory for this game.");
        return at;
    }

    /// Room for an answer of so many bytes. It stays for the next one.
    answer(size) {
        if (this.room.size < size) {
            if (this.room.size > 0) this.exports.blood_free(this.room.at, this.room.size);
            this.room = { at: this.lend(size), size };
        }
        return this.room.at;
    }

    /// Asks for bytes whose length only the module knows.
    bytes(name, ...values) {
        for (let size = 4096; ;) {
            const at = this.answer(size);
            const length = this.call(name, ...values, at, size) >>> 0;
            if (length <= size) return new Uint8Array(this.exports.memory.buffer, at, length).slice();
            size = length;
        }
    }

    text(name, ...values) { return new TextDecoder().decode(this.bytes(name, ...values)); }

    put(path, bytes) {
        if (!this.call("put", this.table, path, bytes)) throw new Error(`There's no room for ${path}.`);
    }

    /// Starts a game. `byTouch` says that the player has only their fingers.
    start(mods, level, now, byTouch = false) {
        const today = new Date();
        if (!this.call("start", this.table, mods.join("\n"), level, today / 1000, -60 * today.getTimezoneOffset(), byTouch ? 1 : 0, now)) throw new Error(this.why());
    }

    /// Why the game didn't start, or what ended it.
    why() { return this.text("why", this.table); }

    /// Goes on with the game, and tells what to show. The numbers are as in `web.blood`.
    goOn(width, height, took, isHere, now) {
        const most = HEAD + SHEETS * PER_SHEET;
        const at = this.answer(most * 4);
        const count = this.call("go_on", this.table, width, height, took, isHere ? 1 : 0, Date.now() / 1000, now, at, most);
        const [bits, heavy, light, lasts, samples, ...rest] = new Int32Array(this.exports.memory.buffer, at, count);
        const sheets = [];
        for (let i = 0; i < rest.length; i += PER_SHEET) {
            const [sheet, left, top, width, height, across, down, shade, news] = rest.slice(i, i + PER_SHEET);
            sheets.push({ sheet, left, top, width, height, across, down, shade, isNew: (news & IS_NEW) !== 0, hasStrays: (news & HAS_STRAYS) !== 0 });
        }
        return { isOver: (bits & IS_OVER) !== 0, wantsMouse: (bits & WANTS_MOUSE) !== 0, wantsScreen: (bits & WANTS_SCREEN) !== 0, heavy, light, lasts, samples, sheets };
    }

    /// The pixels of a sheet, until the next call.
    pixels({ sheet, across, down }) {
        const size = across * down * 4;
        const at = this.answer(size);
        if (!this.call("pixels", this.table, sheet, at, size)) throw new Error(`Sheet ${sheet} has another size.`);
        return new Uint8ClampedArray(this.exports.memory.buffer, at, size);
    }

    /// The letters over a sheet that the game's font lacks, and where they go.
    strays({ sheet }) {
        return this.text("strays", this.table, sheet).split("\n").map(line => {
            const [, x, y, width, height, colour, letter] = /^(-?\d+) (-?\d+) (\d+) (\d+) (\d+) (.*)$/.exec(line);
            return { x: +x, y: +y, width: +width, height: +height, colour: `#${(+colour).toString(16).padStart(6, "0")}`, letter };
        });
    }

    /// Lends one of the lists for the graphics card to `use`, for as long as that takes.
    list(number, use) { return this.lendWords(use, "list", this.table, number); }

    /// Lends what the graphics card reads as `world`, unless it has that already. It can be large, so it comes in parts: the line where a part
    /// starts, how many lines there are in all, and then the numbers.
    world(use) {
        const lines = this.call("world", this.table, 0, this.answer(4), 0);
        if (lines === 0) return;
        const size = WORLD_LINES * PER_LINE * 4;
        const at = this.lend(size);
        try {
            for (let line = 0; line < lines; line += WORLD_LINES) {
                this.call("world", this.table, line, at, size / 4);
                use(line, lines, new Uint32Array(this.exports.memory.buffer, at, Math.min(WORLD_LINES, lines - line) * PER_LINE));
            }
        } finally {
            this.exports.blood_free(at, size);
        }
    }

    /// Lends the next texels that the card lacks: the line of `paint` where they start, how many lines that should have, and then the
    /// texels. It returns whether there were any.
    texels(use) {
        return this.lendWords(words => {
            if (words.length === 0) return false;
            use(words[0], words[1], words.subarray(2));
            return true;
        }, "texels", this.table);
    }

    /// The next picture for the card that another thread can unpack, or nothing if `texels` has what comes next. The bytes are for `doJob`
    /// of any module.
    nextJob() {
        const bytes = this.bytes("next_job", this.table);
        if (bytes.length === 0) return undefined;
        const [line, lines] = new Uint32Array(bytes.buffer, 0, 2);
        return { line, lines, bytes };
    }

    /// Does such a job, and returns what `texels` lends: the two lines, and the texels after them. It's empty if a file is damaged.
    doJob(bytes) { return this.lendWords(words => words.slice(), "do_job", bytes); }

    /// Takes a job back that nobody else could do. Its texels are the next ones then.
    takeBack({ bytes }) { this.call("take_back", this.table, bytes); }

    /// Lends what a function answers in numbers of four bytes. There can be many, so they have no room that stays.
    lendWords(use, name, ...values) {
        const length = this.call(name, ...values, this.answer(4), 0) >>> 0;
        const at = this.lend(length * 4);
        try {
            const count = this.call(name, ...values, at, length) >>> 0;
            return use(new Uint32Array(this.exports.memory.buffer, at, count));
        } finally {
            this.exports.blood_free(at, Math.max(length * 4, 1));
        }
    }

    listen(frames) {
        const at = this.answer(frames * 8);
        this.call("listen", this.table, at, frames * 2);
        return new Float32Array(this.exports.memory.buffer, at, frames * 2).slice();
    }

    /// The files that the player saved or changed since the last call, with their paths.
    *kept(now) {
        for (let path; (path = this.text("next_to_keep", this.table, now)) !== "";) yield [path, this.bytes("read", this.table, path)];
    }

    /// The folder of the game that a level is for. Hexen II's start as Quake's do, so it takes the whole file.
    base(level) { return this.text("base", level); }

    /// Where dropped files go, by their paths. Those in no folder go to `base`. One that's of no use has an empty place.
    sort(paths, base = "id1") { return this.text("sort", base, paths.join("\n")).split("\n"); }
}

/// Plays the pieces that the page sends, one after another, and silence when there are none.
function playPieces() {
    registerProcessor("bqweb", class extends AudioWorkletProcessor {
        constructor() {
            super();
            this.pieces = [];
            this.at = 0;
            this.port.onmessage = ({ data }) => this.pieces.push(data);
        }

        process(_, [[left, right]]) {
            for (let i = 0; i < left.length && this.pieces.length > 0; i++) {
                left[i] = this.pieces[0][this.at];
                right[i] = this.pieces[0][this.at + 1];
                this.at += 2;
                if (this.at >= this.pieces[0].length) {
                    this.pieces.shift();
                    this.at = 0;
                }
            }
            return true;
        }
    });
}

/// Unpacks the pictures that the page sends, one after another. The module comes first.
function unpackPictures() {
    let module;
    onmessage = async ({ data }) => {
        if (data instanceof WebAssembly.Module) return module = Game.load(data);
        const words = (await module).doJob(data);
        postMessage(words, [words.buffer]);
    };
}

/// Threads that unpack pictures while the page goes on. Each has the module too, but no game.
class Helpers {
    /// There are up to `most`. `take` gets each job back with its texels, or without any if nobody could do it.
    constructor(program, most, take) {
        this.take = take;
        const count = Math.min(Math.max((navigator.hardwareConcurrency ?? 2) - 1, 1), most);
        this.all = Array.from({ length: count }, () => {
            const helper = { worker: new Worker(import.meta.url, { type: "module" }), jobs: [] };
            helper.worker.onmessage = ({ data }) => this.take(helper.jobs.shift(), data);
            helper.worker.onerror = () => this.lose(helper);
            helper.worker.postMessage(program);
            return helper;
        });
    }

    get areThere() { return this.all.length > 0; }

    get haveJobs() { return this.all.some(({ jobs }) => jobs.length > 0); }

    /// Whether each has one job to do and another to go on with.
    get areBusy() { return this.areThere && this.all.every(({ jobs }) => jobs.length > 1); }

    give(job) {
        const { worker, jobs } = this.all.reduce((least, helper) => helper.jobs.length < least.jobs.length ? helper : least);
        jobs.push(job);
        worker.postMessage(job.bytes);
    }

    /// One broke, or never came.
    lose(helper) {
        this.all = this.all.filter(other => other !== helper);
        helper.worker.terminate();
        for (const job of helper.jobs) this.take(job, []);
    }

    stop() {
        for (const { worker } of this.all) worker.terminate();
        this.all = [];
    }
}

/// The speakers. A browser keeps them silent until the player has clicked or pressed a key.
class Speakers {
    static async open() {
        const context = new AudioContext({ sampleRate: RATE, latencyHint: "interactive" });
        await context.audioWorklet.addModule(import.meta.url);
        return new Speakers(context);
    }

    constructor(context) {
        this.context = context;
        this.node = new AudioWorkletNode(context, "bqweb", { numberOfInputs: 0, outputChannelCount: [2] });
        this.node.connect(context.destination);
        /// Up to when there is sound, by the clock of the speakers.
        this.until = 0;
    }

    /// Has the game make as much sound as is missing.
    goOn(game) {
        if (this.context.state !== "running") return;
        const now = this.context.currentTime;
        this.until = Math.max(this.until, now);
        const missing = Math.floor((now + AHEAD - this.until) * RATE);
        if (missing < 256) return;
        const piece = game.listen(missing);
        this.node.port.postMessage(piece, [piece.buffer]);
        this.until += missing / RATE;
    }
}

/// What the player keeps, in the browser's own storage. `shelf` keeps LibreQuake's saves apart from those of other games.
class Cupboard {
    static async open(shelf) {
        const asked = indexedDB.open("bqweb", 1);
        asked.onupgradeneeded = () => asked.result.createObjectStore("kept");
        return new Cupboard(await answerOf(asked), shelf);
    }

    constructor(base, shelf) {
        this.base = base;
        this.shelf = shelf;
    }

    store(mode) { return this.base.transaction("kept", mode).objectStore("kept"); }

    keep(path, bytes) { return answerOf(this.store("readwrite").put(bytes, [this.shelf, path])); }

    async all() {
        const mine = IDBKeyRange.bound([this.shelf], [this.shelf, []]);
        const store = this.store("readonly");
        const [keys, files] = await Promise.all([answerOf(store.getAllKeys(mine)), answerOf(store.getAll(mine))]);
        return keys.map(([, path], i) => [path, files[i]]);
    }
}

const answerOf = request => new Promise((resolve, reject) => {
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
});

/// Reads a file from beside the page, or returns nothing if there's none. `tell` hears how many bytes of it are there, and
/// how many it has, or nothing if the server doesn't say.
async function fetchFile(path, tell = () => {}) {
    const response = await fetch(path);
    if (!response.ok) return undefined;
    // Of a file that comes compressed, this is the size that it has on its way.
    const all = !response.headers.get("Content-Encoding") && Number(response.headers.get("Content-Length")) || undefined;
    const pieces = [];
    let length = 0;
    for (const reader = response.body.getReader(); ;) {
        const { done, value } = await reader.read();
        if (done) break;
        pieces.push(value);
        length += value.length;
        tell(length, all);
    }
    return new Uint8Array(await new Blob(pieces).arrayBuffer());
}

/// Every file in what the player dropped, with its path.
async function droppedFiles(transfer) {
    const found = [];
    const walk = async entry => {
        if (entry.isFile) return found.push([entry.fullPath, await new Promise((resolve, reject) => entry.file(resolve, reject))]);
        // A browser lists a folder in pieces, and an empty one is the last.
        const reader = entry.createReader();
        for (let entries; (entries = await new Promise((resolve, reject) => reader.readEntries(resolve, reject))).length > 0;) {
            for (const inside of entries) await walk(inside);
        }
    };
    // The list is empty once this function has waited for anything.
    for (const entry of [...transfer.items].map(item => item.webkitGetAsEntry()).filter(entry => entry)) await walk(entry);
    return found;
}

/// Whether this is a level in no folder.
const isLooseLevel = path => /^\/?[^/]+\.bsp$/i.test(path);

const folderOf = place => place.split("/")[0];
const isBase = place => ["id1", "data1", "baseq2", "valve"].includes(folderOf(place));

/// Whether this is only a level, or something for one.
const isExtra = place => /^\w+\/(maps\/.+|[^/]+\.(wad|zip))$/.test(place);

/// Whether these files have a game itself among them, and not only a level or a mod for it. Levels of Quake II and Half-Life
/// need nothing else for looking around in them.
const haveBase = files => files.some(([place]) => isBase(place) && (!isExtra(place) || ["baseq2", "valve"].includes(folderOf(place))));
const seconds = () => performance.now() / 1000;
const megabytes = bytes => (bytes / 1e6).toFixed(1);

/// Safari has it, but not in Lockdown Mode.
const NEEDS_WEBASSEMBLY = "The game needs WebAssembly, which this browser doesn't have, or has turned off. Safari's Lockdown Mode does that: leave this page out of it in the settings for this website.";

/// A screen with a side shorter than this is a phone's, in pixels of the page.
const PHONE = 600;

class Page {
    constructor() {
        this.program = this.loadProgram();
        this.canvases = Array.from({ length: SHEETS }, () => {
            const canvas = document.createElement("canvas");
            canvas.hidden = true;
            document.getElementById("game").append(canvas);
            return canvas;
        });
        this.canvases[VIEW].className = "view";
        this.took = 0;
        this.wantsMouse = false;
        this.wantsScreen = false;
        // What a phone or a tablet has first of all are fingers.
        this.isByTouch = matchMedia("(pointer: coarse)").matches;
        this.element("by-keys").hidden = this.isByTouch;
        this.element("by-fingers").hidden = !this.isByTouch;
        // Whoever clicks before that hears it again.
        this.program.catch(error => { this.element("why").textContent ||= error.message; });
        this.listenToPlayer();
        this.lookForFreeGame();
        this.lookForFilm();
    }

    async loadProgram() {
        if (!globalThis.WebAssembly) throw new Error(NEEDS_WEBASSEMBLY);
        // Some servers don't say what the file is, and then it has to be there whole first.
        try { return await WebAssembly.compileStreaming(fetch("bqweb.wasm")); } catch {
            return WebAssembly.compile(await (await fetch("bqweb.wasm")).arrayBuffer());
        }
    }

    element(id) { return document.getElementById(id); }

    /// A link can name a level, as in `?level=lq_e0m1`. It opens at once if LibreQuake is here.
    async lookForFreeGame() {
        const isHere = (await fetch(LIBREQUAKE.files[0], { method: "HEAD" }).catch(() => ({ ok: false }))).ok;
        this.element("free").hidden = this.element("free-says").hidden = !isHere;
        this.element("free-gets").hidden = isHere;
        const level = new URLSearchParams(location.search).get("level");
        if (isHere && level !== null) this.play([], [], level);
    }

    /// Behind the door plays a film, if whoever made the page had one.
    async lookForFilm() {
        if (matchMedia("(prefers-reduced-motion: reduce)").matches || !(await fetch("film.mp4", { method: "HEAD" }).catch(() => ({ ok: false }))).ok) return;
        const film = Object.assign(document.createElement("video"), { id: "film", muted: true, loop: true, autoplay: true, playsInline: true, src: "film.mp4" });
        if (this.element("door").classList.contains("over") || this.game) return;
        this.element("door").before(film);
        this.element("door").classList.add("over");
    }

    /// Shows the door again, with what went wrong if anything did.
    openDoor(why = "") {
        this.game = undefined;
        this.sendHelpersAway();
        for (const id of ["touch", "upright"]) this.element(id).hidden = true;
        this.element("why").textContent = why;
        this.element("wait").hidden = true;
        this.element("choice").hidden = false;
        this.element("door").hidden = false;
        this.element("door").classList.add("over");
        if (document.pointerLockElement) document.exitPointerLock();
    }

    wait(what, share) {
        this.element("why").textContent = "";
        this.element("wait").hidden = false;
        this.element("choice").hidden = true;
        this.element("what").textContent = what;
        if (share === undefined) this.element("bar").removeAttribute("value"); else this.element("bar").value = share;
    }

    /// Loads the files of a game that lies beside the page, all at once, and shows how far that is while the player waits for `start`.
    fetchGame({ name, files }, start) {
        const parts = files.map(() => [0, undefined]);
        return Promise.all(files.map((path, i) => fetchFile(path, (there, all) => {
            if (this.latest !== start) return;
            parts[i] = [there, all];
            const come = parts.reduce((sum, part) => sum + part[0], 0);
            const isKnown = parts.every(part => part[1] !== undefined);
            const whole = isKnown ? parts.reduce((sum, part) => sum + part[1], 0) : undefined;
            this.wait(`Loading ${name}: ${megabytes(come)}${isKnown ? ` of ${megabytes(whole)}` : ""} MB`, isKnown ? come / whole : undefined);
        })));
    }

    /// Takes the files that the player chose, once they're there.
    async take(coming) {
        try { await this.sortOut(await coming); } catch (error) { this.openDoor(error.message); }
    }

    /// Finds the games in these files. With several mods among them, the player says which one to play.
    async sortOut(files) {
        const sorter = await Game.load(await this.program);
        const [, level] = files.find(([path]) => isLooseLevel(path)) ?? [];
        const base = level && sorter.base(new Uint8Array(await level.arrayBuffer()));
        const places = sorter.sort(files.map(([path]) => path), base);
        const found = files.map(([, file], i) => [places[i], file]).filter(([place]) => place !== "");
        if (found.length === 0) return this.openDoor("There's no game in that. It takes the folder that has id1 in it, a mod, a .pak, a .bsp or a .zip with levels.");
        const mods = [...new Set(found.map(([place]) => place).filter(place => !isBase(place)).map(folderOf))].sort();
        // A level goes by its name, and a ZIP by its path, as the game chooses a level in it.
        const levels = found.map(([place]) => /^\w+\/[^/]+\.zip$/.test(place) ? `/quake/${place}` : place.match(/^\w+\/maps\/(.+)\.bsp$/)?.[1]).filter(name => name);
        // Whoever brings a single one wants to be in it.
        const first = mods.length === 0 && levels.length === 1 && found.every(([place]) => isExtra(place)) ? levels[0] : "";
        const start = mod => this.play(found.filter(([place]) => isBase(place) || folderOf(place) === mod), mod === undefined ? [] : [mod], first);
        if (mods.length === 0 || mods.length === 1 && !haveBase(found)) return start(mods[0]);
        this.openDoor();
        this.element("mods").hidden = false;
        this.element("mods").replaceChildren(...[undefined, ...mods].map(mod => {
            const button = document.createElement("button");
            button.textContent = mod ?? "The game itself";
            button.onclick = () => start(mod);
            return button;
        }));
    }

    /// Plays a game with these files. If they lack a game itself, `free` is the one for that, from beside the page.
    async play(files, mods, level, free = LIBREQUAKE) {
        // Whoever starts another game meanwhile wants that one.
        const start = this.latest = {};
        try {
            this.game = undefined;
            this.sendHelpersAway();
            this.wantsMouse = false;
            this.element("door").hidden = false;
            this.element("mods").hidden = true;
            const isOwn = haveBase(files);
            this.wait(isOwn ? "Loading" : `Loading ${free.name}`);
            if (this.touched) this.fillPhone();
            // The browser takes this as an answer to the click only if nothing has been waited for.
            const speakers = this.speakers ??= Speakers.open().catch(() => undefined);
            // The module may still be on its way too.
            const [program, beside] = await Promise.all([this.program, isOwn ? [] : this.fetchGame(free, start)]);
            if (beside.includes(undefined)) throw new Error(`This needs Quake too, and ${free.name} isn't here. Drop the folder that has both in it.`);
            this.module = program;
            const game = await Game.load(program);
            for (const [i, [place, file]] of files.entries()) {
                this.wait(`Reading ${place}`, i / files.length);
                game.put(`/quake/${place}`, new Uint8Array(await file.arrayBuffer()));
            }
            for (const [i, bytes] of beside.entries()) game.put(`/quake/${free.files[i]}`, bytes);
            const cupboard = await Cupboard.open(isOwn ? "own" : free.shelf).catch(() => undefined);
            this.element("lost").hidden = cupboard !== undefined;
            for (const [path, bytes] of await cupboard?.all() ?? []) game.put(path, bytes);
            this.wait("Starting");
            // One more picture, so that the words show before the module keeps the page waiting.
            await new Promise(resolve => requestAnimationFrame(() => setTimeout(resolve)));
            this.sound = await speakers;
            if (this.latest !== start) return;
            game.start(mods, level, seconds(), this.isByTouch);
            await this.findCard(game);
            if (this.latest !== start) return;
            this.cupboard = cupboard;
            this.isAway = !document.hasFocus();
            this.game = game;
            this.shown = undefined;
            requestAnimationFrame(() => this.goOn(game));
            this.keepOften(game);
            if (!isOwn) this.fetchMusic(game, free);
        } catch (error) {
            if (this.latest !== start) return;
            this.latest = undefined;
            this.openDoor(error.message);
        }
    }

    /// The game's first picture is there.
    enter() {
        this.element("door").hidden = true;
        this.element("film")?.remove();
        this.element("touch").hidden = this.fingers === undefined;
    }

    /// Gets the graphics card ready for the view, once for all games, and tells the game whether there's one.
    async findCard(game) {
        let why = "";
        try {
            const card = this.card ?? await (await import("./card.js")).Card.open(game);
            // Another game can have got one meanwhile.
            this.card ??= card;
            this.element("game").prepend(this.card.canvas);
        } catch (error) { why = error.message; }
        game.call("card", game.table, why, seconds());
    }

    /// The music comes while the game goes on already.
    async fetchMusic(game, { music }) {
        for (const path of music) {
            const bytes = await fetchFile(path).catch(() => undefined);
            if (bytes === undefined || this.game !== game) return;
            game.put(`/quake/${path}`, bytes);
        }
    }

    /// Runs something of the game's. If the module breaks, the game is over, but the page isn't.
    try(game, work) {
        try { return work(); } catch (error) {
            if (this.game === game) this.openDoor(`The game broke: ${error.message}`);
            return undefined;
        }
    }

    /// One picture, and the next one after that.
    goOn(game) {
        if (this.game !== game) return;
        const now = seconds();
        // Filling the card says nothing of how fast it draws.
        if (this.shown === undefined) this.fingers?.sharpness.take(now - this.began);
        this.began = now;
        this.turn(game);
        requestAnimationFrame(() => this.goOn(game));
    }

    /// A new level can have hundreds of textures for the card, and unpacking them all takes a slow browser seconds. So its first picture
    /// takes several turns, and the page answers between them.
    turn(game) {
        this.try(game, () => {
            const began = seconds();
            this.readPad(game);
            this.openMenu();
            const isUpright = this.fingers !== undefined && innerWidth < Math.min(innerHeight, PHONE);
            this.element("upright").hidden = !isUpright;
            const ratio = this.ratio;
            this.shown ??= game.goOn(Math.round(innerWidth * ratio), Math.round(innerHeight * ratio), this.took, !this.isAway && !isUpright, seconds());
            const shown = this.shown;
            if (shown.samples > 0 && !this.fillCard(game)) return;
            this.shown = undefined;
            if (!this.element("door").hidden) this.enter();
            this.fingers?.follow(shown.wantsMouse);
            this.show(game, shown, ratio);
            this.sound?.goOn(game);
            this.took = seconds() - began;
            this.followMouse(shown);
            if (shown.wantsScreen !== this.wantsScreen) this.changeScreen(this.wantsScreen = shown.wantsScreen);
            if (shown.lasts > 0) this.pad?.vibrationActuator?.playEffect?.("dual-rumble", { duration: shown.lasts, strongMagnitude: shown.heavy / 100, weakMagnitude: shown.light / 100 });
            if (shown.isOver) {
                this.keep(game);
                this.openDoor(game.why());
            }
        });
    }

    /// How many pixels of the picture there are for each of the page's.
    get ratio() { return Math.min(devicePixelRatio, this.fingers?.sharpness.most ?? Infinity); }

    /// Opens the menu for a player who took the mouse back with Esc. Another window or tab takes the mouse too, a moment before
    /// it's in front, and then the game only waits.
    openMenu() {
        if (this.isAway) this.lostMouse = undefined;
        if (this.lostMouse === undefined || seconds() < this.lostMouse + 0.1) return;
        this.lostMouse = undefined;
        for (const kind of [0, 2]) this.key(kind, "Escape");
    }

    /// The player does something else. A page can't take the mouse back by itself, so it takes a click or a key to go on.
    leave() {
        this.isAway = true;
        this.key(3, "");
    }

    show(game, { samples, sheets }, ratio) {
        const canvases = this.card ? [this.card.canvas, ...this.canvases] : this.canvases;
        // A phone's round corners and its notch hide what's drawn there.
        const { paddingLeft, paddingRight } = getComputedStyle(this.element("game"));
        const [atLeft, atRight] = [paddingLeft, paddingRight].map(side => Math.round(parseFloat(side) * ratio));
        const width = Math.round(innerWidth * ratio);
        for (const canvas of canvases) canvas.isWanted = false;
        for (const sheet of sheets) {
            const isByCard = sheet.sheet === VIEW && samples > 0;
            const canvas = isByCard ? this.card.canvas : this.canvases[sheet.sheet];
            canvas.isWanted = true;
            for (const side of ["width", "height"]) canvas.style[side] = `${sheet[side]}px`;
            // As a size, a browser would round this to whole pixels of the page, and some columns of texels would be wider than others.
            // The card draws upside down.
            const [top, up] = isByCard ? [sheet.top + sheet.height, -1] : [sheet.top, 1];
            const aside = sheet.width >= width ? 0 : sheet.left === 0 ? atLeft : sheet.left + sheet.width === width ? -atRight : 0;
            canvas.style.transform = `scale(${1 / ratio}) translate(${sheet.left + aside}px, ${top}px) scaleY(${up})`;
            canvas.style.background = `rgb(10 12 18 / ${sheet.shade}%)`;
            if (isByCard) {
                this.drawByCard(game, sheet, samples);
                continue;
            }
            if (!sheet.isNew || sheet.across * sheet.down === 0) continue;
            if (canvas.width !== sheet.across || canvas.height !== sheet.down) Object.assign(canvas, { width: sheet.across, height: sheet.down });
            const context = canvas.getContext("2d");
            context.putImageData(new ImageData(game.pixels(sheet), sheet.across, sheet.down), 0, 0);
            if (sheet.hasStrays) for (const stray of game.strays(sheet)) write(context, stray);
        }
        for (const canvas of canvases) canvas.hidden = !canvas.isWanted;
    }

    drawByCard(game, { width, height }, samples) { this.useCard(game, () => this.card.draw(game, width, height, samples)); }

    /// Gives the card some of the texels that it lacks for the picture, and returns whether it has them all. If they're many, others help.
    fillCard(game) {
        const isFull = this.useCard(game, () => this.card.fill(game, this.helpers));
        if (isFull || !this.card) this.sendHelpersAway(); else this.helpers ??= this.findHelpers(game);
        if (!isFull && this.card && !this.element("door").hidden) this.wait("Starting", this.card.share);
        return isFull;
    }

    findHelpers(game) {
        const helpers = new Helpers(this.module, this.isByTouch ? MOST_ON_PHONES : MOST_HELPERS, (job, words) => {
            // Those that were sent away can still have something on its way.
            if (this.helpers !== helpers) return;
            this.try(game, () => {
                this.useCard(game, () => {
                    if (words.length > 0) return this.card.put(words[0], words[1], words.subarray(2));
                    game.takeBack(job);
                    this.card.putNext(game);
                });
                this.fillCard(game);
            });
        });
        return helpers;
    }

    sendHelpersAway() {
        this.helpers?.stop();
        this.helpers = undefined;
    }

    /// If the card fails, the module draws the next picture, and all after that.
    useCard(game, work) {
        try { return work(); } catch (error) {
            this.card.canvas.remove();
            this.card = this.shown = undefined;
            game.call("card", game.table, error.message, seconds());
            return false;
        }
    }

    /// Gives the mouse to the game, or back, as the game wants it by now.
    followMouse({ wantsMouse }) {
        if (wantsMouse === this.wantsMouse) return;
        this.wantsMouse = wantsMouse;
        if (wantsMouse) this.holdMouse(); else if (document.pointerLockElement) document.exitPointerLock();
    }

    /// A browser gives the mouse only soon after a click or a key. If it doesn't, the next click asks again. That on a phone has
    /// none to give.
    holdMouse() { Promise.resolve(document.body.requestPointerLock?.()).catch(() => {}); }

    readPad(game) {
        // A pad says what it does to every page, so one that's behind others doesn't listen.
        const pads = document.hasFocus() ? [...navigator.getGamepads()].filter(pad => pad?.mapping === "standard") : [];
        this.pad = pads.sort((a, b) => b.timestamp - a.timestamp)[0];
        if (this.pad === undefined && !this.hadPad && !this.fingers) return;
        this.hadPad = this.pad !== undefined;
        const fingers = this.fingers?.take(seconds()) ?? { buttons: 0, axes: [0, 0, 0, 0] };
        // The buttons of a standard pad come in the order of ours.
        const buttons = (this.pad?.buttons ?? []).slice(0, 17).reduce((bits, button, i) => button.pressed || button.value > 0.2 ? bits | 1 << i : bits, 0);
        if (buttons !== 0) {
            this.isAway = false;
            // Whoever holds a pad wants to see the game, and no buttons over it.
            this.element("touch").hidden = true;
        }
        const axes = fingers.axes.map((axis, i) => axis || (this.pad?.axes[i] ?? 0));
        game.call("pad", game.table, buttons | fingers.buttons, ...axes, seconds());
    }

    /// Gets the page ready for fingers, once one has touched it.
    async takeFingers() {
        const { Fingers } = await import("./touch.js");
        const move = (name, x, y) => {
            const game = this.game;
            if (game) this.try(game, () => game.call(name, game.table, x, y, seconds()));
        };
        const press = place => { for (const kind of [0, 2]) this.key(kind, place); };
        this.fingers = new Fingers(this.element("touch"), {
            aim: (right, down) => move("aim", right, down),
            point: (x, y) => move("point", x * this.ratio, y * this.ratio),
            click: () => press("Mouse0"),
            scroll: way => press(way < 0 ? "WheelUp" : "WheelDown"),
        });
    }

    /// On a phone the browser's own bars take much of the screen. Some let the page fill it, and turn it sideways.
    async fillPhone() {
        if (Math.min(screen.width, screen.height) >= PHONE) return;
        try {
            await document.documentElement.requestFullscreen();
            await screen.orientation.lock("landscape");
        } catch {}
    }

    key(kind, place, text = "", { shiftKey = false, ctrlKey = false, metaKey = false, altKey = false } = {}) {
        const game = this.game;
        if (game) this.try(game, () => game.call("key", game.table, kind, place, text, (shiftKey ? 1 : 0) | (ctrlKey || metaKey ? 2 : 0) | (altKey ? 4 : 0), seconds()));
    }

    listenToPlayer() {
        this.element("horde").onclick = () => this.play([], [], "", HORDE);
        this.element("free").onclick = () => this.play([], [], "");
        for (const id of ["folder", "files"]) {
            this.element(id).onclick = () => {
                const input = Object.assign(document.createElement("input"), { type: "file", multiple: true, webkitdirectory: id === "folder" });
                input.onchange = () => this.take([...input.files].map(file => [file.webkitRelativePath || file.name, file]));
                input.click();
            };
        }
        addEventListener("touchstart", () => {
            this.isAway = false;
            this.touched ??= this.takeFingers();
        }, { passive: true });
        // A browser lets sound begin when the finger goes up, and not before.
        addEventListener("touchend", () => this.sound?.context.resume(), { passive: true });
        addEventListener("dragover", event => event.preventDefault());
        addEventListener("drop", event => {
            event.preventDefault();
            this.take(droppedFiles(event.dataTransfer));
        });

        addEventListener("keydown", event => {
            if (!this.game) return;
            this.isAway = false;
            this.sound?.context.resume();
            if (event.altKey && event.code === "Enter") {
                event.preventDefault();
                if (!event.repeat) this.changeScreen(!document.fullscreenElement);
                return;
            }
            // The browser keeps its own keys: those with Command, to fill the screen, and to look into the page.
            if (event.metaKey || event.code === "F11" || event.code === "F12") return;
            // It also copies and pastes, but a game can have a use for those keys.
            if (!(event.ctrlKey && ["KeyC", "KeyV"].includes(event.code))) event.preventDefault();
            this.key(event.repeat ? 1 : 0, event.code, event.key.length === 1 && !event.ctrlKey ? event.key : "", event);
        });
        addEventListener("keyup", event => this.key(2, event.code));
        addEventListener("blur", () => this.leave());
        addEventListener("copy", event => {
            const game = this.game;
            const text = game && this.try(game, () => game.text("copy", game.table));
            if (!text) return;
            event.clipboardData.setData("text/plain", text);
            event.preventDefault();
        });
        addEventListener("paste", event => {
            const game = this.game;
            if (game) this.try(game, () => game.call("paste", game.table, event.clipboardData.getData("text")));
        });

        const view = this.element("game");
        view.addEventListener("mousedown", event => {
            event.preventDefault();
            this.isAway = false;
            this.sound?.context.resume();
            // The click that gives the mouse to the game does nothing else.
            if (this.wantsMouse && !document.pointerLockElement) return this.holdMouse();
            this.key(0, `Mouse${event.button}`, "", event);
        });
        addEventListener("mouseup", event => this.key(2, `Mouse${event.button}`));
        addEventListener("mousemove", event => {
            const game = this.game;
            if (!game) return;
            const [name, x, y] = document.pointerLockElement ? ["aim", event.movementX, event.movementY] : ["point", event.clientX * this.ratio, event.clientY * this.ratio];
            this.try(game, () => game.call(name, game.table, x, y, seconds()));
        });
        view.addEventListener("contextmenu", event => event.preventDefault());
        view.addEventListener("wheel", event => {
            event.preventDefault();
            // A touchpad scrolls in small steps, and a notch of a wheel is one large one.
            const isBack = Math.sign(event.deltaY) !== Math.sign(this.scrolled ?? 0);
            this.scrolled = (isBack ? 0 : this.scrolled ?? 0) + event.deltaY;
            if (Math.abs(this.scrolled) < 40) return;
            const place = this.scrolled < 0 ? "WheelUp" : "WheelDown";
            this.scrolled = 0;
            this.key(0, place, "", event);
            this.key(2, place);
        }, { passive: false });
        // The browser takes the mouse back on Esc and keeps that key for itself, so this is how the menu opens.
        document.addEventListener("pointerlockchange", () => {
            if (document.pointerLockElement || !this.wantsMouse) return;
            this.key(3, "");
            this.lostMouse = seconds();
        });
        document.addEventListener("fullscreenchange", () => this.tellScreen());
        document.addEventListener("visibilitychange", () => {
            const game = this.game;
            if (!document.hidden || !game) return;
            // The browser asks for no more pictures until the page shows again, so this is the last turn before that.
            this.leave();
            this.turn(game);
            this.keep(game);
        });
        addEventListener("beforeunload", event => { if (this.game && this.wantsMouse) event.preventDefault(); });
    }

    /// Fills the screen, or gives the page back. The game hears what came of it, as the browser can refuse.
    async changeScreen(fills) {
        if (fills !== (document.fullscreenElement !== null)) {
            try {
                await (fills ? document.documentElement.requestFullscreen() : document.exitFullscreen());
                // Where a browser knows this, Esc opens the menu here too, and Ctrl+W doesn't close the page.
                if (fills) await navigator.keyboard?.lock?.();
            } catch {}
        }
        this.tellScreen();
    }

    tellScreen() {
        const game = this.game;
        if (game) this.try(game, () => game.call("fill", game.table, document.fullscreenElement === null ? 0 : 1));
    }

    async keepOften(game) {
        while (this.game === game) {
            this.keep(game);
            await new Promise(resolve => setTimeout(resolve, 1000));
        }
    }

    /// Takes what the player saved or changed into the browser's storage. If that's full, the player should know.
    keep(game) {
        this.try(game, () => {
            for (const [path, bytes] of game.kept(seconds())) this.cupboard?.keep(path, bytes).catch(() => this.element("lost").hidden = false);
        });
    }
}

if (globalThis.registerProcessor) playPieces();
else if (globalThis.WorkerGlobalScope) unpackPictures();
else if (globalThis.document) globalThis.bqweb = new Page();
