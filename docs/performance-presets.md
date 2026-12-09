# Performance presets

The three files in `presets/` are reproducible starting configurations for device testing. They are not performance claims. Test each preset in the same world and report FPS, Luanti version, game version, phone model, RAM, Android version, temperature and play duration.

`economy` favors frame time and battery. `balanced` is the default candidate for 3–4 GB phones. `quality` is a comparison point for stronger devices. The v0.2 presets also set `realism_hud_mode`, `realism_difficulty`, `realism_game_speed`, touch button size, needs/temperature multipliers and `time_speed`. If a setting is unavailable in a Luanti build, remove that line rather than assuming it has the same effect.
