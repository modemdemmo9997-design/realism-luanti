local random = math.random
-- Internationalization
local S = HEALTH.S

local function hangover_on_change(state, stname, _previous_severity)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)

    if sev > 2 then state:warn(stname, true) else
        state:warn(stname, false)
    end
end

local function hangover_on_add(state, stname)
    local player = core.get_player_by_name(state.playername)
    player:get_meta():set_string("max_hangover", "")
    hangover_on_change(state, stname)
end

local function hangover_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end
    -- Slow downward progress
    if random() > 0.5 then state:add_progress(stname, random(1, 3) * -1) end

    if sev == 3 then HEALTH.stagger(player, stname, "worse")
    elseif sev == 4 then HEALTH.stagger(player, stname, "worse")
    end
end

player_api.register_state({
    name = "hangover",
    priority = 1,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = {  25, 50, 75 },
    label = S("Hangover"),
    groups = { ["meta-stim"] = 1 },

    on_add = hangover_on_add,
    on_raise = hangover_on_change,
    on_lower = hangover_on_change,
    on_timer = hangover_on_timer,

    timer_min = 4, timer_max = 8,

    effect_tables = {
        [1] = { ["m"] = -2, ["j"] = -2 },
        [2] = { ["m"] = -4, ["j"] = -4 },
        [3] = { ["m"] = -6, ["j"] = -6 },
        [4] = { ["m"] = -8, ["j"] = -8 },
    }
})
