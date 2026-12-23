# Teros release checklist (Juan's steps)

The build plan ends at a release candidate: the game complete, all checks passing, the store graphics
(`tools/store.sh` → `build/store/`), the listings (`docs/store/`), the privacy policy text
(`docs/privacy-policy.md`) and both builds. These steps need Juan's accounts or approval. In order:

**Status (2026-12-22):** release candidate, played and approved by Juan. Done: the repo (step 1), the
privacy policy (step 2) and itch.io (step 6, public since 2026-12-23). Google Play too
(steps 3 to 5, in production since 2026-12-23: https://play.google.com/store/apps/details?id=com.churrinche.teros).
Next: the kit (step 7).

1. **Repo:** create `github.com/Churrinche-Games/teros` and push `main` (commits already use the
   noreply address). Check that the About screen's source link and the Feedback screen's issues link
   open.
2. **Privacy policy:** publish `docs/privacy-policy.md` on the site at
   `https://churrinche-games.github.io/teros/privacy/` (the site repo; a push deploys it).
3. **Play Console:** follow the kit's `docs/play-first-release.md`, field by field. Create the app (`com.churrinche.teros`, free). Listing from
   `docs/store/listing.es-419.md` and `listing.en-US.md`. Graphics from `tools/store.sh`:
   `build/store/icon-512.png`, `feature-<lang>.png` and `screenshots/<lang>/` (phone 1080×1920, also
   for the tablet slots, and 1080×2160; tablet 1536×2048; the number in each name is its
   order in the store). Label the store assets as made with AI.
   Content rating questionnaire; target audience 13+; Data safety: no data collected or shared; the
   privacy policy URL from step 2.
4. **First upload:** the release build needs the upload key. Claude asks for its password with a
   secret prompt, then runs `tools/export.sh aab-release` with the keystore settings in the
   environment and deletes the password file right after. Upload `build/android/teros.aab`.
   Play App Signing is enrolled with this first upload.
5. **Testing and production:** Juan's account predates the 12-testers rule, so production may be
   allowed directly; confirm on the app's Dashboard. A closed test with the standing tester group is
   still worth a few days.
6. **itch.io:** create `churrinche-games.itch.io/teros` (free, pay what you want); export with
   `tools/export.sh web` and upload with butler (`butler push build/web churrinche-games/teros:web`;
   "This file will be played in the browser", viewport 540×960, mobile friendly, fullscreen button).
   Cover `build/store/cover-630x500.png`; the five `1080x1920` screenshots from
   `build/store/screenshots/en-US`; the description is rich text, not Markdown; AI disclosure (code,
   graphics, sounds, text).
7. **The kit:** add Teros to `KitGames` with `released: true`, tag a kit release and sync it into
   Teros, Comealfajores, Moneditas and Bichoku (so each lists the others under More games).
8. **Updates** after the first release go out with the kit's publishing tool (the `release-game`
   skill): release notes in `docs/store/release-notes/<version>.<lang>.txt`, then `--plan`, Juan's
   yes, the run.
