-- item_and_node.lua
-- Handles interaction between items and nodes


-- Item_changes_node() reads the wielded item and if it matches, changes a node
-- Takes the pos, clicker, and itemstack, and requires a table of item names
--  and the resulting node.

-- Insert into an on_rightclick like so:
--[[
    on_rightclick = function(...)
        ncrafting.item_changes_node({
                ["tech:torch"] = "tech:sconce_with_torch",
                ["tech:torch_blue"] = "tech:sconce_with_torch_blue" },
            ...)
]]--

function ncrafting.item_changes_node(change_table, pos, _, clicker, itemstack)
    if not clicker:is_player() then return end
    local name = clicker:get_player_name()
    if core.is_protected(pos, name) then return end

    local stack_name = itemstack:get_name() -- the item in question
    local function change_to(node_name)
        if not EXILE.player_in_creative(name) then
            itemstack:take_item()
        end
        core.swap_node(pos, {name = node_name})
        -- run node's on_construct function (updates infotext properly)
        local on_construct = core.registered_nodes[node_name]
        on_construct = on_construct and on_construct.on_construct
        if on_construct then on_construct(pos) end
        return itemstack
    end
    for input, result in pairs(change_table) do
        if stack_name == input then
            change_to(result)
        end
    end
end
