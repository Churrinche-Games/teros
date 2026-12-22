// Writes Teros' brand art into src/brand (committed; Godot imports it, and
// tools/art/render_store.gd rasterizes the store graphics from it):
//   icon.svg             the app icon (project icon, web favicon, Android launcher, Play icon)
//   icon-foreground.svg  Android adaptive icon: the tero's head and chest, its face inside the 66 dp
//                        safe zone
//   icon-background.svg  Android adaptive icon: plain paper
//   icon-monochrome.svg  Android 13 themed icon: the same drawing in one colour
//   feature.svg          Play feature graphic background, 1024×500 (render_store.gd draws the rest)
//   sound-on.svg, sound-off.svg   the mute button's icons
//   node tools/art/brand.mjs
// Reproducible: the same scripts always write byte-identical files.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Drawing, PAPER, SIMPLE, fmt } from "../../addons/churrinche_kit/art/engraving.mjs";
import { calm, INKS } from "./birds.mjs";

const LINE = "#4a3b2e"; // the screen's line colour (src/screen/app.gd)
// Detail for a big drawing seen small: bold outlines, lines close enough to read as a tone.
const ICON = { ...SIMPLE, ow: 1.3, sp: 0.85, ln: 1 };

const out = join(dirname(fileURLToPath(import.meta.url)), "../../src/brand");
mkdirSync(out, { recursive: true });

const paper = `<rect x="0" y="0" width="100%" height="100%" fill="${PAPER}"/>`;
const svg = (w, h, body) =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}">\n${body}\n</svg>\n`;

/** Draws with fn(drawing) and places it: scaled by k, turned by deg, its origin at (x, y). */
function placed(fn, level, x, y, k, deg = 0) {
  const dr = new Drawing(level);
  fn(dr);
  return `<g transform="translate(${fmt(x)} ${fmt(y)}) rotate(${fmt(deg)}) scale(${fmt(k)})">\n${dr.items.join("\n")}\n</g>`;
}
/** The tero's head and chest in a box of side s at (x, y); its body runs out of the box. */
function tero(x, y, s) {
  const u = s / 512;
  return placed((dr) => calm(dr, INKS.tero), ICON, x - 498 * u, y - 62 * u, 4.8 * u);
}

writeFileSync(join(out, "icon.svg"), svg(512, 512, [paper, tero(0, 0, 512)].join("\n")));
// Adaptive icon (432 = 108 dp): the launcher masks to at most the central 66 dp (264 px).
writeFileSync(join(out, "icon-foreground.svg"), svg(432, 432, tero(82, 112, 258)));
writeFileSync(join(out, "icon-background.svg"), svg(432, 432, paper));
// Android 13 themed icon: only the shape counts (the launcher tints it).
const mono = tero(82, 112, 258).replaceAll(`"${PAPER}"`, '"none"').replaceAll(`"${INKS.tero}"`, `"${LINE}"`);
writeFileSync(join(out, "icon-monochrome.svg"), svg(432, 432, mono));
// Feature graphic: plain paper; tools/art/render_store.gd adds the name and the game's own views.
writeFileSync(join(out, "feature.svg"), svg(1024, 500, paper));

// The mute button's two states: a speaker with sound waves, and the speaker crossed out.
const speaker = `<path d="M10,25 H21 L34,13 V51 L21,39 H10 Z" fill="${LINE}" stroke="${LINE}" stroke-width="3" stroke-linejoin="round"/>`;
const stroke = (d) => `<path d="${d}" fill="none" stroke="${LINE}" stroke-width="4.5" stroke-linecap="round"/>`;
writeFileSync(join(out, "sound-on.svg"), svg(64, 64, [speaker, stroke("M41,24 Q46,32 41,40"), stroke("M47,17 Q57,32 47,47")].join("\n")));
writeFileSync(join(out, "sound-off.svg"), svg(64, 64, [speaker, stroke("M42,24 L56,40 M56,24 L42,40")].join("\n")));

console.log("wrote 7 SVGs to src/brand");
