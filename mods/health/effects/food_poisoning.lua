local random = math.random
-- Internationalization
local S = HEALTH.S

local function food_poison_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end
    -- small chance of getting worse, otherwise recover (-5 to +2 progress)
    if random() > 0.33 then state:add_progress(stname, random(1, 5) - 4) end

    if sev == 1 and random() < .33 then HEALTH.vomit(player, stname, "minor")
    elseif sev == 2 and random() < .66 then HEALTH.vomit(player, stname, "worse")
    elseif sev == 3 then
        HEALTH.vomit(player, stname, "severe")
        HEALTH.stagger(player, stname, "worse")
    elseif sev == 4 then
        HEALTH.vomit(player, stname, "crippling")
        HEALTH.stagger(player, stname, "worse")
    end

    local temp = state:get_progress("body_temp")
    if  ( sev == 2 and temp < 42 ) or
        ( sev == 3 and temp <= 42) then

        state:add_progress("body_temp", random(2,3))
    end

end

player_api.register_state({
    name = "food_poisoning",
    priority = 1,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = {  25, 50, 75 },
    label = S("Food poisoning"),
    warn = true,
    groups = { ["meta-stim"] = 1 },

    on_clear = function(state)
        HEALTH.set_effect_stack(state.playername, "food_poisoning", nil)
    end,
    on_timer = food_poison_on_timer,

    timer_min = 3, timer_max = 6,

    effect_tables = {
        [1] = { ["r"] = -1, ["m"] = -2, ["j"] = -2 },
        [2] = { ["r"] = -2, ["m"] = -4, ["j"] = -4 },
        [3] = { ["r"] = -4, ["m"] = -20, ["j"] = -20 },
        [4] = { ["r"] = -8, ["m"] = -30, ["j"] = -30 },
    }
})
