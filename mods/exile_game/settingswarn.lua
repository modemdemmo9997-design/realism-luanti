--settingswarn.lua

--Checks configuration and sends a warning if unsupported values are set

local timespeed = core.settings:get("time_speed")
if timespeed and ( timespeed ~= "60" and
                   timespeed ~= "72" and
                   timespeed ~= "96") then
    core.log("warning", "time_speed should be set to 60, 72, or "..
             "96 for intended balance")
end
if core.get_mapgen_setting("mg_name") ~= "valleys" and
    core.get_mapgen_setting("mg_name") ~= "carpathian" then
    core.log("error", "Mapgens other than valleys or carpathian "..
             "are unsupported and can break the game!")
end

local mttempscale = core.settings:get('exile_temp_scale') or "Celsius"
local tempindex = { ["Celsius"] = 1, ["Fahrenheit"] = 2, ["Kelvin"] = 3 }
if not tempindex[mttempscale] then
    core.log("error", "WARNING: exile_temp_scale is set to an "..
             "invalid value: "..mttempscale.."\n"..
             "Valid values are Celsius, Fahrenheit, or Kelvin. "..
             "Using Celsius")
end
