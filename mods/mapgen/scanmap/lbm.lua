--lbm.lua

-- A fallback that scans the map with LBMs

-- Requires no external libraries or secure environment, but has a performance
--   penalty during play, and can fail to complete on some mapblocks if there
--   is a constraint on resources.

local spring_labels = {
    "spring_soil",
    "seasonal_plants",
}

local spring_soils = nodes_nature.get_seasonal_soil_names(true, true)
local winter_soils = nodes_nature.get_winter_soil_names(true, true)

local function ensure_chunk_labels(hash, labels)
    local label_store = mapchunk_shepherd.label_store.new(hash)
    if label_store:contains_labels(labels) then
        return
    end
    label_store:add_labels(labels)
    label_store:save_to_disk()
end

core.register_lbm({
        name = "exile_mapgen:spring_chunk_lbm",
        label = "Spring soil finder for mapchunk shepherd",
        nodenames = spring_soils,
        run_at_every_load = false,
        action = function(pos, _node)
            local hash = mapchunk_shepherd.mapchunk_hash(pos)
            ensure_chunk_labels(hash, spring_labels)
        end,
})

local winter_labels = {
    "winter_soil",
    "seasonal_plants",
}

core.register_lbm({
        name = "exile_mapgen:winter_chunk_lbm",
        label = "Winter soil finder for mapchunk shepherd",
        nodenames = winter_soils,
        run_at_every_load = false,
        action = function(pos, _node)
            local hash = mapchunk_shepherd.mapchunk_hash(pos)
            ensure_chunk_labels(hash, winter_labels)
        end,
})


core.register_lbm({
        name = "exile_mapgen:moisture_spread_lbm",
        label = "Moisture spread finder for mapchunk shepherd",
        nodenames = {"group:wet_sediment", "group:dry_sediment"},
        run_at_every_load = false,
        action = function(pos, _node)
            local hash = mapchunk_shepherd.mapchunk_hash(pos)
            ensure_chunk_labels(hash, {"moisture_spread"} )
        end,
})

core.register_lbm({
        name = "exile_mapgen:leaf_lbm",
        label = "Leaf finder for mapchunk shepherd",
        nodenames = {"group:drops_leaves"},
        run_at_every_load = false,
        action = function(pos, _node)
            local hash = mapchunk_shepherd.mapchunk_hash(pos)
            ensure_chunk_labels(hash, {"leaves"} )
        end,
})

core.register_lbm({
        name = "exile_mapgen:leafdrop_lbm",
        label = "Leaf mark finder for mapchunk shepherd",
        nodenames = {"group:leaf_marker"},
        run_at_every_load = false,
        action = function(pos, _node)
            local hash = mapchunk_shepherd.mapchunk_hash(pos)
            ensure_chunk_labels(hash, {"leaves_dropped"} )
        end,
})

core.register_lbm({
        name = "exile_mapgen:ocean_lbm",
        label = "Saltwater finder for mapchunk shepherd",
        nodenames = {"nodes_nature:salt_water_source"},
        run_at_every_load = false,
        action = function(pos, _node)
            local hash = mapchunk_shepherd.mapchunk_hash(pos)
            ensure_chunk_labels(hash, {"ocean"} )
        end,
})

core.register_lbm({
        name = "exile_mapgen:water_gravity_lbm",
        label = "Freshwater finder for mapchunk shepherd",
        nodenames = {"nodes_nature:freshwater_source"},
        run_at_every_load = false,
        action = function(pos, _node)
            local hash = mapchunk_shepherd.mapchunk_hash(pos)
            ensure_chunk_labels(hash, {"water_gravity"} )
        end,
})
