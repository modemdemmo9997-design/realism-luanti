--------------------------------------------------------------------------
-- Arches
-- build a wall, knock out a doorway

--[[  HOW ARCHING WORKS
    Each node has links in X and Z directions, the upper param2 bits (dirbits)
    indicate which directions a node (arch or support) is attached to.
    It is possible to have an arch next to a support, but not linked to it.
    In this case, removing the support does not affect the arch.

    No arches larger than 2 arch nodes wide -> if there would be a third,
    delete the linking in that direction and possibly make falling nodes!
    Note that if an arch node is linked along the X and Z axes, removing
    the X-axis linking does not cause this arch node to fall.

    The 2 param2 bits corresponding to 2 and 4 indicate whether an arch node's
    arch is "long" along that axis.
--]]

local bit = bit

local directions = {
    [16]  = vector.new(1, 0, 0),  -- +X
    [32]  = vector.new(-1, 0, 0), -- -X
    [64]  = vector.new(0, 0, 1),  -- +Z
    [128] = vector.new(0, 0, -1), -- -Z
}

local dirbits = {
    [16] = 32, [64] = 128,
}

local rev_dirbits = {
    [16] = 32, [32] = 16,
    [64] = 128, [128] = 64,
}

local long_bits = {
    x = 2, z = 4,
    [16] = 2, [32] = 2,
    [64] = 4, [128] = 4,
}


local basename -- the basic node name for the arch we're currently working with
local archname
local supportname
-- This finction only works correctly on arch or support nodes, if they
-- have the base node as drop!
-- TODO: don't rely on this behaviour
local function set_names(node)
    local def = core.registered_nodes[node.name]
    local name = def and def.drop or node.name
    basename = name
    archname = name .. "_arch"
    supportname = name .. "_arch_support"
end

local supports = {} -- tracks which supports we've built, see below
local function on_construct_arch_support(pos)
    if supports[core.pos_to_string(pos)] then -- this is our node
        supports[core.pos_to_string(pos)] = nil
        -- we're done tracking it now
        return
    end
    -- Else: this node wasn't placed by us, so it was core falling code;
    --
    -- A workaround for the falling node being copied BEFORE on_destruct() is.
    -- Without this, supports may fail to revert to basename when they fall!
    local def = core.registered_nodes[core.get_node(pos).name]
    if def then
        core.swap_node(pos, { name = def.drop })
    end
end

local function create_support(pos, node, dirbit)
    supports[core.pos_to_string(pos)] = true
    if node.name ~= supportname then
        node.name = supportname
        node.param2 = 0
    end
    node.param2 = bit.bor(node.param2, dirbit)
    core.swap_node(pos, node)
end

local function remove_support(pos, node, dirbit)
    if node.name ~= supportname then return end  -- ???
    node.param2 = bit.band(node.param2, bit.bnot(rev_dirbits[dirbit]))
    if node.param2 < 16 then  -- No more arches
        supports[core.pos_to_string(pos)] = nil
        core.swap_node(pos, { name = basename, param2 = 0 })
    else
        core.swap_node(pos, node)
    end
end

local function archable(node)
    return node.name == supportname or node.name == basename
end
local supportable = archable
-- Currently, the nodes that can support an arch are the same as those that
-- can become an arch. This might change in the future.


--[[  CHECK FALLING NODES
    We need to store the falling nodes here, to have them actually fall.
    This is needed because, when creating an arch, it can make nodes fall
    but the arched node may not fall (because now it's an arch), so the engine
    does not check for falling nodes.
    If we have them fall directly into unlink_arch(), arches may trigger
    remove_arches() which could possibly cause e.g the support that's being
    arched to fall. thus bad.
    Alternatively, a remove_arches()-inhibiting mehanism could be set up.
    The previous version did not require that as new arches could not make
    existing arches fall.
--]]

local needs_to_fall = {}
local function apply_falling()
    if #needs_to_fall > 0 then
        -- Clear needs_to_fall, otherwise we may be called from callbacks
        -- from falling nodes during the loop, ensuring infinite recursion :/
        local nodes = needs_to_fall
        needs_to_fall = {}
        for _, pos in ipairs(nodes) do
            core.check_for_falling(pos)
        end
    end
end
local function check_for_falling_later(pos)
    needs_to_fall[#needs_to_fall+1] = pos
end

-- Unlinks an arch or support node in all specified dirbits (...)
-- Will call recursively on all neighboring arches to drop them as needed
-- Set shall_replace to false if you want the initial node not to be converted
-- to a falling node (e.g if that node was dug)
local function unlink_arch(pos, node, shall_replace, ...)
    local function rec(iter_count, pos, node, ...)
        if iter_count > 5 then return end
        for _, dirbit in ipairs({...}) do
            local rm_bits = dirbit + rev_dirbits[dirbit] + long_bits[dirbit]
            node.param2 = bit.band(node.param2, bit.bnot(rm_bits))
            local npos = pos + directions[dirbit]
            local nnode = core.get_node(npos)
            if nnode.name == archname then
                -- Recursively destroy arch, but only in one direction
                rec(iter_count+1, npos, nnode, dirbit)
            elseif nnode.name == supportname then
                -- Must be support, stop recursing and remove it
                remove_support(npos, nnode, dirbit)
            end
        end
        if node.name ~= supportname and (iter_count ~= 0 or shall_replace) then
            if node.param2 < 16 then
                -- No longer supported, drop!
                -- (supports receive special treatment elsewhere)
                core.swap_node(pos, { name = basename, param2 = 0 })
                check_for_falling_later(pos)
            else
                core.swap_node(pos, node)
            end
        end
    end
    if node.name == archname or node.name == supportname then
        rec(0, pos, node, ...)
    end
end


local function classify(node, dirbit)
    if node.name == archname
        and bit.band(node.param2, dirbit) == dirbit  -- Actually linkable
        and bit.band(node.param2, long_bits[dirbit]) == 0  -- Not too long
    then
        return 4
    end
    return supportable(node) and 3 or 0
end


-- Attempts to build an arch at pos, using db1's axis
-- Returns true  if arch could be successfully built
--         nil   if not
--         false if node is between two arches - then the arches are collapsed
--               (but not the node itself!)
local function try_arch(pos, node, db1)
    -- db1 faces towards node1, db2 towards node2
    -- so for node1, db2 faces towards arch node, etc.
    local db2, long_arch = rev_dirbits[db1], long_bits[db1]
    local pos1, pos2 = pos + directions[db1], pos + directions[db2]
    local node1, node2 = core.get_node(pos1), core.get_node(pos2)
    -- c1+c2 is a number which in base 3 writes: AS
    -- S is how many supportable nodes are next to us, A how many arches
    local c1, c2 = classify(node1, db2), classify(node2, db1)
    if c1 + c2 < 6 or 7 < c1 + c2 then  -- i lost the game :(
        -- not enough supports, or arch too long
        -- if there are arches, stop arching
        if node1.name == archname then unlink_arch(pos1, node1, true, db1) end
        if node2.name == archname then unlink_arch(pos2, node2, true, db2) end
        return
    end
    -- All right, now we can connect!

    if node.name ~= archname then
        node.name = archname
        node.param2 = 0
    end
    if c1 == 4 then
        -- The connection is already done on node1, no need to set it
        -- We need to set the "long arch" bit though
        node1.param2 = bit.bor(node1.param2, long_arch)
        node.param2 = bit.bor(node.param2, long_arch)
        core.swap_node(pos1, node1)
    else
        create_support(pos1, node1, db2)
    end
    if c2 == 4 then
        -- ditto
        node2.param2 = bit.bor(node2.param2, long_arch)
        node.param2 = bit.bor(node.param2, long_arch)
        core.swap_node(pos2, node2)
    else
        create_support(pos2, node2, db1)
    end
    node.param2 = bit.bor(node.param2, db1 + db2)
    core.swap_node(pos, node)
    return true
end


local function check_for_arch(pos, node, _metadata, player)
    -- Only players are allowed to set up arches
    if not core.is_player(player) then return end
    local def = core.registered_nodes[node.name]
    if def and def.drop then node.name = def.drop end
    set_names(node)
    local upos = pos + vector.new(0, 1, 0)
    local unode = core.get_node(upos)
    if not unode or not archable(unode) then
        return
    end
    for db1, db2 in pairs(dirbits) do
        try_arch(upos, unode, db1)
    end
    apply_falling()
end

local function remove_arches(pos)
    local node = core.get_node(pos)
    local def = core.registered_nodes[node.name]
    set_names(node)
    local connected_dirbits = {}
    for dirbit, _ in pairs(directions) do
        -- Always remove all surrounding arches from a support,
        -- for "compatibility" with older versions
        -- If there is no arch there then it won't have much effect...
        if node.name == supportname or bit.band(node.param2, dirbit) ~= 0 then
            connected_dirbits[#connected_dirbits+1] = dirbit
        end
    end
    unlink_arch(pos, node, false, unpack(connected_dirbits))
    apply_falling()
    if node.name == supportname then
        supports[core.pos_to_string(pos)] = nil
    end
    --core.swap_node(pos, { name = basename })
    -- ^ for falling nodes, this does not work, see on_construct_arch_support()
    --   workaround
end


function ncrafting.register_arch(nodename)
    local adef = table.copy(core.registered_nodes[nodename])
    if not adef or not adef.groups or
        not adef.groups.falling_node or
        adef.after_dig_node or adef.on_destruct or adef.on_construct
    then
        error("Tried to register an invalid arch material: ",nodename)
    end
    core.override_item(nodename, { after_dig_node = check_for_arch } )
    adef.on_destruct = remove_arches
    adef.drop = nodename
    adef.after_dig_node = check_for_arch
    adef.groups["not_in_creative_inventory"] = 1
    local sdef = table.copy(adef)
    adef.groups.falling_node = nil -- disable on arch, not support
    core.register_node(nodename.."_arch", adef)
    sdef.on_construct = on_construct_arch_support
    core.register_node(nodename.."_arch_support", sdef)
end
