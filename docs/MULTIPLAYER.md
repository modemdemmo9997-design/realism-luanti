# Multiplayer และการเปิด server

## เล่นใน LAN

1. ติดตั้ง APK Realism รุ่นเดียวกันบนมือถือทุกเครื่องในเครือข่าย Wi‑Fi เดียวกัน
2. เปิด Realism บนเครื่องเจ้าบ้าน แล้วเลือก **Start Game** หรือ **Host Server** หากเมนูของ Luanti รุ่นนั้นแสดงตัวเลือกนี้
3. สร้างหรือเลือก world และเข้าเกมด้วยโหมด multiplayer/server
4. ดู IPv4 ของเครื่องเจ้าบ้านในรายละเอียดเครือข่าย Wi‑Fi
5. ให้ผู้เล่นเครื่องอื่นเลือก **Join Game** แล้วกรอก IPv4 ของเจ้าบ้านกับพอร์ตที่ server แสดง
6. อนุญาตการเชื่อมต่อใน Android หากระบบถาม และใช้รหัสผ่าน server เดียวกันถ้ามีการตั้งไว้

ชื่อเมนูและตำแหน่งปุ่มอาจต่างกันตาม Luanti Android รุ่นที่ใช้. หากเครื่องเจ้าบ้านไม่แสดง server ในรายการ LAN ให้ใช้การกรอก IP โดยตรง. Router หรือเครือข่ายที่เปิด client isolation จะทำให้เครื่องใน Wi‑Fi เดียวกันมองไม่เห็นกัน.

## เล่นผ่านอินเทอร์เน็ต

วิธีที่เชื่อถือได้คือให้เครื่องหนึ่งรัน Luanti server ที่เข้าถึงได้จากอินเทอร์เน็ต แล้วให้เพื่อนกรอก domain/IP กับพอร์ตของ server. ต้องตั้ง port forwarding หรือใช้ VPN แบบ private network ตามรูปแบบเครือข่ายของผู้ให้บริการ. ไม่ควรเปิดพอร์ตโดยไม่ตั้งรหัสผ่านและไม่อัปเดต server.

Rust relay ใน `relay/` ตอนนี้เป็น protocol prototype สำหรับส่งต่อ UDP packet แบบจำกัดขนาดและอัตรา. ยังไม่ได้เชื่อมเข้ากับ Luanti client หรือ Android app. จึงใช้ relay เพื่อเข้าเกมจริงไม่ได้ใน build นี้ และ relay ไม่ควรถูกอ้างว่าเป็นระบบ multiplayer ที่พร้อมใช้งาน.

## ข้อจำกัดที่ยืนยันแล้ว

- รองรับแนวทาง singleplayer และ Luanti server ตาม engine ที่ฝังอยู่ใน APK
- การเล่น LAN/direct server ต้องทดสอบบนอุปกรณ์ Android จริงก่อนประกาศว่าใช้งานได้กับทุกเครือข่าย
- relay ยังไม่มี room discovery, authentication, NAT traversal หรือการเก็บ world/player data
- ไม่มี public release จนกว่า license inventory จะไม่มีรายการ `unverified` หรือไฟล์เหล่านั้นถูกถอดจาก package ที่แจก
