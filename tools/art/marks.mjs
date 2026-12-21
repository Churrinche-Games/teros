// What the player puts on the board: the nest and the footprint of a ruled-out cell.
import { PAPER, ell } from "../../addons/churrinche_kit/art/engraving.mjs";

const EGG = (x, y, a, size) => {
  // A lapwing's egg: the narrow end is at u = -30.
  const c = Math.cos(a), s = Math.sin(a);
  const p = (u, v) => `${(x + (u * c - v * s) * size).toFixed(1)},${(y + (u * s + v * c) * size).toFixed(1)}`;
  return `M${p(-30, 0)} C${p(-30, -13)} ${p(-9, -23)} ${p(6, -23)} C${p(20, -23)} ${p(28, -13)} ${p(28, 0)} C${p(28, 13)} ${p(20, 23)} ${p(6, 23)} C${p(-9, 23)} ${p(-30, 13)} ${p(-30, 0)} Z`;
};

/** A scrape in the ground ringed with straw, dark inside so that the two pale mottled eggs stand out. */
export function nest(dr, ink) {
  const rim = "M100,10 C154,8 192,46 191,101 C190,156 154,191 99,191 C44,191 9,155 10,99 C11,45 46,11 100,10 Z";
  const hollow = "M100,36 C140,34 166,62 165,101 C164,140 138,165 99,165 C61,165 35,139 36,99 C37,60 62,37 100,36 Z";
  dr.path(rim, { fill: PAPER });
  // Straw laid around the hollow: broken rings, not spokes (spokes look like a cogwheel).
  dr.engrave(rim, ink, (x, y) => {
    if (ell(x, y, 100, 100, 91, 91) > 0.95) return 0;
    const a = Math.atan2(y - 100, x - 100), r = Math.hypot(x - 100, y - 100);
    return Math.max(0, 0.3 + 0.45 * Math.sin(a * 5 + r * 0.9));
  }, { circles: [100, 100], r0: 69, r1: 90, a0: 0, a1: 2 * Math.PI + 0.03, sp: 4 });
  dr.outline(rim, ink, 2.6);
  dr.path(hollow, { fill: ink });
  // Two eggs, one smaller, the small one across the big one's foot (Juan: three or four look
  // like a flower; side by side they look like eyes).
  for (const [x, y, a, size] of [[83, 91, 1.95, 1.66], [126, 126, 0.35, 1.14]]) {
    const egg = EGG(x, y, a, size);
    dr.path(egg, { fill: PAPER });
    dr.outline(egg, ink, 2.8);
    for (const [u, v, r] of [[18, -3, 3.6], [3, 8, 3.4], [16, 11, 2.6], [-9, -4, 2.8], [-15, 5, 2]])
      dr.circle(x + (u * Math.cos(a) - v * Math.sin(a)) * size, y + (u * Math.sin(a) + v * Math.cos(a)) * size, r * size, { fill: ink });
  }
}

/** A tero's footprint, mid-stride: three long toes that swell, and a round heel. */
export function footprint(dr, ink) {
  const a = 0.42, c = Math.cos(a), s = Math.sin(a);
  const p = (u, v) => `${(100 + u * c - v * s).toFixed(1)},${(100 + u * s + v * c).toFixed(1)}`;
  const toe = (tx, ty, bend) => `M${p(0, 42)} Q${p(tx * 0.5 + bend, ty * 0.5 + 21 - 4)} ${p(tx, ty)}`;
  dr.line(`${toe(0, -54, 0)} ${toe(-52, -22, -12)} ${toe(52, -22, 12)}`, ink, 6.5);
  dr.circle(100 - 42 * s, 100 + 42 * c, 11, { fill: ink });
}
