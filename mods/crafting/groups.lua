
----------------- Architecture - as of v.0.4.0b -------------------------------
--
-- (as far as Algor3 didn't fail to understand the code :) )
-------------------------------------------------------------------------------

-- Regarding groups and crafting Exile supports:
--    - the use of groups to define groups of ingredients for recipes,
--    - tooltips for recipes, describing the required inputs,
--    - additional requirements regarding the level of a group,
--    - combining recipes where the same type of ingredients (below just
--      refered to as 'items' or input items) is only available in containers,
--      while different containers are supported (e.g. wooden pot and clay pot,
--      same for bowls). Instead of containers, the more abstract and shorter
--      term 'units' is used in the code. Typically this makes sense for
--      liquids and any forms of processed food (soup, stew, ...).
--    - runs an overall check on all registered recipes on start-up on whether
--      the same item fulfills the specification of two required input items
--      at the same time, which would be an error and could cause undefined
--      behaviour
--    - supports searching for recipes based on a given input item
--
-- That means:
--    1) for crafting: a mechanism is required to find items in inventories
--       that match a given group, optionally an additional requirement for
--       the group level and a unit
--    2) for tooltips: groups used as input items require a description and
--       translations should be supported
--    3) checking all recipes and finding all recipes where a given item
--       fulfills all requirements of one of its input specifications requires
--       some optimization, e.g. caching relations among groups and items,
--       since there are several hundred groups and groups with > 1000 items.
--
-- Implementation:
-- for 1): A group-based specification of a required ingredient using all
--    features may look like `group:water&2/pot`, meaning 'salty water in any
--    pot', level 2 of water is salty water, while 'pot' is the unit.
--    Such a group tag is parsed into a table referred to as `group_stats` or
--    just `gstats`, see crafting.get_group_stats(). The table comes with a
--    function `does_match()` to check a given item and its group table or just
--    a group table against the parsed specification from the group tag.
-- for 2): For groups that are used as input items a description should be
--    registered via crafting.register_group_desc(). Translation is supported,
--    simply by providing a translated description.
--    Regarding tooltips, units are supported exactly the same way.
--    Without a registered description the (lowercase) group name with '_'
--    replaced by spaces is displayed, no translation.
-- for 3): A large `group_table` table is set up after all mods
--    registered their items. For any group of any registered items it
--    contains a table listing all items in that group. This includes groups
--    that are not (yet) used by Exile's recipes, but maybe used by external
--    mods (though some groups will never make sense in any recipe).
--    Some groups contain > 1000 items, others just 1.
--    See crafting.get_group_items().
--
-- Not (yet) supported:
--    - group level for the unit, like `group:water&2/pot&2`.
--    - abstract amounts of sth. found in several Itemstacks,
--           e.g. 0.5 kg of young Damo no matter what level of seedlings are
--           in inventory, or 1.5 m^2 of gravel from slabs or full blocks,
--           or 2.5 l of vegetable oil, that might only be available in pots
--           of up to 100 l.
--
-------------------------------------------------------------------------------

local S = core.get_translator("crafting")

-- initiate groups_table -------------------------------------------------------

-- list of items by crafting group
local groups_table = {}

-- gives access to group_table from outside
-- give a list of all items in a group
-- #WARNING: it won't be filled until all mods are loaded, don't call it before...
function crafting.get_group_items(g_name)
    return groups_table[g_name]
end

-- generate list of items by groups
-- to be called in core.register_on_mods_loaded
local function sort_by_group()
    for name, itemdef in pairs(core.registered_items) do
        for group_name, value in pairs(itemdef.groups) do
            if value >= 1 then
                if not groups_table[group_name] then
                    groups_table[group_name] = {name}
                else
                    table.insert(groups_table[group_name], name)
                end
            end
        end
    end
end



-- Group names from recipes for the translation script
--[[ Note : cobble's group could be passed as nodes_nature:xxx-cobble1
    item instead of group since we only can drop cobble1 type]]

-- group descriptions - text / translations for tooltips;
-- Most of Exile's groups, used in recipes have pre-defined descriptions here.
-- External mods should register descriptions, if they use addtional groups in
-- recipes.
-- Most of Exile's pre-registered groups are registered in the mod, that
-- already provides translations for the group name to avoid duplicate efforts
-- for translators. Other widely used groups without a translation elsewhere
-- are directly added and translated here.
-- Missing descriptions will emit a warning in get_desc() during start-up and
-- the group name with `_` replaced by a space will be used as fallback.
local groups_desc = {
    log = S("Log"),
    fibrous_plant = S("Fibrous Plant"),
    compostable = S("Compostable"),
    hard_wood = S("Hard Wood"),
    woody_plant = S("Woody Plant"),
    woodslab = S("Woodslab"),
    bioluminescent = S("Bioluminescent"),
    pottery = S("Pottery"),
    bundleable_fiber = S("Bundleable Fiber"),
    fruit = S("Fruit"),
    seed = S("Seed")
}

-- `crafting.is_group_desc_registered(name)`: checks whether an item group has
-- a registered description for use in tooltips of recipes.
-- `name`: group_name, e.g. `"bread_four"`, must be a string
function crafting.is_group_desc_registered(name)
    if not name or type(name) ~= "string" then
        core.log("error", "crafting.is_group_desc_registered(): 'name' must be"
                          .. " a string")
        return
    end
    return groups_desc[name] ~= nil
end

-- registering groups description from outside (hello TPH ^^)

-- `crafting.register_group_desc(name, desc)`: Registers group names
-- (translated texts) and unit names for tooltips of recipes aka descriptions.
-- `name`: group name, e.g. '"bread_flour"' if group:bread_four
-- `descr`: name to be displayed in a tooptip (should be translated, already)
-- If a recipe requires a group 'group:bread_flour' one would want to have a
-- proper, ideally a translated name to appear in the tooltip of the recipe.
-- Exile also supports special group notations containing units. In the
-- following example "pot" is used as a 'unit': "group:freshwater/pot".
-- Handling of units for selecting inputs as well as for descriptions in
-- tooltips is based on mechanisms for groups, too. So, units also require a
-- (separate) registration, but with the same function. Registering it
-- separately helps to get translations right.
-- example: Assuming a mod would define a group `wooden_plank and a recipe
--     that requires `group:wooden_plank`. By default - as a fallback
--     mechanism Exile would display the group as `wooden plank` (underscore
--     removed)`. To adapt this to Exile's usual style one could call
--     crafting.register_group_desc("wooden_plank", "Wooden Plank").
--     If the mod also provides translations one would call
--     crafting.register_group_desc("wooden_plank", S("Wooden Plank")).
-- Exile comes with some pre-registered groups and units, including support for
-- its translations. Duplicate registrations log a warning und overwrite
-- existing registrations. To check if a group already has registered
--  descriptions see `crafting.is_group_desc_registered(name)`.
function crafting.register_group_desc(name, desc)
    -- 1) name or desc invalid?
    if not name or type(name) ~= "string" then
        core.log ("error", "crafting.register_group_desc(): 'name' must be"
                             .. " a string")
    elseif not desc or type(desc) ~= "string" then
        core.log ("error", "crafting.register_group_desc(): 'desc' must be"
                             .. " a string")
    else
        -- 2) overwriting?
        if groups_desc[name] then
            core.log("warning", "crafting.register_group_desc(): Description"
                                .. " for " .. name .. " already exists: "
                                .. groups_desc[name]
                                .. ". New description: " .. desc)
        end
        -- 3) set
        groups_desc[name] = desc
    end
end

-- have to wait for all modules load before generating
-- station lists
core.register_on_mods_loaded( function ()
        sort_by_group()
end)


local groups_func = {}
groups_func.__index = groups_func


-- check if the `groupnumcondition` of a `grouptag` stored in gstats is met by
-- `g_num`
local function correct_groupnum(gstats, g_num)
    local num = gstats.num
    if not num then return true end -- no stats.num value -> crafting possible
    local cmd = gstats.num_cmd
    if num == g_num and not cmd then
        return true -- no "cmd", can be crafted
    end
    -- calculate cmd
    if cmd == "<" and g_num < num then
        return true
    elseif cmd == ">" and g_num > num then
        return true
    end
    return false
end

-- get description or group name or unit
local function get_desc(name)
    if not name or name == "" or name == "empty" then
        return ""
    end
    -- get registered one or generates it
    local desc = groups_desc[name]
    if not desc then
        core.log("warning", "groups.lua:get_desc(): no desciption for groups"
                            .. " in tooltips registered for " .. name)
        -- fallback, e.g. "bread flour" for "bread_flour"
        desc = name:gsub("%_", " ") or ""
    end
    return desc
end

-- returns table of details relating to information/parameters noted in a string
--[[
Format of `grouptag` is group:<groupname>&<groupnumcondition>/<unit>
    * `groupname` is mandatory name of the group
    * `groupnumcondition` (optional) is required group's number (3,8) or condition (>2 or <6)
    * `unit` (optional) is the unit required. Ex: "pot"

Ex: "group:freshwater&1/pot>"

* Following fields are created:
    * `name` the name of the group (groupname)
    * `tag` is "group:" .. name, the original grouptag
    * `num_cmd` (can be nil !) condition ">" or "<". if no command, default condition is "="
    * `num` (can be nil !) required group number
    * `unit` if present;
             - The description for tooltips works the same way as with the
               groupname, see crafting.register_group_desc().
             - For crafting item candidates are looked up from groups_table and
               then checked for a second group `unit`, i.e. `unit` must be a
               group (see `does_match()`).
    * `does_match`  is a function taking that gstats and an item as parameter
    (+ its groups as optional param, else we go get them)
    and returning `true` if item matches that grouptag, `false` else.
    See `groups_func.does_match`.
    ]]
--[[ unlike core default recipe behaviour, multiple groups like
    group:g1,g2
    are not supported yet
    I (lili) still changed our group:g1,numbercondition format to
    group:g1&numbecondition to be able to support it later]]
function crafting.get_group_stats(grouptag)
    -- string must contain "group:" or will return nil
    if not grouptag
            or type(grouptag) ~= "string"
            or grouptag:sub(1,6) ~= "group:" then
        return nil
    end

    local stats = {} -- table of "stats" to return

    -- sterilize grouptage of itemstack parameters
    if grouptag:match(" ") then
        for i=7,#grouptag do -- start at 7th char
            if grouptag:sub(i,i) == " " then -- found it, get only the tag from it
                grouptag = grouptag:sub(1,i-1)
            end
        end
    end

    -- create stats.tag.
    -- ex : "group:vinegar&2/pot"
    stats.tag = grouptag

    -- Checks if we have parameters in grouptag
    -- start after "group:"
    local reader = string.find(grouptag,"[&/]",7)
    if reader then
        -- name is before parameter
        -- ex : "vinegar" from "group:vinegar&2/pot"
        stats.name = grouptag:sub(7,reader-1)
        local separator = grouptag:sub(reader,reader)
        -- check what is next
        if separator == "&" then -- read num parameter
            -- skip ahead to read char after parameter separator
            reader = reader + 1
            -- find end of parameter, being "/" or end of tag
            --[[ Note from lili:
            I got rid of the 3rd parameter as custom description
            because it seemed hard to use (no space, no translation)
            and better to use registered translated desc per group
            ]]
            local end_reader = string.find (grouptag,"/",reader)
            if not end_reader then
                stats.num = grouptag:sub(reader,-1)
            else
                stats.num = grouptag:sub(reader, end_reader-1)
                separator = grouptag:sub(end_reader, end_reader)
                -- skip ahead to read char after parameter separator
                reader = end_reader + 1
            end
        end
        if separator == "/" then -- (else it stayed to , in previous code)
            -- get unit info, taking everything until end of grouptag's string
            stats.unit = grouptag:sub(reader+1, -1)
            -- description for unit
            stats.unit_desc = get_desc(stats.unit)
        end
    end

    -- if we had no paramters and didn't set the name yet
    -- (it happens when no "&" or "/"" but only group name in tag)
    if not stats.name then
        stats.name = grouptag:sub(7,#grouptag)
    end
    if stats.name == "" then
        stats.name = "empty" -- for empty container, allows "group:/pot"
    end

    -- generates full desc of grouptag for recipe (stats.desc) ------

    -- get or generate description for the main group
    stats.name_desc = get_desc(stats.name)

    -- generated tooltip description (name + unit)
    if stats.unit then
        -- no main group , i.e. empty pot, bowl, ..., like in "group:/pot"?
        if stats.name_desc == "" then
            stats.desc = S("Any Empty @1", stats.unit_desc)
        else
            stats.desc = S("@1 (@2)", stats.name_desc, stats.unit_desc)
        end
    else
        stats.desc = S("Any @1", stats.name_desc)
    end

    -- separate num and condition command
    if stats.num then
        local num = tonumber(stats.num) -- if nil then needs to separate
        if not num then -- separating
            stats.num_cmd = stats.num:sub(1,1) -- command at beginning
            num = tonumber(stats.num:sub(2,#stats.num))
        end
        if not num then -- you did a command too long likely
            -- (should only be 1 char) or placed the command after the number
            error("crafting.get_group_stats: could not properly assess "..
                  "'num' parameter for grouptag: "..stats.grouptag)
        end
        stats.num = num
    end

    -- adding groups function (currently used to check if an item matches this grouptag)
    setmetatable(stats, groups_func)
    return stats
end

-- Tells is item_name or groups match with group condition (gstats)
-- if groups = nil, will be get from item_name's def.groups
-- if item_name is nil, groups is mandatory
groups_func.does_match = function(self, item_name, groups)
    -- 1) parameter checks
    if not item_name and not groups then
        core.log ("warning", "no groups or item to test in groups_func.does_match. Returning nil")
        return
    elseif not groups then
        -- get the def and groups of item_name
        local def = core.registered_items[item_name]
        if not def then
            core.log("invalid item name in groups_func.does_match. Returning false")
            return nil
        else
            groups = def.groups
            -- if item has no groups, return false
            if not groups then
                return false
            end
        end
    elseif type(groups) ~= "table" then
        core.log ("invalid groups table in groups_func.does_match. Returning nil")
    end
-- at this point, groups is not nil and a table

    -- 2) check main group
    local g_num = groups[self.name]
    -- if not in groups, stop
    if not g_num or g_num <1 then
        return false

        -- 3)
        -- else check correct num if there is a num condition
    elseif not correct_groupnum(self, g_num) then
        return false
    end

    -- 4)
    -- check if correct unit is needed
    if self.unit then
        if not groups[self.unit] or groups[self.unit]<1 then
            return false
        end
    end
    -- else everything ok, return true
    return true
end
