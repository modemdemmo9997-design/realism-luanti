----------------------------------------------------------
--BIO GEN
--[[
    Biography.

    Who is the character for this life?
    Displayed on Char_tab.'

    Gives sense of character.

    Each life is a chance to behave different, try new strategies, methods, modes of being.
    The traits suggested are a primer to do things different than your normal patterns.

    "[Outgoing] and [diligent],
    [Bob] had lived a [miserable] life,
    until one day [he][picked a fight with the wrong people].... "
]]

local random = math.random
local S = lore.S
local SC = EXILE.SC
local NS = function(s) return s end
local NSC = function(_c, s) return s end
----------------------------------------------------------

-- Big Five
-- (Try to make sure these are different from virtues!)
local personality = {
    -- openness
    {
        male = NSC("male","Conventional"),
        female = NSC("female","Conventional")
    },
    {
        male = NSC("male","Unconventional"),
        female = NSC("female","Unconventional")
    },
    {
        male = NSC("male","Practical"),
        female = NSC("female","Practical")
    },
    {
        male = NSC("male","Imaginative"),
        female = NSC("female","Imaginative")
    },
    {
        male = NSC("male","Unadventurous"),
        female = NSC("female","Unadventurous")
    },
    {
        male = NSC("male","Adventurous"),
        female = NSC("female","Adventurous")
    },
    {
        male = NSC("male","Traditional"),
        female = NSC("female","Traditional")
    },
    {
        male = NSC("male","Rebellious"),
        female = NSC("female","Rebellious")
    },
    -- conscientiousness
    {
        male = NSC("male","Organized"),
        female = NSC("female","Organized")
    },
    {
        male = NSC("male","Disorganized"),
        female = NSC("female","Disorganized")
    },
    {
        male = NSC("male","Goal-driven"),
        female = NSC("female","Goal-driven")
    },
    {
        male = NSC("male","Impulsive"),
        female = NSC("female","Impulsive")
    },
    {
        male = NSC("male","Dutiful"),
        female = NSC("female","Dutiful")
    },
    {
        male = NSC("male","Careless"),
        female = NSC("female","Careless")
    },
    {
        male = NSC("male","Precise"),
        female = NSC("female","Precise")
    },
    {
        male = NSC("male","Slapdash"),
        female = NSC("female","Slapdash")
    },
    -- extroversion
    {
        male = NSC("male","Shy"),
        female = NSC("female","Shy")
    },
    {
        male = NSC("male","Gregarious"),
        female = NSC("female","Gregarious")
    },
    {
        male = NSC("male","Quiet"),
        female = NSC("female","Quiet")
    },
    {
        male = NSC("male","Outgoing"),
        female = NSC("female","Outgoing")
    },
    {
        male = NSC("male","Withdrawn"),
        female = NSC("female","Withdrawn")
    },
    {
        male = NSC("male","Sociable"),
        female = NSC("female","Sociable")
    },
    {
        male = NSC("male","Reserved"),
        female = NSC("female","Reserved")
    },
    {
        male = NSC("male","Expressive"),
        female = NSC("female","Expressive")
    },
    -- agreeableness
    {
        male = NSC("male","Pleasant"),
        female = NSC("female","Pleasant")
    },
    {
        male = NSC("male","Argumentative"),
        female = NSC("female","Argumentative")
    },
    {
        male = NSC("male","Good-natured"),
        female = NSC("female","Good-natured")
    },
    {
        male = NSC("male","Critical"),
        female = NSC("female","Critical")
    },
    {
        male = NSC("male","Soft-hearted"),
        female = NSC("female","Soft-hearted")
    },
    {
        male = NSC("male","Suspicious"),
        female = NSC("female","Suspicious")
    },
    {
        male = NSC("male","Conventional"),
        female = NSC("female","Conventional")
    },
    {
        male = NSC("male","Gullible"),
        female = NSC("female","Gullible")
    },
    {
        male = NSC("male","Cynical"),
        female = NSC("female","Cynical")
    },
    -- neuroticism
    {
        male = NSC("male","Calm"),
        female = NSC("female","Calm")
    },
    {
        male = NSC("male","Neurotic"),
        female = NSC("female","Neurotic")
    },
    {
        male = NSC("male","Steady"),
        female = NSC("female","Steady")
    },
    {
        male = NSC("male","Unstable"),
        female = NSC("female","Unstable")
    },
    {
        male = NSC("male","Self-satisfied"),
        female = NSC("female","Self-satisfied")
    },
    {
        male = NSC("male","Moody"),
        female = NSC("female","Moody")
    },
    {
        male = NSC("male","Complacent"),
        female = NSC("female","Complacent")
    },
    {
        male = NSC("male","Paranoid"),
        female = NSC("female","Paranoid")
    }
}
-- Miscellaneous Virtues
local virtue = {
    {
        male = NSC("male", "courageous"),
        female = NSC("female", "courageous"),
    },
    {
        male = NSC("male", "temperate"),
        female = NSC("female", "temperate"),
    },
    {
        male = NSC("male", "charitable"),
        female = NSC("female", "charitable"),
    },
    {
        male = NSC("male", "extravagant"),
        female = NSC("female", "extravagant"),
    },
    {
        male = NSC("male", "magnanimous"),
        female = NSC("female", "magnanimous"),
    },
    {
        male = NSC("male", "patient"),
        female = NSC("female", "patient"),
    },
    {
        male = NSC("male", "honest"),
        female = NSC("female", "honest"),
    },
    {
        male = NSC("male", "witty"),
        female = NSC("female", "witty"),
    },
    {
        male = NSC("male", "friendly"),
        female = NSC("female", "friendly"),
    },
    {
        male = NSC("male", "modest"),
        female = NSC("female", "modest"),
    },
    {
        male = NSC("male", "just"),
        female = NSC("female", "just"),
    },
    {
        male = NSC("male", "ambitious"),
        female = NSC("female", "ambitious"),
    },
    {
        male = NSC("male", "assertive"),
        female = NSC("female", "assertive"),
    },
    {
        male = NSC("male", "benevolent"),
        female = NSC("female", "benevolent"),
    },
    {
        male = NSC("male", "brave"),
        female = NSC("female", "brave"),
    },
    {
        male = NSC("male", "caring"),
        female = NSC("female", "caring"),
    },
    {
        male = NSC("male", "chaste"),
        female = NSC("female", "chaste"),
    },
    {
        male = NSC("male", "cautious"),
        female = NSC("female", "cautious"),
    },
    {
        male = NSC("male", "fastidious"),
        female = NSC("female", "fastidious"),
    },
    {
        male = NSC("male", "committed"),
        female = NSC("female", "committed"),
    },
    {
        male = NSC("male", "compassionate"),
        female = NSC("female", "compassionate"),
    },
    {
        male = NSC("male", "confident"),
        female = NSC("female", "confident"),
    },
    {
        male = NSC("male", "considerate"),
        female = NSC("female", "considerate"),
    },
    {
        male = NSC("male", "contented"),
        female = NSC("female", "contented"),
    },
    {
        male = NSC("male", "cooperative"),
        female = NSC("female", "cooperative"),
    },
    {
        male = NSC("male", "courteous"),
        female = NSC("female", "courteous"),
    },
    {
        male = NSC("male", "creative"),
        female = NSC("female", "creative"),
    },
    {
        male = NSC("male", "curious"),
        female = NSC("female", "curious"),
    },
    {
        male = NSC("male", "defiant"),
        female = NSC("female", "defiant"),
    },
    {
        male = NSC("male", "dependable"),
        female = NSC("female", "dependable"),
    },
    {
        male = NSC("male", "determined"),
        female = NSC("female", "determined"),
    },
    {
        male = NSC("male", "devoted"),
        female = NSC("female", "devoted"),
    },
    {
        male = NSC("male", "diligent"),
        female = NSC("female", "diligent"),
    },
    {
        male = NSC("male", "discerning"),
        female = NSC("female", "discerning"),
    },
    {
        male = NSC("male", "discrete"),
        female = NSC("female", "discrete"),
    },
    {
        male = NSC("male", "disciplined"),
        female = NSC("female", "disciplined"),
    },
    {
        male = NSC("male", "eloquent"),
        female = NSC("female", "eloquent"),
    },
    {
        male = NSC("male", "empathic"),
        female = NSC("female", "empathic"),
    },
    {
        male = NSC("male", "enthusiastic"),
        female = NSC("female", "enthusiastic"),
    },
    {
        male = NSC("male", "faithful"),
        female = NSC("female", "faithful"),
    },
    {
        male = NSC("male", "flexible"),
        female = NSC("female", "flexible"),
    },
    {
        male = NSC("male", "focused"),
        female = NSC("female", "focused"),
    },
    {
        male = NSC("male", "tolerant"),
        female = NSC("female", "tolerant"),
    },
    {
        male = NSC("male", "forgiving"),
        female = NSC("female", "forgiving"),
    },
    {
        male = NSC("male", "strong"),
        female = NSC("female", "strong"),
    },
    {
        male = NSC("male", "frugal"),
        female = NSC("female", "frugal"),
    },
    {
        male = NSC("male", "gentle"),
        female = NSC("female", "gentle"),
    },
    {
        male = NSC("male", "graceful"),
        female = NSC("female", "graceful"),
    },
    {
        male = NSC("male", "grateful"),
        female = NSC("female", "grateful"),
    },
    {
        male = NSC("male", "helpful"),
        female = NSC("female", "helpful"),
    },
    {
        male = NSC("male", "honorable"),
        female = NSC("female", "honorable"),
    },
    {
        male = NSC("male", "hopeful"),
        female = NSC("female", "hopeful"),
    },
    {
        male = NSC("male", "humble"),
        female = NSC("female", "humble"),
    },
    {
        male = NSC("male", "comical"),
        female = NSC("female", "comical"),
    },
    {
        male = NSC("male", "idealistic"),
        female = NSC("female", "idealistic"),
    },
    {
        male = NSC("male", "virtuous"),
        female = NSC("female", "virtuous"),
    },
    {
        male = NSC("male", "impartial"),
        female = NSC("female", "impartial"),
    },
    {
        male = NSC("male", "industrious"),
        female = NSC("female", "industrious"),
    },
    {
        male = NSC("male", "innocent"),
        female = NSC("female", "innocent"),
    },
    {
        male = NSC("male", "joyful"),
        female = NSC("female", "joyful"),
    },
    {
        male = NSC("male", "kind"),
        female = NSC("female", "kind"),
    },
    {
        male = NSC("male", "knowledgeable"),
        female = NSC("female", "knowledgeable"),
    },
    {
        male = NSC("male", "loving"),
        female = NSC("female", "loving"),
    },
    {
        male = NSC("male", "loyal"),
        female = NSC("female", "loyal"),
    },
    {
        male = NSC("male", "noble"),
        female = NSC("female", "noble"),
    },
    {
        male = NSC("male", "dignified"),
        female = NSC("female", "dignified"),
    },
    {
        male = NSC("male", "merciful"),
        female = NSC("female", "merciful"),
    },
    {
        male = NSC("male", "moderate"),
        female = NSC("female", "moderate"),
    },
    {
        male = NSC("male", "peaceful"),
        female = NSC("female", "peaceful"),
    },
    {
        male = NSC("male", "persistent"),
        female = NSC("female", "persistent"),
    },
    {
        male = NSC("male", "prudent"),
        female = NSC("female", "prudent"),
    },
    {
        male = NSC("male", "purposeful"),
        female = NSC("female", "purposeful"),
    },
    {
        male = NSC("male", "reliable"),
        female = NSC("female", "reliable"),
    },
    {
        male = NSC("male", "resolute"),
        female = NSC("female", "resolute"),
    },
    {
        male = NSC("male", "resourceful"),
        female = NSC("female", "resourceful"),
    },
    {
        male = NSC("male", "respectful"),
        female = NSC("female", "respectful"),
    },
    {
        male = NSC("male", "responsible"),
        female = NSC("female", "responsible"),
    },
    {
        male = NSC("male", "reverent"),
        female = NSC("female", "reverent"),
    },
    {
        male = NSC("male", "righteous"),
        female = NSC("female", "righteous"),
    },
    {
        male = NSC("male", "selfless"),
        female = NSC("female", "selfless"),
    },
    {
        male = NSC("male", "sensitive"),
        female = NSC("female", "sensitive"),
    },
    {
        male = NSC("male", "contemplative"),
        female = NSC("female", "contemplative"),
    },
    {
        male = NSC("male", "sincere"),
        female = NSC("female", "sincere"),
    },
    {
        male = NSC("male", "sober"),
        female = NSC("female", "sober"),
    },
    {
        male = NSC("male", "spontaneous"),
        female = NSC("female", "spontaneous"),
    },
    {
        male = NSC("male", "steadfast"),
        female = NSC("female", "steadfast"),
    },
    {
        male = NSC("male", "tactful"),
        female = NSC("female", "tactful"),
    },
    {
        male = NSC("male", "thrifty"),
        female = NSC("female", "thrifty"),
    },
    {
        male = NSC("male", "tough"),
        female = NSC("female", "tough"),
    },
    {
        male = NSC("male", "tranquil"),
        female = NSC("female", "tranquil"),
    },
    {
        male = NSC("male", "trusting"),
        female = NSC("female", "trusting"),
    },
    {
        male = NSC("male", "trustworthy"),
        female = NSC("female", "trustworthy"),
    },
    {
        male = NSC("male", "understanding"),
        female = NSC("female", "understanding"),
    },
    {
        male = NSC("male", "vigorous"),
        female = NSC("female", "vigorous"),
    },
    {
        male = NSC("male", "wise"),
        female = NSC("female", "wise"),
    },
    {
        male = NSC("male", "zealous"),
        female = NSC("female", "zealous"),
    },
}
-- State of former life:
-- (Ought to contrast with the world of Exile.)
local life = {
    -- Favorable
    NS("a good"),
    NS("a happy"),
    NS("a pleasant"),
    NS("an enjoyable"),
    -- Drab
    NS("a boring"),
    NS("an uneventful"),
    NS("a mediocre"),
    NS("a dull"),
    NS("a humdrum"),
    -- Easy
    NS("a comfortable"),
    NS("a satisfied"),
    NS("a soft"),
    NS("an easy"),
    -- Nominal
    NS("a normal"),
    NS("an average"),
    NS("an unremarkable"),
    -- Diminutive
    NS("a restricted"),
    NS("a narrow-horizoned"),
    NS("a homely"),
    NS("a constricted"),
    -- Grievous
    NS("a frustrated"),
    NS("an empty"),
    NS("an unfulfilling"),
    NS("a sorrowful"),
    NS("a mournful"),
    NS("a long-suffering"),
    -- Toiling
    NS("an overburdened"),
    NS("a hardworking"),
    NS("a slave-like"),
    -- Social
    NS("a family centred"),
    NS("a communal"),
    NS("a self-centred"),
    NS("a selfless"),
    NS("a solitary"),
    NS("a low-born"),
    NS("an aristocratic"),
    -- Moral
    NS("a well respected"),
    NS("an upstanding"),
    NS("a patriotic"),
    NS("an honorable"),
    -- Wasted
    NS("a dissipated"),
    NS("a dissolute"),
    NS("a slothful"),
    NS("an indulgent"),
    NS("a misspent"),
    -- Aberrant
    NS("an eccentric"),
    NS("an oddball"),
    NS("a strange")
}
-- What went wrong:
local woe = {
    -- Bad Business
    { male = NS("until one day he made a bad bargain"),
    female = NS("until one day she made a bad bargain")},
    { male = NS("until one day he made a deal with the wrong people"),
    female = NS("until one day she made a deal with the wrong people")},
    { male = NS("until one day he sold out and got swindled"),
    female = NS("until one day she sold out and got swindled")},
    { male = NS("until one day he was made an offer too good to be true"),
    female = NS("until one day she was made an offer too good to be true")},
    { male = NS("until one day he saw a fantastic opportunity"),
    female = NS("until one day she saw a fantastic opportunity")},
    { male = NS("until one day he took a gamble"),
    female = NS("until one day she took a gamble")},
    { male = NS("until one day he found a new way to make a living"),
    female = NS("until one day she found a new way to make a living")},
    -- Emotion
    { male = NS("until one day he lost all hope"),
    female = NS("until one day she lost all hope")},
    { male = NS("until one day he fell into despair"),
    female = NS("until one day she fell into despair")},
    { male = NS("until one day he discovered a great passion"),
    female = NS("until one day she discovered a great passion")},
    { male = NS("until one day he found a source of great joy"),
    female = NS("until one day she found a source of great joy")},
    { male = NS("until one day he was provoked to anger"),
    female = NS("until one day she was provoked to anger")},
    { male = NS("until one day he lashed out"),
    female = NS("until one day she lashed out")},
    { male = NS("until one day he snapped"),
    female = NS("until one day she snapped")},
    { male = NS("until one day he couldn't take it anymore"),
    female = NS("until one day she couldn't take it anymore")},
    { male = NS("until one day he decided love was dead"),
    female = NS("until one day she decided love was dead")},
    { male = NS("until one day he felt like the world didn't care"),
    female = NS("until one day she felt like the world didn't care")},
    { male = NS("until one day he was disgusted by life"),
    female = NS("until one day she was disgusted by life")},
    { male = NS("until one day he became obsessed"),
    female = NS("until one day she became obsessed")},
    -- Fight the Power
    { male = NS("until one day he stood up for the truth"),
    female = NS("until one day she stood up for the truth")},
    { male = NS("until one day he spoke truth to power"),
    female = NS("until one day she spoke truth to power")},
    { male = NS("until one day he took a stand"),
    female = NS("until one day she took a stand")},
    { male = NS("until one day he picked a fight with the wrong people"),
    female = NS("until one day she picked a fight with the wrong people")},
    { male = NS("until one day he raged against the machine"),
    female = NS("until one day she raged against the machine")},
    { male = NS("until one day he fought for justice"),
    female = NS("until one day she fought for justice")},
    { male = NS("until one day he put everything toward the cause"),
    female = NS("until one day she put everything toward the cause")},
    { male = NS("until one day he rose up against the oppressor"),
    female = NS("until one day she rose up against the oppressor")},
    -- Wrong Type of Person/Corruption
    { male = NS("until one day he was persecuted by the intolerant"),
    female = NS("until one day she was persecuted by the intolerant")},
    { male = NS("until one day he refused to conform"),
    female = NS("until one day she refused to conform")},
    { male = NS("until one day he refused to hide anymore"),
    female = NS("until one day she refused to hide anymore")},
    { male = NS("until one day he chose to live differently"),
    female = NS("until one day she chose to live differently")},
    { male = NS("until one day he saw things others did not see"),
    female = NS("until one day she saw things others did not see")},
    -- Life Change
    { male = NS("until one day he decided not live that way anymore"),
    female = NS("until one day she decided not live that way anymore")},
    { male = NS("until one day he thought life needed shaking up"),
    female = NS("until one day she thought life needed shaking up")},
    { male = NS("until one day he made a few minor changes"),
    female = NS("until one day she made a few minor changes")},
    { male = NS("until one day he had an epiphany"),
    female = NS("until one day she had an epiphany")},
    { male = NS("until one day he took up a new hobby"),
    female = NS("until one day she took up a new hobby")},
    -- Crime
    { male = NS("until one day he got in too deep"),
    female = NS("until one day she got in too deep")},
    { male = NS("until one day he chose the wrong path"),
    female = NS("until one day she chose the wrong path")},
    { male = NS("until one day he thought no one would notice"),
    female = NS("until one day she thought no one would notice")},
    { male = NS("until one day he got caught"),
    female = NS("until one day she got caught")},
    { male = NS("until one day he got snitched on"),
    female = NS("until one day she got snitched on")},
    { male = NS("until one day he bungled a sure thing"),
    female = NS("until one day she bungled a sure thing")},
    -- Poverty
    { male = NS("until one day he fell on hard times"),
    female = NS("until one day she fell on hard times")},
    { male = NS("until one day he did what needed to be done"),
    female = NS("until one day she did what needed to be done")},
    { male = NS("until one day he did what it took to feed the family"),
    female = NS("until one day she did what it took to feed the family")},
    -- Politics
    { male = NS("until one day he picked the losing side"),
    female = NS("until one day she picked the losing side")},
    { male = NS("until one day he took a chance to grab power"),
    female = NS("until one day she took a chance to grab power")},
    { male = NS("until one day he ended up on the wrong side of history"),
    female = NS("until one day she ended up on the wrong side of history")},
    { male = NS("until one day he offended a powerful man"),
    female = NS("until one day she offended a powerful man")},
    { male = NS("until one day he offended a powerful woman"),
    female = NS("until one day she offended a powerful woman")},
    { male = NS("until one day he provoked the jealousy a rival"),
    female = NS("until one day she provoked the jealousy a rival")},
    -- Random Acts
    { male = NS("until one day he was just passing by, when"),
    female = NS("until one day she was just passing by, when")},
    { male = NS("until one day he had an accident"),
    female = NS("until one day she had an accident")},
    { male = NS("until one day he was mistaken for someone else"),
    female = NS("until one day she was mistaken for someone else")},
    { male = NS("until one day he was imprisoned on false charges"),
    female = NS("until one day she was imprisoned on false charges")},
    { male = NS("until one day he got caught up in someone else's mess"),
    female = NS("until one day she got caught up in someone else's mess")},
    { male = NS("until one day he witnessed what was supposed to be a secret"),
    female = NS("until one day she witnessed what was supposed to be a secret")},
    -- One Stupid Mistake
    { male = NS("until one day he made one bad decision"),
    female = NS("until one day she made one bad decision")},
    { male = NS("until one day he said one wrong thing"),
    female = NS("until one day she said one wrong thing")},
    { male = NS("until one day he gave in to temptation"),
    female = NS("until one day she gave in to temptation")},
    { male = NS("until one day he had a momentary lapse of judgement"),
    female = NS("until one day she had a momentary lapse of judgement")},
    { male = NS("until one day he started something too big"),
    female = NS("until one day she started something too big")},
    { male = NS("until one day he lost control"),
    female = NS("until one day she lost control")},
    { male = NS("until one day he followed bad advice"),
    female = NS("until one day she followed bad advice")},
    { male = NS("until one day he had too much to drink"),
    female = NS("until one day she had too much to drink")},
    { male = NS("until one day he learned the truth too late"),
    female = NS("until one day she learned the truth too late")},
    { male = NS("until one day he committed a simple indiscretion"),
    female = NS("until one day she committed a simple indiscretion")},
    { male = NS("until one day he had a great idea"),
    female = NS("until one day she had a great idea")},
    { male = NS("until one day he misjudged the situation entirely"),
    female = NS("until one day she misjudged the situation entirely")},
    -- Romance/Family
    { male = NS("until one day he fell in love"),
    female = NS("until one day she fell in love")},
    { male = NS("until one day he had an affair"),
    female = NS("until one day she had an affair")},
    { male = NS("until one day he gave up everything for love"),
    female = NS("until one day she gave up everything for love")},
    { male = NS("until one day he had a son"),
    female = NS("until one day she had a son")},
    { male = NS("until one day he had a daughter"),
    female = NS("until one day she had a daughter")},
    { male = NS("until one day he discovered a long-lost relative"),
    female = NS("until one day she discovered a long-lost relative")},
    { male = NS("until one day he got mixed up in a love triangle"),
    female = NS("until one day she got mixed up in a love triangle")},
    -- Weird
    { male = NS("until one day he got involved with a travelling magician"),
    female = NS("until one day she got involved with a travelling magician")},
    { male = NS("until one day he met a man with two heads"),
    female = NS("until one day she met a man with two heads")},
    { male = NS("until one day he found a bird that could predict the future"),
    female = NS("until one day she found a bird that could predict the future")},
    { male = NS("until one day he ate some odd beans"),
    female = NS("until one day she ate some odd beans")},
    { male = NS("until one day he tried to learn the flute"),
    female = NS("until one day she tried to learn the flute")},
    { male = NS("until one day he was given a secret map"),
    female = NS("until one day she was given a secret map")},
    { male = NS("until one day he discovered a secret chamber"),
    female = NS("until one day she discovered a secret chamber")},
    { male = NS("until one day he saw a ghost"),
    female = NS("until one day she saw a ghost")},
    { male = NS("until one day he received a vision from the other side"),
    female = NS("until one day she received a vision from the other side")},
    { male = NS("until one day he had a dream that explained everything"),
    female = NS("until one day she had a dream that explained everything")},
    { male = NS("until one day he built a perpetual-motion machine"),
    female = NS("until one day she built a perpetual-motion machine")},
    { male = NS("until one day he learned the meaning of life"),
    female = NS("until one day she learned the meaning of life")}
}

lore.generate_bio = function(player)
    local text

    local meta = player:get_meta()
    local gend = player_api.get_gender(player)

    local persona   = personality[random(#personality)][gend]
    local virt      = virtue[random(#virtue)][gend]
    local your_name = meta:get_string("char_name")
    local lif       = life[random(#life)]
    local your_woe  = woe[random(#woe)][gend]

    text =
        -- "\n "..persona.." and "..virt..","..
        -- "\n "..your_name.." had lived "..lif.." life,"..
        -- "\n until one day "..gender[gend].." "..your_woe.."...."
        -- TR:
        -- @1 is an adjective (personality)
        -- @2 is a second adjective (personality)
        -- @3 is character's name
        -- @4 is an adjective related to life
        -- @5 is "until one day" + sentence.
        -- Ex:
        --      Gregarious and idealistic,
        --      Frark had lived an uneventful life,
        --      until one day she saw a fantastic opportunity....
        S("\n @1 and @2,"..
          "\n @3 had lived @4 life,"..
          "\n @5....",
          SC(gend, persona), SC(gend, virt), your_name, S(lif), S(your_woe))
    meta:set_string("bio", text)
    return text
end
