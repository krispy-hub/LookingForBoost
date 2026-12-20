-- LookingForBoost v2.1.38
-- Fresh build matching the style 1 concept art: prompt window,
-- Booster Board, and Dungeon List. Boostees choose, boosters get chosen.
local ADDON_NAME = ...
local VERSION = "2.1.38"
local SERIF = "Fonts\\FRIZQT__.TTF"

local DUNGEONS = {
  {name="Ragefire Chasm", lo=13, hi=18, zone="Orgrimmar", art=131862},
  {name="Hall of Thanes", lo=13, hi=18, zone="Khaz Modan", art=7963781, new=true},
  {name="Ruins of Lordaeron", lo=15, hi=20, zone="Tirisfal Glades", art=7963782, new=true},
  {name="Wailing Caverns", lo=15, hi=24, zone="The Barrens", art=131882},
  {name="The Deadmines", lo=17, hi=26, zone="Westfall", art=131833},
  {name="Shadowfang Keep", lo=20, hi=30, zone="Silverpine Forest", art=131869},
  {name="Blackfathom Deeps", lo=24, hi=32, zone="Ashenvale", art=131823},
  {name="The Stockade", lo=24, hi=32, zone="Stormwind", art=131870},
  {name="Excavation Site", lo=24, hi=29, zone="The Barrens", art=7963776, new=true},
  {name="City of Dalaran", lo=28, hi=33, zone="Alterac Mountains", art=7963775, new=true},
  {name="Gnomeregan", lo=29, hi=38, zone="Dun Morogh", art=131841},
  {name="Razorfen Kraul", lo=29, hi=38, zone="The Barrens", art=131865},
  {name="Scarlet Monastery", lo=30, hi=46, zone="Tirisfal Glades", art=131852},
  {name="The Drowned City", lo=35, hi=40, zone="Eastern Kingdoms", art=7963776, new=true},
  {name="Razorfen Downs", lo=37, hi=46, zone="The Barrens", art=131864},
  {name="Krol'dok Stronghold", lo=40, hi=45, zone="Eastern Kingdoms", art=7963776, new=true},
  {name="Uldaman", lo=41, hi=51, zone="Badlands", art=131876},
  {name="Zul'Farrak", lo=44, hi=54, zone="Tanaris", art=131885},
  {name="Maraudon", lo=46, hi=55, zone="Desolace", art=131850},
  {name="Alcaz Prison", lo=48, hi=53, zone="Dustwallow Marsh", art=7963779, new=true},
  {name="Temple of Atal'Hakkar", lo=50, hi=60, zone="Swamp of Sorrows", art=131872},
  {name="Blackrock Depths", lo=52, hi=60, zone="Blackrock Mountain", art=131824},
  {name="Dire Maul", lo=54, hi=60, zone="Feralas", art=131835},
  {name="Lower Blackrock Spire", lo=55, hi=60, zone="Blackrock Mountain", art=131825},
  {name="Blackmaw Hold", lo=55, hi=60, zone="Kalimdor", art=7963779, new=true},
  {name="Scholomance", lo=58, hi=60, zone="Western Plaguelands", art=131868},
  {name="Stratholme", lo=58, hi=60, zone="Eastern Plaguelands", art=131871},
  {name="Shaper's Terrace", lo=58, hi=60, zone="Kalimdor", art=7963779, new=true},
  {name="Upper Blackrock Spire", lo=58, hi=60, zone="Blackrock Mountain", art=131825},
}
local BY_NAME = {}
for _, d in ipairs(DUNGEONS) do BY_NAME[d.name] = d end

local GOLD = {1, 0.82, 0.25}
local PALE = {0.92, 0.88, 0.78}
local SOFT = {0.72, 0.70, 0.64}
local GREEN = {0.25, 1, 0.45}
local BRONZE = {0.55, 0.40, 0.18}
local DARK = {0.07, 0.055, 0.045}

local frame, pages = nil, {}
local selected = "The Deadmines"
local viewed = "Ragefire Chasm"
local searchText, sortMode, filterMode = "", "Waiting", "All Dungeons"
local hideEmpty = {booster=false, boostee=false}
local remoteBoosters, remoteQueues, requested = {}, {}, {}
local sampleMode = false
local ui = {}

local function DB()
  LookingForBoostDB = LookingForBoostDB or {}
  local db = LookingForBoostDB
  db.booster, db.boostee = db.booster or {}, db.boostee or {}
  db.ratingsGiven = db.ratingsGiven or {}
  db.ratingsSeen = db.ratingsSeen or {}
  for _, d in ipairs(DUNGEONS) do
    db.booster[d.name] = db.booster[d.name] or {enabled=false, gold="", time="", notes=""}
    if db.boostee[d.name] == nil then db.boostee[d.name] = false end
  end
  return db
end
local function partySize() return GetNumGroupMembers and math.max(1, GetNumGroupMembers()) or 1 end
local function spots() return math.max(0, 5 - partySize()) end
local function countBoosting() local n=0 for _,d in ipairs(DUNGEONS) do if DB().booster[d.name].enabled then n=n+1 end end return n end
local function countQueued() local n=0 for _,d in ipairs(DUNGEONS) do if DB().boostee[d.name] then n=n+1 end end return n end
local function isListed() return countBoosting() > 0 end
local function isQueued() return countQueued() > 0 end
local function myName() return UnitName("player") or "" end
local function shortName(name) return string.match(name or "", "^[^-]+") or name or "" end
local function inGroup(name)
  name = string.match(shortName(name), "^%S+") or shortName(name)
  for i = 1, 4 do
    if shortName(UnitName("party" .. i) or "") == name and name ~= "" then return true end
  end
  for i = 1, 40 do
    if shortName(UnitName("raid" .. i) or "") == name and name ~= "" then return true end
  end
  return false
end
-- Ratings are capped: only the most recent rating from each rater counts
-- for a given booster, so repeat runs (or an alt) cannot stack stars.
local function recordRatingSeen(booster, rater, stars, when)
  booster, rater = shortName(booster), shortName(rater)
  stars = tonumber(stars)
  if booster == "" or rater == "" or booster == rater then return end
  if not stars or stars < 1 or stars > 5 then return end
  when = tonumber(when) or time()
  local db = DB()
  db.ratingsSeen[booster] = db.ratingsSeen[booster] or {}
  local old = db.ratingsSeen[booster][rater]
  if not old or when >= (old.when or 0) then
    db.ratingsSeen[booster][rater] = {stars=stars, when=when}
  end
end
local function ratingFor(name)
  name = shortName(name)
  local db = DB()
  local byRater = {}
  for rater, r in pairs(db.ratingsSeen[name] or {}) do byRater[rater] = r end
  local mine = db.ratingsGiven[name]
  if mine and name ~= myName() then
    local old = byRater[myName()]
    if not old or (mine.when or 0) >= (old.when or 0) then byRater[myName()] = mine end
  end
  local total, count = 0, 0
  for _, r in pairs(byRater) do total = total + (r.stars or 0); count = count + 1 end
  if count == 0 then return nil, 0 end
  return total / count, count
end

local function queueCount(name)
  local n = (isQueued() and DB().boostee[name]) and 1 or 0
  local now = time()
  for _, q in pairs(remoteQueues) do
    if q.expiry >= now then for _, dn in ipairs(q.dungeons) do if dn == name then n = n + 1 end end end
  end
  return n
end
local function totalQueued()
  local n, now = isQueued() and 1 or 0, time()
  for _, q in pairs(remoteQueues) do
    if q.expiry >= now then
      for _, dn in ipairs(q.dungeons) do if dn ~= "" then n = n + 1; break end end
    end
  end
  return n
end

local function boostersFor(name)
  local list, now = {}, time()
  if sampleMode and name == "Ragefire Chasm" then
    list = {
      {name="xXxBoost", level=60, class="Mage", gold="5", time="20", notes="Full clear, summon at entrance. Safe, no wipes.", partySize=3, rating=4.9, ratingCount=41},
      {name="DeadminesPro", level=60, class="Druid", gold="5", time="20", notes="Fast runs, loot all yours. Whisper for invite.", partySize=4, rating=4.8, ratingCount=27},
      {name="MageCarryz", level=60, class="Warlock", gold="5", time="20", notes="Summon included. 18 min avg. No low gold.", partySize=2, rating=4.7, ratingCount=19},
    }
  end
  if isListed() and DB().booster[name].enabled then
    local e = DB().booster[name]
    local avg, count = ratingFor(myName())
    table.insert(list, 1, {name=(GetUnitName and GetUnitName("player", true)) or UnitName("player") or "You", level=UnitLevel("player") or 60,
      class=UnitClass("player") or "", gold=e.gold, time=e.time, notes=e.notes,
      partySize=partySize(), isSelf=true, rating=avg, ratingCount=count})
  end
  for sender, r in pairs(remoteBoosters) do
    if r.expiry >= now and r.entries[name] and r.partySize < 5 then
      local e = r.entries[name]
      local avg, count = ratingFor(sender)
      table.insert(list, {name=sender, level=r.level, class=r.class, gold=e.gold,
        time=e.time, notes=e.notes, partySize=r.partySize, current=r.current,
        rating=avg, ratingCount=count})
    end
  end
  return list
end
local function boosterCount(name) return #boostersFor(name) end
local function totalBoosters()
  local seen, n = {}, 0
  for _, d in ipairs(DUNGEONS) do
    for _, b in ipairs(boostersFor(d.name)) do
      if not seen[b.name] then seen[b.name] = true; n = n + 1 end
    end
  end
  return n
end

-- drawing helpers
local function tex(parent, layer, r,g,b,a)
  local t = parent:CreateTexture(nil, layer or "BACKGROUND")
  if r then t:SetColorTexture(r,g,b,a or 1) end
  return t
end
local function panel(parent, x, y, w, h)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(w,h); f:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  local bg = tex(f, "BACKGROUND")
  f.bg = bg
  bg:SetAllPoints(f)
  bg:SetColorTexture(0.085, 0.082, 0.08, 1)
  local edges = {{"TOPLEFT","TOPRIGHT",0,2},{"BOTTOMLEFT","BOTTOMRIGHT",0,2},
    {"TOPLEFT","BOTTOMLEFT",2,0},{"TOPRIGHT","BOTTOMRIGHT",2,0}}
  f.borders = {}
  for _, e in ipairs(edges) do
    local t = tex(f, "BORDER", BRONZE[1], BRONZE[2], BRONZE[3], 1)
    t:SetPoint(e[1], f, e[1], 0, 0); t:SetPoint(e[2], f, e[2], 0, 0)
    if e[3] > 0 then t:SetWidth(e[3]) end
    if e[4] > 0 then t:SetHeight(e[4]) end
    table.insert(f.borders, t)
  end
  return f
end
local function setBorder(f, c) for _,t in ipairs(f.borders or {}) do t:SetColorTexture(c[1],c[2],c[3],1) end end
local function label(parent, text, size, color, x, y, justify, width)
  local l = parent:CreateFontString(nil, "OVERLAY")
  l:SetFont(SERIF, size or 13, "")
  l:SetText(text or "")
  local c = color or PALE
  l:SetTextColor(c[1], c[2], c[3], 1)
  l:SetShadowColor(0,0,0,1); l:SetShadowOffset(1,-1)
  if x then l:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y) end
  l:SetJustifyH(justify or "LEFT")
  if width then l:SetWidth(width) end
  return l
end
local function redButton(parent, text, w, h, x, y, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w,h)
  if x then b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y) end
  b:SetText(text)
  local fs = b:GetFontString()
  if fs then fs:SetFont(SERIF, math.max(13, h*0.42), ""); fs:SetTextColor(1,0.9,0.6,1) end
  if onClick then b:SetScript("OnClick", onClick) end
  return b
end
local function artTex(parent, dungeon, x, y, w, h)
  local t = tex(parent, "ARTWORK")
  t:SetSize(w,h); t:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  local d = BY_NAME[dungeon]
  if d then
    t:SetTexture(d.art)
    if d.art > 7000000 then t:SetTexCoord(0.43,0.57,0.22,0.78)
    else t:SetTexCoord(0.04,0.82,0.30,0.70) end
  end
  return t
end
local function setArt(t, dungeon)
  local d = BY_NAME[dungeon]; if not d then return end
  t:SetTexture(d.art)
  if d.art > 7000000 then t:SetTexCoord(0.43,0.57,0.22,0.78)
  else t:SetTexCoord(0.04,0.82,0.30,0.70) end
end
local function goldRule(parent, x, y, w)
  local t = tex(parent, "ARTWORK", BRONZE[1], BRONZE[2], BRONZE[3], 0.9)
  t:SetSize(w, 1); t:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  local diamond = label(parent, "*", 14, GOLD, x + w/2 - 4, y + 7, "CENTER")
  return t
end
local function editBox(parent, x, y, w, h, multiline, maxLetters)
  local box = panel(parent, x, y, w, h)
  local e = CreateFrame("EditBox", nil, box)
  e:SetPoint("TOPLEFT", box, "TOPLEFT", 8, -5)
  e:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -8, 5)
  e:SetFont(SERIF, 14, "")
  e:SetTextColor(PALE[1], PALE[2], PALE[3], 1)
  e:SetAutoFocus(false)
  e:SetMaxLetters(maxLetters or 80)
  if multiline then e:SetMultiLine(true) end
  e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  e:SetScript("OnEnterPressed", function(self) if not multiline then self:ClearFocus() end end)
  e.box = box
  return e
end

local RefreshAll
local function showPage(name)
  for n, p in pairs(pages) do p:SetShown(n == name) end
  local sizes = {prompt={1120,780}, booster={1240,840}, boostee={1240,840}}
  frame:SetSize(sizes[name][1], sizes[name][2])
  if RefreshAll then RefreshAll() end
end

local function buildPrompt()
  local page = CreateFrame("Frame", nil, frame); page:SetAllPoints(frame); pages.prompt = page
  label(page, "LookingForBoost", 15, GOLD, 34, -30)
  label(page, "v" .. VERSION .. " - WoW Forever", 11, SOFT, 34, -50)
  label(page, "|cff33aaff*|r Connected", 11, SOFT, 34, -66)
  local title = label(page, "LookingForBoost", 46, GOLD, 0, -44, "CENTER", 1120)
  goldRule(page, 360, -108, 400)
  label(page, "Boostees choose. Boosters get chosen. Nobody gets chased.", 17, PALE, 0, -128, "CENTER", 1120)
  goldRule(page, 210, -158, 700)
  local cards = {
    {key="booster", title="Booster", art="Ragefire Chasm", line1="Offer boosts.", line2="Get chosen.", btn="Continue as Booster"},
    {key="boostee", title="Boostee", art="Wailing Caverns", line1="Queue up.", line2="Choose your booster.", btn="Continue as Boostee"},
  }
  for i, c in ipairs(cards) do
    local x = 44 + (i-1) * 532
    local card = panel(page, x, -182, 500, 500)
    artTex(card, c.art, 14, -14, 472, 258)
    label(card, c.title, 32, GOLD, 0, -292, "CENTER", 500)
    label(card, c.line1, 16, PALE, 0, -336, "CENTER", 500)
    label(card, c.line2, 16, PALE, 0, -358, "CENTER", 500)
    goldRule(card, 170, -396, 160)
    redButton(card, c.btn, 330, 44, 85, -424, function() showPage(c.key) end)
  end
  goldRule(page, 210, -706, 700)
  label(page, "LookingForBoost is free. Please tip your boosters!", 13, SOFT, 0, -726, "CENTER", 1120)
  label(page, "Made for Forever - /lfb", 11, SOFT, 950, -748, "RIGHT", 140)
end

local function statTile(parent, x, title)
  local ttl = label(parent, title, 10, SOFT, x + 14, -10, "LEFT", 150)
  local val = label(parent, "0", 26, GOLD, x + 14, -24)
  local sub = label(parent, "", 11, SOFT, x + 14, -52)
  return {title=ttl, value=val, sub=sub}
end

local function sortedDungeons(side)
  local list = {}
  for _, d in ipairs(DUNGEONS) do
    local ok = true
    if searchText ~= "" and not string.find(string.lower(d.name), searchText, 1, true) then ok = false end
    if side and hideEmpty[side] then
      if side == "booster" and queueCount(d.name) == 0 and not DB().booster[d.name].enabled then ok = false end
      if side == "boostee" and boosterCount(d.name) == 0 and not DB().boostee[d.name] then ok = false end
    end
    if ok then table.insert(list, d) end
  end
  if sortMode == "Waiting" then
    table.sort(list, function(a,b) local qa,qb = queueCount(a.name), queueCount(b.name)
      if qa ~= qb then return qa > qb end return a.lo < b.lo end)
  elseif sortMode == "Name" then
    table.sort(list, function(a,b) return a.name < b.name end)
  else
    table.sort(list, function(a,b) if a.lo ~= b.lo then return a.lo < b.lo end return a.name < b.name end)
  end
  return list
end

local function buildList(page, side)
  local listPanel = panel(page, 28, -140, 552, 636)
  -- filter bar
  local search = editBox(listPanel, 10, -10, 400, 28, false, 40)
  local hideLabel = side == "booster" and "Hide Empty" or "Hide Empty"
  redButton(listPanel, hideLabel, 114, 28, 418, -10, function(self)
    hideEmpty[side] = not hideEmpty[side]
    self:SetText(hideEmpty[side] and "Show All" or "Hide Empty")
    RefreshAll()
  end)
  search:SetScript("OnTextChanged", function(self)
    local t = self:GetText()
    if t == "Search dungeon..." then return end
    searchText = string.lower(t); RefreshAll()
  end)
  search:SetText("Search dungeon...")
  search:SetScript("OnEditFocusGained", function(self) if self:GetText() == "Search dungeon..." then self:SetText("") end end)
  local sorts = {"Waiting", "Name", "Level"}

  local scroll = CreateFrame("ScrollFrame", nil, listPanel, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 8, -48)
  scroll:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -30, 8)
  local child = CreateFrame("Frame", nil, scroll)
  child:SetSize(514, 2100); scroll:SetScrollChild(child)

  local rows = {}
  for i = 1, #DUNGEONS do
    local row = panel(child, 2, -2 - (i-1)*70, 510, 64)
    local art = artTex(row, DUNGEONS[i].name, 5, -5, 118, 54)
    local name = label(row, "", 17, GOLD, 134, -7)
    local line1 = label(row, "", 12, PALE, 134, -30)
    local line2 = label(row, "", 12, SOFT, 134, -46)
    local wait = label(row, "", 13, GREEN, 290, -24, "RIGHT", 82)
    local btn = redButton(row, side == "booster" and "Boost" or "Queue", 122, 30, 380, -17)
    local click = CreateFrame("Button", nil, row)
    click:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0); click:SetSize(372, 64)
    rows[i] = {frame=row, art=art, name=name, line1=line1, line2=line2, wait=wait, btn=btn, click=click}
  end
  return rows
end

local function refreshRows(rows, side)
  local list = sortedDungeons(side)
  for i, row in ipairs(rows) do
    local d = list[i]
    if not d then row.frame:Hide()
    else
      row.frame:Show()
      row.frame:SetPoint("TOPLEFT", row.frame:GetParent(), "TOPLEFT", 2, -2 - (i-1)*70)
      setArt(row.art, d.name)
      row.name:SetText(d.name .. (d.new and " |cff00ccff(New)|r" or ""))
      row.line1:SetText("Lvl " .. d.lo .. " - " .. d.hi .. " - " .. d.zone)
      if side == "booster" then
        local e = DB().booster[d.name]
        if e.enabled and (e.gold ~= "" or e.time ~= "") then
          row.line2:SetText((e.gold ~= "" and (e.gold .. "g") or "") ..
            (e.time ~= "" and (" - " .. e.time .. " min") or ""))
        else row.line2:SetText("") end
        row.wait:SetText("|cff33ff66*|r " .. queueCount(d.name) .. " waiting")
        row.btn:SetText(e.enabled and "Stop Boosting" or "Boost")
        if row.frame.bg then
          if e.enabled then row.frame.bg:SetColorTexture(0.24, 0.20, 0.09, 1)
          else row.frame.bg:SetColorTexture(0.085, 0.082, 0.08, 1) end
        end
        setBorder(row.frame, (e.enabled or d.name == selected) and GOLD or BRONZE)
        row.click:SetScript("OnClick", function() selected = d.name; RefreshAll() end)
        row.btn:SetScript("OnClick", function()
          selected = d.name
          DB().booster[d.name].enabled = not DB().booster[d.name].enabled
          RefreshAll(); BroadcastSync(false)
          if not DB().booster[d.name].enabled and SendSyncMessage then SendSyncMessage("Y|" .. d.name) end
        end)
      else
        row.line2:SetText("")
        row.wait:SetText("|cff33ff66*|r " .. #boostersFor(d.name) .. " listed")
        row.btn:SetText(DB().boostee[d.name] and "Leave Queue" or "Queue")
        if row.frame.bg then
          if DB().boostee[d.name] then row.frame.bg:SetColorTexture(0.24, 0.20, 0.09, 1)
          else row.frame.bg:SetColorTexture(0.085, 0.082, 0.08, 1) end
        end
        setBorder(row.frame, (DB().boostee[d.name] or d.name == viewed) and GOLD or BRONZE)
        row.click:SetScript("OnClick", function() viewed = d.name; RefreshAll() end)
        row.btn:SetScript("OnClick", function()
          viewed = d.name
          DB().boostee[d.name] = not DB().boostee[d.name]
          RefreshAll(); BroadcastSync(false)
        end)
      end
    end
  end
end

local function header(page, title, tagline)
  label(page, title, 38, GOLD, 130, -46, "CENTER", 380)
  goldRule(page, 190, -94, 260)
  label(page, tagline, 14, PALE, 110, -110, "CENTER", 420)
  local strip = panel(page, 536, -62, 676, 68)
  for i = 2, 4 do
    local div = tex(strip, "BORDER", BRONZE[1], BRONZE[2], BRONZE[3], 1)
    div:SetSize(1, 48); div:SetPoint("TOPLEFT", strip, "TOPLEFT", (i-1)*169, -10)
  end
  local tiles = {}
  for i = 1, 4 do tiles[i] = statTile(strip, (i-1)*169, "") end
  return tiles
end
local function footer(page, side)
  label(page, "LookingForBoost v" .. VERSION .. " - WoW Forever - |cff33aaff*|r Connected", 10, SOFT, 34, -780)
  label(page, "LookingForBoost is free. Please tip your boosters!", 13, SOFT, 34, -800)
  local status = label(page, "", 13, PALE, 430, -800, "LEFT", 560)
  redButton(page, "Back", 110, 30, 1100, -794, function() showPage("prompt") end)
  return status
end

local function buildBooster()
  local page = CreateFrame("Frame", nil, frame); page:SetAllPoints(frame); pages.booster = page
  ui.boosterTiles = header(page, "Booster Board", "Find a group - Book a boost - Get carried")
  ui.boosterRows = buildList(page, "booster")
  local right = panel(page, 596, -140, 616, 636)
  ui.banner = artTex(right, selected, 10, -10, 596, 252)
  local shade = tex(right, "BORDER", 0,0,0,0.55); shade:SetSize(596,74); shade:SetPoint("TOPLEFT", right, "TOPLEFT", 10, -188)
  ui.bannerWait = label(right, "", 13, GREEN, 420, -24, "RIGHT", 170)
  ui.bannerName = label(right, "", 34, GOLD, 24, -204)
  ui.bannerSub = label(right, "", 14, PALE, 24, -242)
  -- four info tiles
  local function infoTile(x, title)
    local t = panel(right, x, -278, 144, 78)
    label(t, title, 10, SOFT, 12, -10)
    return t
  end
  local goldTile = infoTile(10, "GOLD PER RUN")
  ui.goldBox = editBox(goldTile, 10, -30, 86, 32, false, 8)
  label(goldTile, "g", 18, GOLD, 104, -36)
  label(goldTile, "per character", 10, SOFT, 12, -64)
  local timeTile = infoTile(162, "RUN TIME")
  ui.timeBox = editBox(timeTile, 10, -30, 86, 32, false, 8)
  label(timeTile, "min", 14, GOLD, 104, -38)
  label(timeTile, "avg. clear", 10, SOFT, 12, -64)
  local groupTile = infoTile(314, "SPOTS LEFT")
  ui.spotsValue = label(groupTile, "", 26, GOLD, 12, -28)
  ui.spotsLabel = label(groupTile, "in your party", 12, GREEN, 12, -60)
  local ratingTile = infoTile(466, "BOOSTER RATING")
  ui.ratingValue = label(ratingTile, "No ratings yet", 15, GOLD, 12, -34)
  ui.ratingSub = label(ratingTile, "shown after 3", 10, SOFT, 12, -58)
  ui.goldBox:SetScript("OnTextChanged", function(self) DB().booster[selected].gold = self:GetText() end)
  ui.timeBox:SetScript("OnTextChanged", function(self) DB().booster[selected].time = self:GetText() end)
  label(right, "BOOST NOTES", 16, GOLD, 14, -372)
  ui.notesBox = editBox(right, 10, -398, 596, 118, true, 200)
  ui.notesBox:SetScript("OnTextChanged", function(self) DB().booster[selected].notes = self:GetText() end)
  ui.boostState = label(right, "", 14, GREEN, 14, -534)
  ui.boosterStatus = footer(page, "booster")
end

local function buildBoostee()
  local page = CreateFrame("Frame", nil, frame); page:SetAllPoints(frame); pages.boostee = page
  ui.boosteeTiles = header(page, "Dungeon List", "Find a booster - Queue for a dungeon - Get carried")
  ui.boosteeRows = buildList(page, "boostee")
  local right = panel(page, 596, -140, 616, 636)
  ui.eBanner = artTex(right, viewed, 10, -10, 596, 252)
  local shade = tex(right, "BORDER", 0,0,0,0.55); shade:SetSize(596,84); shade:SetPoint("TOPLEFT", right, "TOPLEFT", 10, -178)
  ui.eBannerWait = label(right, "", 13, GREEN, 400, -24, "RIGHT", 190)
  label(right, "Boosters For", 18, PALE, 24, -192)
  ui.eBannerName = label(right, "", 34, GOLD, 24, -214)
  ui.eBannerSub = label(right, "", 14, PALE, 24, -250)
  label(right, "Boosters cannot see your name or message you. Nothing happens until you request a boost.", 11, SOFT, 14, -272, "LEFT", 590)
  local scroll = CreateFrame("ScrollFrame", nil, right, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", right, "TOPLEFT", 8, -294)
  scroll:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", -30, 8)
  local child = CreateFrame("Frame", nil, scroll); child:SetSize(578, 900); scroll:SetScrollChild(child)
  ui.cards = {}
  for i = 1, 8 do
    local card = panel(child, 2, -2 - (i-1)*118, 574, 110)
    local portrait = artTex(card, viewed, 8, -8, 82, 82)
    local name = label(card, "", 18, GOLD, 102, -10)
    local online = label(card, "", 12, GREEN, 102, -34)
    local lvl = label(card, "", 12, PALE, 102, -52)
    local stars = label(card, "", 14, GOLD, 102, -72)
    local spotsL = label(card, "", 20, GOLD, 250, -18, "CENTER", 90)
    label(card, "party spots open", 10, SOFT, 250, -46, "CENTER", 90)
    local price = label(card, "", 20, GOLD, 348, -18, "CENTER", 80)
    label(card, "per run", 10, SOFT, 348, -46, "CENTER", 80)
    local timeL = label(card, "", 20, GOLD, 434, -18, "CENTER", 80)
    label(card, "avg. clear", 10, SOFT, 434, -46, "CENTER", 80)
    local notes = label(card, "", 12, PALE, 250, -72, "LEFT", 310)
    local choose = redButton(card, "Request Boost", 142, 34, 422, -62)
    ui.cards[i] = {frame=card, portrait=portrait, name=name, online=online, lvl=lvl,
      stars=stars, spots=spotsL, price=price, time=timeL, notes=notes, choose=choose}
  end
  ui.empty = label(right, "No boosters listed for this dungeon yet.\n\nWhen boosters list themselves, they will appear here with their price, run details, and how full their party is. You pick who to request an invite from.", 14, SOFT, 60, -360, "CENTER", 500)
  ui.boosteeStatus = footer(page, "boostee")
end

local function setTile(t, title, value, sub)
  t.title:SetText(title); t.value:SetText(tostring(value)); t.sub:SetText(sub or "")
end

RefreshAll = function()
  if not frame then return end
  DB()
  if ui.boosterTiles then
    setTile(ui.boosterTiles[1], "BOOSTEES QUEUED TOTAL", totalQueued(), "across all dungeons")
    setTile(ui.boosterTiles[2], string.upper(selected), queueCount(selected), "waiting now")
    setTile(ui.boosterTiles[3], "DUNGEONS BOOSTING", countBoosting(), isListed() and "Visible To Boostees" or "Not Visible Yet")
    setTile(ui.boosterTiles[4], "SPOTS AVAILABLE", spots(), "in your party")
    refreshRows(ui.boosterRows, "booster")
    local d = BY_NAME[selected]
    setArt(ui.banner, selected)
    ui.bannerName:SetText(d.name)
    ui.bannerSub:SetText(d.zone .. " - Dungeon - Lvl " .. d.lo .. " - " .. d.hi)
    ui.bannerWait:SetText("|cff33ff66*|r " .. queueCount(selected) .. " waiting now")
    if ui.spotsValue then ui.spotsValue:SetText(spots()) end
    if ui.ratingValue then
      local avg, count = ratingFor(myName())
      if count >= 3 then
        ui.ratingValue:SetText(string.format("%.1f stars", avg))
        ui.ratingSub:SetText(count .. " ratings")
      elseif count > 0 then
        ui.ratingValue:SetText("No ratings yet")
        ui.ratingSub:SetText(count .. " rating(s), shown after 3")
      else
        ui.ratingValue:SetText("No ratings yet")
        ui.ratingSub:SetText("shown after 3")
      end
    end
    if not ui.goldBox:HasFocus() then ui.goldBox:SetText(DB().booster[selected].gold) end
    if not ui.timeBox:HasFocus() then ui.timeBox:SetText(DB().booster[selected].time) end
    if not ui.notesBox:HasFocus() then ui.notesBox:SetText(DB().booster[selected].notes) end
    ui.boostState:SetText(DB().booster[selected].enabled and
      "|cff33ff66Boosting this dungeon. Boostees can see you.|r" or
      "Hit Boost on this dungeon to offer it.")
    ui.boosterStatus:SetText(isListed() and
      ("You are listed as a booster for " .. countBoosting() .. " dungeon(s).") or
      "Hit Boost on the dungeons you offer. You are visible automatically.")
  end
  if ui.boosteeTiles then
    setTile(ui.boosteeTiles[1], "BOOSTERS LISTED TOTAL", totalBoosters(), "across all dungeons")
    setTile(ui.boosteeTiles[2], string.upper(viewed), #boostersFor(viewed), "boosters available")
    setTile(ui.boosteeTiles[3], "DUNGEONS QUEUED", countQueued(), isQueued() and "In Queue" or "Not Queued Yet")
    setTile(ui.boosteeTiles[4], "SPOTS AVAILABLE", spots(), "in your party")
    refreshRows(ui.boosteeRows, "boostee")
    local d = BY_NAME[viewed]
    setArt(ui.eBanner, viewed)
    ui.eBannerName:SetText(d.name)
    ui.eBannerSub:SetText(d.zone .. " - Dungeon - Lvl " .. d.lo .. " - " .. d.hi)
    ui.eBannerWait:SetText("|cff33ff66*|r " .. #boostersFor(viewed) .. " boosters available")
    local list = boostersFor(viewed)
    ui.empty:SetShown(#list == 0)
    for i, card in ipairs(ui.cards) do
      local b = list[i]
      if not b then card.frame:Hide()
      else
        card.frame:Show()
        setArt(card.portrait, viewed)
        card.name:SetText(b.name)
        card.online:SetText("|cff33aaff*|r Online")
        card.lvl:SetText("Lvl " .. b.level .. " - " .. b.class)
        if b.ratingCount and b.ratingCount >= 3 then
          card.stars:SetText(string.format("%.1f stars (%d)", b.rating, b.ratingCount))
        elseif b.ratingCount and b.ratingCount > 0 then
          card.stars:SetText(b.ratingCount .. " rating(s), shown after 3")
        else card.stars:SetText("No ratings yet") end
        card.spots:SetText(math.max(0, 5 - b.partySize))
        card.price:SetText(b.gold ~= "" and (b.gold .. "g") or "-")
        card.time:SetText(b.time ~= "" and (b.time .. " min") or "-")
        card.notes:SetText(b.notes or "")
        local key = b.name .. "|" .. viewed
        card.choose:SetText(requested[key] and "Requested..." or "Request Boost")
        card.choose:SetScript("OnClick", function()
          requested[key] = true
          if C_Timer and C_Timer.After then
            C_Timer.After(30, function() requested[key] = nil; RefreshAll() end)
          end
          if b.isSelf or sampleMode then
            ShowInviteRequest(UnitName("player") or "Boostee", viewed, true)
          elseif C_ChatInfo and C_ChatInfo.SendAddonMessage then
            if shortName(b.name) ~= myName() then
              DB().run = {booster=shortName(b.name), dungeon=viewed,
                joined=inGroup(b.name), at=time()}
            end
            C_ChatInfo.SendAddonMessage("LFB1", "R|" .. viewed, "WHISPER", b.name)
          end
          ui.boosteeStatus:SetText("Invite requested from " .. b.name .. " for " .. viewed .. ".")
          RefreshAll()
        end)
      end
    end
    ui.boosteeStatus:SetText(isQueued() and
      ("You are in queue for " .. countQueued() .. " dungeon(s). Boosters see only an anonymous count.") or
      "Hit Queue on dungeons to join anonymously, then choose your booster.")
  end
end

-- invite request popup
local popup = nil
function ShowInviteRequest(requester, dungeon, isPreview)
  if not popup then
    popup = panel(UIParent, 0, 0, 440, 250)
    popup:ClearAllPoints(); popup:SetPoint("CENTER", UIParent, "CENTER", 0, 180)
    popup:SetFrameStrata("FULLSCREEN_DIALOG"); popup:SetFrameLevel(100)
    popup:SetMovable(true); popup:EnableMouse(true)
    local bg = tex(popup, "BACKGROUND", 0.145, 0.14, 0.135, 1)
    bg:SetAllPoints(popup)
    goldRule(popup, 120, -52, 200)
    popup:RegisterForDrag("LeftButton")
    popup:SetScript("OnDragStart", popup.StartMoving)
    popup:SetScript("OnDragStop", popup.StopMovingOrSizing)
    label(popup, "Boost Request", 24, GOLD, 0, -18, "CENTER", 440)
    popup.text = label(popup, "", 16, PALE, 24, -72, "CENTER", 392)
    popup.accept = CreateFrame("Button", nil, popup, "UIPanelButtonTemplate,SecureActionButtonTemplate")
    popup.accept:SetSize(150, 38); popup.accept:SetPoint("BOTTOMLEFT", popup, "BOTTOMLEFT", 36, 24)
    popup.accept:SetText("Invite")
    popup.accept:SetAttribute("type", "macro")
    popup.accept:RegisterForClicks("AnyUp", "AnyDown")
    popup.accept:SetScript("PostClick", function()
      if not popup.isPreview then
        if C_PartyInfo and C_PartyInfo.InviteUnit then C_PartyInfo.InviteUnit(popup.requester)
        elseif InviteUnit then InviteUnit(popup.requester) end
      end
      popup:Hide()
    end)
    popup.decline = redButton(popup, "Decline", 150, 38, 234, -168, function()
      if not popup.isPreview and C_ChatInfo and C_ChatInfo.SendAddonMessage then
        C_ChatInfo.SendAddonMessage("LFB1", "D|" .. popup.dungeon, "WHISPER", popup.requester)
      end
      popup:Hide()
    end)
  end
  popup.requester, popup.dungeon, popup.isPreview = requester, dungeon, isPreview
  popup.text:SetText(requester .. " wants a boost in\n" .. dungeon ..
    "\n\nInvite them to your party?" ..
    (isPreview and "\n\nPreview: this popup appears on the booster screen." or ""))
  popup.accept:SetAttribute("macrotext", "/invite " .. requester)
  popup:Show()
end

-- rating prompt, shown after leaving the booster's party
local ratingPopup = nil
local function ShowRatingPrompt(booster, dungeon)
  booster = shortName(booster)
  if booster == "" or booster == myName() then return end
  if not ratingPopup then
    ratingPopup = panel(UIParent, 0, 0, 460, 250)
    ratingPopup:ClearAllPoints(); ratingPopup:SetPoint("CENTER", UIParent, "CENTER", 0, 160)
    ratingPopup:SetFrameStrata("FULLSCREEN_DIALOG"); ratingPopup:SetFrameLevel(110)
    ratingPopup:SetMovable(true); ratingPopup:EnableMouse(true)
    local rbg = tex(ratingPopup, "BACKGROUND", 0.145, 0.14, 0.135, 1); rbg:SetAllPoints(ratingPopup)
    ratingPopup:RegisterForDrag("LeftButton")
    ratingPopup:SetScript("OnDragStart", ratingPopup.StartMoving)
    ratingPopup:SetScript("OnDragStop", ratingPopup.StopMovingOrSizing)
    label(ratingPopup, "Rate Your Booster", 22, GOLD, 0, -20, "CENTER", 460)
    ratingPopup.text = label(ratingPopup, "", 15, PALE, 24, -62, "CENTER", 412)
    ratingPopup.stars = {}
    for i = 1, 5 do
      local btn = redButton(ratingPopup, i .. " *", 72, 42, 28 + (i-1)*82, -128, function()
        if ratingPopup.done then return end
        ratingPopup.done = true
        ratingPopup:Hide()
        local b = ratingPopup.booster
        if b and b ~= myName() then
          DB().ratingsGiven[b] = {stars=i, dungeon=ratingPopup.dungeon, when=time()}
          recordRatingSeen(b, myName(), i, time())
          print("|cffffd100LookingForBoost:|r You rated " .. b .. " " .. i ..
            " star(s). Only your most recent rating counts.")
          if BroadcastSync then BroadcastSync(false) end
          if frame and frame:IsShown() then RefreshAll() end
        end
        ratingPopup:Hide()
      end)
      ratingPopup.stars[i] = btn
    end
    label(ratingPopup, "1 is poor, 5 is great. One rating per run.", 12, SOFT, 0, -184, "CENTER", 460)
    redButton(ratingPopup, "Skip", 130, 34, 165, -206, function() ratingPopup:Hide() end)
  end
  ratingPopup.booster, ratingPopup.dungeon, ratingPopup.done = booster, dungeon, false
  ratingPopup.text:SetText("How was your run with " .. booster ..
    " in " .. (dungeon or "the dungeon") .. "?")
  ratingPopup:Show()
end

-- sync
local PREFIX, CHANNEL = "LFB1", "lfbsync"
local syncSent, syncReceived = 0, 0
local delistedAt = {}
local channelWarned = false
local function clean(v) return string.gsub(v or "", "[|~;,]", " ") end
-- In the Forever client GetChannelName(CHANNEL) can return 1 with a nil name
-- when the channel is not actually joined. Index 1 is General, so an index
-- alone is not proof of membership: verify the name at that index matches.
local function syncChannelIndex()
  if not GetChannelName then return nil end
  local index = GetChannelName(CHANNEL)
  if index and index > 0 then
    local _, name = GetChannelName(index)
    if name and string.lower(name) == CHANNEL then return index end
  end
  return nil
end
local function ensureSyncChannel()
  local index = syncChannelIndex()
  if index then channelWarned = false; return index end
  if JoinChannelByName then JoinChannelByName(CHANNEL) end
  index = syncChannelIndex()
  if index then
    channelWarned = false
  elseif not channelWarned then
    channelWarned = true
    print("|cffffd100LookingForBoost:|r sync channel not joined yet, retrying automatically. No action needed.")
  end
  return index
end
local function tradeChannelIndex()
  if not GetChannelList then return nil end
  local list = {GetChannelList()}
  for i = 1, #list, 3 do
    local id, name = list[i], list[i+1]
    if name and string.find(string.lower(name), "trade", 1, true) and not string.find(string.lower(name), "local", 1, true) then
      return id
    end
  end
  return nil
end
function SendSyncMessage(msg)
  local index = ensureSyncChannel()
  local trade = tradeChannelIndex()
  local sendAddon = (C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage
  if index and sendAddon then sendAddon(PREFIX, msg, "CHANNEL", index) end
  if SendChatMessage then
    if index then SendChatMessage(PREFIX .. ":" .. msg, "CHANNEL", nil, index) end
    if trade and trade ~= index then SendChatMessage(PREFIX .. ":" .. msg, "CHANNEL", nil, trade) end
  end
end
function BroadcastSync(askOthers)
  if not GetChannelName then return end
  local sendAddon = (C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage
  if not sendAddon then return end
  local index = ensureSyncChannel()
  local trade = tradeChannelIndex()
  if not index and not trade then return end
  local function send(msg)
    syncSent = syncSent + 1
    if index then sendAddon(PREFIX, msg, "CHANNEL", index) end
    if SendChatMessage then
      if index then SendChatMessage(PREFIX .. ":" .. msg, "CHANNEL", nil, index) end
      if trade and trade ~= index then SendChatMessage(PREFIX .. ":" .. msg, "CHANNEL", nil, trade) end
    end
  end
  if isListed() then
    local entries = {}
    for _, d in ipairs(DUNGEONS) do
      local e = DB().booster[d.name]
      if e.enabled then
        table.insert(entries, d.name .. "~" .. clean(e.gold) .. "~~" .. clean(e.time) .. "~" .. clean(e.notes))
      end
    end
    local current = ""
    if IsInInstance and IsInInstance() and GetInstanceInfo then current = GetInstanceInfo() or "" end
    local head = "L|" .. (UnitLevel("player") or 60) .. "|" .. (UnitClass("player") or "") ..
      "|" .. partySize() .. "|" .. clean(current) .. "|"
    local chunk = ""
    for _, entry in ipairs(entries) do
      if chunk ~= "" and string.len(head) + string.len(chunk) + string.len(entry) + 1 > 230 then
        send(head .. chunk); chunk = entry
      elseif chunk == "" then chunk = entry
      else chunk = chunk .. ";" .. entry end
    end
    if chunk ~= "" then send(head .. chunk) end
  end
  local q = {}
  for _, d in ipairs(DUNGEONS) do if DB().boostee[d.name] then table.insert(q, d.name) end end
  send("Q|" .. table.concat(q, ","))
  if not isListed() then send("X|") end
  local ratingEntries = {}
  for booster, r in pairs(DB().ratingsGiven) do
    if shortName(booster) ~= myName() then
      table.insert(ratingEntries, clean(booster) .. "~" .. (r.stars or 0) .. "~" .. (r.when or 0))
    end
  end
  local chunk = ""
  for _, entry in ipairs(ratingEntries) do
    if chunk ~= "" and string.len(chunk) + string.len(entry) + 1 > 230 then
      send("S|" .. chunk); chunk = entry
    elseif chunk == "" then chunk = entry
    else chunk = chunk .. ";" .. entry end
  end
  if chunk ~= "" then send("S|" .. chunk) end
  if askOthers then send("PING") end
end
local function split(text, sep)
  local out = {}
  for f in string.gmatch((text or "") .. sep, "([^" .. sep .. "]*)" .. sep) do table.insert(out, f) end
  return out
end
local function handleSync(message, sender)
  syncReceived = syncReceived + 1
  sender = string.match(sender, "^[^-]+") or sender
  local me = UnitName("player") or ""
  if sender == "" or sender == me or string.sub(sender, 1, string.len(me) + 1) == me .. " " then return end
  local kind, now = string.sub(message, 1, 1), time()
  if kind == "L" then
    local f = split(message, "|")
    local remote = {level=tonumber(f[2]) or 60, class=f[3] or "", partySize=tonumber(f[4]) or 1,
      current=f[5] ~= "" and f[5] or nil, entries={}, expiry=now+75}
    for _, entryText in ipairs(split(f[6] or "", ";")) do
      local p = split(entryText, "~")
      if p[1] and p[1] ~= "" then
        remote.entries[p[1]] = {gold=p[2] or "", time=p[4] or "", notes=p[5] or ""}
      end
    end
    local old = remoteBoosters[sender]
    remote.seenAt = now
    if old and old.expiry >= now and old.seenAt and now - old.seenAt <= 3 then
      for k, v in pairs(old.entries) do
        if not remote.entries[k] then remote.entries[k] = v end
      end
    end
    remoteBoosters[sender] = remote
  elseif kind == "X" then
    remoteBoosters[sender] = nil
    delistedAt[sender] = now
  elseif kind == "Y" then
    local r = remoteBoosters[sender]
    if r then r.entries[split(message, "|")[2] or ""] = nil end
  elseif kind == "Q" then
    remoteQueues[sender] = {dungeons=split(split(message, "|")[2] or "", ","), expiry=now+75}
  elseif message == "PING" then
    BroadcastSync(false); return
  elseif kind == "R" then
    ShowInviteRequest(sender, split(message, "|")[2] or "", false); return
  elseif kind == "S" then
    for _, entryText in ipairs(split(split(message, "|")[2] or "", ";")) do
      local p = split(entryText, "~")
      if p[1] then recordRatingSeen(p[1], sender, p[2], p[3]) end
    end
  elseif kind == "D" then
    if DB().run and DB().run.booster == sender then DB().run = nil end
    for key in pairs(requested) do
      if string.find(key, sender, 1, true) == 1 then requested[key] = nil end
    end
    if ui.boosteeStatus then ui.boosteeStatus:SetText(sender .. " declined. You can choose another booster.") end
  end
  if frame and frame:IsShown() then RefreshAll() end
end

local function buildFrame()
  if frame then return frame end
  frame = CreateFrame("Frame", "LookingForBoostMainFrame", UIParent, "BasicFrameTemplate")
  frame:SetSize(1120, 780); frame:SetPoint("CENTER"); frame:SetFrameStrata("DIALOG")
  frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  local bg = tex(frame, "BACKGROUND")
  bg:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -24)
  bg:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
  bg:SetColorTexture(0.145, 0.14, 0.135, 1)
  if frame.TitleText then frame.TitleText:SetText("LookingForBoost") end
  frame:SetScale((DB().scale) or 0.85)
  local grip = CreateFrame("Button", nil, frame)
  grip:SetSize(20, 20)
  grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
  grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
  grip:SetScript("OnMouseDown", function()
    local startX = GetCursorPosition()
    local startScale = frame:GetScale()
    grip:SetScript("OnUpdate", function()
      local x = GetCursorPosition()
      local scale = startScale + (x - startX) / 900
      if scale < 0.55 then scale = 0.55 end
      if scale > 1.25 then scale = 1.25 end
      frame:SetScale(scale)
      DB().scale = scale
    end)
  end)
  grip:SetScript("OnMouseUp", function() grip:SetScript("OnUpdate", nil) end)
  buildPrompt(); buildBooster(); buildBoostee()
  showPage("prompt")
  frame:Hide()
  return frame
end

SLASH_LOOKINGFORBOOST1 = "/lfb"
SLASH_LOOKINGFORBOOST2 = "/lookingforboost"
SlashCmdList["LOOKINGFORBOOST"] = function(input)
  input = string.lower(input or "")
  local f = buildFrame()
  if string.find(input, "debug", 1, true) then
    local index = ensureSyncChannel() or 0
    local _, channelName = GetChannelName(index)
    print("|cffffd100LookingForBoost debug:|r channel " .. tostring(index) .. " " .. tostring(channelName) ..
      ", listed " .. tostring(isListed()) .. ", queued " .. tostring(isQueued()) ..
      ", remote boosters " .. tostring((function() local n=0 for _ in pairs(remoteBoosters) do n=n+1 end return n end)()) ..
      ", remote queues " .. tostring((function() local n=0 for _ in pairs(remoteQueues) do n=n+1 end return n end)()) ..
      ", sent " .. tostring(syncSent) .. ", received " .. tostring(syncReceived))
    for name, r in pairs(remoteBoosters) do
      local ds = {}
      for dn in pairs(r.entries) do table.insert(ds, dn) end
      print("|cffffd100LookingForBoost debug:|r remote booster " .. name .. " party " ..
        tostring(r.partySize) .. " dungeons " .. table.concat(ds, ", "))
    end
    BroadcastSync(true)
  elseif string.find(input, "sample", 1, true) then
    sampleMode = not sampleMode; f:Show(); showPage("boostee")
  elseif string.find(input, "booster", 1, true) then f:Show(); showPage("booster")
  elseif string.find(input, "boostee", 1, true) then f:Show(); showPage("boostee")
  elseif f:IsShown() then f:Hide()
  else f:Show(); showPage("prompt") end
end

local elapsed = 0
local ticker = CreateFrame("Frame")
ticker:SetScript("OnUpdate", function(_, e)
  elapsed = elapsed + e
  if elapsed >= 20 then
    elapsed = 0
    local run = DB().run
    if run and not run.joined and run.at and time() - run.at > 600 then DB().run = nil end
    BroadcastSync(false)
    if frame and frame:IsShown() then RefreshAll() end
  end
end)

local lastGroup = 1
if ChatFrame_AddMessageEventFilter then
  ChatFrame_AddMessageEventFilter("CHAT_MSG_CHANNEL", function(_, _, text)
    if text and string.sub(text, 1, 5) == "LFB1:" then return true end
    return false
  end)
end
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
for _, ev in ipairs({"GROUP_ROSTER_UPDATE", "PARTY_MEMBERS_CHANGED", "GROUP_JOINED", "GROUP_LEFT"}) do
  pcall(function() events:RegisterEvent(ev) end)
end
pcall(function() events:RegisterEvent("PLAYER_LOGIN") end)
events:RegisterEvent("CHAT_MSG_ADDON")
events:RegisterEvent("CHAT_MSG_CHANNEL")
events:SetScript("OnEvent", function(_, event, a1, a2, _, sender)
  if event == "ADDON_LOADED" and a1 == ADDON_NAME then
    DB(); lastGroup = partySize()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
      C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    end
    ensureSyncChannel()
    local run = DB().run
    if run and run.joined and not inGroup(run.booster) then
      local booster, dungeon = run.booster, run.dungeon
      DB().run = nil
      ShowRatingPrompt(booster, dungeon)
    elseif run and not run.joined and run.at and time() - run.at > 600 then
      DB().run = nil
    end
    BroadcastSync(true)
    print("|cffffd100LookingForBoost:|r v" .. VERSION .. " loaded. Type /lfb to open.")
  elseif event == "PLAYER_LOGIN" then
    ensureSyncChannel()
    BroadcastSync(true)
  elseif event == "CHAT_MSG_ADDON" then
    if a1 == PREFIX and a2 and sender then handleSync(a2, sender) end
  elseif event == "CHAT_MSG_CHANNEL" then
    local body = a1 and string.match(a1, "^LFB1:(.*)$")
    if body and a2 then handleSync(body, a2) end
  elseif event == "GROUP_ROSTER_UPDATE" or event == "PARTY_MEMBERS_CHANGED" or event == "GROUP_JOINED" or event == "GROUP_LEFT" then
    local size = partySize()
    local run = DB().run
    if run then
      if not run.joined then
        if size > 1 and inGroup(run.booster) then
          run.joined = true
          print("|cffffd100LookingForBoost:|r You joined " .. run.booster ..
            "'s party. You can rate them after the run.")
        elseif size > 1 and lastGroup <= 1 then
          DB().run = nil
        end
      elseif size <= 1 or not inGroup(run.booster) then
        local booster, dungeon = run.booster, run.dungeon
        DB().run = nil
        ShowRatingPrompt(booster, dungeon)
      end
    end
    if isListed() and ((size >= 5) or (size <= 1 and lastGroup > 1)) then
      for _, d in ipairs(DUNGEONS) do DB().booster[d.name].enabled = false end
      print("|cffffd100LookingForBoost:|r " ..
        (size >= 5 and "Your party is full, so you were delisted as a booster."
          or "Your party emptied, so you were delisted as a booster."))
    end
    if isQueued() and size > lastGroup and size > 1 then
      for _, d in ipairs(DUNGEONS) do DB().boostee[d.name] = false end
      requested = {}
      print("|cffffd100LookingForBoost:|r You joined a group, so you left the boost queue.")
    end
    lastGroup = size
    BroadcastSync(false)
    if frame and frame:IsShown() then RefreshAll() end
  end
end)
