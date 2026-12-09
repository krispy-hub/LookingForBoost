-- LookingForBoost
-- Fresh scaffold: prove the addon loads and /lfb opens before adding features.

local ADDON_NAME = ...
local VERSION = "0.1.0"

local mainFrame = nil
local pages = {}

local function Print(message)
    print("|cffffd100LookingForBoost:|r " .. message)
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
    return label
end

local function ShowPage(name)
    for pageName, page in pairs(pages) do
        page:SetShown(pageName == name)
    end
end

local function CreatePage(frame, name)
    local page = CreateFrame("Frame", nil, frame)
    page:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -48)
    page:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -16, 16)
    page:Hide()
    pages[name] = page
    return page
end

local function BuildRolePage(frame)
    local page = CreatePage(frame, "role")

    local heading = CreateLabel(page, "Choose Your Role", "GameFontNormalLarge")
    heading:SetPoint("TOP", page, "TOP", 0, -12)

    local booster = CreateButton(page, "Booster", 180, 36)
    booster:SetPoint("TOP", heading, "BOTTOM", 0, -28)
    booster:SetScript("OnClick", function() ShowPage("booster") end)

    local boostee = CreateButton(page, "Boostee", 180, 36)
    boostee:SetPoint("TOP", booster, "BOTTOM", 0, -16)
    boostee:SetScript("OnClick", function() ShowPage("boostee") end)
end

local function BuildPlaceholderPage(frame, name, title, body)
    local page = CreatePage(frame, name)

    local heading = CreateLabel(page, title, "GameFontNormalLarge")
    heading:SetPoint("TOP", page, "TOP", 0, -12)

    local text = CreateLabel(page, body, "GameFontHighlight")
    text:SetPoint("TOPLEFT", page, "TOPLEFT", 8, -56)
    text:SetPoint("TOPRIGHT", page, "TOPRIGHT", -8, -56)
    text:SetJustifyH("CENTER")
    text:SetJustifyV("TOP")

    local back = CreateButton(page, "Back", 100, 28)
    back:SetPoint("BOTTOM", page, "BOTTOM", 0, 0)
    back:SetScript("OnClick", function() ShowPage("role") end)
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

    if frame.TitleText then
        frame.TitleText:SetText("LookingForBoost")
    end

    BuildRolePage(frame)
    BuildPlaceholderPage(frame, "booster", "Booster",
        "Booster tools will be built here.")
    BuildPlaceholderPage(frame, "boostee", "Boostee",
        "Boostee tools will be built here.")

    ShowPage("role")
    frame:Hide()
    mainFrame = frame
    return frame
end

local function ToggleMainFrame()
    local frame = BuildMainFrame()
    frame:SetShown(not frame:IsShown())
end

SLASH_LOOKINGFORBOOST1 = "/lfb"
SLASH_LOOKINGFORBOOST2 = "/lookingforboost"
SlashCmdList["LOOKINGFORBOOST"] = function(input)
    input = strtrim(string.lower(input or ""))
    if input == "booster" or input == "boostee" then
        local frame = BuildMainFrame()
        frame:Show()
        ShowPage(input)
    else
        ToggleMainFrame()
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(_, _, loadedAddon)
    if loadedAddon == ADDON_NAME then
        Print("v" .. VERSION .. " loaded. Type /lfb to open.")
    end
end)
