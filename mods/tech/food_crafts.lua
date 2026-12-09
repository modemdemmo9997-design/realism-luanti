------------------------------------
--ANIMAL CRAFTS
--crafts directly using animal products
--also food processing
-----------------------------------

-- Internationalization
local S = tech.S

local c_alpha = EXILE.compat_alpha


------ MINERAL PRODUCTS

-- sea salt
core.register_node("tech:salt_sea", {
    description = S("Sea Salt"),
    tiles = {"tech_salt_refined.png"},
    inventory_image = "tech_salt_refined_icon.png",
    wield_image = "tech_salt_refined_icon.png",
    stack_max = EXILE.stack_max_medium * 3,
    drawtype = "nodebox",
    node_box = {
        type = "fixed",
        fixed = {
            {-2/16, -0.5, -2/16, 2/16, -7.5/16, 2/16},
            {-1.5/16, -7.5/16, -1.5/16, 1.5/16, -7/16, 1.5/16},
            {-1/16, -7/16, -1/16, 1/16, -6.5/16, 1/16},
            {-0.5/16, -6.5/16, -0.5/16, 0.5/16, -6/16, 0.5/16},
        },
    },
    groups = {dig_immediate = 3, falling_node = 1, edible = 1},
    sounds = tech.node_sound_powder_defaults(),
    paramtype = "light"
})

------ PLANT PRODUCTS

--bitter maraka flour
-- unusable flour. Requires water treatment.
core.register_node(
    'tech:maraka_flour_bitter', {
        description = S('Bitter Maraka Flour'),
        tiles = {"tech_flour_bitter.png"},
        stack_max = EXILE.stack_max_bulky * 4,
        paramtype = "light",
        groups = {crumbly = 3, dig_immediate = 3,
                  falling_node = 1, flammable = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        on_construct = function(pos)
            --length(i.e. difficulty of wash), interval for checks (speed)
            ncrafting.start_soak(pos, 60, 10)
        end,
        on_timer = function(pos, elapsed)
            --finished product, length
            return ncrafting.do_soak(pos, "tech:maraka_flour", 10, elapsed)
        end,
})

-- maraka flour
--usable flour.
core.register_node(
    'tech:maraka_flour', {
        description = S('Maraka Flour'),
        tiles = {"tech_flour.png"},
        stack_max = EXILE.stack_max_bulky * 4,
        paramtype = "light",
        groups = {crumbly = 3, dig_immediate = 3,
                  falling_node = 1, flammable = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
})


--maraka cake, prior to baking
core.register_node(
    "tech:maraka_bread", {
        description = S("Unbaked Maraka Cake"),
        tiles = {"tech_flour.png"},
        stack_max = EXILE.stack_max_medium,
        paramtype = "light",
        paramtype2 = "wallmounted",
        sunlight_propagates = true,
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-0.3, -0.5, -0.3, 0.3, -0.3, 0.3},
        },
        groups = {crumbly = 3, dig_immediate = 3, temp_pass = 1, heatable = 80, cake_flour = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
})

--maraka cake,baked
core.register_node(
    "tech:maraka_bread_cooked", {
        description = S("Maraka Cake"),
        tiles = {"tech_flour_strong.png"},
        stack_max = EXILE.stack_max_medium * 4,
        paramtype = "light",
        sunlight_propagates = true,
        --paramtype2 = "wallmounted",
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-0.28, -0.5, -0.28, 0.28, -0.32, 0.28},
        },
        groups = {crumbly = 3, falling_node = 1, dig_immediate = 3,
                  temp_pass = 1, heatable = 80, edible = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        _use_tip = S("Eat"),
})

--maraka cake, burned
core.register_node(
    "tech:maraka_bread_burned", {
        description = S("Maraka Cake Burned"),
        tiles = {"tech_flour_burned.png"},
        stack_max = EXILE.stack_max_medium * 4,
        paramtype = "light",
        sunlight_propagates = true,
        --paramtype2 = "wallmounted",
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-0.28, -0.5, -0.28, 0.28, -0.32, 0.28},
        },
        groups = {crumbly = 3, falling_node = 1, dig_immediate = 3,
                  flammable = 1,  temp_pass = 1, edible = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        _use_tip = S("Eat"),
})

-----------
--Anperla
core.register_node(
    "tech:peeled_anperla", {
        description = S("Peeled Anperla Tuber"),
        tiles = {"tech_flour.png"},
        stack_max = EXILE.stack_max_medium,
        paramtype = "light",
        sunlight_propagates = true,
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-0.15, -0.5, -0.15,  0.15, -0.35, 0.15},
        },
        groups = {snappy = 3, falling_node = 1, dig_immediate = 3,
                  temp_pass = 1, heatable = 70},
        sounds = nodes_nature.node_sound_dirt_defaults(),
})

core.register_node(
    "tech:peeled_anperla_burned", {
        description = S("Burned Anperla Tuber"),
        tiles = {"tech_flour_burned.png"},
        stack_max = EXILE.stack_max_medium * 2,
        paramtype = "light",
        sunlight_propagates = true,
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-0.15, -0.5, -0.15,  0.15, -0.35, 0.15},
        },
        groups = {crumbly = 3, falling_node = 1, dig_immediate = 3,
                  flammable = 1,  temp_pass = 1, edible = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        _use_tip = S("Eat"),
})

core.register_node(
    "tech:peeled_anperla_cooked", {
        description = S("Cooked Anperla Tuber"),
        tiles = {"tech_tuber_cooked.png"},
        stack_max = EXILE.stack_max_medium * 2,
        paramtype = "light",
        sunlight_propagates = true,
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-0.15, -0.5, -0.15,  0.15, -0.35, 0.15},
        },
        groups = {crumbly = 3, falling_node = 1, dig_immediate = 3,
                  heatable = 70,  temp_pass = 1, edible = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        _use_tip = S("Eat"),
})

--mash (a way to bulk cook tubers - 6 at once)
core.register_node(
    "tech:mashed_anperla", {
        description = S("Mashed Anperla (uncooked)"),
        tiles = {"tech_flour.png"},
        stack_max = EXILE.stack_max_medium/6,
        paramtype = "light",
        --sunlight_propagates = true,
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-6/16, -0.5, -6/16, 6/16, 1/16, 6/16},
        },
        groups = {snappy = 3, falling_node = 1, dig_immediate = 3,
                  temp_pass = 1, heatable = 70},
        sounds = nodes_nature.node_sound_dirt_defaults(),
})

core.register_node(
    "tech:mashed_anperla_cooked", {
        description = S("Mashed Anperla"),
        tiles = {"tech_tuber_cooked.png"},
        stack_max = EXILE.stack_max_medium/3,
        paramtype = "light",
        --sunlight_propagates = true,
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-5/16, -0.5, -5/16, 5/16, -1/16, 5/16},
        },
        groups = {crumbly = 3, falling_node = 1, dig_immediate = 3,
                  heatable = 70,  temp_pass = 1, edible = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        _use_tip = S("Eat"),
})

core.register_node(
    "tech:mashed_anperla_burned", {
        description = S("Burned Anperla"),
        tiles = {"tech_flour_burned.png"},
        stack_max = EXILE.stack_max_medium/3,
        paramtype = "light",
        --sunlight_propagates = true,
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-5/16, -0.5, -5/16, 5/16, -1/16, 5/16},
        },
        groups = {crumbly = 3, falling_node = 1, dig_immediate = 3,
                  flammable = 1,  temp_pass = 1, edible = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        _use_tip = S("Eat"),
})

-- FLOURS and DOUGHS ----------------------------------------------------------

-- flour groups
-- descriptions to have proper translations
crafting.register_group_desc("flour", S("Flour"))
crafting.register_group_desc("bread_flour", S("Bread Flour"))
crafting.register_group_desc("cake_flour", S("Cake Flour"))
crafting.register_group_desc("dough", S("Dough"))
crafting.register_group_desc("bread_dough", S("Bread Dough"))
crafting.register_group_desc("cake_dough", S("Cake Dough"))

-- rhuya flour (RAW)
-- needs to be cooked to purify toxins
core.register_node(
    "tech:rhuya_flour", {
        description = S("Raw Rhuya Flour"),
        tiles = {"tech_rhuya_flour.png"},
        stack_max = EXILE.stack_max_medium * 2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-6/16, -0.5, -6/16, 6/16, -0.3, 6/16},
        },
        groups = {dig_immediate = 3, falling_node=1, flour=1, heatable = 60},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light"
})

-- purified rhuya flour
core.register_node(
    "tech:rhuya_flour_cooked",  {
        description = S("Rhuya Flour"),
        tiles = {"tech_flour.png"},
        stack_max = EXILE.stack_max_medium * 2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-6/16, -0.5, -6/16, 6/16, -0.3, 6/16},
        },
        groups = {dig_immediate = 3, falling_node=1, flour=1, cake_flour = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light"
})

-- HARDY rhuya flour (RAW)
-- needs to be cooked also

core.register_node(
    "tech:rhuya_wintery_flour", {
        description = S("Raw Hardy Rhuya Flour"),
        tiles = {"tech_rhuya_flour_wintery.png"},
        stack_max = EXILE.stack_max_medium * 2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-6/16, -0.5, -6/16, 6/16, -0.3, 6/16},
        },
        groups = {dig_immediate = 3, falling_node=1, flour=1,
                  heatable = 80, temp_pass = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light"
})

-- purified wintery rhuya flour
core.register_node(
    "tech:rhuya_wintery_flour_cooked",  {
        description = S("Hardy Rhuya Flour"),
        tiles = {"tech_flour_strong.png"},
        stack_max = EXILE.stack_max_medium * 2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-6/16, -0.5, -6/16, 6/16, -0.3, 6/16},
        },
        groups = {dig_immediate = 3, falling_node=1, flour=1,
                  bread_flour = 1, temp_pass = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light"
})

-- better standardize node names
core.register_alias_force("tech:rhuya_flour_wintery", "tech:rhuya_wintery_flour")
core.register_alias_force("tech:rhuya_flour_wintery_cooked",  "tech:rhuya_wintery_flour_cooked")

-- oops, you burnt it!
core.register_node(
    "tech:rhuya_flour_burned",  {
        description = S("Burnt Rhuya Flour"),
        tiles = {"tech_flour_burned.png"},
        stack_max = EXILE.stack_max_medium * 3,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-7/16, -0.5, -7/16, 7/16, -0.42, 7/16},
        },
        groups = {dig_immediate = 3, falling_node=1, compostable=1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light"
})

-- all-purpose flour
core.register_node(
    "tech:all_flour",  {
        description = S("All-Purpose Flour"),
        -- texture should always be an equal mix of cake flour and bread flour (tech_flour vs tech_flour_strong)
        tiles = {"tech_flour_all.png"},
        stack_max = EXILE.stack_max_medium * 2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-6/16, -0.5, -6/16, 6/16, -0.3, 6/16},
        },
        groups = {dig_immediate = 3, falling_node=1, flour=1, temp_pass = 1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light"
})

-- BARSHOCHA FLOUR
-- needs to be treated with lye (potash solution) to remove toxins
core.register_node(
    "tech:barszcz_flour_raw", {
        description = S("Uncured Barshocha Flour"),
        tiles = {"tech_flour_bitter.png"},
        stack_max = EXILE.stack_max_medium * 2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-6/16, -0.5, -6/16, 6/16, -0.3, 6/16},
        },
        groups = {dig_immediate = 3, falling_node=1, flour=1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light",
        on_construct = function(pos)
            ncrafting.start_soak(pos, 100, 10)
        end,
        on_timer = function(pos, elapsed)
            -- requires lye to cure
            return ncrafting.do_soak(pos, "tech:barszcz_flour", 10, elapsed, function(above)
                above = core.get_node(above)
                if above.name == "tech:potash_flowing" or above.name == "tech:potash_source" then
                    return true
                end
            end)
        end
})

-- bready flour
core.register_node(
    "tech:barszcz_flour", {
        description = S("Cured Barshocha Flour"),
        tiles = {"tech_flour_strong.png"},
        stack_max = EXILE.stack_max_medium * 2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-6/16, -0.5, -6/16, 6/16, -0.3, 6/16},
        },
        groups = {dig_immediate = 3, falling_node=1, flour=1, bread_flour=1, lye_flour=1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light"
})

---- DOUGHS AND FERMENTED DOUGHS

-- dough fermentation mechanics
local dough_yeast_temp_range = {min=15, max=40}

-- these are functions, see ncrafting/fermentation.lua
local get_dough_on_timer = ncrafting.dough_get_on_timer -- params; chance
local dough_infection = ncrafting.dough_infection -- params; player, pos, nodedef, itemstack, idef
local dough_preserve_metadata = ncrafting.dough_preserve_metadata -- params; pos, oldnode, oldmeta, drops
local dough_after_place_node = ncrafting.dough_after_place_node -- params; pos, placer, itemstack, pointed_thing

local ferm_dough_preserve_metadata = ncrafting.dough_fermented_preserve_metadata -- params; pos, oldnode, oldmeta, drops

local dough_to_s = {
    maraka_dough = S("Maraka Dough"),
    rhuya_dough = S("Rhuya Dough"),
    rhuya_wintery_dough = S("Hardy Rhuya Dough"),
    barszcz_dough = S("Barshocha Dough"),
    all_dough = S("All-Purpose Dough")
}

-- register doughs and their fermented version
-- *`size` is 1 (Maraka) or 2 (others, by default) and defines node_box choice
-- *`add_groups` is a table of groups to add/modify to defaults settings
-- `tile` : image of tile for tiles param
-- `min_t` : minimum ferment time
-- `max_t` : maximum ferment time
-- *`chance` optional arg of get_dough_on_timer
-- *`breads_get_microbes` is a function or nil
-- *`add_ferment_groups` is a table of groups to add/modify to defaults settings
local function register_dough(dough_name, size, add_groups, tile,
    min_t, max_t, chance, breads_get_microbes, add_ferment_groups)
    local name = "tech:" .. dough_name
    local def = {
        description = dough_to_s[dough_name],

        stack_max = EXILE.stack_max_medium * 2,
        groups = {dig_immediate = 3, falling_node=1, dough=1,
            heatable=75, temp_pass=1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light",
        _ferment_temp_range = dough_yeast_temp_range,
        preserve_metadata = dough_preserve_metadata,
        on_construct = function(pos)
            core.get_node_timer(pos):start(ncrafting.ferment_interval)
        end,
        on_microbial_infection = dough_infection,
        on_timer = get_dough_on_timer(chance),
        after_place_node = dough_after_place_node,
        drawtype = "nodebox"
    }

    if size == 1 then
        def.node_box = {
          type = "fixed",
          fixed = {-4/16, -0.5, -4/16, 4/16, -4/16, 4/16},
        }
    else
        def.node_box = {
          type = "fixed",
          fixed = {-5/16, -0.5, -5/16, 5/16, -4/16, 5/16},
        }
    end

    -- add/modify with custom groups
    if add_groups then
        for g_name, g_value in pairs(add_groups) do
            def.groups[g_name] = g_value
        end
    end

    -- add/modify with custom def
    def.tiles = {tile}
    def._ferment_time = {min=min_t,max=max_t}
    def._ferment_to = name .. "_fermented"

    -- register dough
    core.register_node(name, def)

    -- generate fermented version
    local fermented_def = {
        -- TR: used in Fermented Doughs, ex: "Fermented Maraka Dough"
        description = S("Fermented @1", def.description),
        tiles = {tile .. "^tech_dough_aerated_mask.png^tech_yeast_dough_overlay.png"},
        stack_max = EXILE.stack_max_medium * 2,
        groups = {dig_immediate = 3, falling_node=1, fermented_dough=1,
            heatable=85, temp_pass=1},
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light",
        preserve_metadata = ferm_dough_preserve_metadata,
        drawtype = "nodebox"
    }

    if size == 1 then
        fermented_def.node_box = {
          type = "fixed",
          fixed = {-4/16, -0.5, -4/16, 4/16, -3/16, 4/16},
        }
    else
        fermented_def.node_box = {
          type = "fixed",
          fixed = {-5/16, -0.5, -5/16, 5/16, -3/16, 5/16},
        }
    end

    fermented_def.breads_get_microbes = breads_get_microbes

    if def.groups.cake_dough then
        fermented_def.groups.fermented_cake_dough = 1
    elseif def.groups.bread_dough then
        fermented_def.groups.fermented_bread_dough = 1
    end

    -- add/modify with custom groups
    if add_ferment_groups then
        for g_name, g_value in pairs(add_ferment_groups) do
            def.groups[g_name] = g_value
        end
    end

    -- register fermented version
    core.register_node(def._ferment_to, fermented_def)
end

register_dough("maraka_dough",
    1, --size
    {cake_dough = 1}, --groups
    "tech_dough_strong.png", -- tile
    15, -- min ferment time
    36, -- max ferment time
    nil -- default on_timer chance
)

register_dough("rhuya_dough",
    2, --size
    {cake_dough = 1}, --groups
    "tech_dough.png", -- tile
    12, -- min ferment time
    30, -- max ferment time
    nil -- default on_timer chance
)

register_dough("rhuya_wintery_dough",
    2, --size
    {bread_dough = 1}, --groups
    "tech_dough_strong.png", -- tile
    20, -- min ferment time
    46, -- max ferment time
    0.03, -- on_timer : 3% chance
    function(_pos, _oldnode, _nodedef) -- breads_get_microbes
        return math.random(2,5)
    end
)

register_dough("barszcz_dough",
    2, --size
    {bread_dough = 1, heatable=80}, --groups
    "tech_dough_strong.png", -- tile
    15, -- min ferment time
    40, -- max ferment time
    0.005, -- on_timer : 0.5% chance
    function(_pos, _oldnode, _nodedef) -- breads_get_microbes
        return math.random(1,6)
    end,
    {lye_dough=1, gummy_dough=1, heatable=80} --fermented groups
)

register_dough("all_dough",
    2, --size
    nil, -- no groups added
    -- likewise to all-purpose flour, texture must be a mix of regular and strong dough
    "tech_dough_all.png", -- tile
    14, -- min ferment time
    40, -- max ferment time
    0.02, -- on_timer : 2% chance
    function(_pos, _oldnode, _nodedef) -- breads_get_microbes
        return math.random(2,4)
    end
)

-- YEASTS

ncrafting.register_spreadable_microbe("yeast_dough",{
    description = S("Ikippe Yeast"),
    _place_tip = S("Infect Dough"),
    groups = {infect_dough = 1}
})


---- BREADS

-- peasant's bread, not much flavour, just basic bread
core.register_node(
    "tech:bread_black", {
        description = S("Black Bread"),
        groups = {dig_immediate = 3, falling_node=1, baked_bread=1},
        tiles = {"tech_bread_black.png"},
        stack_max = EXILE.stack_max_medium*2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {
            {-5/16, -0.5, -5/16, 5/16, -7/16, 5/16}, -- bottom
            {-6/16, -7/16, -6/16, 6/16, -1/16, 6/16}, -- main
            {-5/16, -3/16, -5/16, 5/16, 0, 5/16} -- top
          }
        },
        sounds = tech.node_sound_bread_defaults(),
        paramtype = "light",
})

-- cakey type of bread, moist and soft
core.register_node(
    "tech:bread_crumbly", {
        description = S("Crumbly Bread"),
        groups = {dig_immediate = 3, falling_node=1, crumbly_bread=1},
        tiles = {"tech_bread_crumbly.png"},
        stack_max = EXILE.stack_max_medium*2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {
            {-5/16, -0.5, -5/16, 5/16, -2/16, 5/16}, -- main
            {-4/16, -2/16, -4/16, 4/16, -1/16, 4/16} -- top
          }
        },
        sounds = tech.node_sound_bread_defaults(),
        paramtype = "light",
})

-- basically a type of flatbread
core.register_node(
    "tech:bread_unleavened",  {
        description = S("Unleavened Bread"),
        tiles = {"tech_bread_unleavened.png"},
        stack_max = EXILE.stack_max_medium*3,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-4.5/16, -0.5, -4.5/16, 4.5/16, -5/16, 4.5/16},
        },
        groups = {dig_immediate = 3, falling_node=1, crumbly_bread=1},
        sounds = tech.node_sound_bread_unleavened_defaults(),
        paramtype = "light",
})

-- likely similar texture to say a muffin, very cakey
core.register_node(
    "tech:bread_unleavened_crumbly",  {
        description = S("Fluffy Unleavened Bread"),
        tiles = {"tech_bread_unleavened_crumbly.png"},
        stack_max = EXILE.stack_max_medium*3,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-4.5/16, -0.5, -4.5/16, 4.5/16, -5/16, 4.5/16},
        },
        groups = {dig_immediate = 3, falling_node=1, crumbly_bread=1},
        sounds = tech.node_sound_bread_unleavened_defaults(),
        paramtype = "light",
})

-- all-purpose breads
-- reference: https://www.allrecipes.com/recipe/241680/unleavened-bread-for-communion/
core.register_node(
    "tech:bread_unleavened_all",  {
        description = S("Basic Crackerbread"),
        tiles = {"tech_bread_unleavened_all.png"},
        stack_max = EXILE.stack_max_medium*3,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {-4/16, -0.5, -4/16, 4/16, -6/16, 4/16},
        },
        groups = {dig_immediate = 3, falling_node=1, crumbly_bread=1},
        sounds = nodes_nature.node_sound_defaults(),--tech.node_sound_bread_unleavened_defaults(),
        paramtype = "light",
})

-- all-purpose dough baked (not sure what it'd exactly be, but I imagine soft? - TPH)
core.register_node(
    "tech:bread_all", {
        description = S("Soft Bread"),
        groups = {dig_immediate = 3, falling_node=1, baked_bread=1},
        tiles = {"tech_bread_all.png"},
        stack_max = EXILE.stack_max_medium*2,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {
            {-5.5/16, -0.5, -5.5/16, 5.5/16, -2/16, 5.5/16}, -- main
            {-4/16, -2/16, -4/16, 4/16, -1/16, 4/16}, -- 2nd
            {-2/16, -1/16, -2/16, 2/16, -0.5/16, 2/16} -- top
          }
        },
        sounds = tech.node_sound_bread_defaults(),
        paramtype = "light",
})

-- yuck! can't eat this!
core.register_node(
    "tech:bread_burned",  {
        description = S("Burned Bread"),
        groups = {dig_immediate = 3, falling_node=1, compostable=1},
        tiles = {"tech_flour_burned.png"},
        stack_max = EXILE.stack_max_medium*4,
        drawtype = "nodebox",
        node_box = {
          type = "fixed",
          fixed = {
            {-4/16, -0.5, -4/16, 4/16, -2/16, 4/16}, -- main
          }
        },
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light",
})

---- plant-based recipes

--
-- knife crafts
--

--ib crafting.register_recipe({
--ib    type = {"mortar_and_pestle", "knife"},
--ib    output = "tech:peeled_anperla 6",
--ib    items = {"nodes_nature:anperla_root 6"},
--ib    level = 1,
--ib    always_known = true,
--ib })
--ib crafting.register_recipe({
--ib    type = {"mortar_and_pestle", "knife"},
--ib    output = "tech:peeled_anperla 36",
--ib    items = {"nodes_nature:anperla_root 36"},
--ib    level = 1,
--ib    always_known = true,
--ib })

--peel tubers
crafting.register_recipe({
        type = {"crafting_spot","knife", "mortar_and_pestle"},
        output = "tech:peeled_anperla",
        items = {"nodes_nature:anperla_root"},
        level = 1,
        always_known = true,
				sound = {name = "tech_peel_craft", gain = {0.4, 0.6}, pitch = {0.85, 1.1}}
})

--
-- mortar and pestle
--

--mash
crafting.register_recipe({
        type = "mortar_and_pestle",
        output = "tech:mashed_anperla",
        items = {"tech:peeled_anperla 6"},
        level = 1,
        always_known = true,
        sound = {name = "mortar_and_pestle_craft_seed", gain = {1, 2}, pitch = {0.7, 0.95}}
})
--IB --bulk mash
--IB crafting.register_recipe({
--IB    type = "mortar_and_pestle",
--IB    output = "tech:mashed_anperla 6",
--IB    items = {"tech:peeled_anperla 36"},
--IB    level = 1,
--IB    always_known = true,
--IB })


--grind maraka flour
--see plant_crafts.lua for the alternative recipe.
--Both recipes are the same, and one could be removed if needed
crafting.register_recipe({
        type = "mortar_and_pestle",
        output = "tech:maraka_flour_bitter",
        items = {'nodes_nature:maraka_fruit 12'},
        replace = "tech:vegetable_oil", -- additional output
        level = 1,
        always_known = true,
        sound = {name = "mortar_and_pestle_craft_seed", gain = {1, 2}, pitch = {0.88, 1.1}}
})

--IB --bulk maraka flour
--IB crafting.register_recipe({
--IB    type = "mortar_and_pestle",
--IB    output = "tech:maraka_flour_bitter 4",
--IB    items = {'nodes_nature:maraka_nut 48'},
--IB    level = 1,
--IB    always_known = true,
--IB })

--make maraka cakes
crafting.register_recipe({
        type = "mortar_and_pestle",
        output = "tech:maraka_bread 6",
        items = {'tech:maraka_flour'},
        level = 1,
        always_known = true,
})
--IB --bulk maraka cakes
--IB crafting.register_recipe({
--IB    type = "mortar_and_pestle",
--IB    output = "tech:maraka_bread 24",
--IB    items = {'tech:maraka_flour 4'},
--IB    level = 1,
--IB    always_known = true,
--IB })

-- grind rhuya flour

crafting.register_recipe({
    type = "mortar_and_pestle",
    output = "tech:rhuya_flour",
    items = {'nodes_nature:rhuya_seed 12'},
    level = 1,
    always_known = true,
    sound = {name = "mortar_and_pestle_craft_seed", gain = {1, 2}, pitch = {0.82, 1.05}}
})

crafting.register_recipe({
    type = "mortar_and_pestle",
    output = "tech:rhuya_flour_wintery",
    items = {'nodes_nature:rhuya_wintery_seed 12'},
    level = 1,
    always_known = true,
    sound = {name = "mortar_and_pestle_craft_seed", gain = {1, 2}, pitch = {0.82, 1.05}}
})

-- grind barshocha roots into flour

crafting.register_recipe({
    type = {"mortar_and_pestle"},
    output = "tech:barszcz_flour_raw",
    items = {"nodes_nature:barszcz_root 6"},
    level = 1,
    always_known = true,
    sound = {name = "mortar_and_pestle_craft_seed", gain = {1, 2}, pitch = {0.7, 0.95}}
})

-- mix bready flours into all-purpose

crafting.register_recipe({
    type = {"mortar_and_pestle"},
    output = "tech:all_flour 2",
    items = {'group:bread_flour', 'group:cake_flour'},
    level = 1,
    always_known = true,
})

-- wet flours for doughs

for dough,flour in pairs(
  {["tech:maraka_dough"] = "tech:maraka_bread_cooked 12",
  ["tech:rhuya_dough"] = "tech:rhuya_flour_cooked", ["tech:rhuya_wintery_dough"] = "tech:rhuya_wintery_flour_cooked",
  ["tech:all_dough"] = "tech:all_flour", ["tech:barszcz_dough"] = "tech:barszcz_flour"}) do
    -- get count from itemstring
    local count = tonumber(flour:match"%s%d+") -- "%s" checks for a space
    -- behind any that fits "%d" - number, "+" gets all numbers
    if not count then
        -- otherwise set one and add it to flour
        count = 8
        flour = flour.." "..count
    end

    local recipe_def = {
        type = "breadmaking",
        output = dough.." "..count,
        -- only the freshwater variant
        items = {flour, "group:freshwater/pot"},
        -- replace with empty pot
        replace = function(item_name)
            -- replace freshwater container by correct empty version
            if core.get_item_group(item_name, "freshwater") > 0 then
                return liquid_store.replace(item_name, nil)
            end
        end,
        level = 1,
        always_known = true
    }
    crafting.register_recipe(recipe_def)
end

-- ANIMAL PRODUCTS

-- cracked egg
core.register_node(
    "tech:yolk_and_albumen",{
        description = S("Cracked Egg"),
        tiles = {"tech_yolkandalbumen.png"},
        inventory_image = "tech_yolkandalbumen_icon.png",
        groups = {dig_immediate=3, falling_node=1, heatable=60, edible = 1},
        stack_max = math.floor(EXILE.stack_max_medium*1.5),
        drawtype = "mesh",
        mesh = "yolkalbumen.obj",
        selection_box = {
            type = "fixed",
            fixed = {-3/16, -0.5, -3/16, 3/16, -6/16, 3/16},
        },
        collision_box = {
            type = "fixed",
            fixed = {-3/16, -0.5, -3/16, 3/16, -6/16, 3/16},
        },
        use_texture_alpha = c_alpha.blend,
        sunlight_propagates = true,
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light"
})

-- cooked da egg
core.register_node(
    "tech:yolk_and_albumen_cooked",{
        description = S("Fried Egg"),
        tiles = {"tech_fried_egg.png"},
        inventory_image = "tech_fried_egg_icon.png",
        groups = {dig_immediate=3, falling_node=1, heatable=110, edible=1},
        stack_max = EXILE.stack_max_medium*2,
        drawtype = "mesh",
        mesh = "yolkalbumen.obj",
        selection_box = {
            type = "fixed",
            fixed = {-3/16, -0.5, -3/16, 3/16, -6/16, 3/16},
        },
        collision_box = {
            type = "fixed",
            fixed = {-3/16, -0.5, -3/16, 3/16, -6/16, 3/16},
        },
        use_texture_alpha = c_alpha.blend,
        sunlight_propagates = true,
        sounds = nodes_nature.node_sound_dirt_defaults(),
        paramtype = "light"
})

-- recipes
-- cracked egg recipes
crafting.register_recipe({
        type = "hand",
        output = "tech:yolk_and_albumen",
        items = {{'animals:pegasun_eggs', 'animals:chichasa_eggs'}},
        level = 1,
        always_known = true,
        sound = "animals_hatch_egg"
})
crafting.register_recipe({
        type = "mortar_and_pestle",
        output = "tech:yolk_and_albumen",
        items = {
            {'animals:pegasun_eggs',
            'animals:chichasa_eggs',
            'animals:kubwakubwa_eggs 2',
            'animals:darkasthaan_eggs 2'
            }
        },
        level = 1,
        always_known = true,
        sound = "animals_hatch_egg"
})
