--tutorial_exile
--
--If enabled, will be called by lore/login.lua, and ask new players if they
-- would like help learning the game. Clicking yes will generate a tutorial
-- zone above y = 9000, which will walk them through the basics of shelter,
-- fire, food, water, and crafting.

local settings = core.settings
local disable_tutorial = settings:get_bool("exile_notutorialprompt",false)
-- #TODO: Set this to true in minetest.conf if the tutorial is completed in
--        singleplayer?



local S = core.get_translator("tutorial_exile")
tutorial = {}

tutorial.enable_tutorial = not disable_tutorial

local mstore = core.get_mod_storage() ;  tutorial.mstore = mstore

local modpath = core.get_modpath("tutorial_exile")
dofile(modpath..'/nodes.lua')
dofile(modpath..'/overrides.lua')
dofile(modpath..'/entities.lua')

local stage = dofile(modpath..'/stage.lua')
local worldpath=core.get_worldpath()

--------------------------------------------------------------------------------
-- Start/quit from tutorial

local pstore = {} -- name = true if we have a player character in storage

local quit_list = {}
function tutorial.register_on_quit(func)
    table.insert(quit_list, func)
end
local function do_quit_functions(player)
    for i = 1, #quit_list do
        quit_list[i](player)
    end
end

-- Freeze time when in the tutorial
--  Singleplayer only, would need to track tutorial users for multiplayer
local original_speed
local function store_time_speed()
    if not original_speed then
        original_speed = settings:get("time_speed") or 72
        mstore:set_string("original_time_speed", original_speed)
    end
end
local function enable_time_freeze()
    return core.is_singleplayer()
end
local function freeze_time()
    if not enable_time_freeze() then return end
    -- This won't update original_speed if the player changed their time_speed
    --  since we first saved it, but it ensures we don't overwrite it in the
    --  case of a crash and restart with the modified time_speed
    if not original_speed or not mstore:contains("original_time_speed") then
        store_time_speed()
    end
    settings:set("time_speed", 0)
end
local function thaw_time()
    if original_speed or mstore:contains("original_time_speed") then
        settings:set("time_speed", original_speed
                     or mstore:get("original_time_speed")
                     or 72 )
    end
end
local function end_time_freeze()
    thaw_time()
    mstore:set_string("original_time_speed", "")
    original_speed = nil
end

core.register_on_joinplayer(function(player)
        if player:get_meta():get_string("playtime_suspended") == "y" then
            freeze_time()
        else -- in case he logged out in the tutorial and switched to multi
            thaw_time()
        end
end)
core.register_on_shutdown(thaw_time)


local welcome = S("Welcome to Exile!")
local intro = S(
    "Exile is an original game with unique mechanics\n"..
    "that may be unfamiliar to players of other voxel\n"..
    "games. It may be difficult to learn."
)
local ask = S(
    "Would you like to enter a tutorial mode\n"..
    "to learn how to play the game?"
)

local confirmspec = "formspec_version[6]"..
    "size[8,7]"..
    "textarea[0.4,0.5;8,5;;;"..
    --"hypertext[0.375,0.5;8,5;tut_dialog;"..
    welcome.."\n\n"..intro.."\n\n"..ask.."]"..
    "button_exit[2,5.5;1,0.5;take_tut;Yes]"..
    "button_exit[5,5.5;1,0.5;refuse_tut;No]"

function tutorial.init(player)
    if disable_tutorial == true then
        do_quit_functions(player)
        return
    end
    local name = player:get_player_name()
    if pstore[name] then  -- Is the player already in?
        return
    end
    core.show_formspec(name, "tutorial_exile:confirm", confirmspec)
end

-- save player's state before entering the tutorial
local function store_player(player)
    local name = player:get_player_name()
    pstore[name] = true
    local ps = player_api.get_player_complete(player, true)

    player:get_meta():set_string("playtime_suspended", "y")
    region.disable_spawnex(name)
    freeze_time()
    player_api.set_invisible(player, false)
    player:override_day_night_ratio(1)

    mstore:set_string(name, core.serialize(ps))
end

local function restore_player(player)
    local name = player:get_player_name()

    HEALTH.show_hud_elements(player, nil, "all")
    player_api.set_invisible(player, false)
    climate.set_weather_override(player:get_player_name(), nil, "")
    local meta = player:get_meta()

    local function close_out()
        meta:set_string("playtime_suspended", "")
        region.enable_spawnex(name)
        mstore:set_string(name, "")
        end_time_freeze()
        player:override_day_night_ratio(nil)
    end

    if not pstore[name] then
        if player:get_pos().y > 9000 then
            close_out()
            -- Stuck in tutorial, probably due to a crash?
            -- Give 'em a letter and boot 'em out
            lore.give_letter(player)
            region.spawn(player)
        end
        return
    end
    player_api.set_player_complete(player,
                                   core.deserialize(mstore:get_string(name)))

    close_out()
    pstore[name] = nil
end

local function read_player_store(name)
        local readps = mstore:get_string(name)
        if readps ~= "" and core.deserialize(readps) then
            pstore[name] = true
        else pstore[name] = nil end
end


core.register_on_joinplayer(function(player)
        local name = player:get_player_name()
        local meta = player:get_meta()
        if meta:get_string("playtime_suspended") ~= "y"  then
            return -- Not in the tutorial, don't bother
        end
        read_player_store(name)
        if pstore[name] then
            player:override_day_night_ratio(1)
            stage.open(player) -- restart current stage
        end
    end)

-- Tutorial's closed, call the next login function if any
local function after_tutorial(player)
    do_quit_functions(player)
    local name = player:get_player_name()
    pstore[name] = nil
end
core.register_on_player_receive_fields(function(player, formname, fields)
        if not core.is_player(player) then return end -- logged out?
        if formname == "tutorial_exile:confirm" then
            if not fields.take_tut then -- pressed refuse, or closed the form
                after_tutorial(player)
                return
            end
            store_player(player)
            stage.open(player)
        end
end)

-- Shut down tutorial, delete regions, possibly rewrite starting area
function tutorial.exit(player)
    stage.shutdown(player)
    triggers.clear_used_triggers(player:get_player_name())
    restore_player(player)
    after_tutorial(player)
end


core.register_chatcommand(
    "tutorial",{
        description = "Start the tutorial",
        func = function(name, _param)
            if pstore[name] then
                return false, "You appear to be in the tutorial already."
            end
            local tmp = disable_tutorial
            disable_tutorial = false
            core.chat_send_player(name, S("Starting tutorial"))
            tutorial.init(core.get_player_by_name(name), nil)
            disable_tutorial = tmp
        end
})
core.register_chatcommand(
    "quit_tutorial",{
        description = "Exit the tutorial",
        func = function(name, _param)
            core.chat_send_player(name, S("Stopping tutorial"))
            tutorial.exit(core.get_player_by_name(name))
        end
})

if not __DEBUG__ then return end

--------------------------------------------------------------------------------
-- Debug commands


if core.get_modpath("worldedit") then
    core.register_chatcommand(
        "save_tutr",{
            privs = "server",
            params = "<filename>",
            description = "Save a tutorial region bounded by worledit markers",
            func = function(name,param)
                if core.check_player_privs(name, "server") == false then
                    return
                end
                local pos1 = worldedit.pos1[name]
                local pos2 = worldedit.pos2[name]
                if not vector.check(pos1) or not vector.check(pos2) then
                    return false, "Invalid positions, use worldedit //1 and //2"
                end
                core.chat_send_player(name, "Saving region named "..param)
                return EXILE.save_region(pos1, pos2, param)
            end
    })
end

core.register_chatcommand(
    "load_tutr",{
        privs = "server",
        params = "<filename>",
        description = "Load a tutorial region and place it at the player",
        func = function(name,param)
            if core.check_player_privs(name, "server") == false then return end
            core.chat_send_player(name, "Loading region named "..param)
            local player = core.get_player_by_name(name)
            local pos = player:get_pos()
            local file = io.open(worldpath.."/"..param..".ex_schm","rb")
            return EXILE.load_region(pos, file)
        end
})

core.register_chatcommand(
    "size_tutr",{
        privs = "server",
        params = "<filename>",
        description = "Show the dimensions of a saved tutorial region",
        func = function(name,param)
            if core.check_player_privs(name, "server") == false then return end
            local fname = modpath.."/schematics/"..param..".ex_schm"
            local input, err = EXILE.load_region_raw(fname)
            if not input then return nil, err end
            local _, range = unpack(input)
            if not range then return false, err end
            local p1 = range.pos1
            local p2 = range.pos2
            local size = vector.subtract(p2, p1)
            local str = "Read file: "..param..".ex_schm\n"..
                "pos1: "..core.pos_to_string(p1).."  "..
                "pos2: "..core.pos_to_string(p2).."\n"..
                "size: "..core.pos_to_string(size)..
                ": "..(size.x * size.y * size.z).." nodes"
            core.log("action", str)
            return true, str
        end
})

core.register_chatcommand(
    "tutr_startpos",{
        privs = "server",
        func = function(name, _param)
            if core.check_player_privs(name, "server") == false then return end
            local pos, err = stage.distance_to_base(name)
            if not pos then return err end
            return true, core.pos_to_string(pos)
        end
})

core.register_chatcommand(
    "get_facing",{
        privs = "server",
        func = function(name, _param)
            if core.check_player_privs(name, "server") == false then return end
            local plyr = core.get_player_by_name(name)
            local facing = plyr:get_look_horizontal()
            print("Facing: ",facing)
            return true, tostring(facing)
        end
})
