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

-- Create the Talent Ability frame (Death Wish for Fury, Sweeping Strikes for Arms)
local talentFrame = CreateFrame("Frame", "TalentAbilityCooldownFrame", UIParent)
talentFrame:SetWidth(5)
talentFrame:SetHeight(2.5)
talentFrame:SetPoint("CENTER", UIParent, "CENTER", -50, 0) -- Position left of center
talentFrame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "",  -- No border
    tile = true, 
    tileSize = 16, 
    edgeSize = 0,   -- No border
    insets = { left = 0, right = 0, top = 0, bottom = 0 }
})
talentFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)
talentFrame:SetMovable(true)
talentFrame:EnableMouse(true)
talentFrame:RegisterForDrag("LeftButton")
talentFrame:SetClampedToScreen(true)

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

talentFrame:SetScript("OnDragStart", function()
    talentFrame:StartMoving()
end)

talentFrame:SetScript("OnDragStop", function()
    talentFrame:StopMovingOrSizing()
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

-- Function to get player talent specialization
function GetWarriorSpec()
    -- Check each talent tab for points spent
    for tabIndex = 1, GetNumTalentTabs() do
        local name, _, pointsSpent = GetTalentTabInfo(tabIndex)
        
        if name == "Arms" and pointsSpent >= 20 then
            return "ARMS"
        elseif name == "Fury" and pointsSpent >= 20 then
            return "FURY"
        end
    end
    
    return "NONE"
end

-- Function to check if specific talent is learned
function HasTalent(talentName)
    for tabIndex = 1, GetNumTalentTabs() do
        for talentIndex = 1, GetNumTalents(tabIndex) do
            local name, _, _, _, rank = GetTalentInfo(tabIndex, talentIndex)
            if name == talentName and rank > 0 then
                return true
            end
        end
    end
    return false
end

-- Function to get talent ability name based on spec
function GetTalentAbilityName()
    local spec = GetWarriorSpec()
    if spec == "FURY" then
        -- Check if Death Wish is actually learned
        if HasTalent("Death Wish") then
            return "Death Wish"
        end
    elseif spec == "ARMS" then
        -- Check if Sweeping Strikes is actually learned
        if HasTalent("Sweeping Strikes") then
            return "Sweeping Strikes"
        end
    end
    return nil
end

-- Function to update talent ability cooldown indicator
function UpdateTalentAbilityCooldown()
    local abilityName = GetTalentAbilityName()
    
    if abilityName then
        local spellID = FindSpellID(abilityName)
        
        if spellID then
            local start, duration, enable = GetSpellCooldown(spellID, "spell")
            
            if start == 0 and duration == 0 then
                -- No cooldown - Ready to use (Green)
                talentFrame:SetBackdropColor(0, 1, 0, 1.0)  -- Green
            elseif duration <= 1.5 then
                -- This is just GCD (1.5 seconds or less) - treat as ready (Green)
                talentFrame:SetBackdropColor(0, 1, 0, 1.0)  -- Green
            else
                -- Actual cooldown (Grey)
                talentFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)  -- Grey
            end
        else
            -- Talent ability not found in spellbook (Grey)
            talentFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)
        end
    else
        -- No talent spec with required ability (Grey)
        talentFrame:SetBackdropColor(0.3, 0.3, 0.3, 1.0)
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
    UpdateTalentAbilityCooldown()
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
       (event == "UNIT_INVENTORY_CHANGED" and arg1 == "player") or
       event == "CHARACTER_POINTS_CHANGED" or
       event == "PLAYER_TALENT_UPDATE" then
        
        local _, class = UnitClass("player")
        if class == "WARRIOR" then
            UpdateAllIndicators()
            stanceFrame:Show()
            talentFrame:Show()
            brFrame:Show()
        else
            stanceFrame:Hide()
            talentFrame:Hide()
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
    "UNIT_INVENTORY_CHANGED",
    "CHARACTER_POINTS_CHANGED",
    "PLAYER_TALENT_UPDATE"
}

for _, event in pairs(events) do
    stanceFrame:RegisterEvent(event)
    talentFrame:RegisterEvent(event)
    brFrame:RegisterEvent(event)
end

stanceFrame:SetScript("OnEvent", OnEvent)
talentFrame:SetScript("OnEvent", OnEvent)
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
talentFrame:SetScript("OnUpdate", OnUpdate)
brFrame:SetScript("OnUpdate", OnUpdate)

-- Slash commands
SLASH_SIMPLEWARRIOR1 = "/sws"
SLASH_SIMPLEWARRIOR2 = "/simplewarrior"

SlashCmdList["SIMPLEWARRIOR"] = function(msg)
    if msg == "reset" then
        stanceFrame:ClearAllPoints()
        stanceFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        talentFrame:ClearAllPoints()
        talentFrame:SetPoint("CENTER", UIParent, "CENTER", -50, 0)
        brFrame:ClearAllPoints()
        brFrame:SetPoint("CENTER", UIParent, "CENTER", 50, 0)
        print("SimpleWarriorStatus positions reset")
    elseif msg == "debug" then
        local _, class = UnitClass("player")
        print("Debug - Class:", class)
        
        -- Talent spec debug
        local spec = GetWarriorSpec()
        local abilityName = GetTalentAbilityName()
        print("Detected Spec:", spec, "| Talent Ability:", abilityName or "None")
        
        -- Detailed talent info
        for tabIndex = 1, GetNumTalentTabs() do
            local tabName, _, pointsSpent = GetTalentTabInfo(tabIndex)
            print("Talent Tab:", tabName, "Points Spent:", pointsSpent)
            
            for talentIndex = 1, GetNumTalents(tabIndex) do
                local name, _, _, _, rank = GetTalentInfo(tabIndex, talentIndex)
                if name == "Sweeping Strikes" or name == "Death Wish" then
                    print("Found talent:", name, "Rank:", rank)
                end
            end
        end
        
        -- Stance debug
        for i = 1, 3 do
            local texture, name, isActive, isCastable = GetShapeshiftFormInfo(i)
            print("Stance", i, "- Name:", name, "- Active:", isActive)
        end
        
        -- Cooldown debug
        if abilityName then
            local talentSpellID = FindSpellID(abilityName)
            
            if talentSpellID then
                local name, rank = GetSpellName(talentSpellID, "spell")
                local start, duration, enable = GetSpellCooldown(talentSpellID, "spell")
                print(abilityName, "- ID:", talentSpellID, "Spell Rank:", rank)
                print(abilityName, "Cooldown - Start:", start, "Duration:", duration, "Enable:", enable)
                print(abilityName, "Status:", (start == 0 and duration == 0) and "Ready" or (duration <= 1.5) and "GCD" or "On Cooldown")
            else
                print(abilityName, "not found in spellbook")
            end
        end
        
        local brSpellID = FindSpellID("Bloodrage")
        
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
        print("Top bar: Stance | Left square: Talent Ability | Right square: Bloodrage")
        print("Talent Ability: Death Wish (Fury) or Sweeping Strikes (Arms)")
        print("All indicators are independently movable")
    end
end

-- Initial check
local _, class = UnitClass("player")
if class == "WARRIOR" then
    stanceFrame:Show()
    talentFrame:Show()
    brFrame:Show()
    UpdateAllIndicators()
else
    stanceFrame:Hide()
    talentFrame:Hide()
    brFrame:Hide()
end