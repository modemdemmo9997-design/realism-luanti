backpacks = {}
-- Internationalization
local S = core.get_translator("backpacks")

local more_info = core.settings:get_bool('exile_backpacks_spreadsheet')

local colours = {
    -- full = "#90c8fc", -- pastel blue
    full = "#7F00FF", -- dark purple
    --partial = "#90fca0", -- pastel green
    partial = "#F7A400",
    --neutral = "#ffffff", -- white
    neutral = "#9FE7F5",
    item_name = "#ffff7a" -- pastel yellow
}

-- imeta is the item's meta
-- idef is the item's definition table
-- item is given item (optional but needed if no idef)
-- build a custome name with creator's + desc is custom_name is undefined
local function get_custom_name(imeta, idef, item)
    -- `custom_name` could be used to engrave/mark objects with custom names
    -- so we would have the instead of "creator's bag"
    -- could be set in crafting already
    local custom_name = imeta:get_string("custom_name")
    if custom_name ~= "" then
        return custom_name
    else
        -- build it in case it is needed (creator)
        -- or returns desc
        local desc
        idef = idef or item and item:get_definition()
        if not idef then
            core.log("you forgot to give `idef` or `item` param to get_custom_name")
        end
        -- #TODO check if possible that I have no _orig_desc
        -- since it should be done in exile_game/tooltips.lua
        if not idef._orig_desc then
            core.log("warning", "no _orig_desc for " .. item:get_name() )
        end
        desc = idef._orig_desc or idef.description
        -- if owner, display it:
        local creator = imeta:get_string('creator')
        if creator ~= "" then
            -- TR: @1 is a player's name, @2 is the description of the bag
            -- ex: Lili's Wowen Bag
            desc = S("@1's @2", creator, desc)
            -- save new built desc
            imeta:set_string("custom_name", desc)
        end
        -- returns built desc
        return desc
    end

end

-- set bag itemstack description + inventory
-- idef, label are not needed but can be specified to speed up process
-- imeta or item_inv aren't needed either but are good to specify
local function bagitem_set_description_and_inventory(item, imeta, item_inv, idef)
    imeta = imeta or item:get_meta()
    idef = idef or item:get_definition()
    -- get (or set if it was nil) the custom nam to display
    -- us it to initiate the description field that will be save in meta
    local bag_desc = get_custom_name(imeta, nil, item)

    -- adds label if not empty
    local label = imeta:get_string('label')
    if label ~= '' then
        bag_desc = bag_desc.." - "..label
    end

    -- Adds full/partial/empty tag if needed
    local add_string -- used for additional info from bag's inventory
    item_inv = item_inv or EXILE.get_item_inventory(item, imeta)
    if item_inv then --#TODO I got it nil testing, not sure why
        -- maybe because we do get on "" string in EXILE.get_item_inventory ?
        local counts = item_inv:get_full_partial_empty_count()
        counts.size = item_inv:get_size()
        -- actually empty
        if counts.size == counts.empty then
            -- empty; no items, return empty_name
            imeta:set_string("inv_main","")
            -- TR: applies to a backpack
            -- ex: "Woven Bag (Empty)"
            add_string = " (" .. S("Empty") ..")"
            -- bag_desc = idef._empty_name
        else
            if counts.size == counts.full then
                -- TR: applies to a backpack
                -- ex: "Woven Bag (Full)"
                add_string = " (" .. S("Full") ..")"
                -- bag_desc = idef._full_name
            else
                -- set up text colours that'll be used
                local text_colours = {
                    core.get_color_escape_sequence(colours["full"]), -- full
                    core.get_color_escape_sequence(colours["partial"]), -- partial
                    core.get_color_escape_sequence(colours["neutral"]), -- empty
                    core.get_color_escape_sequence(colours["item_name"]) -- item_name
                }
                -- get translated or regular stats
                local slots = {
                    -- TR: @1 is the number of full slots of the bag
                    text_colours[1]..(more_info and S("@1 full", counts.full) or counts.full),
                    -- TR: @1 is the number of partially filled slots of the bag
                    text_colours[2]..(more_info and S("@1 partial", counts.partial) or counts.partial),
                    -- TR: @1 is the number of empty slots of the bag
                    text_colours[3]..(more_info and S("@1 empty", counts.empty) or counts.empty)
                }
                -- more descriptive information wanted
                if more_info then
                      local most_popular = item_inv:get_most_popular_stats()
                      -- turn to number indexed table
                      most_popular = {
                          -- convert name to ItemStack
                          ItemStack(most_popular.name),
                          most_popular.count,
                          most_popular.max
                      }
                      -- get description, add colour
                      most_popular[1] = text_colours[4]..(most_popular[1]:get_short_description()
                          or most_popular[1]:get_description())
                      -- add slots
                      -- TR: Slots are bag's slot to display filled states
                      -- ex: "Slots: 1 full, 3 partial, 2 empty"
                      slots = text_colours[3]
                             .. S("Slots: ")
                             .. slots[1] .. ", "
                             .. slots[2] .. ", "
                             .. slots[3]
                      -- most_popular[1] is an item desc
                      -- most_popular[2] is how much we have in a slot
                      -- most_popular[3] is the stack size for that item
                      -- slots is full/partial/empty infos of the bag
                      add_string = "\n"
                        .. most_popular[1] .. " "
                        .. most_popular[2].."/" .. most_popular[3] .. "\n"
                        .. slots
                -- basic information
                else
                    add_string = " - ".. slots[1]
                              .. "/" .. slots[2]
                              .. "/" .. slots[3]
                end
            end
            -- set inventory if not empty (full or not)
            imeta:set_string('inv_main', item_inv:convert())
        end
    end
    -- adds add_string if valid
    if type(add_string) == "string" then
        bag_desc = bag_desc .. add_string
    end

    -- adds tooltips if any
    if idef._tool_tips and idef._tool_tips ~= '' then
        bag_desc = bag_desc .. idef._tool_tips
    end

    imeta:set_string('description', bag_desc)
end

-- Pack and Dump formspect
local packdump_forms = {}
local function show_packdump_formspec(pos, playername, itemstack,
                                      can_dump, can_pack)
    -- don't do anything if I can't dump or pack
    if not (can_dump or can_pack) then return end
    -- check player_name validity
    playername = type(playername) == "string" and playername
        or type(playername) == "userdata"
        and type(playername.get_player_name) == "function"
        and playername:get_player_name()
        or nil
    if not playername then return end
    -- check itemstack validity
    if type(itemstack) ~= "userdata" then return end -- not an itemstack

    -- buttons of the formspec, variable height depending of options
    local dump_btn, pack_btn
    local y = 1.3
    if can_dump then
        dump_btn = "button_exit[0.8,".. y .. ";6,1;Dump;"
        -- TR: Dump the content of your bag to targeted storage
                        .. S("Dump Into Storage")
                        .."]"
        y = y + 1.3
    end
    -- #TODO it seems I can pack even if bag is full
    if can_pack then
        pack_btn = "button_exit[0.8,".. y .. ";6,1;Pack;"
        -- TR: Move the content of the storage to your bag
                        .. S("Pack Up Storage")
                        .."]"
        y = y + 1.3
    end
    y = y + 0.2
    -- formspec height, will depend of the number of buttons
    local spec = {
            "formspec_version[3]",
            "size[8," .. y .. "]",
            "label[0.8,0.75;",
            -- #TODO improve with detailed desc of what is empty etc..
            -- maybe display the content !
            itemstack:get_short_description(),
            "]",
            "button_exit[7,0.2;0.8,0.8;Exit;X]"
        }
    for _, btn in ipairs{dump_btn, pack_btn} do
        if btn then spec[#spec + 1] = btn end
    end

    spec = table.concat(spec,"")
    core.show_formspec( playername, "backpacks:packdump", spec)
    packdump_forms[playername] = pos
end
core.register_on_player_receive_fields(function(player,
                                                formname,fields)
        if formname ~= "backpacks:packdump" then return end
        if not (fields.Dump or fields.Pack) then return end
        -- don't go through the effort if they didn't press anything

        local pname = player:get_player_name()
        local pos = packdump_forms[pname]
        if not pos then return end
        -- function to remove info
        local function clear()
            packdump_forms[pname] = nil
            return
        end
        local itemstack = player:get_wielded_item()
        -- this will be important for later
        if itemstack:is_empty() then return clear() end
        -- or not, we don't even exist!

        -- get node meta + inventory
        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        if not inv then return clear() end
        -- get node inventory
        local node_inv = EXILE.convert_node_inventory(inv,"main")
        if not node_inv then return clear()  end
        -- item metadata (only access if we can get node inventory)
        local item_meta = itemstack:get_meta()
        -- get item inventory object, create an empty inventory if none found
        if not item_meta:get("inv_main") then -- create inventory to use
            item_meta:set_string("inv_main","return {}")
        end
        local item_inv = EXILE.get_item_inventory(itemstack,
                                                    item_meta, "inv_main")
        if not item_inv then return clear() end
        -- get inventory lists
        local node_list = node_inv:get_list()
        local item_list = item_inv:get_list()
        -- simply updates inventory
        local function update_inv()
            inv:set_list("main",node_list)
            -- set description
            bagitem_set_description_and_inventory(itemstack, item_meta, item_inv)
            player:set_wielded_item(itemstack)
        end
        -- dump it all into that storage!
        if fields.Dump and (#node_inv:get_full() < node_inv:get_size()
                            and #item_inv:get_empty() ~= #item_list) then
            local def = EXILE.get_nodedef(pos)
            for index,item in pairs(item_list) do
                local count = item:get_count()
                count = def.storage_inventory_dump_into and
                def.storage_inventory_dump_into(item, count, item_inv, index, node_inv) or count
                -- only modify inventory if count is greater than 0
                if count > 0 then
                    item = node_inv:add_item(item, nil, count)
                    item_list[index] = item
                end
            end
            update_inv()
            -- pack up that storage
        elseif fields.Pack and (#item_inv:get_full() < item_inv:get_size()) then
            local def = itemstack:get_definition()
            for index,item in pairs(node_list) do
                local count = item:get_count()
                count = def.storage_inventory_dump_into and
                    def.storage_inventory_dump_into(item, count, node_inv, index, item_inv) or count
                -- ditto to above
                if count > 0 then
                    item = item_inv:add_item(item, nil, count)
                    node_list[index] = item
                end
            end
            update_inv()
        end
        clear()
end)

local after_place_node = function(pos, placer, itemstack, pointed_thing, nmeta, imeta)
    local node = core.get_node(pos)
    nmeta = nmeta or core.get_meta(pos)
    imeta = imeta or itemstack:get_meta()

    -- Feature: Find what inventory slot the bag was in, so we can put it back
    if core.is_player(placer) then
        nmeta:set_string("inv_slot", placer:get_wield_index())
    end

    -- Load inventory
    local inv_main = imeta:get_string('inv_main')
    local inv=nmeta:get_inventory()
    -- compatability for worlds created earlier then v0.3.9
    -- core.get_metadata() deprecated but old maps used it
    -- causes contents of backpacks stored in inventory to be forgotton
    -- Luanti doc (https://api.luanti.org/class-reference/#itemstack) says
    -- [[
        -- If you need to access this to maintain backwards compatibility,
        -- use stack:get_meta():get_string("") instead.
    -- ]]
    local stuff = core.deserialize(itemstack:get_meta():get_string(""))
    if stuff then
        local deprecated_inventory = stuff.inventory.main
        -- inv_main will be empty if stuff exists so safe to overwrite
        inv_main = core.serialize(deprecated_inventory)
    end
    if inv_main then
        inv:set_list('main',core.deserialize(inv_main))
    end
    -- set color
    if core.is_player(placer) == true then
        local face = { x = 0, y = 0, z = 1}
        local axis = { x = 0, y = 1, z = 0}
        local ldir = placer:get_look_horizontal()
        ldir = vector.rotate_around_axis(face, axis, ldir)
        local ndir = core.dir_to_wallmounted(ldir)
        local color = core.strip_param2_color(node.param2,
                                              "colorwallmounted")
        node.param2 = color + ndir
        core.swap_node(pos, node)
    end
    if not EXILE.player_in_creative(placer) then
        itemstack:take_item()
    end
end

-- is called after EXILE overrides version
-- it means that {'creator','label','short_description','description'}
-- are already copied in drops[1] from oldnode
local preserve_metadata = function(pos, oldnode, _oldmeta, drops, imeta)
    local item = drops[1]
    imeta = imeta or item:get_meta()

    -- Set color
    local color = core.strip_param2_color(oldnode.param2,
                                          "colorwallmounted")
    imeta:set_int('palette_index', color)
    -- set description from inventory (colored status)
    -- get node's inventory "main" list to set item's inventory
    -- NOTE: we get meta from the pos instead of using oldmeta
    -- because oldmeta doesn't seem to contain the inventory meta field
    -- but only meta:to_table().fields...
    local meta = core.get_meta(pos)
    local inv = EXILE.convert_node_inventory(meta)

    -- local inv = EXILE.convert_node_inventory(oldmeta)
    bagitem_set_description_and_inventory(item, imeta, inv)
end

local on_dig = function(pos, node, digger, width, height)
    if not core.is_player(digger) then return end
    if core.is_protected(pos, digger:get_player_name()) then
        return false
    end
    local player_inv = digger:get_inventory()
    -- See if it fits in inventory
    local new = ItemStack(node)
    if not player_inv:room_for_item("main", new) then return false end

    local nmeta = core.get_meta(pos) -- Check if we can put it in previous slot
    local slot = tonumber(nmeta:get_string("inv_slot"))
    if slot and player_inv:get_stack("main", slot):is_empty() then
        local imeta = new:get_meta()
        local oldmeta = nmeta:to_table().fields

        EXILE.metadata.preserve_metadata(imeta, oldmeta)
        preserve_metadata(pos, node, nil, { new }, imeta)

        player_inv:set_stack("main", slot, new)
        -- now, return protection nail if node was nailed
        EXILE.protection_on_dig(pos,node,digger,nmeta)

        core.remove_node(pos)
        return new
    end

    --Call default node_dig() to remove node and make item
    --Causes preserve_metadata() to be called.
    return core.node_dig(pos, node, digger)
end

local wallmount_box = {
    type = "fixed",
    fixed = {
        {-0.4375, -0.375, -0.5, 0.4375, 0.375, 0.5}, -- NodeBox1
        {0.125, -0.5, -0.375, 0.375, -0.4375, 0.3125}, -- NodeBox2
        {-0.375, -0.5, -0.375, -0.125, -0.4375, 0.3125}, -- NodeBox3
        {0.125, -0.4375, 0.1875, 0.375, -0.375, 0.375}, -- NodeBox4
        {-0.375, -0.4375, 0.1875, -0.125, -0.375, 0.375}, -- NodeBox5
        {0.125, -0.4375, -0.375, 0.375, -0.375, -0.25}, -- NodeBox6
        {-0.375, -0.4375, -0.375, -0.125, -0.375, -0.25}, -- NodeBox7
        {-0.3125, 0.375, -0.375, 0.3125, 0.4375, 0.1875}, -- NodeBox8
        {-0.25, 0.4375, -0.315, 0.25, 0.5, 0.125}, -- NodeBox9
    }
}


-- backpacks
function backpacks.register_backpack(name, def)
    -- cause errors if incorrect values given
    assert(type(name) == "string",
           "backpacks.register_backpack: given 'name' is not a string! Got '"
           ..type(name).."'")
    assert(type(def) == "table",
           "backpacks.register_backpack: Incorrect value given for expected "..
           "definition table, got '"..type(def).."'")
    assert(type(def.sounds) == "table",
           "backpacks.register_backpack: did not get a proper sounds table, "..
           "got '"..type(def.sounds).."'")
    -- correct values
    def.description = def.description or ""
    def.groups = def.groups or {}
    def.groups.backpack = 1
    -- if dig_immediate is 0 or less then remove from groups
    def.groups.dig_immediate =
        def.groups.dig_immediate and (def.groups.dig_immediate > 0
                                      and def.groups.dig_immediate or nil)
        or 3

    -- tiles and texture
    def.tiles = {
            -- rotated onto its back for correct wallmounted dirs
            "backpacks_backpack_front.png", -- Front
            "backpacks_backpack_back.png",      -- Back
            "backpacks_backpack_sides-rotated.png",-- Right Side
            "backpacks_backpack_sides-rotated.png",-- Left Side
            "backpacks_backpack_topbottom.png", -- Top
            "backpacks_backpack_topbottom.png", -- Bottom
        }
    local texture = def.texture
    if type(texture) == "string" then
        -- add texture to backpack
        for tile_index,tile in pairs(def.tiles) do
            def.tiles[tile_index] = texture.."^"..tile
        end
    end

    -- custom "empty_name" and "full_name"
    -- NOTE: they are currently both unused
    if not def._empty_name then
        -- TR: @1 is the description of the bag
        -- Ex: "Empty Woven Bag"
        def._empty_name = S("Empty @1", def.description)
    end
    if not def._full_name then
        -- TR: @1 is the description of the bag
        -- Ex: "Full Woven Bag"
        def._full_name = S("Full @1",def.description)
    end

    -- can_dump and can_pack, true by default
    -- also unused in registrations for now
    def.can_dump = (def.can_dump ~= false)
    def.can_pack = (def.can_pack ~= false)

    -- tooltips, to be added then by exile_game/tooltips.lua in def._tool_tips
    -- What this item/node does when used AUX1/"Use" key
    if not def._use_tip then
        if def.can_dump then
            if def.can_pack then
                def._use_tip = S("Dump or pack")
            else
                def._use_tip = S("Pack")
            end
        end
        -- if at this point a use_tip was affected, translate
        -- #TODO we should probably just have full sentence in translation ?
        if def._use_tip then
            -- TR: @1 is "Dump or pack" or "Pack"
            def._use_tip = S("@1 contents into storage", def._use_tip)
        end
    end

    -- formspec params
    def.formspec_width = def.formspec_width or def.width
    def.width = nil -- cleanup of def
    def.formspec_height = def.formspec_height or def.height
    def.height = nil -- cleanup of def
    -- basic def stuff
    def.paramtype2 = def.paramtype2 or "colorwallmounted"
    def.palette = "natural_dyes.png"
    def.drawtype = def.drawtype or "nodebox"
    def.node_box = def.node_box or def.drawtype == "nodebox" and wallmount_box
    -- #TODO stack empty bags could be great !
    def.stack_max = def.stack_max or 1
    def.node_placement_prediction = def.node_placement_prediction or ""
    -- true by default
    def.can_dig_when_inventory = (def.can_dig_when_inventory ~= false)

    -- functions
    def.after_place_node = def.after_place_node
        or function(pos, placer, itemstack, pointed_thing)
            after_place_node(pos, placer, itemstack, pointed_thing)
            storage.on_construct(pos, def.formspec_width, def.formspec_height)
        end
    def.on_dig = def.on_dig or
        function(pos, node, digger)
            on_dig(pos, node, digger, def.formspec_width, def.formspec_height)
        end
    def.preserve_metadata = def.preserve_metadata or preserve_metadata
    def._on_use_item = function(player, itemstack, pointed_thing)
        if not (pointed_thing and pointed_thing.under) then return end
        local pos = pointed_thing.under
        local ndef = EXILE.get_nodedef(pos)
        if not (ndef and ndef.groups) then return end
        -- needs to be storage or bones
        if not (ndef.groups.storage or ndef.name == "bones:bones") then return end
        if ndef.groups.no_packdump then return end
        local pname = player:get_player_name()
        if core.is_protected(pos,pname) then return end
        show_packdump_formspec(pos, player, itemstack,
                               (def.can_dump
                                and not ndef.groups.no_dump),
                               (def.can_pack
                                and not ndef.groups.no_pack))
    end
    -- infotext handling
    -- this is so we don't display the custom full/partial/empty thing in infotext
    def.on_infotext = def.on_infotext or function(pos, nodedef, meta, params)
        -- #TODO followwing line seems useless as already done before the call of the function
        params = EXILE.infotext_update_params(meta, params)
        -- Here we change the desc
        -- to not have the full/partial/empty info in infotext
        params.description = get_custom_name(meta, def, nil)
        -- this function returns params.description + owner field + label
        return EXILE.infotext_get_base_string(nil, meta, params)
    end
    -- register backpack through storage.register_storage()
    storage.register_storage(":backpacks:backpack_"..name,def)
end
