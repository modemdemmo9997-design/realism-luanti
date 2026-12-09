
-- No crafting in inventory formspec ------------------------------------------
-------------------------------------------------------------------------------

-- Disable sfinv:crafting without removing it
--[[it's kept for compatibility with
-- 3rd-party mods and so we don't have to change the home page here (we set the
-- default page to "clothing:clothing" explicitly in mods/player_api/init.lua
-- after that page's per-player stuff is initialized).
-- NOTE If the mod 'worldedit' is present and used, leaving its formspec causes
-- "sfinv:crafting" to show up, because it is hard-coded in worldedit.
-- it will open this page when we go out of worledit gui with "back" button
--]]
if not core.global_exists("sfinv") then error("sfinv is missing?") end
sfinv.override_page("sfinv:crafting", {is_in_nav=function(...) return false end})
