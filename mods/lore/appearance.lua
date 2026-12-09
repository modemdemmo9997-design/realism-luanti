--appearance.lua
--
--Generates a new appearance when a player joins or respawns

--Random tables
--TODO: Set up peoples and polities for character origin, use those instead
local HC = {"black", "gray", "brown", "red", "blonde"}
local SC = {"tan", "pale", "red", "yellow", "brown", "black"}
--unnatural colors
local USC= {"greenmen","bluemen","graymen","redmen"}
local EC = {"blue","brown","gray","green","hazel","violet"}

-- generates a base_texture for the player and save it
local function NewBody(player)
    player_api.set_gender(player, "random")
    local base_texture = player_api.set_base_textures(player)
    local SColor
    if math.random() > 0.09 then
        SColor = SC[math.random(1,#SC)]
    else
        SColor = USC[math.random(1,#USC)]
    end
    local HColor = HC[math.random(1,#HC)]
    local EColor = EC[math.random(1,#EC)]
    base_texture["skin"].color = SColor
    base_texture["hair"].color = HColor
    base_texture["eye"] = "player_"..EColor.."_eye.png"
    player_api.save_base_texture(player, base_texture)
    return base_texture
end

-- register a new base_texture for player
-- hand's update is made on_joinplayer in player_api/init.lua
core.register_on_newplayer(function(player)
        NewBody(player)
end)

core.register_on_respawnplayer(function(player)
    local meta = player:get_meta()
    -- no new body during tutorial
    if not meta:get("playtime_suspended") then
        local base_texture = NewBody(player)
        -- updates custom hand in "hand" inventory
        player_api.activate_custom_hand(player, base_texture)
        -- get new textures
        -- TODO: check what I don't use the same initialize function
        -- as in player_api/init.lua's on_joinplayer
        -- this would be the cause of clothing tab not being updated on respawn
        player_api.set_texture(player)
        -- updates temp range state and the clothing formspec if active
        -- TODO: those lines are very similar to initialize function
        -- in player_api/init.lua
        -- main diff seems to be that we don't initiate clothes inv here (player already exists)
        -- so we could probably just use that one..
        player_api.update_equipment_effects(player)
    end
    -- adds new hand in inventory's first slot
    -- TODO: it used to be needed for tuto
    -- but not anymore I think since it is already readded in clear function in tutorial
    -- so current used should be only because we don't call the initialize function that we use on_join
    -- which is containing that addition
    -- so I manually adds it here until we sort it out
    player_api.add_hand_in_inv_slot(player)
end)
