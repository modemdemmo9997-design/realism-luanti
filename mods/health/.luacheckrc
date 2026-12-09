-- .luacheckrc for 'health'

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
        "sfinv", "player_monoids", "climate", "bed_rest", "ncrafting", "EXILE",

        -- runtime dependencies
        "player_api",

        -- debugging dependencies
        "__DEBUG__"
    },

    globals = {"HEALTH", "wielded_hud"}
}
