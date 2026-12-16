local _, ns = ...
local menu, master, rangeSlider, rangeLabel
local boxes = {}

local function makeCheckbox(frame, label, x, y, callback)
    local box = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
    box:SetPoint("TOPLEFT", x, y)
    local text = box:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("LEFT", box, "RIGHT", 1, 0)
    text:SetText(label)
    box:SetScript("OnClick", function(self) callback(self:GetChecked() == true) end)
    return box
end

function ns.refreshMenu()
    if not menu then return end
    master:SetChecked(ns.db.enabled)
    rangeSlider:SetValue(ns.db.range)
    rangeSlider:SetEnabled(ns.db.enabled)
    rangeLabel:SetText(("Highlight range: %d yd"):format(ns.db.range))
    for key, box in pairs(boxes) do
        box:SetChecked(ns.db.categories[key])
        box:SetEnabled(ns.db.enabled)
    end
end

local function createMenu()
    menu = CreateFrame("Frame", "HighlightSettingsPanel", UIParent, "BackdropTemplate")
    menu:SetSize(553, 488)
    menu:SetPoint("CENTER")
    menu:SetFrameStrata("DIALOG")
    menu:SetClampedToScreen(true)
    menu:SetMovable(true)
    menu:EnableMouse(true)
    menu:RegisterForDrag("LeftButton")
    menu:SetScript("OnDragStart", menu.StartMoving)
    menu:SetScript("OnDragStop", menu.StopMovingOrSizing)
    menu:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    menu:SetBackdropColor(0.055, 0.075, 0.069, 0.98)
    menu:SetBackdropBorderColor(0.35, 0.53, 0.43, 1)
    local close = CreateFrame("Button", nil, menu, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    close:SetScript("OnClick", function() menu:Hide() end)
    UISpecialFrames[#UISpecialFrames + 1] = "HighlightSettingsPanel"
    local title = menu:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
    title:SetPoint("TOPLEFT", 19, -17)
    title:SetText("Highlight")
    master = makeCheckbox(menu, "Enable Highlight", 15, -49, function(value)
        ns.db.enabled = value
        ns.apply()
        ns.refreshMenu()
    end)

    rangeLabel = menu:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    rangeLabel:SetPoint("TOPLEFT", 20, -83)
    rangeSlider = CreateFrame("Slider", "HighlightRangeSlider", menu, "OptionsSliderTemplate")
    rangeSlider:SetPoint("TOPLEFT", 20, -105)
    rangeSlider:SetSize(510, 17)
    rangeSlider:SetMinMaxValues(ns.minRange, ns.maxRange)
    rangeSlider:SetValueStep(1)
    rangeSlider:SetObeyStepOnDrag(true)
    rangeSlider:SetValue(ns.db.range)
    rangeSlider:SetScript("OnValueChanged", function(_, value)
        value = math.floor(value + 0.5)
        rangeLabel:SetText(("Highlight range: %d yd"):format(value))
        if ns.db.range ~= value then
            ns.db.range = value
            ns.apply()
        end
    end)

    local groups = {
        ["Gathering & objects"] = { x = 16, y = -142 },
        ["Trainers & travel"] = { x = 16, y = -267 },
        ["Vendors & repairs"] = { x = 285, y = -142 },
        ["Other services"] = { x = 285, y = -315 },
    }
    for label, loc in pairs(groups) do
        local heading = menu:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        heading:SetPoint("TOPLEFT", loc.x + 4, loc.y)
        heading:SetText(label)
        loc.y = loc.y - 17
    end
    for _, entry in ipairs(ns.categories) do
        local key, label, group = entry[1], entry[2], groups[entry[4]]
        boxes[key] = makeCheckbox(menu, label, group.x, group.y, function(value)
            ns.db.categories[key] = value
            if key == "questObject" then ns.refreshQuestObjects() end
            ns.apply()
        end)
        group.y = group.y - 21
    end
    local footer = menu:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    footer:SetPoint("BOTTOMLEFT", 20, 16)
    footer:SetTextColor(0.65, 0.72, 0.68)
    footer:SetText("Maximum requested range. WoW controls which objects can be selected.")
end

function ns.toggleMenu()
    if not menu then createMenu()
    elseif menu:IsShown() then menu:Hide(); return end
    ns.refreshMenu()
    menu:Show()
end
