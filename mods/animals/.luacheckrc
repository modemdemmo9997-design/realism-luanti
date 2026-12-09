-- .luacheckrc for 'animals'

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
        "EXILE", "mobkit", "nodes_nature", "HEALTH", "climate",

        -- other mandatory dependencies
        "stats", -- exile_game

        -- optional dependencies
        "VH1"
    },

    globals = {"animals"}
}
