-- .luacheckrc for 'megamorph'

-- special exceptions
-- (keep exceptions in sync with config in base path!)
local exceptions = {}
-- allow extra long lines in plans.lua
exceptions["plans.lua"] = {
        max_line_length = false
    }


-- config shared with config in Exile's base path
return {
    ignore = {"581"},

    read_globals = { -- Read only, writing to them generates a warning
        "DIR_DELIM",
        "core",
        "dump", "dump2", "table",
        "vector", "nodeupdate",
        "VoxelManip", "VoxelArea",
        "PseudoRandom", "ItemStack",
        "intllib", "string.split",
        "math.round", "PcgRandom",

        -- dependencies in mod.conf
        "nodes_nature", "tech", "artifacts"
    },

    globals = {
        "megamorph",
        "Geomorph"
    },

    -- The following exceptions only have effect, when luacheck is run in the
    -- path of this config file:
    files = exceptions
}
