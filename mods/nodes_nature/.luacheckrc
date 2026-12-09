-- .luacheckrc for 'nodes_nature'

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
        "EXILE", "stairs", "crafting", "climate", "naturalslopeslib",
        "HEALTH", "wielded_light", "tgcr", "mapchunk_shepherd", "ncrafting",

        -- runtime dependencies
        "player_api",
    },

    globals = {"nodes_nature"}
}
