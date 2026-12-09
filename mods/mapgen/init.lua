-- Load files
local path = core.get_modpath("exile_mapgen")


-- Globals
deco = {}
deco.path = path

deco.map_version = dofile(path.."/map_version.lua")

core.set_mapgen_setting(
    "mg_flags",
    "caves, nodungeons, light, decorations, biomes",
    true)
core.set_mapgen_setting(
    "mgvalleys_spflags",
    "altitude_chill, humid_rivers, vary_river_depth, altitude_dry",
    true)

--
-- Aliases for map generators
--

-- ESSENTIAL node aliases
-- Basic nodes

core.register_alias("mapgen_stone", "nodes_nature:conglomerate")
core.register_alias("mapgen_water_source", "nodes_nature:salt_water_source")
core.register_alias("mapgen_river_water_source",
                    "nodes_nature:freshwater_source")

function deco.find_schematic(object)
    return path.."/schematics/"..object..".mts"
end

dofile(path.."/biomes.lua")
dofile(path.."/ores.lua")
dofile(path.."/deco.lua")

-- Mapchunk shepherd scan, for v3/v4beta map migration
local insecenv = core.request_insecure_environment()
loadfile(path.."/scanmap/init.lua")(insecenv)

---------------------------------------------

--[[

    core.register_alias("mapgen_dirt", "nodes_nature:silt")
    core.register_alias("mapgen_dirt_with_grass", "nodes_nature:grassland_soil")
    core.register_alias("mapgen_sand", "nodes_nature:sand")

    core.register_alias("mapgen_water_source", "nodes_nature:salt_water_source")
    --core.register_alias("mapgen_river_water_source", "nodes_nature:freshwater_source")
    core.register_alias("mapgen_river_water_source", "air")


    core.register_alias("mapgen_lava_source", "nodes_nature:lava_source")
    core.register_alias("mapgen_gravel", "nodes_nature:gravel")
    core.register_alias("mapgen_desert_stone", "nodes_nature:siltstone")
    core.register_alias("mapgen_desert_sand", "nodes_nature:sand")
    core.register_alias("mapgen_dirt_with_snow", "nodes_nature:highland_soil")
    core.register_alias("mapgen_snowblock", "nodes_nature:snow_block")
    core.register_alias("mapgen_snow", "nodes_nature:snow")
    core.register_alias("mapgen_ice", "nodes_nature:ice")
    core.register_alias("mapgen_sandstone", "nodes_nature:sandstone")



    -- Flora

    core.register_alias("mapgen_tree", "nodes_nature:tangkal_tree")
    core.register_alias("mapgen_leaves", "nodes_nature:tangkal_leaves")
    core.register_alias("mapgen_apple", "nodes_nature:tangkal_fruit")
    core.register_alias("mapgen_jungletree", "nodes_nature:tangkal_tree")
    core.register_alias("mapgen_jungleleaves", "nodes_nature:tangkal_leaves")
    core.register_alias("mapgen_junglegrass", "nodes_nature:damo")
    core.register_alias("mapgen_pine_tree", "nodes_nature:tangkal_tree")
    core.register_alias("mapgen_pine_needles", "nodes_nature:tangkal_leaves")

    -- Dungeons


    core.register_alias("mapgen_cobble", "nodes_nature:limestone_brick")
    core.register_alias("mapgen_stair_cobble", "stairs:stair_limestone_block")

    core.register_alias("mapgen_mossycobble", "nodes_nature:limestone_brick")
    core.register_alias("mapgen_stair_desert_stone", "stairs:stair_limestone_block")
    core.register_alias("mapgen_sandstonebrick", "nodes_nature:limestone_brick")
    core.register_alias("mapgen_stair_sandstone_block", "stairs:stair_limestone_block")
]]
