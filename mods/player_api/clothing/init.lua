-- regroups old player_api/clots.lua + old "clothing" mod
-- #TODO : add dev and licesne info (Dokimi etc) from old mod

-----------------------------------------------------------
--CLOTHING init
------------------------------------------------------------
-- unused except in test_clothing file as archive
-- registered cllabacks are all empty
--[[
clothing = {
	registered_callbacks = {
		on_update = {},
		on_equip = {},
		on_unequip = {},
	},
}
]]--

local modpath = core.get_modpath("player_api")

-- where cloths inventory and registration function are defined
dofile(modpath .. "/clothing/cloth_definitions.lua")
-- cloth composing on model
dofile(modpath .. "/clothing/cloth_composing.lua")
-- cloth effet other than visual (temperature)
dofile(modpath .. "/clothing/cloth_effects.lua")
-- clothing_tab and equip/unequip functions
dofile(modpath .. "/clothing/equip.lua")

-- update texture, temp and armor effects, and clothing tab formspec
function player_api.update_player(player)
    if not core.is_player(player) then
        return
    end
    -- update texture
    player_api.set_texture(player)
    -- update effects and clothing formspec
    player_api.update_equipment_effects(player)
end

-- empty all cloths inventories
-- then update_player update the texture, health states and clothing formspec
function player_api.remove_cloths(player, pinv)
    local inv = pinv or player:get_inventory()
    -- one inventory per group type
    for _,group in ipairs(player_api.get_clothing_groups()) do
        local name = group["name"]
        if inv:get_list(name) then
            inv:set_list(name, {})
        end
    end
    -- update texture and health effects
    player_api.update_player(player)
end
