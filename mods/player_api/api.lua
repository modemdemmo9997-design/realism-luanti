-- Minetest 0.4 mod: player
-- See README.txt for licensing and other information.

-- Internationalization
local S = player_api.S

-- Player animation blending
-- Note: This is currently broken due to a bug in Irrlicht, leave at 0
local animation_blend = 0

local incoming_models = {}
player_api.registered_models = setmetatable({}, {
        __index = incoming_models,
        __newindex = function()
            error("Attempted to write directly to registered models")
        end,
})

-- Local for speed.
local models = player_api.registered_models

-- Player stats and animations
local player_model = {}
local player_textures = {}
local player_anim = {}

player_api.player_attached = {}

function player_api.register_model(name, def)
    incoming_models[name] = def
end

function player_api.get_animation(player, name)
    if not name then
        name = player:get_player_name()
    end
    return {
        model = player_model[name],
        textures = player_textures[name],
        animation = player_anim[name],
    }
end

function player_api.set_gender(player, gender)
    if not(gender) or gender == "random" then
        if math.random(2) == 1 then
            gender = "male"
        else
            gender = "female"
        end
    end
    local meta = player:get_meta()
    meta:set_string("gender", gender)
    return gender
end

function player_api.get_gender(player)
    local meta = player:get_meta()
    return meta:get_string("gender")
end

function player_api.get_gender_model(gender)
    local model
    if gender == "male" then
        model = "character.b3d"
    else
        model = "character-f.b3d"
    end
    return model
end

-- Called when a player's appearance needs to be updated
function player_api.set_model(player, model_name)
    local name = player:get_player_name()
    local model = models[model_name]
    if model then
        if player_model[name] == model_name then
            return
        end
        player:set_properties({
                mesh = model_name,
                textures = player_textures[name] or model.textures,
                visual = "mesh",
                visual_size = model.visual_size or {x = 1, y = 1},
                collisionbox = model.collisionbox
                    or {-0.3, 0.0, -0.3, 0.3, 1.7, 0.3},
                stepheight = model.stepheight or 0.6,
                eye_height = model.eye_height or 1.47,
        })
        player_api.set_animation(player, "stand")
    else
        player:set_properties({
                textures = {"player.png", "player_back.png"},
                visual = "upright_sprite",
                visual_size = {x = 1, y = 2},
                collisionbox = {-0.3, 0.0, -0.3, 0.3, 1.75, 0.3},
                stepheight = 0.6,
                eye_height = 1.625,
        })
    end
    player_model[name] = model_name
end

function player_api.set_textures(player, textures)
    local name = player:get_player_name()
    local model = models[player_model[name]]
    local model_textures = model and model.textures or nil
    player_textures[name] = textures or model_textures
    player:set_properties({textures = textures or model_textures})
end

function player_api.set_animation(player, anim_name, speed)
    local name = player:get_player_name()
    if player_anim[name] == anim_name then
        return
    end
    local model = player_model[name] and models[player_model[name]]
    if not (model and model.animations[anim_name]) then
        return
    end
    local anim = model.animations[anim_name]
    player_anim[name] = anim_name
    player:set_animation(anim, speed or model.animation_speed, animation_blend)
end

core.register_on_leaveplayer(function(player)
        local name = player:get_player_name()
        player_model[name] = nil
        player_anim[name] = nil
        player_textures[name] = nil
        player_api.player_attached[name] = nil
end)

function player_api.get_gender_formspec(_name)
    local text = S("Select your gender")

    local formspec = {
        "formspec_version[3]",
        "size[3.2,2.476]",
        "label[0.375,0.5;", core.formspec_escape(text), "]",
        "image_button_exit[0.375,1;1,1;player_male_face.png;btn_male;"..
            S("Male").."]",
        "image_button_exit[1.7,1;1,1;player_female_face.png;btn_female;"..
            S("Female").."]"
    }

    -- table.concat is faster than string concatenation - `..`
    return table.concat(formspec, "")
end

function player_api.select_gender(player_name)
    core.show_formspec(player_name, "player_api:gender",
                           player_api.get_gender_formspec(player_name))
end

function player_api.set_texture(player)
    if core.get_modpath("skinsdb") then
        return
    end
    local name = player:get_player_name()
    local cloth = player_api.compose_cloth(player)
    local gender = player_api.get_gender(player)
    local gender_model = player_api.get_gender_model(gender)
    local textures = table.copy(
        player_api.registered_models[gender_model].textures)
    textures[1] = cloth
    player_api.set_model(player, gender_model)

    player_textures[name] = textures
    player_api.set_textures(player, textures)
end

core.register_on_player_receive_fields(function(player, formname, fields)
        if formname ~= "player_api:gender" then
            return
        end
        local gender
        if fields.btn_male or fields.btn_female then
            if fields.btn_male then
                gender = "male"
            else
                gender = "female"
            end
            player_api.set_gender(player, gender)
        else
            player_api.set_gender(player, "random")
        end
        player_api.set_base_textures(player) --set the default base_texture
        player_api.set_cloths(player) --set the default clothes
        player_api.set_texture(player) -- set textures, using composing from clothes
end)

local invisible = {}

function player_api.set_invisible(player, vanish)
    local props = {}
    if not props then return end -- player has disconnected
    if vanish then
        invisible[player:get_player_name()] = true
        props.nametag = " " -- blank out nametag
        player:set_properties(props)
        -- props.is_visible doesn't work on players, so shrink them to 0 size
        player_monoids.visual_size:add_change(player, {x=0, y=0, z=0},
                                              "player_api:invis")
    else
        invisible[player:get_player_name()] = nil
        props.nametag = "" -- An empty tag defaults to player's name
        player:set_properties(props)
        player_monoids.visual_size:del_change(player,"player_api:invis")
    end
end

function player_api.is_invisible(player)
    if invisible[player:get_player_name()] then
        return true
    end
    return false
end

function player_api.get_current_texture(player)
    return player_textures[player:get_player_name()][1]
end

--------------------------------------------------------------------------
-- Saving and restoring of a player's current traits

-- Position, status, inventory, and finally "complete," which does all three
-- Optionally clears inventory on read, for convenience

function player_api.get_player_position(player)
    if not core.is_player(player) then return end
    local position = {}
    position.position = player:get_pos()
    position.velocity = player:get_velocity()
    position.look_h = player:get_look_horizontal()
    position.look_v = player:get_look_vertical()

    return position
end
function player_api.set_player_position(player, position)
    if not core.is_player(player) then return end
    player:set_pos(position.position)
    player:set_velocity(position.velocity)
    player:set_look_horizontal(position.look_h)
    player:set_look_vertical(position.look_v)

    return position
end

function player_api.get_player_status(player)
    if not core.is_player(player) then return end
    local pname = player:get_player_name()
    local meta = player:get_meta()

    local status = {}
    status.hp = player:get_hp()
    status.breath = player:get_breath()
    status.privs = core.get_player_privs(pname)

    status.stateblock = player_api.read_state_block(pname, true)
    status.lives = meta:get_string("lives")

    return status
end
function player_api.set_player_status(player, status)
    if not core.is_player(player) then return end
    local pname = player:get_player_name()
    local meta = player:get_meta()

    player:set_hp(status.hp)
    player:set_breath(status.breath)
    status.privs = core.get_player_privs(pname)
    core.set_player_privs(pname, status.privs)

    player_api.set_all_states(pname, status.stateblock)
    meta:set_string("lives", status.lives)
end

function player_api.get_player_inventory(player, clear)
    if not core.is_player(player) then return end
    local inv = player:get_inventory()
    local invstore = inv:get_lists()
    for list in pairs(invstore) do -- Clear all inventories
        for i = 1, #invstore[list] do
            invstore[list][i] = invstore[list][i]:to_string()
        end
        -- keep our current textured hand as wielded item in empty slots
        if clear and list ~= "hand" then
            inv:set_list(list, {})
        end
    end

    -- re-add the hand in 1st slot of emptied main inventory
    if clear then player_api.add_hand_in_inv_slot(player) end
    return invstore
end
function player_api.set_player_inventory(player, invstore)
    if not core.is_player(player) then return end
    local inv = player:get_inventory()
    for list in pairs(invstore) do
        for i = 1, #invstore[list] do
            invstore[list][i] = ItemStack(invstore[list][i])
        end
    end
    inv:set_lists(invstore)
end

function player_api.get_player_complete(player, clear)
    if not core.is_player(player) then return end
    local complete = {}
    complete.pos = player_api.get_player_position(player)
    complete.status = player_api.get_player_status(player)
    complete.inv = player_api.get_player_inventory(player, clear)
    return complete
end
function player_api.set_player_complete(player, complete)
    if not core.is_player(player) then return end
    player_api.set_player_position(player, complete.pos)
    player_api.set_player_status(player, complete.status)
    player_api.set_player_inventory(player, complete.inv)
end
