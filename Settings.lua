local _, ns = ...
local menu, master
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
    for key, box in pairs(boxes) do
        box:SetChecked(ns.db.categories[key])
        box:SetEnabled(ns.db.enabled)
    end
end

local function createMenu()
    menu = CreateFrame("Frame", "HighlightSettingsPanel", UIParent, "BackdropTemplate")
    menu:SetSize(553, 440)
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

    local groups = {
        ["Gathering & objects"] = { x = 16, y = -98 },
        ["Trainers & travel"] = { x = 16, y = -214 },
        ["Vendors & repairs"] = { x = 285, y = -98 },
        ["Other services"] = { x = 285, y = -271 },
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
            ns.apply()
        end)
        group.y = group.y - 21
    end
    local footer = menu:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    footer:SetPoint("BOTTOMLEFT", 20, 16)
    footer:SetTextColor(0.65, 0.72, 0.68)
    footer:SetText("Shows the native icon when WoW selects an eligible Interact target.")
end

function ns.toggleMenu()
    if not menu then createMenu()
    elseif menu:IsShown() then menu:Hide(); return end
    ns.refreshMenu()
    menu:Show()
end
