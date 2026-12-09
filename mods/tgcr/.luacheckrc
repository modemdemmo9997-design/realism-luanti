-- .luacheckrc for 'tgcr'

return {
    read_globals = { -- Read only, writing to them generates a warning
        "DIR_DELIM",
        "minetest", "core",
        "dump", "dump2", "table",
        "vector", "nodeupdate",
        "VoxelManip", "VoxelArea",
        "PseudoRandom", "ItemStack",
        "intllib", "string.split",
        "math.round",

            -- optional dependencies in mod.conf
            "naturalslopeslib"
    },

    globals = {"tgcr"}
}
