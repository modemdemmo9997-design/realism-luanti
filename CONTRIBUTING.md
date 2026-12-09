# Contributing to Realism

Realism is maintained by **G_32** and is based on Exile. Small, focused contributions are welcome from programmers, testers, artists, translators and server operators.

## Before changing code

Read `DECISIONS.md`, `CREDITS.md` and `docs/LICENSE_AUDIT.md`. Keep Exile and third-party notices intact. Do not add an image, sound, model, font or code copied from another project without a source and compatible license.

## Development setup

```sh
git clone --recurse-submodules <your-fork-url>
cd realism-luanti
```

Use Luanti 5.10 or newer. Run the game from the `games` directory. The current sandbox baseline has no Android SDK/NDK, Gradle or `luacheck`, so contributors with those tools should report the exact command and version used.

## Code rules

- New simulation work must use `rc_core.register_job()`.
- A single job call must do a small unit of work, such as one player or one node.
- Put recipes, material properties and tunable values in data tables, not inside unrelated logic.
- Keep existing Exile behavior unchanged unless the pull request explains the migration.
- Keep Lua formatting consistent with the surrounding Exile code: four spaces, double quotes where practical, and lines below 120 columns.
- New source files written by G_32 should include `Copyright (c) 2026 G_32` and state the applicable license.

## Branches and pull requests

Create one branch per feature or bug fix. Keep commits small and use a clear message. A pull request should explain the change, the reason, the test environment, and any performance effect.

For mobile-related changes, include Luanti version, game version, phone model, Android version, RAM, preset, FPS, play duration and temperature if available. If a test was not run, write `not tested`.

## ภาษาไทย

อ่าน `DECISIONS.md`, `CREDITS.md` และ `docs/LICENSE_AUDIT.md` ก่อนแก้โค้ด ต้องคงเครดิตและ license ของ Exile, Luanti และ third-party ไว้ ห้ามเพิ่มรูป เสียง โมเดล ฟอนต์ หรือโค้ดจากที่อื่นโดยไม่มีแหล่งที่มาและ license ที่เข้ากันได้

ระบบจำลองใหม่ต้องผ่าน `rc_core.register_job()` และแบ่งงานเป็นชิ้นเล็ก สูตรคราฟต์ คุณสมบัติวัสดุ และค่าที่ปรับได้ควรเก็บในตารางข้อมูล แยกจากตรรกะหลัก

ส่ง Pull Request ทีละฟีเจอร์หรือบั๊ก อธิบายสิ่งที่เปลี่ยน เหตุผล วิธีทดสอบ และผลต่อ performance ถ้าเกี่ยวกับมือถือให้ระบุรุ่นเครื่อง รุ่น Android, RAM, preset, FPS, ระยะเวลาทดสอบ และอุณหภูมิ ถ้ายังไม่ได้ทดสอบให้เขียนว่า `ยังไม่ได้ทดสอบ`

## Reporting issues

Use the issue tracker. Include the smallest reproduction, logs or screenshots when relevant, and whether the issue affects singleplayer, LAN multiplayer or internet multiplayer.
