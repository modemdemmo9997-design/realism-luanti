# Decisions

## 2026-12-09 — Start from Exile

Exile is the selected base because it already implements the requested realism systems and is actively maintained. Mineclonia remains a fallback only if Exile cannot be made to build or perform on the target Android devices.

## 2026-12-09 — Keep upstream media until audit completes

No asset was removed or relicensed during the initial fork. Exile contains more than 1,400 image/audio files and several submodules. The repository keeps upstream per-file notices while the audit records what is known and what still requires manual provenance review.

## 2026-12-09 — Add rc_core without migrating existing systems yet

`rc_core` is included as infrastructure for new or migrated simulation jobs. Existing Exile systems are not rewritten in this first local step because changing their scheduling semantics without an in-game test client could break gameplay.

## 2026-12-09 — Move weather and fire sound work into rc_core

The climate weather refresh, climate history persistence, climate player-sound update, and inferno player-fire-sound update now use `rc_core.register_job`. The migration keeps each operation periodic and bounded by the shared scheduler. The change still needs a Luanti runtime test on a device or desktop server.

Water erosion remains a Luanti ABM in `mods/nodes_nature/moisture_spread.lua` and fire spreading/combustion remains node timers and ABMs in `mods/inferno/init.lua`. These are engine-managed callbacks rather than a single custom globalstep loop. They were not rewritten into a queue without a runtime test because replacing ABM/node-timer semantics would change update locality and could break world behavior. The evidence is the `core.register_abm` and `on_timer` definitions in those files.

## 2026-12-09 — Android game embedding

The first APK workflow copied the game into the Luanti checkout but did not copy `games/` into the Android `assets.zip`; inspection confirmed that `game.conf` and `rc_core` were absent. The workflow is being corrected to extend `prepareAssets` with `from "${projRoot}/games" into "${assetsFolder}/games"`, then it must verify `games/realism/game.conf` and `games/realism/mods/rc_core/init.lua` inside the APK before upload.

## 2026-12-09 — APK and release gate

The previous GitHub Actions run produced four debug APKs, but those APKs are invalid as Realism deliverables because the game was not embedded. No release tag or public release is created. A new APK is deliverable only after the asset proof passes and the license inventory is complete.
