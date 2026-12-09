local c_alpha = EXILE.compat_alpha

local S = ropes.S
local SC = ropes.SC

local function rope_box_tiles(count, tint)
    return {
        string.format("ropes_ropebox_front_%i.png^[colorize:%s"..
                      "^ropes_ropebox_front_%i.png^ropes_%i.png",
                      count, tint, count, count),
        string.format("ropes_ropebox_front_%i.png^[colorize:%s"..
                      "^ropes_ropebox_front_%i.png^ropes_%i.png",
                      count, tint, count, count),
        string.format("ropes_ropebox_side.png^[colorize:%s"..
                      "^ropes_ropebox_side.png", tint),
        string.format("ropes_ropebox_side.png^[colorize:%s"..
                      "^ropes_ropebox_side.png", tint),
        string.format("ropes_ropebox_front_%i.png^[colorize:%s"..
                      "^ropes_ropebox_front_%i.png^ropes_%i.png",
                      count, tint, count, count),
        string.format("ropes_ropebox_front_%i.png^[colorize:%s"..
                      "^ropes_ropebox_front_%i.png^ropes_%i.png",
                      count, tint, count, count),
    }
end

local rope_box_data = {
    {
        node={
            {-0.125, -0.125, -0.25, 0.125, 0.125, 0.25}, -- pulley
            {-0.125, -0.25, -0.125, 0.125, 0.25, 0.125}, -- pulley
            {-0.125, -0.1875, -0.1875, 0.125, 0.1875, 0.1875}, -- pulley_core
            {-0.1875, -0.5, -0.125, -0.125, 0.125, 0.125}, -- support
            {0.125, -0.5, -0.125, 0.1875, 0.125, 0.125}, -- support
        },
        --selection = {-0.1875, -0.5, -0.25, 0.1875, 0.25, 0.25}, -- selection
        tiles = 1,
    },
    {
        node={
            {-0.1875, -0.125, -0.25, 0.1875, 0.125, 0.25}, -- pulley
            {-0.1875, -0.25, -0.125, 0.1875, 0.25, 0.125}, -- pulley
            {-0.1875, -0.1875, -0.1875, 0.1875, 0.1875, 0.1875}, -- pulley_core
            {-0.25, -0.5, -0.125, -0.1875, 0.125, 0.125}, -- support
            {0.1875, -0.5, -0.125, 0.25, 0.125, 0.125}, -- support
        },
        --selection = {-0.1875, -0.5, -0.25, 0.1875, 0.25, 0.25}, -- selection
        tiles = 2,
    },
    {
        node={
            {-0.25, -0.125, -0.25, 0.25, 0.125, 0.25}, -- pulley
            {-0.25, -0.25, -0.125, 0.25, 0.25, 0.125}, -- pulley
            {-0.25, -0.1875, -0.1875, 0.25, 0.1875, 0.1875}, -- pulley_core
            {-0.3125, -0.5, -0.125, -0.25, 0.125, 0.125}, -- support
            {0.25, -0.5, -0.125, 0.3125, 0.125, 0.125}, -- support
        },
        --selection = {-0.3125, -0.5, -0.25, 0.3125, 0.25, 0.25}, -- selection
        tiles = 3,
    },
    {
        node={
            {-0.3125, -0.125, -0.25, 0.3125, 0.125, 0.25}, -- pulley
            {-0.3125, -0.25, -0.125, 0.3125, 0.25, 0.125}, -- pulley
            {-0.3125, -0.1875, -0.1875, 0.3125, 0.1875, 0.1875}, -- pulley_core
            {-0.375, -0.5, -0.125, -0.3125, 0.125, 0.125}, -- support
            {0.3125, -0.5, -0.125, 0.375, 0.125, 0.125}, -- support
        },
        --selection = {-0.375, -0.5, -0.25, 0.375, 0.25, 0.25}, -- selection
        tiles = 4,
    },
    {
        node={
            {-0.375, -0.125, -0.25, 0.375, 0.125, 0.25}, -- pulley
            {-0.375, -0.25, -0.125, 0.375, 0.25, 0.125}, -- pulley
            {-0.375, -0.1875, -0.1875, 0.375, 0.1875, 0.1875}, -- pulley_core
            {-0.4375, -0.5, -0.125, -0.375, 0.125, 0.125}, -- support
            {0.375, -0.5, -0.125, 0.4375, 0.125, 0.125}, -- support
        },
        --selection = {-0.4375, -0.5, -0.25, 0.4375, 0.25, 0.25}, -- selection
        tiles = 5,
    },
    {
        node={
            {-0.1875, -0.1875, -0.3125, 0.1875, 0.1875, 0.3125}, -- pulley
            {-0.1875, -0.3125, -0.1875, 0.1875, 0.3125, 0.1875}, -- pulley
            {-0.1875, -0.25, -0.25, 0.1875, 0.25, 0.25}, -- pulley_core
            {-0.25, -0.5, -0.125, -0.1875, 0.125, 0.125}, -- support
            {0.1875, -0.5, -0.125, 0.25, 0.125, 0.125}, -- support
        },
        --selection = {-0.1875, -0.5, -0.3125, 0.1875, 0.3125, 0.3125}, -- selection
        tiles = 2,
    },
    {
        node={
            {-0.25, -0.1875, -0.3125, 0.25, 0.1875, 0.3125}, -- pulley
            {-0.25, -0.3125, -0.1875, 0.25, 0.3125, 0.1875}, -- pulley
            {-0.25, -0.25, -0.25, 0.25, 0.25, 0.25}, -- pulley_core
            {-0.3125, -0.5, -0.125, -0.25, 0.125, 0.125}, -- support
            {0.25, -0.5, -0.125, 0.3125, 0.125, 0.125}, -- support
        },
        --selection = {-0.3125, -0.5, -0.3125, 0.3125, 0.3125, 0.3125}, -- selection
        tiles = 3,
    },
    {
        node={
            {-0.3125, -0.1875, -0.3125, 0.3125, 0.1875, 0.3125}, -- pulley
            {-0.3125, -0.3125, -0.1875, 0.3125, 0.3125, 0.1875}, -- pulley
            {-0.3125, -0.25, -0.25, 0.3125, 0.25, 0.25}, -- pulley_core
            {-0.375, -0.5, -0.125, -0.3125, 0.125, 0.125}, -- support
            {0.3125, -0.5, -0.125, 0.375, 0.125, 0.125}, -- support
        },
        --selection = {-0.375, -0.5, -0.3125, 0.375, 0.3125, 0.3125}, -- selection
        tiles = 4,
    },
    {
        node={
            {-0.375, -0.1875, -0.3125, 0.375, 0.1875, 0.3125}, -- pulley
            {-0.375, -0.3125, -0.1875, 0.375, 0.3125, 0.1875}, -- pulley
            {-0.375, -0.25, -0.25, 0.375, 0.25, 0.25}, -- pulley_core
            {-0.4375, -0.5, -0.125, -0.375, 0.125, 0.125}, -- support
            {0.375, -0.5, -0.125, 0.4375, 0.125, 0.125}, -- support
        },
        --selection_bottom = {-0.4375, -0.5, -0.3125, 0.4375, 0.3125, 0.3125}, -- selection
        tiles = 5,
    }
}

local function register_rope_block(multiple, max_multiple, name_prefix,
                                   node_prefix, tint, flammable)
    local node_name = string.format("ropes:%s%irope_block",
                                    node_prefix, multiple)
    local rope_block_def = {
        -- TR: item, a rope drum + winch, combined; @1 item name; @2: length
        -- ex: "Wooden Ropebox 48m"
        description = SC("ropes:box", "@1 @2m",
                         name_prefix, ropes.ropeLength*multiple),
        _doc_items_create_entry = false,
        drawtype="nodebox",
        sunlight_propagates = true,
        paramtype = "light",
        paramtype2 = "wallmounted",
        use_texture_alpha = c_alpha.clip,
        walkable = false,
        climbable = true,
        tiles = rope_box_tiles(rope_box_data[multiple].tiles, tint),
        node_box = {
            type = "fixed",
            fixed = rope_box_data[multiple].node
        },
        selection_box = {type="regular"},
        collision_box = {type="regular"},
        groups = {choppy=2, oddly_breakable_by_hand=1, rope_block = 1},
        sounds = {
            footstep = {name = "ropes_creak", gain = 0.5},
            dig = {
                      name = "ropes_box_rolling",
                      gain = (math.random(80,100)/100),
                      pitch = (math.random(90,160)/100)
                  },
            dug = {
                      name = "nodes_nature_dig_choppy",
                      gain = 1,
                      pitch = 1
                  },
        },

        after_place_node = function(pos, placer)
            local pos_below = {x=pos.x, y=pos.y-1, z=pos.z}
            local placer_name = placer:get_player_name()

            if core.is_protected(pos_below, placer_name)
                and not core.check_player_privs(placer,
                                                "protection_bypass") then
                return
            end

            local node_below = core.get_node(pos_below)
            if node_below.name == "air" then
                core.add_node(pos_below, {name="ropes:rope_bottom"})
                local meta = core.get_meta(pos_below)
                meta:set_int("length_remaining", ropes.ropeLength*multiple)
                meta:set_int("length_max", ropes.ropeLength*multiple)
                meta:set_string("placer", placer:get_player_name())
            end
        end,

        after_destruct = function(pos)
            local pos_below = {x=pos.x, y=pos.y-1, z=pos.z}
            ropes.destroy_rope(pos_below, {'ropes:rope', 'ropes:rope_bottom'})
        end
    }

    -- If this number is higher than permitted, we still want to register the block (in case
    -- some were already placed in-world) but we want to hide it from creative inventory
    -- and if someone digs it we want to disintegrate it into its component parts to prevent
    -- reuse.
    if multiple > max_multiple then
        rope_block_def.groups.not_in_creative_inventory = 1
        rope_block_def.drop = string.format("ropes:%s1rope_block %i",
                                            node_prefix, multiple)
    end

    if flammable then
        rope_block_def.groups.flammable = flammable

        core.register_craft({
                type = "fuel",
                recipe = node_name,
                burntime = ropes.rope_burn_time * multiple
                    + ropes.wood_burn_time,
        })
    end

    core.register_node(node_name, rope_block_def)

    if (multiple ~= 1) then
        -- Only register a recipe to craft this if it's within the permitted multiple range
        if multiple <= max_multiple then
            for i = 1, multiple-1 do
                local rec = {string.format("ropes:%s%irope_block",
                                           node_prefix, i)}
                for _ = 1, multiple-i do
                    table.insert(rec, "ropes:ropesegment")
                end
                --[[
                    core.register_craft({
                    output = node_name,
                    type = "shapeless",
                    recipe = rec
                    })
                ]]
            end
        end

    end

end

-- TR: any part of a rope, displayed when using the zoom key
local rope_description = S("Rope")

local rope_def = {
    description = rope_description,
    walkable = false,
    climbable = true,
    sunlight_propagates = true,
    paramtype = "light",
    use_texture_alpha = c_alpha.clip,
    drop = "",
    tiles = { "ropes_3.png", "ropes_3.png", "ropes_3.png",
              "ropes_3.png", "ropes_5.png", "ropes_5.png" },
    groups = {choppy=2, flammable=2, not_in_creative_inventory=1},
    sounds =  nodes_nature.node_sound_leaves_defaults({
            footstep = {name = "ropes_creak", gain = 0.5},
            dig = "__group",
            dug = "__group",
    }),
    drawtype = "nodebox",
    node_box = {
        type = "connected",
        fixed = {-1/16, -1/2, -1/16, 1/16, 1/2, 1/16},
        connect_top = {-1/16, 1/2, -1/16, 1/16, 3/4, 1/16}
    },
    connects_to = {"group:rope_block"},
    connect_sides = {"top"},
    collision_box = {type="regular"},
    selection_box = {
        type = "fixed",
        fixed = {-1/8, -1/2, -1/8, 1/8, 1/2, 1/8},
    },
    after_destruct = function(pos)
        ropes.hanging_after_destruct(pos,
                                     "ropes:rope_top",
                                     "ropes:rope",
                                     "ropes:rope_bottom")
    end,
}

local rope_extension_timer = ropes.make_rope_on_timer("ropes:rope")

local rope_bottom_def = {
    description = rope_description,
    _doc_items_create_entry = false,
    walkable = false,
    climbable = true,
    sunlight_propagates = true,
    paramtype = "light",
    use_texture_alpha = c_alpha.clip,
    drop = "",
    tiles = { "ropes_3.png", "ropes_3.png", "ropes_3.png",
              "ropes_3.png", "ropes_5.png", "ropes_5.png" },
    drawtype = "nodebox",
    groups = {choppy=2, flammable=2, not_in_creative_inventory=1},
    sounds = {
        footstep = {name = "ropes_creak", gain = 0.5},
        dig = "__group",
        dug = "__group",
    },
    node_box = {
        type = "connected",
        fixed = {
            {-1/16, -3/8, -1/16, 1/16, 1/2, 1/16},
            {-2/16, -5/16, -2/16, 2/16, -1/16, 2/16},
        },
        connect_top = {-1/16, 1/2, -1/16, 1/16, 3/4, 1/16}
    },
    connects_to = {"group:rope_block"},
    connect_sides = {"top"},
    collision_box = {type="regular"},
    selection_box = {
        type = "fixed",
        fixed = {-1/8, -1/2, -1/8, 1/8, 1/2, 1/8},
    },

    on_construct = function( pos )
        local timer = core.get_node_timer( pos )
        timer:start( 1 )
    end,

    on_timer = rope_extension_timer,

    after_destruct = function(pos)
        ropes.hanging_after_destruct(pos,
                                     "ropes:rope_top",
                                     "ropes:rope",
                                     "ropes:rope_bottom")
    end,
}

core.register_node("ropes:rope", rope_def)
core.register_node("ropes:rope_bottom", rope_bottom_def)



--Ropes
-- TR: item name to replace "@1" in the translated version of "@1 @2m"
-- ex: "Wooden Ropebox 48m"
register_rope_block(1, 3, SC("ropes:box", "Wooden Ropebox"), "wood", "#96854f")
