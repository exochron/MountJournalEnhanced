local _, ADDON = ...

-- in Forever no mount has a sourceType set. so generic filter doesn't work.
-- see: https://www.wowhead.com/forever/guide/collections/mounts-locations-appearances

ADDON.DB.Source.Reputation[1286011] = true; -- Swift Empyrean Galestrider
ADDON.DB.Source.Reputation[1286022] = true; -- Swift Stormy Galestrider
ADDON.DB.Source.Reputation[1286024] = true; -- Empyrean Galestrider
ADDON.DB.Source.Reputation[1286026] = true; -- Stormy Galestrider
ADDON.DB.Source.Reputation[1294897] = true; -- Striped Dawnsaber
ADDON.DB.Source.Reputation[1295387] = true; -- Ochre Skeletal Warhorse
ADDON.DB.Source.Reputation[1295678] = true; -- Umber Galestrider
ADDON.DB.Source.Reputation[1295683] = true; -- Swift Umber Galestrider
ADDON.DB.Source.Reputation[1298450] = true; -- White Kodo
ADDON.DB.Source.Reputation[1298496] = true; -- Black Skeletal Horse
ADDON.DB.Source.Reputation[1301636] = true; -- Pack Kodo
ADDON.DB.Source.Reputation[1303075] = true; -- Lavender Kodo
ADDON.DB.Source.Reputation[1309271] = true; -- Shadowsong Prowler

ADDON.DB.Source.Instance[24242] = true; -- Swift Razzashi Raptor
ADDON.DB.Source.Instance[24252] = true; -- Swift Zulian Tiger (maybe not available)
ADDON.DB.Source.Instance[1309381] = true; -- Mossmane Groverunner

ADDON.DB.Source.Class[1279399] = true; -- Summon Warhorse
ADDON.DB.Source.Class[1296534] = true; -- Summon Forsaken Charger

ADDON.DB.Source.Shop[1309208] = true; -- Cerulean Prideclaw
ADDON.DB.Source.Shop[1309405] = true; -- Veteran Adventurer's Loyal Companion

ADDON.DB.Source.Legacy = {}
ADDON.DB.Source.Legacy[1302661] = true; -- Spectral Bear (Legacy System)

-- see: https://www.wowhead.com/forever/items/miscellaneous/mounts?filter=181;1;0
-- https://www.wowhead.com/forever/npc=263326/madam-swyndle#comments
ADDON.DB.Source["Black Market"] = {
    [17481] = true, -- Rivendare's Deathcharger
    [30174] = true, -- Riding Turtle
}

-- see: https://www.wowhead.com/forever/items/miscellaneous/mounts?filter=86;11;0
ADDON.DB.Source["Profession"] = {}

-- Pre 1.4 mounts are not yet available
ADDON.DB.Ignored[42] = true; -- White Mechanostrider Mod A
ADDON.DB.Ignored[45] = true; -- Nightsaber
ADDON.DB.Ignored[46] = true; -- Frostsaber
ADDON.DB.Ignored[50] = true; -- Red Wolf
ADDON.DB.Ignored[51] = true; -- Arctic Wolf
ADDON.DB.Ignored[52] = true; -- Palomino Bridle
ADDON.DB.Ignored[53] = true; -- White Stallion
ADDON.DB.Ignored[54] = true; -- Mottled Red Raptor
ADDON.DB.Ignored[56] = true; -- Ivory Raptor
ADDON.DB.Ignored[62] = true; -- Icy Blue Mechanostrider Mod A
ADDON.DB.Ignored[63] = true; -- Frost Ram
ADDON.DB.Ignored[64] = true; -- Black Ram
ADDON.DB.Ignored[73] = true; -- Green Kodo
ADDON.DB.Ignored[74] = true; -- Teal Kodo

-- free some space
ADDON.DB.Recent = {}
ADDON.DB.Type = {}
ADDON.DB.Expansion = {}