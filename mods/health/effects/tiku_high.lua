----------------------------------
--Tiku Stimulants
--[[
    effect_name = "Tiku High"
    For a crazy drug fueled bender, with a chance of losing control of it.
    Extreme is an overdose

]]--

local random = math.random
-- Internationalization
local S = HEALTH.S

local function tiku_on_raise_lower(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or sev == 0 then return end

    local meta = player:get_meta()
    local max_drunk = meta:get_int("max_hangover") or 0
    if max_drunk < sev then meta:set_int("max_hangover", sev) end

end
local function tiku_high_on_timer(state, stname)
    local audio = {
        [1] = {  1,  3, 3, 10, 0.01, 0.02, ["chance"] = 0.1 },
        [2] = {  1 , 3, 3, 10, 0.01, 0.02, ["chance"] = 0.3 },
        [3] = { 30, 60, 0.4, 1, 0.5, 4, ["chance"] = 1 },
        [4] = { 30, 60, 0.5, 1, 1, 4, ["chance"] = 1 },
    }

    local player = core.get_player_by_name(state.playername)
    if not player then return end

    local sev = state:get_severity(stname)
    -- small chance of getting worse, otherwise recover (-3 to +1 progress)
    if random() > 0.25 then state:add_progress(stname, random(1, 5) - 4) end

    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end

    if sev <= 0 then return end

    if random() < audio[sev].chance then
        HEALTH.auditory_hallucination(player, stname, unpack(audio[sev]))
    end

    local temp = state:get_progress("body_temp")
    if  ( sev == 2 and temp < 38 and random() < 0.3 ) or
        ( sev == 3 and temp <= 38 and random() < 0.6 ) then

        state:add_progress("body_temp", random(2,3))
    elseif sev == 4 and temp <= 43 then
        state:add_progress("body_temp", random(2,4))
    end

    if sev == 3 then
        HEALTH.stagger(player, stname, "worse")
    elseif sev == 4 then
        HEALTH.stagger(player, stname, "crippling")
        --vomit chance
        if random()<0.75 then
            HEALTH.vomit(player, stname, "minor" )
        end
        --damage
        if random()<0.33 then
            HEALTH.organ_failure(player, stname, "minor")
        end
    end
end

player_api.register_state({
    name = "tiku_high",
    priority = 1,
    severity = 0, progress = 0, min_progress = 0,
    threshold = {  [0] = 10, 40, 60, 80 }, -- no effects on 0, tailing off
    warn = true,
    label = S("Tiku High"),

    on_add = tiku_on_raise_lower,
    on_raise = tiku_on_raise_lower,
    on_lower = tiku_on_raise_lower,
    on_clear = function(state)
        local player = core.get_player_by_name(state.playername)
        local max_drunk = player:get_meta():get_int("max_hangover") or 0
        HEALTH.add_new_effect(player, {"hangover", max_drunk })
    end,
    on_timer = tiku_high_on_timer,

    timer_min = 3, timer_max = 6,

    effect_tables = {
        { ["r"] = 6, ["h"] = -2, ["m"] = 24, ["j"] = 12 },
        { ["r"] = 12, ["h"] = -4, ["m"] = 36, ["j"] = 24 },
        { ["r"] = 24, ["h"] = -8, ["m"] = 48, ["j"] = 45 },
        { ["r"] = 24, ["h"] = -8, ["m"] = -5, ["j"] = -5 },
    },

    -- Text labels (translation strings), nil entries will just be blank
    severity_txt = {
        S("(mild)"), S("(moderate)"), S("(severe)"), S("(extreme)")
    }, -- (Follows threshold levels, ie "who cares" is 0-20. "extreme" is 81+)

})
