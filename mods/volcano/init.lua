volcano = {}

local modpath = core.get_modpath(core.get_current_modname())

local ms = mapchunk_shepherd
ms.tag.register("volcano")

dofile(modpath.."/magma_veins.lua")
dofile(modpath.."/volcano_utils.lua")
core.register_mapgen_script(modpath.."/voxelarea_iterator.lua")
core.register_mapgen_script(modpath.."/volcanoes.lua")
