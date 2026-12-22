// The tero (calm and screaming), its chick and the mburucuyá, in the Churrinche engraving style: one
// ink each, on paper. Frame: viewBox "10 20 200 196"; the birds face right.
// The adults are traced from photos (iNaturalist, both CC0): calm from observation 253854222, scream
// from 262049715 (mirrored, the bill opened wider, the crest by eye). Points are in the units of the
// kit's tools/art/trace-grid.mjs. The calm one's feet are by eye: grass hides them.
// The chick keeps the rounder look the adults had before.
import { PAPER, clamp, ell } from "../../addons/churrinche_kit/art/engraving.mjs";
import { frame, tracer } from "./trace.mjs";

const PI = Math.PI;
export const INKS = { tero: "#3d4f63", chick: "#8a5526", flower: "#5b3f8c" };
/** A soft spot of light or dark: 1 at its centre, fading out over (rx, ry). */
const spot = (x, y, cx, cy, rx, ry) => Math.exp(-(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2));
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

/** Round, with its parents' crest and markings (a real chick has no crest: Juan's choice). */
export function chick(dr, ink) {
  legs(dr, ink);
  body(dr, ink);
  foldedWing(dr, ink);
  head(dr, ink, [CREST_LOW, CREST]);
  // The bill: pale with a dark tip.
  dr.path("M155,68 L188,79 L154,87 Z", { fill: PAPER, stroke: ink, "stroke-width": 1.7 * dr.L.ln, "stroke-linejoin": "round" });
  dr.path("M174,74.5 L188,79 L174,82.5 Z", { fill: ink });
  dr.eye(125, 72, 5, ink);
}

const CALM = {
  body: [
    [318, 64], [336, 51], [360, 47], [384, 50], [398, 62], [404, 80], [401, 98], [391, 109],
    [385, 126], [382, 150], [376, 180], [368, 206], [356, 235], [341, 258], [325, 275], [305, 290],
    [282, 303], [262, 310], [235, 309], [205, 311], [180, 314], [150, 319], [102, 332], [64, 312],
    [100, 276], [150, 245], [200, 202], [250, 165], [298, 130], [308, 112], [314, 88],
  ],
  wing: [
    [318, 170], [286, 165], [250, 172], [200, 205], [150, 247], [100, 278], [62, 313], [100, 331],
    [150, 319], [192, 309], [230, 301], [250, 286], [270, 258], [292, 236], [316, 219], [324, 194],
  ],
  tail: [
    [64, 311], [38, 330], [42, 345], [62, 343], [70, 353, "c"], [101, 337], [103, 327], [84, 321],
  ],
  chest: [
    [318, 170], [332, 173], [343, 164], [356, 173], [371, 181], [377, 160], [378, 138], [375, 122],
    [380, 112], [391, 109], [385, 126], [382, 150], [376, 180], [368, 206], [356, 235], [341, 258],
    [325, 275], [322, 255], [320, 232], [320, 212],
  ],
  mask: [
    [384, 50], [398, 62], [404, 80], [401, 98], [391, 109], [380, 113], [391, 96], [393, 78],
    [388, 62],
  ],
  bill: [
    [400, 80], [419, 90], [440, 109, "c"], [425, 107], [402, 100],
  ],
  billTip: [
    [417, 93], [440, 109, "c"], [425, 107], [414, 103],
  ],
  crest: [
    [330, 56], [300, 58], [270, 58], [240, 46, "c"], [268, 66], [300, 67], [326, 68],
  ],
};

export function calm(dr, ink) {
  const S = CALM, t = tracer(dr, ink, frame({ scale: 0.455, x: -3, y: -11 }));
  const along = t.lines(120, -420, 420, 960, 0.5, PI / 2 + 0.5, 2.5);
  const feathers = t.lines(-40, -420, 520, 940, 0.5, PI / 2 + 0.3, 2.4);
  for (const [hip, knee, shin, foot] of [
    [[274, 306], [270, 352], [288, 400], [300, 434]],
    [[260, 306], [250, 350], [258, 400], [262, 440]],
  ]) {
    t.stroke([hip, knee], 4.2);
    t.stroke([knee, shin, foot], 2.9);
    for (const [dx, dy] of [[40, 4], [34, 15], [14, 18], [-10, 3]])
      t.stroke([foot, [foot[0] + dx * 0.5, foot[1] + dy * 0.35], [foot[0] + dx, foot[1] + dy]], 2);
  }
  t.solid(S.crest);
  t.part(S.tail, () => 0.95, along, 1.6);
  t.part(S.body, (x, y) => {
    if (y < 150 && x > 300) { // grey head, white beside the black face
      const tone = 0.36 + 0.25 * clamp((330 - x) / 25) + 0.3 * spot(x, y, 350, 50, 40, 9);
      return tone - 0.6 * spot(x, y, 383, 90, 14, 20);
    }
    if (y < 175) return 0.42 + 0.15 * clamp((300 - x) / 60);
    return 0.42 * clamp((y - (300 - (x - 260) * 0.6) + 16) / 26); // white belly
  }, along);
  t.part(S.chest, () => 0.95, along, 1.2);
  t.part(S.mask, () => 0.95, along, 1.2);
  t.part(S.wing, (x, y) => {
    const low = y - (300 - (x - 180) * 0.35); // darker towards the flight feathers
    const tone = 0.58 - 0.28 * spot(x, y, 215, 215, 70, 14) + 0.26 * spot(x, y, 285, 200, 26, 34);
    return clamp(tone + 0.3 * clamp((low + 22) / 26), 0.1, 0.95);
  }, feathers, 1.7);
  if (!dr.L.simple) {
    t.light([[96, 298], [160, 282], [232, 262]], 1.4);
    t.light([[112, 312], [170, 298], [236, 284]], 1.4);
    t.light([[120, 280], [180, 252], [240, 232]], 1.4);
  }
  t.part(S.bill, () => 0.12, along, 1.6);
  t.solid(S.billTip);
  t.eye(369, 71, 3.5, 4.7);
}

const SCREAM = {
  body: [
    [114, 58], [121, 41], [140, 32], [165, 30], [195, 34], [215, 46], [226, 65], [231, 95],
    [235, 130], [243, 165], [258, 196], [280, 222], [310, 240], [340, 265], [365, 300], [383, 345],
    [390, 385], [372, 408], [330, 418], [270, 422], [210, 418], [165, 405], [136, 368], [128, 332],
    [132, 290], [136, 255], [145, 222], [147, 195], [150, 168], [147, 142], [135, 126], [120, 112],
    [116, 85],
  ],
  wing: [
    [256, 196], [280, 222], [310, 240], [340, 265], [365, 300], [383, 345], [390, 385], [372, 406],
    [364, 376], [350, 345], [325, 325], [304, 306], [300, 270], [285, 239],
  ],
  chest: [
    [145, 222], [160, 232], [180, 224], [205, 231], [225, 221], [245, 198], [258, 214], [285, 240],
    [300, 270], [301, 310], [292, 345], [270, 375], [240, 392], [205, 398], [170, 385], [146, 360],
    [131, 328], [132, 288], [136, 255],
  ],
  mask: [
    [116, 54], [126, 45], [155, 43], [159, 60], [153, 80], [152, 98], [155, 115], [166, 133],
    [176, 153], [171, 167], [156, 152], [147, 141], [135, 126], [120, 112], [116, 85],
  ],
  billUp: [
    [153, 98], [142, 81], [128, 75], [105, 80], [84, 90], [68, 103, "c"], [96, 102], [125, 100],
  ],
  billLow: [
    [151, 106], [132, 116], [112, 130], [92, 152, "c"], [116, 142], [138, 130], [152, 118],
  ],
  gape: [
    [153, 97], [125, 99], [98, 103], [112, 128], [132, 117], [151, 110],
  ],
  crest: [
    [214, 45], [244, 50], [290, 38, "c"], [254, 63], [228, 70],
  ],
  crestLow: [
    [224, 60], [250, 68], [282, 72, "c"], [252, 78], [230, 78],
  ],
};

/** From the chest up, as if on its nest: a whole tero is so tall that its cry doesn't read on a cell. */
export function scream(dr, ink) {
  const S = SCREAM, t = tracer(dr, ink, frame({ scale: 0.47, x: 452, y: -24, mirror: true }));
  const across = t.lines(230, -500, 520, 1120, PI / 2 - 0.55, PI / 2 + 0.55, 2.5);
  const feathers = t.lines(560, -420, 560, 1100, PI / 2 - 0.8, PI / 2 + 0.2, 2.5);
  t.solid(S.crestLow);
  t.solid(S.crest);
  t.part(S.body, (x, y) => {
    if (y < 235) { // pale head and neck, shaded at the nape and the crown
      const nape = 0.42 * clamp((x - 196) / 36) + 0.3 * clamp((y - 190) / 30) * clamp((x - 215) / 20);
      return 0.1 + nape + 0.4 * spot(x, y, 170, 32, 46, 9);
    }
    return 0.5 * clamp((y - 392) / 60) * clamp((330 - Math.abs(x - 250)) / 200); // white belly
  }, across, 2.2);
  t.part(S.chest, (x, y) => 0.95 - 0.3 * spot(x, y, 185, 285, 16, 60), across, 1.2);
  t.part(S.wing, (x, y) => 0.55 + 0.25 * spot(x, y, 310, 270, 30, 40) - 0.25 * spot(x, y, 372, 350, 14, 60), feathers, 1.6);
  t.part(S.mask, () => 0.95, across, 1.1);
  t.solid(S.gape);
  t.part(S.billUp, () => 0.08, across, 1.5);
  t.part(S.billLow, () => 0.08, across, 1.5);
  t.eye(181, 67, 4.2, 5.4);
  for (const cry of [[[52, 84], [28, 72]], [[54, 116], [26, 118]], [[74, 150], [52, 168]]]) t.stroke(cry, 2.4);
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
