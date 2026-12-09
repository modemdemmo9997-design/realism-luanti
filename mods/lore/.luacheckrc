-- .luacheckrc for 'lore'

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
        "math.round",

        -- dependencies in mod.conf
        "nodes_nature", "player_api", "EXILE", "HEALTH", "sfinv",

        -- optional dependencies in mod.conf
        "rspawn", "tutorial",

        -- runtime dependencies
        "region", "climate",

        -- debugging dependencies
        "__DEBUG__"
    },

    globals = {"lore"}
}
