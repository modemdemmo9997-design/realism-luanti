# Decisions

## 2026-12-09 — Start from Exile

Exile is the selected base because it already implements the requested realism systems and is actively maintained. Mineclonia remains a fallback only if Exile cannot be made to build or perform on the target Android devices.

## 2026-12-09 — Keep upstream media until audit completes

No asset was removed or relicensed during the initial fork. Exile contains more than 1,400 image/audio files and several submodules. The repository keeps upstream per-file notices while the audit records what is known and what still requires manual provenance review.

## 2026-12-09 — Add rc_core without migrating existing systems yet

`rc_core` is included as infrastructure for new or migrated simulation jobs. Existing Exile systems are not rewritten in this first local step because changing their scheduling semantics without an in-game test client could break gameplay.

## 2026-12-09 — APK status

The current sandbox has no Android SDK/NDK, Gradle or adb. A reproducible build script can be prepared, but an installable APK cannot be honestly claimed until the Android toolchain is available.
