local random = math.random
-- Internationalization
local S = HEALTH.S

-- Parasites manages its lone effect stack manually, in on_add/on_clear
local function iparasites_on_add(state, stname, _previous_severity)
    local stats = { recover_rate = -2, hunger_rate = -6 }
    HEALTH.set_effect_stack(state.playername, stname, stats)
end
local function iparasites_on_timer(state, stname)
    if not state:is(stname) then return end -- Cleared elsewhere
    if state:get_severity(stname) < 1 then state:clear(stname) return end
    if random() < 0.05 then -- chance to reveal it, avg 1 day to spot symptoms
        state.list[stname].label = S("Intestinal Parasites")
        state:warn(stname, true)
    end
    if random() < 0.001 then -- and the chance to recover on your own w/o meds
        state:clear(stname) -- .001 averages to 50 days, hope you got medicine
    end
end

player_api.register_state({
    name = "intestinal_parasites",
    priority = 1,
    severity = 1,
    --label = S("Intestinal Parasites"),
    severity_txt = { "", "", "", "" }, -- blank #TODO: remove default sev_txt?
    groups = { ["meta-stim"] = 1 },

    on_add = iparasites_on_add,
    on_clear = function(state, name)
        HEALTH.set_effect_stack(state.playername, name, nil)
    end,
    on_timer = iparasites_on_timer,

    timer = 60,
})

-- Restore HEALTH.effects_stack, until we're ready do away with it
core.register_on_joinplayer(function(player)
        local st = player_api.get_state(player)
        local stname = "intestinal_parasites"
        if st:is(stname) then
            iparasites_on_add(st, stname)
        end
end)
