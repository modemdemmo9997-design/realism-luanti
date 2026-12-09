-- .luacheckrc for 'crafting'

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
        "EXILE", "sfinv",

        -- optional dependencies in mod.conf
        "awards",

        -- Runtime globals
        "storage", "player_api",

        -- Testing
        "describe",
        "assert",
    },

    globals = {"crafting"}
}
