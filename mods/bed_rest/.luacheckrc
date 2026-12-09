-- .luacheckrc for 'bed_rest'

-- special exceptions
-- (keep exceptions in sync with config in base path!)
local exceptions = {}
-- allow extra long lines in break_taker.lua for the quotes
exceptions["break_taker.lua"] = {
        max_line_length = false
    }


-- config shared with config in Exile's base path
return {
    unused_args = false,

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
        "player_api", "player_monoids", "EXILE"
    },

    globals = {"bed_rest"},

    -- The following exceptions only have effect, when luacheck is run in the
    -- path of this config file:
    files = exceptions
}
