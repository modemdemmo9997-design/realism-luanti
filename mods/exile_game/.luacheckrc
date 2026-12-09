-- .luacheckrc for 'exile_game'

-- special exceptions
-- (keep exceptions in sync with config in base path!)
local exceptions = {}
-- overrides.lua explicitly overrides core functions
exceptions["overrides.lua"] = {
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


-- config shared with config in Exile's base path
return {
    unused_args = false,

    -- Read only, writing to them generates a warning
    read_globals = {
        -- for all game as in main .luacheckrc"
        "core", "minetest",
        "dump", "dump2", "table",
        "vector", "nodeupdate",
        "VoxelManip", "VoxelArea",
        "PseudoRandom", "ItemStack",
        "intllib", "string.split",

        -- dependencies in mod.conf
        "sfinv", "wielded_light",

        -- mandatory, runtime dependencies
        "ncrafting", "HEALTH", "climate", "player_api",

        -- optional runtime dependencies
        "creative",

        -- debugging dependencies
        "crafting"
    },

    globals = {
        "EXILE", "zone", "stats",
        "storage", "triggers",

        -- compatibility
        "minimal",

        -- debugging dependencies
        "__DEBUG__"
    },

    exclude_files = {".luacheckrc"},

    -- The following exceptions only have effect, when luacheck is run in the
    -- path of this config file:
    files = exceptions
}
