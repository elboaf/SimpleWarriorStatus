-- SimpleWarriorStatus for Turtle WoW
-- Combined stance indicator and cooldown indicators

-- Create the Stance frame
local stanceFrame = CreateFrame("Frame", "WarriorStanceFrame", UIParent)
stanceFrame:SetWidth(90)
stanceFrame:SetHeight(2.5)
stanceFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0) -- Position above center
stanceFrame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "",  -- No border
    tile = true, 
    tileSize = 16, 
    edgeSize = 0,   -- No border
    insets = { left = 0, right = 0, top = 0, bottom = 0 }
})
stanceFrame:SetBackdropColor(0.5, 0.5, 0.5, 1.0)
stanceFrame:SetMovable(true)
stanceFrame:EnableMouse(true)
stanceFrame:RegisterForDrag("LeftButton")
stanceFrame:SetClampedToScreen(true)

-- Create the Death Wish frame
local dwFrame = CreateFrame("Frame", "DeathWishCooldownFrame", UIParent)
dwFrame:SetWidth(5)
dwFrame:SetHeight(2.5)
dwFrame:SetPoint("CENTER", UIParent, "CENTER", -50, 0) -- Position left of center
dwFrame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "",  -- No border
    tile = true, 
    tileSize = 16, 
    edgeSize = 0,   -- No border
    insets = { left = 0, right = 0, top = 0, bottom = 0 }
})
dwFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)
dwFrame:SetMovable(true)
dwFrame:EnableMouse(true)
dwFrame:RegisterForDrag("LeftButton")
dwFrame:SetClampedToScreen(true)

-- Create the Bloodrage frame
local brFrame = CreateFrame("Frame", "BloodrageCooldownFrame", UIParent)
brFrame:SetWidth(5)
brFrame:SetHeight(2.5)
brFrame:SetPoint("CENTER", UIParent, "CENTER", 50, 0) -- Position right of center
brFrame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "",  -- No border
    tile = true, 
    tileSize = 16, 
    edgeSize = 0,   -- No border
    insets = { left = 0, right = 0, top = 0, bottom = 0 }
})
brFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)
brFrame:SetMovable(true)
brFrame:EnableMouse(true)
brFrame:RegisterForDrag("LeftButton")
brFrame:SetClampedToScreen(true)

-- Make frames movable
stanceFrame:SetScript("OnDragStart", function()
    stanceFrame:StartMoving()
end)

stanceFrame:SetScript("OnDragStop", function()
    stanceFrame:StopMovingOrSizing()
end)

dwFrame:SetScript("OnDragStart", function()
    dwFrame:StartMoving()
end)

dwFrame:SetScript("OnDragStop", function()
    dwFrame:StopMovingOrSizing()
end)

brFrame:SetScript("OnDragStart", function()
    brFrame:StartMoving()
end)

brFrame:SetScript("OnDragStop", function()
    brFrame:StopMovingOrSizing()
end)

-- Function to update stance indicator
function UpdateStanceIndicator()
    -- Check all 3 possible stance slots
    for i = 1, 3 do
        local texture, name, isActive, isCastable = GetShapeshiftFormInfo(i)
        if isActive then
            if i == 1 then
                -- Battle Stance - Orange
                stanceFrame:SetBackdropColor(0.847, 0.827, 0, 1.0)
                return
            elseif i == 2 then
                -- Defensive Stance - Blue
                stanceFrame:SetBackdropColor(0.145, 0.588, 0.745, 1.0)
                return
            elseif i == 3 then
                -- Berserker Stance - Red
                stanceFrame:SetBackdropColor(0.847, 0.082, 0.082, 1.0)
                return
            end
        end
    end
    -- No active stance - Gray
    stanceFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)
end

-- Function to find spell ID by name
function FindSpellID(spellName)
    -- Search through all spellbook tabs
    for tab = 1, GetNumSpellTabs() do
        local _, _, offset, numSpells = GetSpellTabInfo(tab)
        
        for i = 1, numSpells do
            local spellID = offset + i
            local name, rank = GetSpellName(spellID, "spell")
            
            if name == spellName then
                return spellID
            end
        end
    end
    
    return nil  -- Spell not found
end

-- Function to update Death Wish cooldown indicator
function UpdateDeathWishCooldown()
    local spellID = FindSpellID("Death Wish")
    
    if spellID then
        local start, duration, enable = GetSpellCooldown(spellID, "spell")
        
        if start == 0 and duration == 0 then
            -- No cooldown - Ready to use (Green)
            dwFrame:SetBackdropColor(0, 1, 0, 1.0)  -- Green
        elseif duration <= 1.5 then
            -- This is just GCD (1.5 seconds or less) - treat as ready (Green)
            dwFrame:SetBackdropColor(0, 1, 0, 1.0)  -- Green
        else
            -- Actual cooldown (Grey)
            dwFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)  -- Grey
        end
    else
        -- Death Wish not found or not learned (Grey)
        dwFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)
    end
end

-- Function to update Bloodrage cooldown indicator
function UpdateBloodrageCooldown()
    local spellID = FindSpellID("Bloodrage")
    
    if spellID then
        local start, duration, enable = GetSpellCooldown(spellID, "spell")
        
        if start == 0 and duration == 0 then
            -- No cooldown - Ready to use (Green)
            brFrame:SetBackdropColor(0, 1, 0, 1.0)  -- Green
        else
            -- On cooldown (Grey)
            brFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)  -- Grey
        end
    else
        -- Bloodrage not found or not learned (Grey)
        brFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)
    end
end

-- Function to update all indicators
function UpdateAllIndicators()
    UpdateStanceIndicator()
    UpdateDeathWishCooldown()
    UpdateBloodrageCooldown()
end

-- Event handling
local function OnEvent()
    if event == "PLAYER_ENTERING_WORLD" or 
       event == "PLAYER_LOGIN" or 
       event == "SPELL_UPDATE_COOLDOWN" or 
       event == "SPELLS_CHANGED" or
       event == "LEARNED_SPELL_IN_TAB" or
       event == "PLAYER_AURAS_CHANGED" or 
       event == "UPDATE_SHAPESHIFT_FORMS" or
       (event == "UNIT_INVENTORY_CHANGED" and arg1 == "player") then
        
        local _, class = UnitClass("player")
        if class == "WARRIOR" then
            UpdateAllIndicators()
            stanceFrame:Show()
            dwFrame:Show()
            brFrame:Show()
        else
            stanceFrame:Hide()
            dwFrame:Hide()
            brFrame:Hide()
        end
    end
end

-- Register events for all frames
local events = {
    "PLAYER_ENTERING_WORLD",
    "PLAYER_LOGIN", 
    "SPELL_UPDATE_COOLDOWN",
    "SPELLS_CHANGED",
    "LEARNED_SPELL_IN_TAB",
    "PLAYER_AURAS_CHANGED",
    "UPDATE_SHAPESHIFT_FORMS",
    "UNIT_INVENTORY_CHANGED"
}

for _, event in pairs(events) do
    stanceFrame:RegisterEvent(event)
    dwFrame:RegisterEvent(event)
    brFrame:RegisterEvent(event)
end

stanceFrame:SetScript("OnEvent", OnEvent)
dwFrame:SetScript("OnEvent", OnEvent)
brFrame:SetScript("OnEvent", OnEvent)

-- Update loop as backup
local updateCounter = 0
local function OnUpdate()
    updateCounter = updateCounter + arg1
    if updateCounter > 0.5 then  -- Update every 0.5 seconds
        updateCounter = 0
        local _, class = UnitClass("player")
        if class == "WARRIOR" then
            UpdateAllIndicators()
        end
    end
end

stanceFrame:SetScript("OnUpdate", OnUpdate)
dwFrame:SetScript("OnUpdate", OnUpdate)
brFrame:SetScript("OnUpdate", OnUpdate)

-- Slash commands
SLASH_SIMPLEWARRIOR1 = "/sws"
SLASH_SIMPLEWARRIOR2 = "/simplewarrior"

SlashCmdList["SIMPLEWARRIOR"] = function(msg)
    if msg == "reset" then
        stanceFrame:ClearAllPoints()
        stanceFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        dwFrame:ClearAllPoints()
        dwFrame:SetPoint("CENTER", UIParent, "CENTER", -50, 0)
        brFrame:ClearAllPoints()
        brFrame:SetPoint("CENTER", UIParent, "CENTER", 50, 0)
        print("SimpleWarriorStatus positions reset")
    elseif msg == "debug" then
        local _, class = UnitClass("player")
        print("Debug - Class:", class)
        
        -- Stance debug
        for i = 1, 3 do
            local texture, name, isActive, isCastable = GetShapeshiftFormInfo(i)
            print("Stance", i, "- Name:", name, "- Active:", isActive)
        end
        
        -- Cooldown debug
        local dwSpellID = FindSpellID("Death Wish")
        local brSpellID = FindSpellID("Bloodrage")
        
        if dwSpellID then
            local name, rank = GetSpellName(dwSpellID, "spell")
            local start, duration, enable = GetSpellCooldown(dwSpellID, "spell")
            print("Death Wish - ID:", dwSpellID, "Rank:", rank)
            print("DW Cooldown - Start:", start, "Duration:", duration, "Enable:", enable)
            print("DW Status:", (start == 0 and duration == 0) and "Ready" or (duration <= 1.5) and "GCD" or "On Cooldown")
        else
            print("Death Wish not found in spellbook")
        end
        
        if brSpellID then
            local name, rank = GetSpellName(brSpellID, "spell")
            local start, duration, enable = GetSpellCooldown(brSpellID, "spell")
            print("Bloodrage - ID:", brSpellID, "Rank:", rank)
            print("BR Cooldown - Start:", start, "Duration:", duration, "Enable:", enable)
        else
            print("Bloodrage not found in spellbook")
        end
        
        UpdateAllIndicators()
    else
        print("SimpleWarriorStatus: /sws reset, /sws debug")
        print("Top bar: Stance | Left square: Death Wish | Right square: Bloodrage")
        print("All indicators are independently movable")
    end
end

-- Initial check
local _, class = UnitClass("player")
if class == "WARRIOR" then
    stanceFrame:Show()
    dwFrame:Show()
    brFrame:Show()
    UpdateAllIndicators()
else
    stanceFrame:Hide()
    dwFrame:Hide()
    brFrame:Hide()
end