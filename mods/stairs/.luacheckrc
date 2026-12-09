-- .luacheckrc for 'stairs'

return {
    -- Read only, writing to them generates a warning
    read_globals = {
        -- for all game as in main .luacheckrc
        "DIR_DELIM",
        "core",
        "dump", "dump2", "table",
        "vector", "nodeupdate",
        "VoxelManip", "VoxelArea",
        "PseudoRandom", "ItemStack",
        "intllib", "string.split",
        "math.round", "PcgRandom",

        -- mods, mandatory dependencies for this mod
        "EXILE", "crafting"
    },

    globals = {
        "stairs"
    }
}
