# Teros: itch.io page

`churrinche-games.itch.io/teros`. The description field is rich text, not Markdown: open
`build/itch-description.html` (made from the description below), select all, copy and paste it in,
so the bold, lists and links come along.

## Edit game

| Field | Enter |
|---|---|
| Title | Teros |
| Project URL | `teros` |
| Short description or tagline | `Encontrá dónde anida cada tero. / Find where each tero nests.` |
| Classification | Games |
| Kind of project | HTML |
| Release status | Released |
| Pricing | **$0 or donate** (pay what you want), suggested donation empty |
| Uploads | `build/teros-web.zip` through butler (below), "This file will be played in the browser" |
| Embed options | Viewport 540 × 960; Mobile friendly (orientation: portrait); Fullscreen button; no scrollbars |
| Genre | Puzzle |
| Tags | logic, puzzle, birds, relaxing, cute, argentina, singleplayer, daily |
| AI generation disclosure | Yes: code, graphics, sounds, text |
| Custom noun | (empty) |
| Community | Comments |
| Visibility | Public, once the upload is in |
| Cover image | `build/store/cover-630x500.png` |
| Screenshots | `build/store/screenshots/en-US/en-US-1080x1920-{1-play,2-scream,3-hatch,4-trail,5-calendar}.png`, in that order |

## Description

---

**Teros**: el campo está dividido en territorios y en cada uno anida un tero. Hay un solo nido en
cada fila, en cada columna y en cada territorio, y los nidos nunca se tocan. Si ponés uno demasiado
cerca de otro, los teros gritan. Cuando están todos, nacen los pichones.

- 120 campos, desde 5×5 hasta 10×10, y un nido nuevo cada día.
- Siempre se resuelve pensando, sin adivinar. Las pistas te explican el porqué.
- Dibujos propios en estilo grabado. Música propia, tocada con grabaciones reales.
- Español e inglés. Sin reloj, sin anuncios, sin cuentas, sin recopilar datos.

Jugalo acá en el navegador, con el dedo o el mouse; con teclado, flechas y espacio.

**Teros**: the field is split into territories, and a tero, a South American lapwing, nests in each
one. There is one nest in every row, every column and every territory, and nests never touch. Place
one too close to another and the teros scream. Once they are all in place, the chicks hatch.

- 120 fields, from 5×5 to 10×10, and a new nest every day.
- Pure logic, never a guess. Hints explain why.
- Original engraving-style art. Original music, played with real recordings.
- Spanish and English. No clock, no ads, no accounts, no data collection.

Play it here in your browser, with a finger or the mouse; on a keyboard, the arrows and space.

🐦 **Teros es gratis y lo va a seguir siendo. / Teros is free and will stay free.**
Si te gusta / If you enjoy it: [Cafecito](https://cafecito.app/churrinche-games) ·
[GitHub Sponsors](https://github.com/sponsors/Churrinche-Games) · [Ko-fi](https://ko-fi.com/churrinchegames)

Código / Source: [github.com/Churrinche-Games/teros](https://github.com/Churrinche-Games/teros)

---

## Once it is on Google Play

Add to the description, after "Jugalo acá…" and "Play it here…" (the link is dead until then):

- También en Android, en [Google Play](https://play.google.com/store/apps/details?id=com.churrinche.teros).
- Also on Android, from [Google Play](https://play.google.com/store/apps/details?id=com.churrinche.teros).

## Upload

After the page exists (it can stay as a draft):

```sh
tools/export.sh web
~/.local/bin/butler push build/web churrinche-games/teros:web
```
