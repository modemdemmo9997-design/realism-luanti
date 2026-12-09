-- .luacheckrc for 'ncrafting'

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
        "EXILE", "climate", "sfinv",

        -- runtime dependencies
        "HEALTH", "liquid_store"
    },

    globals = { "ncrafting" }
}
