// The ten grounds a territory can have. Each is a 200x200 tile that repeats without seams and
// covers 2x2 cells: a paper-like tone and sparse engraved marks in one ink, quiet enough for a nest
// or a footprint to read on top.

const TILE = 200;
const f = (n) => Number(n.toFixed(1)).toString();

/** Seeded, so the same script always draws the same ground. */
function random(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/** An engraved stroke: a line that swells in the middle and thins at its ends. */
function swell(points, width) {
  const left = [], right = [];
  points.forEach(([x, y], i) => {
    const [ax, ay] = points[Math.max(0, i - 1)], [bx, by] = points[Math.min(points.length - 1, i + 1)];
    const len = Math.hypot(bx - ax, by - ay) || 1;
    const w = (width / 2) * (0.25 + 0.75 * Math.sin((Math.PI * i) / (points.length - 1)));
    const nx = (-(by - ay) / len) * w, ny = ((bx - ax) / len) * w;
    left.push(`${f(x + nx)},${f(y + ny)}`);
    right.push(`${f(x - nx)},${f(y - ny)}`);
  });
  return `M${left.join("L")}L${right.reverse().join("L")}Z`;
}

/** A curve from a to b, bent sideways by `bend`. */
function curve([ax, ay], [bx, by], bend, width, steps = 10) {
  const len = Math.hypot(bx - ax, by - ay) || 1;
  const mx = (ax + bx) / 2 - ((by - ay) / len) * bend * 2, my = (ay + by) / 2 + ((bx - ax) / len) * bend * 2;
  const pts = [];
  for (let i = 0; i <= steps; i++) {
    const t = i / steps, u = 1 - t;
    pts.push([u * u * ax + 2 * u * t * mx + t * t * bx, u * u * ay + 2 * u * t * my + t * t * by]);
  }
  return swell(pts, width);
}

function ring(cx, cy, rx, ry, turn = 0, n = 20) {
  const pts = [];
  for (let i = 0; i < n; i++) {
    const a = (i / n) * 2 * Math.PI, x = Math.cos(a) * rx, y = Math.sin(a) * ry;
    pts.push(`${f(cx + x * Math.cos(turn) - y * Math.sin(turn))},${f(cy + x * Math.sin(turn) + y * Math.cos(turn))}`);
  }
  return `M${pts.join("L")}Z`;
}

/** Marks on a loose grid (a random scatter clumps and looks noisy). */
function scatter(seed, n, draw, jitter = 0.28) {
  const r = random(seed), step = TILE / n, out = [];
  for (let j = 0; j < n; j++)
    for (let i = 0; i < n; i++) {
      const x = (i + 0.5 + (j % 2 ? 0.25 : -0.25) + (r() - 0.5) * jitter) * step;
      const y = (j + 0.5 + (r() - 0.5) * jitter) * step;
      out.push(...draw(x, y, r));
    }
  return out;
}

/** Waves across the whole tile that meet at its edges. */
function waves(rows, amp, periods, width, vertical = false) {
  const out = [];
  for (let k = 0; k < rows; k++) {
    const base = ((k + 0.5) / rows) * TILE, phase = k * 2.1, l = [], rr = [];
    for (let i = 0; i <= 80; i++) {
      const t = (i / 80) * TILE, a = (t / TILE) * 2 * Math.PI * periods + phase;
      const v = base + Math.sin(a) * amp, w = (width / 2) * (0.65 + 0.35 * Math.sin((t / TILE) * 4 * Math.PI + phase));
      l.push(vertical ? `${f(v - w)},${f(t)}` : `${f(t)},${f(v - w)}`);
      rr.push(vertical ? `${f(v + w)},${f(t)}` : `${f(t)},${f(v + w)}`);
    }
    out.push(`M${l.join("L")}L${rr.reverse().join("L")}Z`);
  }
  return out;
}

const fill = (paths) => ({ d: paths.join(""), solid: true });
const line = (paths, width) => ({ d: paths.join(""), width });

export const GROUNDS = [
  { id: "grass", tone: "#dbe2bd", ink: "#71844a", marks: () => [fill(scatter(1, 4, (x, y, r) =>
    [-9, 0, 9].map((dx) => curve([x + dx * 0.3, y + 9], [x + dx, y - 10 + Math.abs(dx) * 0.4], dx * 0.2 + (r() - 0.5), 3.4))))] },
  { id: "reeds", tone: "#c9d8c6", ink: "#55775d", marks: () => [fill(scatter(2, 4, (x, y, r) => [
    curve([x, y + 20], [x + 2, y - 8], 1, 2.6), ring(x + 2, y - 14, 3.6, 9, 0.06),
    curve([x, y + 20], [x + 11, y + (r() - 0.5) * 8], 2, 2.6)]))] },
  { id: "ploughed", tone: "#dfc3a4", ink: "#9c6b42", marks: () => [fill(waves(8, 3, 1, 5))] },
  { id: "water", tone: "#c8dce2", ink: "#5b8a9b", marks: () => [fill(scatter(4, 4, (x, y) => [
    curve([x - 19, y], [x, y], -4, 3.4), curve([x, y], [x + 19, y], 4, 3.4)], 0.2))] },
  { id: "clover", tone: "#bcd6bf", ink: "#45805c", marks: () => [
    line(scatter(5, 4, (x, y, r) => { const t = r() * 6.28; return [0, 1, 2].map((k) => {
      const a = t + (k * 2 * Math.PI) / 3; return ring(x + Math.cos(a) * 7, y + Math.sin(a) * 7, 6, 5, a, 12); }); }), 2.2)] },
  { id: "straw", tone: "#eddca0", ink: "#a8872f", marks: () => [fill(scatter(6, 5, (x, y, r) => {
    const a = r() * Math.PI, c = Math.cos(a) * 15, s = Math.sin(a) * 15; return [curve([x - c, y - s], [x + c, y + s], 1, 3)]; }))] },
  { id: "sand", tone: "#f1e4cc", ink: "#b39466", marks: () => [fill(waves(5, 9, 2, 3, true))] },
  { id: "stones", tone: "#d6d2cc", ink: "#7d766e", marks: () => [
    line(scatter(8, 4, (x, y, r) => [ring(x, y, 14 + r() * 5, 9 + r() * 4, r() * 0.8 - 0.4)]), 2.6)] },
  { id: "sunflowers", tone: "#f4cf88", ink: "#b5761c", marks: () => [
    fill(scatter(9, 3, (x, y) => [ring(x, y, 6, 6), ...Array.from({ length: 10 }, (_, k) => {
      const a = (k / 10) * 2 * Math.PI; return curve([x + Math.cos(a) * 9, y + Math.sin(a) * 9], [x + Math.cos(a) * 20, y + Math.sin(a) * 20], 0, 5); })]))] },
  { id: "mud", tone: "#dab8ae", ink: "#935b4d", marks: () => [fill(scatter(10, 3, (x, y, r) => {
    const t = r() * 6.28; return [0, 1, 2].map((k) => { const a = t + (k * 2 * Math.PI) / 3 + (r() - 0.5) * 0.5;
      return curve([x, y], [x + Math.cos(a) * 30, y + Math.sin(a) * 30], (r() - 0.5) * 8, 4); }); }))] },
];

/** The marks sit back: part ink, part tone, so that nests and footprints stay in front. */
const QUIET = 0.42;
function mix(ink, tone) {
  const at = (hex, i) => parseInt(hex.slice(1 + i * 2, 3 + i * 2), 16);
  return "#" + [0, 1, 2].map((i) => Math.round(at(ink, i) * (1 - QUIET) + at(tone, i) * QUIET).toString(16).padStart(2, "0")).join("");
}

/** The tile, with every mark repeated around the edges so that nothing is cut. */
export function groundSvg({ tone, ink: full, marks }) {
  const ink = mix(full, tone);
  const shapes = marks().map(({ d, solid, width }) =>
    `<path d="${d}" ${solid ? `fill="${ink}"` : `fill="none" stroke="${ink}" stroke-width="${width}"`}/>`).join("");
  let out = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${TILE} ${TILE}" width="${TILE}" height="${TILE}">\n`;
  out += `<rect width="${TILE}" height="${TILE}" fill="${tone}"/>\n`;
  for (const dy of [-TILE, 0, TILE]) for (const dx of [-TILE, 0, TILE]) out += `<g transform="translate(${dx} ${dy})">${shapes}</g>\n`;
  return out + "</svg>\n";
}
