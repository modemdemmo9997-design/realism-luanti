# License audit — initial pass

วันที่ตรวจ: 2026-12-09
ฐาน: Exile commit `e723e6cd002734c5477f7d22585227213829b2d2`

## สรุป

| ส่วน | สิ่งที่ตรวจพบ | สถานะ |
|---|---|---|
| Exile source หลัก | `LICENSE.txt` ระบุ GNU GPLv3 | ยืนยันจากไฟล์ใน repo |
| Exile mods ที่เขียนโดย Exile | ส่วนใหญ่ GPLv3 | ยืนยันเป็นราย mod จาก `LICENSE*` |
| Minetest/Luanti-derived mods | LGPL-2.1, MIT, Apache-2.0 และ license ของ media แยกกัน | ต้องคงไฟล์ notice เดิม |
| Submodule | `events_api` MIT, `mapchunk_shepherd` GPLv3, `naturalslopeslib` source LGPL-2.1-or-later และ models CC0 ตาม README, `minetest_schemedit` MIT | คง submodule pin และ license เดิม; ตรวจ screenshot เพิ่ม |
| Fonts | `mods/exile_game/fonts/Arimo-LICENSE.txt` ระบุ SIL OFL 1.1 | คง license และเครดิต |
| Media ทั้ง repo | PNG 1,082, OGG 359, B3D 12, OBJ 27, GLB 1, TTF 2 ใน working tree หลัง init submodules | ยังไม่เสร็จระดับ provenance รายไฟล์ |

## รายการที่ยืนยันได้

- `LICENSE.txt` ระบุ source code ของ Exile เป็น **GNU GPLv3** และกำหนดให้เวอร์ชันดัดแปลงแจ้งว่าแก้ไขแล้ว เก็บ notices และแจก source ที่สอดคล้องกัน
- `mods/inferno/license.txt` ระบุ source เป็น **LGPL-2.1** และ media เป็น **CC-BY-SA 3.0** พร้อมส่วนประกอบอื่นที่ต้องดูในไฟล์เดียวกัน
- `mods/player_api/license.txt` ระบุ source เป็น **LGPL-2.1** และ media เป็น **CC-BY-SA 3.0**
- `mods/player_monoids/COPYING` ระบุ **Apache-2.0**
- `mods/sfinv/license.txt` ระบุ **MIT** สำหรับ source
- `mods/spears/LICENSE` ระบุ source เป็น **LGPL-2.1** และ graphics/sounds เป็น **CC-BY 3.0**
- `mods/events_api/LICENSE.txt` ระบุ **MIT**
- `mods/mapchunk_shepherd/LICENSE.txt` ระบุ **GPLv3**
- `mods/naturalslopeslib/README.md` ระบุ source เป็น **LGPLv2.1 หรือใหม่กว่า** และ models เป็น **CC0**; rough slopes models ให้เครดิต DanRPI
- `utilities/minetest_schemedit/LICENSE` ระบุ **MIT**
- `mods/exile_game/fonts/Arimo-LICENSE.txt` ระบุ **SIL Open Font License 1.1**

## สิ่งที่ยังต้องทำก่อนแจก APK หรือ package สาธารณะ

1. ยืนยัน provenance/license ของ `mods/naturalslopeslib/screenshot.png` และตรวจว่า attribution ของ rough slope models อยู่ใน package ที่แจกจริง
2. ทำ inventory แบบ `path → creator → source URL → license → modification` สำหรับ texture, sound, model และ font ทุกไฟล์
3. ตรวจว่าไฟล์สื่อที่มาจาก dependency หรือ resource pack มี attribution อยู่ใน package ที่แจกจริง
4. ถอดไฟล์ที่ไม่มีสิทธิ์แจกต่อ หรือแทนด้วย asset ที่ทีม G_32 สร้างเอง/ได้รับอนุญาต
5. เพิ่ม `NOTICE.md` หรือส่วนที่เทียบเท่าใน package และหน้า Legal/Credits ในเกม
6. ตรวจ license ของ dependency ที่จะเพิ่มในอนาคตทุกครั้งก่อน merge

การมี license file ในโฟลเดอร์ไม่ได้พิสูจน์ว่าไฟล์ media ทุกไฟล์ในโฟลเดอร์นั้นอยู่ภายใต้ license เดียวกัน การ audit รอบนี้จึงเป็น baseline สำหรับงานต่อ ไม่ใช่ใบรับรองทางกฎหมาย
