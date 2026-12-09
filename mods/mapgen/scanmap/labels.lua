local mapscan = ...
local nn = nodes_nature

-- This is the heart of the scanner, code which works out the relationship of
--  node names to various shepherd labels. mapscan.perform_scan is the part
--  that pulls nodes from the backend iterator, applys labels, and finally
--  sends them to the shepherd.


-- Node to label mappings based on shepherd_v3_compat patterns
-- Multiple labels can be assigned to a position
local node_to_labels = {
    -- Ocean biome nodes
    ["nodes_nature:salt_water_source"] = {"ocean"},

    -- Ice/freezing nodes
    ["nodes_nature:ice"] = {"last_freezed"},
    ["nodes_nature:sea_ice"] = {"last_freezed"},

    -- Snow nodes
    ["nodes_nature:snow"] = {"last_snow"},
    ["nodes_nature:snow_block"] = {"last_snow"},

    -- Freshwater nodes
    ["nodes_nature:freshwater_source"] = {"water_gravity"},
}

-- Group-based label assignments
-- We need to check node groups for these
local group_to_labels = {
    ["wet_sediment"] = {"moisture_spread"},
    ["drops_leaves"] = {"leaves"},
    ["leaf_marker"] = {"leaves_dropped"},
    -- The 'spreading' group marks spring/seasonal soils (nodes_nature soil nodes
    -- with grass on top, e.g. woodland_soil, grassland_soil). Winter soils and
    -- bare sediments do not have this group.
    ["spreading"] = {"seasonal_plants", "spring_soil"},
    -- In Exile's seasonal workers, winter soil mapchunks carry winter_soil
    -- and seasonal_plants labels.
    ["winter_soil"] = {"seasonal_plants", "winter_soil"},
}

-- Given a set of labels, will insert them into node_to_labels[name]
local function insert_node_to_labels(name, labels)
    if node_to_labels[name] then
        local existing = node_to_labels[name]
        for _, i in ipairs(labels) do
            local addme = true -- Check for existing entries
            for j = 1, #existing do
                if i == existing[j] then addme = false end
            end
            if addme == true then
                table.insert(node_to_labels[name], i)
            end
        end
    else -- There's no entry for this node, just give it the whole table
        node_to_labels[name] = labels
    end
end


-- Gets labels for soil nodes and other groups, copies to nodes_to_label
-- This way we only need to check the name of the node, and we have its labels
local prepped
local function prep_labels()
    for _, name in ipairs(nn.get_seasonal_soil_names()) do
        insert_node_to_labels(name, {"seasonal_plants", "spring_soil"})
    end
    for _, name in ipairs(nn.get_winter_soil_names()) do
        insert_node_to_labels(name, {"seasonal_plants", "winter_soil"})
    end
    for name, _ in pairs(core.registered_nodes) do
        local count = 0
        for g, group_labels in pairs(group_to_labels) do
            if core.get_item_group(name, g) > 0 then
                count = count + 1
                insert_node_to_labels(name, group_labels)
            end
        end
    end
    prepped = true
end

function mapscan.get_labels(node_name)
    if not prepped then prep_labels() end
    if node_to_labels[node_name] then
        return node_to_labels[node_name]
    end
end
 -- Clean up: polite for users with little ram. We only run once at start anyway
function mapscan.clear_labels()
    node_to_labels = nil
    group_to_labels = nil
end

local row_count = 0
local onepercent

local function progress() -- A progress display, appears every 25000 rows
    row_count = row_count + 1
    if row_count % 25000 ~= 0 then return end
    if not onepercent then
        onepercent = mapscan.total_rows and mapscan.total_rows / 100
    end

    local percent_remain = ""
    if onepercent then -- We have a percentage, display it
        local percent = math.floor(row_count / onepercent)
        local elapsed =
            math.floor((core.get_us_time() - mapscan.start) / 100000 ) / 10
        local left = math.floor(elapsed * ( 100 / percent ) - elapsed)
        local remains = " / estimated "
        if left < 60 then
            remains = remains .. tostring(left) ..
                " seconds remaining"
        else
            remains = remains .. tostring(math.floor(left / 60)) ..
                " minutes remaining"
        end

        percent_remain = " / ".. tostring(percent) .. "% progress".. remains
    end

    core.log("action", "Map scan: " ..
             tostring(row_count).."/".. mapscan.total_rows..
             " total rows".. percent_remain )
end

function mapscan.perform_scan()

    if not mapscan.iterator then return end
    if not prepped then prep_labels() end

    for bpos, nodes in mapscan.iterator() do -- mapblock and node list

        local node_pos = vector.new(bpos.x * 16, bpos.y * 16, bpos.z * 16)
        for _, name in ipairs(nodes) do
            local label_array = node_to_labels[name]
            if label_array then
                local ok, err = pcall(mapchunk_shepherd.labels_to_position,
                                      node_pos,
                                      label_array)
                if not ok then
                    core.log("error", string.format(
                                 "Map scan: labels_to_position() failed at "..
                                 "mapblock (%d,%d,%d): %s",
                                 node_pos.x, node_pos.y, node_pos.z,
                                 tostring(err)
                    ))
                end
            end
        end
        progress()
    end
    mapscan.clear_labels()
end

function mapscan.set_for_run(selected, name)
    if selected then
        mapscan.set_backend(selected)
    else
        selected = mapscan.get_backend()
    end
    if not selected then
        if name then
            core.chat_send_player(name, "Cannot run map scan: no backend is set")
        end
        core.log("error", "Map Scan: Failed to run, as no backend is set")
        return
    end
    mapscan.storage:set_string("exile_do_mapscan", selected)
    if name then
        core.chat_send_player(name, "Map scan will run on next start")
    end
    core.request_shutdown("Shutting down to scan map data", nil, 15)
end
