-- LookingForBoost
-- Booster and boostee tile boards for finding and offering dungeon boosts.
-- Every dungeon is visible at once. Each tile is the scoreboard entry and
-- the selection control, so no dungeon is listed twice.

local ADDON_NAME = ...
local VERSION = "0.4.0"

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

-- The nine dungeons new to WoW Forever, marked on their tiles.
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

local COLORS = {
    tileOn = { 0.11, 0.13, 0.26, 1 },
    tileOff = { 0.07, 0.08, 0.16, 1 },
    borderOn = { 0.23, 0.25, 0.40, 1 },
    borderOff = { 0.17, 0.19, 0.33, 1 },
    borderSelected = { 1, 0.82, 0, 1 },
    pillOn = { 0.05, 0.24, 0.12, 1 },
    pillOff = { 0.14, 0.15, 0.25, 1 },
    gold = { 1, 0.82, 0 },
    green = { 0, 1, 0.44 },
    dim = { 0.45, 0.45, 0.45 },
    soft = { 0.72, 0.71, 0.66 },
}

local mainFrame = nil
local pages = {}
local statusText = {}
local summaryText = {}
local boosterTiles = {}
local boosteeTiles = {}
local selectedDungeon = DUNGEONS[1]
local editor = {}

-- Placeholder counts until player sync is built.
local queueCounts = {}
local boosterCounts = {}
for _, name in ipairs(DUNGEONS) do
    queueCounts[name] = 0
    boosterCounts[name] = 0
end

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

local function TotalQueueCount()
    local total = 0
    for _, name in ipairs(DUNGEONS) do
        total = total + (queueCounts[name] or 0)
    end
    return total
end

local function RefreshBoosterStatus()
    if DB().listed then
        SetStatus("booster", "You are listed as a booster for " ..
            CountSelectedBoosterDungeons() ..
            " dungeon(s). Player sync is not built yet, so other players cannot see this listing.")
    else
        SetStatus("booster",
            "Click a dungeon tile, check I boost this, fill in your details, then click List Self.")
    end
end

local function RefreshBoosteeStatus()
    if DB().queued then
        SetStatus("boostee", "You are in queue for " ..
            CountSelectedBoosteeDungeons() ..
            " dungeon(s). Player sync is not built yet, so boosters cannot see this queue yet.")
    else
        SetStatus("boostee",
            "Click dungeon tiles to select them, then click Join Queue.")
    end
end

local function SetTileBorder(tile, color)
    for _, edge in ipairs(tile.borders) do
        edge:SetColorTexture(color[1], color[2], color[3], 1)
    end
end

local function SetTileCount(tile, count)
    tile.countText:SetText(tostring(count))
    if count > 0 then
        tile.countBg:SetColorTexture(COLORS.pillOn[1], COLORS.pillOn[2],
            COLORS.pillOn[3], 1)
        tile.countText:SetTextColor(COLORS.green[1], COLORS.green[2],
            COLORS.green[3])
    else
        tile.countBg:SetColorTexture(COLORS.pillOff[1], COLORS.pillOff[2],
            COLORS.pillOff[3], 1)
        tile.countText:SetTextColor(COLORS.dim[1], COLORS.dim[2], COLORS.dim[3])
    end
end

local function BoosterDetailText(name)
    local entry = DB().booster[name]
    if not entry.enabled then
        return "Not listed", COLORS.dim
    end
    local parts = {}
    if entry.gold ~= "" then
        table.insert(parts, entry.gold .. "g")
    end
    if entry.mobs ~= "" then
        table.insert(parts, entry.mobs .. " mobs")
    end
    if entry.time ~= "" then
        table.insert(parts, entry.time .. " min")
    end
    if #parts == 0 then
        return "Listed, no details yet", COLORS.soft
    end
    return table.concat(parts, "  "), COLORS.soft
end

local function RefreshEditor()
    if not editor.name then
        return
    end
    local entry = DB().booster[selectedDungeon]
    editor.name:SetText(DisplayName(selectedDungeon))
    editor.check:SetChecked(entry.enabled)
    editor.gold:SetText(entry.gold)
    editor.mobs:SetText(entry.mobs)
    editor.time:SetText(entry.time)
    editor.notes:SetText(entry.notes)
end

local function RefreshTiles()
    local db = DB()
    for _, name in ipairs(DUNGEONS) do
        local tile = boosterTiles[name]
        if tile then
            local enabled = db.booster[name].enabled
            local bg = enabled and COLORS.tileOn or COLORS.tileOff
            tile.bg:SetColorTexture(bg[1], bg[2], bg[3], 1)
            if name == selectedDungeon then
                SetTileBorder(tile, COLORS.borderSelected)
            elseif enabled then
                SetTileBorder(tile, COLORS.borderOn)
            else
                SetTileBorder(tile, COLORS.borderOff)
            end
            tile.name:SetTextColor(1, 1, 1)
            SetTileCount(tile, queueCounts[name] or 0)
            local detail, color = BoosterDetailText(name)
            tile.detail:SetText(detail)
            tile.detail:SetTextColor(color[1], color[2], color[3])
        end

        local btile = boosteeTiles[name]
        if btile then
            local selected = db.boostee[name]
            local bg = selected and COLORS.tileOn or COLORS.tileOff
            btile.bg:SetColorTexture(bg[1], bg[2], bg[3], 1)
            if selected then
                SetTileBorder(btile, COLORS.borderSelected)
                btile.detail:SetText(db.queued and "Queued" or "Selected")
                btile.detail:SetTextColor(COLORS.green[1], COLORS.green[2],
                    COLORS.green[3])
            else
                SetTileBorder(btile, COLORS.borderOff)
                btile.detail:SetText("Click to queue")
                btile.detail:SetTextColor(COLORS.dim[1], COLORS.dim[2],
                    COLORS.dim[3])
            end
            btile.name:SetTextColor(1, 1, 1)
            SetTileCount(btile, boosterCounts[name] or 0)
        end
    end

    if summaryText.booster then
        summaryText.booster:SetText("Boostees in queue: |cff00ff70" ..
            TotalQueueCount() .. "|r    You boost: |cffffd100" ..
            CountSelectedBoosterDungeons() .. "|r    " ..
            (db.listed and "|cff00ccffListed|r" or "Not listed"))
    end
    if summaryText.boostee then
        summaryText.boostee:SetText("Selected: |cffffd100" ..
            CountSelectedBoosteeDungeons() .. "|r    " ..
            (db.queued and "|cff00ccffIn queue|r" or "Not in queue"))
    end
    if editor.selectedList then
        local selected = {}
        for _, name in ipairs(DUNGEONS) do
            if db.boostee[name] then
                table.insert(selected, name)
            end
        end
        if #selected == 0 then
            editor.selectedList:SetText(
                "No dungeons selected yet. Click tiles above to select the dungeons you want boosted.")
        else
            editor.selectedList:SetText("Selected: " ..
                table.concat(selected, ", "))
        end
    end

    RefreshEditor()
    RefreshBoosterStatus()
    RefreshBoosteeStatus()
end

local PAGE_SIZES = {
    role = { 360, 320, "LookingForBoost" },
    booster = { 980, 740, "Booster Window" },
    boostee = { 980, 740, "Boostee Window" },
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
    RefreshTiles()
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
    status:SetWidth(800)
    status:SetJustifyH("LEFT")
    statusText[pageName] = status

    local back = CreateButton(page, "Back", 100, 28)
    back:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -20, 14)
    back:SetScript("OnClick", function() ShowPage("role") end)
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

local TILE_WIDTH = 182
local TILE_HEIGHT = 72
local TILE_GAP = 8
local GRID_LEFT = 19
local GRID_TOP = -78

local function CreateTile(page, name, index, onClick)
    local column = (index - 1) % 5
    local row = math.floor((index - 1) / 5)
    local x = GRID_LEFT + column * (TILE_WIDTH + TILE_GAP)
    local y = GRID_TOP - row * (TILE_HEIGHT + TILE_GAP)

    local tile = CreateFrame("Button", nil, page)
    tile:SetSize(TILE_WIDTH, TILE_HEIGHT)
    tile:SetPoint("TOPLEFT", page, "TOPLEFT", x, y)
    tile:RegisterForClicks("LeftButtonUp")

    local bg = tile:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(tile)

    local borders = {}
    local edges = {
        { "TOPLEFT", "TOPRIGHT", 0, 2 },
        { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 2 },
        { "TOPLEFT", "BOTTOMLEFT", 2, 0 },
        { "TOPRIGHT", "BOTTOMRIGHT", 2, 0 },
    }
    for _, edge in ipairs(edges) do
        local tex = tile:CreateTexture(nil, "BORDER")
        tex:SetPoint(edge[1], tile, edge[1], 0, 0)
        tex:SetPoint(edge[2], tile, edge[2], 0, 0)
        if edge[3] > 0 then tex:SetWidth(edge[3]) end
        if edge[4] > 0 then tex:SetHeight(edge[4]) end
        table.insert(borders, tex)
    end

    local nameLabel = CreateLabel(tile, DisplayName(name), "GameFontHighlight")
    nameLabel:SetPoint("TOPLEFT", tile, "TOPLEFT", 9, -8)
    nameLabel:SetWidth(TILE_WIDTH - 52)
    nameLabel:SetJustifyH("LEFT")
    nameLabel:SetJustifyV("TOP")

    local countBg = tile:CreateTexture(nil, "ARTWORK")
    countBg:SetSize(32, 20)
    countBg:SetPoint("TOPRIGHT", tile, "TOPRIGHT", -7, -7)

    local countText = CreateLabel(tile, "0", "GameFontHighlight")
    countText:SetPoint("CENTER", countBg, "CENTER", 0, 0)
    countText:SetJustifyH("CENTER")

    local detail = CreateLabel(tile, "", "GameFontHighlightSmall")
    detail:SetPoint("BOTTOMLEFT", tile, "BOTTOMLEFT", 9, 8)
    detail:SetWidth(TILE_WIDTH - 18)

    tile:SetScript("OnClick", function() onClick(name) end)

    return {
        button = tile,
        bg = bg,
        borders = borders,
        name = nameLabel,
        countBg = countBg,
        countText = countText,
        detail = detail,
    }
end

local function CreateEditBox(parent, width)
    local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    box:SetSize(width, 26)
    box:SetAutoFocus(false)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    return box
end

local function BuildBoosterPage(frame)
    local page = CreatePage(frame, "booster")

    local heading = CreateLabel(page, "Boostees In Queue", "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -40)
    heading:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])

    local summary = CreateLabel(page, "", "GameFontHighlight")
    summary:SetPoint("LEFT", heading, "RIGHT", 24, 0)
    summaryText.booster = summary

    local listSelf = CreateButton(page, "List Self", 130, 28)
    listSelf:SetPoint("TOPRIGHT", page, "TOPRIGHT", -302, -36)
    listSelf:SetScript("OnClick", function()
        if CountSelectedBoosterDungeons() == 0 then
            SetStatus("booster",
                "Check I boost this on at least one dungeon before listing yourself.")
            return
        end
        DB().listed = true
        RefreshTiles()
    end)

    local delist = CreateButton(page, "Delist", 130, 28)
    delist:SetPoint("LEFT", listSelf, "RIGHT", 8, 0)
    delist:SetScript("OnClick", function()
        DB().listed = false
        RefreshTiles()
    end)

    local refresh = CreateButton(page, "Refresh", 130, 28)
    refresh:SetPoint("LEFT", delist, "RIGHT", 8, 0)
    refresh:SetScript("OnClick", function()
        RefreshTiles()
        SetStatus("booster",
            "Refreshed. Queue counts stay at 0 until player sync is built.")
    end)

    for index, name in ipairs(DUNGEONS) do
        boosterTiles[name] = CreateTile(page, name, index, function(clicked)
            selectedDungeon = clicked
            RefreshTiles()
        end)
    end

    local editorPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    editorPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 19, -562)
    editorPanel:SetPoint("TOPRIGHT", page, "TOPRIGHT", -19, -562)
    editorPanel:SetHeight(112)

    local editorName = CreateLabel(editorPanel, "", "GameFontNormalLarge")
    editorName:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", 16, -12)
    editorName:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
    editor.name = editorName

    local check = CreateFrame("CheckButton", nil, editorPanel,
        "UICheckButtonTemplate")
    check:SetSize(26, 26)
    check:SetPoint("TOPRIGHT", editorPanel, "TOPRIGHT", -150, -8)
    check:SetScript("OnClick", function(self)
        DB().booster[selectedDungeon].enabled =
            self:GetChecked() and true or false
        RefreshTiles()
    end)
    editor.check = check

    local checkLabel = CreateLabel(editorPanel, "I boost this",
        "GameFontHighlight")
    checkLabel:SetPoint("LEFT", check, "RIGHT", 4, 0)

    local fields = {
        { "gold", "Gold / Run", 16, 130 },
        { "mobs", "Total Mobs", 176, 130 },
        { "time", "Run Time (Min)", 336, 130 },
        { "notes", "Notes", 496, 410 },
    }
    for _, field in ipairs(fields) do
        local key, labelText, x, width = field[1], field[2], field[3], field[4]
        local label = CreateLabel(editorPanel, labelText,
            "GameFontNormalSmall")
        label:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", x, -48)
        label:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])

        local box = CreateEditBox(editorPanel, width)
        box:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", x, -68)
        box:SetScript("OnTextChanged", function(self)
            DB().booster[selectedDungeon][key] = self:GetText()
            local tile = boosterTiles[selectedDungeon]
            if tile then
                local detail, color = BoosterDetailText(selectedDungeon)
                tile.detail:SetText(detail)
                tile.detail:SetTextColor(color[1], color[2], color[3])
            end
        end)
        editor[key] = box
    end

    AddStatusAndBack(page, "booster")
end

local function BuildBoosteePage(frame)
    local page = CreatePage(frame, "boostee")

    local heading = CreateLabel(page, "Available Boosters",
        "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -40)
    heading:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])

    local summary = CreateLabel(page, "", "GameFontHighlight")
    summary:SetPoint("LEFT", heading, "RIGHT", 24, 0)
    summaryText.boostee = summary

    local join = CreateButton(page, "Join Queue", 130, 28)
    join:SetPoint("TOPRIGHT", page, "TOPRIGHT", -302, -36)
    join:SetScript("OnClick", function()
        if CountSelectedBoosteeDungeons() == 0 then
            SetStatus("boostee",
                "Click at least one dungeon tile before joining the queue.")
            return
        end
        DB().queued = true
        RefreshTiles()
    end)

    local leave = CreateButton(page, "Leave Queue", 130, 28)
    leave:SetPoint("LEFT", join, "RIGHT", 8, 0)
    leave:SetScript("OnClick", function()
        DB().queued = false
        RefreshTiles()
    end)

    local refresh = CreateButton(page, "Refresh", 130, 28)
    refresh:SetPoint("LEFT", leave, "RIGHT", 8, 0)
    refresh:SetScript("OnClick", function()
        RefreshTiles()
        SetStatus("boostee",
            "Refreshed. Available booster counts stay at 0 until player sync is built.")
    end)

    for index, name in ipairs(DUNGEONS) do
        boosteeTiles[name] = CreateTile(page, name, index, function(clicked)
            DB().boostee[clicked] = not DB().boostee[clicked]
            RefreshTiles()
        end)
    end

    local summaryPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    summaryPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 19, -562)
    summaryPanel:SetPoint("TOPRIGHT", page, "TOPRIGHT", -19, -562)
    summaryPanel:SetHeight(112)

    local selectedList = CreateLabel(summaryPanel, "", "GameFontHighlight")
    selectedList:SetPoint("TOPLEFT", summaryPanel, "TOPLEFT", 16, -14)
    selectedList:SetPoint("BOTTOMRIGHT", summaryPanel, "BOTTOMRIGHT", -16, 14)
    selectedList:SetJustifyH("LEFT")
    selectedList:SetJustifyV("TOP")
    editor.selectedList = selectedList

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
