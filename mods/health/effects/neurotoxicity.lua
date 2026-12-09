----------------------------------

local random = math.random
-- Internationalization
local S = HEALTH.S

local function neurotox_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end

    local sev = state:get_severity(stname)
    -- only progresses downward
    if random() > 0.25 then state:remove_progress(stname, random(1, 3)) end

    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end

    if sev == 1 then HEALTH.stagger(player, stname, {10, 15, 0.3, 1, 4})
    elseif sev == 2 then
        --major staggering
        HEALTH.stagger(player, stname, {20, 30, 0.3, 1, 4})
        --damage
        if random()<0.05 then
            HEALTH.organ_failure(player, stname, "severe")
        end
    elseif sev == 3 then
        --major staggering
        HEALTH.stagger(player, stname, {50, 60, 0.3, 1, 4})
        --damage
        if random()<0.25 then
            HEALTH.organ_failure(player, stname, "severe")
        end
    elseif sev == 4 then
        --major staggering
        HEALTH.stagger(player, stname, {50, 60, 0.3, 1, 4})
        --damage
        HEALTH.organ_failure(player, stname, "severe")
    end
end

player_api.register_state({
    name = "neurotoxicity",
    priority = 2,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = { [0] = 0, 25, 50, 75 },
    warn = true,
    label = S("Neurotoxicity"),

    on_clear = function(state)
        HEALTH.set_effect_stack(state.playername,"neurotoxicity", nil)
    end,
    on_timer = neurotox_on_timer,

    timer_min = 6, timer_max = 12,

    effect_tables = {
        { ["m"] = -7, ["j"] = -7 },
        { ["m"] = -15, ["j"] = -15 },
        { ["m"] = -30, ["j"] = -30 },
        { ["m"] = -30, ["j"] = -30 },
    },

    severity_txt = {
        S("(mild)"), S("(moderate)"), S("(severe)"), S("(extreme)")
    },

})
