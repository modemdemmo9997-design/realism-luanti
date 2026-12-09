# รายงาน Realism v0.2 — mobile-first

## เปลี่ยนแปลงที่ทำ

- HUD มีโหมด `minimal` และ `normal`. ค่าเริ่มต้นเป็น `minimal` และแสดงเลือด หิว กระหาย และอุณหภูมิร่างกายโดยไม่แสดงตัวเลขดิบหรือข้อมูลรองที่รก
- เพิ่มธีม `Realism Mobile` แบบคอนทราสต์สูง ใช้พาเลตสีเรียบ และเพิ่มพื้นที่ปุ่มในหน้า settings
- ขยายช่องสัมผัสของหน้า crafting เป็น baseline 0.8 พร้อมคงช่องค้นหาและตัวกรอง “คราฟต์ได้ตอนนี้” ของระบบเดิม
- เพิ่ม difficulty `easy`, `normal`, `realistic` โดย `easy` เป็นค่าเริ่มต้น. ค่า needs และ temperature damage อ่านจาก `settingtypes.txt` และ presets ไม่กระจายเป็นค่าคงที่ในโค้ด
- เพิ่ม game pace และตั้งค่าเริ่มต้น `time_speed = 72` ใน preset economy/balanced เพื่อให้วันและการเติบโตเดินเร็วกว่า default เดิมของ Exile. เวลา craft และปริมาณทรัพยากรยังใช้ระบบเดิมและยังไม่ได้ปรับครบทุกจุด
- เพิ่ม tutorial 15 นาทีแบบเป้าหมายบรรทัดเดียว ภาษาไทยเป็นค่าเริ่มต้นและมี English fallback. ใช้ `/realism_tutorial skip` หรือ `/realism_tutorial restart` ได้
- เพิ่มค่า touch-screen, auto-jump, ปุ่ม 52–56 baseline และ tap-to-craft/autopickup settings
- เพิ่ม checklist การทดสอบมือถือใน `docs/MOBILE_TEST_PLAN_TH.md`

## ผลที่ยืนยันแล้ว

- GitHub Actions Android run `48284593302` สำเร็จ
- ตรวจ `assets.zip` ใน APK ทั้ง 4 ABI แล้วพบครบ:
  - `games/realism/game.conf`
  - `games/realism/mods/rc_core/init.lua`
  - `games/realism/mods/realism_mobile/init.lua`
- SHA-256 ของ `assets.zip` ทุก ABI: `efd42a24f4e6ccb0a1a73120836dc7d63ccad6f7e06c0ad3975f3e5e0c8d0456`
- CI run `48286510984` ผ่านครบ: luacheck, Lua syntax และ Rust cargo tests
- `rc_core` smoke test ผ่านในเครื่อง โดย error ที่แสดงเป็น error จำลองของ smoke test และ job ถูก disable ตามที่คาดไว้
- APK ที่สร้างเป็น debug APK สำหรับทดสอบ ไม่ใช่ public release

## ยังรอทดสอบบนมือถือ

ยังไม่ได้ติดตั้ง APK บนอุปกรณ์จริง จึงยังไม่ยืนยันว่าฟอร์มพอดีจอทุกขนาด, ปุ่ม 48dp ใช้งานมือเดียว, HUD ไม่บังมุมมอง, auto-jump และ crafting tap ทำงานดี, หรือเมนูหลักของ Luanti สวยตามเป้าหมายครบทุกหน้า

ยังไม่ได้วัด FPS, RAM, แบตเตอรี่, อุณหภูมิ, เวลาโหลดโลก, singleplayer, LAN 2 เครื่อง และ multiplayer 2–4 คนบนมือถือ. Relay ยังไม่เชื่อมกับ Luanti client.

Metadata package/icon ใช้ค่า workflow เดิม `com.g32.realism` และ `Realism` พร้อม icon จาก `menu/icon.png`; ในรอบนี้ยังไม่ได้อ่าน binary manifest ซ้ำด้วยเครื่องมือ host เพราะ `aapt` ใน sandbox เป็นไบนารี x86_64 แต่เครื่องตรวจเป็น ARM64.

License inventory เดิมยังมีรายการ media `unverified` 1,422 รายการจาก 1,518 รายการ. งานนี้ไม่ให้ inventory ขวาง UI/gameplay แต่ยังไม่สร้าง public release หรือ tag.
