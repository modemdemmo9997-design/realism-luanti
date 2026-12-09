local mapscan, backend = ...
mapscan.set_backend(backend) -- in case we've selected other than default

local selected = mapscan.get_backend() -- Check if it loaded successfully
if backend == "legacy" then return end
if not selected or selected ~= backend then
    core.log("error", "MAP SCAN: Unable to load selected backend " .. backend)
    return
end

if mapscan.storage:contains("interrupted") then -- We crashed or something
    mapscan.readied_formspec = "failed" -- So alert the admin and
    mapscan.storage:set_string("interrupted", "") -- don't stop the next try
    return
end
mapscan.storage:set_string("interrupted", "true") -- set it and start

local border = "------------------------------------------------------------"

if backend == "lbm" then
    mapscan.storage:set_string("interrupted", "")
    core.log("warning", border)
    core.log("warning", "MAP SCAN: Using LBM fallback.")
    core.log("warning", "Caution: This may be unreliable.")
    core.log("warning", border)
    dofile(mapscan.path.."/lbm.lua")
    local ver = tonumber(mapscan.storage:get("exile_mapscan_legacy"))
    if not ver or ver > 28 then return end
    -- This is a 5.4.x or earlier map, notify the player we can't scan yet
    if not mapscan.storage:contains("exile_mapscan_lbm_notice") then
        mapscan.storage:set_string("exile_mapscan_lbm_notice", "true")
        mapscan.readied_formspec = "legacy"
    end
    mapscan.lbm_running = true
    return
end

core.log("warning",border)
core.log("warning","MAP SCAN: Beginning full scan of map with backend " ..
         backend)
core.log("warning","This may take several minutes for a large map!")
mapscan.start = core.get_us_time()

mapscan.perform_scan()

mapscan.total_time =
    math.floor((core.get_us_time() - mapscan.start) / 100000 ) / 10

mapscan.storage:set_string("interrupted", "") -- we finished

core.log("warning","MAP SCAN: Scanned "..tostring(mapscan.total_rows)..
         " map blocks in: " ..tostring(mapscan.total_time).." seconds" )
core.log("warning",border)
mapscan.storage:set_string("exile_do_mapscan", "completed")

mapscan.readied_formspec = "finished"
