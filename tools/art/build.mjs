// Writes the board's SVGs into src/board/art (committed; Godot imports them).
//   node tools/art/build.mjs [folder]
// Reproducible: the same scripts always write byte-identical files.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Drawing, SIMPLE } from "../../addons/churrinche_kit/art/engraving.mjs";
import { GROUNDS, groundSvg } from "./grounds.mjs";
import { footprint, nest } from "./marks.mjs";

const INK = "#3f3128";
const out = process.argv[2] ?? join(dirname(fileURLToPath(import.meta.url)), "../../src/board/art");
mkdirSync(out, { recursive: true });
for (const g of GROUNDS) writeFileSync(join(out, `ground-${g.id}.svg`), groundSvg(g));
for (const [name, draw] of [["nest", nest], ["footprint", footprint]]) {
  const dr = new Drawing(SIMPLE);
  draw(dr, INK);
  writeFileSync(join(out, `${name}.svg`), dr.toSvg("0 0 200 200"));
}
console.log(`wrote ${GROUNDS.length + 2} SVGs to ${out}`);
