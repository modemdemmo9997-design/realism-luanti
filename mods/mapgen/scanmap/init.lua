--mapgen/scanmap/init.lua

-- This checks for old maps and upgrades them to use the new shepherd,
--  [[ and detects if the shepherd data is lost or damaged in some way, and]]
--  prompts to rescan the map

-- #TODO: fix the shepherd to report lost or damaged data correctly?
--   Nothing would return "legacy_or_corrupt" when asked

local mapscan = {} -- create a local namespace, not accessible from outside
mapscan.insecenv = ... -- and tuck the insecure environment away in it
mapscan.storage = core.get_mod_storage()
mapscan.path = deco.path .. "/scanmap"

-- Do we need to do any of this?
if deco.map_version == "v4" then return end -- Map already current, nevermind

local backend = mapscan.storage:get("exile_do_mapscan") -- A scan was set up?
if backend == "completed" then return end -- And it finished, so quit

-- OK, a scan is needed! First we need a backend to read the map file

-- So, find out what kind of database it's stored in, by reading world.mt
loadfile(mapscan.path.."/world.lua")(mapscan)

-- And load any appropriate backends
loadfile(mapscan.path.."/sql_reader.lua")(mapscan)
if not mapscan.iterator then
    core.log("action", "Map scan: Unable to find an sql database reader")
end

-- Setup formspecs and notifications, with a friendly user interface to ask the
--  server operator what to do about old maps:
loadfile(mapscan.path.."/dialogs.lua")(mapscan)

-- then we need the interface to the shepherd
loadfile(mapscan.path.."/labels.lua")(mapscan) -- This is where the scans happen
loadfile(mapscan.path.."/commands.lua")(mapscan) -- And debug mode commands here


-- Are we set to do the scan right now?
if backend then -- Not "completed," so it's our chosen backend, engage it
     loadfile(mapscan.path.."/run.lua")(mapscan, backend)
     backend = mapscan.storage:get("exile_do_mapscan")
     if backend == "completed" or backend == "lbm" then
         return -- Finished, backend is now set to "completed" on future runs
     end
end
if not mapscan.readied_formspec then
    -- We're not scanning now, so we need to notify the server admin/player
    mapscan.readied_formspec = "notice" -- so he can pick a scan method
end
