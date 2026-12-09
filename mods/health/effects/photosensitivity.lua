----------------------------------

local random = math.random
-- Internationalization
local S = HEALTH.S

-- #TODO: replace the sun check with player environment info we gather elsewhere
local function photosens_sun_effect(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local pos = player:get_pos()
    pos.y = pos.y + 0.8

    local light = core.get_node_light(pos) or 0
    -- No effect unless you're in sunlight
    if light < 13 and not state:is_suppressed(stname) then
        state:warn(stname, false) -- Don't display on HUD icon, 'cause who cares?
        state:suppress(stname, true)
        -- Take effect immediately. Ah, that's better!
        HEALTH.update_player_physics(player)
        return
    end

    local sev = state:get_severity(stname)
    if not sev or sev == 0 then return end
    if sev > 1 then state:warn(stname, true) else
        state:warn(stname, false)
        if state:is_suppressed(stname) then
            state:suppress(stname, false)
            -- Take effect immediately. Ow, it burns!
            HEALTH.update_player_physics(player)
        end
    end


    return true
end
local function photosens_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end

    -- only progresses downward
    if random() > 0.25 then state:remove_progress(stname, random(1, 3)) end

    if not photosens_sun_effect(state, stname) then return end

    local sev = state:get_severity(stname)
    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end

    if     sev == 1 then HEALTH.stagger(player, stname, "minor")
    elseif sev == 2 then HEALTH.stagger(player, stname, "minor2x")
    elseif sev == 3 then HEALTH.stagger(player, stname, "minor3x")
    elseif sev == 4 then HEALTH.stagger(player, stname, "minor4x")
    end
end

player_api.register_state({
    name = "photosensitivity",
    priority = 2,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = { [0] = 0, 25, 50, 75 },
    label = S("Photosensitivity"),

    on_add = photosens_sun_effect,
    on_raise = photosens_sun_effect,
    on_lower = photosens_sun_effect,
    on_clear = function(state)
        HEALTH.set_effect_stack(state.playername,"photosensitivity", nil)
    end,
    on_timer = photosens_on_timer,

    timer_min = 12, timer_max = 24,

    effect_tables = {
        { ["r"] = -9,  ["l"] = -3 },
        { ["r"] = -12, ["l"] = -6 },
        { ["r"] = -24, ["l"] = -9 },
        { ["r"] = -48, ["l"] = -12 },
    },

    severity_txt = {
        S("(mild)"), S("(moderate)"), S("(severe)"), S("(extreme)")
    },

})
