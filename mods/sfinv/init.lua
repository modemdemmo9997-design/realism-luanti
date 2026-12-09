-- sfinv/init.lua

dofile(core.get_modpath("sfinv") .. "/api.lua")

-- Load support for MT game translation.
local S = core.get_translator("sfinv")

-- NOTE: Even if unused in Exile,
-- If the mod 'worldedit' is present and used, leaving its formspec causes
-- "sfinv:crafting" to show up, because it is hard-coded in worldedit.
sfinv.register_page("sfinv:crafting", {
    title = S("Inventory"),
    get = function(self, player, context)
        -- TODO center it
        local fs = "label[1.8,4;"..S('You are back on the inventory formspec\n Click on a tab to continue').. "]"

        -- false: don't show inventory
        return sfinv.make_formspec(player, context, fs, false)
    end
})
