----------------------------------

local random = math.random
-- Internationalization
local S = HEALTH.S

local function hepatox_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end

    local sev = state:get_severity(stname)
    -- only progresses downward
    if random() > 0.25 then state:remove_progress(stname, random(1, 3)) end

    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end

    if random() >= 0.3 then return end -- a chance to do nothing this tick

    if sev == 1 then
        HEALTH.vomit(player, stname, { 2, 6, 0.75, 3, 1, 2, 5, 10 })
        --damage
        if random()<0.05 then HEALTH.organ_failure(player, stname, "crippling") end
    elseif sev == 2 then
        HEALTH.vomit(player, stname, { 5, 10, 0.75, 3, 1, 5, 10, 20 })
        --damage
        if random()<0.25 then HEALTH.organ_failure(player, stname, "crippling") end
    elseif sev == 3 then
        HEALTH.vomit(player, stname, { 10, 20, 0.75, 3, 1, 5, 20, 40 })
        --damage
        if random()<0.5 then HEALTH.organ_failure(player, stname, "crippling") end
    elseif sev == 4 then
        HEALTH.vomit(player, stname, { 10, 20, 0.75, 3, 2, 10, 40, 60 })
        --damage
        HEALTH.organ_failure(player, stname, "crippling")
    end
end

player_api.register_state({
    name = "hepatotoxicity",
    priority = 2,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = { [0] = 0, 25, 50, 75 },
    warn = true,
    label = S("Hepatotoxicity"),

    on_clear = function(state)
        HEALTH.set_effect_stack(state.playername,"hepatotoxicity", nil)
    end,
    on_timer = hepatox_on_timer,

    timer_min = 6, timer_max = 12,

    effect_tables = {
        { ["m"] = -7,  ["j"] = -7,  ["r"] = -7,  ["l"] = -1 },
        { ["m"] = -15, ["j"] = -15, ["r"] = -15, ["l"] = -3 },
        { ["m"] = -30, ["j"] = -30, ["r"] = -30, ["l"] = -6 },
        { ["m"] = -30, ["j"] = -60, ["r"] = -60, ["l"] = -6 },
    },

    severity_txt = {
        S("(mild)"), S("(moderate)"), S("(severe)"), S("(extreme)")
    },

})
