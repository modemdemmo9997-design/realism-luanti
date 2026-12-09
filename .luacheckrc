ignore = {"581"}

read_globals = { -- Read only, writing to them generates a warning
    "DIR_DELIM",
	"core",
    "dump", "dump2", "table",
    "vector", "nodeupdate",
    "VoxelManip", "VoxelArea",
    "PseudoRandom", "ItemStack",
    "intllib", "events_api", "string.split",
    "math.round", "PcgRandom",
}

-- files / paths ignored by default
exclude_files = {
    ".luacheckrc",
    "utilities",
    "mods/crafting/tests",
    "mods/mobkit/behaviors2override.lua",

    -- external mods, whilch are often installed or developed alongside Exile
    "mods/beerchat",
    "mods/exile_meals",
    "mods/exile_snow",
    "mods/hypertrace",
    "mods/mapchunk_shepherd",
    "mods/naturalslopeslib",
    "mods/poschangelib",
    "mods/tph_eating",
    "mods/vis_harm_1nd",
    "mods/worldedit"
}

-- include options for each mod
files["mods/animals"] = dofile("mods/animals/.luacheckrc")
files["mods/artifacts"] = dofile("mods/artifacts/.luacheckrc")
files["mods/backpacks"] = dofile("mods/backpacks/.luacheckrc")
files["mods/bed_rest"] = dofile("mods/bed_rest/.luacheckrc")
files["mods/bones"] = dofile("mods/bones/.luacheckrc")
files["mods/canoe"] = dofile("mods/canoe/.luacheckrc")
files["mods/climate"] = dofile("mods/climate/.luacheckrc")
files["mods/crafting"] = dofile("mods/crafting/.luacheckrc")
files["mods/creative"] = dofile("mods/creative/.luacheckrc")
files["mods/doors"] = dofile("mods/doors/.luacheckrc")
files["mods/exile_env_sounds"] = dofile("mods/exile_env_sounds/.luacheckrc")
files["mods/exile_game"] = dofile("mods/exile_game/.luacheckrc")
files["mods/grafitti"] = dofile("mods/grafitti/.luacheckrc")
files["mods/health"] = dofile("mods/health/.luacheckrc")
files["mods/inferno"] = dofile("mods/inferno/.luacheckrc")
files["mods/lightning"] = dofile("mods/lightning/.luacheckrc")
files["mods/liquid_store"] = dofile("mods/liquid_store/.luacheckrc")
files["mods/lore"] = dofile("mods/lore/.luacheckrc")
files["mods/mapgen"] = dofile("mods/mapgen/.luacheckrc")
files["mods/megamorph"] = dofile("mods/megamorph/.luacheckrc")
files["mods/mobkit"] = dofile("mods/mobkit/.luacheckrc")
files["mods/ncrafting"] = dofile("mods/ncrafting/.luacheckrc")
files["mods/nodes_nature"] = dofile("mods/nodes_nature/.luacheckrc")
files["mods/player_api"] = dofile("mods/player_api/.luacheckrc")
files["mods/player_monoids"] = dofile("mods/player_monoids/.luacheckrc")
files["mods/realism_mobile"] = {
    read_globals = {"core"}
}
files["mods/rings"] = dofile("mods/rings/.luacheckrc")
files["mods/ropes"] = dofile("mods/ropes/.luacheckrc")
files["mods/sfinv"] = dofile("mods/sfinv/.luacheckrc")
files["mods/spawnex"] = dofile("mods/spawnex/.luacheckrc")
files["mods/spears"] = dofile("mods/spears/.luacheckrc")
files["mods/stairs"] = dofile("mods/stairs/.luacheckrc")
files["mods/tech"] = dofile("mods/tech/.luacheckrc")
files["mods/tgcr"] = dofile("mods/tgcr/.luacheckrc")
files["mods/tutorial_exile"] = dofile("mods/tutorial_exile/.luacheckrc")
files["mods/volcano"] = dofile("mods/volcano/.luacheckrc")
files["mods/wielded_light"] = dofile("mods/wielded_light/.luacheckrc")


-- special exceptions for specific files:
-- The following config options extend the arrays `globals` and/or
-- `read_globals` for specific files, while other options override
-- those given above.
-- When running luacheck from a mods' directory, the same exceptions have
-- to be added to the mod's config file (with the path's adapted).

-- mods/creative/init.lua explicitly overrides a core functions
files["mods/creative/init.lua"] = {
        globals = {
            core = {
                read_only = true,
                other_fields = true,
                -- exceptions from being read_only
                fields = {
                    handle_node_drops = {read_only = false}
                }
            }
        }
    }

-- mods/exile_game/overrides.lua explicitly overrides minetest functions
files["mods/exile_game/overrides.lua"] = {
        globals = {
            core = {
                read_only = true,
                other_fields = true,
                -- exceptions from being read_only
                fields = {
                    item_place = {read_only = false},
                    is_protected = {read_only = false},
                    node_dig = {read_only = false},
                    check_single_for_falling = {read_only = false}
                }
            }
        }
    }

-- allow extra long lines in plans.lua
files["mods/megamorph/plans.lua"] = {
        max_line_length = false
    }

-- allow extra long lines in break_taker.lua for the quotes
files["mods/bed_rest/break_taker.lua"] = {
        max_line_length = false
    }
