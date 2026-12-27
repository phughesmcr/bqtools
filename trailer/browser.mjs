// Plays Quake in the web page, in a browser without a window, and writes down its pictures for the film:
//
//     node trailer/browser.mjs CHROME PAGE GAME OUT SECONDS [phone]
//
// CHROME is the program, PAGE the folder that apps/bqweb/page.sh made, and GAME the folder id1 of your own Quake. The
// player goes forward from the start of e1m1. The page's clock goes on by a sixtieth of a second for each picture,
// however long that takes. With `phone` it's a phone that's held sideways, and a thumb does the walking. Where that is
// in each picture goes into thumb.txt, as parts of the width.
import { spawn } from "node:child_process";
import { mkdir, mkdtemp, readFile, readdir, rm, writeFile } from "node:fs/promises";
import { createServer } from "node:http";
import { tmpdir } from "node:os";
import { extname, join, normalize } from "node:path";

const [chrome, folder, game, out, seconds, device] = process.argv.slice(2);
const isPhone = device === "phone";
const RATE = 60;
const [width, height, scale] = isPhone ? [844, 390, 2] : [1760, 990, 1];

const KINDS = { ".html": "text/html", ".js": "text/javascript", ".wasm": "application/wasm", ".svg": "image/svg+xml" };
const server = createServer(async (ask, answer) => {
    const asked = normalize(new URL(ask.url, "http://127.0.0.1").pathname);
    const path = asked === "/" ? "/index.html" : asked;
    try {
        const bytes = await readFile(join(folder, path));
        answer.writeHead(200, { "content-type": KINDS[extname(path)] ?? "application/octet-stream" });
        answer.end(bytes);
    } catch { answer.writeHead(404).end(); }
});
await new Promise(done => server.listen(0, "127.0.0.1", done));

const profile = await mkdtemp(join(tmpdir(), "bqweb-"));
const browser = spawn(chrome, ["--headless=new", "--remote-debugging-port=0", `--user-data-dir=${profile}`, "--no-first-run", "--mute-audio", "--hide-scrollbars", "--use-angle=metal", "--enable-gpu", "--ignore-gpu-blocklist", "about:blank"]);
const address = await new Promise(found => {
    let said = "";
    browser.stderr.on("data", text => {
        const match = (said += text).match(/listening on (ws:\S+)/);
        if (match) found(match[1]);
    });
});

const socket = new WebSocket(address);
await new Promise(open => socket.onopen = open);
const waiting = new Map();
const heard = {};
let asked = 0;
let session;
socket.onmessage = ({ data }) => {
    const { id, method, params, result, error } = JSON.parse(data);
    if (id === undefined) return heard[method]?.(params);
    const [done, fail] = waiting.get(id);
    waiting.delete(id);
    if (error) fail(new Error(error.message)); else done(result);
};
const tell = (method, params = {}) => new Promise((done, fail) => {
    waiting.set(++asked, [done, fail]);
    socket.send(JSON.stringify({ id: asked, method, params, sessionId: session }));
});
const run = async expression => {
    const { result, exceptionDetails } = await tell("Runtime.evaluate", { expression, awaitPromise: true, returnByValue: true, userGesture: true });
    if (exceptionDetails) throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
    return result.value;
};
const until = async expression => { while (!await run(expression)) await new Promise(done => setTimeout(done, 100)); };

const { targetInfos } = await tell("Target.getTargets");
({ sessionId: session } = await tell("Target.attachToTarget", { targetId: targetInfos.find(({ type }) => type === "page").targetId, flatten: true }));
await tell("Page.enable");
await tell("Emulation.setDeviceMetricsOverride", { width, height, deviceScaleFactor: scale, mobile: false });
await tell("Emulation.setFocusEmulationEnabled", { enabled: true });
if (isPhone) await tell("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });

// The page's own clock, which stands still between two pictures.
await tell("Page.addScriptToEvaluateOnNewDocument", { source: `{
    let now = 0;
    let due = [];
    const today = Date.now();
    performance.now = () => now;
    Date.now = () => today + now;
    window.requestAnimationFrame = act => due.push(act);
    // A browser without a window has no screen to fill, and would take another size.
    Element.prototype.requestFullscreen = async () => {};
    window.goOn = milliseconds => {
        now += milliseconds;
        const acts = due;
        due = [];
        for (const act of acts) act(now);
    };
}` });
await tell("Page.navigate", { url: `http://127.0.0.1:${server.address().port}/` });
await until("document.readyState === 'complete' && window.goOn !== undefined");
const goOn = async count => { for (let i = 0; i < count; i++) await run(`goOn(${1000 / RATE})`); };

// The files go in as those that a player chooses.
await tell("Page.setInterceptFileChooserDialog", { enabled: true });
const chosen = new Promise(open => heard["Page.fileChooserOpened"] = open);
await run("document.getElementById('files').click()");
const files = (await readdir(game)).filter(name => /^pak\d\.pak$/i.test(name)).map(name => join(game, name));
await tell("DOM.setFileInputFiles", { files, backendNodeId: (await chosen).backendNodeId });
while (!await run("document.getElementById('door').hidden")) {
    await goOn(1);
    await new Promise(done => setTimeout(done, 20));
}

const key = (type, code, text = "") => run(`dispatchEvent(new KeyboardEvent("${type}", { code: "${code}", key: ${JSON.stringify(text || code)} }))`);
const press = async (code, text) => {
    await key("keydown", code, text);
    await key("keyup", code, text);
};
const say = async line => {
    // The game starts with its menu open.
    await press("Escape");
    await goOn(2);
    await press("Backquote", "`");
    await goOn(2);
    for (const letter of line) await press("KeyX", letter);
    await press("Enter");
};
const touch = (type, x, y) => tell("Input.dispatchTouchEvent", { type, touchPoints: type === "touchEnd" ? [] : [{ x, y }] });

await goOn(30);
await say("map e1m1");
await goOn(120);
if (isPhone) {
    // The buttons come with the first touch.
    await touch("touchStart", 600, 120);
    await touch("touchEnd");
    await new Promise(done => setTimeout(done, 300));
}
// What the game wrote at its start is gone by then.
await goOn(300);

await mkdir(out, { recursive: true });
const thumbs = [];
if (isPhone) await touch("touchStart", 96, 298); else await key("keydown", "KeyW", "w");
for (let i = 0; i < seconds * RATE; i++) {
    if (isPhone) {
        // Up, and then from side to side.
        const [x, y] = [96 + 30 * Math.sin(Math.max(i - 24, 0) / 11), 298 - 4 * Math.min(i, 12)];
        await touch("touchMove", x, y);
        thumbs.push(`${x / width} ${y / width}`);
    }
    await goOn(1);
    const { data } = await tell("Page.captureScreenshot", { format: "png" });
    await writeFile(join(out, `${String(i).padStart(4, "0")}.png`), Buffer.from(data, "base64"));
}
if (isPhone) await writeFile(join(out, "thumb.txt"), thumbs.join("\n") + "\n");
socket.close();
browser.kill();
server.close();
await new Promise(done => browser.once("exit", done));
await rm(profile, { recursive: true, force: true });
