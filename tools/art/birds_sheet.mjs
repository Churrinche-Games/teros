// A review sheet of the birds at 400, 80 and 40 px on paper, as one SVG.
//   node tools/art/birds_sheet.mjs <out.svg>
import { writeFileSync } from "node:fs";
import { Drawing, FULL, PAPER, SIMPLE } from "../../addons/churrinche_kit/art/engraving.mjs";
import { BIRDS } from "./birds.mjs";

let body = "";
BIRDS.forEach(({ draw, ink }, i) => {
  const at = (level, x, y, w) => {
    const dr = new Drawing(level);
    draw(dr, ink);
    body += `<svg x="${x}" y="${y}" width="${w}" height="${w * 0.98}" viewBox="10 20 200 196">${dr.items.join("")}</svg>`;
  };
  at(FULL, i * 420 + 10, 10, 400);
  at(FULL, i * 420 + 20, 420, 110);
  at(SIMPLE, i * 420 + 150, 420, 110);
  at(SIMPLE, i * 420 + 280, 440, 60);
});
writeFileSync(process.argv[2], `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1690 550" width="1690" height="550"><rect width="1690" height="550" fill="${PAPER}"/>${body}</svg>`);
