# Realism

Realism is an open-source Luanti survival game by **G_32**, forked from [Exile](https://codeberg.org/Mantar/Exile). The first development target is a realistic wilderness game that can be tested on Android devices with 3–4 GB RAM and played in singleplayer or multiplayer.

## Status

This repository is an early development fork. Exile already provides hunger, thirst, health effects, temperature, weather, seasons, erosion, water flow and multi-step survival crafting. The new `rc_core` mod provides a time-budgeted queue for new or migrated simulation work.

The Android APK, relay server and real-device performance results are not included yet. Do not treat this repository as a finished v0.1 release.

## Run from source

Use Luanti 5.10 or newer. Place this repository in the Luanti `games` directory, initialize submodules, create a world with the `Realism` game, and enable `rc_core` if it is not enabled by the game.

```sh
git clone --recurse-submodules <repo-url>
# copy or link this directory into Luanti/games/realism
```

The command `/rc_perf` shows scheduler load for the `rc_core` jobs.

## Performance presets

The files in `presets/` are starting points for manual testing. Copy the settings into the world's `world.mt`-adjacent configuration or use Luanti's settings UI. They are not measured guarantees; record phone model, Luanti version, FPS and temperature in test reports.

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md), [DECISIONS.md](DECISIONS.md), and [CREDITS.md](CREDITS.md) before opening a pull request. New simulation systems must use `rc_core.register_job()` and keep individual work units small.

## License

The forked Exile code remains under GPLv3. New code in this repository is also released under GPLv3 unless a file or directory states another compatible license. Media and third-party components retain their original licenses. See [docs/LICENSE_AUDIT.md](docs/LICENSE_AUDIT.md), `LICENSE.txt`, and the per-mod license files.

## ภาษาไทย

Realism คือเกมเอาชีวิตรอดบน Luanti ของทีม **G_32** โดยฟอร์กจาก [Exile](https://codeberg.org/Mantar/Exile) เกมฐานมีระบบความหิว ความกระหาย สุขภาพ อุณหภูมิ สภาพอากาศ ฤดูกาล การกร่อน การไหลของน้ำ และการคราฟต์หลายขั้นอยู่แล้ว

รุ่นนี้เป็น development fork ระยะแรก ยังไม่มี APK, relay server และผลทดสอบมือถือจริง จึงยังไม่ใช่ release v0.1 ที่เสร็จสมบูรณ์

อ่าน [CONTRIBUTING.md](CONTRIBUTING.md), [DECISIONS.md](DECISIONS.md) และ [CREDITS.md](CREDITS.md) ก่อนส่งงานใหม่ ทุกระบบจำลองที่เพิ่มต้องผ่าน `rc_core.register_job()` และแบ่งงานเป็นชิ้นเล็ก
