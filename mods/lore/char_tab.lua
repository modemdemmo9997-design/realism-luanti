-------------------------------------
--Character Tab
--[[
    Various Role playing information,
    Player stats etc


]]

local S = lore.S

------------------------------------
--set character name and record start time

local function update_playtime(player, meta)
    if not meta then
        meta = player:get_meta()
    end
    if not meta:get("playtime_suspended") then
        local last = tonumber(meta:get_int("char_time_stamp"))
        local difference = core.get_gametime() - last
        local time = tonumber(meta:get_int("char_time_survived"))
        meta:set_int("char_time_survived", time + difference)
    end
    meta:set_int("char_time_stamp", core.get_gametime())
end

core.register_on_newplayer(function(player)
        local meta = player:get_meta()
        meta:set_string("char_name", lore.generate_name(3))
        meta:set_int("char_time_stamp", core.get_gametime())
        meta:set_int("char_time_survived", 0)
        meta:set_string("bio", lore.generate_bio(player))
        meta:set_int("lives", 1)
end)

core.register_on_joinplayer(function(player)
        local meta = player:get_meta()
        local lives = ( meta:get_int("lives") or 1 )
        local old = tonumber(meta:get_string("char_start_date"))
        if old then -- Character used the old busted "days lived" setup, migrate
            if core.is_singleplayer() then
                -- It was really only valid for singleplayer
                local dayslived = core.get_day_count() - old
                meta:set_int("char_time_survived", dayslived * 1200) -- seconds
            else -- Just clear it and start over for multiplayer
                meta:set_int("char_time_survived", 0)
            end
            meta:set_string("char_start_date", "") -- Migration over
        end
        meta:set_int("char_time_stamp", core.get_gametime())
        if lives == 0 then lives = 1 end
        meta:set_int("lives", lives)
end)

core.register_on_respawnplayer(function(player)
        local meta = player:get_meta()
        if meta:get("playtime_suspended") then return end
        meta:set_string("char_name", lore.generate_name(3))
        meta:set_int("char_time_stamp", core.get_gametime())
        meta:set_int("char_time_survived", 0)
        meta:set_string("bio", lore.generate_bio(player))
        local lives = meta:get_int("lives") or 1
        meta:set_int("lives", lives + 1)
end)

core.register_on_leaveplayer(function(player)
        local meta = player:get_meta()
        if meta:get("playtime_suspended") then return end
        local last = tonumber(meta:get_int("char_time_stamp"))
        local difference = core.get_gametime() - last
        local time = tonumber(meta:get_int("char_time_survived"))
        meta:set_int("char_time_survived", time + difference)
        meta:set_int("char_time_stamp", core.get_gametime())
end)

local time = 0
core.register_globalstep(function(dtime)
        time = time + dtime
        if time > 60 then
            -- update all players
            for _, player in pairs(core.get_connected_players()) do
                update_playtime(player)
            end
            time = 0
        end
end)

------------------------------------

--Forms for sfinv

-- Health effects display
local function effects_fs(player)
    local fs = {
        "image[0,0;0.65,0.65;hud_effects.png]",
        "label[0.8,0.35; "..S("Health Effects")..":]"
    }

    local st = player_api.get_state(player)
    local labels = st:read_labels()
    fs[#fs+1] =  "hypertext[0.85,0.8;5,3.5;statelist;"
    local terminate = false
    for _, effect in ipairs(labels) do

        fs[#fs+1] = (terminate and "\n" or "" ) .. effect
        terminate = true
    end
    fs[#fs+1] = "]"
    return table.concat(fs)
end

--get data and create form
local function sfinv_get(_self, player, _context)
    local meta = player:get_meta()
    local name = meta:get_string("char_name")
    update_playtime(player, meta)
    local tsurv = tonumber(meta:get_string("char_time_survived"))
    local days = math.floor( tsurv / 1200 )
    local lives = meta:get_int("lives")
    local bio = meta:get_string("bio")
    --backwards compatibility
    if bio == "" then
        --generate biography
        bio = lore.generate_bio(player)
    end

    local basetex = core.formspec_escape(
        player_api.get_current_texture(player) )

    local formspec = {
        "label[0.5,0.8; "..S("Name").. ": ".. name .. "]",
        -- #TODO see if I can fix the right corner of the label
        -- with table maybe
        "label[6,0.8; "..S("Days Survived")..": ".. days .. "]",
        "label[6,1.4; "..S("Lives")..": " .. lives .. "]",
        "label[0.5,2.4; "..S("Biography")..": " .. bio .. "]",

        -- Health effects display
        "container[0.5,5.2]",
        effects_fs(player),
        "container_end[]",

        -- display of model
        "model[6.7,5.2;2,3;character;character.b3d;"..basetex..
        ";-20,160;;true;;]"
    }


    return table.concat(formspec,"")
end


-- Register character formspec as tab in sfinv
do
    sfinv.register_page(
        "lore:char_tab", {
            title = S("Character"),
            --on_enter = function(self, player, context)
            --sfinv.set_player_inventory_formspec(player)
            --end,
            get = function(self, player, context)
                local formspec = sfinv_get(self, player, context)
                return sfinv.make_formspec_for_exile(player, context, formspec, false)
            end
    })
end

-- register the page as "need to be refreshed on globalstep (health changes)"
player_api.register_page_name("lore:char_tab")
