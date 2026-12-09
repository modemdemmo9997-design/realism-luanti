-- .luacheckrc for 'volcano'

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
        "nodes_nature",

        -- optional dependencies in mod.conf
        "mapchunk_shepherd"
    },

    globals = {"volcano"}
}
