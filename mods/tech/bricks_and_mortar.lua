--BRICKS AND MORTAR
----------------------------------------------------------
--[[
    Biggest pros:
    -ease of use
    -no need for stone (cheap)


    Bricks:
    clay + sand -> unfired loose brick (using brick mold etc)
    Fire @ >600 (more like 1000?. Depends on the clay. We'll do within range of our wood fire)
    -> fired loose brick
    Plus mortar -> bricks and mortar


    Mortar
    sand + binder + water (modern just uses cement. Ancient is lime)
    Lime mortar:
    crush limestone - > crushed lime
    -> fire @ > 900C ->quicklime
    -> + water = slaked lime
    3 sand + one lime slaked lime -> lime mortar

]]
-----------------------------------------------------------

-- Internationalization
local S = tech.S
local SC = EXILE.SC

local random = math.random

--LIME MORTAR
----------------------------

--crushed_lime
--broken into gravel
--fire into quicklime
core.register_node("tech:crushed_lime", {
        description = S("Crushed Lime"),
        tiles = {"tech_crushed_lime.png"},
        stack_max = EXILE.stack_max_bulky *2,
        groups = {crumbly = 3, falling_node = 1, heatable =10},
        sounds = nodes_nature.node_sound_gravel_defaults(),
        on_construct = function(pos)
            --length(i.e. difficulty of firing), interval for checks (speed)
            ncrafting.set_roast(pos, 3, 10)
        end,
        on_timer = function(pos, _elapsed)
            --finished product, length, heat
            return ncrafting.roast(pos, "tech:crushed_lime", "tech:quicklime",
                                   3, 900)
        end,
})


--quicklime
--turns back into lime when exposed to air
core.register_node("tech:quicklime", {
        description = S("Quicklime"),
        tiles = {"tech_quicklime.png"},
        stack_max = EXILE.stack_max_bulky *2,
        groups = {crumbly = 3, falling_node = 1},
        sounds = nodes_nature.node_sound_sand_defaults(),
        on_construct = function(pos)
            core.get_node_timer(pos):start(10)
        end,

        on_timer = function(pos, _elapsed)

            --slake
            --XXX This is a bug; should look harder for the water source.
            local p_water = core.find_node_near(pos, 1, {"group:water"})
            if p_water then
                local p_name = core.get_node(p_water).name
                --check water type. Salt would ruin it.
                local water_type = core.get_item_group(p_name, "water")
                if water_type == 1 then
                    EXILE.switch_node(pos, "tech:slaked_lime")
                    core.set_node(p_water, {name = "air"})
                    core.sound_play("tech_boil",
                                        {pos = pos, max_hear_distance = 8, gain = 1})
                elseif water_type == 2 then
                    core.swap_node(pos, {name = "tech:slaked_lime_ruined"})
                    core.set_node(p_water, {name = "air"})
                    core.sound_play("tech_boil",
                                        {pos = pos, max_hear_distance = 8, gain = 1})
                end
                return false
            end

            --slowly revert to lime by reacting with the air, or slake by rain
            if core.find_node_near(pos, 1, {"air"}) then
                if random() > 0.99 and climate.get_rain(pos) then
                    EXILE.switch_node(pos, "tech:slaked_lime")
                    core.sound_play("tech_boil",
                                        {pos = pos, max_hear_distance = 8, gain = 1})
                end

                local node = core.get_node(pos)
                node.param2 = node.param2 + random(2,4)

                if node.param2 > 120 then
                    EXILE.switch_node(pos, "tech:crushed_lime")
                    return false
                else
                    core.swap_node(pos, node)
                end
            end

            --it's still here...
            return true
        end,
})


--slaked lime
--turns back into lime when exposed to air
core.register_node("tech:slaked_lime", {
        description = S("Slaked Lime"),
        tiles = {"tech_flour.png"},
        stack_max = EXILE.stack_max_bulky *2,
        groups = {crumbly = 3, falling_node = 1},
        sounds = nodes_nature.node_sound_sand_defaults({
                footstep = {name = "nodes_nature_mud", gain = 0.4},
                dug = {name = "nodes_nature_mud", gain = 0.4}}),
        on_construct = function(pos)
            core.get_node_timer(pos):start(60)
        end,

        on_timer = function(pos, _elapsed)
            local node = core.get_node(pos)
            local wet = bit.rshift(bit.band(node.param2,240), 4) -- left 4 bits
            local dry = bit.band(node.param2,15) -- right 4 bits

            -- wash it away with rain or water
            if core.find_node_near(pos, 1, {"group:water"})
                or climate.get_rain(pos) then
                wet = wet + 1
                if wet > 8 then
                    core.set_node(pos, {name = "air"})
                    return false
                end
            elseif core.find_node_near(pos, 1, {"air"}) then
                -- or slowly revert to lime by reacting with the air
                dry = dry + 1
                if dry == 15 then
                    EXILE.switch_node(pos, "tech:crushed_lime")
                    return false
                end
            end

            node.param2 = bit.lshift(wet, 4) + dry
            core.swap_node(pos, node)
            --it's still here...
            return true
        end,
})


--ruined slaked lime
--same as above, but got mixed with salt water, I suspect that's bad...
--but can't find what would happen
--turns back into lime when exposed to air
core.register_node("tech:slaked_lime_ruined", {
        description = S("Slaked Lime (ruined)"),
        tiles = {"tech_flour.png"},
        stack_max = EXILE.stack_max_bulky *2,
        groups = {crumbly = 3, falling_node = 1},
        sounds = nodes_nature.node_sound_sand_defaults({
                footstep = {name = "nodes_nature_mud", gain = 0.4},
                dug = {name = "nodes_nature_mud", gain = 0.4}}),
        on_construct = function(pos)
            core.get_node_timer(pos):start(60)
        end,

        on_timer = function(pos, _elapsed)
            --wash it away
            if core.find_node_near(pos, 1, {"group:water"}) or climate.get_rain(pos) then
                core.set_node(pos, {name = "air"})
                return false
            end

            --slowly revert to lime by reacting with the air
            if core.find_node_near(pos, 1, {"air"}) then
                if random() > 0.9 then
                    EXILE.switch_node(pos, "tech:crushed_lime")
                    return false
                end
            end

            --it's still here...
            return true
        end,
})


--Lime mortar
--Hooray... the product we actually want. Slaked lime with sand
--really should set to something, but creates logical mass balance problems
core.register_node("tech:lime_mortar_slab", {
        description = S("Lime Mortar Slab"),
        tiles = {"tech_lime_mortar.png"},
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-0.5, -0.5, -0.5, 0.5, 0, 0.5},
        },
        stack_max = EXILE.stack_max_bulky *4,
        groups = {crumbly = 3, falling_node = 1},
        sounds = nodes_nature.node_sound_sand_defaults({
                footstep = {name = "nodes_nature_mud", gain = 0.4},
                dug = {name = "nodes_nature_mud", gain = 0.4}}),
        _use_tip = S("Combine with another slab"),
        _combines_by_hand = "tech:lime_mortar",
        _on_use_item = function(player, wielded_item, pointed_thing)
            return EXILE.slabs_combine(player, wielded_item,
              EXILE.get_usable_position(pointed_thing))
        end,
})


core.register_node("tech:lime_mortar", {
        description = S("Lime Mortar"),
        tiles = {"tech_lime_mortar.png"},
        stack_max = EXILE.stack_max_bulky *2,
        groups = {crumbly = 3, falling_node = 1},
        sounds = nodes_nature.node_sound_sand_defaults({
                footstep = {name = "nodes_nature_mud", gain = 0.4},
                dug = {name = "nodes_nature_mud", gain = 0.4}
        }),
        _splits_by_hand = "tech:lime_mortar_slab",
        _on_use_node = EXILE.slabs_split_hand,
})


-- MORTAR BOARD
-----------------------------------------------------

local mortar_max_uses = 8
local mortar_use = 65536 / mortar_max_uses -- how much wear used per click

local function mb_get_uses(itemstack)
    local wear = 65536 - itemstack:get_wear()
    if wear == 65536 then wear = 0 end -- handle empty mortar board
    return math.round( wear / mortar_use)
end

-- Handles alterations to wear. Uses is uses remaining, IE reversed wear
local function mortar_board_change(itemstack, alter)
    local uses = mb_get_uses(itemstack)
    uses = uses + alter

    local new_wear = 65536 - uses * mortar_use
    if new_wear == 0 then new_wear = 1 end -- Zero is no bar, 1 is full >:(
    if new_wear == 65536 then new_wear = 0 end -- 65536 breaks it and deletes it
    itemstack:set_wear(new_wear)

    local imeta = itemstack:get_meta() -- Now for the item image
    if uses == 0 then
        imeta:set_string("inventory_image", "")
    elseif not imeta:contains("inventory_image") then
        imeta:set_string("inventory_image", "tech_mortar_board_loaded.png")
    end
    return itemstack
end

-- Returns a mortar board with 1 or more uses, or nil if it can't do so
local function fill_mortar_board(itemstack, user, pos, node)
    local uses = mb_get_uses(itemstack)
    if uses > 0 then
        return itemstack -- Don't fill it unless it's under 1 unit full
    end
    if pos and node.name == "tech:lime_mortar_slab" then
        mortar_board_change(itemstack, 8)
        core.remove_node(pos)
        return itemstack
    elseif pos and node.name == "tech:lime_mortar" then
        mortar_board_change(itemstack, 8)
        core.set_node(pos, {name = "tech:lime_mortar_slab"})
        return itemstack
    end
    local inv = user:get_inventory("main") -- Not pointing at mortar? Check inv
    local mslab = ItemStack("tech:lime_mortar_slab")
    local mblock = ItemStack("tech:lime_mortar")
    if inv:contains_item("main", mslab ) then
        inv:remove_item("main", mslab)
        mortar_board_change(itemstack, 8)
        return itemstack
    elseif inv:contains_item("main", mblock) then
        inv:remove_item("main", mblock)
        if inv:room_for_item("main", mslab) then
            inv:add_item("main", mslab)
        else
            core.add_item(user:get_pos(), mslab)
            EXILE.warn_inv_full(user)
        end
        mortar_board_change(itemstack, 8)
        return itemstack
    end
    return nil -- Not enough mortar to use, couldn't find more
end

-- Mortar placing effect
local function place_mortar(itemstack, user, pointed_thing)
    if pointed_thing.type ~= "node" then return end
    local pos = pointed_thing.under
    -- check protection
    local meta = core.get_meta(pos)
    local nailed = meta:get_string("nailed")
    local pname = user:get_player_name()
    if nailed ~= "" and pname ~= nailed then return end

    local node = core.get_node(pos)

    -- For some reason carved bricks without mortar are natural, with are tech
    node.name = string.gsub(node.name, "nodes_nature", "tech")

    node.name = node.name.."_mortar" -- Does a mortared version exist?
    local result = core.registered_nodes[node.name]
    if not result then -- no such match
        return
    end

    -- function to set the node and keep protection for player pname
    local function update_node()
        core.set_node(pos, node) -- Matching node found, set it
        if nailed ~= "" then  --> keep protection
            meta:set_string("owner", pname)
            meta:set_string("nailed", pname)
            EXILE.infotext_set_new(pos, meta)
        end
    end

    -- Creative mode, infinite mortar
    if core.is_player(pname)
        and core.is_creative_enabled(pname)
        or core.check_player_privs(pname, "creative") then

        update_node()  -- Matching node found, set it
        return -- don't modify creative inv
    end

    local newstack = fill_mortar_board(itemstack, user)
    if not newstack then return end -- Not enough mortar for use
    mortar_board_change(newstack, -1)

    update_node()  -- Matching node found, set it
    return newstack
end

core.register_tool("tech:mortar_board", {
        description = S("Mortar board"),
        inventory_image = "tech_mortar_board.png",
        _dig_tip = S("Fill with mortar"),
        _place_tip = S("Place mortar"),
        node_dig_prediction = "",
        -- sound = { punch_use = { name = "what?"} },
        on_place = place_mortar,
        on_use = function(itemstack, user, pointed_thing)
            if not pointed_thing or pointed_thing.type ~= "node" then
                return fill_mortar_board(itemstack, user)
            end
            local pos = pointed_thing.under
            local node = core.get_node(pos)
            return fill_mortar_board(itemstack, user, pos, node)
        end,
})


--MORTAR RECIPES
-----------------------------------------------------

-- mortar board
crafting.register_recipe({
        type = "brick_makers_bench",
        output = "tech:mortar_board",
        items = {"tech:stick 5", "group:fibrous_plant 1"},
        level = 1,
        always_known = true,
        sound = {name = "nodes_nature_wood_footstep", gain = 0.1}
})

-- lime mortar
crafting.register_recipe({
        type = "brick_makers_bench_mixing",
        output = "tech:lime_mortar",
        items = {"tech:lime_mortar_slab 2"},
        level = 1,
        always_known = true,
        sound = {name = "nodes_nature_mud", gain = 0.1}
})

-- lime mortar slabs
crafting.register_recipe({
        type = "brick_makers_bench_mixing",
        output = "tech:lime_mortar_slab 2",
        items = {"tech:lime_mortar"},
        level = 1,
        always_known = true,
        sound = {name = "nodes_nature_mud", gain = 0.1}
})


--crushed lime
crafting.register_recipe({
        type = {"hammering_block","hammer"},
        output = "tech:crushed_lime",
        items = {"group:limestone_cobble 8"},
        level = 1,
        always_known = true,
})

-- crushed lime (alternative)
crafting.register_recipe({
        type = {"hammering_block","hammer"},
        output = "tech:crushed_lime",
        items = {"group:coquina_cobble 8"},
        level = 1,
        always_known = true,
})


--mix mortar
crafting.register_recipe({
        type = "brick_makers_bench",
        output = "tech:lime_mortar_slab 8",
        items = {"tech:slaked_lime", {"nodes_nature:sand 3", "tech:ruined_pottery 3"}},
        level = 1,
        always_known = true,
        sound = {name = "nodes_nature_mud", gain = 0.1}
})

--BRICKS
-------------------------------------------------------

--step one bricks, it's same deal as pottery

core.register_node('tech:loose_brick_unfired', {
        description = S('Loose Bricks (unfired)'),
        tiles = {"tech_roof_tiles_unfired.png"},
        stack_max = EXILE.stack_max_bulky *4,
        drawtype = "nodebox",
        paramtype = "light",
        paramtype2 = "facedir",
        node_box = {
            type = "fixed",
            fixed = {
                {0.0625, -0.5, -0.5, 0.5, -0.25, -0.25}, -- NodeBox11
                {-0.5, -0.5, -0.5, -0.0625, -0.25, -0.25}, -- NodeBox12
                {-0.5, -0.5, -0.125, -0.0625, -0.25, 0.125}, -- NodeBox13
                {-0.5, -0.5, 0.25, -0.0625, -0.25, 0.5}, -- NodeBox14
                {0.0625, -0.5, -0.125, 0.5, -0.25, 0.125}, -- NodeBox15
                {0.0625, -0.5, 0.25, 0.5, -0.25, 0.5}, -- NodeBox16
                {0.1875, -0.25, -0.5, 0.4375, 0, 0}, -- NodeBox22
                {0.25, -0.25, 0, 0.5, 0, 0.5}, -- NodeBox23
                {-0.4375, -0.25, -0.5, -0.1875, 0,0}, -- NodeBox24
                {-0.375, -0.25, 0, -0.125, 0, 0.5}, -- NodeBox25
                {-0.125, -0.25, -0.1875, 0.125, 0, 0.3125}, -- NodeBox26
                {0.0625, 0, -0.4375, 0.5, 0.25, -0.1875}, -- NodeBox27
                {0.0625, 0, -0.125, 0.5, 0.25, 0.125}, -- NodeBox28
                {0, 0, 0.25, 0.4375, 0.25, 0.5}, -- NodeBox29
                {-0.4375, 0, 0.1875, 0, 0.25, 0.4375}, -- NodeBox30
                {-0.5, 0, -0.125, -0.0625, 0.25, 0.125}, -- NodeBox31
                {-0.5, 0, -0.4375, -0.0625, 0.25, -0.1875}, -- NodeBox32
                {-0.375, 0.25, 0, -0.125, 0.5, 0.5}, -- NodeBox33
                {-0.5, 0.25, -0.5, -0.25, 0.5, 0}, -- NodeBox34
                {-0.125, 0.25, -0.5, 0.125, 0.5, 0}, -- NodeBox35
                {0.1875, 0.25, -0.5, 0.4375, 0.5, 0}, -- NodeBox36
                {0.25, 0.25, 0, 0.5, 0.5, 0.5}, -- NodeBox37
                {-0.0625, 0.25, 0, 0.1875, 0.5, 0.5}, -- NodeBox38
            }
        },
        groups = {oddly_breakable_by_hand = 3, falling_node = 1, heatable =15},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        on_construct = function(pos)
            --length(i.e. difficulty of firing), interval for checks (speed)
            ncrafting.set_firing(pos, 40, 10)
        end,
        on_dig = function(pos, node, digger)
            return ncrafting.on_dig_pottery(pos, node, digger, 40)
        end,
        on_timer = function(pos, _elapsed)
            return ncrafting.fire_pottery(pos, 'tech:loose_brick_unfired',
                                          'tech:loose_brick', 40, 850)
        end,
})

core.register_node('tech:fired_bricks', {
        description = S('Loose Bricks'),
        tiles = {"tech_roof_tiles.png"},
        stack_max = EXILE.stack_max_bulky *4,
        drawtype = "nodebox",
        paramtype = "light",
        paramtype2 = "facedir",
        node_box = {
            type = "fixed",
            fixed = {
                {0.0625, -0.5, -0.5, 0.5, -0.25, -0.25}, -- NodeBox11
                {-0.5, -0.5, -0.5, -0.0625, -0.25, -0.25}, -- NodeBox12
                {-0.5, -0.5, -0.125, -0.0625, -0.25, 0.125}, -- NodeBox13
                {-0.5, -0.5, 0.25, -0.0625, -0.25, 0.5}, -- NodeBox14
                {0.0625, -0.5, -0.125, 0.5, -0.25, 0.125}, -- NodeBox15
                {0.0625, -0.5, 0.25, 0.5, -0.25, 0.5}, -- NodeBox16
                {0.1875, -0.25, -0.5, 0.4375, 0, 0}, -- NodeBox22
                {0.25, -0.25, 0, 0.5, 0, 0.5}, -- NodeBox23
                {-0.4375, -0.25, -0.5, -0.1875, 0,0}, -- NodeBox24
                {-0.375, -0.25, 0, -0.125, 0, 0.5}, -- NodeBox25
                {-0.125, -0.25, -0.1875, 0.125, 0, 0.3125}, -- NodeBox26
                {0.0625, 0, -0.4375, 0.5, 0.25, -0.1875}, -- NodeBox27
                {0.0625, 0, -0.125, 0.5, 0.25, 0.125}, -- NodeBox28
                {0, 0, 0.25, 0.4375, 0.25, 0.5}, -- NodeBox29
                {-0.4375, 0, 0.1875, 0, 0.25, 0.4375}, -- NodeBox30
                {-0.5, 0, -0.125, -0.0625, 0.25, 0.125}, -- NodeBox31
                {-0.5, 0, -0.4375, -0.0625, 0.25, -0.1875}, -- NodeBox32
                {-0.375, 0.25, 0, -0.125, 0.5, 0.5}, -- NodeBox33
                {-0.5, 0.25, -0.5, -0.25, 0.5, 0}, -- NodeBox34
                {-0.125, 0.25, -0.5, 0.125, 0.5, 0}, -- NodeBox35
                {0.1875, 0.25, -0.5, 0.4375, 0.5, 0}, -- NodeBox36
                {0.25, 0.25, 0, 0.5, 0.5, 0.5}, -- NodeBox37
                {-0.0625, 0.25, 0, 0.1875, 0.5, 0.5}, -- NodeBox38
            }
        },
        groups = {oddly_breakable_by_hand = 3, falling_node = 1, craft_ground = 1},
        sounds = nodes_nature.node_sound_stone_defaults(),
})

core.register_alias("tech:loose_bricks", "tech:fired_bricks")

-- register stair and slabs version of fired_bricks
stairs.register_stair_and_slab({"fired_bricks",
    "tech:fired_bricks",
    "brick_makers_bench",
    "false",
    "brick_makers_bench_mixing",
    {cracky = 2, craft_ground = 1},
    {"tech_roof_tiles.png"},
    S("Loose Brick Stair"),
    S("Loose Brick Slab"),
    EXILE.stack_max_medium,
    nodes_nature.node_sound_stone_defaults(),
    nil,
})

--Mortared Bricks
--------------------------------------

core.register_node("tech:fired_bricks_mortar", {
                           description = S("Brick and Mortar"),
                           tiles = {"tech_bricks_and_mortar.png"},
                           stack_max = EXILE.stack_max_bulky * 4,
                           paramtype2 = "facedir",
                           drop = "tech:fired_bricks",
                           groups = {cracky = 2, masonry = 1, craft_ground = 1},
                           sounds = nodes_nature.node_sound_stone_defaults(),
})

-- register stair and slabs version of fired_bricks_mortar
stairs.register_stair_and_slab({"fired_bricks_mortar",
    "tech:fired_bricks_mortar",
    "brick_makers_bench",
    "false",
    "brick_makers_bench_mixing",
    {cracky = 2, craft_ground = 1},
    {"tech_bricks_and_mortar.png"},
    S("Brick and Mortar Stair"),
    S("Brick and Mortar Slab"),
    EXILE.stack_max_medium,
    nodes_nature.node_sound_stone_defaults(),
    nil,
    "tech:fired_bricks"
})


--BRICK RECIPES
-----------------------------------------------------

--unfired loose bricks
crafting.register_recipe({
        type = "brick_makers_bench",
        output = "tech:loose_brick_unfired 8",
        items = {'nodes_nature:clay_wet 4', {'nodes_nature:sand 2', 'tech:ruined_pottery 2'}},
        level = 1,
        always_known = true,
        sound = {name = "nodes_nature_dirt_footstep", pitch={0.6, 0.85}}
})

--ROOF TILES
--------------------------------------

--loose tiles allow for bulk firing, later craft into usable tile
core.register_node("tech:roof_tile_loose_unfired", {
        description = S("Loose Roof Tile (unfired)"),
        tiles = {"tech_roof_tiles_unfired.png"},
        stack_max = EXILE.stack_max_medium/2,
        drawtype = "nodebox",
        paramtype = "light",
        paramtype2 = "facedir",
        node_box = {
            type = "fixed",
            fixed = {
                {-0.5, -0.5, -0.5, -0.25, -0.375, -0.0625}, -- NodeBox1
                {-0.5, -0.5, 0.0625, -0.25, -0.375, 0.5}, -- NodeBox2
                {-0.125, -0.5, -0.5, 0.125, -0.375, -0.0625}, -- NodeBox3
                {0.25, -0.5, -0.5, 0.5, -0.375, -0.0625}, -- NodeBox4
                {-0.125, -0.5, 0.0625, 0.125, -0.375, 0.5}, -- NodeBox5
                {0.25, -0.5, 0.0625, 0.5, -0.375, 0.5}, -- NodeBox6
                {-0.5, -0.375, 0.25, -0.0625, -0.25, 0.5}, -- NodeBox7
                {-0.5, -0.375, -0.0625, -0.0625, -0.25, 0.1875}, -- NodeBox8
                {-0.5, -0.375, -0.4375, -0.0625, -0.25, -0.1875}, -- NodeBox9
                {0, -0.375, -0.4375, 0.4375, -0.25, -0.1875}, -- NodeBox10
                {0.0625, -0.375, -0.125, 0.5, -0.25, 0.125}, -- NodeBox11
                {0.0625, -0.375, 0.1875, 0.5, -0.25, 0.4375}, -- NodeBox12
                {-0.4375, -0.25, -0.5, -0.1875, -0.125, -0.0625}, -- NodeBox13
                {-0.125, -0.25, -0.4375, 0.125, -0.125, 0}, -- NodeBox14
                {0.25, -0.25, -0.5, 0.5, -0.125, -0.0625}, -- NodeBox15
                {0.1875, -0.25, 0.0625, 0.4375, -0.125, 0.5}, -- NodeBox16
                {-0.125, -0.25, 0.0625, 0.125, -0.125, 0.5}, -- NodeBox17
                {-0.5, -0.25, 0.0625, -0.25, -0.125, 0.5}, -- NodeBox18
                {0, -0.125, -0.4375, 0.4375, 0, -0.1875}, -- NodeBox19
                {-0.5, -0.125, -0.5, -0.0625, 0, -0.25}, -- NodeBox20
                {-0.5, -0.125, -0.125, -0.0625, 0, 0.125}, -- NodeBox21
                {-0.5, -0.125, 0.25, -0.0625, 0, 0.5}, -- NodeBox22
                {0.0625, -0.125, 0.25, 0.5, 0, 0.5}, -- NodeBox23
                {0.0625, -0.125, -0.125, 0.5, 0, 0.125}, -- NodeBox24
                {-0.4375, 0, 0.0625, -0.1875, 0.125, 0.5}, -- NodeBox28
                {-0.0625, 0, 0.0625, 0.1875, 0.125, 0.5}, -- NodeBox29
                {0.25, 0, 0.0625, 0.5, 0.125, 0.5}, -- NodeBox30
                {0.1875, 0, -0.5, 0.4375, 0.125, -0.0625}, -- NodeBox31
                {-0.125, 0, -0.4375, 0.125, 0.125, 0}, -- NodeBox32
                {-0.5, 0, -0.4375, -0.25, 0.125, 0}, -- NodeBox33
                {0.0625, 0.125, -0.125, 0.5, 0.25, 0.125}, -- NodeBox34
                {0.0625, 0.125, 0.1875, 0.5, 0.25, 0.4375}, -- NodeBox35
                {0.0625, 0.125, -0.5, 0.5, 0.25, -0.25}, -- NodeBox36
                {-0.5, 0.125, -0.5, -0.0625, 0.25, -0.25}, -- NodeBox37
                {-0.5, 0.125, -0.125, -0.0625, 0.25, 0.125}, -- NodeBox38
                {-0.4375, 0.125, 0.25, 0, 0.25, 0.5}, -- NodeBox39
                {-0.4375, 0.25, -0.5, -0.1875, 0.375, -0.0625}, -- NodeBox40
                {-0.0625, 0.25, -0.4375, 0.1875, 0.375, 0}, -- NodeBox41
                {0.25, 0.25, -0.4375, 0.5, 0.375, 0}, -- NodeBox42
                {0.1875, 0.25, 0.0625, 0.4375, 0.375, 0.5}, -- NodeBox43
                {-0.125, 0.25, 0.0625, 0.125, 0.375, 0.5}, -- NodeBox44
                {-0.5, 0.25, 0, -0.25, 0.375, 0.4375}, -- NodeBox45
                {-0.4375, 0.375, -0.4375, 0, 0.5, -0.1875}, -- NodeBox46
                {0.0625, 0.375, -0.4375, 0.5, 0.5, -0.1875}, -- NodeBox47
                {0.0625, 0.375, -0.125, 0.5, 0.5, 0.125}, -- NodeBox48
                {0.0625, 0.375, 0.1875, 0.5, 0.5, 0.4375}, -- NodeBox49
                {-0.4375, 0.375, 0.1875, 0, 0.5, 0.4375}, -- NodeBox50
                {-0.4375, 0.375, -0.125, 0, 0.5, 0.125}, -- NodeBox51
            }
        },
        groups = {oddly_breakable_by_hand = 3, falling_node = 1, heatable =15},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        on_construct = function(pos)
            --length(i.e. difficulty of firing), interval for checks (speed)
            ncrafting.set_firing(pos, 40, 10)
        end,
        on_dig = function(pos, node, digger)
            return ncrafting.on_dig_pottery(pos, node, digger, 40)
        end,
        on_timer = function(pos, _elapsed)
            return ncrafting.fire_pottery(pos, 'tech:roof_tile_loose_unfired',
                                          'tech:roof_tile_loose', 40, 850)
        end,
})

core.register_node("tech:roof_tile_loose", {
        description = S("Loose Roof Tile"),
        tiles = {"tech_roof_tiles.png"},
        stack_max = EXILE.stack_max_medium/2,
        drawtype = "nodebox",
        paramtype = "light",
        paramtype2 = "facedir",
        node_box = {
            type = "fixed",
            fixed = {
                {-0.5, -0.5, -0.5, -0.25, -0.375, -0.0625}, -- NodeBox1
                {-0.5, -0.5, 0.0625, -0.25, -0.375, 0.5}, -- NodeBox2
                {-0.125, -0.5, -0.5, 0.125, -0.375, -0.0625}, -- NodeBox3
                {0.25, -0.5, -0.5, 0.5, -0.375, -0.0625}, -- NodeBox4
                {-0.125, -0.5, 0.0625, 0.125, -0.375, 0.5}, -- NodeBox5
                {0.25, -0.5, 0.0625, 0.5, -0.375, 0.5}, -- NodeBox6
                {-0.5, -0.375, 0.25, -0.0625, -0.25, 0.5}, -- NodeBox7
                {-0.5, -0.375, -0.0625, -0.0625, -0.25, 0.1875}, -- NodeBox8
                {-0.5, -0.375, -0.4375, -0.0625, -0.25, -0.1875}, -- NodeBox9
                {0, -0.375, -0.4375, 0.4375, -0.25, -0.1875}, -- NodeBox10
                {0.0625, -0.375, -0.125, 0.5, -0.25, 0.125}, -- NodeBox11
                {0.0625, -0.375, 0.1875, 0.5, -0.25, 0.4375}, -- NodeBox12
                {-0.4375, -0.25, -0.5, -0.1875, -0.125, -0.0625}, -- NodeBox13
                {-0.125, -0.25, -0.4375, 0.125, -0.125, 0}, -- NodeBox14
                {0.25, -0.25, -0.5, 0.5, -0.125, -0.0625}, -- NodeBox15
                {0.1875, -0.25, 0.0625, 0.4375, -0.125, 0.5}, -- NodeBox16
                {-0.125, -0.25, 0.0625, 0.125, -0.125, 0.5}, -- NodeBox17
                {-0.5, -0.25, 0.0625, -0.25, -0.125, 0.5}, -- NodeBox18
                {0, -0.125, -0.4375, 0.4375, 0, -0.1875}, -- NodeBox19
                {-0.5, -0.125, -0.5, -0.0625, 0, -0.25}, -- NodeBox20
                {-0.5, -0.125, -0.125, -0.0625, 0, 0.125}, -- NodeBox21
                {-0.5, -0.125, 0.25, -0.0625, 0, 0.5}, -- NodeBox22
                {0.0625, -0.125, 0.25, 0.5, 0, 0.5}, -- NodeBox23
                {0.0625, -0.125, -0.125, 0.5, 0, 0.125}, -- NodeBox24
                {-0.4375, 0, 0.0625, -0.1875, 0.125, 0.5}, -- NodeBox28
                {-0.0625, 0, 0.0625, 0.1875, 0.125, 0.5}, -- NodeBox29
                {0.25, 0, 0.0625, 0.5, 0.125, 0.5}, -- NodeBox30
                {0.1875, 0, -0.5, 0.4375, 0.125, -0.0625}, -- NodeBox31
                {-0.125, 0, -0.4375, 0.125, 0.125, 0}, -- NodeBox32
                {-0.5, 0, -0.4375, -0.25, 0.125, 0}, -- NodeBox33
                {0.0625, 0.125, -0.125, 0.5, 0.25, 0.125}, -- NodeBox34
                {0.0625, 0.125, 0.1875, 0.5, 0.25, 0.4375}, -- NodeBox35
                {0.0625, 0.125, -0.5, 0.5, 0.25, -0.25}, -- NodeBox36
                {-0.5, 0.125, -0.5, -0.0625, 0.25, -0.25}, -- NodeBox37
                {-0.5, 0.125, -0.125, -0.0625, 0.25, 0.125}, -- NodeBox38
                {-0.4375, 0.125, 0.25, 0, 0.25, 0.5}, -- NodeBox39
                {-0.4375, 0.25, -0.5, -0.1875, 0.375, -0.0625}, -- NodeBox40
                {-0.0625, 0.25, -0.4375, 0.1875, 0.375, 0}, -- NodeBox41
                {0.25, 0.25, -0.4375, 0.5, 0.375, 0}, -- NodeBox42
                {0.1875, 0.25, 0.0625, 0.4375, 0.375, 0.5}, -- NodeBox43
                {-0.125, 0.25, 0.0625, 0.125, 0.375, 0.5}, -- NodeBox44
                {-0.5, 0.25, 0, -0.25, 0.375, 0.4375}, -- NodeBox45
                {-0.4375, 0.375, -0.4375, 0, 0.5, -0.1875}, -- NodeBox46
                {0.0625, 0.375, -0.4375, 0.5, 0.5, -0.1875}, -- NodeBox47
                {0.0625, 0.375, -0.125, 0.5, 0.5, 0.125}, -- NodeBox48
                {0.0625, 0.375, 0.1875, 0.5, 0.5, 0.4375}, -- NodeBox49
                {-0.4375, 0.375, 0.1875, 0, 0.5, 0.4375}, -- NodeBox50
                {-0.4375, 0.375, -0.125, 0, 0.5, 0.125}, -- NodeBox51
            }
        },
        groups = {oddly_breakable_by_hand = 3, falling_node = 1},
        sounds = nodes_nature.node_sound_stone_defaults(),
})

core.register_node("tech:roof_tile", {
        description = S("Roof Tile"),
        tiles = {"tech_roof_tiles.png"},
        stack_max = EXILE.stack_max_medium,
        drawtype = "nodebox",
        paramtype2 = "facedir",
        node_box = {
            type = "fixed",
            fixed = {
                {-0.5, 0.25, 0.125, -0.25, 0.5, 0.5}, -- s1
                {-0.5, 0, -0.0625, -0.25, 0.25, 0.3125}, -- s2
                {-0.5, -0.25, -0.25, -0.25, 0, 0.125}, -- s3
                {-0.5, -0.5, -0.5, -0.25, -0.25, -0.125}, -- s4
                {0.25, 0.25, 0.125, 0.5, 0.5, 0.5}, -- s5
                {0.25, -0.5, -0.5, 0.5, -0.25, -0.125}, -- s6
                {0.25, 0, -0.0625, 0.5, 0.25, 0.3125}, -- s7
                {0.25, -0.25, -0.25, 0.5, 0, 0.125}, -- s8
                {-0.25, 0.25, 0.125, 0.25, 0.4375, 0.5}, -- NodeBox23
                {-0.25, 0, -0.0625, 0.25, 0.1875, 0.3125}, -- NodeBox24
                {-0.25, -0.25, -0.25, 0.25, -0.0625, 0.125}, -- NodeBox25
                {-0.25, -0.5, -0.5, 0.25, -0.3125, -0.125}, -- NodeBox26
                {-0.25, -0.3125, -0.3125, 0.25, -0.25, -0.125}, -- NodeBox30
                {-0.25, -0.0625, -0.125, 0.25, 0, 0.125}, -- NodeBox32
                {-0.25, 0.1875, 0.0625, 0.25, 0.25, 0.3125}, -- NodeBox33
                {-0.25, 0.4375, 0.3125, 0.25, 0.5, 0.5}, -- NodeBox34
            }
        },
        groups = {cracky = 3, oddly_breakable_by_hand = 1},
        sounds = nodes_nature.node_sound_stone_defaults(),
})

core.register_node("tech:roof_tile_oc", {
        description = S("Roof Tile (outer corner)"),
        tiles = {"tech_roof_tiles.png"},
        stack_max = EXILE.stack_max_medium,
        drawtype = "nodebox",
        paramtype2 = "facedir",
        node_box = {
            type = "fixed",
            fixed = {
                {-0.5, 0.1875, 0.25, -0.25, 0.5, 0.5}, -- s1
                {-0.25, -0.0625, 0, 0, 0.25, 0.25}, -- NodeBox40
                {0, -0.3125, -0.25, 0.25, 0, 0}, -- NodeBox41
                {0.25, -0.5, -0.5, 0.5, -0.25, -0.25}, -- NodeBox42
                {-0.5, -0.5, -0.5, 0.25, -0.3125, -0.25}, -- NodeBox43
                {-0.5, -0.25, -0.25, 0, -0.0625, 0}, -- NodeBox44
                {-0.5, 0, 0, -0.25, 0.1875, 0.25}, -- NodeBox45
                {-0.25, 0, 0.25, 0, 0.1875, 0.5}, -- NodeBox47
                {0, -0.25, 0, 0.25, -0.0625, 0.5}, -- NodeBox48
                {0.25, -0.5, -0.25, 0.5, -0.3125, 0.5}, -- NodeBox49
                {-0.5, 0.1875, 0.125, -0.25, 0.3125, 0.25}, -- NodeBox54
                {-0.25, 0.1875, 0.25, -0.125, 0.3125, 0.5}, -- NodeBox55
                {-0.5, -0.0625, -0.125, 0, 0.0625, 0}, -- NodeBox56
                {0, -0.0625, 0, 0.125, 0.0625, 0.5}, -- NodeBox57
                {0.25, -0.3125, -0.25, 0.375, -0.1875, 0.5}, -- NodeBox58
                {-0.5, -0.3125, -0.375, 0.25, -0.1875, -0.25}, -- NodeBox59
            }
        },
        groups = {cracky = 3, oddly_breakable_by_hand = 1},
        sounds = nodes_nature.node_sound_stone_defaults(),
})

core.register_node("tech:roof_tile_ic", {
        description = S("Roof Tile (inner corner)"),
        tiles = {"tech_roof_tiles.png"},
        stack_max = EXILE.stack_max_medium,
        drawtype = "nodebox",
        paramtype2 = "facedir",
        node_box = {
            type = "fixed",
            fixed = {
                {-0.5, 0.1875, 0.25, -0.25, 0.5, 0.5}, -- s1
                {-0.25, -0.0625, 0, 0, 0.25, 0.25}, -- NodeBox40
                {0, -0.3125, -0.25, 0.25, 0, 0}, -- NodeBox41
                {0.25, -0.5, -0.5, 0.5, -0.25, -0.25}, -- NodeBox42
                {-0.125, -0.3125, -0.5, 0.25, -0.125, -0.25}, -- NodeBox60
                {-0.375, -0.0625, -0.5, 0, 0.125, 0}, -- NodeBox61
                {-0.5, 0.1875, -0.5, -0.25, 0.375, 0.25}, -- NodeBox62
                {-0.25, 0.1875, 0.25, 0.5, 0.375, 0.5}, -- NodeBox63
                {0, -0.0625, 0, 0.5, 0.125, 0.375}, -- NodeBox64
                {0.25, -0.3125, -0.25, 0.5, -0.125, 0.125}, -- NodeBox65
                {-0.125, -0.125, -0.5, 0.0625, -0.0625, -0.25}, -- NodeBox66
                {-0.375, 0.125, -0.5, -0.1875, 0.1875, 0}, -- NodeBox67
                {-0.5, 0.375, -0.5, -0.375, 0.5, 0.25}, -- NodeBox68
                {-0.25, 0.375, 0.375, 0.5, 0.5, 0.5}, -- NodeBox69
                {0, 0.125, 0.1875, 0.5, 0.1875, 0.375}, -- NodeBox70
                {0.25, -0.125, -0.0625, 0.5, -0.0625, 0.125}, -- NodeBox71
            }
        },
        groups = {cracky = 3, oddly_breakable_by_hand = 1},
        sounds = nodes_nature.node_sound_stone_defaults(),
})


--ROOF TILE RECIPES
-----------------------------------------------------

--unfired loose tiles
crafting.register_recipe({
        type = "brick_makers_bench",
        output = "tech:roof_tile_loose_unfired",
        items = {'nodes_nature:clay_wet 6'},
        level = 1,
        always_known = true,
        sound = {name = "nodes_nature_dirt_footstep", pitch={0.6, 0.85}}
})

--usable roof tiles
crafting.register_recipe({
        type = "brick_makers_bench",
        output = "tech:roof_tile 6",
        items = {'tech:roof_tile_loose'},
        level = 1,
        always_known = true,
})


--switch inner/outer/default tiles:

-- inner roof tile from default
crafting.register_recipe({
        type = "brick_makers_bench_mixing",
        output = "tech:roof_tile_ic",
        items = {"tech:roof_tile"},
        level = 1,
        always_known = true,
})

-- outer roof tile from default
crafting.register_recipe({
        type = "brick_makers_bench_mixing",
        output = "tech:roof_tile_oc",
        items = {"tech:roof_tile"},
        level = 1,
        always_known = true,
})

-- default roof tile from inner
crafting.register_recipe({
        type = "brick_makers_bench_mixing",
        output = "tech:roof_tile",
        items = {"tech:roof_tile_ic"},
        level = 1,
        always_known = true,
})

-- default roof tile from outer
crafting.register_recipe({
        type = "brick_makers_bench_mixing",
        output = "tech:roof_tile",
        items = {"tech:roof_tile_oc"},
        level = 1,
        always_known = true,
})

--FIRED CLAY TILE BLOCKS
--------------------------------------

-- solid block of tiles, fired, matches the roof tiles, can make tiled stairs

core.register_node("tech:tile_block_unfired", {
        description = S("Tile Block (unfired)"),
        tiles = {"tech_roof_tiles_unfired.png"},
        stack_max = EXILE.stack_max_medium/2,
        drawtype = "normal",
        paramtype = "light",
        paramtype2 = "facedir",
        groups = {oddly_breakable_by_hand = 3, falling_node = 1, heatable =15},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        on_construct = function(pos)
            --length(i.e. difficulty of firing), interval for checks (speed)
            ncrafting.set_firing(pos, 40, 10)
        end,
        on_dig = function(pos, node, digger)
            return ncrafting.on_dig_pottery(pos, node, digger, 40)
        end,
        on_timer = function(pos, _elapsed)
            return ncrafting.fire_pottery(pos, 'tech:tile_block_unfired',
                                          'tech:tile_block_loose', 40, 850)
	end,
})


-- callback to start timer for turning loose tile into non-loose after being placed by a player
local loose_tile_texture = "tech_roof_tiles.png^[colorize:#AAA:40"
local loose_tile_after_place_node = function(pos, placer, _itemstack, _pt)
    -- placed by player? -> start timer
    if core.is_player(placer) then
        core.get_node_timer(pos):start(30)
        --core.log("loose tile timer started")
    end
end

core.register_node("tech:tile_block_loose", {
        description = S("Tile Block (Loose)"),
        tiles = {loose_tile_texture},
        stack_max = EXILE.stack_max_medium/2,
        drawtype = "normal",
        paramtype = "light",
        paramtype2 = "facedir",
        groups = {cracky = 3, oddly_breakable_by_hand = 3, craft_ground = 1},
        sounds = nodes_nature.node_sound_stone_defaults(),
        after_place_node = loose_tile_after_place_node,
        on_timer = function(pos, _elapsed)
            local p2 = core.get_node(pos).param2
            core.set_node(pos, { name = "tech:tile_block", param2 = p2 })
        end
})

core.register_node("tech:tile_block", {
        description = S("Tile Block"),
        tiles = {"tech_roof_tiles.png"},
        stack_max = EXILE.stack_max_medium/2,
        drawtype = "normal",
        paramtype = "light",
        paramtype2 = "facedir",
        groups = {cracky = 3, craft_ground = 1},
        sounds = nodes_nature.node_sound_stone_defaults(),
        drop = "tech:tile_block_loose",
})

-- unfired tile block
crafting.register_recipe({
        type = "brick_makers_bench",
        output = "tech:tile_block_unfired",
        items = {'nodes_nature:clay_wet 1'},
        level = 1,
        always_known = true,
        sound = {name = "nodes_nature_dirt_footstep", pitch={0.6, 0.85}}
})

-- register slab_tile_loose, stair_tile_loose, stair_inner_tile_loose and stair_outer_tile_loose
-- before non-loose versions! Otherwise it cannot be registered as drop type of non-loose ones.
stairs.register_stair_and_slab({
    "tile_loose",
    "tech:tile_block_loose",
    "brick_makers_bench_mixing",
    "true",
    "brick_makers_bench_mixing",
    {cracky = 3, oddly_breakable_by_hand = 3, craft_ground = 1},
    {loose_tile_texture},
    S("Tile Stair (Loose)"),
    S("Tile Slab (Loose)"),
    EXILE.stack_max_medium,
    nodes_nature.node_sound_stone_defaults()
})

-- add callbacks for slab_tile_loose, stair_tile_loose, stair_inner_tile_loose and stair_outer_tile_loose
local stairs_type = {"slab", "stair", "stair_inner", "stair_outer"}
--local function add_callbacks_to_loose_tile_stairs()
for _, type in pairs(stairs_type) do
    core.override_item(
        "stairs:"..type.."_tile_loose",
        {
            after_place_node = loose_tile_after_place_node,
            on_timer = function(pos, _elapsed)
                --core.log(type.."_tile_loose to "..type.."_tile")
                local p2 = core.get_node(pos).param2
                core.set_node(pos, { name = "stairs:"..type.."_tile", param2 = p2 })
            end
        }
    )
end
--end

--add_callbacks_to_loose_tile_stairs()

-- non-loose tile slabs and stairs
-- dropping loose versions registered above
stairs.register_stair_and_slab({
    "tile",
    "tech:tile_block",
    "brick_makers_bench_mixing",
    "true",
    "brick_makers_bench_mixing",
    {cracky = 3, craft_ground = 1},
    {"tech_roof_tiles.png"},
    S("Tile Stair"),
    S("Tile Slab"),
    EXILE.stack_max_medium,
    nodes_nature.node_sound_stone_defaults(),
    nil,
    "tech:tile_loose"
})


--------------------------------------------------------------------
--MASONRY WITH MORTAR
--made by applying mortar to regular bricks and blocks
--added mortar binds them so not diggable by hand or falling.
--drop unmortared stone.

local function register_mortar_nodes (list, _mortar_type, brick_mortar_type,
                                      block_mortar_type,
                                      brick_mortar_recycle_type,
                                      block_mortar_recycle_type, sediment)
    brick_mortar_recycle_type = brick_mortar_recycle_type or brick_mortar_type
    block_mortar_recycle_type = block_mortar_recycle_type or block_mortar_type

    for i in ipairs(list) do
        local name = list[i][1]
        local desc = list[i][2]
        local hardness = list[i][3]
        local brick = core.registered_nodes["nodes_nature:"..name.."_brick"]
        local block = core.registered_nodes["nodes_nature:"..name.."_block"]


        --blocks and bricks
        --Bricks
        core.register_node(
            "tech:"..name.."_brick_mortar", {
                description = S("@1 Brick with Mortar", desc),
                tiles = {brick.tiles[1].."^tech_mortar_brick.png"},
                drop = brick.name,
                paramtype2 = "facedir",
                stack_max = EXILE.stack_max_bulky *3,
                groups = {cracky = hardness, masonry = 1, craft_ground = 1},
                sounds = nodes_nature.node_sound_stone_defaults(),
        })

        --block
        core.register_node(
            "tech:"..name.."_block_mortar", {
                description = S("@1 Block with Mortar", desc),
                tiles = {block.tiles[1].."^tech_mortar_block.png"},
                paramtype2 = "facedir",
                drop = block.name,
                stack_max = EXILE.stack_max_bulky *2,
                groups = {cracky = hardness, masonry = 1, craft_ground = 1},
                sounds = nodes_nature.node_sound_stone_defaults(),
        })

        --stairs and slabs
        --brick
        stairs.register_stair_and_slab({
            name.."_brick_mortar",
            "tech:"..name.."_brick_mortar",
            "none",
            "false",
            brick_mortar_recycle_type,
            {cracky = hardness, craft_ground = 1},
            {brick.tiles[1].."^tech_mortar_brick.png"},
            S("@1 Brick with Mortar Stair", desc),
            S("@1 Brick with Mortar Slab", desc),
            EXILE.stack_max_bulky * 6,
            nodes_nature.node_sound_stone_defaults()
        })

        --block
        if sediment ~= true then
            -- masonry table's cluttered bad, so let's say you can't easily make
            --  block stairs and slabs from the four crumbly sedimentary rocks
            stairs.register_stair_and_slab({
                name.."_block_mortar",
                "tech:"..name.."_block_mortar",
                "none",
                "false",
                block_mortar_recycle_type,
                {cracky = hardness, craft_ground = 1},
                {block.tiles[1].."^tech_mortar_block.png"},
                S("@1 Block with Mortar Stair", desc),
                S("@1 Block with Mortar Slab", desc),
                EXILE.stack_max_bulky * 4,
                nodes_nature.node_sound_stone_defaults()
            })
        end
    end
end


local sediments = {
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"claystone", SC("tech:brick", "Claystone"), 3},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"siltstone", SC("tech:brick", "Siltstone"), 3},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"sandstone", SC("tech:brick", "Sandstone"), 3},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"conglomerate", SC("tech:brick", "Conglomerate"), 3},
}

local stones = {
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"coquina", SC("tech:brick", "Coquina"), 3},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"limestone", SC("tech:brick", "Limestone"), 3},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"ironstone", SC("tech:brick", "Ironstone"), 3},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"granite", SC("tech:brick", "Granite"), 1},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"basalt", SC("tech:brick", "Basalt"), 2},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"scoria", SC("tech:brick", "Scoria"), 3},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"gneiss", SC("tech:brick", "Gneiss"), 1},
    -- TR: in ""@1 Brick with mortar" or  ""@1 Block with mortar"
    {"jade", SC("tech:brick", "Jade"), 1},
}
local bmb = 'brick_makers_bench'
local bmb_blocks = 'brick_makers_bench_blocks'
local bmb_bricks = 'brick_makers_bench_bricks'
local bmb_mixing = 'brick_makers_bench_mixing'
local mb = 'masonry_bench'
local mb_bricks = 'masonry_bench_bricks'
--local mb_bricks_m = 'masonry_bench_bricks_mortar'

local mb_blocks = nil -- 'masonry_bench_blocks'
--local mb_blocks_m = 'masonry_bench_blocks_mortar'
local mb_mixing = nil -- 'masonry_bench_mixing'
--register_mortar_nodes (list, mortar_type,brick_mortar_type, block_mortar_type,
--              brick_mortar_recycle_type, block_mortar_recycle_type, sediment)

register_mortar_nodes (sediments, { bmb }, { bmb_bricks }, { bmb_blocks }, { bmb_mixing }, { bmb_mixing }, true)
register_mortar_nodes (stones, { mb }, { mb_bricks }, { mb_blocks }, { mb_mixing }, { mb_mixing })
