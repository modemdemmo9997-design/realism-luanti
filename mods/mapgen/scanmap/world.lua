--mapgen/scanmap/world.lua

-- This reads world.mt and tells us what sql backend is in use for the map

local mapscan = ...

local wpath = core.get_worldpath()
local file = io.open(wpath.."/world.mt", "r")

while file do
    local line = file:read()
    if not line then break end
    if string.match(line, "^backend") then
        mapscan.needed_db = string.gsub(line, "backend = ", "")
    end
    if string.match(line, "pgsql_connection") then
        mapscan.pgsql_string =  string.gsub(line, "pgsql_connection = ", "")
    end
end
if file then file:close() end
