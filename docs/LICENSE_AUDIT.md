# License audit — file inventory pass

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
| Media inventory | `docs/LICENSE_INVENTORY.csv` มี 1,518 รายการ พร้อม path, creator, source URL, license, basis และ status | ยืนยัน/partial 96 รายการ; 1,422 รายการยัง unverified และ release ถูกระงับ |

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

## สถานะ release gate

`docs/LICENSE_INVENTORY.csv` เป็น inventory รายไฟล์ที่สร้างจากไฟล์ notices และ README ที่มีอยู่จริง ไม่เติม creator หรือ license ที่ไม่มีหลักฐาน. แถวที่มี `unverified` หรือ `partial` ยังไม่ใช่สิทธิ์แจกต่อที่ยืนยันแล้ว.

ห้ามสร้าง release APK หรือ release tag จนกว่าจะทำอย่างใดอย่างหนึ่งกับ 1,422 แถวที่ยัง unverified: ยืนยัน creator/source/license จาก upstream พร้อมแก้ inventory หรือถอดไฟล์ออกจาก package ที่แจก. APK debug ที่สร้างเพื่อทดสอบ embedding ไม่ถือเป็น public release.

รายการงานค้างคือยืนยัน `mods/naturalslopeslib/screenshot.png`, ตรวจ attribution ของ rough slope models, ตรวจ media ใน dependency ทุกชุด, เพิ่ม NOTICE ที่อ้างอิง inventory และตรวจ license ของ dependency ใหม่ทุกครั้งก่อน merge.

การมี license file ในโฟลเดอร์ไม่ได้พิสูจน์ว่าไฟล์ media ทุกไฟล์ในโฟลเดอร์นั้นอยู่ภายใต้ license เดียวกัน การ audit รอบนี้จึงเป็น baseline สำหรับงานต่อ ไม่ใช่ใบรับรองทางกฎหมาย
