local wp = core.get_worldpath()

local f = io.open(wp.."/env_meta.txt", "r")
local map_is_new = ( f == nil )
if f then f:close() end

local old_v4_map = core.get_mapgen_setting("use_exile_v4_biomes")
local storage = core.get_mod_storage()
local current_version = storage:get("exile_map_version")

if current_version == nil then
    if map_is_new then
        current_version = "v4"
    elseif old_v4_map == "true" then
        current_version = "v4beta"
    elseif old_v4_map == "false" or old_v4_map == nil then
        current_version = "v3"
    end
    storage:set_string("exile_map_version", current_version)
    core.log("action","--------------------------------------------------")
    core.log("action","MAPGEN: Exile_map_version detected as "..current_version)
    core.log("action","--------------------------------------------------")
end

return current_version

