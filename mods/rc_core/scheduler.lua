-- rc_core/scheduler.lua
-- Copyright (c) 2026 G_32
-- SPDX-License-Identifier: GPL-3.0-only
-- Runs periodic jobs and queued work under a per-step time budget, so heavy
-- simulation (water, fire, collapse, weather) cannot freeze weak phones.
--
-- Note: a single job call cannot be interrupted. Keep each call small
-- (one node, one player, one chunk) and queue the rest.

local S = {}

local get_us = core.get_us_time
local jobs, order = {}, {}
local cursor = 1
local dt_avg = 0.1
local settings_timer = 0
local base_budget_us = 4000
local target_step = 0.1

local function refresh_settings()
	local ms = tonumber(core.settings:get("rc_core_budget_ms")) or 4.0
	local target = tonumber(core.settings:get("rc_core_target_step")) or 0.1
	base_budget_us = math.max(500, ms * 1000)
	target_step = math.max(0.03, target)
end

-- Shrinks the budget (down to 25%) when server steps run longer than target.
local function scale()
	return math.max(0.25, math.min(1, target_step / math.max(dt_avg, 0.001)))
end

local function run(job, f, arg)
	local t0 = get_us()
	local ok, err = pcall(f, arg)
	local us = get_us() - t0
	local st = job.stats
	st.runs = st.runs + 1
	st.us_total = st.us_total + us
	if us > st.us_max then
		st.us_max = us
	end
	if not ok then
		job.errors = job.errors + 1
		core.log("error", "[rc_core] job '" .. job.name .. "' failed: " .. tostring(err))
		if job.errors >= 10 then
			job.disabled = true
			core.log("error", "[rc_core] job '" .. job.name .. "' disabled after repeated errors")
		end
	end
end

-- def.interval + def.func(elapsed_seconds): periodic job.
-- def.queue_func(item): processes items added with push(); optional def.max_queue.
function S.register_job(name, def)
	assert(type(name) == "string" and name ~= "", "rc_core: job needs a name")
	assert(not jobs[name], "rc_core: job already registered: " .. name)
	assert(type(def) == "table", "rc_core: job definition must be a table")
	assert(type(def.func) == "function" or type(def.queue_func) == "function",
		"rc_core: job needs func or queue_func")
	if def.func then
		assert(type(def.interval) == "number" and def.interval > 0,
			"rc_core: periodic job needs a positive interval: " .. name)
	end
	jobs[name] = {
		name = name,
		interval = def.interval,
		func = def.func,
		queue_func = def.queue_func,
		max_queue = def.max_queue or 2000,
		timer = 0,
		q = {first = 1, last = 0, items = {}},
		errors = 0,
		disabled = false,
		stats = {runs = 0, us_total = 0, us_max = 0, dropped = 0},
	}
	order[#order + 1] = name
end

-- Adds work to a job's queue. Returns false if the queue is full (item dropped).
function S.push(name, item)
	local job = jobs[name]
	assert(job and job.queue_func, "rc_core: no queue job named " .. tostring(name))
	local q = job.q
	if q.last - q.first + 1 >= job.max_queue then
		job.stats.dropped = job.stats.dropped + 1
		return false
	end
	q.last = q.last + 1
	q.items[q.last] = item
	return true
end

function S.step(dtime)
	dt_avg = dt_avg * 0.9 + dtime * 0.1
	local n = #order
	if n == 0 then
		return
	end

	settings_timer = settings_timer + dtime
	if settings_timer >= 5 then
		settings_timer = 0
		refresh_settings()
	end

	for i = 1, n do
		local job = jobs[order[i]]
		if job.func and not job.disabled then
			job.timer = job.timer + dtime
		end
	end

	local start = get_us()
	local budget = base_budget_us * scale()
	for i = 0, n - 1 do
		if get_us() - start >= budget then
			break
		end
		local job = jobs[order[(cursor + i - 1) % n + 1]]
		if not job.disabled then
			if job.func and job.timer >= job.interval then
				local elapsed = job.timer
				job.timer = 0
				run(job, job.func, elapsed)
			end
			local q = job.q
			while q.first <= q.last and not job.disabled and get_us() - start < budget do
				local item = q.items[q.first]
				q.items[q.first] = nil
				q.first = q.first + 1
				run(job, job.queue_func, item)
			end
		end
	end
	-- Rotate the starting job so no job starves the others.
	cursor = cursor % n + 1
end

function S.get_stats()
	local out = {step_avg = dt_avg, budget_us = base_budget_us * scale(), jobs = {}}
	for _, name in ipairs(order) do
		local job = jobs[name]
		local st = job.stats
		out.jobs[#out.jobs + 1] = {
			name = name,
			runs = st.runs,
			avg_us = st.runs > 0 and st.us_total / st.runs or 0,
			max_us = st.us_max,
			queued = job.q.last - job.q.first + 1,
			dropped = st.dropped,
			errors = job.errors,
			disabled = job.disabled,
		}
	end
	return out
end

refresh_settings()

return S
