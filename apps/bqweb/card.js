// The view by the graphics card. The module says what is in it, as steps of pkg/glcommon, and this takes them with WebGL 2. gear.blood in
// pkg/gles does the same on Linux.

/// The lists of a picture, by their numbers in `easel.blood`.
const [STEPS, FRESH, CORNERS, UNIFORMS, BLOCKERS] = [0, 1, 2, 3, 4];

/// How many numbers a `glcommon.Step` has, how many texels its textures have in a line, and the most groups of four numbers that a shader takes.
export const PER_STEP = 20;
const ACROSS = 2048;
const MAX_FOURS = 32;

/// The numbers of a `drawcalls.Ink` and a `drawcalls.Depth` that do something of their own.
const [BLENDED, ADDED, TAKEN, UNSEEN] = [1, 2, 3, 4];
const [HIDES, EMPTIES] = [0, 3];

/// How many of the last programs finish a picture.
const FINISHERS = 3;

/// The most smaller pictures in which light spreads: `drawcalls.MAX_HALOS`. The first has a quarter of the picture's width and height, and each of
/// the others half of that before it.
const HALOS = 6;

/// How long filling the card may keep the page from answering, in milliseconds.
const FILLING = 25;

export class Card {
    /// Gets the card ready, with the shaders that the module has. It throws what's wrong if there's none that is of use.
    static async open(game) {
        const card = new Card();
        await card.takeShaders(game);
        return card;
    }

    constructor() {
        this.canvas = document.createElement("canvas");
        this.canvas.className = "view card";
        // With `failIfMajorPerformanceCaveat` there's none if the browser would only do its work itself. The module is faster at that.
        const gl = this.gl = this.canvas.getContext("webgl2", { alpha: false, antialias: false, depth: false, powerPreference: "high-performance", failIfMajorPerformanceCaveat: true });
        if (!gl) throw new Error("the browser has no graphics card for it");
        // Depth goes from 0 to 1, as big levels flicker far away with any other.
        const clip = gl.getExtension("EXT_clip_control");
        if (!clip) throw new Error("the browser doesn't know EXT_clip_control");
        clip.clipControlEXT(clip.LOWER_LEFT_EXT, clip.ZERO_TO_ONE_EXT);
        [this.world, this.fresh] = [this.texture(), this.texture()];
        this.freshLines = 0;
        this.paintLines = this.linesThere = 0;
        this.corners = gl.createBuffer();
        this.size = {};
        this.boards = [];
        this.tests = [gl.GREATER, gl.GEQUAL, gl.GREATER, gl.ALWAYS];
        // What the colour that's drawn is multiplied with, and that before it. Then the same for how much it shines. The others don't blend.
        this.factors = {
            [BLENDED]: [gl.ONE, gl.ONE_MINUS_SRC_ALPHA, gl.CONSTANT_ALPHA, gl.ONE_MINUS_SRC_ALPHA],
            [ADDED]: [gl.ONE, gl.ONE, gl.CONSTANT_ALPHA, gl.ONE],
            [TAKEN]: [gl.ZERO, gl.ONE_MINUS_SRC_COLOR, gl.ZERO, gl.ONE],
        };
        [this.mostLines, this.mostSamples] = [gl.MAX_TEXTURE_SIZE, gl.MAX_SAMPLES].map(name => gl.getParameter(name));
    }

    /// Makes all programs, which can take seconds. Chrome makes several at a time, and says at once whether one is ready. Safari makes one
    /// after the other, and whoever asks for one waits for it. So this asks after each, and lets the page answer before the next.
    async takeShaders(game) {
        const gl = this.gl;
        const parallel = gl.getExtension("KHR_parallel_shader_compile");
        const isReady = ({ program }) => !parallel || gl.getProgramParameter(program, parallel.COMPLETION_STATUS_KHR);
        const rest = () => new Promise(resolve => setTimeout(resolve));
        const programs = [];
        for (let i = 0, corners; (corners = game.text("shader", i, 0)) !== ""; i++) {
            programs.push(this.compile(corners, game.text("shader", i, 1)));
            isReady(programs[i]);
            await rest();
        }
        while (!programs.every(isReady)) await rest();
        this.programs = programs.map(program => this.finish(program));
    }

    /// Begins to make a program. The browser does several at a time if nobody asks for the first before the last has begun.
    compile(...halves) {
        const gl = this.gl;
        const program = gl.createProgram();
        const shaders = halves.map((source, i) => {
            const shader = gl.createShader(i === 0 ? gl.VERTEX_SHADER : gl.FRAGMENT_SHADER);
            gl.shaderSource(shader, source);
            gl.compileShader(shader);
            gl.attachShader(program, shader);
            return shader;
        });
        gl.linkProgram(program);
        return { program, shaders };
    }

    finish({ program, shaders }) {
        const gl = this.gl;
        if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
            throw new Error(`the graphics card refused a shader: ${[...shaders.map(shader => gl.getShaderInfoLog(shader)), gl.getProgramInfoLog(program)].join(" ").trim()}`);
        }
        for (const shader of shaders) gl.deleteShader(shader);
        gl.useProgram(program);
        for (const [unit, name] of ["world", "fresh", "canvas", "paint", "shadows", "halo"].entries()) gl.uniform1i(gl.getUniformLocation(program, name), unit);
        return { program, places: ["frame", "eye", "pose"].map(name => gl.getUniformLocation(program, name)) };
    }

    /// A texture whose texels are taken as they are.
    texture() {
        const gl = this.gl;
        const texture = gl.createTexture();
        gl.bindTexture(gl.TEXTURE_2D, texture);
        for (const size of [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER]) gl.texParameteri(gl.TEXTURE_2D, size, gl.NEAREST);
        return texture;
    }

    /// Draws the view that the module has listed, in `canvas`. That's upside down, and the page turns it over.
    draw(game, width, height, samples) {
        const gl = this.gl;
        if (gl.isContextLost()) throw new Error("the graphics card gave up");
        this.fit(width, height, samples);
        this.send(game);
        for (const what of [gl.DEPTH_TEST, gl.POLYGON_OFFSET_FILL]) gl.enable(what);
        const uniforms = game.list(UNIFORMS, words => words.slice());
        // The size of their texture comes first.
        const [across, down] = game.list(BLOCKERS, words => words.slice(0, 2));
        if (across > 0) this.takeBlockers(across, down, game.list(BLOCKERS, words => words.slice(2)), uniforms);
        gl.bindFramebuffer(gl.FRAMEBUFFER, this.drawn.board);
        gl.disable(gl.SCISSOR_TEST);
        gl.colorMask(true, true, true, true);
        gl.depthMask(true);
        // At first, nothing in it shines.
        gl.clearColor(0, 0, 0, 0);
        gl.clearDepth(0);
        gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
        gl.enable(gl.SCISSOR_TEST);
        let hasTurned = false;
        this.takeAll(game.list(STEPS, words => words.slice()), uniforms, step => {
            if (step[0] < this.programs.length - FINISHERS) return;
            if (!hasTurned) this.turn();
            hasTurned = true;
            this.aim(step);
        });
    }

    /// Draws what lights see, in a texture of that size. It has no colours.
    takeBlockers(width, height, steps, uniforms) {
        const gl = this.gl;
        this.fitShadows(width, height);
        gl.bindFramebuffer(gl.FRAMEBUFFER, this.shadows.board);
        gl.disable(gl.SCISSOR_TEST);
        gl.depthMask(true);
        gl.clearDepth(0);
        gl.clear(gl.DEPTH_BUFFER_BIT);
        gl.enable(gl.SCISSOR_TEST);
        this.takeAll(steps, uniforms);
    }

    /// Gets that texture. It stays until a picture needs one of another size.
    fitShadows(width, height) {
        const gl = this.gl;
        if (width === this.shadows?.width && height === this.shadows.height) return;
        if (this.shadows) {
            gl.deleteFramebuffer(this.shadows.board);
            gl.deleteTexture(this.shadows.depths);
        }
        gl.activeTexture(gl.TEXTURE4);
        const depths = this.texture();
        gl.texStorage2D(gl.TEXTURE_2D, 1, gl.DEPTH_COMPONENT32F, width, height);
        const board = gl.createFramebuffer();
        gl.bindFramebuffer(gl.FRAMEBUFFER, board);
        gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.TEXTURE_2D, depths, 0);
        this.shadows = { width, height, board, depths };
        if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE) throw new Error("the graphics card has no room for it");
    }

    /// Takes steps, one after the other. `before` gets each one first.
    takeAll(steps, uniforms, before = () => {}) {
        const parts = new Float32Array(steps.buffer);
        for (let at = 0; at < steps.length; at += PER_STEP) {
            const step = steps.subarray(at, at + PER_STEP);
            before(step);
            this.take(step, parts.subarray(at, at + PER_STEP), uniforms);
        }
    }

    /// Takes one step.
    take([number, ink, depth, , , , isListed, first, count, left, top, width, height, across, down, , , ...starts], [, , , push, nearest, glow], uniforms) {
        const gl = this.gl;
        const { program, places } = this.programs[number];
        gl.useProgram(program);
        const factors = this.factors[ink];
        if (factors) {
            gl.enable(gl.BLEND);
            gl.blendColor(0, 0, 0, glow);
            gl.blendFuncSeparate(...factors);
        } else {
            gl.disable(gl.BLEND);
        }
        const shows = ink !== UNSEEN;
        gl.colorMask(shows, shows, shows, shows);
        gl.depthFunc(this.tests[depth]);
        gl.depthMask(depth === HIDES || depth === EMPTIES);
        gl.depthRange(0, nearest);
        gl.polygonOffset(-push, 0);
        gl.viewport(left, top, width, height);
        gl.scissor(left, top, across, down);
        for (const [i, place] of places.entries()) {
            if (place) gl.uniform4uiv(place, uniforms, starts[i], Math.min(MAX_FOURS * 4, uniforms.length - starts[i]));
        }
        if (isListed) gl.drawElements(gl.TRIANGLES, count, gl.UNSIGNED_INT, first * 4); else gl.drawArrays(gl.TRIANGLES, first, count);
    }

    /// From now on it reads what it has drawn.
    turn() {
        const gl = this.gl;
        const { width, height, samples } = this.size;
        if (samples > 1) {
            // The part that the last step drew in would hold here too.
            gl.disable(gl.SCISSOR_TEST);
            gl.bindFramebuffer(gl.READ_FRAMEBUFFER, this.drawn.board);
            gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER, this.whole.board);
            gl.blitFramebuffer(0, 0, width, height, 0, 0, width, height, gl.COLOR_BUFFER_BIT, gl.NEAREST);
            gl.enable(gl.SCISSOR_TEST);
        }
        gl.disable(gl.DEPTH_TEST);
        gl.activeTexture(gl.TEXTURE2);
        gl.bindTexture(gl.TEXTURE_2D, this.whole.colours);
        gl.activeTexture(gl.TEXTURE5);
    }

    /// Has one of the steps that finish the picture draw in the canvas, or in one of the smaller pictures in which light spreads. It reads
    /// another of those. Those have numbers from 1 on.
    aim([, ink, , , , , , , , , , , , , , to, from]) {
        const gl = this.gl;
        gl.bindFramebuffer(gl.FRAMEBUFFER, to === 0 ? null : this.halos[to - 1].board);
        // It draws over all that counts there, so the card needn't get what was there before.
        if (to !== 0 && !this.factors[ink]) gl.invalidateFramebuffer(gl.FRAMEBUFFER, [gl.COLOR_ATTACHMENT0]);
        // A shader may not lack a texture, even if it leaves it alone.
        gl.bindTexture(gl.TEXTURE_2D, from === 0 ? this.whole.colours : this.halos[from - 1].colours);
    }

    /// Copies the texels that the card lacks for the next picture, but not for long. It returns whether that was all. With `helpers`, they
    /// unpack what they can.
    fill(game, helpers) {
        if (this.gl.isContextLost()) throw new Error("the graphics card gave up");
        const until = performance.now() + FILLING;
        while (performance.now() < until) {
            if (helpers?.areBusy) return false;
            const job = helpers?.areThere ? game.nextJob() : undefined;
            if (job) {
                // The jobs before this one can come back after it, and by then the texture has to have its size.
                this.makeRoom(job.line, job.lines);
                helpers.give(job);
            } else if (!this.putNext(game)) {
                return !helpers?.haveJobs;
            }
        }
        return false;
    }

    /// About how much of all texels is there.
    get share() { return this.paintLines && this.linesThere / this.paintLines; }

    /// Copies the texels that the module has next, and returns whether there were any.
    putNext(game) { return game.texels((line, lines, texels) => this.put(line, lines, texels)); }

    /// Copies to the card what else is new.
    send(game) {
        const gl = this.gl;
        const linesOf = words => {
            const lines = words.length / 4 / ACROSS;
            if (lines > this.mostLines) throw new Error("the graphics card has no room for it");
            return lines;
        };
        const fill = words => gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA32UI, ACROSS, linesOf(words), 0, gl.RGBA_INTEGER, gl.UNSIGNED_INT, words);
        gl.activeTexture(gl.TEXTURE0);
        gl.bindTexture(gl.TEXTURE_2D, this.world);
        game.world((line, lines, words) => {
            if (lines > this.mostLines) throw new Error("the graphics card has no room for it");
            if (line === 0) gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA32UI, ACROSS, lines, 0, gl.RGBA_INTEGER, gl.UNSIGNED_INT, null);
            gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, line, ACROSS, linesOf(words), gl.RGBA_INTEGER, gl.UNSIGNED_INT, words);
            if (gl.getError() !== gl.NO_ERROR) throw new Error("the graphics card has no room for it");
        });
        gl.activeTexture(gl.TEXTURE1);
        gl.bindTexture(gl.TEXTURE_2D, this.fresh);
        game.list(FRESH, words => {
            const lines = linesOf(words);
            if (lines <= this.freshLines) return gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, ACROSS, lines, gl.RGBA_INTEGER, gl.UNSIGNED_INT, words);
            fill(words);
            this.freshLines = lines;
        });
        gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, this.corners);
        game.list(CORNERS, words => gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, words, gl.STREAM_DRAW));
    }

    /// Copies texels to the card, from a line of `paint` on.
    put(line, lines, texels) {
        const gl = this.gl;
        const count = texels.length / 4 / ACROSS;
        if (line + count > this.mostLines) throw new Error("the graphics card has no room for it");
        this.makeRoom(line, lines);
        this.linesThere += count;
        gl.activeTexture(gl.TEXTURE3);
        gl.bindTexture(gl.TEXTURE_2D, this.paint);
        gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, line, ACROSS, count, gl.RGBA_INTEGER, gl.UNSIGNED_INT, texels);
        if (gl.getError() !== gl.NO_ERROR) throw new Error("the graphics card has no room for it");
    }

    /// Sees to it that `paint` has so many lines. If that needs a new one, those before `line` stay.
    makeRoom(line, lines) {
        const gl = this.gl;
        const room = Math.min(lines, this.mostLines);
        if (room === this.paintLines) return;
        const old = this.paint;
        if (line === 0) gl.deleteTexture(old);
        gl.activeTexture(gl.TEXTURE3);
        this.paint = this.texture();
        gl.texStorage2D(gl.TEXTURE_2D, 1, gl.RGBA32UI, ACROSS, room);
        if (line > 0) {
            // A texture is only read through a framebuffer.
            const board = gl.createFramebuffer();
            gl.bindFramebuffer(gl.READ_FRAMEBUFFER, board);
            gl.framebufferTexture2D(gl.READ_FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, old, 0);
            gl.copyTexSubImage2D(gl.TEXTURE_2D, 0, 0, 0, 0, 0, ACROSS, line);
            gl.deleteFramebuffer(board);
            gl.deleteTexture(old);
        }
        this.paintLines = room;
        this.linesThere = line;
    }

    /// Gets something to draw on for a view of that size, with as many samples in a pixel as the player wants and the card has.
    fit(width, height, wanted) {
        const gl = this.gl;
        let samples = 1;
        while (samples * 2 <= Math.min(wanted, this.mostSamples)) samples *= 2;
        if (width === this.size.width && height === this.size.height && samples === this.size.samples) return;
        for (const { board, colours, stores } of this.boards) {
            gl.deleteFramebuffer(board);
            gl.deleteTexture(colours);
            for (const store of stores) gl.deleteRenderbuffer(store);
        }
        this.boards = [];
        Object.assign(this.canvas, { width, height });
        // A browser can make a canvas smaller than it was asked to.
        if (gl.drawingBufferWidth !== width || gl.drawingBufferHeight !== height) throw new Error("the graphics card has no room for it");
        this.whole = this.board(width, height, 1, samples === 1);
        this.drawn = samples === 1 ? this.whole : this.board(width, height, samples, true);
        this.halos = Array.from({ length: HALOS }, (_, i) => this.board(Math.ceil(width / (4 << i)), Math.ceil(height / (4 << i)), 1, false, true));
        this.size = { width, height, samples };
    }

    /// Something to draw on. Its colours are a texture, or if its pixels have several samples, a store, which no shader can read.
    board(width, height, samples, hasDepths, isHalo = false) {
        const gl = this.gl;
        const made = { board: gl.createFramebuffer(), colours: null, stores: [] };
        gl.bindFramebuffer(gl.FRAMEBUFFER, made.board);
        const store = (what, format) => {
            const one = gl.createRenderbuffer();
            gl.bindRenderbuffer(gl.RENDERBUFFER, one);
            // One sample is none for WebGL.
            gl.renderbufferStorageMultisample(gl.RENDERBUFFER, samples > 1 ? samples : 0, format, width, height);
            gl.framebufferRenderbuffer(gl.FRAMEBUFFER, what, gl.RENDERBUFFER, one);
            made.stores.push(one);
        };
        if (samples > 1) {
            store(gl.COLOR_ATTACHMENT0, gl.RGBA8);
        } else {
            gl.activeTexture(gl.TEXTURE2);
            made.colours = this.texture();
            gl.texImage2D(gl.TEXTURE_2D, 0, isHalo ? gl.SRGB8_ALPHA8 : gl.RGBA8, width, height, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
            if (isHalo) for (const size of [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER]) gl.texParameteri(gl.TEXTURE_2D, size, gl.LINEAR);
            gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, made.colours, 0);
        }
        if (hasDepths) store(gl.DEPTH_ATTACHMENT, gl.DEPTH_COMPONENT32F);
        if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE) throw new Error("the graphics card has no room for it");
        this.boards.push(made);
        return made;
    }
}
