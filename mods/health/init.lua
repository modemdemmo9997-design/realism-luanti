-------------------------------------
--HEALTH

--[[
    Two global step functions
    Fast, and slow.

    Fast applies environmental and action based effects (in on_actions)
    Slow applies internal metabolism effects (here)
]]

------------------------------------

HEALTH = {}

-- Internationalization
HEALTH.S = core.get_translator("health")

--frequency of updating and applying effects
local interval = 60

local is_meta = EXILE.is_meta

-- exile_game/utility/general.lua
local function math_clamp(num,min,max)
    return EXILE.math_clamp(num,min,max)
end

------------------------------------------------------------------
--SOUND HANDLING
------------------------------------------------------------------
local player_sounds = {}

-- does not remove sounds after they played
function HEALTH.append_sound(player,handle)
    if not core.is_player(player) or not ( type(handle) == "number" ) then
        -- be certain that proper values are sent
        return
    end
    local index = player_sounds[player]
    if not index then
        -- create an index for the player
        index = {}
        player_sounds[player] = index
    end
    table.insert(index,handle)
end

function HEALTH.stop_sounds(player)
    if not core.is_player(player) or not player_sounds[player] then
        -- no index (or not player), return
        return
    end
    for _,handle in pairs(player_sounds[player]) do
        -- stop all sounds
        core.sound_stop(handle)
    end
    player_sounds[player] = nil
end

-----------------------------
--Player Attributes
--
--use standard values base, so it doesn't compound each time called
--Only adjusted values saved in player meta so they can be accessed without recalculating
--cf hunger etc which do get change and have no base value
HEALTH.max_hp = 20
function HEALTH.get_default_attributes()
    -- returns base attributes of a fresh player
    return {
        health = HEALTH.max_hp,
        thirst = 100,
        hunger = 1000,
        energy = 1000,
        temperature = 37,

        heal_rate = 1, -- 4
        thirst_rate = -1,
        hunger_rate = -3, -- -2
        recovery_rate = 4, -- 5

        move = 0,
        jump = 0,
    }
end

--e.g. for new players
function HEALTH.set_default_attributes(player)
    local attrb = HEALTH.get_default_attributes()
    local st = player_api.get_state(player)
    player:set_hp(attrb.health)
--[[    for name,value in pairs(attrb) do
        if st:is(name) then
            st:set_progress(name, value)
        end
    end]]--
    player_api.set_all_states(player:get_player_name(), nil)
end
function HEALTH.reset_attributes(...)
    HEALTH.set_default_attributes(...)
end

-- MISCELLANEOUS GET FUNCTIONS

-- DEPRECATED
function HEALTH.get_current_stats(player, nowarn)
    if not core.is_player(player) then
        error("HEALTH.get_current_stats: invalid object given for player")
    end
    if not nowarn then
        core.log("warning", "HEALTH.get_current_stats is deprecated")
    end
    local meta = player:get_meta()
    local st = player_api.get_state(player)
    -- stats
    return {
        thirst = st:get_progress("thirst"),
        hunger = st:get_progress("hunger"),
        energy = st:get_progress("energy"),
        temperature = st:get_progress("body_temp"),
        lives = meta:get_int("lives"),
    }
end

-- set meta stats -- expects stats table with specified stats below
-- optional meta argument
-- DEPRECATED
function HEALTH.set_meta_stats(player, stats, meta, nowarn)
    if not core.is_player(player) then
        error("HEALTH.set_meta_stats: not given an active player")
    end
    if not nowarn then
        core.log("warning", "HEALTH.set_meta_stats is deprecated")
    end
    meta = is_meta(meta) and meta or player:get_meta()
    if not (type(stats) == "table" and stats.thirst) then
        error("HEALTH.set_meta_stats: no stats or improper stats given, "..
              "lacks 'thirst' field and got type '"..type(stats).."'")
    end
    local reference = HEALTH.get_default_attributes() -- use to figure out what we should add and what not to add
    for stat,val in pairs(stats) do
        -- don't set health, but we can set everything else
        -- for as long as it's in our reference
        if stat ~= "health" and reference[stat] then
            if type(val) == "number" then
                HEALTH.set_int(player, meta, stat, val)
            elseif type(val) == "string" then
                meta:set_string(stat, val)
            end
        end
    end
end

-- returns player's health stats including HP
-- DEPRECATED
function HEALTH.get_player_stats(player)
    if not core.is_player(player) then
        error("HEALTH.get_player_stats: not given an active player")
    end
    core.log("warning", "HEALTH.get_player_stats is deprecated")
    local fields = HEALTH.get_current_stats(player, true)
    fields.health = player:get_hp()
    return fields
end

-- sets player's health stats - meta argument is optional
-- DEPRECATED
function HEALTH.set_player_stats(player, stats, meta)
    if not core.is_player(player) then
        error("HEALTH.set_player_stats: not given an active player")
    end
    core.log("warning", "HEALTH.set_player_stats is deprecated")
    meta = is_meta(meta) and meta or player:get_meta()
    if type(stats) ~= "table" then
        error("HEALTH.set_player_stats: no stats or improper stats given, got type '"..type(stats).."'")
    end
    if stats.health and type(stats.health) == "number" then
        player:set_hp(stats.health)
    end
    HEALTH.set_meta_stats(player, stats, meta, true)
end

function HEALTH.get_life_num(meta) -- gets player's "lives" and returns it
    meta = is_meta(meta) and meta or core.is_player(meta) and meta:get_meta()
    -- no meta, return 0
    if not meta then error("Cannot get life num, invalid meta") end
    -- otherwise return amount of lives
    return meta:get_int("lives") or 0
end

-- SETTING AND MODIFYING CALLBACKS (WIP, needs improvement and better usage of functions)

-- permit check for change of health by other mods
local changed_callbacks = {}

-- DEPRECATED, see state callbacks in player_api/API-states.lua

-- DOES NOT GET CALLED FOR HP CHANGES SEE (insert)
-- register a function to be called when a stat changes (hunger, thirst, energy, bodytemp)
function HEALTH.register_on_stat_change(func)
    if type(func) ~= "function" then
        error("HEALTH.register_on_stat_change: expected function, got type '"..type(func).."'")
    end
    -- add func to callbacks
    changed_callbacks[#changed_callbacks + 1] = func
end

-- SETTING AND MODIFYING FUNCTIONS

-- allows any code that depends on HEALTH to use modify_hp
--   to reliably modify player health
function HEALTH.modify_hp(player,value)
    assert(core.is_player(player) == true,
           "health.modify_hp: 'player' is not a player")
    if (type(value) ~= "number") then
        value = 0
    end
    local phealth = player:get_hp()
    phealth = math_clamp(phealth + value,0,HEALTH.max_hp)
    player:set_hp(phealth)

    return phealth -- return modified health
end


-- Deprecated functions, use states instead or just modify meta directly for
--  anything that is not kept in states
local deprecated_warning_count = 0
function HEALTH.set_int(player,_meta,name,value)
    if not core.is_player(player) then return end
    if deprecated_warning_count < 5 then
        core.log("warning", "HEALTH.set_int is deprecated")
        deprecated_warning_count = deprecated_warning_count + 1
    end
    local st = player_api.get_state(player)
    if name == "temperature" then name = "body_temp" end -- Renamed
    if st:is(name) then
        st:set_progress(name, value)
    else core.log("Not a state: "..name) return end
    return st:get_progress(name) -- Return changed value
end

function HEALTH.modify_int(player,_meta,name,value)
    if not core.is_player(player) then return end
    if deprecated_warning_count < 10 then
        core.log("warning", "HEALTH.modify_int is deprecated")
        deprecated_warning_count = deprecated_warning_count + 1
    end
    local st = player_api.get_state(player)
    if name == "temperature" then name = "body_temp" end -- Renamed
    if st:is(name) then
        st:add_progress(name, value)
    else core.log("Not a state: "..name) end
    return st:get_progress(name)
end



----------------------------
-- Health Calc (calculation) (does not calculate illness) -- called to update player's status
-- calculates player status in reference to the player's stats and health, saves adjusted rates
-- returns the adjusted rates so they can be used if desired
-- dontset will prevent setting the variables
-- meta is optional
function HEALTH.health_calc(player)
    if not core.is_player(player) then
        error("HEALTH.health_calc: not given an active player")
    end
    -- incase meta not provided then get it!
    local bstats = HEALTH.get_default_attributes() -- get base starting stats
    local stats = {}

    -- player's current stats as variables
    local health = player:get_hp()

    -- base stats to prevent compounding
    local h_rate = bstats.heal_rate
    local t_rate = bstats.thirst_rate
    local hun_rate = bstats.hunger_rate
    local r_rate = bstats.recovery_rate
    local mov = bstats.move
    local jum = bstats.jump

    --(hunger/Energy has 10x stock)
    --0-20 starving/severe dehydrated: penalty, no heal
    --20-40 malnourished/dehydrated: penalty
    --40-60 hungry/thirsty: small penalty
    --60-80 good:
    --80-100 overfull: small penalty

    --80-100 well rested. bonus
    --60-80 rested.
    --40-60 tired. small penalty
    --20-40 fatigued. penalty
    --0-20 exhausted. penalty no heal

    --<27 death
    --27-32: severe hypo. penalty no heal
    --32-37: hypothermia. penalty
    --36-38: normal
    --38-43: hyperthermia. penalty.
    --43-47: severe heat stroke. penalty no heal
    -->47 death

    --
    --update rates
    --

    --bonus/penalty from health
    --  (old calculations by dokimi, I have not touched these - TPH)
    if health <= 1 then
        mov = mov - 50
        jum = jum - 50
        h_rate = h_rate - 3
        r_rate = r_rate - 4
    elseif health < 4 then
        mov = mov - 25
        jum = jum - 25
        h_rate = h_rate - 2
        r_rate = r_rate - 2
    elseif health < 8 then
        mov = mov - 20
        jum = jum - 20
        h_rate = h_rate - 1
        r_rate = r_rate - 1
    elseif health < 12 then
        mov = mov - 15
        jum = jum - 15
    elseif health < 16 then
        mov = mov - 10
        jum = jum - 10
    end

    -- update stats
    stats.heal_rate = h_rate
    stats.thirst_rate = t_rate
    stats.hunger_rate = hun_rate
    stats.recovery_rate = r_rate
    stats.move = mov
    stats.jump = jum

    return stats
end

--[[
if core.settings:get_bool("exile_debug") then

    -----------------------------
    --Forms for sfinv
    --only for bug testing


    --get data and create form
    local function sfinv_get(self, player, context)
    local meta = player:get_meta()

    local player_pos = player:get_pos()
    player_pos.y = player_pos.y + 0.6 --adjust to body height
    local enviro_temp = tostring(math.floor(climate.get_point_temp(player_pos)))

    local health = tostring(player:get_hp())
    local thirst = tostring(meta:get_int("thirst"))
    local hunger = tostring(meta:get_int("hunger"))
    local energy = tostring(meta:get_int("energy"))
    local temperature = tostring(meta:get_int("temperature"))
    local heal_rate = tostring(meta:get_int("heal_rate"))
    local thirst_rate = tostring(meta:get_int("thirst_rate"))
    local hunger_rate = tostring(meta:get_int("hunger_rate"))
    local recovery_rate = tostring(meta:get_int("recovery_rate"))
    local move = tostring(meta:get_int("move")) .. " / "..
        tostring(player_monoids.speed:value(player))
    local jump = tostring(meta:get_int("jump")) .. " / " ..
        tostring(player_monoids.jump:value(player))



    local formspec = "label[0.1,0.1; Health: " .. health .. " / 20]"..
    "label[0.1,0.6; Thirst: " .. thirst .. " / 100]"..
    "label[0.1,1.1; Hunger: " .. hunger .. " / 1000]"..
    "label[0.1,1.6; Energy: " .. energy .. " / 1000]"..
    "label[0.1,2.1; Body Temperature: " .. temperature .. " C]"..
    "label[0.1,3.1; Move Speed: " .. move .. "   % change]"..
    "label[0.1,3.6; Jumping: " .. jump .. "   % change]"..

    "label[4,0.1; Heal Rate: " .. heal_rate .. " ]"..
    "label[4,0.6; Thirst Rate: " .. thirst_rate .. " ]"..
    "label[4,1.1; Hunger Rate: " .. hunger_rate .. " ]"..
    "label[4,1.6; Recovery Rate: " .. recovery_rate .. " ]"..
    "label[4,2.1; External Temperature: " .. enviro_temp .. " C]"..
    "button[4,3.1;1,1;toggle_health_hud;HUD]"
    --..
    --"textarea[0.5,5.1;6,6;;Active Effects:;"..active_list.." ]"

    return formspec
    end


    local function register_tab()
    sfinv.register_page("health:health_tab", {
    title = "Health",
    on_enter = function(self, player, context)
    sfinv.set_player_inventory_formspec(player)
    end,
    get = function(self, player, context)
    local formspec = sfinv_get(self, player, context)
    return sfinv.make_formspec(player, context, formspec, true)
    end
    })
    end


    register_tab()
end
]]--

-----------------------------
--Clothing temps
local clothing_comfort = {}
local function set_comfort(pname, cmin, cmax)
    clothing_comfort[pname] = { min = cmin, max = cmax }
end
function HEALTH.get_comfortable_temps(pname)
    local dat = clothing_comfort[pname]
    if not dat then -- Not initialized yet?
        HEALTH.update_player_physics(core.get_player_by_name(pname))
        dat = clothing_comfort[pname]
    end
    return dat.min, dat.max
end

-----------------------------
-- Effect Stacks
local effect_stack = {}

-- An effect stack applies modifications to player variables
--  Each stack contains an alteration table keyed to the names below
--  Ename is the handle for your effects.

-- For example: HEALTH.set_effect_stack(playername, "Diabeetus", { ["t"] = 8 })
--   And to clear it: HEALTH.set_effect_stack(playername, "Diabeetus", nil)

-- Abbreviations to compact large tables in player state defs
local es_names = {
    ["h"] = "hunger_rate", -- Speed of hunger, parasites cause 6
    ["j"] = "jump", -- Jump height adjustment, base effects run -45 to +30
    ["l"] = "heal_rate", -- Healing, base effects do -1 to -12
    ["m"] = "move", -- Move speed adjust, our effects go from -60 to +48
    ["r"] = "recovery_rate", -- Resting speed, -48 to 0; meta-stim caps at +128
    ["t"] = "thirst_rate", -- Speed of thirst, we have 0-20

    ["cl"] = "clothing_temp_min", -- Normally sent by clothing items
    ["ch"] = "clothing_temp_max"  -- +/- 1 degree is fairly powerful
}

function HEALTH.set_effect_stack(pname, ename, stack)
    if type(ename) == "table" then
        error("HEALTH.set_effect_stack: Stack name is a table")
    end
    if stack then -- Translate abbreviations to their full names
        local newstack = {}
        for abb, full in pairs(es_names) do
            newstack[full] = stack[full] or stack[abb]
        end
        stack = newstack
    end
    if not effect_stack[pname] then  effect_stack[pname] = {} end -- Init

    effect_stack[pname][ename] = stack
end

function HEALTH.get_effect_stacks(pname)
    return effect_stack[pname]
end

-----------------------------
-- Transfers old health effects over to new states

local converter = { ["Food Poisoning"] = "food_poisoning",
    ["Fungal Infection"] = "fungal_infection", ["Dust Fever"] = "dust_fever",
    ["Drunk"] = "drunk", ["Hangover"] = "hangover",
    ["Intestinal Parasites"] = "intestinal_parasites",
    ["Tiku High"] = "tiku_high",  ["Neurotoxicity"] = "neurotoxicity",
    ["Hepatotoxicity"] = "hepatotoxicity",
    ["Photosensitivity"] = "photosensitivity", ["Meta-Stim"] = "metastim"  }

local function convert_effects_list(player, meta)
    local effects_list = core.deserialize(meta:get_string("effects_list"))
    if not effects_list then return end

    local st = player_api.get_state(player)
    local count = 0
    if #effects_list > 0 then
        repeat
            count = count + 1
            local effect = effects_list[count]

            local name = effect[1]
            local order = effect[2]
            local stname = converter[name]
            if player_api.is_valid_state(stname) then
                st:add(stname)
                st:set_severity(stname, order)
                table.remove(effects_list, count)
                count = count - 1
            end
        until count >= #effects_list
    end
    for k in pairs(converter) do
        meta:set_string(k, "") -- Old effect timers are stored in separate keys
    end
    -- clear effects_list
    meta:set_string("effects_list", "")
    meta:set_int("effects_num", 0)
end

-----------------------------
--Update player physics... so can be called whenever player status is changed
--takes standard rates and adjusts them based on player status.
--saves adjusted rates and applies physics.
--
function HEALTH.update_player_physics(player)
    local stats = HEALTH.health_calc(player)
    -- get mov + jum before do_effects
    local mov = stats.move
    local jum = stats.jump

    stats.clothing_temp_min = 20
    stats.clothing_temp_max = 30

    -- Player states effect list
    local pname = player:get_player_name()
    local stack = effect_stack[pname] or {}
    for _, eff in pairs(stack) do
        for k, v in pairs(eff) do
            stats[k] = stats[k] + v
        end
    end
    set_comfort(pname, stats.clothing_temp_min, stats.clothing_temp_max)

    if not bed_rest.player[pname] then
        --split physics from hunger etc from that from health effects
        --  this means health_calc can fiddle with one half,
        --  without overriding the half from effects
        mov = stats.move - mov
        jum = stats.jump - jum
        player_monoids.speed:add_change(player, 1 + (mov/100), "health:physics_HE")
        player_monoids.jump:add_change(player, 1 + (jum/100), "health:physics_HE")
    end

    return stats
end

local path = core.get_modpath('health')
-- load each lua file after most function definitions
dofile(path..'/health_states.lua')
dofile(path..'/health_effects.lua')
dofile(path..'/on_actions.lua')
dofile(path..'/hud.lua')
dofile(path..'/food.lua')

local effects_folder = core.get_dir_list(path.."/effects")
for _,file in pairs(effects_folder) do
    -- run any lua file inside of "health/effects"
    if file:sub(#file-3,#file) == ".lua" then
        dofile(path.."/effects/"..file)
    end
end

-----------------------------


-----------------------------
--Main
--
core.register_on_newplayer(function(player)
        HEALTH.set_default_attributes(player)
end)


core.register_on_joinplayer(function(player)
        --set physics etc
        HEALTH.update_player_physics(player)
        local meta = player:get_meta()

        convert_effects_list(player, meta)

        local velo = meta:get_string("player_velocity")
        if velo ~= nil then
            local velo_vec = core.string_to_pos(velo)
            if velo_vec ~= nil then
                player:add_velocity(velo_vec)
            end
            meta:set_string("player_velocity", "")
        end

        --update formspec display
        player_api.refresh_formspec_states(player)
end)

core.register_on_dieplayer(function(player)
        --redo physics (to clear what killed them)
        player_monoids.speed:del_change(player, "health:physics")
        player_monoids.jump:del_change(player, "health:physics")
        player_monoids.speed:del_change(player, "health:physics_HE")
        player_monoids.jump:del_change(player, "health:physics_HE")
        --clear Health effects list
        local meta = player:get_meta()
        -- remove metastim effects upon death
        player_monoids.fly:del_change(player, "health:metastim")
        player_monoids.gravity:del_change(player, "health:metastim")
        meta:set_string("effects_list", "")
        meta:set_int("effects_num", 0)
        -- stop all sounds
        HEALTH.stop_sounds(player)
        effect_stack[player:get_player_name()] = nil
end)

core.register_on_respawnplayer(function(player)
        HEALTH.set_default_attributes(player)
        player_api.reset_equipment_effects(player)
end)

core.register_on_leaveplayer(function(player, _timed_out)
        local meta = player:get_meta()
        local velo = player:get_velocity() or player:get_player_velocity()
        meta:set_string("player_velocity", core.pos_to_string(velo))
end)

if core.settings:get_bool("enable_damage") == false then return end

--Main update values
local timer = 0

-- This handles changes in hunger/thirst/energy/body temperature + healing
core.register_globalstep(function(dtime)
        timer = timer + dtime

        --run
        if timer > interval then
            for _,player in pairs(core.get_connected_players()) do
                local meta = player:get_meta()
                local name = player:get_player_name()
                local health = player:get_hp()
                -- don't damage us if we're already dead
                if health > 0 and
                    player:get_armor_groups().immortal ~= 1 then

                    local stats = HEALTH.update_player_physics(player,meta)
                    local st = player_api.get_state_by_name(name)

                    --apply rate adjustments for current player status
                    local h_rate = stats.heal_rate
                    local hun_rate = stats.hunger_rate
                    local t_rate = stats.thirst_rate
                    local r_rate = stats.recovery_rate

                    --update
                    HEALTH.modify_hp(player,h_rate)

                    st:add_progress("energy", r_rate)
                    st:add_progress("hunger", hun_rate)
                    st:add_progress("thirst", t_rate)

                    --update formspec display
                    player_api.refresh_formspec_states(player)
                end
            end
        end
        --reset
        if timer > interval then
            timer = 0
        end
end)
