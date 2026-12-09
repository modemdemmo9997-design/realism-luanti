--sql_reader.lua

-- This contains the sql backend(s)

-- It attempts to load various database libraries to access the save map data
-- On success, adds a pos,nodenames iterator to the mapscan environment

local mapscan = ... -- load the environment


--------------------------------------------------------------------------
-- Backend API functions

local backends = { lbm = true } -- placeholder, lbm doesn't have an iterator
mapscan.backends = backends

-- List all backends
mapscan.get_all_backends = function()
    local out = {}
    for name, _ in pairs(backends) do
        table.insert(out, name)
        table.insert(out, "\n")
    end
    return table.concat(out)
end
-- Identify which backend is currently selected
mapscan.get_backend = function()
    for name, it in pairs(backends) do
        if it == mapscan.iterator then return name end
    end
end
-- Switch backends, not necessary except for debug commands
mapscan.set_backend = function(name)
    if backends[name] then mapscan.iterator = backends[name] end
end

--------------------------------------------------------------------------
-- Setup

if not mapscan.insecenv then
    core.log("action",
             "Map scan: No insecure env enabled, cannot load an sql reader")
    return
end
local insecenv = mapscan.insecenv
local wpath = core.get_worldpath()
local schema = "invalid" -- Whether this is a 5.12.0+ map format, or older

--------------------------------------------------------------------------
-- Utility functions

-- Check the row and return the position for the map data

-- After 5.12.0, position is in separate x, y, z entries
-- Before 5.12.0, the map position is stored as a hash, turn it into a pos table
local function locate(row)
    if not row.pos then -- no pos, should be new x,y,z format
        assert(row.x, "Map scan: SQL map data has no valid position fields")
        return { x = row.x, y = row.y, z = row.z }
    end
    local hash = row.pos
    hash = hash + 0x800800800
    local x = bit.band(hash, 0xFFF) - 0x800
    hash = hash - bit.band(hash, 0xFFF)
    local y = bit.rshift(hash, 12)
    y = bit.band(y, 0xFFF) - 0x800
    local z = bit.rshift(hash, 24)
    z = bit.band(z, 0xFFF) -- Should subtract 0x800, but bitop does it wrong?
    return { x = x, y = y, z = z}
end

-- Translate data from PostGreSQL's bytea format
local function bytea(input)
    input = string.gsub(input, "\\\\x", "") -- Luanti double-escapes
    input = string.gsub(input, "\\x", "") -- it can be single-escaped, too
    local out = {}
    for i = 1, #input, 2 do
        local byte_str = input:sub(i,i+1)
        table.insert(out, string.char(tonumber(byte_str, 16)) )
    end
    return table.concat(out)
end

--------------------------------------------------------------------------
-- SQL Data parsing

local function parse_raw_data(data)

    local cursor = 1 -- Tracks where we are in the data

    local function u8() -- Reads a single unsigned byte
        local char = string.sub(data, cursor, cursor+1)
        local out = string.byte(char)

        cursor = cursor + 1
        return out
    end
    local function u16() -- 16-bits is two bytes, big end first
        return  bit.lshift( u8(), 8) + u8()
    end

    local version = u8()

    if version < 29 then
        core.log("MAP SCAN: Cannot upgrade maps from before Luanti 5.5.0 yet")
        mapscan.storage:set_string("exile_do_mapscan", "lbm")
        mapscan.storage:set_string("exile_mapscan_legacy", version)
        error("This map is too old for our current scanner to handle. "..
              "Future updates may allow for it. Enabling the LBM fallback.")
    end
    if version >= 29 then -- Data is now serialized and compressed
        data = core.decompress(string.sub(data, 2, #data), "zstd")
        cursor = 1 -- reset cursor
    end
    cursor = cursor + 1 -- skip flags byte
    if version >= 27 then cursor = cursor + 2 end -- skip lighting_complete (16)
    if version >= 29 then
        cursor = cursor + 5  -- timestamp (32), map_id_version (8)
    end

    local num_id_mappings = u16()
    local id_name_table = {} -- Store a table of all node names in this row

    for c = 1, num_id_mappings do
        cursor = cursor + 2 -- Skip id
        local name_len = u16()
        if name_len > 256 then
            --[[
                print("VERSION:", version)
                print("NUM_ID:", num_id_mappings)
                print("c:", c)
                print(dump(id_name_table))
            ]]--
            error("Map scan error: Encountered a node with a name > 256 bytes?")
        end
       local name = string.sub(data, cursor, cursor + name_len - 1) -- cut it out
        cursor = cursor + name_len -- and advance the cursor
        --table.insert(id_name_table, name)
        if name ~= "air" then table.insert(id_name_table, name) end
    end
    return id_name_table
end

--------------------------------------------------------------------------
-- LSQLITE3 backend

local sqlite_filespec = wpath.."/map.sqlite"

local success, lib = pcall (insecenv.require, "lsqlite3")
if success and mapscan.needed_db == "sqlite3" then

    local sql = lib
    local db
    if sql then db = sql.open(sqlite_filespec) end
    if not db then
        core.log(
            "error", "Map scan: Could not open map.sqlite via lsqlite3!")
        return
    end

    -- Determine if this is the old or new Luanti schema
    for row in db:nrows("PRAGMA table_info(blocks)") do
        if row.name == "pos" then
            schema = "old"
            break
        elseif row.name == "x" or row.name == "y" or row.name == "z" then
            schema = "new"
            break
        end
    end
    local nextrow, vm = db:rows("SELECT count(*) FROM blocks;")
    mapscan.total_rows = nextrow(vm)[1]
    db:close()

    if schema == "invalid" then
        error("Map scan: database schema is invalid?")
    end
    local function iterator()
        if not db or not db:isopen() then -- open the map file when first called
            db = assert(sql.open(sqlite_filespec))
            core.log("Map scan: Opened map.sqlite via lsqlite3 backend")
        end
        nextrow, vm = nil, nil
        if schema == "old" then
            nextrow, vm = db:nrows("SELECT pos,data FROM blocks")
        elseif schema == "new" then
            nextrow, vm = db:nrows("SELECT x,y,z,data FROM blocks")
        end
        local function sql_iterate()
            local row = nextrow(vm)
            if not row then db:close() return end
            return locate(row),  parse_raw_data(row.data) -- pos, blocks
        end
        return sql_iterate
    end
    backends["lsqlite3"] = iterator
end

--------------------------------------------------------------------------
-- LuaSQL backend

local env
if mapscan.needed_db == "postgresql" then
    local ok, driver = pcall (insecenv.require, "luasql.postgres")
    if ok and driver.postgres then
        env = driver.postgres()
    end
end
if env then
    local function iterator()
        local con = assert(env:connect(mapscan.pgsql_string))
        core.log("Map scan: Opened PostGreSQL map data via LuaSQL backend")
        local cur = con:execute("SELECT posx, posy, posz, data FROM blocks")
        mapscan.total_rows = cur:numrows()

        local function sql_iterate()
            local x, y, z, data = cur:fetch()
            if not x then con:close() env:close() return end
            return { x=x, y=y, z=z },
                parse_raw_data(bytea(data)) -- pos, blocks
        end
        return sql_iterate
    end
    backends["luasql"] = iterator
end

if mapscan.needed_db == "sqlite3" then
    local ok, driver = pcall (insecenv.require, "luasql.sqlite3")
    if ok and driver.sqlite3 then
        env = driver.sqlite3() -- untested!!
    end
end
if env and mapscan.needed_db == "sqlite3" then
    local con = env:connect(sqlite_filespec)
    if not con then
        core.log(
            "error", "Map scan: Could not open map.sqlite via luaSQL!")
        return
    end
    local cur  = con:execute("PRAGMA table_info(blocks)")
    local _, colname = cur:fetch()
    if colname == "pos" then schema = "old"
    elseif colname == "x" then schema = "new" end
    cur:close()
    cur = con:execute("SELECT count(*) FROM blocks;")
    mapscan.total_rows = cur:fetch()
    cur:close() con:close() ; cur = nil -- needed to make it reopen

    if schema == "invalid" then
        error("Map scan: database schema is invalid?")
    end

    local function iterator()
        local sql_iterate
        con = assert(env:connect(sqlite_filespec))
        core.log("Map scan: Opened map.sqlite via LuaSQL backend")

        if not cur and schema == "old"  then
            cur = con:execute("SELECT pos, data FROM blocks")
            function sql_iterate()
                local pos, data = cur:fetch()
                if not pos then con:close() env:close() return end
                return locate({pos = pos}),
                    parse_raw_data(data) -- pos, blocks
            end

        elseif not cur and schema == "new" then
            cur = con:execute("SELECT x, y, z, data FROM blocks")
            function sql_iterate()
                local x, y, z, data = cur:fetch()
                if not x then con:close() env:close() return end
                return { x=x, y=y, z=z },
                    parse_raw_data(data) -- pos, blocks
            end
        end

        return sql_iterate
    end
    backends["luasql"] = iterator
end



--------------------------------------------------------------------------
-- Set a default backend for the iterator
mapscan.iterator = backends.lsqlite3 or backends.luasql or nil

