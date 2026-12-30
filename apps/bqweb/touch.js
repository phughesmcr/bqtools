// Plays by fingers. The left thumb and the buttons become a gamepad, and the right thumb is a mouse, so the game learns nothing new.
// In a menu a finger points.

/// How a gamepad's stick is read at first, as in pkg/padcontrols/pad.blood and pkg/gamepad/gamepad.blood: the part in the middle that does
/// nothing, and the one at the edge that adds nothing.
const DEAD = 0.175;
const EDGE = 0.02;

/// How far the left thumb goes from where it landed before the player walks, and until they run, in pixels of the page.
const SLACK = 6;
const REACH = 46;

/// How far a mouse goes for a thumb that goes from one side of the window to the other, in its counts. With `sensitivity 1` each of
/// them is 0.022 degrees, and all of that turns the player half round.
const WHOLE_SWIPE = 180 / 0.022;

/// The parts of the window's height at the top and at the bottom where a finger scrolls a menu, and the seconds for each line.
const SCROLLS = 0.1;
const NEXT_LINE = 0.12;

/// More pixels than this for each of the page's can't be seen on a phone, and fewer than the other can.
const SHARPEST = 2;
const COARSEST = 1.25;

/// A picture that takes longer than this is a slow one, in seconds, and so many pictures are looked at together.
const SLOW = 1 / 45;
const PICTURES = 60;

/// Where a stick has to stand for the game to make this of it. What it does with a real stick helps a thumb on that, but a
/// finger on glass needs none of it.
export function stickFor(x, y) {
    const share = Math.hypot(x, y);
    if (share < 1e-6) return [0, 0];
    const out = DEAD + (1 - DEAD - EDGE) * Math.sqrt(Math.min(share, 1));
    return [x / share * out, y / share * out];
}

/// The left thumb: a stick with its middle where the thumb landed.
export class Walk {
    constructor(x, y) { Object.assign(this, { x, y, right: 0, down: 0 }); }

    /// The middle comes along behind a thumb that goes too far, so the way back is always short.
    move(x, y) {
        const far = Math.hypot(x - this.x, y - this.y);
        const pull = far > REACH ? 1 - REACH / far : 0;
        this.x += (x - this.x) * pull;
        this.y += (y - this.y) * pull;
        Object.assign(this, { right: x - this.x, down: y - this.y });
    }

    stick() {
        const far = Math.hypot(this.right, this.down);
        if (far <= SLACK) return [0, 0];
        const share = Math.min((far - SLACK) / (REACH - SLACK), 1);
        return stickFor(this.right / far * share, this.down / far * share);
    }
}

/// The counts of a mouse for so many pixels of a window that's this wide. The view goes exactly as far as the thumb does.
export const countsFor = (pixels, width) => pixels / width * WHOLE_SWIPE;

/// How sharp the picture is. If the phone can't keep up, that gets less, a step at a time.
export class Sharpness {
    constructor() { Object.assign(this, { most: SHARPEST, pictures: 0, slow: 0 }); }

    /// Takes how long a picture was there. Now and then one takes long for another reason, so it goes by most of them.
    take(passed) {
        this.pictures += 1;
        if (passed > SLOW) this.slow += 1;
        if (this.pictures < PICTURES) return;
        if (this.slow > PICTURES / 2) this.most = Math.max(this.most * 0.8, COARSEST);
        Object.assign(this, { pictures: 0, slow: 0 });
    }
}

/// Which way a finger at this height scrolls a menu: up, down, or not at all.
export const scrollAt = share => share < SCROLLS ? -1 : share > 1 - SCROLLS ? 1 : 0;

/// The fingers on the screen, and what's drawn there for them: `place` with a stick, and with buttons that say which bits of a
/// gamepad they are. `mouse` is what a mouse would do.
export class Fingers {
    constructor(place, mouse) {
        Object.assign(this, { place, mouse, fingers: new Map(), sharpness: new Sharpness(), tapped: 0, isPlaying: false });
        this.ring = place.querySelector(".ring");
        this.knob = place.querySelector(".knob");
        const over = place.parentElement;
        const acts = { touchstart: this.land, touchmove: this.move, touchend: this.lift, touchcancel: this.lose };
        for (const [name, act] of Object.entries(acts)) {
            over.addEventListener(name, event => {
                // Or the browser scrolls, enlarges the page, or makes a click of it.
                event.preventDefault();
                place.hidden = false;
                for (const touch of event.changedTouches) act.call(this, touch);
                this.draw();
            }, { passive: false });
        }
    }

    land({ identifier, target, clientX: x, clientY: y }) {
        const button = target.closest("button");
        const isWalk = !button && x < innerWidth / 2 && !this.walk;
        const walk = this.isPlaying && isWalk ? new Walk(x, y) : undefined;
        const finger = { x, y, button, bits: button ? 1 << button.dataset.bit : 0, walk };
        this.fingers.set(identifier, finger);
        // A short tap can be over before the next picture.
        this.tapped |= finger.bits;
        if (!this.isPlaying && !button) this.mouse.point(x, y);
    }

    move({ identifier, clientX: x, clientY: y }) {
        const finger = this.fingers.get(identifier);
        if (!finger) return;
        if (finger.walk) finger.walk.move(x, y);
        // The thumb that fires aims too.
        else if (this.isPlaying) this.mouse.aim(countsFor(x - finger.x, innerWidth), countsFor(y - finger.y, innerWidth));
        else if (!finger.button) this.mouse.point(x, y);
        Object.assign(finger, { x, y });
    }

    /// In a menu, a finger shows a line first, and takes it when it goes up.
    lift(touch) {
        const finger = this.fingers.get(touch.identifier);
        this.lose(touch);
        if (finger && !this.isPlaying && !finger.button && !finger.scrolls) this.mouse.click();
    }

    lose({ identifier }) { this.fingers.delete(identifier); }

    get walk() { return [...this.fingers.values()].find(({ walk }) => walk)?.walk; }

    /// What a gamepad would do by now: its buttons as bits, and its sticks. Nothing leans on the right one.
    take(now) {
        const buttons = [...this.fingers.values()].reduce((bits, finger) => bits | finger.bits, this.tapped);
        this.tapped = 0;
        if (!this.isPlaying) this.scroll(now);
        return { buttons, axes: [...this.walk?.stick() ?? [0, 0], 0, 0] };
    }

    /// Goes on by a line for each finger near an edge. Its `scrolls` is when it last did, or `false` away from the edges.
    scroll(now) {
        for (const finger of this.fingers.values()) {
            const way = finger.button ? 0 : scrollAt(finger.y / innerHeight);
            if (way === 0) {
                finger.scrolls = false;
            } else if (!(now < finger.scrolls + NEXT_LINE)) {
                finger.scrolls = now;
                this.mouse.scroll(way);
            }
        }
    }

    /// Whether the player steers now, or is in a menu. What the fingers held before that is no longer meant.
    follow(isPlaying) {
        if (isPlaying === this.isPlaying) return;
        Object.assign(this, { isPlaying, tapped: 0 });
        this.fingers.clear();
        this.place.classList.toggle("playing", isPlaying);
        this.draw();
    }

    draw() {
        const { x, y, right, down } = this.walk ?? {};
        this.ring.classList.toggle("held", x !== undefined);
        this.ring.style.translate = x === undefined ? "" : `${x}px ${y}px`;
        this.knob.style.translate = x === undefined ? "" : `${right}px ${down}px`;
        const held = [...this.fingers.values()].map(({ button }) => button);
        for (const button of this.place.querySelectorAll("button")) button.classList.toggle("held", held.includes(button));
    }
}
