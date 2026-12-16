local _, ns = ...

ns.categories = {
    { "herbs", "Herbs", true, "Gathering & objects" },
    { "ore", "Mining veins", true, "Gathering & objects" },
    { "questObject", "Quest collectibles", false, "Gathering & objects" },
    { "mailbox", "Mailboxes", false, "Gathering & objects" },
    { "profession", "Profession trainers", false, "Trainers & travel" },
    { "class", "Class trainers", false, "Trainers & travel" },
    { "trainer", "Other trainers", false, "Trainers & travel" },
    { "flight", "Flight masters", false, "Trainers & travel" },
    { "stable", "Stable masters", false, "Trainers & travel" },
    { "innkeeper", "Innkeepers", false, "Trainers & travel" },
    { "vendor", "General vendors", false, "Vendors & repairs" },
    { "supplies", "Supplies vendors", false, "Vendors & repairs" },
    { "reagents", "Reagent vendors", false, "Vendors & repairs" },
    { "food", "Food & drink vendors", false, "Vendors & repairs" },
    { "smith", "Blacksmiths & Repairs", false, "Vendors & repairs" },
    { "bank", "Bankers", false, "Other services" },
    { "auction", "Auctioneers", false, "Other services" },
    { "battle", "Battlemasters", false, "Other services" },
    { "barber", "Barbers", false, "Other services" },
    { "transmog", "Transmogrifiers", false, "Other services" },
}

local objects = {
    [1618] = "herbs",
    [3724] = "herbs",
    [1617] = "herbs",
    [3725] = "herbs",
    [1619] = "herbs",
    [3726] = "herbs",
    [1620] = "herbs",
    [3727] = "herbs",
    [1621] = "herbs",
    [3729] = "herbs",
    [2045] = "herbs",
    [1622] = "herbs",
    [3730] = "herbs",
    [1623] = "herbs",
    [1628] = "herbs",
    [1624] = "herbs",
    [2041] = "herbs",
    [2042] = "herbs",
    [2046] = "herbs",
    [2043] = "herbs",
    [2044] = "herbs",
    [2866] = "herbs",
    [142140] = "herbs",
    [180165] = "herbs",
    [142141] = "herbs",
    [176642] = "herbs",
    [142142] = "herbs",
    [176636] = "herbs",
    [180164] = "herbs",
    [142143] = "herbs",
    [142144] = "herbs",
    [142145] = "herbs",
    [176637] = "herbs",
    [176583] = "herbs",
    [176638] = "herbs",
    [180167] = "herbs",
    [176584] = "herbs",
    [176639] = "herbs",
    [180168] = "herbs",
    [176586] = "herbs",
    [176640] = "herbs",
    [180166] = "herbs",
    [176587] = "herbs",
    [176641] = "herbs",
    [176588] = "herbs",
    [176589] = "herbs",
    [1731] = "ore",
    [2055] = "ore",
    [3763] = "ore",
    [1732] = "ore",
    [2054] = "ore",
    [3764] = "ore",
    [1610] = "ore",
    [1733] = "ore",
    [73940] = "ore",
    [2653] = "ore",
    [1735] = "ore",
    [19903] = "ore",
    [1734] = "ore",
    [150080] = "ore",
    [73941] = "ore",
    [2040] = "ore",
    [150079] = "ore",
    [176645] = "ore",
    [123310] = "ore",
    [2047] = "ore",
    [150081] = "ore",
    [123309] = "ore",
    [165658] = "ore",
    [324] = "ore",
    [150082] = "ore",
    [176643] = "ore",
    [123848] = "ore",
    [175404] = "ore",
    [177388] = "ore",
    [180215] = "ore",
    [181068] = "ore",
    [181069] = "ore",
}

local herbNames = {
    peacebloom=true, silverleaf=true, earthroot=true, mageroyal=true,
    briarthorn=true, stranglekelp=true, bruiseweed=true, ["wild steelbloom"]=true,
    ["grave moss"]=true, kingsblood=true, liferoot=true, fadeleaf=true, goldthorn=true,
    ["khadgar's whisker"]=true, wintersbite=true, firebloom=true, ["purple lotus"]=true,
    ["arthas' tears"]=true, sungrass=true, blindweed=true, ["ghost mushroom"]=true,
    gromsblood=true, ["golden sansam"]=true, dreamfoil=true, ["mountain silversage"]=true,
    plaguebloom=true, icecap=true, ["black lotus"]=true, marefoil=true, demonsage=true,
}
local professions = {
    "alchem", "blacksmith", "enchant", "engineer", "herbal", "leatherwork",
    "mining", "skinning", "tailor", "cooking", "fishing", "first aid", "jewelcraft",
}
local classes = {
    "warrior", "paladin", "hunter", "rogue", "priest", "shaman", "mage", "warlock", "druid",
}

function ns.read(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok and (not issecretvalue or not issecretvalue(value)) then return value end
end

local function has(text, words)
    for _, word in ipairs(words) do
        if text:find(word, 1, true) then return true end
    end
    return false
end

local function database()
    return SourceSeekDB or LibQuestieDB
end

local function field(entity, id, key)
    return id and entity and ns.read(entity.Get, id, key)
end

local questObjects, questNames = {}, {}

local function objectiveName(text)
    if type(text) ~= "string" then return end
    return (text:gsub("%s*[:：]?%s*[%d]+%s*/%s*[%d]+%s*$", ""):gsub("^%s+", ""):gsub("%s+$", ""):lower())
end

function ns.refreshQuestObjects()
    questObjects, questNames = {}, {}
    local log = C_QuestLog
    if not ns.db.categories.questObject or not log or not log.GetNumQuestLogEntries or not log.GetInfo then return end

    local data = database()
    for index = 1, log.GetNumQuestLogEntries() do
        local quest = ns.read(log.GetInfo, index)
        if quest and not quest.isHeader and quest.questID and not ns.read(log.IsComplete, quest.questID) then
            local activeNames, finishedNames = {}, {}
            for _, objective in ipairs(ns.read(log.GetQuestObjectives, quest.questID) or {}) do
                local name = objectiveName(objective.text)
                if name and name ~= "" and (objective.type == "item" or objective.type == "object") then
                    if objective.finished then
                        finishedNames[name] = true
                    else
                        activeNames[name] = true
                        questNames[name] = true
                    end
                end
            end

            local objectives = field(data and data.Quest, quest.questID, "objectives")
            for kind = 2, 3 do
                for _, objective in pairs(objectives and objectives[kind] or {}) do
                    local id = objective[1]
                    local entity = kind == 2 and data.Object or data.Item
                    local name = objectiveName(objective[2]) or objectiveName(field(entity, id, "name"))
                    if id and (not name or not finishedNames[name] or activeNames[name]) then
                        if kind == 2 then
                            questObjects[id] = true
                        else
                            for _, objectID in ipairs(field(entity, id, "objectDrops") or {}) do
                                questObjects[objectID] = true
                            end
                        end
                    end
                end
            end
        end
    end
end

local function classifyObject(id, name, data)
    if questObjects[id] or questNames[objectiveName(name)] then return "questObject" end
    if objects[id] then return objects[id] end
    local objectType = field(data and data.Object, id, "objectType")
    local gm = GatherMate2 and GatherMate2.nodeIDs
    if objectType == -3 or herbNames[name:lower()] or (gm and gm["Herb Gathering"] and gm["Herb Gathering"][name]) then
        return "herbs"
    end
    if objectType == -4 or (gm and gm.Mining and gm.Mining[name]) then return "ore" end
    if objectType == 19 or name:lower() == "mailbox" then return "mailbox" end
end

local function titleFromTooltip(unit)
    local tip = C_TooltipInfo and ns.read(C_TooltipInfo.GetUnit, unit)
    local lines = type(tip) == "table" and tip.lines
    if type(lines) ~= "table" or (issecretvalue and issecretvalue(lines)) then return "" end
    for i = 2, 3 do
        local line = lines[i]
        if line and (not issecretvalue or not issecretvalue(line)) then
            local text = line.leftText
            if (not issecretvalue or not issecretvalue(text)) and type(text) == "string"
                and (text:match("^<.+>$") or has(text:lower(), { "trainer", "supplies", "merchant", "vendor", "alchemist", "flight master" })) then
                return text
            end
        end
    end
    return ""
end

local function classifyNpc(id, unit, data)
    local npc = data and data.Npc
    local title = field(npc, id, "subName")
    if type(title) ~= "string" or title == "" then title = titleFromTooltip(unit) end
    title = title:lower()
    local mask = field(npc, id, "npcFlags")
    local flags = data and data.Enum and data.Enum.npcFlags
    local function flag(name)
        local bit = flags and flags[name]
        return type(mask) == "number" and type(bit) == "number" and bit > 0
            and math.floor(mask / bit) % 2 == 1
    end

    if flag("FLIGHT_MASTER") or has(title, { "flight master", "gryphon master", "wyvern master", "wind rider master", "hippogryph master" }) then return "flight" end
    if flag("INNKEEPER") or has(title, { "innkeeper" }) then return "innkeeper" end
    if flag("BANKER") or has(title, { "banker" }) then return "bank" end
    if flag("AUCTIONEER") or has(title, { "auctioneer" }) then return "auction" end
    if flag("STABLEMASTER") or has(title, { "stable master" }) then return "stable" end
    if flag("BATTLEMASTER") or has(title, { "battlemaster" }) then return "battle" end
    if flag("BARBER") or has(title, { "barber" }) then return "barber" end
    if flag("TRANSMOGRIFIER") or has(title, { "transmogrifier" }) then return "transmog" end

    if flag("TRAINER") or has(title, { "trainer", "journeyman", "artisan", "apprentice" })
        or has(title, { "master alchemist", "master enchanter" }) then
        if has(title, professions) then return "profession" end
        if has(title, classes) then return "class" end
        return "trainer"
    end
    if flag("REPAIR") or title:match("%f[%a]blacksmith%f[%A]")
        or has(title, { "repair", "weapons", "weapon smith", "weaponsmith",
            "bowyer", "gunsmith", "armor", "armour", "armorsmith", "armoursmith" }) then return "smith" end
    if has(title, { "reagent" }) then return "reagents" end
    if has(title, { "supplies", "provisions", "trade goods" }) then return "supplies" end
    if has(title, { "food", "drink", "bread vendor", "meat vendor", "fruit vendor", "fish vendor", "baker" }) then return "food" end
    if flag("VENDOR") or has(title, { "vendor", "merchant", "goods" }) then return "vendor" end
end

function ns.classify(unit, guid)
    local kind, id = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    id = tonumber(id)
    local data = database()
    if kind == "GameObject" then
        local name = ns.read(UnitName, unit)
        return classifyObject(id, type(name) == "string" and name or "", data), true
    end
    if kind == "Creature" and ns.read(UnitCanAttack, "player", unit) ~= true then
        return classifyNpc(id, unit, data), false
    end
end
