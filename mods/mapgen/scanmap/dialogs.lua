-- mapgen/scanmap/dialogs.lua

local mapscan = ...

local admin_name -- Track who we're showing the dialogs to

--------------------------------------------------------------------------
-- Log notice

local border = "------------------------------------------------------------"

if not mapscan.storage:contains("exile_do_mapscan") then
    core.log("warning", border)
    core.log("warning",
             "MAP SCAN: Exile has detected an old map, which must be scanned to enable all features.")
    core.log("warning",
             "  Log in as a user with privileges of 'server' or 'privs' for how to to resolve the problem.")
    core.log("warning", border)
end

--------------------------------------------------------------------------
-- Formspec Contents
local lsqlite3_button = "button[0.5,6;8,0.5;lsqlite3;LSQLite3]"
if mapscan.needed_db ~= "sqlite3" then
    lsqlite3_button = ""
end
local luasql_button = "button[0.5,6.6;8,0.5;luasql;LuaSQL]"
if mapscan.needed_db ~= "sqlite3"  and mapscan.needed_db ~= "postgresql" then
    luasql_button = ""
end

local function notice()
    local out = {
        "hypertext[0.5,0.25;8,5;mapscan_intro;Exile has detected a map from an older release.\n",
        "We recommend starting a new map! Old maps can be used -- however, many ",
        "v0.4.0 features will not work in explored areas until the map is scanned into the new system.",
        "\n",
        "This will require:\n",
        " Installing an external library\n",
        ' Enabling "exile_mapgen" under Trusted Mods in your settings.\n\n',
        " You are using "..(mapscan.needed_db or "unknown")..
            " for map storage.\n",
        "Select a scanning method for more information]",
        lsqlite3_button, luasql_button,
        "button[0.5,7.2;8,0.5;lbm;LBM fallback]",
    }
    return table.concat(out)
end

local lbm_fallback =
    [[hypertext[0.5,0.25;8,5;mapscan_lbm;LBM Fallback
This does not scan the map data. Instead it enables Luanti LBMs that will scan each part of the map as you visit it.
 It is the easiest to use, and has no outside requirements other than pressing the button.
It will have a very small impact on performance during gameplay.
It is not 100% reliable. Particularly on slow devices, parts of the map may fail to scan.

You can still run a full scan at a later date with the /mapscan command.
]
button_exit[0.5,6;8,0.5;enablelbm;Enable the LBM fallback method]
button[0.5,7.2;8,0.5;back;Go back]
]]

local back_button = "button[0.5,7.2;8,0.5;back;Go back]"
local function lsqlite3()
    local out =
        "hypertext[0.5,0.25;8,5;mapscan_lsqlite3;lSQLite3 library method\n\n"

    if mapscan.needed_db ~= "sqlite3" then
        return out .. "This backend only supports maps stored in SQlite.\n"..
            "Your map is stored as : " .. mapscan.needed_db .. "]".. back_button
    end

    if not mapscan.insecenv then
        out = out .. "You will need to enable this mod ('exile_mapgen') in "..
            "Luanti's Trusted Mods setting.\n\n"
    end

    if not mapscan.backends.lsqlite3 then
        out = out .. "This method requires you to install the LuaSQLite3 "..
            "library \n"..
            "On Debian linux, this can be done with sudo apt install lua-lsqlite3]"..
            "button_url[0.5,6;8,0.5;sql3web;Visit the LuaSQLite3 website;"..
            "https://lua.sqlite.org/]"

    else
        out = out .. "The library has been detected and is ready to use.]" ..
            "button_exit[0.5,6;8,0.5;uselsqlite3;Reboot and scan with lSQLite3]"
    end
    out = out .. back_button
    return out
end

local function luasql()
    local out =
        "hypertext[0.5,0.25;8,5;mapscan_luasql;LuaSQL library method\n\n"
    if not mapscan.insecenv then
        out = out .. "You will need to enable this mod ('exile_mapgen') in "..
            "Luanti's Trusted Mods setting.\n\n"
    end
    if mapscan.needed_db ~= "sqlite3" and mapscan.needed_db ~= "postgresql" then
        return out .. "This backend currently only supports maps stored in SQlite or PostGRESQL.\n"..
            "Your map is stored as : " .. mapscan.needed_db .. "]".. back_button
    end
    if mapscan.needed_db == "postgresql" then
        out = out .. "Warning: lua-sql-postgres can require a lot of ram for "..
            "large maps, and may cause Luanti to exit.\n"..
            "Migrating the map to sqlite will reduce the ram requirements.\n"
    end
    if not mapscan.backends.luasql then
        out = out .. "This method requires you to install the LuaSQL "..
            "library \n"..
            "On Debian linux, this can be done with sudo apt install "
        if mapscan.needed_db == "postgresql" then
            out = out .. " lua-sql-postgres"
        else out = out .. " lua-sql-sqlite3"
        end
        out = out ..
            "]button_url[0.5,6;8,0.5;luasqlweb;Visit the LuaSQL website;"..
            "https://lunarmodules.github.io/luasql]"
    else
        out = out .. "The library has been detected and is ready to use.]" ..
            "button_exit[0.5,6;8,0.5;useluasql;Reboot and scan with LuaSQL]"
    end
    out = out .. back_button
    return out
end

local function legacy_form()
    return "hypertext[0.5,0.25;8,5;mapscan_failed;"..
        "\nThis map dates to before Minetest 5.5.0 and is too old for our "..
        "current scanner to handle.\n"..
        "The LBM fallback has been enabled. \n"..
        "You may try to scan again in future updates with /mapscan\n"..
        "\n"..
        (mapscan.insecenv and -- This can still appear after it's disabled
         "You may disable the insecure mod setting for exile_mapgen now.]"
        or "")..
        "button_exit[0.5,7.2;8,0.5;mapscan_done_close;OK]"
end

local function finished()
    return "formspec_version[5]size[6,4]"..
        "hypertext[0.5,0.5;8,5;mapscan_done;A total of "..
        ( mapscan.total_rows or "(unknown)" )..
        " map blocks were scanned in ".. mapscan.total_time.. " seconds\n\n\n"..
        "You may disable the insecure mod setting for exile_mapgen now.]"..
        "button_exit[0.5,7.2;8,0.5;mapscan_done_close;OK]"
end

local function failed()
    return "formspec_version[5]size[6,4]"..
        "hypertext[0.5,0.5;8,5;mapscan_done;"..
        "Map scanning was interrupted, or failed."..
        "This can be caused by ram limits and very large maps.\n\n"..
        "We suggest switching to the LBM fallback.]"..
        "button[0.5,7.2;8,0.5;back;Select another backend]"
end

--------------------------------------------------------------------------
-- Formspec code

local legacy = tonumber(mapscan.storage:get("exile_mapscan_legacy") or 29)

local function formspec(display)
    local out = { "formspec_version[5]size[9,8]" }

    if not display or type(display) ~= "string" then -- queue sends player first
        display = mapscan.readied_formspec or "notice"
    end
    if legacy < 29 then
        table.insert(out, legacy_form() )
    elseif display == "notice" then
        table.insert(out, notice() )
    elseif display == "legacy" then
        table.insert(out, legacy_form() )
    elseif display == "lbm" then
        table.insert(out, lbm_fallback )
    elseif display == "lsqlite3" then
        table.insert(out, lsqlite3() )
    elseif display == "luasql" then
        table.insert(out, luasql() )
    elseif display == "finished" then
        table.insert(out, finished() )
    elseif display == "failed" then
        table.insert(out, failed() )
    end
    core.show_formspec(admin_name, "exile_mapscan", table.concat(out))
end

core.register_on_player_receive_fields(
    function(player, formname, fields)
        if formname ~= "exile_mapscan" then return end
        -- main page
        if fields.lsqlite3 then formspec("lsqlite3")
        elseif fields.lbm then formspec("lbm")
        elseif fields.luasql then formspec("luasql")
        -- sub pages
        elseif fields.back then formspec()
        elseif fields.enablelbm then
            if not mapscan.lbm_running then -- Opened /mapscan, but kept lbm
                mapscan.set_for_run("lbm", player:get_player_name())
            end
        elseif fields.uselsqlite3 then
            mapscan.set_for_run("lsqlite3", player:get_player_name())
        elseif fields.useluasql then
            mapscan.set_for_run("luasql", player:get_player_name())
        end
end)

function mapscan.show_formspec(name)
    admin_name = name -- Caller could be anyone with the privs to run the cmd
    formspec("notice")
end

local function mapscan_on_join(player)
    if not mapscan.readied_formspec then return end
    local name = player:get_player_name()
    if core.check_player_privs(name, "server") == false and
        core.check_player_privs(name, "privs") == false then return end

    if not admin_name then admin_name = name end
    if admin_name ~= name then return end -- only one admin, please

    core.close_formspec(name, "")
    lore.queue_push(player, formspec, "notice")
    lore.queue_start(player)
end

core.register_on_joinplayer(mapscan_on_join)
