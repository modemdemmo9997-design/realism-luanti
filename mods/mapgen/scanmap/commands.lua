local mapscan = ...

local do_mapscan = mapscan.storage:get("exile_do_mapscan")

if not do_mapscan -- No scans are set to run, add a command to reopen the form
    or do_mapscan == "lbm" then -- Also if we're using the fallback LBM method!

    -- A command to reopen the scanner dialog, if the admin wants to turn it
    --  off and run a proper scan. No debug mode needed like other commands
    core.register_chatcommand("mapscan",
        {
            description = "Reopen the legacy map scanning dialog",
            privs = { server = true },
            func = mapscan.show_formspec
    })
    return
end

local _EXILE_DEBUG = core.settings:get("exile_debug") == "true"
if not _EXILE_DEBUG then return end -- Following commands are only in debug mode

local get_backend = {
    description = "Check which backend is selected",
    privs = { server = true },
    func = function(name)
        if mapscan.secenv then
            core.chat_send_player(name,"Secure env is loaded")
        end
        core.chat_send_player(name, "Available backends:" ..
                              mapscan.get_all_backends())
        core.chat_send_player(name, "Selected backend:" ..
                              mapscan.get_backend())
        return true
    end
}
local set_backend = {
    description = "Change the backend",
    privs = { server = true },
    func = function(_, param)
        mapscan.set_backend(param)
        return false, "Backend is "..mapscan.get_backend()
    end
}

local manual_scan = {
    description = "Force the mapchunk shepherd to recreate its database",
    privs = { server = true },
    func = function(name, _)
        if mapscan.secenv then
            core.chat_send_player(name,"Secure env is loaded")
        end
        mapscan.set_for_run(mapscan.get_backend(), name)
        return true
    end
}

core.register_chatcommand("mapscan_get_backend", get_backend)
core.register_chatcommand("mapscan_set_backend", set_backend)
core.register_chatcommand("mapscan_run", manual_scan)
