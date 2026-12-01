-- Create the display frame (Do not set a position here yet!)
local frame = CreateFrame("Frame", "KiwiSpeedFrame", UIParent)
frame:SetSize(80, 30)

-- Construct visual layout
frame.text = frame:CreateFontString(nil, "BACKGROUND", "GameFontNormalLarge")
frame.text:SetAllPoints(frame)
frame.text:SetJustifyH("CENTER")
frame.text:SetJustifyV("MIDDLE")

-- Movement pacing constraints
local timeSinceLastUpdate = 0
local UPDATE_INTERVAL = 0.05 -- Throttle updating every 50ms to maintain game performance

-- Securely unwraps obfuscated numbers protected by combat restrictions
local function SecureStrip(secretValue)
    if not secretValue then return 0 end
    return tonumber(tostring(secretValue)) or 0
end

-- Refresh drag states based on lock setting
local function UpdateLockState()
    if KiwiSpeedConfig and KiwiSpeedConfig.isLocked then
        frame:EnableMouse(false)
        frame:SetMovable(false)
    else
        frame:EnableMouse(true)
        frame:SetMovable(true)
        frame:RegisterForDrag("LeftButton")
    end
end

-- Restores the layout position from the official saved variable file
local function RestoreSavedPosition()
    if KiwiSpeedConfig and KiwiSpeedConfig.point then
        frame:ClearAllPoints()
        frame:SetPoint(
            KiwiSpeedConfig.point, 
            UIParent, 
            KiwiSpeedConfig.relativePoint, 
            KiwiSpeedConfig.xOfs, 
            KiwiSpeedConfig.yOfs
        )
    else
        -- Fallback default layout position if no save file exists yet
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "CENTER", 100, -150)
    end
end

-- Update Loop
frame:SetScript("OnUpdate", function(self, elapsed)
    timeSinceLastUpdate = timeSinceLastUpdate + elapsed
    if timeSinceLastUpdate < UPDATE_INTERVAL then return end
    timeSinceLastUpdate = 0

    -- Fetch structural values from target environment
    local rawSpeed, _ = GetUnitSpeed("player")
    
    -- Structural type conversion strips the combat-tainted wrapper safely
    local currentSpeed = SecureStrip(rawSpeed)

    -- Translate yards/sec into readable percentages (7 yards/sec = 100% baseline running speed)
    local speedPercentage = 0
    if currentSpeed > 0 then
        speedPercentage = math.floor(((currentSpeed / 7) * 100) + 0.5)
    end

    -- Format display string
    if speedPercentage > 0 then
        self.text:SetFormattedText("|cFFFFD100%d%%|r", speedPercentage)
        self:SetAlpha(1.0)
    else
        -- If unlocked and stationary, remind the user they can drag it
        if KiwiSpeedConfig and not KiwiSpeedConfig.isLocked then
            self.text:SetText("|cFF44FF44[#NA]|r")
            self:SetAlpha(0.8)
        else
            self.text:SetText("|cFF44FF440%|r")
            self:SetAlpha(0.5) -- Dim layout asset when sitting completely stationary
        end
    end
end)

-- Allow clean click-to-drag layout reconfiguration if needed
frame:SetScript("OnDragStart", function(self)
    self:StartMoving()
end)

frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    self:SetUserPlaced(true) -- CRITICAL FOR MODERN ENGINES: Flags to the UI that this layout is customized
    
    -- Dynamically calculate and store new visual coordinates on the user's screen space
    local point, _, relativePoint, xOfs, yOfs = self:GetPoint()
    if KiwiSpeedConfig then
        KiwiSpeedConfig.point = point
        KiwiSpeedConfig.relativePoint = relativePoint
        KiwiSpeedConfig.xOfs = xOfs
        KiwiSpeedConfig.yOfs = yOfs
    end
end)

-- Setup Config on Addon Load
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1:lower() == "kiwispeed" then
        -- The engine has officially loaded the SavedVariables file now.
        if not KiwiSpeedConfig then
            KiwiSpeedConfig = { isLocked = false }
        end
        UpdateLockState()
        RestoreSavedPosition() -- Safely load position *after* the DB is ready
    end
end)

-- Register Slash Commands (Updated to /kiwispeed)
SLASH_KIWISPEED1 = "/kiwispeed"
SlashCmdList["KIWISPEED"] = function(msg)
    msg = strtrim(msg or ""):lower()
    
    if not KiwiSpeedConfig then KiwiSpeedConfig = { isLocked = false } end

    if msg == "lock" then
        KiwiSpeedConfig.isLocked = not KiwiSpeedConfig.isLocked
        UpdateLockState()
        
        if KiwiSpeedConfig.isLocked then
            print("|cFF44FF44KiwiSpeed:|r Position |cFFFF4444LOCKED|r.")
        else
            print("|cFF44FF44KiwiSpeed:|r Position |cFF44FF44UNLOCKED|r. Click and drag the text to reposition.")
        end
    else
        -- Help Printout when typing just /kiwispeed
        print("|cFF44FF44Kiwi Speed Commands Available:|r")
        print("  |cFFFFD100/kiwispeed lock|r - Toggle lock / unlock display position")
        print("  |cFFFFD100Current Status:|r " .. (KiwiSpeedConfig.isLocked and "|cFFFF4444Locked|r" or "|cFF44FF44Unlocked|r"))
    end
end
