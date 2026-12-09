
-- bell_positions are saved through server restart
-- bells ring every hour
-- they ring as many times as a bell ought to

local bell = {};

local RING_INTERVAL = 3600; --60*60; -- ring each hour

local storage = core.get_mod_storage()

local bell_SAVE_FILE = core.get_worldpath()..'/bell_positions.data';
local file_exists = false

local bell_positions = {};

local S = artifacts.S


local save_bell_positions = function()
    storage:set_string("bell_positions", core.serialize(bell_positions))
    if file_exists then os.remove(bell_SAVE_FILE) end
end

local restore_bell_data = function()

    local file, err = io.open(bell_SAVE_FILE, 'rb');
    if (err ~= nil) then -- file does not exist, use mod storage
        bell_positions =
            core.deserialize(storage:get_string("bell_positions")) or {}
        return
    end
    -- Legacy bell save handler  #TODO: Remove this eventually
    file_exists = true
    local str = file:read();
    file:close();

    local bell_positions_table = core.deserialize( str );
    if( bell_positions_table and bell_positions_table.bell_data ) then
        bell_positions = bell_positions_table.bell_data;
        print('[bell] Read positions of bells from savefile.');
    end
end


-- actually ring the bell
local ring_bell_once = function()

    for _,v in ipairs( bell_positions ) do
        -- print('Ringing bell at '..tostring( core.pos_to_string( v )));
        core.sound_play( 'artifacts_bell',
                         { pos = v, gain = 1.5, max_hear_distance = 300,});
    end
end



bell.ring_bell = function()

    -- figure out if this is the right time to ring
    local sekunde = tonumber( os.date( '%S'));
    local minute  = tonumber( os.date( '%M'));
    local stunde  = tonumber( os.date( '%I'));
    -- in 12h-format (a bell that rings 24x at once would not survive long...)

    --print('[bells]It is now H:'..tostring( stunde )..' M:'..tostring(minute)..' S:'..tostring( sekunde ));

    --local datum = os.date( 'Stunde:%l Minute:%M Sekunde:%S');
    --print('[bells] ringing bells at '..tostring( datum ))

    local delay = RING_INTERVAL - sekunde - (minute*60);

    -- make sure the bell rings the next hour
    core.after( delay, bell.ring_bell );

    -- if no bells are around then don't ring
    if( bell_positions == nil or #bell_positions < 1 ) then
        return;
    end

    if( sekunde > 10 ) then
        --      print('[bells] Too late. Waiting for '..tostring( delay )..' seconds.');
        return;
    end

    -- ring the bell for each hour once
    for i=1,stunde do
        core.after( (i-1)*5,  ring_bell_once );
    end

end

-- first call (after the server has been started)
core.after( 10, bell.ring_bell );
-- read data about bell positions
restore_bell_data()


local bell_def = {
    description = S('Automated Bell'),
    tiles = {"artifacts_bell_top.png",
             "artifacts_bell_top.png",
             "artifacts_bell_side.png",
             "artifacts_bell_side.png",
             "artifacts_bell_side.png",
             "artifacts_bell_side.png"},
    drawtype = "nodebox",
    paramtype = "light",
    paramtype2 = "facedir",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.0625, -0.3125, -0.375, 0.0625, 0.375, -0.3125}, -- NodeBox2
            {-0.0625, -0.3125, 0.3125, 0.0625, 0.375, 0.375}, -- NodeBox3
            {-0.0625, 0.3125, -0.3125, 0.0625, 0.375, 0.3125}, -- NodeBox4
            {-0.0625, 0.25, -0.0625, 0.0625, 0.3125, 0.0625}, -- NodeBox5
            {-0.125, 0.0625, -0.125, 0.125, 0.25, 0.125}, -- NodeBox6
            {-0.1875, -0.125, -0.1875, 0.1875, 0.0624999, 0.1875}, -- NodeBox7
            {-0.0625, -0.1875, -0.0625, 0.0625, -0.125, 0.0625}, -- NodeBox8
            {-0.0625, 0, -0.4375, 0.0625, 0.375, -0.375}, -- NodeBox9
            {-0.125, 0.3125, 0.375, 0.125, 0.375, 0.4375}, -- NodeBox10
            {-0.1875, -0.3125, -0.4375, 0.1875, -0.1875, -0.375}, -- NodeBox11
            {-0.0625, -0.3125, 0.375, 0.0625, -0.1875, 0.4375}, -- NodeBox12
            {-0.0625, -0.3125, -0.3125, 0.0625, -0.25, 0.3125}, -- NodeBox15
            {-0.4375, -0.5, 0.3125, 0.4375, -0.3125, 0.375}, -- NodeBox16
            {-0.4375, -0.5, -0.375, 0.4375, -0.3125, -0.3125}, -- NodeBox17
            {-0.4375, 0.375, -0.375, 0.4375, 0.5, -0.3125}, -- NodeBox18
            {-0.4375, 0.375, 0.3125, 0.4375, 0.5, 0.375}, -- NodeBox19
            {-0.0625, -0.125, 0.375, 0.0625, 0.1875, 0.4375}, -- NodeBox20
            {0.4375, 0.375, -0.5, 0.5, 0.5, 0.5}, -- NodeBox21
            {-0.5, 0.375, -0.5, -0.4375, 0.5, 0.5}, -- NodeBox22
            {-0.5, -0.5, -0.5, -0.4375, -0.3125, 0.5}, -- NodeBox23
            {0.4375, -0.5, -0.5, 0.5, -0.3125, 0.5}, -- NodeBox24
            {-0.5, -0.3125, -0.5, -0.4375, 0.375, -0.4375}, -- NodeBox25
            {-0.5, -0.3125, 0.4375, -0.4375, 0.375, 0.5}, -- NodeBox26
            {0.4375, -0.3125, 0.4375, 0.5, 0.375, 0.5}, -- NodeBox27
            {0.4375, -0.3125, -0.5, 0.5, 0.375, -0.4375}, -- NodeBox28
        }
    },
    stack_max = 1,
    groups = {oddly_breakable_by_hand = 3, attached_node = 1, temp_pass = 1},

    sounds = tech.node_sound_metal_defaults({dig=false}),
    on_punch = function (pos,_node,_puncher)
        core.sound_play( 'artifacts_bell_punch',
                         { pos = pos, gain = 1.5, max_hear_distance = 300,});
        -- core.chat_send_all(puncher:get_player_name()..' has rung the bell!')
    end,

    after_place_node = function(pos, placer, itemstack, pointed_thing, nmeta, imeta )
        -- Add protection to bell.
        EXILE.protection_after_place_node(pos,placer, itemstack, pointed_thing, nmeta, imeta )
        --if( placer ~= nil ) then
            -- core.chat_send_all(placer:get_player_name()..
            -- ' has placed a new bell at '..tostring( core.pos_to_string( pos )));
        --end
        -- remember that there is a bell at that position
        table.insert( bell_positions, pos );
        save_bell_positions();
    end,

    after_dig_node = function(pos, _oldnode, _oldmetadata)
        --if( digger ~= nil ) then
        -- core.chat_send_all(digger:get_player_name()..
        --' has removed the bell at '..tostring( core.pos_to_string( pos )));
        --end

        local found = 0;
        -- actually remove the bell from the list
        for i,v in ipairs( bell_positions ) do
            if( v ~= nil and v.x == pos.x and v.y == pos.y and v.z == pos.z ) then
                found = i;
            end
        end
        -- actually remove the bell
        if( found > 0 ) then
            table.remove( bell_positions, found );
            save_bell_positions();
        end
    end,
}

core.register_node('artifacts:bell', bell_def)
