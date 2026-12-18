-- LookingForBoost
-- Booster and boostee tile boards for finding and offering dungeon boosts.
-- Every dungeon is visible at once. Each tile is the scoreboard entry and
-- the selection control, so no dungeon is listed twice.

local ADDON_NAME = ...
local VERSION = "0.27.0"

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

-- Dungeon art: each dungeon's own loading-screen photo by client
-- file ID, the same method as the GuildManager raid tiles. Five new
-- dungeons have no readable loading screen yet, so they use the
-- Forever continent art for their continent until theirs turns up.
local DUNGEON_ART = {
    ["Ragefire Chasm"] = 131862,
    ["Hall of Thanes"] = 7963781,
    ["Ruins of Lordaeron"] = 7963782,
    ["Wailing Caverns"] = 131882,
    ["The Deadmines"] = 131833,
    ["Shadowfang Keep"] = 131869,
    ["Blackfathom Deeps"] = 131823,
    ["The Stockade"] = 131870,
    ["Excavation Site"] = 7963776, -- own art not readable in client yet
    ["City of Dalaran"] = 7963775,
    ["Gnomeregan"] = 131841,
    ["Razorfen Kraul"] = 131865,
    ["Scarlet Monastery"] = 131852,
    ["The Drowned City"] = 7963776,
    ["Razorfen Downs"] = 131864,
    ["Uldaman"] = 131876,
    ["Krol'dok Stronghold"] = 7963776,
    ["Zul'Farrak"] = 131885,
    ["Maraudon"] = 131850,
    ["Temple of Atal'Hakkar"] = 131872,
    ["Alcaz Prison"] = 7963779,
    ["Blackrock Depths"] = 131824,
    ["Lower Blackrock Spire"] = 131825,
    ["Dire Maul"] = 131835,
    ["Blackmaw Hold"] = 7963779,
    ["Scholomance"] = 131868,
    ["Stratholme"] = 131871,
    ["Shaper's Terrace"] = 7963779,
    ["Upper Blackrock Spire"] = 131825,
}

local function SetDungeonArt(texture, name)
    local fileID = DUNGEON_ART[name]
    if not fileID then
        return
    end
    texture:SetTexture(fileID)
    if fileID > 7000000 then
        -- New Forever art sits in a center band of a wide texture
        -- with black on both sides, so crop to the band itself.
        texture:SetTexCoord(0.43, 0.57, 0.22, 0.78)
    else
        texture:SetTexCoord(0.04, 0.82, 0.32, 0.68)
    end
end

-- Approximate level ranges, shown so players can judge fit at a glance.
-- New Forever dungeon ranges are Blizzard's published ranges; Classic
-- ranges are the commonly used group finder bands.
local DUNGEON_LEVELS = {
    ["Ragefire Chasm"] = "13-18",
    ["Hall of Thanes"] = "13-18",
    ["Ruins of Lordaeron"] = "15-20",
    ["Wailing Caverns"] = "15-24",
    ["The Deadmines"] = "17-26",
    ["Shadowfang Keep"] = "20-30",
    ["Blackfathom Deeps"] = "24-32",
    ["The Stockade"] = "24-32",
    ["Excavation Site"] = "24-29",
    ["City of Dalaran"] = "28-33",
    ["Gnomeregan"] = "29-38",
    ["Razorfen Kraul"] = "29-38",
    ["Scarlet Monastery"] = "30-46",
    ["The Drowned City"] = "35-40",
    ["Razorfen Downs"] = "37-46",
    ["Uldaman"] = "41-51",
    ["Krol'dok Stronghold"] = "40-45",
    ["Zul'Farrak"] = "44-54",
    ["Maraudon"] = "46-55",
    ["Temple of Atal'Hakkar"] = "50-60",
    ["Alcaz Prison"] = "48-53",
    ["Blackrock Depths"] = "52-60",
    ["Lower Blackrock Spire"] = "55-60",
    ["Dire Maul"] = "54-60",
    ["Blackmaw Hold"] = "55-60",
    ["Scholomance"] = "58-60",
    ["Stratholme"] = "58-60",
    ["Shaper's Terrace"] = "58-60",
    ["Upper Blackrock Spire"] = "58-60",
}

local COLORS = {
    tileOn = { 0.20, 0.14, 0.08, 1 },
    tileOff = { 0.10, 0.09, 0.08, 1 },
    borderOn = { 0.62, 0.46, 0.20, 1 },
    borderOff = { 0.42, 0.33, 0.20, 1 },
    borderSelected = { 1, 0.82, 0, 1 },
    pillOn = { 0.05, 0.24, 0.12, 1 },
    pillOff = { 0.16, 0.15, 0.13, 1 },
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
local boosteeRows = {}
local boosterCards = {}
local viewedDungeon = DUNGEONS[1]
local boosteeHeading = nil
local boosteeBanner = nil
local boosteeEmpty = nil
local sampleMode = false
local selectedDungeon = DUNGEONS[1]
local editor = {}

-- Placeholder counts until player sync is built.
local queueCounts = {}
local availableBoosters = {}
local remoteBoosters = {}
local remoteQueues = {}
local BroadcastSync = nil
for _, name in ipairs(DUNGEONS) do
    queueCounts[name] = 0
    availableBoosters[name] = {}
end

-- Sample boosters for layout testing only, toggled with /lfb sample.
-- Real booster listings arrive with player sync.
local function SetSampleBoosters(enabled)
    sampleMode = enabled
    for _, name in ipairs(DUNGEONS) do
        availableBoosters[name] = {}
    end
    if not enabled then
        return
    end
    availableBoosters["Ragefire Chasm"] = {
        { name = "Krispy", level = 60, class = "Mage", gold = "5",
          mobs = "120", time = "8", notes = "Full clear, summons available",
          partySize = 3, partyMax = 5,
          dungeons = { "Ragefire Chasm", "Shadowfang Keep",
              "Razorfen Kraul" },
          currentDungeon = "Ragefire Chasm", rating = 4.8, ratingCount = 23 },
        { name = "Boostmaster", level = 60, class = "Paladin", gold = "4",
          mobs = "90", time = "6", notes = "Fast runs, no loot reserved",
          partySize = 1, partyMax = 5,
          dungeons = { "Ragefire Chasm", "Shadowfang Keep" }, rating = 4.2, ratingCount = 7 },
        { name = "DungeonDad", level = 58, class = "Warrior", gold = "6",
          mobs = "140", time = "10", notes = "All loot yours",
          partySize = 5, partyMax = 5,
          dungeons = { "Ragefire Chasm" },
          currentDungeon = "Ragefire Chasm" },
    }
    availableBoosters["Ruins of Lordaeron"] = {
        { name = "Krispy", level = 60, class = "Mage", gold = "6",
          mobs = "150", time = "10", notes = "Full clear",
          partySize = 2, partyMax = 5 },
    }
    availableBoosters["Shadowfang Keep"] = {
        { name = "Boostmaster", level = 60, class = "Paladin", gold = "8",
          mobs = "180", time = "12", notes = "Fast runs",
          partySize = 4, partyMax = 5 },
    }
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
            " dungeon(s). Boostees can see you for these dungeons.")
    else
        SetStatus("booster",
            "Hit Boost on the dungeons you offer and fill in your details. You are visible to boostees automatically.")
    end
end

local function RefreshBoosteeStatus()
    if DB().queued then
        SetStatus("boostee", "You are in queue for " ..
            CountSelectedBoosteeDungeons() ..
            " dungeon(s). Boosters see only an anonymous count.")
    else
        SetStatus("boostee",
            "Hit Queue on dungeons to join anonymously, click a dungeon to browse its boosters, and choose who to request an invite from.")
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

local function FirstNumber(text)
    return string.match(text or "", "%d+%.?%d*")
end

local function BoosterDetailText(name)
    local entry = DB().booster[name]
    if not entry.enabled then
        return "Levels " .. (DUNGEON_LEVELS[name] or "?") .. " - Not listed",
            COLORS.dim
    end
    local parts = {}
    if entry.gold ~= "" then
        local gold = FirstNumber(entry.gold)
        table.insert(parts, gold and (gold .. "g") or entry.gold)
    end
    if entry.time ~= "" then
        local time = FirstNumber(entry.time)
        table.insert(parts, (time or entry.time) .. " min")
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
    if editor.art then
        SetDungeonArt(editor.art, selectedDungeon)
    end
    editor.name:SetText(DisplayName(selectedDungeon) ..
        "  |cffbbbbbbLevels " .. (DUNGEON_LEVELS[selectedDungeon] or "?") ..
        "|r")
    if editor.state then
        editor.state:SetText(entry.enabled and
            "|cff00ff70Selected to boost|r" or
            "|cff999999Not selected - click its tile to select it|r")
    end
    editor.gold:SetText(entry.gold)
    editor.time:SetText(entry.time)
    editor.notes:SetText(entry.notes)
end


local function RebuildLocalListings()
    local db = DB()
    for _, name in ipairs(DUNGEONS) do
        availableBoosters[name] = {}
        queueCounts[name] = (db.queued and db.boostee[name]) and 1 or 0
    end
    if sampleMode then
        local keepSample = true
        SetSampleBoosters(keepSample)
    end
    if db.listed then
        local playerName = UnitName and UnitName("player") or "You"
        local level = UnitLevel and UnitLevel("player") or 60
        local class = UnitClass and UnitClass("player") or ""
        local partySize = 1
        if GetNumGroupMembers then
            partySize = math.max(1, GetNumGroupMembers())
        end
        local selfDungeons = {}
        for _, name in ipairs(DUNGEONS) do
            if db.booster[name].enabled then
                table.insert(selfDungeons, name)
            end
        end
        local currentDungeon = nil
        if IsInInstance and IsInInstance() and GetInstanceInfo then
            currentDungeon = GetInstanceInfo()
        end
        for _, name in ipairs(DUNGEONS) do
            local entry = db.booster[name]
            if entry.enabled then
                table.insert(availableBoosters[name], 1, {
                    name = playerName,
                    level = level,
                    class = class,
                    gold = entry.gold,
                    mobs = entry.mobs,
                    time = entry.time,
                    notes = entry.notes,
                    partySize = partySize,
                    partyMax = 5,
                    isSelf = true,
                    dungeons = selfDungeons,
                    currentDungeon = currentDungeon,
                })
            end
        end
    end
    local now = time and time() or 0
    for sender, remote in pairs(remoteBoosters) do
        if remote.expiry < now then
            remoteBoosters[sender] = nil
        else
            for dungeonName, entry in pairs(remote.entries) do
                if availableBoosters[dungeonName] then
                    table.insert(availableBoosters[dungeonName], {
                        name = sender,
                        level = remote.level,
                        class = remote.class,
                        gold = entry.gold,
                        mobs = entry.mobs,
                        time = entry.time,
                        notes = entry.notes,
                        partySize = remote.partySize,
                        partyMax = 5,
                        dungeons = remote.dungeons,
                        currentDungeon = remote.currentDungeon,
                    })
                end
            end
        end
    end
    for sender, remote in pairs(remoteQueues) do
        if remote.expiry < now then
            remoteQueues[sender] = nil
        else
            for _, dungeonName in ipairs(remote.dungeons) do
                if queueCounts[dungeonName] then
                    queueCounts[dungeonName] = queueCounts[dungeonName] + 1
                end
            end
        end
    end
end

local function AvailableBoosters(name)
    local available = {}
    for _, booster in ipairs(availableBoosters[name] or {}) do
        if booster.partySize < booster.partyMax then
            table.insert(available, booster)
        end
    end
    return available
end

local requestedBoosters = {}

local function RefreshBoosteeWindow()
    local db = DB()
    for _, name in ipairs(DUNGEONS) do
        local row = boosteeRows[name]
        if row then
            if row.queueBtn then row.queueBtn:SetText(db.boostee[name] and "Queued" or "Queue") end
            local bg = (name == viewedDungeon) and COLORS.tileOn
                or COLORS.tileOff
            row.bg:SetColorTexture(bg[1], bg[2], bg[3], 1)
            if name == viewedDungeon then
                SetTileBorder(row, COLORS.borderSelected)
            else
                SetTileBorder(row, COLORS.borderOff)
            end
            SetTileCount(row, #AvailableBoosters(name))
        end
    end

    if boosteeHeading then
        boosteeHeading:SetText("Boosters For " .. DisplayName(viewedDungeon))
    end
    if boosteeBanner then
        SetDungeonArt(boosteeBanner, viewedDungeon)
    end

    local boosters = AvailableBoosters(viewedDungeon)
    if boosteeEmpty then
        boosteeEmpty:SetShown(#boosters == 0)
        boosteeEmpty:SetText("No boosters listed for this dungeon yet.\n\nWhen boosters list themselves, they will appear here with their price, run details, and how full their party is. You pick who to request an invite from.")
    end
    for index, card in ipairs(boosterCards) do
        local booster = boosters[index]
        if booster then
            card.frame:Show()
            card.booster = booster
            local ratingText = "No ratings yet"
            if booster.ratingCount and booster.ratingCount >= 3 then
                ratingText = string.format("%.1f stars (%d ratings)",
                    booster.rating or 0, booster.ratingCount)
            elseif booster.ratingCount and booster.ratingCount > 0 then
                ratingText = booster.ratingCount ..
                    " rating(s), shown after 3"
            end
            card.name:SetText(booster.name ..
                "  |cffbbbbbbLevel " .. booster.level .. " " ..
                booster.class .. "|r  |cffffd100" .. ratingText .. "|r")
            local spots = booster.partyMax - booster.partySize
            card.party:SetText("Party " .. booster.partySize .. "/" ..
                booster.partyMax .. " - " .. spots ..
                (spots == 1 and " spot open" or " spots open"))
            card.party:SetTextColor(COLORS.green[1], COLORS.green[2],
                COLORS.green[3])
            if requestedBoosters[booster.name .. "|" .. viewedDungeon] then
                card.choose:SetText("Requested...")
                card.choose:Disable()
            else
                card.choose:SetText("Choose")
                card.choose:Enable()
            end
            local parts = {}
            if booster.gold and booster.gold ~= "" then
                table.insert(parts,
                    "|cffffd100" .. booster.gold .. "g|r per run")
            end
            if booster.time and booster.time ~= "" then
                table.insert(parts, booster.time .. " min")
            end
            card.details:SetText(table.concat(parts, "    "))
            card.notes:SetText(booster.notes or "")
            local also = {}
            for _, dungeonName in ipairs(booster.dungeons or {}) do
                if dungeonName ~= viewedDungeon then
                    table.insert(also, dungeonName)
                end
            end
            local activity = booster.currentDungeon and
                ("Currently in " .. booster.currentDungeon) or
                "Not in a dungeon yet"
            if #also > 0 then
                local shown = {}
                for i = 1, math.min(2, #also) do
                    table.insert(shown, also[i])
                end
                activity = activity .. "    Also boosts " .. #also ..
                    " more: " .. table.concat(shown, ", ")
                if #also > 2 then
                    activity = activity .. ", +" .. (#also - 2) .. " more"
                end
            end
            card.activity:SetText(activity)
        else
            card.frame:Hide()
            card.booster = nil
        end
    end
end

local function RefreshTiles()
    DB().listed = CountSelectedBoosterDungeons() > 0
    RebuildLocalListings()
    local db = DB()
    for _, name in ipairs(DUNGEONS) do
        local tile = boosterTiles[name]
        if tile then
            local enabled = db.booster[name].enabled
            local bg = enabled and COLORS.tileOn or COLORS.tileOff
            tile.bg:SetColorTexture(bg[1], bg[2], bg[3], 1)
            tile.overlay:SetColorTexture(0, 0, 0, enabled and 0.05 or 0.22)
            tile.checkBadge:Hide()
            if tile.boostToggle then
                tile.boostToggle:SetText(enabled and "Boosting" or "Boost")
            end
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

    end

    if summaryText.booster then
        summaryText.booster:SetText("Boosting |cffffd100" ..
            CountSelectedBoosterDungeons() .. "|r dungeons")
        if editor.visibleText then
            editor.visibleText:SetText(db.listed and
                "|cff00ccffVisible To Boostees|r" or "Not Visible Yet")
        end
    end
    if editor.boosterLegend then
        editor.boosterLegend:SetText(queueCounts[selectedDungeon] or 0)
    end
    if editor.boosteeLegend then
        editor.boosteeLegend:SetText(#AvailableBoosters(viewedDungeon))
    end
    if editor.boosterLegendLabel then
        editor.boosterLegendLabel:SetText("waiting for " ..
            selectedDungeon)
    end
    if editor.boosteeLegendLabel then
        editor.boosteeLegendLabel:SetText("listed for " ..
            viewedDungeon)
    end
    if editor.listToggle then
        editor.listToggle:SetText(db.listed and "Visible - Hide Me" or "Go Visible")
    end
    if editor.queueToggle then
        editor.queueToggle:SetText("Leave Queue")
    end
    if summaryText.boostee then
        if db.queued then
            summaryText.boostee:SetText("You are queued for |cffffd100" ..
                CountSelectedBoosteeDungeons() .. "|r dungeon(s)")
        else
            summaryText.boostee:SetText("|cffffd100" ..
                CountSelectedBoosteeDungeons() ..
                "|r dungeon(s) checked, not queued yet")
        end
    end
    local totalQueued = 0
    for _, count in pairs(queueCounts) do
        totalQueued = totalQueued + count
    end
    local partySize = 1
    if GetNumGroupMembers then
        partySize = math.max(1, GetNumGroupMembers())
    end
    local spots = math.max(0, 5 - partySize)
    if editor.boosterStats then
        local stats = editor.boosterStats
        stats[1].value:SetText(totalQueued)
        if CountSelectedBoosterDungeons() > 0 then
            stats[2].value:SetText(queueCounts[selectedDungeon] or 0)
            stats[2].label:SetText(selectedDungeon)
        else
            stats[2].value:SetText(0)
            stats[2].label:SetText("No Dungeon Selected")
        end
        stats[3].value:SetText(CountSelectedBoosterDungeons())
        stats[4].value:SetText(spots)
    end
    if editor.boosteeStats then
        local stats = editor.boosteeStats
        local totalBoosters = 0
        for _, dungeonName in ipairs(DUNGEONS) do
            totalBoosters = totalBoosters + #AvailableBoosters(dungeonName)
        end
        stats[1].value:SetText(totalBoosters)
        stats[2].value:SetText(#AvailableBoosters(viewedDungeon))
        stats[2].label:SetText(viewedDungeon)
        stats[3].value:SetText(CountSelectedBoosteeDungeons())
        stats[4].value:SetText(spots)
    end
    RefreshBoosteeWindow()
    RefreshEditor()
    RefreshBoosterStatus()
    RefreshBoosteeStatus()
end

local PAGE_SIZES = {
    role = { 760, 560, "LookingForBoost" },
    booster = { 980, 802, "Booster Window" },
    boostee = { 980, 802, "Boostee Window" },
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
    local status = CreateLabel(page, "", "GameFontHighlight")
    status:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 24, 18)
    status:SetWidth(800)
    status:SetJustifyH("LEFT")
    statusText[pageName] = status

    local back = CreateButton(page, "Back", 100, 28)
    back:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -20, 14)
    back:SetScript("OnClick", function() ShowPage("role") end)
end

local function AddCountLegend(page, text, x, y)
    local pill = page:CreateTexture(nil, "ARTWORK")
    pill:SetSize(48, 28)
    pill:SetPoint("TOP", page, "TOP", x, y)
    pill:SetColorTexture(COLORS.pillOn[1], COLORS.pillOn[2],
        COLORS.pillOn[3], 1)
    local pillBorder = page:CreateTexture(nil, "ARTWORK")
    pillBorder:SetSize(52, 32)
    pillBorder:SetPoint("CENTER", pill, "CENTER", 0, 0)
    pillBorder:SetColorTexture(COLORS.borderOn[1], COLORS.borderOn[2],
        COLORS.borderOn[3], 1)
    pill:SetDrawLayer("ARTWORK", 1)
    local pillText = CreateLabel(page, "0", "GameFontNormalLarge")
    pillText:SetPoint("CENTER", pill, "CENTER", 0, 0)
    pillText:SetJustifyH("CENTER")
    pillText:SetTextColor(COLORS.green[1], COLORS.green[2], COLORS.green[3])
    local label = CreateLabel(page, text, "GameFontHighlight")
    label:SetPoint("LEFT", pill, "RIGHT", 8, 0)
    label:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
    return pillText, label
end

local function BuildRolePage(frame)
    local page = CreatePage(frame, "role")

    local sub = CreateLabel(page,
        "Boostees choose. Boosters get chosen. Nobody gets chased.",
        "GameFontHighlight")
    sub:SetPoint("TOP", page, "TOP", 0, -64)
    sub:SetJustifyH("CENTER")
    sub:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])

    local cards = {
        { "booster", "Booster", "Ragefire Chasm",
          "Offer boosts. Get chosen." },
        { "boostee", "Boostee", "Shadowfang Keep",
          "Queue up. Choose your booster." },
    }
    for index, cardInfo in ipairs(cards) do
        local key, title, artDungeon, body = cardInfo[1], cardInfo[2],
            cardInfo[3], cardInfo[4]
        local card = CreateFrame("Button", nil, page)
        card:SetSize(340, 400)
        card:SetPoint("TOPLEFT", page, "TOPLEFT",
            28 + (index - 1) * 364, -104)
        card:RegisterForClicks("LeftButtonUp")

        local bg = card:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(card)
        bg:SetColorTexture(COLORS.tileOff[1], COLORS.tileOff[2],
            COLORS.tileOff[3], 1)

        local art = card:CreateTexture(nil, "ARTWORK")
        art:SetPoint("TOPLEFT", card, "TOPLEFT", 2, -2)
        art:SetPoint("TOPRIGHT", card, "TOPRIGHT", -2, -2)
        art:SetHeight(210)
        SetDungeonArt(art, artDungeon)

        local overlay = card:CreateTexture(nil, "BORDER")
        overlay:SetAllPoints(card)
        overlay:SetColorTexture(0, 0, 0, 0.25)

        local borders = {}
        local edges = {
            { "TOPLEFT", "TOPRIGHT", 0, 2 },
            { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 2 },
            { "TOPLEFT", "BOTTOMLEFT", 2, 0 },
            { "TOPRIGHT", "BOTTOMRIGHT", 2, 0 },
        }
        for _, edge in ipairs(edges) do
            local tex = card:CreateTexture(nil, "BORDER")
            tex:SetPoint(edge[1], card, edge[1], 0, 0)
            tex:SetPoint(edge[2], card, edge[2], 0, 0)
            if edge[3] > 0 then tex:SetWidth(edge[3]) end
            if edge[4] > 0 then tex:SetHeight(edge[4]) end
            tex:SetColorTexture(COLORS.borderOn[1], COLORS.borderOn[2],
                COLORS.borderOn[3], 1)
            table.insert(borders, tex)
        end

        local titleLabel = CreateLabel(card, title, "GameFontNormalLarge")
        titleLabel:SetPoint("TOP", card, "TOP", 0, -226)
        titleLabel:SetFont("Fonts\\FRIZQT__.TTF", 24, "OUTLINE")
        titleLabel:SetJustifyH("CENTER")
        titleLabel:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])

        local bodyLabel = CreateLabel(card, body, "GameFontHighlight")
        bodyLabel:SetPoint("TOP", titleLabel, "BOTTOM", 0, -10)
        bodyLabel:SetJustifyH("CENTER")
        bodyLabel:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])

        local continueBtn = CreateButton(card,
            "Continue as " .. title, 260, 36)
        continueBtn:SetPoint("BOTTOM", card, "BOTTOM", 0, 18)
        continueBtn:SetScript("OnClick", function() ShowPage(key) end)
        card:SetScript("OnClick", function() ShowPage(key) end)
        card:SetScript("OnEnter", function()
            for _, tex in ipairs(borders) do
                tex:SetColorTexture(COLORS.borderSelected[1],
                    COLORS.borderSelected[2], COLORS.borderSelected[3], 1)
            end
        end)
        card:SetScript("OnLeave", function()
            for _, tex in ipairs(borders) do
                tex:SetColorTexture(COLORS.borderOn[1], COLORS.borderOn[2],
                    COLORS.borderOn[3], 1)
            end
        end)
    end
end

local TILE_WIDTH = 182
local TILE_HEIGHT = 72
local TILE_GAP = 8
local GRID_LEFT = 19
local GRID_TOP = -256

local function CreateTile(page, name, index, onClick)
    local column = (index - 1) % 5
    local row = math.floor((index - 1) / 5)
    local x = GRID_LEFT + column * (TILE_WIDTH + TILE_GAP)
    local y = GRID_TOP - row * (TILE_HEIGHT + TILE_GAP)

    local tile = CreateFrame("Button", nil, page)
    tile:SetSize(TILE_WIDTH, TILE_HEIGHT)
    tile:SetPoint("TOPLEFT", page, "TOPLEFT", x, y)
    tile:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local bg = tile:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(tile)

    local art = tile:CreateTexture(nil, "ARTWORK")
    art:SetAllPoints(tile)
    SetDungeonArt(art, name)

    local overlay = tile:CreateTexture(nil, "BORDER")
    overlay:SetAllPoints(tile)
    overlay:SetColorTexture(0, 0, 0, 0.55)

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

    local checkBadge = tile:CreateTexture(nil, "OVERLAY")
    checkBadge:SetSize(22, 22)
    checkBadge:SetPoint("BOTTOMRIGHT", tile, "BOTTOMRIGHT", -5, 5)
    checkBadge:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    checkBadge:Hide()

    local detail = CreateLabel(tile, "", "GameFontHighlightSmall")
    detail:SetPoint("BOTTOMLEFT", tile, "BOTTOMLEFT", 9, 8)
    detail:SetWidth(TILE_WIDTH - 18)

    tile:SetScript("OnClick", function(_, button) onClick(name, button) end)

    return {
        button = tile,
        bg = bg,
        overlay = overlay,
        borders = borders,
        name = nameLabel,
        countBg = countBg,
        countText = countText,
        detail = detail,
        checkBadge = checkBadge,
    }
end

local function CreateEditBox(parent, width)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(width, 28)
    local bg = container:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(container)
    bg:SetColorTexture(0.05, 0.05, 0.07, 1)
    local edges = {
        { "TOPLEFT", "TOPRIGHT", 0, 1 },
        { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 1 },
        { "TOPLEFT", "BOTTOMLEFT", 1, 0 },
        { "TOPRIGHT", "BOTTOMRIGHT", 1, 0 },
    }
    for _, edge in ipairs(edges) do
        local tex = container:CreateTexture(nil, "BORDER")
        tex:SetPoint(edge[1], container, edge[1], 0, 0)
        tex:SetPoint(edge[2], container, edge[2], 0, 0)
        if edge[3] > 0 then tex:SetWidth(edge[3]) end
        if edge[4] > 0 then tex:SetHeight(edge[4]) end
        tex:SetColorTexture(COLORS.borderOn[1], COLORS.borderOn[2],
            COLORS.borderOn[3], 1)
    end
    local box = CreateFrame("EditBox", nil, container)
    box:SetPoint("TOPLEFT", container, "TOPLEFT", 8, -4)
    box:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -8, 4)
    box:SetFontObject("GameFontHighlight")
    box:SetMaxLetters(80)
    box:SetAutoFocus(false)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box.container = container
    return box
end

local function AddStatTiles(page, labels)
    local tiles = {}
    for index, labelText in ipairs(labels) do
        local tile = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
        tile:SetSize(168, 54)
        tile:SetPoint("TOPLEFT", page, "TOPLEFT",
            222 + (index - 1) * 176, -38)
        local value = CreateLabel(tile, "0", "GameFontNormalLarge")
        value:SetPoint("TOP", tile, "TOP", 0, -8)
        value:SetJustifyH("CENTER")
        value:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
        local label = CreateLabel(tile, labelText, "GameFontHighlightSmall")
        label:SetPoint("TOP", value, "BOTTOM", 0, -3)
        label:SetWidth(165)
        label:SetJustifyH("CENTER")
        label:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])
        tiles[index] = { value = value, label = label }
    end
    return tiles
end

local function BuildBoosterPage(frame)
    local page = CreatePage(frame, "booster")

    local headerPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    headerPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 14, -30)
    headerPanel:SetPoint("TOPRIGHT", page, "TOPRIGHT", -14, -30)
    headerPanel:SetHeight(70)
    local heading = CreateLabel(page, "Booster Board", "GameFontNormalLarge")
    heading:SetFont("Fonts\\FRIZQT__.TTF", 30, "OUTLINE")
    local tagline = CreateLabel(page, "Find a group - Book a boost - Get carried", "GameFontHighlight")
    tagline:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -86)
    tagline:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
    heading:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -40)
    heading:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])

    local summary = CreateLabel(page, "", "GameFontHighlight")
    summary:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -68)
    summaryText.booster = summary

    local visibleText = CreateLabel(page, "", "GameFontHighlight")
    visibleText:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -66)
    visibleText:SetJustifyH("LEFT")
    visibleText:SetJustifyH("RIGHT")
    editor.visibleText = visibleText

    summary:Hide()
    editor.boosterStats = AddStatTiles(page, {
        "Boostees Queued Total", "No Dungeon Selected",
        "Dungeons Boosting", "Remaining Spots Available",
    })

    local listToggle = CreateButton(page, "Listed: Off", 170, 28)
    listToggle:SetPoint("TOPRIGHT", page, "TOPRIGHT", -188, -36)
    listToggle:SetScript("OnClick", function()
        if not DB().listed and CountSelectedBoosterDungeons() == 0 then
            SetStatus("booster",
                "Hit Boost on at least one dungeon before going visible.")
            return
        end
        DB().listed = not DB().listed
        RefreshTiles()
        SetStatus("booster", DB().listed and
            "You are now visible to boostees for your selected dungeons. Hit Refresh after changing selections to update your listing." or
            "You are now invisible. Your selected dungeons are kept for when you list again.")
    end)
    listToggle:Hide()
    editor.listToggle = listToggle

    local refresh = CreateButton(page, "Refresh", 130, 28)
    refresh:Hide()
    refresh:SetPoint("LEFT", listToggle, "RIGHT", 8, 0)
    refresh:SetScript("OnClick", function()
        if BroadcastSync then BroadcastSync(true) end
        RefreshTiles()
        SetStatus("booster", "Checked just now at " ..
            date("%I:%M %p") ..
            ". Counts are current. Your listing updates itself whenever you change anything.")
    end)

    -- Option F layout: photo rows grouped by level on the left,
    -- editor panel pinned on the right.
    local listPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    listPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 19, -110)
    listPanel:SetSize(560, 624)

    local listScroll = CreateFrame("ScrollFrame", nil, listPanel,
        "UIPanelScrollFrameTemplate")
    listScroll:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 8, -8)
    listScroll:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -30, 8)

    local listChild = CreateFrame("Frame", nil, listScroll)
    listChild:SetSize(522, 1950)
    listScroll:SetScrollChild(listChild)

    local GROUPS = {
        { "Starting levels 13 to 20", 6 },
        { "Starting levels 21 to 30", 7 },
        { "Starting levels 31 to 45", 6 },
        { "Starting levels 46 to 60", 10 },
    }
    local groupIndex = 1
    local inGroup = 0
    local rowY = -4

    for index, name in ipairs(DUNGEONS) do
        if inGroup == 0 then
            local header = CreateLabel(listChild, GROUPS[groupIndex][1],
                "GameFontNormal")
            header:SetPoint("TOPLEFT", listChild, "TOPLEFT", 6, rowY - 4)
            header:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
            rowY = rowY - 28
        end
        inGroup = inGroup + 1
        if inGroup >= GROUPS[groupIndex][2] then
            inGroup = 0
            groupIndex = groupIndex + 1
        end

        local row = CreateFrame("Button", nil, listChild)
        row:SetSize(516, 58)
        row:SetPoint("TOPLEFT", listChild, "TOPLEFT", 4, rowY)
        rowY = rowY - 63
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")

        local bg = row:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(row)

        local art = row:CreateTexture(nil, "ARTWORK")
        art:SetSize(150, 56)
        art:SetPoint("LEFT", row, "LEFT", 1, 0)
        SetDungeonArt(art, name)

        local overlay = row:CreateTexture(nil, "BORDER")
        overlay:SetAllPoints(row)
        overlay:SetColorTexture(0, 0, 0, 0.2)

        local borders = {}
        local edges = {
            { "TOPLEFT", "TOPRIGHT", 0, 2 },
            { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 2 },
            { "TOPLEFT", "BOTTOMLEFT", 2, 0 },
            { "TOPRIGHT", "BOTTOMRIGHT", 2, 0 },
        }
        for _, edge in ipairs(edges) do
            local tex = row:CreateTexture(nil, "BORDER")
            tex:SetPoint(edge[1], row, edge[1], 0, 0)
            tex:SetPoint(edge[2], row, edge[2], 0, 0)
            if edge[3] > 0 then tex:SetWidth(edge[3]) end
            if edge[4] > 0 then tex:SetHeight(edge[4]) end
            table.insert(borders, tex)
        end

        local nameLabel = CreateLabel(row, DisplayName(name),
            "GameFontNormal")
        nameLabel:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
        nameLabel:SetPoint("TOPLEFT", row, "TOPLEFT", 162, -7)
        nameLabel:SetWidth(270)
        nameLabel:SetJustifyH("LEFT")

        local detail = CreateLabel(row, "", "GameFontHighlightSmall")
        detail:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 162, 7)
        detail:SetWidth(300)

        local countBg = row:CreateTexture(nil, "ARTWORK")
        countBg:SetSize(36, 22)
        countBg:SetPoint("RIGHT", row, "RIGHT", -92, 0)

        local countText = CreateLabel(row, "0", "GameFontHighlight")
        countText:SetPoint("CENTER", countBg, "CENTER", 0, 0)
        countText:SetJustifyH("CENTER")

        local checkBadge = row:CreateTexture(nil, "OVERLAY")
        checkBadge:SetSize(22, 22)
        checkBadge:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        checkBadge:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        checkBadge:Hide()

        row:SetScript("OnClick", function()
            selectedDungeon = name
            RefreshTiles()
        end)
        local boostToggle = CreateButton(row, "Boost", 78, 24)
        boostToggle:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        boostToggle:SetScript("OnClick", function()
            selectedDungeon = name
            DB().booster[name].enabled = not DB().booster[name].enabled
            RefreshTiles()
        end)

        boosterTiles[name] = {
            button = row,
            bg = bg,
            overlay = overlay,
            borders = borders,
            name = nameLabel,
            countBg = countBg,
            countText = countText,
            detail = detail,
            checkBadge = checkBadge,
            boostToggle = boostToggle,
        }
    end

    local editorPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    editorPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 595, -110)
    editorPanel:SetSize(366, 624)

    local editorArt = editorPanel:CreateTexture(nil, "ARTWORK")
    editorArt:SetSize(350, 190)
    editorArt:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", 8, -8)
    editor.art = editorArt

    local editorName = CreateLabel(editorPanel, "", "GameFontNormalLarge")
    editorName:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", 16, -210)
    editorName:SetWidth(334)
    editorName:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
    editor.name = editorName

    local state = CreateLabel(editorPanel, "", "GameFontHighlight")
    state:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", 16, -236)
    editor.state = state

    local fields = {
        { "gold", "Gold Per Run", 16, -272, 160, "g" },
        { "time", "Run Time", 190, -272, 160, "min" },
        { "notes", "Boost Notes", 16, -350, 334, nil },
    }
    for _, field in ipairs(fields) do
        local key, labelText, x, y, width, suffix =
            field[1], field[2], field[3], field[4], field[5], field[6]
        local label = CreateLabel(editorPanel, labelText,
            "GameFontNormalSmall")
        label:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", x, y)
        label:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])

        local box = CreateEditBox(editorPanel, width)
        box.container:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", x, y - 18)
        if key == "notes" then
            box.container:SetHeight(110)
            box:SetMultiLine(true)
            box:SetMaxLetters(160)
        end
        if suffix then
            local suffixLabel = CreateLabel(box.container, suffix,
                "GameFontHighlightSmall")
            suffixLabel:SetPoint("RIGHT", box.container, "RIGHT", -8, 0)
            suffixLabel:SetTextColor(COLORS.gold[1], COLORS.gold[2],
                COLORS.gold[3])
        end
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

    local hint = CreateLabel(editorPanel,
        "Click a row to edit it. Hit Boost on each dungeon you want to offer and you are visible automatically. Numbers only in Gold and Run Time.",
        "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", 16, -500)
    hint:SetWidth(334)
    hint:SetTextColor(COLORS.dim[1], COLORS.dim[2], COLORS.dim[3])

    AddStatusAndBack(page, "booster")
end

local function BuildBoosteePage(frame)
    local page = CreatePage(frame, "boostee")

    local headerPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    headerPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 14, -30)
    headerPanel:SetPoint("TOPRIGHT", page, "TOPRIGHT", -14, -30)
    headerPanel:SetHeight(70)
    local heading = CreateLabel(page, "Dungeon List", "GameFontNormalLarge")
    heading:SetFont("Fonts\\FRIZQT__.TTF", 30, "OUTLINE")
    local tagline = CreateLabel(page, "Find a booster - Queue for a dungeon - Get carried", "GameFontHighlight")
    tagline:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -86)
    tagline:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
    heading:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -40)
    heading:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])

    local summary = CreateLabel(page, "", "GameFontHighlight")
    summary:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -68)
    summaryText.boostee = summary
    summary:SetWidth(185)
    summary:SetJustifyH("LEFT")

    local queueToggle = CreateButton(page, "Leave Queue", 170, 28)
    queueToggle:SetPoint("TOPRIGHT", page, "TOPRIGHT", -188, -36)
    queueToggle:SetScript("OnClick", function()
        for dungeonName in pairs(DB().boostee) do
            DB().boostee[dungeonName] = false
        end
        DB().queued = false
        RefreshTiles()
        SetStatus("boostee", DB().queued and
            "You are in queue. Boosters see only an anonymous count for your checked dungeons." or
            "You left the queue. Your checked dungeons are kept for next time.")
    end)
    queueToggle:Hide()
    editor.queueToggle = queueToggle

    local refresh = CreateButton(page, "Refresh", 130, 28)
    refresh:Hide()
    refresh:SetPoint("LEFT", queueToggle, "RIGHT", 8, 0)
    refresh:SetScript("OnClick", function()
        if BroadcastSync then BroadcastSync(true) end
        RefreshTiles()
        SetStatus("boostee", "Checked for new boosters at " ..
            date("%I:%M %p") ..
            ". Listings and counts are current as of this check.")
    end)

    -- Left: every dungeon in compact rows. The checkbox queues you
    -- anonymously, clicking the row browses that dungeon's boosters.
    summary:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -66)
    editor.boosteeStats = AddStatTiles(page, {
        "Boosters Listed Total", "No Dungeon Selected",
        "Dungeons Queued", "Remaining Spots Available",
    })

    local listPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    listPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 19, -110)
    listPanel:SetSize(400, 558)

    local listScroll = CreateFrame("ScrollFrame", nil, listPanel,
        "UIPanelScrollFrameTemplate")
    listScroll:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 8, -8)
    listScroll:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -30, 8)

    local listChild = CreateFrame("Frame", nil, listScroll)
    listChild:SetSize(362, 1950)
    listScroll:SetScrollChild(listChild)

    local GROUPS = {
        { "Starting levels 13 to 20", 6 },
        { "Starting levels 21 to 30", 7 },
        { "Starting levels 31 to 45", 6 },
        { "Starting levels 46 to 60", 10 },
    }
    local groupIndex = 1
    local inGroup = 0
    local rowY = -4

    for index, name in ipairs(DUNGEONS) do
        if inGroup == 0 then
            local header = CreateLabel(listChild, GROUPS[groupIndex][1],
                "GameFontNormal")
            header:SetPoint("TOPLEFT", listChild, "TOPLEFT", 6, rowY - 4)
            header:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
            rowY = rowY - 28
        end
        inGroup = inGroup + 1
        if inGroup >= GROUPS[groupIndex][2] then
            inGroup = 0
            groupIndex = groupIndex + 1
        end

        local row = CreateFrame("Button", nil, listChild)
        row:SetSize(356, 58)
        row:SetPoint("TOPLEFT", listChild, "TOPLEFT", 4, rowY)
        rowY = rowY - 63
        row:RegisterForClicks("LeftButtonUp")

        local bg = row:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(row)

        local borders = {}
        local edges = {
            { "TOPLEFT", "TOPRIGHT", 0, 2 },
            { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 2 },
            { "TOPLEFT", "BOTTOMLEFT", 2, 0 },
            { "TOPRIGHT", "BOTTOMRIGHT", 2, 0 },
        }
        for _, edge in ipairs(edges) do
            local tex = row:CreateTexture(nil, "BORDER")
            tex:SetPoint(edge[1], row, edge[1], 0, 0)
            tex:SetPoint(edge[2], row, edge[2], 0, 0)
            if edge[3] > 0 then tex:SetWidth(edge[3]) end
            if edge[4] > 0 then tex:SetHeight(edge[4]) end
            table.insert(borders, tex)
        end

        local thumb = row:CreateTexture(nil, "ARTWORK")
        thumb:SetSize(104, 56)
        thumb:SetPoint("LEFT", row, "LEFT", 1, 0)
        SetDungeonArt(thumb, name)

        local queueBtn = CreateButton(row, "Queue", 64, 24)
        queueBtn:SetPoint("RIGHT", row, "RIGHT", -5, 0)
        queueBtn:SetScript("OnClick", function()
            DB().boostee[name] = not DB().boostee[name]
            DB().queued = CountSelectedBoosteeDungeons() > 0
            viewedDungeon = name
            RefreshTiles()
        end)

        local nameLabel = CreateLabel(row, DisplayName(name) ..
            "\n|cff999999Levels " .. (DUNGEON_LEVELS[name] or "") .. "|r",
            "GameFontHighlight")
        nameLabel:SetPoint("TOPLEFT", thumb, "TOPRIGHT", 8, -6)
        nameLabel:SetWidth(145)
        nameLabel:SetJustifyH("LEFT")

        local countBg = row:CreateTexture(nil, "ARTWORK")
        countBg:SetSize(32, 20)
        countBg:SetPoint("RIGHT", row, "RIGHT", -76, 0)

        local countText = CreateLabel(row, "0", "GameFontHighlightSmall")
        countText:SetPoint("CENTER", countBg, "CENTER", 0, 0)
        countText:SetJustifyH("CENTER")

        row:SetScript("OnClick", function()
            viewedDungeon = name
            RefreshTiles()
        end)
        row:SetScript("OnEnter", function(self)
            if GameTooltip then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(name, 1, 0.82, 0)
                GameTooltip:AddLine(#AvailableBoosters(name) ..
                    " booster(s) listed for this dungeon", 1, 1, 1)
                GameTooltip:AddLine(
                    "Hit Queue and boosters see an anonymous count", 0.7, 0.7, 0.7)
                GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave", function()
            if GameTooltip then
                GameTooltip:Hide()
            end
        end)

        boosteeRows[name] = {
            button = row,
            bg = bg,
            borders = borders,
            queueBtn = queueBtn,
            name = nameLabel,
            countBg = countBg,
            countText = countText,
        }
    end

    -- Right: boosters for the viewed dungeon. The boostee chooses, and
    -- choosing requests an invite from that booster. Boosters never see
    -- boostee names before that moment.
    boosteeBanner = page:CreateTexture(nil, "ARTWORK")
    boosteeBanner:SetSize(525, 150)
    boosteeBanner:SetPoint("TOPLEFT", page, "TOPLEFT", 436, -110)
    local bannerShade = page:CreateTexture(nil, "BORDER")
    bannerShade:SetSize(525, 46)
    bannerShade:SetPoint("TOPLEFT", page, "TOPLEFT", 436, -220)
    bannerShade:SetColorTexture(0, 0, 0, 0.78)

    boosteeHeading = CreateLabel(page, "", "GameFontNormalLarge")
    boosteeHeading:SetPoint("TOPLEFT", page, "TOPLEFT", 448, -234)
    boosteeHeading:SetTextColor(COLORS.gold[1], COLORS.gold[2],
        COLORS.gold[3])

    local privacy = CreateLabel(page,
        "Boosters cannot see your name or message you. Nothing happens until you choose one, and choosing requests an invite from that booster.",
        "GameFontHighlightSmall")
    privacy:SetPoint("TOPLEFT", page, "TOPLEFT", 440, -270)
    privacy:SetWidth(512)
    privacy:SetJustifyH("LEFT")
    privacy:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])

    local cardsPanel = CreateFrame("Frame", nil, page, "InsetFrameTemplate")
    cardsPanel:SetPoint("TOPLEFT", page, "TOPLEFT", 436, -302)
    cardsPanel:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -19, 72)

    boosteeEmpty = CreateLabel(cardsPanel,
        "No boosters listed for this dungeon yet.\n\nWhen boosters list themselves, they will appear here with their price, run details, and how full their party is. You pick who to request an invite from.",
        "GameFontHighlight")
    boosteeEmpty:SetPoint("CENTER", cardsPanel, "CENTER", 0, 0)
    boosteeEmpty:SetWidth(480)
    boosteeEmpty:SetJustifyH("CENTER")

    local scroll = CreateFrame("ScrollFrame", nil, cardsPanel,
        "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", cardsPanel, "TOPLEFT", 8, -8)
    scroll:SetPoint("BOTTOMRIGHT", cardsPanel, "BOTTOMRIGHT", -30, 8)

    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(532, 12 * 114)
    scroll:SetScrollChild(child)

    for index = 1, 12 do
        local cardFrame = CreateFrame("Frame", nil, child,
            "InsetFrameTemplate")
        cardFrame:SetSize(498, 126)
        cardFrame:SetPoint("TOPLEFT", child, "TOPLEFT", 4,
            -(index - 1) * 136)
        cardFrame:Hide()

        local cardName = CreateLabel(cardFrame, "", "GameFontNormal")
        cardName:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 14, -12)

        local party = CreateLabel(cardFrame, "", "GameFontHighlight")
        party:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 14, -36)

        local details = CreateLabel(cardFrame, "", "GameFontHighlight")
        details:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 14, -58)
        details:SetWidth(470)
        details:SetJustifyH("LEFT")

        local notes = CreateLabel(cardFrame, "", "GameFontHighlight")
        notes:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 14, -80)
        notes:SetWidth(470)

        local activity = CreateLabel(cardFrame, "",
            "GameFontHighlightSmall")
        activity:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 14, -104)
        activity:SetWidth(470)
        activity:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])

        local card = {
            frame = cardFrame,
            activity = activity,
            name = cardName,
            party = party,
            details = details,
            notes = notes,
            booster = nil,
        }

        local choose = CreateButton(cardFrame, "Choose", 110, 30)
        choose:SetPoint("TOPRIGHT", cardFrame, "TOPRIGHT", -14, -14)
        choose:SetScript("OnClick", function()
            if not card.booster then
                return
            end
            -- With player sync, this sends an invite request to the
            -- booster, who then sees who asked and can invite.
            local requestKey = card.booster.name .. "|" .. viewedDungeon
            requestedBoosters[requestKey] = true
            RefreshTiles()
            if C_Timer and C_Timer.After then
                C_Timer.After(30, function()
                    if requestedBoosters[requestKey] then
                        requestedBoosters[requestKey] = nil
                        RefreshTiles()
                        SetStatus("boostee",
                            "No response from " .. card.booster.name ..
                            " yet. You can choose them again or pick another booster.")
                    end
                end)
            end
            if sampleMode or card.booster.isSelf then
                local playerName = UnitName and UnitName("player") or "Boostee"
                ShowInviteRequest(playerName, viewedDungeon, true)
            elseif C_ChatInfo and C_ChatInfo.SendAddonMessage then
                C_ChatInfo.SendAddonMessage("LFB1",
                    "R|" .. viewedDungeon, "WHISPER", card.booster.name)
            end
            SetStatus("boostee", "Invite requested from " ..
                card.booster.name .. " for " .. viewedDungeon ..
                ". They get a popup with your name and can invite you or decline. If they invite you and you join, you leave the queue automatically." ..
                (sampleMode and " (Sample data, no request was sent.)" or ""))
        end)
        card.choose = choose

        boosterCards[index] = card
    end

    AddStatusAndBack(page, "boostee")
end


local requestPopup = nil
local function ShowInviteRequest(requester, dungeon, isPreview)
    if not requestPopup then
        local frame = CreateFrame("Frame", "LookingForBoostRequestPopup",
            UIParent, "BasicFrameTemplate")
        frame:SetSize(380, 210)
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 180)
        frame:SetFrameStrata("DIALOG")
        frame:SetMovable(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", frame.StartMoving)
        frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    local bgTex = frame:CreateTexture(nil, "BACKGROUND")
    bgTex:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -24)
    bgTex:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
    bgTex:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background-Dark")
    bgTex:SetVertexColor(0.85, 0.72, 0.58, 1)
        if frame.TitleText then
            frame.TitleText:SetText("LookingForBoost")
        end

        local text = CreateLabel(frame, "", "GameFontHighlight")
        text:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -48)
        text:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -20, -48)
        text:SetJustifyH("CENTER")

        local accept = CreateFrame("Button", "LookingForBoostAcceptButton",
            frame, "SecureActionButtonTemplate, UIPanelButtonTemplate")
        accept:SetSize(150, 32)
        accept:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 24, 20)
        accept:SetText("Invite")
        accept:SetAttribute("type", "macro")

        local decline = CreateButton(frame, "Decline", 150, 32)
        decline:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -24, 20)
        decline:SetScript("OnClick", function()
            frame:Hide()
            if requestPopup.requester and not requestPopup.isPreview
                and C_ChatInfo and C_ChatInfo.SendAddonMessage then
                C_ChatInfo.SendAddonMessage("LFB1",
                    "D|" .. (requestPopup.dungeon or ""), "WHISPER",
                    requestPopup.requester)
            end
        end)

        requestPopup = { frame = frame, text = text, accept = accept }
    end

    requestPopup.text:SetText("|cffffd100" .. requester ..
        "|r wants a boost in\n|cffffd100" .. dungeon ..
        "|r\n\nInvite them to your party?" ..
        (isPreview and
            "\n\n|cff999999Preview: this popup appears on the booster's screen when a boostee chooses them.|r"
            or ""))
    requestPopup.requester = requester
    requestPopup.dungeon = dungeon
    requestPopup.isPreview = isPreview
    requestPopup.accept:SetAttribute("macrotext", "/invite " .. requester)
    requestPopup.frame:Show()
end

local function BuildMainFrame()
    if mainFrame then
        return mainFrame
    end

    local frame = CreateFrame("Frame", "LookingForBoostMainFrame", UIParent,
        "BasicFrameTemplate")
    frame:SetSize(560, 420)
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
    if input == "sample" then
        SetSampleBoosters(not sampleMode)
        frame:Show()
        ShowPage("boostee")
        SetStatus("boostee", sampleMode and
            "Sample boosters on, for layout testing. Type /lfb sample again to clear them." or
            "Sample boosters cleared.")
    elseif input == "booster" or input == "boostee" then
        frame:Show()
        ShowPage(input)
    elseif frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        ShowPage("role")
    end
end


-- Player sync over a shared addon channel. Boosters broadcast listings,
-- boostees broadcast anonymous queue demand (names are never shown to
-- boosters, only counts), Choose whispers an invite request.
local SYNC_PREFIX = "LFB1"
local SYNC_CHANNEL = "LookingForBoostSync"

local function SyncChannelIndex()
    if GetChannelName then
        local index = GetChannelName(SYNC_CHANNEL)
        if index and index > 0 then
            return index
        end
    end
    return nil
end

local function SendSync(message)
    if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then
        return
    end
    local index = SyncChannelIndex()
    if index then
        C_ChatInfo.SendAddonMessage(SYNC_PREFIX, message, "CHANNEL", index)
    end
end

local function CleanField(value)
    return string.gsub(value or "", "[|~;,]", " ")
end

BroadcastSync = function(askOthers)
    local db = DB()
    if db.listed then
        local entries = {}
        for _, name in ipairs(DUNGEONS) do
            local entry = db.booster[name]
            if entry.enabled then
                table.insert(entries, name .. "~" .. CleanField(entry.gold) ..
                    "~" .. CleanField(entry.mobs) .. "~" ..
                    CleanField(entry.time) .. "~" .. CleanField(entry.notes))
            end
        end
        local partySize = 1
        if GetNumGroupMembers then
            partySize = math.max(1, GetNumGroupMembers())
        end
        local current = ""
        if IsInInstance and IsInInstance() and GetInstanceInfo then
            current = GetInstanceInfo() or ""
        end
        SendSync("L|" .. (UnitLevel and UnitLevel("player") or 60) .. "|" ..
            (UnitClass and UnitClass("player") or "") .. "|" .. partySize ..
            "|" .. CleanField(current) .. "|" ..
            table.concat(entries, ";"))
    end
    if db.queued then
        local queued = {}
        for _, name in ipairs(DUNGEONS) do
            if db.boostee[name] then
                table.insert(queued, name)
            end
        end
        SendSync("Q|" .. table.concat(queued, ","))
    end
    if askOthers then
        SendSync("PING")
    end
end

local function SplitFields(text, separator)
    local fields = {}
    for field in string.gmatch(text .. separator,
        "([^" .. separator .. "]*)" .. separator) do
        table.insert(fields, field)
    end
    return fields
end

local function HandleSyncMessage(message, sender)
    local playerName = UnitName and UnitName("player") or ""
    sender = string.match(sender, "^[^-]+") or sender
    if sender == playerName or sender == "" then
        return
    end
    local kind = string.sub(message, 1, 1)
    local now = time and time() or 0
    if kind == "L" then
        local fields = SplitFields(message, "|")
        local remote = {
            level = tonumber(fields[2]) or 60,
            class = fields[3] or "",
            partySize = tonumber(fields[4]) or 1,
            currentDungeon = fields[5] ~= "" and fields[5] or nil,
            entries = {},
            dungeons = {},
            expiry = now + 75,
        }
        for _, entryText in ipairs(SplitFields(fields[6] or "", ";")) do
            local parts = SplitFields(entryText, "~")
            if parts[1] and parts[1] ~= "" then
                remote.entries[parts[1]] = {
                    gold = parts[2] or "",
                    mobs = parts[3] or "",
                    time = parts[4] or "",
                    notes = parts[5] or "",
                }
                table.insert(remote.dungeons, parts[1])
            end
        end
        remoteBoosters[sender] = remote
    elseif kind == "Q" then
        local fields = SplitFields(message, "|")
        remoteQueues[sender] = {
            dungeons = SplitFields(fields[2] or "", ","),
            expiry = now + 75,
        }
    elseif message == "PING" then
        BroadcastSync(false)
        return
    elseif kind == "R" then
        local fields = SplitFields(message, "|")
        ShowInviteRequest(sender, fields[2] or "", false)
        return
    elseif kind == "D" then
        for key in pairs(requestedBoosters) do
            if string.find(key, sender, 1, true) == 1 then
                requestedBoosters[key] = nil
            end
        end
        SetStatus("boostee", sender ..
            " declined the invite request. You can choose another booster.")
    end
    if mainFrame and mainFrame:IsShown() then
        RefreshTiles()
    end
end

local autoRefresh = CreateFrame("Frame")
local autoRefreshElapsed = 0
autoRefresh:SetScript("OnUpdate", function(_, elapsed)
    autoRefreshElapsed = autoRefreshElapsed + elapsed
    if autoRefreshElapsed >= 20 then
        autoRefreshElapsed = 0
        BroadcastSync(false)
        if mainFrame and mainFrame:IsShown() then
            RefreshTiles()
        end
    end
end)

local lastGroupSize = 1
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:RegisterEvent("CHAT_MSG_ADDON")
events:SetScript("OnEvent", function(_, event, loadedAddon, message, _, sender)
    if event == "ADDON_LOADED" and loadedAddon == ADDON_NAME then
        InitDB()
        if GetNumGroupMembers then
            lastGroupSize = math.max(1, GetNumGroupMembers())
        end
        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
            C_ChatInfo.RegisterAddonMessagePrefix(SYNC_PREFIX)
        end
        if JoinChannelByName then
            JoinChannelByName(SYNC_CHANNEL)
        end
        BroadcastSync(true)
        Print("v" .. VERSION .. " loaded. Type /lfb to open.")
    elseif event == "CHAT_MSG_ADDON" then
        if loadedAddon == SYNC_PREFIX and message and sender then
            HandleSyncMessage(message, sender)
        end
    elseif event == "GROUP_ROSTER_UPDATE" then
        local size = 1
        if GetNumGroupMembers then
            size = math.max(1, GetNumGroupMembers())
        end
        local db = DB()
        if db.queued and size > lastGroupSize and size > 1 then
            db.queued = false
            requestedBoosters = {}
            Print("You joined a group, so you left the boost queue.")
        end
        lastGroupSize = size
        if mainFrame and mainFrame:IsShown() then
            RefreshTiles()
        end
    end
end)
