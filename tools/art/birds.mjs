// The tero (calm and screaming), its chick and the mburucuyá, in the Churrinche engraving style: one
// ink each, on paper. Frame: viewBox "10 20 200 196"; the birds face right, three-quarter view.
// The tero keeps chibi proportions but has the adult's markings: a chick has no crest and no scream.
import { PAPER, clamp, ell } from "../../addons/churrinche_kit/art/engraving.mjs";

const PI = Math.PI;
export const INKS = { tero: "#3d4f63", chick: "#8a5526", flower: "#5b3f8c" };
/** Nearly horizontal, gently curved lines: the family for bodies. */
const BODY = (cx, a = 0.75) => ({ circles: [cx, -160], r0: 170, r1: 390, a0: PI / 2 - a, a1: PI / 2 + a, sp: 2.6 });

/** A closed path through points from f(t), t in 0..1, for downy outlines. */
function loop(n, f) {
  const pts = Array.from({ length: n }, (_, i) => f(i / n).map((v) => v.toFixed(1)).join(","));
  return `M${pts.join("L")}Z`;
}

/** A shape with paper under its engraved tone and an outline on top. */
function part(dr, d, ink, tone, family) {
  dr.path(d, { fill: PAPER });
  dr.engrave(d, ink, tone, family);
  dr.outline(d, ink);
}

function legs(dr, ink) {
  dr.line("M92,176 L90,207 M90,207 L78,210 M90,207 L102,210 M90,207 L91,212", ink, 2.4);
  dr.line("M116,176 L118,207 M118,207 L106,210 M118,207 L130,210 M118,207 L119,212", ink, 2.4);
}

const SKULL = "M112,34 C138,34 158,52 158,76 C158,98 144,114 124,118 C112,122 92,118 82,106 C74,96 70,86 72,74 C74,50 90,34 112,34 Z";
/** The black mask: from the forehead, in front of the eye, down the throat to the chest. */
const MASK = "M138,43 C150,50 158,62 158,76 C158,96 146,112 128,117 L116,119 C130,110 139,100 142,88 C145,74 144,58 138,43 Z";
/** The long thin crest, and a shorter feather under it. */
const CREST = "M96,42 C78,30 52,20 20,24 C46,30 66,40 80,56 Z";
const CREST_LOW = "M80,56 C66,48 50,45 34,48 C50,52 62,58 74,68 Z";

function head(dr, ink, crest) {
  for (const c of crest) dr.path(c, { fill: ink, stroke: ink, "stroke-width": 1.2 * dr.L.ln, "stroke-linejoin": "round" });
  part(dr, SKULL, ink, (x, y) => (Math.hypot(x - 124, y - 72) < 12 ? 0 : 0.2 + 0.4 * clamp(ell(x, y, 114, 76, 46, 43)) ** 3), BODY(116));
  dr.path(MASK, { fill: PAPER });
  dr.engrave(MASK, ink, () => 0.95, BODY(116));
  dr.path(MASK, { fill: "none", stroke: ink, "stroke-width": 1.4 * dr.L.ln, "stroke-linejoin": "round" });
}

function body(dr, ink) {
  const sil = "M84,98 C104,90 134,94 146,112 C158,132 154,160 134,172 C116,182 90,182 72,172 C56,166 40,158 16,158 C28,146 42,138 52,128 C60,114 70,104 84,98 Z";
  part(dr, sil, ink, (x, y) => {
    if (x < 34) return 0.95; // tail band
    if (x < 42) return 0;
    if (ell(x, y, 142, 118, 27, 25) < 1) return 0.95; // black chest
    if (ell(x, y, 142, 118, 31, 29) < 1) return 0;
    const f = clamp(ell(x, y, 100, 136, 58, 48));
    return 0.03 + 0.55 * f ** 4; // white belly
  }, BODY(100));
}

function foldedWing(dr, ink) {
  const wing = "M66,116 C86,106 112,114 118,134 C108,154 74,164 36,152 C48,144 56,128 66,116 Z";
  part(dr, wing, ink, (x, y) => {
    const low = y - (150 - 0.32 * Math.max(0, x - 60));
    if (low > -9 && low < -2) return 0; // the white band
    if (low >= -2) return 0.9;
    return 0.5 + 0.2 * clamp((y - 112) / 30);
  }, BODY(80));
}

export function calm(dr, ink) {
  legs(dr, ink);
  body(dr, ink);
  foldedWing(dr, ink);
  head(dr, ink, [CREST_LOW, CREST]);
  // The bill: pale with a dark tip.
  dr.path("M155,68 L188,79 L154,87 Z", { fill: PAPER, stroke: ink, "stroke-width": 1.7 * dr.L.ln, "stroke-linejoin": "round" });
  dr.path("M174,74.5 L188,79 L174,82.5 Z", { fill: ink });
  dr.eye(125, 72, 5, ink);
}

export function scream(dr, ink) {
  legs(dr, ink);
  // The wing thrown up behind: dark flight feathers, the white band, the grey shoulder.
  const near = "M92,140 C58,136 24,112 14,73 C22,75 28,74 32,70 C35,77 43,77 47,73 C53,80 61,82 67,80 C84,92 104,104 116,120 C112,132 104,140 92,140 Z";
  body(dr, ink);
  part(dr, near, ink, (x, y) => {
    const along = (x - 12) * 0.72 + (y - 72) * 0.7; // from the tip to the shoulder
    return along < 40 ? 0.92 : along < 52 ? 0 : 0.5;
  }, BODY(64));
  head(dr, ink, ["M98,40 C80,27 58,22 30,30 C54,33 70,42 82,56 Z"]);
  // The bill wide open, dark inside.
  dr.path("M152,60 L172,64 L163,79 L170,92 L148,96 Z", { fill: ink, stroke: ink, "stroke-width": 1.4 * dr.L.ln, "stroke-linejoin": "round" });
  dr.path("M152,56 L190,54 L156,73 Z", { fill: PAPER, stroke: ink, "stroke-width": 1.7 * dr.L.ln, "stroke-linejoin": "round" });
  dr.path("M155,84 L182,103 L146,99 Z", { fill: PAPER, stroke: ink, "stroke-width": 1.7 * dr.L.ln, "stroke-linejoin": "round" });
  dr.eye(125, 70, 5.8, ink);
  // The cry.
  dr.line("M194,66 L206,62 M193,79 L206,80 M191,92 L203,98", ink, 2.6);
}

export function chick(dr, ink) {
  const downy = (cx, cy, rx, ry, k) => loop(120, (t) => {
    const a = t * 2 * PI, r = 1 + 0.035 * Math.abs(Math.sin(a * k));
    return [cx + Math.cos(a) * rx * r, cy + Math.sin(a) * ry * r];
  });
  dr.line("M92,182 L90,207 M90,207 L79,210 M90,207 L101,210 M116,182 L118,207 M118,207 L107,210 M118,207 L129,210", ink, 2.6);
  const trunk = downy(100, 146, 50, 42, 13);
  part(dr, trunk, ink, (x, y) => {
    if (y < 124 && x > 76) return 0; // the white collar
    const f = clamp(ell(x, y, 104, 146, 50, 42));
    const back = 0.45 * clamp((100 - 0.4 * (y - 146) - x) / 30);
    return 0.06 + back + 0.4 * f ** 4;
  }, BODY(100));
  dr.line("M58,140 C64,158 82,166 100,160", ink, 1.8); // stub of a wing
  const head = downy(110, 82, 48, 45, 14);
  part(dr, head, ink, (x, y) => {
    if (Math.hypot(x - 128, y - 82) < 14) return 0;
    const cap = y < 62 + 0.25 * (110 - x);
    return (cap ? 0.42 : 0.06) + 0.35 * clamp(ell(x, y, 110, 82, 48, 45)) ** 4;
  }, BODY(110));
  // Speckles on the cap and the back.
  for (const [x, y, r] of [[92, 52, 4], [108, 46, 4.4], [124, 52, 3.6], [80, 68, 4], [98, 64, 3.4], [66, 130, 4], [80, 140, 3.6], [62, 148, 3.4]])
    dr.ellipse(x, y, r, r * 0.75, { fill: ink });
  dr.path("M154,78 L176,86 L153,93 Z", { fill: ink, stroke: ink, "stroke-width": 1.2 * dr.L.ln, "stroke-linejoin": "round" });
  dr.eye(128, 82, 6, ink);
}

/** The mburucuyá, from the kit's art study: ten petals, the crown of filaments and the heart. */
export function flower(dr, ink) {
  const [cx, cy] = [110, 118];
  for (let k = 0; k < 10; k++) {
    const a = (k * PI) / 5 - PI / 2;
    const d = loop(28, (t) => {
      const u = t * 2 * PI, x = 48 + Math.cos(u) * 40, y = Math.sin(u) * 24 * (0.65 + 0.35 * Math.cos(u));
      return [cx + x * Math.cos(a) - y * Math.sin(a), cy + x * Math.sin(a) + y * Math.cos(a)];
    });
    dr.path(d, { fill: PAPER });
    dr.engrave(d, ink, (x, y) => clamp(1 - Math.hypot(x - cx, y - cy) / 105), { circles: [cx, cy], r0: 12, r1: 88, a0: a - 0.6, a1: a + 0.6, sp: 2.6 });
    dr.outline(d, ink, 1.6);
  }
  const rays = dr.L.simple ? 22 : 60;
  dr.circle(cx, cy, 46, { fill: PAPER });
  for (let i = 0; i < rays; i++) {
    const a = (i / rays) * 2 * PI;
    dr.line(`M${(cx + Math.cos(a) * 18).toFixed(1)},${(cy + Math.sin(a) * 18).toFixed(1)} L${(cx + Math.cos(a) * 45).toFixed(1)},${(cy + Math.sin(a) * 45).toFixed(1)}`, ink, dr.L.simple ? 2 : 1.1);
  }
  dr.circle(cx, cy, 14, { fill: PAPER, stroke: ink, "stroke-width": 1.6 * dr.L.ow });
  dr.circle(cx, cy, 5, { fill: ink });
}

export const BIRDS = [
  { id: "tero-calm", ink: INKS.tero, draw: calm },
  { id: "tero-scream", ink: INKS.tero, draw: scream },
  { id: "chick", ink: INKS.chick, draw: chick },
  { id: "flower", ink: INKS.flower, draw: flower },
];
