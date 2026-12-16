local _, ns = ...
local function extendedRange(value)
    return function(db)
        if db.range > ns.defaultRange then return value end
    end
end

local settings = {
    { name = "SoftTargetInteract", value = "3" },
    { name = "SoftTargetInteractArc", value = "2", character = true },
    { name = "SoftTargetInteractRange", value = function(db) return tostring(db.range) end },
    { name = "SoftTargetInteractOnlyInRange", value = extendedRange("0") },
    { name = "SoftTargetLowPriorityIcons", value = extendedRange("1") },
    { name = "graphicsOutlineMode", value = "1", when = function(n) return n == 0 end },
}
local iconSettings = {
    { name = "SoftTargetIconInteract" },
    { name = "SoftTargetIconGameObject" },
}
local db, characterDB, pending
local previousGUID, previousCategory, previousObject
local currentCategory
ns.minRange, ns.maxRange, ns.defaultRange = 1, 25, 15

local function say(message) print("|cff94d5a5Highlight|r " .. message) end
local function read(name)
    local value = C_CVar and ns.read(C_CVar.GetCVar, name)
    if type(value) == "string" then return value end
end
local function same(a, b)
    return a ~= nil and b ~= nil and (a == b or (tonumber(a) ~= nil and tonumber(a) == tonumber(b)))
end
local function set(name, value)
    if C_CVar and C_CVar.SetCVar then pcall(C_CVar.SetCVar, name, value) end
    return read(name)
end
local function owned(setting)
    return setting.character and characterDB or db.owned
end

local function applySetting(setting, wanted)
    local name = setting.name
    local owner, current = owned(setting), read(name)
    if not current then return end
    local saved = owner[name]
    if type(saved) == "table" and not same(current, saved.applied) then owner[name], saved = nil, nil end
    if wanted == nil then
        if type(saved) == "table" and same(set(name, saved.previous), saved.previous) then owner[name] = nil end
    elseif not same(current, wanted) and (not setting.when or setting.when(tonumber(current))) then
        local actual = set(name, wanted)
        if actual and not same(current, actual) then
            owner[name] = { previous = saved and saved.previous or current, applied = actual }
        end
    end
end

local function updateIcons(force)
    if not db or InCombatLockdown() then return end
    if not db.enabled then
        if force then for _, setting in ipairs(iconSettings) do applySetting(setting, nil) end end
        return
    end
    local unit = "softinteract"
    local guid = ns.read(UnitGUID, unit)
    if not force and guid == previousGUID then return end
    previousGUID = guid
    local category, object
    if type(guid) == "string" then category, object = ns.classify(unit, guid) end
    currentCategory = category
    if not force and category == previousCategory and object == previousObject then return end
    previousCategory, previousObject = category, object
    local shown = category and db.categories[category]
    applySetting(iconSettings[1], shown and "1" or "0")
    applySetting(iconSettings[2], shown and object and "1" or "0")
end

function ns.apply()
    if InCombatLockdown() then pending = true; return end
    pending = false
    for _, setting in ipairs(settings) do
        local value = setting.value
        if type(value) == "function" then value = value(db) end
        applySetting(setting, db.enabled and value or nil)
    end
    updateIcons(true)
end

local driver = CreateFrame("Frame")
driver:RegisterEvent("PLAYER_LOGIN")
driver:RegisterEvent("PLAYER_SOFT_INTERACT_CHANGED")
driver:RegisterEvent("PLAYER_REGEN_ENABLED")
driver:RegisterEvent("QUEST_LOG_UPDATE")
driver:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        if type(NativeHerbHighlightDB) ~= "table" then NativeHerbHighlightDB = {} end
        if type(NativeHerbHighlightCharacterDB) ~= "table" then NativeHerbHighlightCharacterDB = {} end
        db, characterDB = NativeHerbHighlightDB, NativeHerbHighlightCharacterDB
        if type(db.owned) ~= "table" then db.owned = {} end
        if type(db.categories) ~= "table" then db.categories = {} end
        local categories = db.categories
        if categories.armor ~= nil or categories.weapons ~= nil then
            categories.smith = categories.smith == true or categories.armor == true or categories.weapons == true
            categories.armor, categories.weapons = nil, nil
        end
        if db.enabled == nil then db.enabled = true end
        for _, entry in ipairs(ns.categories) do
            if db.categories[entry[1]] == nil then db.categories[entry[1]] = entry[3] end
        end
        local range = tonumber(db.range) or ns.defaultRange
        db.range = math.max(ns.minRange, math.min(ns.maxRange, math.floor(range + 0.5)))
        ns.db = db
        ns.refreshQuestObjects()
        C_Timer.After(0, ns.apply)
        C_Timer.NewTicker(0.3, function() updateIcons(false) end)
    elseif event == "QUEST_LOG_UPDATE" and db then
        ns.refreshQuestObjects()
        updateIcons(true)
    elseif event == "PLAYER_REGEN_ENABLED" and db then
        if pending then ns.apply() else updateIcons(true) end
    elseif db then
        updateIcons(false)
    end
end)

SLASH_HIGHLIGHT1 = "/highlight"
SLASH_HIGHLIGHT2 = "/hl"
SLASH_HIGHLIGHT3 = "/herbhighlight"
SlashCmdList.HIGHLIGHT = function(input)
    if not db then return end
    local command = (input:match("^%s*(.-)%s*$") or ""):lower()
    if command == "on" or command == "off" then
        db.enabled = command == "on"
        ns.apply()
        ns.refreshMenu()
        say(pending and "Settings will update after combat." or (db.enabled and "Enabled." or "Disabled."))
    elseif command == "status" then
        say((db.enabled and "Enabled" or "Disabled") .. " | Current category: " .. (currentCategory or "unrecognized or no target"))
        say(("Requested highlight range: %d yd"):format(db.range))
        for _, setting in ipairs(settings) do say(setting.name .. " = " .. (read(setting.name) or "unavailable")) end
        for _, setting in ipairs(iconSettings) do say(setting.name .. " = " .. (read(setting.name) or "unavailable")) end
    else
        ns.toggleMenu()
    end
end
