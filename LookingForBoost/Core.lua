-- LookingForBoost
-- Booster and boostee windows for finding and offering dungeon boosts.

local ADDON_NAME = ...
local VERSION = "0.3.0"

local DUNGEONS = {
    "Ragefire Chasm",
    "Hall of Thanes",
    "Ruins of Lordaeron",
    "Wailing Caverns",
    "The Deadmines",
    "Shadowfang Keep",
    "Blackfathom Deeps",
    "The Stockade",
    "Excavation Site",
    "City of Dalaran",
    "Gnomeregan",
    "Razorfen Kraul",
    "Scarlet Monastery",
    "The Drowned City",
    "Razorfen Downs",
    "Uldaman",
    "Krol'dok Stronghold",
    "Zul'Farrak",
    "Maraudon",
    "Temple of Atal'Hakkar",
    "Alcaz Prison",
    "Blackrock Depths",
    "Lower Blackrock Spire",
    "Dire Maul",
    "Blackmaw Hold",
    "Scholomance",
    "Stratholme",
    "Shaper's Terrace",
    "Upper Blackrock Spire",
}

-- The nine dungeons new to WoW Forever, marked in the windows.
local NEW_DUNGEONS = {
    ["Hall of Thanes"] = true,
    ["Ruins of Lordaeron"] = true,
    ["Excavation Site"] = true,
    ["City of Dalaran"] = true,
    ["The Drowned City"] = true,
    ["Krol'dok Stronghold"] = true,
    ["Alcaz Prison"] = true,
    ["Blackmaw Hold"] = true,
    ["Shaper's Terrace"] = true,
}

local function DisplayName(name)
    if NEW_DUNGEONS[name] then
        return name .. " |cff00ccff(New)|r"
    end
    return name
end

local mainFrame = nil
local pages = {}
local statusText = {}
local boosterChecks = {}
local boosterBoxes = {}
local boosteeChecks = {}
local queueLabels = {}

local function Print(message)
    print("|cffffd100LookingForBoost:|r " .. message)
end

local function InitDB()
    LookingForBoostDB = LookingForBoostDB or {}
    local db = LookingForBoostDB
    db.booster = db.booster or {}
    db.boostee = db.boostee or {}
    if db.listed == nil then db.listed = false end
    if db.queued == nil then db.queued = false end
    for _, name in ipairs(DUNGEONS) do
        db.booster[name] = db.booster[name] or {}
        local entry = db.booster[name]
        if entry.enabled == nil then entry.enabled = false end
        entry.gold = entry.gold or ""
        entry.mobs = entry.mobs or ""
        entry.time = entry.time or ""
        entry.notes = entry.notes or ""
        if db.boostee[name] == nil then db.boostee[name] = false end
    end
    return db
end

local function DB()
    return LookingForBoostDB or InitDB()
end

local function CreateButton(parent, text, width, height)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, height)
    button:SetText(text)
    return button
end

local function CreateLabel(parent, text, template)
    local label = parent:CreateFontString(nil, "OVERLAY", template or "GameFontNormal")
    label:SetText(text)
    label:SetJustifyH("LEFT")
    return label
end

local function SetStatus(page, message)
    if statusText[page] then
        statusText[page]:SetText(message)
    end
end

local function CountSelectedBoosterDungeons()
    local count = 0
    for _, name in ipairs(DUNGEONS) do
        if DB().booster[name].enabled then
            count = count + 1
        end
    end
    return count
end

local function CountSelectedBoosteeDungeons()
    local count = 0
    for _, name in ipairs(DUNGEONS) do
        if DB().boostee[name] then
            count = count + 1
        end
    end
    return count
end

local function RefreshBoosterStatus()
    if DB().listed then
        SetStatus("booster", "You are listed as a booster for " ..
            CountSelectedBoosterDungeons() ..
            " dungeon(s). Player sync is not built yet, so other players cannot see this listing.")
    else
        SetStatus("booster",
            "Check the dungeons you boost, fill in your details, then click List Self.")
    end
end

local function RefreshBoosteeStatus()
    if DB().queued then
        SetStatus("boostee", "You are in queue for " ..
            CountSelectedBoosteeDungeons() ..
            " dungeon(s). Player sync is not built yet, so boosters cannot see this queue yet.")
    else
        SetStatus("boostee",
            "Check the dungeons you want boosted, then click Join Queue.")
    end
end

local function RefreshControls()
    local db = DB()
    for _, name in ipairs(DUNGEONS) do
        if boosterChecks[name] then
            boosterChecks[name]:SetChecked(db.booster[name].enabled)
        end
        if boosterBoxes[name] then
            boosterBoxes[name].gold:SetText(db.booster[name].gold)
            boosterBoxes[name].mobs:SetText(db.booster[name].mobs)
            boosterBoxes[name].time:SetText(db.booster[name].time)
            boosterBoxes[name].notes:SetText(db.booster[name].notes)
        end
        if boosteeChecks[name] then
            boosteeChecks[name]:SetChecked(db.boostee[name])
        end
        if queueLabels[name] then
            queueLabels[name]:SetText(DisplayName(name) .. ": |cff00ff000|r")
        end
    end
    RefreshBoosterStatus()
    RefreshBoosteeStatus()
end

local PAGE_SIZES = {
    role = { 360, 320, "LookingForBoost" },
    booster = { 920, 700, "Booster Window" },
    boostee = { 920, 700, "Boostee Window" },
}

local function ShowPage(name)
    for pageName, page in pairs(pages) do
        page:SetShown(pageName == name)
    end
    if mainFrame and PAGE_SIZES[name] then
        local size = PAGE_SIZES[name]
        mainFrame:SetSize(size[1], size[2])
        if mainFrame.TitleText then
            mainFrame.TitleText:SetText(size[3])
        end
    end
    RefreshControls()
end

local function CreatePage(frame, name)
    local page = CreateFrame("Frame", nil, frame)
    page:SetAllPoints(frame)
    page:Hide()
    pages[name] = page
    return page
end

local function AddStatusAndBack(page, pageName)
    local status = CreateLabel(page, "", "GameFontHighlightSmall")
    status:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 24, 18)
    status:SetWidth(740)
    status:SetJustifyH("LEFT")
    statusText[pageName] = status

    local back = CreateButton(page, "Back", 100, 28)
    back:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -20, 14)
    back:SetScript("OnClick", function() ShowPage("role") end)
end

local function AddExpansionDropdown(page, frameName)
    local dropdown = CreateFrame("Frame", frameName, page, "UIDropDownMenuTemplate")
    dropdown:SetPoint("TOPRIGHT", page, "TOPRIGHT", -8, -30)
    if UIDropDownMenu_SetWidth then
        UIDropDownMenu_SetWidth(dropdown, 170)
    end
    if UIDropDownMenu_Initialize then
        UIDropDownMenu_Initialize(dropdown, function()
            local info = UIDropDownMenu_CreateInfo()
            info.text = "Forever"
            info.checked = true
            info.func = function()
                UIDropDownMenu_SetText(dropdown, "Forever")
            end
            UIDropDownMenu_AddButton(info)
        end)
    end
    if UIDropDownMenu_SetText then
        UIDropDownMenu_SetText(dropdown, "Forever")
    end
    return dropdown
end

local function BuildRolePage(frame)
    local page = CreatePage(frame, "role")

    local heading = CreateLabel(page, "Choose Your Role", "GameFontNormalLarge")
    heading:SetPoint("TOP", page, "TOP", 0, -52)
    heading:SetJustifyH("CENTER")

    local booster = CreateButton(page, "Booster", 220, 44)
    booster:SetPoint("TOP", heading, "BOTTOM", 0, -32)
    booster:SetScript("OnClick", function() ShowPage("booster") end)

    local boostee = CreateButton(page, "Boostee", 220, 44)
    boostee:SetPoint("TOP", booster, "BOTTOM", 0, -18)
    boostee:SetScript("OnClick", function() ShowPage("boostee") end)
end

local function CreateEditBox(parent, width)
    local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    box:SetSize(width, 24)
    box:SetAutoFocus(false)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    return box
end

local function BuildBoosterPage(frame)
    local page = CreatePage(frame, "booster")

    local heading = CreateLabel(page, "Boostees In Queue", "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -40)
    heading:SetTextColor(1, 0.82, 0)

    AddExpansionDropdown(page, "LookingForBoostBoosterExpansion")

    local queuePanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    queuePanel:SetPoint("TOPLEFT", page, "TOPLEFT", 20, -76)
    queuePanel:SetPoint("TOPRIGHT", page, "TOPRIGHT", -20, -76)
    queuePanel:SetHeight(176)

    for index, name in ipairs(DUNGEONS) do
        local column = math.floor((index - 1) / 8)
        local row = (index - 1) % 8
        local label = CreateLabel(queuePanel, DisplayName(name) .. ": |cff00ff000|r",
            "GameFontHighlightSmall")
        label:SetPoint("TOPLEFT", queuePanel, "TOPLEFT",
            18 + column * 218, -14 - row * 20)
        queueLabels[name] = label
    end

    local listHeading = CreateLabel(page, "Dungeon List", "GameFontNormalLarge")
    listHeading:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -268)
    listHeading:SetTextColor(0, 1, 0)

    local listSelf = CreateButton(page, "List Self", 140, 28)
    listSelf:SetPoint("TOPRIGHT", page, "TOPRIGHT", -316, -262)
    listSelf:SetScript("OnClick", function()
        if CountSelectedBoosterDungeons() == 0 then
            SetStatus("booster",
                "Check at least one dungeon before listing yourself.")
            return
        end
        DB().listed = true
        RefreshBoosterStatus()
    end)

    local delist = CreateButton(page, "Delist", 140, 28)
    delist:SetPoint("LEFT", listSelf, "RIGHT", 8, 0)
    delist:SetScript("OnClick", function()
        DB().listed = false
        RefreshBoosterStatus()
    end)

    local refresh = CreateButton(page, "Refresh", 140, 28)
    refresh:SetPoint("LEFT", delist, "RIGHT", 8, 0)
    refresh:SetScript("OnClick", function()
        RefreshControls()
        SetStatus("booster",
            "Refreshed. Queue counts stay at 0 until player sync is built.")
    end)

    local headers = {
        { "Dungeon", 48 },
        { "Gold / Run", 312 },
        { "Total Mobs", 442 },
        { "Run Time (Min)", 572 },
        { "Notes", 702 },
    }
    for _, header in ipairs(headers) do
        local label = CreateLabel(page, header[1], "GameFontNormalSmall")
        label:SetPoint("TOPLEFT", page, "TOPLEFT", header[2], -302)
        label:SetTextColor(1, 0.82, 0)
    end

    local listPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    listPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 20, -324)
    listPanel:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -20, 54)

    local scroll = CreateFrame("ScrollFrame", nil, listPanel,
        "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 8, -8)
    scroll:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -30, 8)

    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(840, #DUNGEONS * 44)
    scroll:SetScrollChild(child)

    for index, name in ipairs(DUNGEONS) do
        local y = -(index - 1) * 44 - 6

        local check = CreateFrame("CheckButton", nil, child,
            "UICheckButtonTemplate")
        check:SetSize(26, 26)
        check:SetPoint("TOPLEFT", child, "TOPLEFT", 8, y)
        check:SetScript("OnClick", function(self)
            DB().booster[name].enabled = self:GetChecked() and true or false
            RefreshBoosterStatus()
        end)
        boosterChecks[name] = check

        local label = CreateLabel(child, DisplayName(name), "GameFontHighlight")
        label:SetPoint("LEFT", check, "RIGHT", 6, 0)
        label:SetWidth(230)

        local boxes = {}
        local fields = {
            { "gold", 300, 100 },
            { "mobs", 430, 100 },
            { "time", 560, 100 },
            { "notes", 690, 150 },
        }
        for _, field in ipairs(fields) do
            local key, x, width = field[1], field[2], field[3]
            local box = CreateEditBox(child, width)
            box:SetPoint("TOPLEFT", child, "TOPLEFT", x, y)
            box:SetScript("OnTextChanged", function(self)
                DB().booster[name][key] = self:GetText()
            end)
            boxes[key] = box
        end
        boosterBoxes[name] = boxes
    end

    AddStatusAndBack(page, "booster")
end

local function BuildBoosteePage(frame)
    local page = CreatePage(frame, "boostee")

    local heading = CreateLabel(page, "Dungeon List", "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -40)
    heading:SetTextColor(1, 0.82, 0)

    AddExpansionDropdown(page, "LookingForBoostBoosteeExpansion")

    local dungeonPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    dungeonPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 20, -76)
    dungeonPanel:SetPoint("TOPRIGHT", page, "TOPRIGHT", -20, -76)
    dungeonPanel:SetHeight(206)

    for index, name in ipairs(DUNGEONS) do
        local column = math.floor((index - 1) / 8)
        local row = (index - 1) % 8
        local x = 16 + column * 218
        local y = -12 - row * 24

        local check = CreateFrame("CheckButton", nil, dungeonPanel,
            "UICheckButtonTemplate")
        check:SetSize(24, 24)
        check:SetPoint("TOPLEFT", dungeonPanel, "TOPLEFT", x, y)
        check:SetScript("OnClick", function(self)
            DB().boostee[name] = self:GetChecked() and true or false
            RefreshBoosteeStatus()
        end)
        boosteeChecks[name] = check

        local label = CreateLabel(dungeonPanel, DisplayName(name), "GameFontHighlight")
        label:SetPoint("LEFT", check, "RIGHT", 4, 0)
        label:SetWidth(188)
    end

    local boostersHeading = CreateLabel(page, "Available Boosters",
        "GameFontNormalLarge")
    boostersHeading:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -298)
    boostersHeading:SetTextColor(0, 1, 0)

    local join = CreateButton(page, "Join Queue", 140, 28)
    join:SetPoint("TOPRIGHT", page, "TOPRIGHT", -316, -292)
    join:SetScript("OnClick", function()
        if CountSelectedBoosteeDungeons() == 0 then
            SetStatus("boostee",
                "Check at least one dungeon before joining the queue.")
            return
        end
        DB().queued = true
        RefreshBoosteeStatus()
    end)

    local leave = CreateButton(page, "Leave Queue", 140, 28)
    leave:SetPoint("LEFT", join, "RIGHT", 8, 0)
    leave:SetScript("OnClick", function()
        DB().queued = false
        RefreshBoosteeStatus()
    end)

    local refresh = CreateButton(page, "Refresh", 140, 28)
    refresh:SetPoint("LEFT", leave, "RIGHT", 8, 0)
    refresh:SetScript("OnClick", function()
        RefreshControls()
        SetStatus("boostee",
            "Refreshed. Available boosters stay empty until player sync is built.")
    end)

    local boostersPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    boostersPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 20, -336)
    boostersPanel:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -20, 54)

    local empty = CreateLabel(boostersPanel,
        "No boosters listed yet.\n\nBoosters using LookingForBoost will appear here once player sync is built.",
        "GameFontHighlight")
    empty:SetPoint("CENTER", boostersPanel, "CENTER", 0, 0)
    empty:SetJustifyH("CENTER")

    AddStatusAndBack(page, "boostee")
end

local function BuildMainFrame()
    if mainFrame then
        return mainFrame
    end

    local frame = CreateFrame("Frame", "LookingForBoostMainFrame", UIParent,
        "BasicFrameTemplate")
    frame:SetSize(360, 320)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

    BuildRolePage(frame)
    BuildBoosterPage(frame)
    BuildBoosteePage(frame)

    mainFrame = frame
    ShowPage("role")
    frame:Hide()
    return frame
end

SLASH_LOOKINGFORBOOST1 = "/lfb"
SLASH_LOOKINGFORBOOST2 = "/lookingforboost"
SlashCmdList["LOOKINGFORBOOST"] = function(input)
    input = strtrim(string.lower(input or ""))
    local frame = BuildMainFrame()
    if input == "booster" or input == "boostee" then
        frame:Show()
        ShowPage(input)
    elseif frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        ShowPage("role")
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(_, _, loadedAddon)
    if loadedAddon == ADDON_NAME then
        InitDB()
        Print("v" .. VERSION .. " loaded. Type /lfb to open.")
    end
end)
