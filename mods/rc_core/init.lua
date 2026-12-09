-- rc_core: shared infrastructure for the realism mods.
-- Copyright (c) 2026 G_32
-- SPDX-License-Identifier: GPL-3.0-only
-- Other mods should depend on rc_core and call rc_core.register_job().

rc_core = {}

local modpath = core.get_modpath(core.get_current_modname())
local scheduler = dofile(modpath .. "/scheduler.lua")

rc_core.register_job = scheduler.register_job
rc_core.push = scheduler.push
rc_core.get_stats = scheduler.get_stats

core.register_globalstep(scheduler.step)

core.register_chatcommand("rc_perf", {
	description = "Show how much time the simulation jobs use",
	privs = {server = true},
	func = function()
		local s = scheduler.get_stats()
		local lines = {
			string.format("step avg %.0f ms, budget %.1f ms", s.step_avg * 1000, s.budget_us / 1000),
		}
		for _, j in ipairs(s.jobs) do
			lines[#lines + 1] = string.format(
				"%s: runs=%.0f avg=%.0fus max=%.0fus queued=%.0f dropped=%.0f%s",
				j.name, j.runs, j.avg_us, j.max_us, j.queued, j.dropped,
				j.disabled and " DISABLED" or "")
		end
		return true, table.concat(lines, "\n")
	end,
})
