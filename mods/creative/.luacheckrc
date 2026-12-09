-- .luacheckrc for 'creative'

-- special exceptions
-- (keep exceptions in sync with config in base path!)
local exceptions = {}
-- init.lua explicitly overrides a core functions
exceptions["init.lua"] = {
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


-- config shared with config in Exile's base path
return {
    read_globals = { -- Read only, writing to them generates a warning
        "DIR_DELIM",
        "core",
        "dump", "dump2", "table",
        "vector", "nodeupdate",
        "VoxelManip", "VoxelArea",
        "PseudoRandom", "ItemStack",
        "intllib", "string.split",
        "math.round",

        -- dependencies in mod.conf
        "EXILE", "sfinv", "storage",

        -- runtime globals
        "HEALTH", "crafting",
    },

    globals = {"creative"},

    -- The following exceptions only have effect, when luacheck is run in the
    -- path of this config file:
    files = exceptions
}
