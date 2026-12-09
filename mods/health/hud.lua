----------------------------------------------------------------------
--HUD
----------------------------------------------------------------------

local hud = {}
local hudupdateseconds = tonumber(core.settings:get("exile_hud_update"))
if not hudupdateseconds then
    if core.is_singleplayer()  then
        hudupdateseconds = 0.2
    else
        hudupdateseconds = 1
    end
end

-- global setting for whether to show stats
local mtshowstats = core.settings:get_bool("exile_hud_show_stats") == true
local mthudopacity = core.settings:get("exile_hud_icon_transparency") or 127
local mobile_hud_mode = core.settings:get("realism_hud_mode") or "minimal"

local hud_type = EXILE.hud_type

-- These are color values for the various status levels. They have to be modified
-- per-function below because textures expect one color format and text another.
-- This is a Luanti caveat.

-- In texture coloring we simply concat a #.
--              "#"..stat_color

-- In text coloring we concat an 0x and convert the resulting string to a number.
--              tostring("0x"..stat_color)

HEALTH.stat_color = {
    fine = "FFFFFF", -- white
    slight = "FDFF46", -- yellow
    problem = "FF8100", -- orange
    major = "DF0000", -- red
    extreme = "8008FF" -- purple
}
local stat_color = HEALTH.stat_color
-- how quick the HUD should blink
HEALTH.hud_blink_length = 0.5

local hud_vert_pos      = -128 -- all HUD icon vertical position
local hud_extra_y       = -16  -- pixel offset for hot/cold icons
local hud_text_y        = 32   -- optional text stat offset

local longbarpos = {
    [true] = { ["y"] = 0, ["x"] = 64 },
    [false] = { ["y"] = 80, ["x"] = 0}
}

local hud_health_x      = -300
local hud_hunger_x      = -300
local hud_thirst_x      = -64
local hud_energy_x      = 0
local hud_air_temp_x    = 64
local hud_oxygen_x      = 192
local hud_sick_x        = 300
local hud_body_temp_x   = 300

local icon_scale = {x = 1, y = 1}  -- all HUD icon image scale

wielded_hud = {}
wielded_hud.list = {}

function wielded_hud.register_hudwield(itemname, updatefunc, unwieldfunc)
    -- functions should accept (player, pname, playermeta)
    -- updatefunc should set up and/or update your hud elements
    -- unwieldfunc is called so you can clean up and delete hud elements
    wielded_hud.list[itemname] = { update = updatefunc,
                                   unwield = unwieldfunc }
end

local function tobool(str)
    if str == "true" then
        return true
    end
    return false
end

local function are_stats_visible(hud_data)
    return (( hud_data.showstats and hud_data.showstats == true ) or
        ( hud_data.showstats == nil and mtshowstats == true ) )
end

-- get time function for setting times
local function get_time(since)
    local ctime = core.get_server_uptime()
    ctime = math.floor(ctime * 10 + 0.5)/10 -- round first decimal point
    -- since parameter to determine how much time has passed since the provided timestamp
    if type(since) == "number" then
        ctime = ctime - since
    end
    return ctime
end

-- must be ALL string or number
local function concat_text(...)
    return table.concat({...},"")
end

local stdpos = { x = .5, y = 1}

local function make_image_hud(player, offset, text)
    return player:hud_add({ [hud_type] = "image", scale = icon_scale,
            offset = offset, position = stdpos, text = text })
end

local function make_text_hud(player, offset)
    return player:hud_add{ [hud_type] = "text", offset = offset,
        position = stdpos, text = "" }
end

local setup_hud = function(player)

    player:hud_set_flags({healthbar = false, breathbar = false})
    local playername = player:get_player_name()

    local hud_data = {}

    hud[playername] = hud_data

    local meta = player:get_meta()
    hud_data.show_stats = meta:get("exile_hud_show_stats")
    if hud_data.show_stats then -- string to bool, or leave it nil
        hud_data.show_stats = tobool(hud_data.show_stats)
    end

    local lb = tobool(meta:get_string("hud16")) -- nil -> default false

    hud_data.health = {
        image = make_image_hud(player,
            {x = hud_health_x - longbarpos[lb].x,
            y = hud_vert_pos + longbarpos[lb].y},
           "hud_health.png" ),
        text = make_text_hud(player,
            {x = hud_health_x - longbarpos[lb].x,
            y = hud_vert_pos + hud_text_y + longbarpos[lb].y} )
    }

    hud_data.hunger = {
        image = make_image_hud(player,
            {x = hud_hunger_x, y = hud_vert_pos},
            "hud_hunger.png" ),
        text = make_text_hud(player,
            {x = hud_hunger_x,
            y = hud_vert_pos + hud_text_y} )
    }

    hud_data.thirst = {
        image = make_image_hud(player,
            {x = hud_thirst_x, y = hud_vert_pos},
            "hud_thirst.png" ),
        text = make_text_hud(player,
            {x = hud_thirst_x,
            y = hud_vert_pos + hud_text_y} )
    }

    hud_data.energy = {
        image = make_image_hud(player,
            {x = hud_energy_x, y = hud_vert_pos},
            "hud_energy.png" ),
        text = make_text_hud(player,
            {x = hud_energy_x,
            y = hud_vert_pos + hud_text_y} )
    }

    hud_data.body_temp = {
        image = make_image_hud(player,
            {x = hud_body_temp_x, y = hud_vert_pos},
            "hud_body_temp.png" ),
        -- small little icon above our icon
        flare = make_image_hud(player,
            {x = hud_body_temp_x,
            y = hud_vert_pos + hud_extra_y},
            "hud_temp_normal.png" ),
        text = make_text_hud(player,
            {x = hud_body_temp_x,
            y = hud_vert_pos + hud_text_y} )
    }

    hud_data.oxygen = {
        image = make_image_hud(player,
            {x = hud_oxygen_x, y = hud_vert_pos},
            "hud_oxygen.png" ),
        text = make_text_hud(player,
            {x = hud_oxygen_x,
            y = hud_vert_pos + hud_text_y} )
    }

    hud_data.enviro_temp = {
        image = make_image_hud(player,
            {x = hud_air_temp_x, y = hud_vert_pos},
            "hud_air_temp.png" ),
        flare = make_image_hud(player,
            {x = hud_air_temp_x,
            y = hud_vert_pos + hud_extra_y},
            "hud_temp_normal.png" ),
        text = make_text_hud(player,
            {x = hud_air_temp_x,
            y = hud_vert_pos + hud_text_y} )
    }

    hud_data.effects = {
        image = make_image_hud(player,
            {x = hud_sick_x + longbarpos[lb].x,
            y = hud_vert_pos + longbarpos[lb].y},
            "hud_effects.png" ),
        text = make_text_hud(player,
            {x = hud_sick_x + longbarpos[lb].x,
            y = hud_vert_pos + hud_text_y + longbarpos[lb].y} )
    }
    HEALTH.show_hud_elements(player)
    -- Mobile-first mode keeps only the four survival signals requested by the
    -- player: health, hunger, thirst and body temperature.
    if mobile_hud_mode == "minimal" then
        HEALTH.hide_hud_elements(player, nil, {"oxygen", "effects", "enviro_temp"}, false)
    end
end

core.register_on_joinplayer(function(player) setup_hud(player) end)
core.register_on_leaveplayer(function(player)
        local pname = player:get_player_name()
        hud[pname] = nil
end)

-- makes icons "blink"
-- player's hud_data, hudtype (so name of hud according to stat_funcs)
local function blink(hud_data, htype)
    -- no blink table, so nothing currently blinking
    if not hud_data.blink then return "" end
    local data = hud_data.blink[htype]
    -- not in blink table or invalid table data
    if not data then return "" end
    -- update blink
    if not data.bool then
        return ""
    end
    return "^[multiply:#000000"
end

-- status indicator colors for use in stat display option

local function color(v)
    local stat_col = stat_color.fine
    if v <= 20 then
        stat_col = stat_color.extreme
    elseif v <= 40 then
        stat_col = stat_color.major
    elseif v <= 60 then
        stat_col = stat_color.problem
    elseif v <= 80 then
        stat_col = stat_color.slight
    end
    return stat_col
end

local function color_bodytemp(v)
    local stat_col = stat_color.fine
    local ttype = "hud_temp_normal"
    if v > 47 or v < 27 then
        stat_col = stat_color.extreme
        if v > 47 then ttype = "hud_temp_hot" end
        if v < 27 then ttype = "hud_temp_cold" end
    elseif v > 43 or v < 32 then
        stat_col = stat_color.major
        if v > 43 then ttype = "hud_temp_hot" end
        if v < 32 then ttype = "hud_temp_cold" end
    elseif v > 38 or v < 37 then
        stat_col = stat_color.problem
        if v > 38 then ttype = "hud_temp_hot" end
        if v < 37 then ttype = "hud_temp_cold" end
    end
    return stat_col, ttype
end

local function color_envirotemp(v, pname)
    --make sure matches actual values used!
    local comfort_low, comfort_high = HEALTH.get_comfortable_temps(pname)
    local stress_low = comfort_low - 10
    local stress_high = comfort_high + 10
    local danger_low = stress_low - 40
    local danger_high = stress_high +40
    local overlay

    local stat_col = stat_color.fine
    local ttype = "hud_temp_normal"

    if v > danger_high or v < danger_low then
        stat_col = stat_color.extreme
        if v > danger_high then ttype = "hud_temp_hot" end
        if v < danger_low then ttype = "hud_temp_cold" end
    elseif v > stress_high or v < stress_low then
        stat_col = stat_color.major
        if v > stress_high then ttype = "hud_temp_hot" end
        if v < stress_low then ttype = "hud_temp_cold" end
    elseif v > comfort_high or v < comfort_low then
        stat_col = stat_color.slight
        if v > comfort_high then ttype = "hud_temp_hot" end
        if v < comfort_low then ttype = "hud_temp_cold" end
    end
    if v < stress_low then
        overlay = "weather_hud_frost.png"
    end
    if v > stress_high then
        overlay = "weather_hud_heat.png"
    end

    return stat_col, ttype, overlay
end

-- player, hud_data, health type (e.g. health or hunger), color, opacity, text value
-- will do blink for you
local function health_hud_change(player, hud_data, htype, colorval, textval)
    local data = hud_data[htype]
    if not (data and data.image and data.text) then return end
    -- get opacity (hidden means opacity of 0)
    local opac = data.hidden and 0 or hud_data.opacity or mthudopacity
    -- tonumber opac for comparison
    opac = tonumber(opac) or 127
    -- get blink of temp if body_temp, otherwise assume htype
    local image = concat_text("hud_",htype,".png^[colorize:#",colorval,
      "^[opacity:",opac,blink(hud_data, htype) )
    player:hud_change(data.image, "text", image) -- update icon
    -- update numbered percentages if text is not hidden and stats visible
    local texthidden = data.hidden
    if not texthidden and are_stats_visible(hud_data) then
        player:hud_change(data.text, "number", tonumber(concat_text("0x", colorval)) )
        player:hud_change(data.text, "text", textval)
    -- otherwise hide
    else
        player:hud_change(data.text, "text", "")
    end
end

local function do_overlay(player, pname, _pos, overlay)
    local handle = player:hud_add({
            name = overlay,
            [hud_type] = "image",
            position = {x = 0.5, y = 0.5},
            alignment = {x = 0, y = 0},
            scale = { x = -100, y = -100},
            z_index = hud.z_index,
            text = overlay,
            offset = {x = 0, y = 0}
    })
    hud[pname].overlay = handle
end

local stat_funcs = {
    -- we don't use meta or v for health stat_func, but all stat_funcs are called with it provided
    health = function(player, hud_data)
        local data = hud_data.health
        if not data then return end -- no health hud data
        -- get value percentage (we don't accept as a function parameter)
        local v = player:get_hp()
        v = (v/20)*100
        local stat_col = color(v)
        local t = concat_text(v, " %")
        -- update health hud
        health_hud_change(player, hud_data, "health", stat_col, t)
    end,
    -- permit sending over the noted value
    energy = function(player, hud_data, state, v)
        -- get value percentage
        v = v or state:get_progress("energy")
        v = v/10 -- we can already derive a percentage (1000/10)
        local stat_col = color(v)
        local t = concat_text(v, " %")
        -- update energy hud
        health_hud_change(player, hud_data, "energy", stat_col, t)
    end,
    thirst = function(player, hud_data, state, v)
        -- get value percentage
        v = v or state:get_progress("thirst") -- (we're already a percentage, 100 out of 100)
        local t = concat_text(v, " %")
        local stat_col = color(v)
        -- update thirst hud
        health_hud_change(player, hud_data, "thirst", stat_col, t)
    end,
    hunger = function(player, hud_data, state, v)
        -- get value percentage
        v = v or state:get_progress("hunger")
        v = v/10 -- we can already derive a percentage (1000/10)
        local t = concat_text(v, " %")
        local stat_col = color(v)
        -- update hunger hud
        health_hud_change(player, hud_data, "hunger", stat_col, t)
    end,
    body_temp = function(player, hud_data, state, v)
        -- get data
        local data = hud_data.body_temp
        if not (data and data.image and data.flare and data.text) then return end
        -- get value
        v = v or state:get_progress("body_temp")
        local stat_col, ttype = color_bodytemp(v)
        local t = climate.get_temp_string(v, player:get_meta())
        -- get opacity (hidden means opacity of 0)
        local opac = data.hidden and 0 or hud_data.opacity or mthudopacity
        opac = type(opac) == "number" and opac or tonumber(opac) or 127
        -- update hud
        player:hud_change(data.image, "text", concat_text("hud_body_temp.png^[colorize:#", stat_col,
          "^[opacity:", opac, blink(hud_data, "body_temp") ) )
        -- don't colorize (cold/hot icon above icon)
        player:hud_change(data.flare, "text", concat_text(ttype, ".png^[opacity:", opac) )
        -- only update text if text isn't hidden and stats are visible
        local hudtext = data.text
        local hidden = data.hidden
        if not hidden and are_stats_visible(hud_data) then
            player:hud_change(hudtext, "number", tonumber(concat_text("0x", stat_col)) ) -- colorize
            player:hud_change(hudtext, "text", t)
        else
            player:hud_change(hudtext, "text", "")
        end
    end,
    oxygen = function(player, hud_data, _meta, v)
        -- get value percentage
        v = v or player:get_breath()
        v = v * 10  -- 10 is max (Luanti's default), 100%
        -- only update if < 100% or to hide it when 100% is reached
        local is_full = (v == 100)
        local data = hud_data.oxygen
        if not data then return end
        local hide = is_full and not data.switched_off
        if not is_full or hide then
            local t = concat_text(v, " %") or nil
            local stat_col = color(v)
            -- update oxygen hud
            -- overwrite data.hidden, to use health_hud_change()
            local reset_hidden = data.hidden
            data.switched_off = is_full or nil
            data.hidden = data.hidden or data.switched_off
            health_hud_change(player, hud_data, "oxygen", stat_col, t)
            data.hidden = reset_hidden
        end
    end,
    enviro_temp = function(player, hud_data, meta, v)
        -- get data
        local data = hud_data.enviro_temp
        if not (data and data.image and data.flare and data.text) then return end
        -- get position and check temp
        local pname = player:get_player_name()
        local player_pos = player:get_pos()
        player_pos.y = player_pos.y + 0.6 --adjust to body height
        v = v or math.floor(climate.get_point_temp(player_pos, true))

        -- get meta and temperature reading
        meta = type(meta) == "userdata" and meta or player:get_meta()
        local stat_col, ttype, overlay = color_envirotemp(v, pname)
        if overlay then
            if not hud_data.overlay then
                do_overlay(player, pname, player_pos, overlay)
            elseif player:hud_get(hud_data.overlay) and
                ( overlay ~= player:hud_get(hud_data.overlay).name ) then
                -- direct transition from one overlay to another
                player:hud_remove(hud_data.overlay)
                do_overlay(player, pname, player_pos, overlay)
            end
        elseif hud_data.overlay then -- remove overlay
            player:hud_remove(hud_data.overlay)
            hud_data.overlay = nil
        end
        local t = climate.get_temp_string(v, meta)
        -- get opacity (hidden means opacity of 0)
        local opac = data.hidden and 0 or hud_data.opacity or mthudopacity
        opac = type(opac) == "number" and opac or tonumber(opac) or 127
        player:hud_change(data.image, "text", concat_text("hud_air_temp.png^[colorize:#",stat_col,
          "^[opacity:",opac, blink(hud_data, "enviro_temp") ) )
        -- don't colorize (cold/hot icon above icon)
        player:hud_change(data.flare, "text", concat_text(ttype, ".png^[opacity:",opac) )
        -- only update text if not hidden and stats are visible
        if not data.hidden and are_stats_visible(hud_data) then
            player:hud_change(data.text, "number", tonumber(concat_text("0x",stat_col)) )
            player:hud_change(data.text, "text", t)
        else
            player:hud_change(data.text, "text", "")
        end
    end,
    effects = function(player, hud_data)
        -- calculate stat color
        local stat_col = stat_color.fine
        local v = player_api.get_warn_count(player)
        local t = concat_text("x", v)
        if v > 4 then
            stat_col = stat_color.extreme
        elseif v > 2 then
            stat_col = stat_color.major
        elseif v > 1 then
            stat_col = stat_color.problem
        elseif v > 0 then
            stat_col = stat_color.slight
        end
        -- update effects hud
        health_hud_change(player, hud_data, "effects", stat_col, t)
  end,
}

-- BLINKING AND OTHER BASIC FUNCTIONALITY
local function get_list(list)
    -- handle list mechanic
    list = type(list) == "string" and list:lower() or list
    list = type(list) == "string" and list ~= "all" and list:split(",") or list
    -- we want to hide ALL hud elements, so let's do that
    if list == "all" then
        list = {}
        for nm,_ in pairs(stat_funcs) do
            list[#list + 1] = nm
        end
    end
    return list
end

-- things can be named alternatively, supports legacy tags as well
local function get_list_tag(tag)
    return tag == "temp" and "body_temp" or tag == "sick" and "effects" or tag
end

function HEALTH.hide_hud_elements(player, _meta, list, hide)
    -- Takes a string of elements to hide, or "all", sets them hidden
    -- Needs either player or meta to apply changes to
    -- hide, if true, inverts this function to show elements
    if not core.is_player(player) then
        error("HEALTH.hide_hud_elements: tried to hide hud elements for non-existent (or inactive) player!")
    end
    local hud_data = hud[player:get_player_name()]
    if not hud_data then return end -- no hud data to speak of, return don't error
    -- get and check list
    list = get_list(list)
    if type(list) ~= "table" then
        error("HEALTH.hide_hud_elements: expected table or 'all' for list, got type '"..type(list).."'")
    end
    local st = player_api.get_state(player)
    -- now to check through that list
    for _,tag in pairs(list) do
        tag = get_list_tag(tag)
        -- check if we exist in hud_data and have a function, otherwise skip over
        local data = stat_funcs[tag] and hud_data[tag]
        if data then
            -- remove index with "or nil" if not hidden
            data.hidden = (true ~= hide) or nil
            -- call function for update
            stat_funcs[tag](player, hud_data, st)
        end
    end
end

function HEALTH.show_hud_elements(player, meta, list)
    HEALTH.hide_hud_elements(player, meta, list or "all", true)
end

function HEALTH.hud_update_settings(player_name, table)
    core.log("warning", "Call to deprecated function HEALTH.hud_update_settings")
    local hud_data = hud[player_name]
    for nm, val in pairs(table) do
        -- don't permit overriding hud data
        if not stat_funcs[nm] then
            hud_data[nm] = val
        end
    end
end

--[[Takes a string of elements or "all", sets them blinking
    * Needs either playername or player to apply changes to
    * `setblink` is the state: true/false/nil
]]
function HEALTH.blink_hud_elements(playername, list, setblink, player)
    -- Checking player/player name validity
    if type(playername) ~= "string" then
        if core.is_player(player) then
            playername = player:get_player_name()
        else
            error("HEALTH.blink_hud_elements: " ..
            "did not get string for 'playername' or name from player, got '"
            .. type(playername) .. "' as playername and '"
            .. tostring(player) .. "' as player")
        end
    end

    local hud_data = hud[playername]
    if not hud_data then return end -- no hud data to speak of, return don't error
    -- check for and if not specified, get player for meta
    if not core.is_player(player) then
        player = core.get_player_by_name(playername)
    end

    if not player then return end -- not online, why is there hud_data..?
    -- get and check list
    local st = player_api.get_state(player)
    list = get_list(list)
    if type(list) ~= "table" then
        error("HEALTH.blink_hud_elements: expected table or 'all' for list, got type '"..type(list).."'")
    end
    local blink_table = hud_data.blink
    -- set up blink table if doesn't exist and we wanna blink or otherwise return if no blink table
    if not blink_table then
        if setblink then
            blink_table = {}
            hud_data.blink = blink_table
        -- trying to stop blinking of currently no blinking occurring! just return
        else
            return
        end
    end
    -- get meta
    -- now to check through that list
    for _,tag in pairs(list) do
        tag = get_list_tag(tag)
        -- check if we exist in hud_data and have a function, otherwise skip over
        local data = stat_funcs[tag] and hud_data[tag]
        if data then
            -- add to blink table if setblink, otherwise remove from blink
            blink_table[tag] = setblink and {time = get_time(), bool = true} or nil
            -- call function for update
            stat_funcs[tag](player, hud_data, st)
        end
    end
    -- remove blink if empty
    if next(blink_table) == nil then
        hud_data.blink = nil
    end
end

-- update placement of hud icons when hud16 (longbar) is modified
-- value will be false or true
EXILE.register_on_player_setting_change(function(player, setting, value)
    local name = player:get_player_name()
    local st = player_api.get_state(player)
    local hud_data = hud[name]
    if not hud_data then return end
    if setting == "hud16" and (hud_data.health and hud_data.effects) then
        player:hud_change(hud_data.health.image, "offset",
                          {x = hud_health_x - longbarpos[value].x,
                           y = hud_vert_pos + longbarpos[value].y})
        player:hud_change(hud_data.health.text, "offset",
                          {x = hud_health_x - longbarpos[value].x,
                           y = hud_vert_pos + hud_text_y + longbarpos[value].y})
        player:hud_change(hud_data.effects.image, "offset",
                          {x = hud_body_temp_x + longbarpos[value].x,
                           y = hud_vert_pos + longbarpos[value].y})
        player:hud_change(hud_data.effects.text, "offset",
                          {x = hud_body_temp_x + longbarpos[value].x,
                           y = hud_vert_pos + hud_text_y + longbarpos[value].y})
    -- modifying opacity or show_stats
    elseif (setting == "hud_opacity" or setting == "hud_show_stats") then
        if setting == "hud_opacity" then
            hud_data.opacity = value
        else -- hud_show_stats then
            hud_data.showstats = value
        end
        -- iterate over each hud
        for nm,_ in pairs(hud_data) do
            -- if we have a function for it, call it!
            if stat_funcs[nm] then
                -- carry over value got from change
                -- 5th parameter "forcedupdate" for enviro_temp
                stat_funcs[nm](player, hud_data, st)
            end
        end
    -- update setting-based huds on tempscale change
    elseif setting == "tempscale" then
        stat_funcs.body_temp(player, hud_data, st)
        stat_funcs.enviro_temp(player, hud_data, st)
    end
end)

local function state_update(state, stname, _old_value)
    local hud_data = hud[state.playername]
    if not hud_data then return end
    local player = core.get_player_by_name(state.playername)
    stat_funcs[stname](player, hud_data, state, state:get_progress(stname))
end
player_api.insert_state_callback("body_temp", "on_progress", state_update)
player_api.insert_state_callback("energy", "on_progress", state_update)
player_api.insert_state_callback("hunger", "on_progress", state_update)
player_api.insert_state_callback("thirst", "on_progress", state_update)


local timer = 0

core.register_globalstep(function(dtime)
        timer = timer + dtime
        if timer > hudupdateseconds then
            for _, player in ipairs(core.get_connected_players()) do

                local name = player:get_player_name()

                local hud_data = hud[name]
                if not hud_data then
                    return
                end
                -- check blink to see if we should update huds for blinking
                if hud_data.blink then
                    -- declare meta to reuse
                    local st = player_api.get_state(player)
                    for nm,data in pairs(hud_data.blink) do
                        if stat_funcs[nm] and type(data) == "table" and data.time then
                            -- switch it up if time to switch
                            if get_time(data.time) > HEALTH.hud_blink_length then
                                data.bool = data.bool ~= true -- true becomes false, false becomes true
                                data.time = get_time()
                                -- player, hud_data, meta, value (set as nil), true for forceupdate
                                stat_funcs[nm](player, hud_data, st)
                            end
                        end
                    end
                -- otherwise update health and enviro_temp normally
                else
                    stat_funcs["health"](player, hud_data)
                    stat_funcs["oxygen"](player, hud_data)
                    stat_funcs["enviro_temp"](player, hud_data)
                    stat_funcs["effects"](player, hud_data)
                end
                local wi = player:get_wielded_item():get_name()
                if hud_data.wh ~= wi then -- changed, remove it
                    if wielded_hud.list[hud_data.wh] then
                        wielded_hud.list[hud_data.wh].unwield(player, name)
                    end
                    hud_data.wh = nil
                end
                if wielded_hud.list[wi] then
                    hud_data.wh = wi
                    wielded_hud.list[wi].update(player, name)
                end
            end
            timer = 0
            return nil
        end
end)
