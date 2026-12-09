-- .luacheckrc for 'tech'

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

        -- mods, mandatory dependencies for this mod
        "EXILE", "nodes_nature", "stairs", "crafting", "climate",
        "liquid_store", "backpacks", "doors", "ncrafting", "HEALTH",
        "sfinv", "bed_rest", "player_api", "tgcr", "grafitti",
        "inferno",

        -- other mandatory startup dependencies
        "storage",  -- see exile_game/storage_api.lua

        -- optional dependencies
        "ucsigns"
    },


    globals = {
        "tech", "lightsource", "lightsource_description", "lever"
    }
}
