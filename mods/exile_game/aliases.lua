--aliases.lua

--for importing old saves

--Old hammer
core.register_alias("tech:hammer", "tech:hammer_basalt")
--Changed for v0.4.0
core.register_alias("minimal:zone_trigger", "exile_game:zone_trigger")
core.register_alias("minimal:trigger", "exile_game:trigger")
core.register_alias("minimal:burnt_storage_pile",
                    "exile_game:burnt_storage_pile")
-- regularizing fired clay brick names to match stone blocks/bricks
core.register_alias("tech:loose_brick", "tech:fired_bricks")
core.register_alias("tech:bricks_and_mortar", "tech:fired_bricks_mortar")
core.register_alias("stairs:slab_bricks_and_mortar",
                    "stairs:slab_fired_bricks_mortar")
core.register_alias("stairs:stair_bricks_and_mortar",
                    "stairs:stair_fired_bricks_mortar")
core.register_alias("stairs:stair_inner_bricks_and_mortar",
                    "stairs:stair_inner_fired_bricks_mortar")
core.register_alias("stairs:stair_outer_bricks_and_mortar",
                    "stairs:stair_outer_fired_bricks_mortar")

--Changed in Exile 0.3.5c/0.2.8c
--Swapping illumination out for wielded_light
core.register_alias("illumination:light_faint",
                    "air")
core.register_alias("illumination:light_dim",
                    "air")
core.register_alias("illumination:light_mid",
                    "air")
core.register_alias("illumination:light_full",
                    "air")

--Changed in Exile 0.3.5/0.2.8
--standardizing uncooked/cooked/burned
core.register_alias("tech:anperla_tuber_peeled",
                    "tech:peeled_anperla")
core.register_alias("tech:anperla_tuber_cooked",
                    "tech:peeled_anperla_cooked")
core.register_alias("tech:maraka_cake_unbaked",
                    "tech:maraka_bread")
core.register_alias("tech:maraka_cake",
                    "tech:maraka_bread_cooked")
core.register_alias("tech:maraka_cake_burned",
                    "tech:maraka_bread_burned")

--Changed in Exile 0.3.1/0.2.4
core.register_alias("tech:peeled_anperal_tuber",
                    "tech:anperla_tuber_peeled")
core.register_alias("tech:cooked_anperal_tuber",
                    "tech:anperla_tuber_cooked")
core.register_alias("tech:mashed_anperal",
                    "tech:mashed_anperla")
core.register_alias("tech:mashed_anperal_cooked",
                    "tech:mashed_anperla_cooked")
core.register_alias("tech:mashed_anperal_burned",
                    "tech:mashed_anperla_burned")

core.register_alias("tech:clay_oil_lamp_empty",
                    "tech:clay_oil_lamp_unlit")

core.register_alias("tech:broken_pottery",
                    "tech:ruined_pottery_slab")

core.register_alias("tech:broken_pottery_block",
                    "tech:ruined_pottery")

--Changed in v4
core.register_alias("tech:paint_scratching",
                    "tech:stone_etcher")
--Changes to v4 during v4 dev
-- prior rzepicha root craftitems --> actual plant registration
core.register_alias_force("nodes_nature:rzepicha_root","nodes_nature:rzepicha_fruitless")
core.register_alias_force("nodes_nature:rzepicha_root_winter","nodes_nature:rzepicha_dead")
