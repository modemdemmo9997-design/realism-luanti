ropes = {
  name = 'ropes',
}



ropes.ropeLength =  48
ropes.ropeLadderLength =  12

ropes.S = core.get_translator("ropes")
-- Instead of a textdomain, core.translator() can be used with custom domains
-- or contexts. To make the context visible for extraction of texts for
-- translations, the context must appear as a function argument in connection
-- with each text in that context.
-- Useful to distinguish generic texts like "@1 @2m".
ropes.SC = function(context, ...)
    context = context or ""
    return core.translate(context, ...)
end


dofile( core.get_modpath( ropes.name ) .. "/functions.lua" )
dofile( core.get_modpath( ropes.name ) .. "/ropeboxes.lua" )
dofile( core.get_modpath( ropes.name ) .. "/ladder.lua" )
dofile( core.get_modpath( ropes.name ) .. "/crafts.lua" )
