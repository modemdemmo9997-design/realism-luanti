-- rc_core smoke test
-- Copyright (c) 2026 G_32
-- SPDX-License-Identifier: GPL-3.0-only

local now_us = 0
local settings = {
    rc_core_budget_ms = "4",
    rc_core_target_step = "0.1",
}

core = {
    get_us_time = function()
        now_us = now_us + 100
        return now_us
    end,
    settings = {
        get = function(_, name)
            return settings[name]
        end,
    },
    log = function(level, message)
        io.stderr:write(level .. ": " .. message .. "\n")
    end,
}

local scheduler = dofile("mods/rc_core/scheduler.lua")
local periodic_runs = 0
local queued_runs = 0
local failing_runs = 0

scheduler.register_job("periodic", {
    interval = 0.1,
    func = function(elapsed)
        assert(elapsed >= 0.1)
        periodic_runs = periodic_runs + 1
    end,
})

scheduler.register_job("queue", {
    queue_func = function(item)
        assert(item > 0)
        queued_runs = queued_runs + item
    end,
    max_queue = 3,
})

scheduler.register_job("failing", {
    interval = 0.1,
    func = function()
        failing_runs = failing_runs + 1
        error("expected smoke-test failure")
    end,
})

assert(scheduler.push("queue", 1))
assert(scheduler.push("queue", 2))
assert(scheduler.push("queue", 3))
assert(not scheduler.push("queue", 4))

for _ = 1, 20 do
    scheduler.step(0.1)
end

local stats = scheduler.get_stats()
assert(periodic_runs > 0, "periodic job did not run")
assert(queued_runs == 6, "queue job did not process all items")
assert(failing_runs == 10, "failing job was not disabled after ten errors")
assert(stats.jobs[2].dropped == 1, "queue overflow was not recorded")
assert(stats.jobs[3].disabled, "failing job was not disabled")
print("rc_core smoke test: OK")
