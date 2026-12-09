-- .luacheckrc for 'backpacks'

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
        "EXILE",

        -- Also used:
        "storage"
    },
    globals = {"backpacks"}
}
