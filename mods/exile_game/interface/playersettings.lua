-- Player Settings
-- Stores and sets all player-facing settings through a formspec

local S = EXILE.S
local mtshowstats = core.settings:get_bool("exile_hud_show_stats") == true
local mtwidehud = core.settings:get_bool("exile_hud_wide_hotbar") == true
local mtnobreak = core.settings:get_bool('exile_nobreaktaker') == true
local mttempscale = core.settings:get('exile_temp_scale') or "Celsius"
local temp_tonum = { ["Celsius"] = "1", ["Fahrenheit"] = "2", ["Kelvin"] = "3" }
local temp_fromnum = { "Celsius", "Fahrenheit", "Kelvin" }
local mtcraftmode = core.settings:get("exile_craft_mode") or "Use this"
local craft_mode_tonum = { ["Save this"] = 1, ["Use this"] = 2 }
local craft_mode_fromnum = { "Save this", "Use this" }
local mthudopacity = tonumber(core.settings:get(
                                  "exile_hud_icon_transparency")) or 127
local mtinvburst = core.settings:get_bool("exile_drop_on_full_inv") or false
local mtnomusic = core.settings:get_bool("exile_disable_music") or false

local theme_fromnum = EXILE.get_gui_theme_list() -- numeric table of theme names
local theme_tonum = {} -- A reverse lookup, enter theme name, get index number
for i = 1, #theme_fromnum do
    theme_tonum[theme_fromnum[i]] = i
end

local function tobool(check)
    if check == "true" then
        return true
    elseif check == "false" then
        return false
    end
end

if not temp_tonum[mttempscale] then
    -- invalid setting, warned in settingswarn.lua
    mttempscale = "Celsius"
end

-- invalid craft mode setting? -> set default
if not craft_mode_tonum[mtcraftmode] then
    mtcraftmode = "Use this"
end

-- Generate Player's settings formspec
-- see (*) comment below on why this is a separate function
local function get_form(playername, meta)
    local hud16 = meta:get("hud16") or mtwidehud
    local showstats = meta:get("hud_show_stats") or mtshowstats
    local breaktaker = meta:get("breaktaker") or (not mtnobreak)
    local tempscale = meta:get("tempscale") or mttempscale
    local tempnum = temp_tonum[tempscale] or temp_tonum[mttempscale]
    local theme = meta:get("gui_theme") or "default"
    local themelist = table.concat(EXILE.get_gui_theme_titles(),",")
    local themenum = tostring(theme_tonum[theme])
    local opacity = tostring(meta:get("hud_opacity") or mthudopacity)
    local invburst = tostring(meta:get("drop_on_full_inv") or mtinvburst)
    local craft_mode = meta:get("crafting:mode") or mtcraftmode
    local craftnum = craft_mode_tonum[craft_mode] or craft_mode_tonum[mtcraftmode]
    local craft_mode_titles = S("'Save this'") .. "," .. S("'Use this'")
    local recipe_order = meta:get_string("crafting:no_reorder")
    local nomusic = tostring(meta:get("disable_music") or mtnomusic )

    local spec =
        "formspec_version[6]"..
        "size[12,8]"..
        "style_type[button;min_width=1.2;]"..
        "style_type[checkbox;spacing=0.2;]"..
        "label[1,0.25;Realism / Mobile settings]"..
        "button_exit[10.5,0.2;1.2,0.8;exit_form;Close]"..
        -- Wide HUDbar
        "checkbox[1,1;hud16;  "..
        S("Enable wide HUDbar")..";"..tostring(hud16).."]"..
        -- Numeric stats
        "checkbox[1,1.5;showstats;  "..
        S("Show numeric stats")..";"..tostring(showstats).."]"..
        -- Breaktaker
        "checkbox[1,2;breaktaker;  "..S("Enable Break-taker popup")..";"..
        tostring(breaktaker).."]"..
        -- Full inventory digging
        "checkbox[1,2.5;invburst;  "..
        S("Allow digging with a full inventory")..";"..
        tostring(invburst).."]"..
        -- Craft mode settings
        "label[1,3;" .. S("Crafting mode") .. ":]" ..
        "dropdown[5,2.75;3,0.5;craftmode;" .. craft_mode_titles .. ";" ..
        craftnum .. ";true]" ..
        -- Fix order for recipes
        "checkbox[1,3.5;recipe_order;  "..
        S("Keep fixed order for recipes")..";".. recipe_order.."]"..
        -- Music setting
        "checkbox[1,4;nomusic;  "..S("Disable music")..";"..nomusic.."]"..
        -- Temperature scale setting
        "label[1,4.75;"..S("Temperature scale")..":]"..
        "dropdown[5,4.5;3,0.5;tempscale;Celsius,Fahrenheit,Kelvin;"..
        tempnum..";true]"..
        -- GUI theme setting
        "label[1,5.25;"..S("GUI theme")..":]"..
        "dropdown[5,5;3,0.5;gui_theme;"..themelist..";"..themenum..";true]"..
        -- HUD Opacity
        "label[1,6;"..S("HUD Opacity")..":]"..
        "scrollbaroptions[min=0;max=255;largestep=50]"..
        "scrollbar[2,6.5;5,0.5;horizontal;HudOpac;"..opacity.."]"
    return spec
end

-- Displays the formspec
-- see (*) comment below on why I separated get_form function
function EXILE.show_player_settings(playername, meta)
    core.show_formspec(playername, "player_settings",  get_form(playername, meta))
end

-- setting changed event
-- returns an "event", can be called like a function run registered functions
-- provides the following values to functions;
-- player (obj), name (of setting), value (new setting value), meta (player's meta)
local setchange = events_api.create("player_setting_change", {global = EXILE})

-- function for changing a player's setting, does not compare old setting
EXILE.player_setting_set = function(player, meta, name, value)
		if type(name) ~= "string" then
				error("EXILE.player_setting_set: given invalid setting name to modify (non-string type), got type '"
					..type(name).."'")
		end
		player = type(player) == "string" and core.get_player_by_name(player) or player
		-- player error checking
		if not core.is_player(player) then
				if type(player) == "string" then
						error("EXILE.player_setting_set: provided player name ("..player..
							") is no longer valid - could not find player object "..
							"- player has either left or name was never valid")
				end
				error("EXILE.player_setting_set: invalid non-player given for player argument, got type '"
					..type(player).."'")
		end
		-- get meta if not provided
		meta = meta or player:get_meta()
		-- set that setting! (and ensure a string)
		meta:set_string(name, tostring(value) )
		-- run event
		setchange(player, name, value, meta)
end

-- per player maps of function parameters required to apply a delayed change of
-- a setting
local scheduled_change = {}

-- A function to apply a delayed change of a player setting.
-- `player_name`: name of a player
local function apply_player_settings(player_name)
    -- player is gone? -> cancel update
    local player = core.get_player_by_name(player_name)
    if not player then
        scheduled_change[player_name] = nil
        return
    end

    -- is there a pending update?
    local scheduled = scheduled_change[player_name]
    if not scheduled then return end

    -- all ok -> apply change, with latest player meta
    local meta = player:get_meta()
		setchange(player, scheduled.name, scheduled.value, meta)
    scheduled_change[player_name] = nil  -- done
end

-- Servers cannot send unlimited updates to clients per second.
-- This function helps to limit updates to 10 per second, but makes sure,
-- no change is lost (unless a player looses connection or quits the client).
-- `player`: the player
-- `name`: setting name
-- `value`: new value
-- `meta`: player meta
local function schedule_settings_changed(player, name, value)
    local player_name = player:get_player_name()
    local scheduled = scheduled_change[player_name]
    -- can only compress changes for one type of setting at a time:
    -- different setting? -> process pending change now,
    if scheduled and scheduled.name ~= name then
        local meta = player:get_meta()
				setchange(player, scheduled.name, scheduled.value, meta)
        scheduled.job:cancel()
        scheduled = nil
    end
    -- make sure, the change will be applied
    if not scheduled then
        scheduled = {job = core.after(0.1, apply_player_settings, player_name)}
    end
    -- set/update the change to apply
    scheduled.name = name
    scheduled.value = value
    scheduled_change[player_name] = scheduled -- required if it was nil
end

-- to deal with clicking on the button in sfinv
core.register_on_player_receive_fields(function(player, formname, fields)
    -- not settings button pushed or in sfinv form? -> not for us
    if not fields.player_settings
        or formname ~= "" or not sfinv.enabled then
        return false
    end
    -- Get Context
    local name = player:get_player_name()
    local context = sfinv.contexts[name]
    if not context then -- shouldn't happen since opening sfinv generates it
        return false
    end

    -- leave current page (= run the function to close them)
    local oldpage = sfinv.pages[context.page]
    -- run quit function of the old page
    if oldpage and oldpage.on_player_receive_fields then
        oldpage:on_player_receive_fields(player, context, {quit = true})
    end
    --sfinv.set_page(player, "minimal:player_settings")
    EXILE.show_player_settings(name, player:get_meta())
    return true -- don't call remaining functions
end)

-- return true if something changed, false else
-- see (*) comment below on why this is a separate function
local function process_receive_fields(player, formname, fields)
    local name = player:get_player_name()
    local meta = player:get_meta()
    -- dropdowns always return a value, so we check if it's changed
    local oldtheme = meta:get("gui_theme") or "default"
    local oldtempscale = meta:get("tempscale") or mttempscale

    -- changing GUI theme
    local num = tonumber(fields.gui_theme) -- table[1] ~= table["1"] !
    if theme_fromnum[num] and theme_fromnum[num] ~= oldtheme then
        meta:set_string("gui_theme", theme_fromnum[num])
        EXILE.apply_gui_theme(player, meta, theme_fromnum[num])
        setchange(player, "gui_theme", theme_fromnum[num], meta)
        --#TODO we need to close and reopen here
        EXILE.show_player_settings(name, meta)
        return true
    end
    num = tonumber(fields.tempscale)
    if temp_fromnum[num] and temp_fromnum[num] ~= oldtempscale then
        meta:set_string("tempscale", temp_fromnum[num])
        setchange(player, "tempscale", temp_fromnum[num], meta)
    end

    -- setting HUD Opacity
    if fields.HudOpac then
        local ev = core.explode_scrollbar_event(fields.HudOpac)
        if ev.type == "CHG" then
            meta:set_string("hud_opacity", ev.value)
            -- NOTE: found > 170 events/sec/player possible with Luanti 5.15,
            --       while updating the hud once takes a server about
            --       0.3ms @~3GHz for settings_changed() alone
            --       -> compress multiple updates to one per 0.1s,
            --       should also reduce required network traffic significantly
            schedule_settings_changed(player, "hud_opacity",
                                      tonumber(ev.value))
        end
    end
    -- setting large HUD
    if fields.hud16 then
        meta:set_string("hud16", fields.hud16)
        EXILE.set_hotbar(player, fields.hud16)
        setchange(player, "hud16", tobool(fields.hud16), meta)
    end
    -- setting numeric stats
    if fields.showstats then
        meta:set_string("hud_show_stats", fields.showstats)
        setchange(player, "hud_show_stats", tobool(fields.showstats), meta)
    end
    -- setting Breaktaker pop-up on/off
    if fields.breaktaker then
        meta:set_string("breaktaker", fields.breaktaker)
        setchange(player, "breaktaker", tobool(fields.breaktaker), meta)
    end
    -- setting possibility to drop item on full inv
    if fields.invburst then
        meta:set_string("drop_on_full_inv", fields.invburst)
        setchange(player, "drop_on_full_inv", tobool(fields.invburst), meta)
    end
    -- setting craft mode
    if fields.craftmode then
        num = tonumber(fields.craftmode)
        local old_craft_mode = meta:get("crafting:mode") or mtcraftmode
        local mode = craft_mode_fromnum[num]
        if mode and mode ~= old_craft_mode then
            meta:set_string("crafting:mode", mode)
            setchange(player, "crafting:mode", mode, meta)
            -- update formspec
            local playername = player:get_player_name()
            core.show_formspec(playername, "player_settings",
                               get_form(playername, meta))
        end
    end
    if fields.recipe_order then
        meta:set_string("crafting:no_reorder", fields.recipe_order)
        setchange(player, "crafting:no_reorder", tobool(fields.recipe_order), meta)
    end
    -- setting music on/off
    if fields.nomusic then
        meta:set_string("disable_music", fields.nomusic)
        setchange(player, "disable_music", tobool(fields.nomusic), meta)
        --[[ #TODO: put music handling into exile_game where it belongs
        (now handled in lore fully instead, what do we do now?)]]
    end
end

-- see (*) comment below on why I separated process_receive_fields
core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "player_settings" then
		return false
	else
        return process_receive_fields(player, formname, fields)
    end
end)

--(*)
--[[ Following (+ the separation of get_formspec and process_receive_field)
    was made in order to be able to pass that formspec in sfinv.
    However, this leads to some issue do to the fact that :

    1) since it is not a real tab (but a button),
    we can't move to "crafting tab" again when clicking on it,
    because tab1 is already selected by default.
    This point could change if we one day use buttons instead of tabs

    2) I didn't find a good way to close/reopen inv formspec to update the theme (refresh) when changing them,
    without leaving and coming back with inv key.
    Manually reopening with core.show_formspec(player_name, "", "")
    reopens it but... then the update are not redisplayed, unless we use the inv key to close and reopen again.
    We would need a way to simulate that key.
    I don't know how to do it, or if it is possible, so this is pending for now.

    I leave following code and functions changes in case someone wants to try it again, with more knowledge,
    or if Luanti's code evolves to give us those needed functionnality on closing/reopening inv formspec in code.
    ]]

-- Register player_setting formspec as inv tab
--[[do
    if core.global_exists("sfinv") then
        sfinv.register_page(
        "minimal:player_settings", {
            title = ("Settings"),
            is_in_nav = function(player, context) return false end,
            get = function(self, player, context)
                local formspec = get_form(player:get_player_name(), player:get_meta())
                return sfinv.make_formspec_for_exile(player, context, formspec, false)
            end,
            on_player_receive_fields = function(self, player,
                context, fields)
                -- if something changed, redraw the page
                if process_receive_fields(player, "", fields) then
                    sfinv.set_player_inventory_formspec(player, context)
                end
            end,
        })
    end
end]]
