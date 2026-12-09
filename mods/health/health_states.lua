-- Internationalization
local S = HEALTH.S

HEALTH.internal_temp_table = {
    [0] = { h_adj = 0, r_adj = 0, mov_adj = 0 },
    --37-38: normal
    [1] = { h_adj = -4, r_adj = -8, mov_adj = -20 },
    --32-36: hypothermia. penalty
    --38-43: hyperthermia. penalty.
    [2] = { h_adj = -8, r_adj = -32, mov_adj = -40 },
    --26-31: severe hypo. penalty no heal
    --43-47: severe heat stroke. penalty no heal
    [3] = { h_adj = -16, r_adj = -64, mov_adj = -80 },
    --<27 death
    -->47 death
    [4] = { h_adj = -10000, r_adj = -10000, mov_adj = -10000 }
    --immediate death
}

local body_on_change = function(state, stname, old)
    local sev = state:get_severity(stname)
    if not sev or sev == old then return end -- no change
    if sev < 0 then
        state:label(stname, S("Hypothermia"))
    elseif sev > 0 then
        state:label(stname, S("Hyperthermia"))
    elseif sev == 0 then
        state:label(stname)
    end
end
local function body_on_timer(state, stname)
    local sev = state:get_severity(stname)
    if not sev then return end
    if sev < 0 then -- Themoregulation,  move toward normal temp
        state:add_progress(stname, 1) -- Should it cost a point of energy?
    elseif sev > 0 then
        state:add_progress(stname, -1)
    elseif sev == 0 then
        state:set_progress(stname, 37)
    end
end

local body = {
    [ 1] = { ["l"] =  -4, ["r"] =  -8, ["m"] = -20 },
    [ 2] = { ["l"] =  -8, ["r"] = -32, ["m"] = -40 },
    [ 3] = { ["l"] = -17, ["r"] = -64, ["m"] = -80 },
    [ 4] = { ["l"] = -10000, ["r"] = -10000, ["m"] = -10000 }, }

player_api.register_state({
        name = "body_temp",
        priority = 1, severity = 0, progress = 37, -- Default 0/37 degrees
        threshold = { -- Degrees celsius
            [-4] = 0, [-3] = 26, [-2] = 31, [-1] = 36, [0] = 38,
            [1] = 43, [2] = 47, [3] = 100, }, -- sev 4 = 100+, get cooked nerd
        groups = { ["core_stat"] = 1 },
        meta_store = "temperature",

        on_raise = body_on_change,
        on_lower = body_on_change,
        on_timer = body_on_timer,

        timer = 60, startup = true,

        effect_tables = {
            [-4] = body[4], [-3] = body[3], [-2] = body[2], [-1] = body[1],
            [0] = {},
            [ 1] = body[1], [ 2] = body[2], [ 3] = body[3], [ 4] = body[4],
        },
})

player_api.register_state({
        name = "energy",
        priority = 1,
        progress = 1000, min_progress = 0, max_progress = 1000,
        meta_store = "energy",
        groups = { ["core_stat"] = 1 },
        timer = 60, startup = true,

        threshold = { [0] =  1, 200, 400, 600, 700, 800 }, -- default * 10

        label = "-", -- Display severity only
        severity_txt = {
            [0] = S("Exhausted"), -- At 0-1
            S("Exhausted"), -- 2-200
            S("Weary"), -- 201-400
            S("Tired"), -- 401-600
            "", "", S("Well-rested") }, -- 601-700, 701-800, 800-1000

        effect_tables = {
            [0] = { -- energy = 0-1, #TODO: make player collapse somehow
              ["m"] = -60, ["j"] = -40, ["t"] = -12, ["h"] = -24, ["l"] = -1 },
            { ["m"] = -30, ["j"] = -20, ["t"] =  -4, ["h"] =  -8, ["l"] = -1 },
            { ["m"] = -15, ["j"] = -10, ["t"] =  -3, ["h"] =  -4 }, -- < 400
            { ["m"] =  -7, ["j"] =  -5, ["t"] =  -2, ["h"] =  -2 }, -- < 600
            { ["h"] =  -1 }, -- < 700
            {}, -- < 800
            { ["m"] =  15, ["j"] =  15, ["l"] =  2 }, -- > 800
        }
})

player_api.register_state({
        name = "hunger",
        priority = 1,
        progress = 1000, min_progress = 0, max_progress = 1000,
        meta_store = "hunger",
        groups = { ["core_stat"] = 1 },
        timer = 60, startup = true,

        threshold = { [0] =  1, 200, 400, 600, 800 }, -- default * 10

        label = "-", -- Display severity only
        severity_txt = { [0] = S("Starving"), S("Emaciated"), S("Thin"), "", "", S("Well-fed") },

        effect_tables = {
            [0] = { ["m"] = -30, ["j"] = -30, ["l"] = -12, ["r"] = -10, },
            [1] = { ["m"] = -20, ["j"] = -20, ["l"] =  -2, ["r"] =  -2, },
            [2] = { ["m"] = -10, ["j"] = -10, ["l"] =  -1, ["r"] =  -1, },
            [3] = { ["m"] = -20, ["j"] = -20,  },
            [5] = { ["m"] =   1, ["j"] =   1, ["l"] =   1, ["r"] =   2, },
        },
})

player_api.register_state({
        name = "thirst",
        priority = 1,
        progress = 100, min_progress = 0, max_progress = 100,
        meta_store = "thirst",
        groups = { ["core_stat"] = 1 },
        timer = 60, startup = true,

        threshold = { [0] = 1, 20, 40, 60, 80 },

        label = "-", -- Display severity only
        severity_txt = { [0] = S("Dying of thirst"), -- 0-1
            S("Parched"), -- 2-20
            S("Very thirsty"), -- 21-40
            S("Thirsty"), "", "" }, -- 40-60, 60-80, 80-100

        effect_tables = {
            [0] = { ["m"] = -30, ["j"] = -30, ["l"] = -12, ["r"] = -10 }, -- 1
            [1] = { ["m"] = -20, ["j"] = -20, ["l"] =  -2, ["r"] =  -2 }, -- 20
            [2] = { ["m"] = -10, ["j"] = -10, ["l"] =  -1, ["r"] =  -1 }, -- 40
            [3] = { ["m"] =  -1, ["j"] =  -1, }, -- 60
            [5] = { ["m"] =   1, ["j"] =   1, ["l"] =   1, ["r"] =   2 }, -- 100
        },
})

player_api.register_state({
        name = "resting",
        priority = 1,
        label = S("Resting"), -- Display severity only
        severity = 2,
        severity_txt = { [0] = S("(Shivering)"), S("poorly"), "",
            S("comfortably"), S("(Sweating)") },
})
