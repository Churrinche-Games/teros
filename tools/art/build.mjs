// Writes the game's SVGs into src/board/art and src/birds/art (committed; Godot imports them).
//   node tools/art/build.mjs [src folder]
// Reproducible: the same scripts always write byte-identical files.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Drawing, FULL, SIMPLE } from "../../addons/churrinche_kit/art/engraving.mjs";
import { BIRDS } from "./birds.mjs";
import { GROUNDS, groundSvg } from "./grounds.mjs";
import { footprint, nest } from "./marks.mjs";

const INK = "#3f3128";
const src = process.argv[2] ?? join(dirname(fileURLToPath(import.meta.url)), "../../src");
const out = join(src, "board/art"), birds = join(src, "birds/art");
for (const dir of [out, birds]) mkdirSync(dir, { recursive: true });
for (const g of GROUNDS) writeFileSync(join(out, `ground-${g.id}.svg`), groundSvg(g));
for (const [name, draw] of [["nest", nest], ["footprint", footprint]]) {
  const dr = new Drawing(SIMPLE);
  draw(dr, INK);
  writeFileSync(join(out, `${name}.svg`), dr.toSvg("0 0 200 200"));
}
for (const { id, ink, draw } of BIRDS) {
  for (const [name, level] of [["simple", SIMPLE], ["full", FULL]]) {
    const dr = new Drawing(level);
    draw(dr, ink);
    writeFileSync(join(birds, `${id}-${name}.svg`), dr.toSvg());
  }
}
console.log(`wrote ${GROUNDS.length + 2 + BIRDS.length * 2} SVGs to ${src}`);
