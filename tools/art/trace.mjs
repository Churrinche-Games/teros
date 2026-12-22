// Outlines from points read off a photo, for birds.mjs. The first two are the kit's art/trace.mjs
// (newer than the vendored v0.8.1): import them from the kit instead once a sync brings it.
import { PAPER, clamp, fmt } from "../../addons/churrinche_kit/art/engraving.mjs";

const clampIndex = (i, n) => Math.max(0, Math.min(n - 1, i));

/** Path data through every point, as smooth curves; [x, y, "c"] is a sharp corner. */
export function smoothPath(points, closed = true) {
  const n = points.length;
  const at = (i) => (closed ? points[(i + n) % n] : points[clampIndex(i, n)]);
  let d = `M${fmt(points[0][0])},${fmt(points[0][1])}`;
  for (let i = 0; i < (closed ? n : n - 1); i++) {
    const before = at(i - 1), from = at(i), to = at(i + 1), after = at(i + 2);
    const leave = from[2] ? [0, 0] : [(to[0] - before[0]) / 6, (to[1] - before[1]) / 6];
    const arrive = to[2] ? [0, 0] : [(after[0] - from[0]) / 6, (after[1] - from[1]) / 6];
    d +=
      `C${fmt(from[0] + leave[0])},${fmt(from[1] + leave[1])}` +
      ` ${fmt(to[0] - arrive[0])},${fmt(to[1] - arrive[1])} ${fmt(to[0])},${fmt(to[1])}`;
  }
  return closed ? d + "Z" : d;
}

/** Photo points to drawing points: (x, y) lands on the drawing's origin; mirror flips left and right. */
export function frame({ scale, x, y, mirror = false }) {
  const at = (px, py) => [(mirror ? x - px : px - x) * scale, (py - y) * scale];
  return {
    scale,
    at,
    points: (list) => list.map(([px, py, corner]) => (corner ? [...at(px, py), corner] : at(px, py))),
    inverse: (dx, dy) => [mirror ? x - dx / scale : dx / scale + x, dy / scale + y],
  };
}

/** Drawing helpers in photo units: every point, centre and radius goes through the frame. */
export function tracer(dr, ink, f) {
  const path = (points, closed = true) => smoothPath(f.points(points), closed);
  return {
    lines: (cx, cy, r0, r1, a0, a1, sp) => ({ circles: f.at(cx, cy), r0: r0 * f.scale, r1: r1 * f.scale, a0, a1, sp }),
    stroke: (points, w) => dr.line(path(points, false), ink, w),
    light: (points, w) => dr.path(path(points, false), { fill: "none", stroke: PAPER, "stroke-width": w, "stroke-linecap": "round" }),
    /** One traced part: paper, engraving, outline. */
    part(points, tone, family, outline = 2) {
      const d = path(points);
      dr.path(d, { fill: PAPER });
      dr.engrave(d, ink, (X, Y) => clamp(tone(...f.inverse(X, Y))), family);
      dr.outline(d, ink, outline);
    },
    solid: (points) => dr.path(path(points), { fill: ink, stroke: ink, "stroke-width": 0.8 * dr.L.ln, "stroke-linejoin": "round" }),
    /** The dot eye, bigger in the simple level. */
    eye(x, y, full, simple) {
      const [ex, ey] = f.at(x, y), r = dr.L.simple ? simple : full;
      dr.circle(ex, ey, r * 1.45, { fill: PAPER });
      dr.circle(ex, ey, r, { fill: ink });
      dr.circle(ex + r * 0.34, ey - r * 0.36, r * 0.32, { fill: PAPER });
    },
  };
}
