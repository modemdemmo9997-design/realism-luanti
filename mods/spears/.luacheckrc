-- .luacheckrc for 'spears'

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
        "EXILE", "tech", "crafting"
    },
    globals = {
        "SPEARS_THROW_SPEED",
        "SPEARS_V_ZERO",
        "SPEARS_DRAG_COEFF",
        "SPEARS_NODE_UNKNOWN",
        "SPEARS_NODE_THROUGH",
        "SPEARS_NODE_STICKY",
        "SPEARS_NODE_CRACKY",
        "SPEARS_NODE_CRACKY_LIMIT",
        "spears_throw",
        "spears_set_entity",
        "spears_register_spear"
    }
}
