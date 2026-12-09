# รายงาน Android build และสถานะ release

## ผลที่ยืนยันแล้ว

GitHub Actions run `48276442641` สำเร็จทุกขั้นเมื่อวันที่ 2026-12-09. Workflow ตรวจ `assets/assets.zip` ภายใน APK arm64 ก่อนอัปโหลด artifact และพบ marker ต่อไปนี้:

- `games/realism/game.conf`
- `games/realism/mods/rc_core/init.lua`

ตรวจซ้ำในเครื่องกับ APK ทั้ง 4 ABI แล้วพบ marker เดียวกันทุกไฟล์. `assets.zip` ของทั้ง 4 ABI มี SHA-256 เดียวกันคือ `eeb11f642b014d7037bb72a2d96a0b48806eaa21c36df08857ff46a0834dfeaf`.

APK SHA-256:

- arm64-v8a: `0351a094eb38ade5bbaada41f42a0fd19e93526f3047a508d1c70a2804eb858d`
- armeabi-v7a: `0f0e3c7f3dc31dbfb5f475114c5b328f20ceeeebc57dcb616456c08442024cbb`
- x86: `4746098953d6472b23c13c8a1cf3cff50880207b3b6fbc8d73d74f0eade7cc89`
- x86_64: `f7a519bfea2e2f9b02f2b38b88d4b2ac21f375bbb89c0c34ff024ba89e3707bf`

Lua syntax check ผ่าน. `rc_core` smoke test ผ่าน และยืนยันการจำกัด budget, queue และการ disable job หลัง error ซ้ำ. Climate weather/history/player sounds และ inferno player-fire-sound ย้ายไป `rc_core.register_job` แล้ว.

## สิ่งที่ยังไม่ผ่านหรือยังไม่ได้ทดสอบ

License inventory มี 1,518 media entries. ยืนยันหรือจัดเป็น partial ได้ 96 รายการ และยังเป็น `unverified` 1,422 รายการ. จึงยังไม่ผ่านเงื่อนไขแจกต่อ และยังไม่สร้าง public release, tag หรือ ZIP release ใหม่.

Water erosion ยังใช้ ABM ใน `mods/nodes_nature/moisture_spread.lua`. Fire spreading/combustion ยังใช้ node timer และ ABM ใน `mods/inferno/init.lua`. เหตุผลและหลักฐานถูกบันทึกใน `DECISIONS.md`; ยังไม่ได้แทนที่เพราะต้องรักษา semantics ของ engine callback และยังไม่มี runtime test รองรับ.

ยังไม่ได้ติดตั้ง APK บนมือถือจริงเพื่อทดสอบการเปิด world, LAN, server discovery, multiplayer 2–4 คน, RAM 3–4 GB, ประสิทธิภาพ หรือการเชื่อมต่ออินเทอร์เน็ต. Rust relay ยังเป็น prototype และยังไม่เชื่อมกับ Luanti client หรือ Android app.

## ไฟล์หลักฐาน

- `android-assets-proof.txt` เป็นรายการไฟล์ทั้งหมดใน `assets.zip` ที่ดึงจาก APK
- `android-assets-verification.txt` เป็นผลตรวจ marker จาก workflow
- `docs/LICENSE_INVENTORY.csv` เป็น inventory รายไฟล์ที่ยังมีรายการ unverified
- `docs/MULTIPLAYER.md` อธิบายวิธี LAN/direct server และข้อจำกัด relay
