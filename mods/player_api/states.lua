-- States.lua

--[[
    Player states hold various player conditions.
    In their simplest form, they're a binary true/false state that can be
    set, queried, and displayed on the character tab.
    As in clothing/compose_cloth.lua, where a player with no clothes gets:

    local st = player_api.get_state(player)
    if naked == true and blanket == false then
        st:add_basic("naked", S("Naked"))
    elseif st:is("naked") then
        st:clear("naked")

    More complex states require registration first. See API-states.txt for info

]]--

local def_thr = { [0] = 20, 40, 60, 80 } -- Default threshold, 0-100%, 1-5 sev

local statedefs = {} -- table of all defined or registered states
local playerstates = {} -- holds all player state objects, indexed by pname
-- { playername = pstate }

local storage = core.get_mod_storage()
local time_until_save = 11 -- seconds between auto-saving a player's states
local max_raise_count = 20 -- max steps a severity can go in one raise/lower

local function log(text)
    core.log("warning", "PLAYER_API: "..text)
end

local function change_effect_stack(self, stname, sev)
    local def = statedefs[stname]
    local pname = self.playername
    if not self:is(stname) then
        HEALTH.set_effect_stack(pname, stname, nil)
        return
    end

    sev = sev or self:get_severity(stname)
    local suppress = self.list[stname].suppress
    if def and def.effect_tables then
        if suppress ~= true then
            HEALTH.set_effect_stack(pname, stname, def.effect_tables[sev])
        else
            HEALTH.set_effect_stack(pname, stname, nil)
        end
    end
end
local function update_all_effect_stacks(self)
   for k in pairs(self.list) do -- Reload effect stacks
        change_effect_stack(self, k)
    end
end

-- Runs the function callback or callbacks
local function do_callbacks(self, funcs, statename, old_value)
    -- Read sev before callbacks do their stuff, in case they clear the state
    local sev = self:get_severity(statename)
    local data = self.list[statename] -- add dtime for timer callbacks
    local dtime ; if data.timer_max then dtime = data.timer end
    if funcs then
        if type(funcs) == "function" then
            funcs(self, statename, old_value, dtime)
        else for i = 1, #funcs do
                funcs[i](self, statename, old_value, dtime) end
        end
    end
    if sev ~= old_value then
        local player = core.get_player_by_name(self.playername)
        if player and self:get_label(statename) then
            -- Update the character tab
            player_api.refresh_formspec_states(player)
        end
        change_effect_stack(self, statename, sev)
    end
end

local function do_all_callbacks(self, funcs)
    if not funcs then funcs = "on_progress" end
    for stnm in pairs(self.list) do
        local def = statedefs[stnm]
        do_callbacks(playerstates[self.playername], def[funcs], stnm)
        end
end

-- Displays a HUD message when states change
-- #TODO: Add a player setting to shut it off?
local function label_notify(self, state, old_sev, old_label)
    local new_sev = self:get_severity(state)
    local new_label = self:get_label(state)
    if new_label == nil and old_label == nil then return end

    local stbl = self.list[state] or {}
    local stdef = statedefs[state] or {}
    if not (stbl.warn == true or stbl.warn == nil and stdef.warn == true ) then
        return  -- Only notify on warn = true states!
    end

    local pname = self.playername
    if old_label == nil and new_label then
        EXILE.send_message(pname, "++ "..new_label, 2)
    elseif new_label == nil and old_label ~= nil then
        EXILE.send_message(pname, "-- "..old_label, 2)
    elseif new_sev > old_sev then
        EXILE.send_message(pname, "> "..new_label, 2)
    elseif new_sev < old_sev then
        EXILE.send_message(pname, "< "..new_label, 2)
    end
end

local startup_states = {}

function player_api.register_state(state_table)
    if not state_table.progress and not state_table.severity then
        state_table.severity = 0
    end
    statedefs[state_table.name] = state_table
    if state_table.startup == true then
        table.insert(startup_states, state_table.name)
    end
end

function player_api.is_valid_state(state)
    if statedefs[state] then return true end
end

local pstate = { -- state query/control object, one per player
    playername = nil,
    time_since_saved = 0,
    list = { -- states currently active, stored values:
        -- ["name"] = { progress = 0/nil, severity = 0/nil,
        --              timer = 0/nil, priority = 0/nil, label = "" }

        -- Non-basic states should have either a progress meter or a severity

        -- Any custom fields from outside Exile should start with _
    }
}

local function add_startup_states(state)
    local meta = core.get_player_by_name(state.playername):get_meta()
    for _, nm in ipairs(startup_states) do
        if not state:is(nm) then
            state:add(nm)
            -- Load from meta, if present, for backwards compatibility
            local mname = statedefs[nm].meta_store
            if mname then
                if meta:contains(mname) then
                    state:set_progress(nm, meta:get_int(mname))
                end
            end
        end
    end
end

-- Create an empty state for this player
local function empty_state(pname)
    local clean = table.copy(pstate)
    clean.playername = pname
    return clean
end
-- Clears existing states, as on death/respawn
local function blank_states(pname)
    local st = playerstates[pname]
    local meta = core.get_player_by_name(pname):get_meta()
    local newst = empty_state(pname)
    if st then -- Old state exists, so copy "persistent" states over
        for k, v in pairs(st.list) do
            if statedefs[k] and statedefs[k].persistent == true then
                newst.list[k] = v
            end
            if statedefs[k].meta_store then
                meta:set_string(statedefs[k].meta_store, "") -- Clear meta
            end
        end
    end
    add_startup_states(newst)
    playerstates[pname] = newst
    pstate.save_states(newst)
    update_all_effect_stacks(newst)
    do_all_callbacks(playerstates[pname])
end

-- Designed for internal use, these functions allow reading a player's states
--  to a table, and to reset a player to an earlier, stored state after entering
--  and exiting the tutorial
function player_api.set_all_states(pname, block)
    -- if no state "block" specified, just give a blank state
    if not block then blank_states(pname) return end

    playerstates[pname] = empty_state(pname)
    playerstates[pname].list = block
    add_startup_states(playerstates[pname])

    -- Store in meta for backward compat. Will be removed in the future
    local meta = core.get_player_by_name(pname):get_meta()
    for stnm, dat in pairs(playerstates[pname].list) do
        local def = statedefs[stnm]
        if not def then error("Cannot find state: "..stnm) end
        local metaname = def.meta_store
        if metaname and dat.progress then meta:set_string(stnm, dat.progress) end

        -- And do callbacks to update HUD/effect stacks etc
        do_callbacks(playerstates[pname], def.on_progress, stnm)
    end
end
function player_api.read_state_block(pname)
    local states = playerstates[pname]
    if not states then return end
    local saveout = {}
    local meta_states = {}

    for sname, dat in pairs(states.list) do
        if not statedefs[sname] then -- Not registered anymore?
            if dat.priority and dat.priority > 0 then
                saveout[sname] = dat -- Might be from a mod, keep it
            else
                states.list[sname] = nil -- No priority? Seems invalid, wipe it
            end
        else
            if statedefs[sname].priority > 0 then
                saveout[sname] = dat
                local mname = statedefs[sname].meta_store
                if mname then -- For player-meta backwards compatibility
                    meta_states[sname] = mname
                end
            end
        end
    end
    return saveout, meta_states
end


-- Load saved states on rejoin, or else create blank object
local function load_states(pname)
    if not storage:contains(pname.."_st") then blank_states(pname) return end

    local loaded = core.deserialize(storage:get(pname.."_st"))
    if loaded then player_api.set_all_states(pname, loaded)
    else
        blank_states(pname)
    end
end
-- Save out immediately, for important changes that can't be lost on a crash
function pstate.save_states(self)
    local player = core.get_player_by_name(self.playername)
    if not player then playerstates[self.playername] = nil return end

    local saveout, meta_save = player_api.read_state_block(self.playername)

    storage:set_string(self.playername.."_st", core.serialize(saveout))
    self.time_since_saved = 0

    -- Player meta backend for core stats, will be removed at a future date
    -- Allows characters to move to old versions cleanly, for tests/bisects/etc
    local meta = player:get_meta()
    for nm, mnm in pairs(meta_save) do
        local val = self:get_progress(nm)
        meta:set_string(mnm, val)
    end
end

-- Used to get the state object for a player, by name or by player object
function player_api.get_state_by_name(playername)
    local state = playerstates[playername]
    if not state then
        core.log('error', "No state found for "..playername)
        return table.copy(pstate) -- give 'em a blank so it don't crash I guess
    end
    return state
end
function player_api.get_state(player)
    local playername = player:get_player_name()
    return player_api.get_state_by_name(playername)
end

-- Used internally to determine the effects number displayed on the HUD icon
function player_api.get_warn_count(player)
    local state = playerstates[player:get_player_name()]
    if not state then return 0 end
    local count = 0
    for name, data in pairs(state.list) do
        local stdef = statedefs[name]
        if data.warn == true or (data.warn ~= false
                                 and stdef and stdef.warn == true) then
            count = count + 1
        end
    end
    return count
end

function player_api.insert_state_callback(stname, cbname, func)
    local stdef = statedefs[stname]
    if not stdef then
        error("Attempted to insert callback to non-existent state: "..stname)
    end
    local valid = { ["on_add"] = 1, ["on_clear"] = 1, ["on_timer"] = 1,
        ["on_raise"] = 1, ["on_lower"] = 1, ["on_progress"] = 1, }
    if not valid[cbname] then error("Inserting invalid callback name "..
                                    cbname.." to state "..stname) end
    -- No previous callback? Easy, done
    if not stdef[cbname] then  stdef[cbname] = func  return end
    -- Callback exists? That takes some doing
    if type(stdef[cbname]) == "function" then -- One function, make it a table
        local def = { stdef[cbname], func }
        stdef[cbname] = def
        return
    elseif type(stdef[cbname]) == "table" then -- Already a table, just add it
        table.insert(stdef[cbname], func)
        return
    end
    error("Could not insert "..cbname.." callback into state: "..stname)
end


--[[ -- Needs a way to run only on non-timer callbacks, IE add/clear/raise/lower
function player_api.register_on_group_change(groupname, func)
    for i = 1, #statedefs do
        if statedefs[i].groups and statedefs[i].groups[groupname] then
            goto found_group
        end
    end
    core.log("warning", "Registered a group function for non-existent group:"..
             groupname)
    ::found_group::
    if not group_callbacks[groupname] then
        group_callbacks[groupname] = {}
    end
    table.insert(group_callbacks[groupname], func)
end
]]--

local progress_to_severity -- forward declaration, see under Progress & Severity

local function clear_timer(self, state)
    local stdef = statedefs[state]
    if not stdef.timer and not stdef.timer_min then return end
    local curtimer = 0
    local maxtimer = stdef.timer
    if stdef.timer_min and stdef.timer_max then
        maxtimer = math.random(stdef.timer_min, stdef.timer_max)
    end
    self.list[state].timer = curtimer
    self.list[state].timer_max = maxtimer
end

-- Adds a new state, or clears / replaces existing one
--  Value is a progress or severity number, if one is needed
function pstate.add(self, state, prog, sev)
    local stdef = statedefs[state]
    if not stdef then
        error("Attempted to add unregistered state: "..tostring(state))
    end
    local progress, severity
    -- Load defaults if any
    progress = prog or stdef.progress
    severity = sev or stdef.severity
    if not progress and not severity then
        error("Added non-basic state with neither progress nor severity")
    end
    self.list[state] = { name = state, progress = progress, severity = severity,
                         priority = stdef.priority }
    label_notify(self, state, nil, nil)
    clear_timer(self, state)
    do_callbacks(self, stdef.on_add, state)
end
-- Create a simple state on-the-spot, without registering first
function pstate.add_basic(self, state, label, priority, severity)
    if type(priority) == "number" then
        priority = -1 * math.abs(priority) -- Don't save anything yet
    end
    if statedefs[state] then
        self.list[state] = table.copy(statedefs[state]) -- just clone it, lol
        return
    end
    statedefs[state] = { -- set up the basic state
        name = state, label = label, priority = priority or -1,
        severity = severity or 0
    }
    self.list[state] = table.copy(statedefs[state]) -- just clone it, lol
end

function pstate.is(self, state)
    if self.list and self.list[state] then return true else return false end
end

-- Change a state's current display priority
function pstate.priority(self, state, priority)
    self.list[state].priority = priority
end
-- Change the state's current label
function pstate.label(self, state, label)
    self.list[state].label = label or statedefs[state].label
end

function pstate.warn(self, state, value)
    if value ~= true and value ~= false and value ~= nil then
        error("Tried to set a player state warn setting to an invalid value:"..
              value)
    end
    self.list[state].warn = value
end

-- This switches on/off player variable effects from the effects_table entry
--  Handy if you want the table to only apply conditionally
function pstate.suppress(self, stname, hide)
    if hide == true then
        self.list[stname].suppress = true
        HEALTH.set_effect_stack(self.playername, stname, nil)
    else
        self.list[stname].suppress = nil
        change_effect_stack(self, stname)
    end
    -- #TODO: Call HEALTH.update_player_physics here?
    --        Maybe not desirable for slow metabolic changes?
end
function pstate.is_suppressed(self, stname) -- And read the current state
    if self.list[stname] and self.list[stname].suppress == true then
        return true
    end
end

--------------------------------------------------------------------------
-- Groups

-- Returns a list of all active states in the selected group name
function pstate.get_states_in_group(self, groupname)
    local out = {}
    for name in pairs(self.list) do
        local def = statedefs[name]
        if def and def.groups and def.groups[groupname] then
            table.insert(out, name)
        end
    end
    return out
end
-- Returns a number for the group value of a state, or 0 if not in group
function pstate.group_value(_self, statename, group)
    local def = statedefs[statename]
    if not def or not def.groups then return 0 end
    return def.groups[group] or 0
end
-- Reads "group:foo" and runs the func on all active "foo" states
-- "func" will be called with the state object, state names, and ... parameters)
function pstate.run_on_group(self, func, state, ...)
    if state:sub(1,6) ~= "group:" then return end
    state = state:sub(7)
    local active_state_names = self:get_states_in_group(state)
    for i = 1, #active_state_names do
        func(self, active_state_names[i], ...)
    end
    return true
end

--------------------------------------------------------------------------
-- Progress and severity

-- Translates any number into a severity number
-- If no number is specified, it checks the current progress
progress_to_severity = function (name, statetable, number)
    local stdef = statedefs[name]
    if not statetable.progress then
        -- better have one or t'other, pardner
        return statetable.severity or stdef.severity
    end
    if not number then
        number = statetable.progress
    end

    local threshold = stdef and stdef.threshold or def_thr
    local bottom = 1
    while threshold[bottom-1] do bottom = bottom -1 end
    local i = bottom
    while threshold[i] and number > threshold[i] do
        i = i + 1
    end
    return i
end

-- Gives a range for the current progress stage, from threshold to threshold
--  If at one end, takes the range of this step to the next for the missing edge
--  Returns nil for states without definitions or progress thresholds
local function progress_range(name, statetable, sev)
    if not sev then sev = statetable.severity end
    if not sev then sev = progress_to_severity(name, statetable) end
    if not sev then
        log("Attempted to get a progress range for a player state with "..
            "neither a progress nor a severity value: "..name)
        return 0, 0
    end

    local stdef = statedefs[name] -- definition
    local threshold = stdef and stdef.threshold or def_thr

    local top = threshold[sev]
    local bottom = threshold[sev-1]
    if not top then top = stdef.progress_max end -- We're at the top?
    if not top then -- No progress_max, so invent an upper cap
        local lower = threshold[sev - 2]
        top = bottom + (bottom - lower)
    end
    if not bottom then bottom = stdef.progress_min end -- At stage 0 or 1
    if not bottom then -- Without progress min & there's no lower end this time
        local higher = threshold[sev + 1]
        bottom = top - (higher - top)
    end
    local range = top - bottom
    return range, top, bottom
end

-- Change severity to a new absolute value, run callbacks
local function change_severity(self, statename, new_value)
    local stbl = self.list[statename]
    local stdef = statedefs[statename] -- definition
    if stbl.severity == new_value then return end

    local old_label =  self:get_label(statename)
    local old_value = self:get_severity(statename)

    stbl.severity = new_value

    label_notify(self, statename, old_value, old_label)

    if stdef and new_value == nil then -- Clear callbacks
        do_callbacks(self, stdef.on_clear, statename, old_value)
    elseif stdef and new_value > old_value then -- Raise callbacks
        do_callbacks(self, stdef.on_raise, statename, old_value)
    elseif stdef and new_value < old_value then -- Lower callbacks
        do_callbacks(self, stdef.on_lower, statename, old_value)
    end
    return true
end

function pstate.clear(self, state)
    if self:run_on_group(pstate.clear, state) then
        return true end
    if not self.list[state] then return end
    if statedefs[state].effect_tables then
        HEALTH.set_effect_stack(self.playername, state, nil)
    end
    change_severity(self, state, nil)
    self.list[state] = nil
    return true
end


function pstate.get_severity(self, state)
    local stdef = statedefs[state] -- definition
    local stbl = self.list[state] -- current state table

    local out = stbl.severity
        or progress_to_severity(state, stbl)
        or stdef.severity
        or 0
    return out
end

-- Returns a text label version of severity, will return "" for nil
function pstate.read_severity(self, state)
    -- get state's definition to get defined severities if any
    local stdef = statedefs[state]
    -- if I have a severity_txt table, return proper severity string
    if stdef and stdef.severity_txt then
        -- check what stage of severity has currently the player
        local stbl = self.list[state] or {}
        local sev = stbl.severity or progress_to_severity(state, stbl)
        -- if there is a label for it, return it
        local label = stdef.severity_txt[sev]
        if label then return label end
    end
    -- if no severity_txt defined or we couldn't find label above, return ""
    return ""
end

local function cap_progress(self, state)
    local def = statedefs[state]
    local stbl = self.list[state]
    if def.min_progress and stbl.progress < def.min_progress then
        stbl.progress = def.min_progress
        return true
    end
    if def.max_progress and stbl.progress > def.max_progress then
        stbl.progress = def.max_progress
        return true
    end
end

-- +/- adjustment to progress. raises or lowers severity at thresholds
-- For convenience, this will add the state to the player if he doesn't have it
-- Returns true if the change was wholly made without reaching the progress
--  cap, false if the cap was hit
function pstate.add_progress(self, state, adjustment)
    if adjustment == 0 then return true end

    if self:run_on_group(pstate.add_progress, state, adjustment) then
        return true end

    local stbl = self.list[state]
    if not stbl then
        self:add(state)
        stbl = self.list[state]
    end
    if not stbl.progress then
        core.log("error",
                 "Tried to alter progress on a severity-only state:"..state)
        return
    end
    local old_pr = stbl.progress
    local sev = progress_to_severity(state, stbl)
    stbl.progress = stbl.progress + adjustment
    local capped = cap_progress(self, state)
    local newsev = progress_to_severity(state, stbl)
    if sev ~= newsev then
        change_severity(self, state, newsev)
    end

    do_callbacks(self, statedefs[state].on_progress, state, old_pr)
    return not capped
end
function pstate.remove_progress(self, state, adjustment)
    adjustment = adjustment * -1
    return pstate.add_progress(self, state, adjustment)
end
function pstate.get_progress(self, state)
    local stbl = self.list[state]
    return stbl.progress
end

function pstate.set_progress(self, state, new_pr)
    if self:run_on_group(pstate.set_progress, state, new_pr) then
        return true end

    local stbl = self.list[state]
    if not stbl then   self:add(state, new_pr)  return  end
    local old_pr = stbl.progress
    if not old_pr then
        stbl.progress = new_pr
        return true
    end
    if old_pr == new_pr then return true end -- nothing to do, else
    pstate.add_progress(self, state, new_pr - old_pr) -- change, do callbacks
    return true
end


-- Raises progress immediately by one severity level
-- Or just bumps severity up by one
-- Returns true if severity was changed, false if the change was disallowed
function pstate.raise_severity(self, state)
    if self:run_on_group(pstate.raise_severity, state) then
        return true end

    local stbl = self.list[state] -- current state table
    if not stbl then
        self:add(state)
        stbl = self.list[state]
    end

    local stdef = statedefs[state]
    -- No definition/threshold? Just arbitrarily bump up severity 1 point, then
    if not stdef or not stdef.threshold then
        if not stbl.severity then return end
        stbl.severity = stbl.severity + 1
        return true end

    local old_sev = stbl.severity or stdef.severity
        or progress_to_severity(state, stbl)
    if not old_sev then return end
    local new_sev = old_sev + 1

    if new_sev > ( #stdef.threshold + 1 ) then
        return -- Max, no change
    end

    local diff = progress_range(state, stbl, new_sev)
    self:add_progress(state, diff)
    return true
end
function pstate.lower_severity(self, state)
    if self:run_on_group(pstate.lower_severity, state) then
        return true end

    local stbl = self.list[state] -- current state table
    if not stbl then return end

    local stdef = statedefs[state]

    -- No definition/threshold? Just arbitrarily drop down severity 1 point, then
    if not stdef or not stdef.threshold then
        if not stbl.severity then return end
        stbl.severity = stbl.severity - 1
        return true end

    local old_sev = stbl.severity or progress_to_severity(state, stbl)
    if not old_sev then return end
    if not stdef.threshold[old_sev] then return end -- hit the bottom

    local diff = progress_range(state, stbl, old_sev)
    self:add_progress(state, diff * -1 )
    return true
end

function pstate.set_severity(self, state, new_value)
    local stbl = self.list[state] -- current state table
    local stdef = statedefs[state]
    if not stdef or not stbl.severity and not stdef.threshold then
        change_severity(self, state, new_value)
        return true
    end
    local severity = stbl.severity or stdef.severity
        or progress_to_severity(state, stbl)
    if not severity then
        log("Attempted to set severity of "..state.." to nil")
        return false
    end
    if not new_value then change_severity(self, state) return true end

    stbl.severity = severity -- load defaults into the pstate table
    local count = 0 -- sanity check
    while count < max_raise_count and new_value > stbl.severity do
        self:raise_severity(state)
        count = count + 1
    end
    while count < max_raise_count and new_value < stbl.severity do
        self:lower_severity(state)
        count = count + 1
    end
    return true
end

--------------------------------------------------------------------------
-- Labels and display

-- Retrieve the label out for a string, can return nil if no label should show!
-- Also returns label priority as a second return value
function pstate.get_label(self, name)
    local stdef = statedefs[name]
    if not stdef then return nil end

    local statetbl = self.list[name] or {}
    local sev = statetbl.severity
        or progress_to_severity(name, statetbl)
        or 0
    local pri = math.abs(statetbl.priority or statedefs[name].priority) or -1

    local label = statetbl.label or ( stdef and stdef.label )
    local sevname = self:read_severity(name, sev)
    if not label then return nil end
    if label ~= "-" and label ~= "" then return label.." "..sevname, pri end
    if (label == "-" or label == "") and sevname ~= "" then
        return sevname, pri
    end
end

-- Reads out labels of all states, sorted so major before minor before info
-- Used for final display on character tab
-- Returns a list of strings
function pstate.read_labels(self)
    local list_info = {}
    local list_minor = {}
    local list = {}
    local pri_order = { list_info, list_minor, list }

    for name in pairs(self.list) do
        local label, pri = self:get_label(name)
        if label then table.insert(pri_order[pri], label)
        end
    end

    for i = 1, #list_minor do
        table.insert(list, list_minor[i])
    end
    for i = 1, #list_info do
        table.insert(list, list_info[i])
    end
    return list
end

--------------------------------------------------------------------------
-- Game state events

core.register_on_newplayer(function(player)
        local pname = player:get_player_name()
        blank_states(pname)
end)

core.register_on_joinplayer(function(player, _lastlogin)
        local pname = player:get_player_name()
        load_states(pname)
end)

core.register_on_dieplayer(function(player)
        local pname = player:get_player_name()
        blank_states(pname)
end)

core.register_on_leaveplayer(function(player)
        player_api.get_state(player):save_states()
        playerstates[player:get_player_name()] = nil
end)

core.register_on_shutdown(function()
        for _, player in pairs(core.get_connected_players()) do
            player_api.get_state(player):save_states()
        end
end)

--------------------------------------------------------------------------
-- Timer handling

local second = 0
local function player_state_timer(dtime)
    second = second + dtime
    if second < 1 then return end
    -- Loop over all player states
    for _,state in pairs(playerstates) do
        for stname, data in pairs(state.list) do
            local stdef = statedefs[stname]
            if data.timer and stdef and stdef.on_timer then
                data.timer = data.timer + second
                if not data.timer_max then -- Compat for old testing chars
                    clear_timer(state, stname)
                end
                if data.timer > data.timer_max then
                    do_callbacks(state, stdef.on_timer, stname)
                    if stdef.timer_min and stdef.timer_max then
                        data.timer_max = math.random(stdef.timer_min,
                                                     stdef.timer_max)
                    end
                    data.timer = 0
                end
            end
        end
        if state.time_since_saved >= time_until_save then
            state:save_states()
        end
        state.time_since_saved = state.time_since_saved + 1
    end
    second = 0
end
core.register_globalstep(player_state_timer)

--------------------------------------------------------------------------
-- Debug commands

if core.settings:get_bool("exile_debug") ~= true then return end
local function show(pname, ...)
    local fs = table.concat(
        {
            "formspec_version[5]",
            "size[9,8]",
            "hypertext[0.5,1;8,5;statecmd_output;",
            ...
    })
    core.show_formspec(pname, "statecmd_output", fs)
end

local function state_check(name, param, caller)
        local st = player_api.get_state_by_name(name)
        if not caller then caller = name end
        if param == "" then
            show(caller, dump(st.list) ..
                 "\n\n Effect stacks: \n".. dump(HEALTH.get_effect_stacks(name)))
            return true, "Dumped all states for "..name
        end
        local stname, change = unpack(param:split(" ", false, 1))
        local not_group = ( stname and stname:sub(1,6) ) ~= "group:"
        if not statedefs[stname] and not_group then
            return false, "No such state: "..stname
            end
        local out ;  local text = "No effect"

        if change == "def" then
            show(caller, dump(statedefs[stname]))
            return true, "Dumped "..stname.." definition"

        elseif change == "raise" then
            out = st:raise_severity(stname)
            if out then text = "Raised severity of "..stname end

        elseif change and change:sub(1,3) == "add" then
            local amt = tonumber(change:sub(4))
            if amt == nil and not st:is(stname) then
                st:add(stname)
                return true, "Added "..stname
            end
            if type(amt) ~= "number" then return false, "Must be a number" end
            st:add_progress(stname, tonumber(amt))
            return true, "Added "..tostring(amt).." progress to "..stname

        elseif change and change:sub(1,3) == "set" then
            local amt = tonumber(change:sub(4))
            if type(amt) ~= "number" then return false, "Must be a number" end
            st:set_progress(stname, amt)
            return true, "Set progress of "..stname.." to "..amt

        elseif not st:is(stname) and not_group then
            return false, "That state is not active for "..name

        elseif not change or change == "" or change == "show" then
            local stbl = st.list[stname]
            local def = statedefs[stname]
            local output =  dump(stbl)
            if def.effect_tables and stbl.suppress ~= true then
                local sev = st:get_severity(stname)
                output = table.concat({ output,
                        "\n\nEffect stack for severity ",sev," : ",
                        dump(def.effect_tables[sev]) })
            end
            show(caller, output)
            return true, "State "..stname.." contents dumped"

        elseif change:sub(1,3) == "sub" then
            local amt = tonumber(change:sub(4))
            if type(amt) ~= "number" then return false, "Must be a number" end
            st:remove_progress(stname, tonumber(amt))
            return true, "Removed "..tostring(amt).." progress from "..stname

        elseif change == "range" then
            local sev = st:get_severity(param)
            local sevname = st:read_severity(param)
            local hi,lo = progress_range(param, st.list[param])
            return true, "Progress range for severity "..tostring(sev)..
                " : "..sevname..
                "\n Current range: "..tostring(lo).." to "..tostring(hi)

        elseif change == "clear" then
            out = st:clear(stname)
            if out then text = "Cleared "..stname end

        else
            out = st:lower_severity(stname)
            if out then text = "Lowered severity of "..stname end
        end
        return out, text
end

    core.register_chatcommand("stateme", {
    description = "Show/Raise/lower/clear a state's current level.",
    privs = { debug = true },
    params = "<statename> <raise/clear/lower/add #/ sub #/def/range/[show]>",
    func = state_check
    })

    core.register_chatcommand("state", {
    description = "Show/Raise/lower/clear a state's current level on a player.",
    privs = { debug = true },
    params = "<player> <statename> <raise/clear/lower/add #/ sub #/def/range/[show]>",
    func = function(name, param)
        local pname, remainder = unpack(param:split(" ", false, 1))
        local player = core.get_player_by_name(pname or "")
        if not player then return false, "No such player: "..(pname or "") end
        state_check(pname, remainder or "", name)
    end
    })

--------------------------------------------------------------------------
-- Testing

if not core.settings:has("exile_test_states") then return end

    local function test_raise(_self)
        print("raise callback")
    end
    local function test_lower(_self)
        print("lower callback")
    end
    local function test_clear(_self)
        print("clear callback")
    end
    local function test_timer(self, state, old_value, dtime)
        print("timer callback ",old_value, " : ",dtime)
        local sup = self.list[state].suppress
        self:suppress(state, sup ~= true )
        if sup == true then print("JUMP GOOD") else print("Normal hop") end
        HEALTH.update_player_physics(core.get_player_by_name(self.playername))
    end

    player_api.register_state({
        name = "full_test",
        priority = 2,
        -- optional entries below
        threshold = { [0] =  33, 66 }, progress = 0,
        label = ("Full Test"),
        severity_txt = {
            [0] = "1/3", "2/3", "3/3" },
        on_raise = test_raise, on_lower = test_lower, on_clear = test_clear,
        on_timer = test_timer,
        groups = { ["test"] = 1 },
        timer_min = 10, timer_max = 20,
        effect_tables = { [1] = { ["j"] = 100 } }
    })

    core.register_chatcommand("teststate", {
    description = "Add test states to yourself",
    privs = { debug = true },
    func = function(name, _param)
        local st = player_api.get_state_by_name(name)
        st:add_basic("basic_test", "Basic Test", -1, 0)
        st:add("full_test", 50)
    end
    })

    core.register_chatcommand("state_sev", {
    description = "set severity of a state",
    privs = { debug = true },
    func = function(name, param)
        local st = player_api.get_state_by_name(name)
        local stname, val = unpack(param:split(" ", false, 1))
        if not st:is(stname) then return false, "No such state: "..stname end
        val = tonumber(val)
        if not val then return false, "Not a valid severity number" end
        local retval = st:set_severity(stname, val)
        if retval == false then return retval, "Failed"
        else return retval, "Success. "..
                stname.." is now "..st:get_severity(stname)
        end
    end
    })

--[[
local modpath = core.get_modpath(core.get_current_modname())
loadfile(modpath.."/test-states.lua")(statedefs)
]]--
