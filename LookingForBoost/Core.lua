-- LookingForBoost
-- Booster and boostee tile boards for finding and offering dungeon boosts.
-- Every dungeon is visible at once. Each tile is the scoreboard entry and
-- the selection control, so no dungeon is listed twice.

local ADDON_NAME = ...
local VERSION = "1.0.0"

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
            if card.portrait then SetDungeonArt(card.portrait, viewedDungeon) end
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
            tile.name:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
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


-- Presentation layer rebuilt from scratch to match the style 1
-- concept pictures: dark textured panels, bronze trim, big serif
-- gold titles, photo rows, tall banner, info tiles, red buttons.

local DUNGEON_ZONES = {
    ["Ragefire Chasm"] = "Orgrimmar", ["Hall of Thanes"] = "Khaz Modan",
    ["Ruins of Lordaeron"] = "Tirisfal Glades",
    ["Wailing Caverns"] = "The Barrens", ["The Deadmines"] = "Westfall",
    ["Shadowfang Keep"] = "Silverpine Forest",
    ["Blackfathom Deeps"] = "Ashenvale", ["The Stockade"] = "Stormwind",
    ["Excavation Site"] = "The Barrens", ["City of Dalaran"] = "Hillsbrad",
    ["Gnomeregan"] = "Dun Morogh", ["Razorfen Kraul"] = "The Barrens",
    ["Scarlet Monastery"] = "Tirisfal Glades",
    ["The Drowned City"] = "Wetlands", ["Razorfen Downs"] = "The Barrens",
    ["Uldaman"] = "Badlands", ["Krol'dok Stronghold"] = "Arathi",
    ["Zul'Farrak"] = "Tanaris", ["Maraudon"] = "Desolace",
    ["Temple of Atal'Hakkar"] = "Swamp of Sorrows",
    ["Alcaz Prison"] = "Dustwallow Marsh",
    ["Blackrock Depths"] = "Blackrock Mountain",
    ["Lower Blackrock Spire"] = "Blackrock Mountain",
    ["Dire Maul"] = "Feralas", ["Blackmaw Hold"] = "Felwood",
    ["Scholomance"] = "Western Plaguelands",
    ["Stratholme"] = "Eastern Plaguelands",
    ["Shaper's Terrace"] = "Silithus",
    ["Upper Blackrock Spire"] = "Blackrock Mountain",
}

local PAGE_SIZES = {
    role = { 1040, 720, "LookingForBoost" },
    booster = { 1180, 820, "Booster Window" },
    boostee = { 1180, 820, "Boostee Window" },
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

local function AddBorders(frame, color, thickness)
    local borders = {}
    local edges = {
        { "TOPLEFT", "TOPRIGHT", 0, thickness },
        { "BOTTOMLEFT", "BOTTOMRIGHT", 0, thickness },
        { "TOPLEFT", "BOTTOMLEFT", thickness, 0 },
        { "TOPRIGHT", "BOTTOMRIGHT", thickness, 0 },
    }
    for _, edge in ipairs(edges) do
        local tex = frame:CreateTexture(nil, "BORDER")
        tex:SetPoint(edge[1], frame, edge[1], 0, 0)
        tex:SetPoint(edge[2], frame, edge[2], 0, 0)
        if edge[3] > 0 then tex:SetWidth(edge[3]) end
        if edge[4] > 0 then tex:SetHeight(edge[4]) end
        tex:SetColorTexture(color[1], color[2], color[3], 1)
        table.insert(borders, tex)
    end
    return borders
end

local function Panel(parent, x, y, width, height)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetSize(width, height)
    panel:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    local bg = panel:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(panel)
    bg:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background-Dark")
    bg:SetVertexColor(0.62, 0.52, 0.42, 1)
    AddBorders(panel, COLORS.borderOn, 2)
    return panel
end

local function SerifLabel(parent, text, size, color)
    local label = CreateLabel(parent, text, "GameFontNormal")
    label:SetFont("Fonts\\FRIZQT__.TTF", size, "OUTLINE")
    if color then
        label:SetTextColor(color[1], color[2], color[3])
    end
    return label
end

local function GoldRule(parent, x, y, width)
    local rule = parent:CreateTexture(nil, "ARTWORK")
    rule:SetSize(width, 2)
    rule:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    rule:SetColorTexture(0.62, 0.46, 0.20, 0.9)
    return rule
end

local function AddFooter(page, pageName)
    local status = CreateLabel(page, "", "GameFontHighlightSmall")
    status:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 28, 20)
    status:SetWidth(760)
    status:SetJustifyH("LEFT")
    statusText[pageName] = status
    local tip = CreateLabel(page,
        "LookingForBoost is free. Please tip your boosters!",
        "GameFontHighlightSmall")
    tip:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 28, 42)
    tip:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
    local back = CreateButton(page, "Back", 120, 30)
    back:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -24, 16)
    back:SetScript("OnClick", function() ShowPage("role") end)
end

local function AddStatTiles(page, labels)
    local tiles = {}
    for index, labelText in ipairs(labels) do
        local tile = Panel(page, 548 + (index - 1) * 154, -36, 146, 72)
        local label = CreateLabel(tile, labelText, "GameFontHighlightSmall")
        label:SetPoint("TOP", tile, "TOP", 0, -8)
        label:SetWidth(138)
        label:SetJustifyH("CENTER")
        label:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])
        local value = SerifLabel(tile, "0", 26, COLORS.gold)
        value:SetPoint("TOP", label, "BOTTOM", 0, -4)
        value:SetJustifyH("CENTER")
        tiles[index] = { value = value, label = label }
    end
    return tiles
end

local function AddHeader(page, title, tagline, statLabels)
    local heading = SerifLabel(page, title, 40, COLORS.gold)
    heading:SetPoint("TOPLEFT", page, "TOPLEFT", 36, -44)
    GoldRule(page, 40, -96, 320)
    local tag = CreateLabel(page, tagline, "GameFontHighlight")
    tag:SetPoint("TOPLEFT", page, "TOPLEFT", 40, -106)
    tag:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
    return AddStatTiles(page, statLabels)
end

local function AddFilterBar(page)
    local bar = Panel(page, 24, -140, 520, 38)
    local parts = { "All Dungeons  v", "Lvl 12 - 60  v",
        "Search dungeon...", "Sort: Waiting  v" }
    local x = 14
    for _, text in ipairs(parts) do
        local label = CreateLabel(bar, text, "GameFontHighlightSmall")
        label:SetPoint("LEFT", bar, "LEFT", x, 0)
        label:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])
        x = x + 132
    end
    return bar
end

local function CreateEditBox(parent, width, height)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(width, height or 30)
    local bg = container:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(container)
    bg:SetColorTexture(0.04, 0.035, 0.03, 1)
    AddBorders(container, COLORS.borderOn, 1)
    local box = CreateFrame("EditBox", nil, container)
    box:SetPoint("TOPLEFT", container, "TOPLEFT", 8, -5)
    box:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -8, 5)
    box:SetFontObject("GameFontHighlight")
    box:SetMaxLetters(160)
    box:SetAutoFocus(false)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box.container = container
    return box
end

-- One dungeon row, shared shape on both windows like the concepts:
-- photo left, gold name, level and zone line, detail line, green
-- count, red toggle button right.
local function CreateDungeonRow(parent, name, y, buttonText, onRow, onButton)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(484, 64)
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, y)
    row:RegisterForClicks("LeftButtonUp")

    local bg = row:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(row)
    bg:SetColorTexture(COLORS.tileOff[1], COLORS.tileOff[2],
        COLORS.tileOff[3], 1)

    local art = row:CreateTexture(nil, "ARTWORK")
    art:SetSize(128, 60)
    art:SetPoint("LEFT", row, "LEFT", 2, 0)
    SetDungeonArt(art, name)

    local overlay = row:CreateTexture(nil, "BORDER")
    overlay:SetAllPoints(row)
    overlay:SetColorTexture(0, 0, 0, 0.15)

    local borders = AddBorders(row, COLORS.borderOff, 2)

    local nameLabel = SerifLabel(row, DisplayName(name), 16, COLORS.gold)
    nameLabel:SetPoint("TOPLEFT", row, "TOPLEFT", 144, -7)
    nameLabel:SetWidth(210)

    local zone = CreateLabel(row,
        "Lvl " .. (DUNGEON_LEVELS[name] or "?") .. " - " ..
        (DUNGEON_ZONES[name] or ""), "GameFontHighlightSmall")
    zone:SetPoint("TOPLEFT", row, "TOPLEFT", 144, -30)
    zone:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])

    local detail = CreateLabel(row, "", "GameFontHighlightSmall")
    detail:SetPoint("TOPLEFT", row, "TOPLEFT", 144, -46)
    detail:SetWidth(210)

    local countBg = row:CreateTexture(nil, "ARTWORK")
    countBg:SetSize(64, 22)
    countBg:SetPoint("RIGHT", row, "RIGHT", -104, 0)
    local countText = CreateLabel(row, "0", "GameFontHighlight")
    countText:SetPoint("CENTER", countBg, "CENTER", 0, 0)
    countText:SetJustifyH("CENTER")

    local toggle = CreateButton(row, buttonText, 88, 30)
    toggle:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    toggle:SetScript("OnClick", function() onButton(name) end)

    row:SetScript("OnClick", function() onRow(name) end)

    return {
        button = row, bg = bg, overlay = overlay, borders = borders,
        name = nameLabel, detail = detail, countBg = countBg,
        countText = countText, toggle = toggle,
        checkBadge = { Hide = function() end },
    }
end

local function BuildDungeonList(page, buttonText, onRow, onButton)
    AddFilterBar(page)
    local panel = Panel(page, 24, -186, 520, 552)
    local scroll = CreateFrame("ScrollFrame", nil, panel,
        "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -28, 6)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(486, 29 * 70 + 8)
    scroll:SetScrollChild(child)
    local rows = {}
    for index, name in ipairs(DUNGEONS) do
        rows[name] = CreateDungeonRow(child, name,
            -6 - (index - 1) * 70, buttonText, onRow, onButton)
    end
    return rows
end

local function BuildRolePage(frame)
    local page = CreatePage(frame, "role")

    local heading = SerifLabel(page, "LookingForBoost", 52, COLORS.gold)
    heading:SetPoint("TOP", page, "TOP", 0, -48)
    heading:SetJustifyH("CENTER")
    GoldRule(page, 370, -116, 300)
    local sub = CreateLabel(page,
        "Boostees choose. Boosters get chosen. Nobody gets chased.",
        "GameFontHighlight")
    sub:SetPoint("TOP", page, "TOP", 0, -130)
    sub:SetJustifyH("CENTER")
    sub:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])

    local cards = {
        { "booster", "Booster", "Ragefire Chasm",
          "Offer boosts.\nGet chosen." },
        { "boostee", "Boostee", "Shadowfang Keep",
          "Queue up.\nChoose your booster." },
    }
    for index, cardInfo in ipairs(cards) do
        local key, title, artDungeon, body = cardInfo[1], cardInfo[2],
            cardInfo[3], cardInfo[4]
        local card = Panel(page, 36 + (index - 1) * 500, -168, 468, 452)
        local art = card:CreateTexture(nil, "ARTWORK")
        art:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -14)
        art:SetPoint("TOPRIGHT", card, "TOPRIGHT", -14, -14)
        art:SetHeight(230)
        SetDungeonArt(art, artDungeon)
        local titleLabel = SerifLabel(card, title, 34, COLORS.gold)
        titleLabel:SetPoint("TOP", card, "TOP", 0, -262)
        titleLabel:SetJustifyH("CENTER")
        local bodyLabel = CreateLabel(card, body, "GameFontHighlight")
        bodyLabel:SetPoint("TOP", titleLabel, "BOTTOM", 0, -10)
        bodyLabel:SetJustifyH("CENTER")
        bodyLabel:SetTextColor(COLORS.soft[1], COLORS.soft[2],
            COLORS.soft[3])
        local continueBtn = CreateButton(card,
            "Continue as " .. title, 330, 42)
        continueBtn:SetPoint("BOTTOM", card, "BOTTOM", 0, 26)
        continueBtn:SetScript("OnClick", function() ShowPage(key) end)
    end

    local tip = CreateLabel(page,
        "LookingForBoost is free. Please tip your boosters!",
        "GameFontHighlightSmall")
    tip:SetPoint("BOTTOM", page, "BOTTOM", 0, 34)
    tip:SetJustifyH("CENTER")
    tip:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
end

local function BuildBoosterPage(frame)
    local page = CreatePage(frame, "booster")
    editor.boosterStats = AddHeader(page, "Booster Board",
        "Find a group - Book a boost - Get carried", {
            "Boostees Queued Total", "No Dungeon Selected",
            "Dungeons Boosting", "Remaining Spots Available",
        })
    local visible = CreateLabel(page, "", "GameFontHighlightSmall")
    visible:SetPoint("TOPLEFT", page, "TOPLEFT", 40, -128)
    editor.visibleText = visible
    summaryText.booster = CreateLabel(page, "", "GameFontHighlightSmall")
    summaryText.booster:Hide()

    boosterTiles = BuildDungeonList(page, "Boost",
        function(name)
            selectedDungeon = name
            RefreshTiles()
        end,
        function(name)
            selectedDungeon = name
            DB().booster[name].enabled = not DB().booster[name].enabled
            RefreshTiles()
        end)
    for _, tile in pairs(boosterTiles) do
        tile.boostToggle = tile.toggle
    end

    local panel = Panel(page, 564, -140, 592, 598)
    local art = panel:CreateTexture(nil, "ARTWORK")
    art:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, -10)
    art:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -10, -10)
    art:SetHeight(238)
    editor.art = art
    local shade = panel:CreateTexture(nil, "BORDER")
    shade:SetPoint("BOTTOMLEFT", art, "BOTTOMLEFT", 0, 0)
    shade:SetPoint("BOTTOMRIGHT", art, "BOTTOMRIGHT", 0, 0)
    shade:SetHeight(74)
    shade:SetColorTexture(0, 0, 0, 0.55)
    local name = SerifLabel(panel, "", 34, COLORS.gold)
    name:SetPoint("BOTTOMLEFT", art, "BOTTOMLEFT", 16, 30)
    editor.name = name
    local state = CreateLabel(panel, "", "GameFontHighlight")
    state:SetPoint("BOTTOMLEFT", art, "BOTTOMLEFT", 16, 10)
    editor.state = state

    local infoLabels = { "Gold Per Run", "Run Time",
        "Group Size", "Your Rating" }
    editor.infoTiles = {}
    for index, labelText in ipairs(infoLabels) do
        local tile = Panel(panel, 10 + (index - 1) * 146, -262, 138, 78)
        local label = CreateLabel(tile, labelText,
            "GameFontHighlightSmall")
        label:SetPoint("TOP", tile, "TOP", 0, -8)
        label:SetWidth(130)
        label:SetJustifyH("CENTER")
        label:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])
        editor.infoTiles[index] = tile
    end
    local goldBox = CreateEditBox(editor.infoTiles[1], 110, 34)
    goldBox.container:SetPoint("TOP", editor.infoTiles[1], "TOP", 0, -32)
    editor.gold = goldBox
    local timeBox = CreateEditBox(editor.infoTiles[2], 110, 34)
    timeBox.container:SetPoint("TOP", editor.infoTiles[2], "TOP", 0, -32)
    editor.time = timeBox
    local groupValue = SerifLabel(editor.infoTiles[3], "5-Man", 22,
        COLORS.gold)
    groupValue:SetPoint("TOP", editor.infoTiles[3], "TOP", 0, -34)
    groupValue:SetJustifyH("CENTER")
    editor.groupValue = groupValue
    local ratingValue = SerifLabel(editor.infoTiles[4], "No ratings yet",
        16, COLORS.gold)
    ratingValue:SetPoint("TOP", editor.infoTiles[4], "TOP", 0, -38)
    ratingValue:SetJustifyH("CENTER")

    for _, box in ipairs({ goldBox, timeBox }) do
        local key = box == goldBox and "gold" or "time"
        box:SetScript("OnTextChanged", function(self)
            DB().booster[selectedDungeon][key] = self:GetText()
            local tile = boosterTiles[selectedDungeon]
            if tile then
                local detail, color = BoosterDetailText(selectedDungeon)
                tile.detail:SetText(detail)
                tile.detail:SetTextColor(color[1], color[2], color[3])
            end
        end)
    end

    local notesLabel = SerifLabel(panel, "Boost Notes", 20, COLORS.gold)
    notesLabel:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -356)
    local notesBox = CreateEditBox(panel, 564, 128)
    notesBox.container:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -386)
    notesBox:SetMultiLine(true)
    notesBox:SetScript("OnTextChanged", function(self)
        DB().booster[selectedDungeon].notes = self:GetText()
    end)
    editor.notes = notesBox

    local hint = CreateLabel(panel,
        "Click a row to edit it. Hit Boost on each dungeon you offer and you are visible automatically. Numbers only in Gold and Run Time.",
        "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -528)
    hint:SetWidth(564)
    hint:SetTextColor(COLORS.dim[1], COLORS.dim[2], COLORS.dim[3])

    AddFooter(page, "booster")
end

local function BuildBoosteePage(frame)
    local page = CreatePage(frame, "boostee")
    editor.boosteeStats = AddHeader(page, "Dungeon List",
        "Find a booster - Queue for a dungeon - Get carried", {
            "Boosters Listed Total", "No Dungeon Selected",
            "Dungeons Queued", "Remaining Spots Available",
        })
    summaryText.boostee = CreateLabel(page, "", "GameFontHighlightSmall")
    summaryText.boostee:SetPoint("TOPLEFT", page, "TOPLEFT", 40, -128)
    summaryText.boostee:SetWidth(480)

    boosteeRows = BuildDungeonList(page, "Queue",
        function(name)
            viewedDungeon = name
            RefreshTiles()
        end,
        function(name)
            DB().boostee[name] = not DB().boostee[name]
            DB().queued = CountSelectedBoosteeDungeons() > 0
            viewedDungeon = name
            RefreshTiles()
        end)
    for name, row in pairs(boosteeRows) do
        row.queueBtn = row.toggle
        row.detail:SetText("Lvl " .. (DUNGEON_LEVELS[name] or "?"))
    end

    local panel = Panel(page, 564, -140, 592, 598)
    boosteeBanner = panel:CreateTexture(nil, "ARTWORK")
    boosteeBanner:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, -10)
    boosteeBanner:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -10, -10)
    boosteeBanner:SetHeight(218)
    local shade = panel:CreateTexture(nil, "BORDER")
    shade:SetPoint("BOTTOMLEFT", boosteeBanner, "BOTTOMLEFT", 0, 0)
    shade:SetPoint("BOTTOMRIGHT", boosteeBanner, "BOTTOMRIGHT", 0, 0)
    shade:SetHeight(84)
    shade:SetColorTexture(0, 0, 0, 0.55)
    boosteeHeading = SerifLabel(panel, "", 30, COLORS.gold)
    boosteeHeading:SetPoint("BOTTOMLEFT", boosteeBanner, "BOTTOMLEFT",
        16, 14)
    local privacy = CreateLabel(panel,
        "Boosters cannot see your name or message you. Nothing happens until you choose one, and choosing requests an invite from that booster.",
        "GameFontHighlightSmall")
    privacy:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -240)
    privacy:SetWidth(564)
    privacy:SetTextColor(COLORS.soft[1], COLORS.soft[2], COLORS.soft[3])

    local scroll = CreateFrame("ScrollFrame", nil, panel,
        "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, -282)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -32, 10)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(548, 12 * 142)
    scroll:SetScrollChild(child)

    boosteeEmpty = CreateLabel(child, "", "GameFontHighlight")
    boosteeEmpty:SetPoint("TOPLEFT", child, "TOPLEFT", 24, -40)
    boosteeEmpty:SetWidth(500)
    boosteeEmpty:SetJustifyH("CENTER")

    for index = 1, 12 do
        local cardFrame = Panel(child, 4, -(index - 1) * 142, 540, 132)
        cardFrame:Hide()
        local portrait = cardFrame:CreateTexture(nil, "ARTWORK")
        portrait:SetSize(92, 92)
        portrait:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 12, -12)
        local cardName = SerifLabel(cardFrame, "", 18, COLORS.gold)
        cardName:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 118, -12)
        cardName:SetWidth(290)
        local party = CreateLabel(cardFrame, "", "GameFontHighlight")
        party:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 118, -40)
        local details = CreateLabel(cardFrame, "", "GameFontHighlight")
        details:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 118, -62)
        details:SetWidth(290)
        local notes = CreateLabel(cardFrame, "", "GameFontHighlightSmall")
        notes:SetPoint("TOPLEFT", cardFrame, "TOPLEFT", 118, -84)
        notes:SetWidth(400)
        local activity = CreateLabel(cardFrame, "",
            "GameFontHighlightSmall")
        activity:SetPoint("BOTTOMLEFT", cardFrame, "BOTTOMLEFT", 118, 8)
        activity:SetWidth(400)
        activity:SetTextColor(COLORS.soft[1], COLORS.soft[2],
            COLORS.soft[3])
        local card = {
            frame = cardFrame, portrait = portrait, name = cardName,
            party = party, details = details, notes = notes,
            activity = activity, booster = nil,
        }
        local choose = CreateButton(cardFrame, "Choose", 110, 36)
        choose:SetPoint("TOPRIGHT", cardFrame, "TOPRIGHT", -14, -14)
        choose:SetScript("OnClick", function()
            if not card.booster then
                return
            end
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
                local playerName = UnitName and UnitName("player")
                    or "Boostee"
                ShowInviteRequest(playerName, viewedDungeon, true)
            elseif C_ChatInfo and C_ChatInfo.SendAddonMessage then
                C_ChatInfo.SendAddonMessage("LFB1",
                    "R|" .. viewedDungeon, "WHISPER", card.booster.name)
            end
            SetStatus("boostee", "Invite requested from " ..
                card.booster.name .. " for " .. viewedDungeon ..
                ". They get a popup with your name and can invite you or decline. If they invite you and you join, you leave the queue automatically." ..
                (sampleMode and " (Sample data, no request was sent.)"
                    or ""))
        end)
        card.choose = choose
        boosterCards[index] = card
    end

    AddFooter(page, "boostee")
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
    frame:SetSize(1040, 720)
    frame:SetPoint("CENTER")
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
    bgTex:SetVertexColor(0.72, 0.60, 0.48, 1)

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
