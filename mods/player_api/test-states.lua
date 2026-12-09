local statedefs = ...

local function test_raise(self, ...)
    print("raise callback")
    print(dump(self), dump(...))
end
local function test_lower(_self)
    print("lower callback")
end
local function test_clear(_self)
    print("clear callback")
end
local function test_timer(_self)
    print("timer callback")
end

local test_states = { "testA", "testB", "testC", "testD", "basic_test" }
local prog_results = {
    ["progress"]    = { 40,     60,     "nil",   "nil",   "nil" },
    ["progress_up"] = { 50,     70,     "nil",   "nil",   "nil" },
    ["progress_dn"] = { 30,     50,     "nil",   "nil",   "nil" },
    ["severity"]    = { 30,     50,     "nil",   "nil",   "nil" },
    ["sev_up"]      = { 63,     83,     "nil",   "nil",   "nil" },
    ["sev_dn"]      = { 30,     50,     "nil",   "nil",   "nil" },
    ["sev_set"]     = { 96,     83,     "nil",   "nil",   "nil" },
}
local sev_results = {
    ["progress"]    = { 1,       1,         0,       0,       0 },
    ["progress_up"] = { 1,       2,         0,       0,       0 },
    ["progress_dn"] = { 0,       1,         0,       0,       0 },
    ["severity"]    = { 0,       1,         0,       0,       0 },
    ["sev_up"]      = { 1,       2,         1,       1,       1 },
    ["sev_dn"]      = { 0,       1,         0,       0,       0 },
    ["sev_set"]     = { 2,       2,         2,       2,       2 },
}
player_api.register_state({
        name = "testA",
        priority = -1,
        threshold = { [0] =  33, 66 },
        progress = 40,
        severity = 1,
        raise = test_raise, lower = test_lower, clear = test_clear,
        groups = { ["test"] = 1 },
})
player_api.register_state({
        name = "testB",
        priority = -1,
        progress = 60,
        -- optional entries below
        threshold = { [0] =  33, 66 },
        groups = { ["test"] = 1 },
})
player_api.register_state({
        name = "testC",
        priority = -1,
        severity = 0,
        groups = { ["test"] = 1 },
})
player_api.register_state({
        name = "testD",
        priority = -1,
        groups = { ["test"] = 1 },
})

local function test_error(testnm, sname, expected, actual, field)
    core.log("Test "..testnm.." failed for "..sname)
    core.log("Expected: "..expected.." for "..field.." but got "..actual)
    error("Test \""..testnm.."\" failed")
end

local function test_run(player, _param)
    local st = player_api.get_state(player)
    st:add_basic("basic_test", "Basic Test")
    for _, name in ipairs(test_states) do
        if statedefs[name].progress
            or statedefs[name].severity then
            st:add(name)
        else
            st:add(name, 0) -- A value must be passed for def w/o either
        end
    end
    print("States: ")
    for _, name in ipairs(test_states) do
        print(name," Def: ",dump(statedefs[name]))
        print(name,"  is: ",dump(st.list[name]))
    end

    local test = "progress"
    local pres = prog_results[test] -- Goal progress state for tests
    local sres = sev_results[test] -- Goal severity state for tests
    for i, name in ipairs(test_states) do
        local prog = st:get_progress(name) or "nil"
        if prog ~= pres[i] then
            test_error(test, name, pres[i], prog, "progress")
        end
        local now = st:get_severity(name) or "nil"
        if now ~= sres[i] then
            test_error(test, name, sres[i], now, "severity")
        end
        print(test,".",name," PASSED")
--        print("Progress ",st.list[name].progress," / severity ",st.list[name].severity)
    end
    test = "progress_up"
    pres = prog_results[test] -- Goal state for tests
    sres = sev_results[test] -- Goal state for tests
    for i, name in ipairs(test_states) do
        st:add_progress(name, 10)
        local after = st:get_progress(name) or "nil"
        if after ~= pres[i] then
            test_error(test, name, pres[i], after, "progress")
        end
        local now = st:get_severity(name) or "nil"
        if now ~= sres[i] then
            test_error(test, name, sres[i], now, "severity")
        end
        print(test,".",name," PASSED")
--        print("Progress ",st.list[name].progress,
--              " / severity ",st.list[name].severity)
    end

    test = "progress_dn"
    pres = prog_results[test] -- Goal state for tests
    sres = sev_results[test] -- Goal state for tests
    for i, name in ipairs(test_states) do
        st:add_progress(name, -20)
        local after = st:get_progress(name) or "nil"
        if after ~= pres[i] then
            test_error(test, name, pres[i], after, "progress")
        end
        local now = st:get_severity(name) or "nil"
        if now ~= sres[i] then
            test_error(test, name, sres[i], now, "severity")
        end
--        print(test,".",name," PASSED")
--        print("Progress ",st.list[name].progress,
--              " / severity ",st.list[name].severity)
    end

    test = "severity"
    pres = prog_results[test] -- Goal state for tests
    sres = sev_results[test] -- Goal state for tests
    for i, name in ipairs(test_states) do
        local now = st:get_severity(name) or "nil"
        local tablesev = st.list[name].severity or statedefs[name].severity
--        print("Severity now ",now," vs table ",tablesev)
        if  tablesev and tablesev ~= now then
            print("Get severity didn't report the pstate table's severity!")
            error()
        end
        if now ~= sres[i] then
            test_error(test, name, sres[i], now, "severity")
        end
        local after = st:get_progress(name) or "nil"
        if after ~= pres[i] then
            test_error(test, name, pres[i], after, "progress")
        end
        print(test,".",name," PASSED")
    end

    test = "sev_up"
    pres = prog_results[test] -- Goal state for tests
    sres = sev_results[test] -- Goal state for tests
    for i, name in ipairs(test_states) do
        st:raise_severity(name)
        local after = st:get_severity(name) or "nil"
        if after ~= sres[i] then
            test_error(test, name, sres[i], after, "severity")
        end
        local afterp = st:get_progress(name) or "nil"
        if afterp ~= pres[i] then
            test_error(test, name, pres[i], after, "progress")
        end
        print(test,".",name," PASSED")
    end

    test = "sev_dn"
    pres = prog_results[test] -- Goal state for tests
    sres = sev_results[test] -- Goal state for tests
    for i, name in ipairs(test_states) do
        st:lower_severity(name)
        local after = st:get_severity(name) or "nil"
        if after ~= sres[i] then
            test_error(test, name, sres[i], after, "severity")
        end
        local afterp = st:get_progress(name) or "nil"
        if afterp ~= pres[i] then
            test_error(test, name, pres[i], after, "progress")
        end
        print(test,".",name," PASSED")
    end

    test = "sev_set"
    pres = prog_results[test] -- Goal state for tests
    sres = sev_results[test] -- Goal state for tests
    for i, name in ipairs(test_states) do
        st:set_severity(name, 2)
        local after = st:get_severity(name) or "nil"
        if after ~= sres[i] then
            test_error(test, name, sres[i], after, "severity")
        end
        local afterp = st:get_progress(name) or "nil"
        if afterp ~= pres[i] then
            test_error(test, name, pres[i], after, "progress")
        end
        print(test,".",name," PASSED")
    end

    print("Progress after = "..dump(st.list))
    error("No error - all tests succeeded")
end

core.register_chatcommand("run_state_tests", {
                              description = "Perform debug tests of the state system",
                              privs = { debug = true },
                              func = function(player) test_run(player:get_player_name()) end,
})

core.register_on_joinplayer(test_run)
return
