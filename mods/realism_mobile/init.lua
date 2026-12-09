-- Realism mobile-first UI helpers.
-- The settings live in the game settingtypes.txt and are intentionally read here.

local tutorial_enabled = core.settings:get_bool("realism_tutorial") ~= false
local language = core.settings:get("realism_ui_language") or "Thai"
local players = {}

local goals = {
    {at = 0, th = "เป้าหมาย 1/5: เก็บกิ่งไม้และก้อนหิน", en = "Goal 1/5: collect sticks and stones"},
    {at = 180, th = "เป้าหมาย 2/5: คราฟต์เครื่องมือหิน", en = "Goal 2/5: craft a stone tool"},
    {at = 360, th = "เป้าหมาย 3/5: หาอาหารและน้ำสะอาด", en = "Goal 3/5: find food and clean water"},
    {at = 600, th = "เป้าหมาย 4/5: ทำที่พักและก่อไฟ", en = "Goal 4/5: make shelter and a fire"},
    {at = 780, th = "เป้าหมาย 5/5: พักในที่ปลอดภัย แล้วสำรวจต่อ", en = "Goal 5/5: rest safely, then explore"},
}

local function text_for(goal)
    if language == "English" then return goal.en end
    return goal.th
end

local function show_goal(player, goal)
    local name = player:get_player_name()
    local old = players[name]
    if old and old.hud then player:hud_remove(old.hud) end
    players[name] = players[name] or {elapsed = 0}
    players[name].hud = player:hud_add({
        hud_elem_type = "text",
        position = {x = 0.5, y = 0.08},
        alignment = {x = 0, y = 0},
        offset = {x = 0, y = 0},
        text = text_for(goal) .. "   [ /realism_tutorial เพื่อข้าม ]",
        number = 0xFFFFFF,
        scale = {x = 100, y = 100},
    })
end

local function current_goal(elapsed)
    local selected = goals[1]
    for _, goal in ipairs(goals) do
        if elapsed >= goal.at then selected = goal end
    end
    return selected
end

core.register_on_joinplayer(function(player)
    if not tutorial_enabled then return end
    local name = player:get_player_name()
    local meta = player:get_meta()
    if meta:get_string("realism_tutorial_done") == "true" then return end
    players[name] = {elapsed = tonumber(meta:get_string("realism_tutorial_elapsed")) or 0}
    show_goal(player, current_goal(players[name].elapsed))
end)

core.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    players[name] = nil
end)

core.register_chatcommand("realism_tutorial", {
    description = "Skip or restart the short Realism tutorial",
    params = "skip|restart",
    func = function(name, param)
        local player = core.get_player_by_name(name)
        if not player then return false, "Player is not online" end
        local meta = player:get_meta()
        if param == "restart" then
            meta:set_string("realism_tutorial_done", "false")
            meta:set_string("realism_tutorial_elapsed", "0")
            players[name] = {elapsed = 0}
            show_goal(player, goals[1])
            return true, language == "English" and "Tutorial restarted" or "เริ่มบทสอนใหม่แล้ว"
        end
        meta:set_string("realism_tutorial_done", "true")
        if players[name] and players[name].hud then player:hud_remove(players[name].hud) end
        players[name] = nil
        return true, language == "English" and "Tutorial skipped" or "ข้ามบทสอนแล้ว"
    end,
})

core.register_globalstep(function(dtime)
    if not tutorial_enabled then return end
    for name, state in pairs(players) do
        state.elapsed = state.elapsed + dtime
        local player = core.get_player_by_name(name)
        if player then
            local goal = current_goal(state.elapsed)
            if state.goal_at ~= goal.at then
                state.goal_at = goal.at
                show_goal(player, goal)
            end
            player:get_meta():set_string("realism_tutorial_elapsed", tostring(math.floor(state.elapsed)))
            if state.elapsed >= 900 then
                player:get_meta():set_string("realism_tutorial_done", "true")
                if state.hud then player:hud_remove(state.hud) end
                players[name] = nil
            end
        end
    end
end)
