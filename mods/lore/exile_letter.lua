--EXILE LETTER
----------------------------------------------------------
--[[
    sentence of exile.
    Unique, randomly generated, for each "life".
    i.e. Respawn means starting as someone new

    Sets the scene for the game.
    Explains why you are there, and where "there" is.
--]]

local random = math.random
local S = lore.S
local SC = EXILE.SC
local NS = function(s) return s end
local NSC = function(_c, s) return s end

----------------------------------------------------------
local judger = {
    --monarchs, etc.
    NS("King"),
    NS("Queen"),
    NS("Emperor"),
    NS("Empress"),
    NS("Exalted Ruler"),
    NS("Majestic Leader"),
    NS("High King"),
    NS("High Queen"),
    NS("Nobles"),
    NS("Lords"),
    NS("Duke"),
    NS("Duchess"),
    NS("Lord"),
    NS("Most Highly Exalted Supreme Ruler"),
    NS("Great Leader"),
    NS("Golden King"),
    NS("Jade Queen"),
    NS("Prince"),
    NS("Princess"),
    NS("Regent"),
    NS("Dictator"),
    --officials
    NS("High Judge"),
    NS("Tribunal"),
    NS("Council"),
    NS("Courts"),
    NS("Presidium"),
    NS("Law Givers"),
    NS("King's Justice"),
    NS("Sheriff"),
    NS("Exarch"),
    NS("Prefect"),
    NS("Seneschal"),
    --cults
    NS("Brotherhood"),
    NS("Sisterhood"),
    NS("High Priest"),
    NS("High Priestess"),
    NS("Great Prophet"),
    NS("Anointed One"),
    NS("God King"),
    NS("Philosopher King"),
    NS("Seers"),
    NS("Sanctum"),
    NS("Order"),
    NS("Monks"),
    NS("Priests"),
    NS("Priestesses"),
    NS("Enlightened Ones"),
    NS("Great Sage"),
    NS("Shaman"),
    --tribal
    NS("Elders"),
    NS("Wise Ones"),
    NS("Clan Council"),
    NS("Tribal Chiefs"),
    NS("Great Chieftain"),
    NS("United Clans"),
    NS("Wise Man"),
    NS("Wise Woman"),
    --republic
    NS("Citizenry"),
    NS("People"),
    NS("Senate"),
    NS("Consul"),
    NS("Senators"),
    NS("Assembly"),
    NS("Chief Minister"),
    --Geographic/polity
    NS("City State"),
    NS("Empire"),
    NS("Kingdom"),
    NS("Principality"),
    NS("Duchy"),
    NS("Republic"),
    NS("League"),
    NS("Confederation"),
    NS("Federation"),
    NS("Alliance"),
    NS("Coalition"),
    NS("Nation"),
    NS("Clan"),
    NS("Chiefdom"),
    NS("Tribe"),
    NS("Monastic Order"),
    NS("Merchant Republic"),
    NS("Theocracy"),
    --Military
    NS("Generals"),
    NS("Champion"),
    NS("Mighty Warriors"),
    NS("Admirals"),
    NS("Legion"),
    NS("Commander"),
    NS("Commandant"),
    NS("Warlord"),
    --rogues
    NS("Pirates"),
    NS("Bandits"),
    NS("Company"),
    NS("Horde"),
    NS("Liberators"),
    NS("Destroyers"),
    --freaky
    NS("All Seeing Eye"),
    NS("Old Children"),
    NS("Spectre"),
    NS("Dragon King"),
    NS("Seven Hands"),
    NS("Imperial Phlogistonist"),
    NS("Sacred Snake-god"),
    NS("Eternal Pyramid"),
    NS("Towering Tree"),
    NS("Viridian Magister"),
    NS("Thousand-tongued All-speaker")
}
-- exile-worthy crime
local crime1 = {
    NS("treason"),
    NS("betrayal"),
    NS("murder"),
    NS("heresy"),
    NS("blasphemy"),
    NS("betrayal"),
    NS("regicide"),
    NS("conspiracy"),
    NS("kidnapping"),
    NS("corruption"),
    NS("abduction"),
    NS("subversion"),
    NS("mutiny"),
    NS("rebellion"),
    NS("usurpation"),
    NS("espionage"),
    NS("sabotage"),
    NS("treachery"),
    NS("sedition")
}
-- flavour-text crime
local crime2 = {
    NS("leading the youth astray"),
    NS("smuggling contraband"),
    NS("vagabondage"),
    NS("banditry"),
    NS("piracy absent a letter of marque"),
    NS("drunkenness"),
    NS("sinful living"),
    NS("rabble rousing"),
    NS("inciting violence"),
    NS("unspeakable acts"),
    NS("that of which we shall not speak"),
    NS("endangering the survival of our people"),
    NS("causing the great tragedy that befell us"),
    NS("refusing to partake in the sacred rituals"),
    NS("shameless acts"),
    NS("willful sloth"),
    NS("preaching foreign gods"),
    NS("gross vanity"),
    NS("wickedness"),
    NS("assassination of one who was high-born"),
    NS("sharing secrets with foreign powers"),
    NS("black magic"),
    NS("witchcraft afflicting the fertility of our crops"),
    NS("placing curses upon the innocent"),
    NS("shameful conduct"),
    NS("cowardice in the face of glory"),
    NS("tax evasion"),
    NS("abusing their station for personal gain"),
    NS("desecration of holy relics"),
    NS("subverting the course of justice"),
    NS("robbery"),
    NS("attempted murder"),
    NS("grave robbing"),
    NS("cruelty to animals"),
    NS("eating forbidden foods"),
    NS("embezzlement"),
    NS("questioning the gloriousness of our ways"),
    NS("bearing false witness"),
    NS("deception of those who must be obeyed"),
    NS("fraud"),
    NS("fakery"),
    NS("consorting with disreputables"),
    NS("trespassing upon the tall tower"),
    NS("poaching on royal lands"),
    NS("impersonation of an official"),
    NS("insulting our great leaders"),
    NS("disobedience toward rightful authority"),
    NS("dealing in harmful potions"),
    NS("pickpocketing pious pilgrims"),
    NS("possession of stolen goods"),
    NS("rioting"),
    NS("racketeering"),
    NS("arson"),
    NS("soliciting assassins to commit murder"),
    NS("stealing livestock"),
    NS("usury"),
    NS("aspirations to tyranny"),
    NS("improper ambition"),
    NS("failing to venerate the gods"),
    NS("vandalism"),
    NS("abidingly uncouth comportment"),
    NS("adopting barbarian customs"),
    NS("speaking a forbidden tongue"),
    NS("harassment"),
    NS("forgery"),
    NS("bribery"),
    NS("forsaking our ancestors"),
    NS("mocking all that is good"),
    NS("stubborn foolishness"),
    NS("persistent idiocy"),
    NS("failure to exercise one's duty"),
    NS("disregard of honor"),
    NS("breaking the faith"),
    NS("touching the forbidden"),
    NS("seeking banned knowledge"),
    NS("slander"),
    NS("rejecting common sense"),
    NS("failing to appear for military service"),
    NS("hoarding food during famine"),
    NS("befouling the good reputation of our people"),
    NS("sowing discord among the populace"),
    NS("sleeping with unclean creatures"),
    NS("violating the chastity of the priesthood"),
    NS("marrying outside their caste"),
    NS("cheating at dice"),
    NS("gardening without a permit"),
    NS("stealing priceless art"),
    NS("aiding an adulterous princess"),
    NS("leading an unauthorised military campaign"),
    NS("claiming that the world is round"),
    NS("claiming that the world is not round"),
    NS("promoting belief in gravity")
}

local woe = {
    {
        male = NSC("male", "May his name be forgotten."),
        female = NSC("female", "May her name be forgotten."),
    },
    {
        male = NSC("male", "He is proscribed."),
        female = NSC("female", "She is proscribed."),
    },
    {
        male = NSC("male", "Never suffer him to return."),
        female = NSC("female", "Never suffer her to return."),
    },
    {
        male = NSC("male", "May the gods have mercy upon him."),
        female = NSC("female", "May the gods have mercy upon her."),
    },
    {
        male = NSC("male", "Let none come to his aid."),
        female = NSC("female", "Let none come to her aid."),
    },
    {
        male = NSC("male", "May his weeping never cease."),
        female = NSC("female", "May her weeping never cease."),
    },
    {
        male = NSC("male", "His life is forfeit."),
        female = NSC("female", "Her life is forfeit."),
    },
    {
        male = NSC("male", "It shall be as if he were never born."),
        female = NSC("female", "It shall be as if she were never born."),
    },
    {
        male = NSC("male", "May his end be swift."),
        female = NSC("female", "May her end be swift."),
    },
    {
        male = NSC("male", "May fortune forgive him."),
        female = NSC("female", "May fortune forgive her."),
    },
    {
        male = NSC("male", "He shall live so long as he deserves."),
        female = NSC("female", "She shall live so long as she deserves."),
    },
    {
        male = NSC("male", "Let the beasts do with him as they wish."),
        female = NSC("female", "Let the beasts do with her as they wish."),
    },
    {
        male = NSC("male", "This is justice."),
        female = NSC("female", "This is justice."),
    },
    {
        male = NSC("male", "Let none dispute it."),
        female = NSC("female", "Let none dispute it."),
    },
    {
        male = NSC("male", "May he wander fruitlessly."),
        female = NSC("female", "May she wander fruitlessly."),
    },
    {
        male = NSC("male", "May his bones bleach in the sun."),
        female = NSC("female", "May her bones bleach in the sun."),
    },
    {
        male = NSC("male", "May the worms feast on his flesh."),
        female = NSC("female", "May the worms feast on her flesh."),
    },
    {
        male = NSC("male", "May his suffering appease the gods."),
        female = NSC("female", "May her suffering appease the gods."),
    },
    {
        male = NSC("male", "Let his struggling be without end."),
        female = NSC("female", "Let her struggling be without end."),
    },
    {
        male = NSC("male", "Let fate decide his destiny."),
        female = NSC("female", "Let fate decide her destiny."),
    },
    {
        male = NSC("male" ,
            "May the land have pity and bury his disgraceful remains."),
        female = NSC("female",
            "May the land have pity and bury her disgraceful remains."),
    },
    {
        male = NSC("male","Thus we declare."),
        female = NSC("female", "Thus we declare."),
    },
    {
        male = NSC("male", "For we are merciful."),
        female = NSC("female", "For we are merciful."),
    },
    {
        male = NSC("male", "Let this be our kindness to him."),
        female = NSC("female", "Let this be our kindness to her."),
    },
    {
        male = NSC("male", "Begone, evildoer."),
        female = NSC("female", "Begone, evildoer."),
    },
    {
        male = NSC("male", "Thus do we cleanse ourselves."),
        female = NSC("female", "Thus do we cleanse ourselves."),
    },
    {
        male = NSC("male", "We wash our hands of him."),
        female = NSC("female", "We wash our hands of her."),
    },
    -- Perhaps a reference to Pontius Pilate
    {
        male = NSC("male", "Fortune shall be his final judge."),
        female = NSC("female", "Fortune shall be her final judge."),
    },
    {
        male = NSC("male", "He is disowned."),
        female = NSC("female", "She is disowned."),
    },
    {
        male = NSC("male", "We never knew him."),
        female = NSC("female", "We never knew her."),
    },
    {
        male = NSC("male", "He is cut off."),
        female = NSC("female", "She is cut off."),
    },
    {
        male = NSC("male", "Let him live with the beasts."),
        female = NSC("female", "Let her live with the beasts."),
    },
    {
        male = NSC("male", "Let the barbarians and wild folk have him."),
        female = NSC("female", "Let the barbarians and wild folk have her."),
    },
    {
        male = NSC("male", "He is not fit for civilised lands."),
        female = NSC("female", "She is not fit for civilised lands."),
    },
    {
        male = NSC("male", "Thus we ensure our security."),
        female = NSC("female", "Thus we ensure our security."),
    },
    -- Perhaps a reference to Sheev Palpatine
    {
        male = NSC("male", "Only the righteous belong among us."),
        female = NSC("female", "Only the righteous belong among us."),
    },
    {
        male = NSC("male", "May he toil in vain."),
        female = NSC("female", "May she toil in vain."),
    },
    {
        male = NSC("male", "So it is written. So it is done."),
        female = NSC("female", "So it is written. So it is done."),
    },
    -- Now a reference to Cecil B. DeMille
    {
        male = NSC("male", "Even the dogs despise him."),
        female = NSC("female", "Even the dogs despise her."),
    },
    {
        male = NSC("male", "We break no bread with traitors."),
        female = NSC("female", "We break no bread with traitors."),
    },
    {
        male = NSC("male", "Let this be his journey to cleanse himself."),
        female = NSC("female", "Let this be her journey to cleanse herself."),
    },
}

-- Various corruptions of "Ozymandias"
local exile = {
    NS("Ochymadion"),
    NS("Aseymedius"),
    NS("Eshenadios"),
    NS("Uzymandeos"),
    NS("Isemendion"),
    NS("Zymenios"),
    NS("Hocheemundis"),
    NS("Otemanediate"),
    NS("Oisemondas"),
    NS("Wazymdis"),
    NS("Wazhmindas"),
    NS("Okaemanadia"),
    NS("Caemandior"),
    NS("Oshaemediash"),
    NS("Otzakantas"),
    NS("Archanatus")
}
-- What happened here? Lost to memory.
local mythic_terror = {
    NS("Great Calamity"),
    NS("Collapse"),
    NS("Unending Curse"),
    NS("Ancient Curse"),
    NS("Manifested Curses"),
    NS("Curse"),
    NS("Catastrophe"),
    NS("Great Dying"),
    NS("Mythic Terror"),
    NS("Cold Night"),
    NS("Night"),
    NS("Darkness"),
    NS("Shadows"),
    NS("Woeful Shades"),
    NS("Scourge"),
    NS("Plague"),
    NS("Eternal Plague"),
    NS("Sleeping Evil"),
    NS("Fiery Breath"),
    NS("Great Burning"),
    NS("Great Bleeding"),
    NS("Baneful Blights"),
    NS("Blight"),
    NS("Ceaseless Withering"),
    NS("Ancient Exodus"),
    NS("Fearful Horror"),
    NS("Evil Spirits"),
    NS("Ghosts"),
    NS("Haunting"),
    NS("Wrathful Spirits"),
    NS("Grim Fate"),
    NS("Rumbling Earth"),
    NS("Scorched Wastes"),
    NS("Burning Rock"),
    NS("Smoldering Soil"),
    NS("Great Folly"),
    NS("Old Tales"),
    NS("Evil Wind"),
    NS("Bitter Waters"),
    NS("Everlasting Tempest"),
    NS("Howling Dust"),
    NS("Hateful Sky"),
    NS("Great Confusion"),
    NS("Twisted Existence"),
    NS("Twisted"),
    NS("Warped"),
    NS("Lost")
}

local function get_string(meta, stringname)
    --Luanti's get_string returns non-nil for an empty string
    local get = meta:get_string(stringname)
    if get == "" then
        return nil
    else
        return get
    end
end

local generate_text = function(player, freshspawn)
    local letter_text

    local meta = player:get_meta()
    local your_name   = meta:get_string("char_name")
    local gend        = player_api.get_gender(player)
    local judge       = judger[random(#judger)]
    local origin_name = lore.generate_name(4)
    local polity_name = lore.generate_name(5)
    local cr1         = crime1[random(#crime1)]
    local cr2         = crime2[random(#crime2)]
    local your_woe    = SC(gend, woe[random(#woe)][gend])
    local exile_land  = exile[random(#exile)]
    local terror      = mythic_terror[random(#mythic_terror)]
    if freshspawn then
        meta:set_string("ex_judger", judge)
        meta:set_string("ex_origin", origin_name)
        meta:set_string("ex_polity", polity_name)
        meta:set_string("ex_crime1", cr1)
        meta:set_string("ex_crime2", cr2)
        meta:set_string("ex_woe", your_woe)
        meta:set_string("ex_land", exile_land)
        meta:set_string("ex_terror", terror)
    else
        judge       = get_string(meta, "ex_judger") or judge
        origin_name = get_string(meta, "ex_origin") or origin_name
        polity_name = get_string(meta, "ex_polity") or polity_name
        cr1         = get_string(meta, "ex_crime1") or cr1
        cr2         = get_string(meta, "ex_crime2") or cr2
        your_woe    = get_string(meta, "ex_woe") or your_woe
        exile_land  = get_string(meta, "ex_land") or exile_land
        terror      = get_string(meta, "ex_terror") or terror
    end

    --
    letter_text = "<center><b>"..
        -- TR:
        -- @1 is "of a person" like "of the Queen" or "of the King"
        -- @2 is the country's name, random generated name
        S("By decree of the @1 of @2:", S(judge), polity_name) .. " \n\n" ..
        -- TR:
        -- @1 is player's name
        -- @2 is my origin name, random generated name
        S(" @1 of @2", your_name, origin_name) .. "\n\n"
    if gend == "male" then
        letter_text = letter_text ..
            -- TR: male version of the text
            -- @1 is a crime, ex: "treason"
            -- @2 is a second crime, ex: leading the youth astray"
            -- @3 is exile land's name, ex: "Ochymadion"
              S(
              " is hereby sentenced to exile for the crimes of \n\n"..
              " @1 \n\n and \n\n @2 \n\n\n"..
              " He is hereby banished to the land of @3 \n\n",
              S(cr1), S(cr2), S(exile_land))
      else --shoulde be "female"
          letter_text = letter_text ..
              -- TR: female version of the text
              -- @1 is a crime, ex: "treason"
              -- @2 is a second crime, ex: leading the youth astray"
              -- @3 is exile land's name, ex: "Ochymadion"
                S(
                " is hereby sentenced to exile for the crimes of \n\n"..
                " @1 \n\n and \n\n @2 \n\n\n"..
                " She is hereby banished to the land of @3 \n\n",
                S(cr1), S(cr2), S(exile_land))
      end
      letter_text = letter_text
            -- TR: @1 is what happend here, ex: "Great Calamity"
            -- previous text is: "X is hereby banished to the land of Y"
            ..  S(" The land of the @1 \n\n", S(terror))
            .. "<i>".. your_woe

    return letter_text
end

--------------------------------------------
local function get_formspec(meta, letter_text)

    local formspec = {
        "size[9,11]",
        "hypertext[0.75,1;8,10.6;;"..core.formspec_escape(letter_text) .."]",
        "button_exit[8.2,10.6;0.8,0.5;exit_form;X]",
        "background[0,0;18,11;lore_exile_letter_bg.png;true]"}
    local pname = meta:get_string("creator")
    if pname then
        formspec[1] = formspec[1].."hypertext[0.5,10.5;8,1;;"..
            "<style color=#000><i>"..pname.."]"
    end
    return table.concat(formspec, "")
end

local function setup_letter(player, imeta)
    if not imeta then
        core.log("error",
                 "Tried to set up a letter with invalid item metatable")
        return nil
    end
    local letter_text = imeta:get_string("lore:letter_text")
    if letter_text == "" then
        letter_text = generate_text(player)
        imeta:set_string("lore:letter_text", letter_text)
    end
    return letter_text
end

local function fix_creative_letter(stack, player)
    -- find the target
    local inv = player:get_inventory()
    local index = EXILE.find_itemstack(inv, stack, "main")
    if not index then return end -- Couldn't find it?

    local meta = stack:get_meta()
    meta:set_string("creator", player:get_player_name())
    setup_letter(player, meta)

    inv:set_stack("main", index, stack)
end
creative.register_on_take(fix_creative_letter, "lore:exile_letter")

-----------------------------------------------
local after_place = function(pos, placer, itemstack, _pt, nmeta, imeta)
    nmeta = nmeta or core.get_meta(pos)
    imeta = imeta or itemstack:get_meta()
    local letter_text = setup_letter(placer, imeta)
    local form = get_formspec(nmeta, letter_text )
    nmeta:set_string("formspec", form)
    nmeta:set_string("lore:letter_text", letter_text)
end

local on_secondary_use = function(itemstack, user, pointed_thing)
    if pointed_thing.type == "object" then return end -- canoe/airboat
    local meta = itemstack:get_meta()
    local letter_text = setup_letter(user, meta)
    local form = get_formspec(meta, letter_text)
    local pname = user:get_player_name()
    core.show_formspec(pname, "lore:exile_letter", form)
end

---------------------------------------------
--Placeable Node
core.register_node(
    "lore:exile_letter", {
        description = S("Sentence of Exile"),
        tiles = {"lore_exile_letter.png"},
        --inventory_image = {"lore_exile_letter_inv.png"},
        stack_max = 1,
        paramtype = "light",
        paramtype2 = "wallmounted",
        sunlight_propagates = true,
        walkable = false,
        drawtype = "nodebox",
        node_box = {
            type = "fixed",
            fixed = {-0.35, -0.5, -0.4, 0.35, -0.45, 0.4},
        },
        groups = {dig_immediate = 3, temp_pass = 1, flammable = 1},
        sounds = nodes_nature.node_sound_leaves_defaults(),
        after_place_node = after_place,
        on_secondary_use = on_secondary_use,
        preserve_metadata = function(_pos, _oldnode, oldmeta, drops, imeta)
            imeta = imeta or drops[1] and drops[1]:get_meta()
            imeta:from_table({
                    fields = { creator = oldmeta.creator,
                               ["lore:letter_text"] = oldmeta["lore:letter_text"] } })
        end,
})


function lore.give_letter(player)
        local letter = ItemStack("lore:exile_letter")
        local stack_meta = letter:get_meta()
        stack_meta:set_string("creator", player:get_player_name())
        stack_meta:set_string("lore:letter_text", generate_text(player, "new"))

        local inv = player:get_inventory()
        inv:add_item("main", letter)
end
--------------------------------------
core.register_on_newplayer(function(player)
        lore.give_letter(player)
end)

core.register_on_respawnplayer(function(player)
        local meta = player:get_meta()
        if meta:get("playtime_suspended") then return end
        lore.give_letter(player)
end)
