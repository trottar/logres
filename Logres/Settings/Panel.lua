local _, Logres = ...

-- P0238: a limited player-facing shell for already accepted preferences.
-- All state flows through the existing preference publisher and controller.
local SettingsPanel = Logres:RegisterModule("SettingsPanel", {
    OnInitialize = function(self)
        local frame = CreateFrame("Frame", "LogresSettingsPanel", UIParent)
        frame:SetSize(430, 338)
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 44)
        frame:SetFrameStrata("DIALOG")
        frame:SetClampedToScreen(true)
        frame:EnableMouse(true)
        frame:Hide()
        self.frame = frame

        local backdrop = frame:CreateTexture(nil, "BACKGROUND")
        backdrop:SetAllPoints(frame)
        backdrop:SetColorTexture(0.035, 0.032, 0.027, 0.97)
        local topRule = frame:CreateTexture(nil, "BORDER")
        topRule:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -8)
        topRule:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -8)
        topRule:SetHeight(1)
        topRule:SetColorTexture(0.44, 0.35, 0.20, 0.95)

        local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        title:SetPoint("TOPLEFT", frame, "TOPLEFT", 22, -21)
        title:SetText("Logres Settings")
        local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -8)
        close:SetScript("OnClick", function() frame:Hide() end)

        local general = CreateFrame("Frame", nil, frame)
        general:SetAllPoints(frame)
        self.generalPage = general
        local navigation = CreateFrame("Frame", nil, frame)
        navigation:SetAllPoints(frame)
        navigation:Hide()
        self.navigationPage = navigation
        local generalTab = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        generalTab:SetSize(112, 24)
        generalTab:SetPoint("TOPLEFT", frame, "TOPLEFT", 22, -52)
        generalTab:SetText("Gameplay")
        generalTab:SetScript("OnClick", function() self:SelectPage("general") end)
        self.generalTab = generalTab
        local navigationTab = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        navigationTab:SetSize(112, 24)
        navigationTab:SetPoint("LEFT", generalTab, "RIGHT", 8, 0)
        navigationTab:SetText("Navigation")
        navigationTab:SetScript("OnClick", function() self:SelectPage("navigation") end)
        self.navigationTab = navigationTab

        local immersionLabel = general:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        immersionLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 22, -92)
        immersionLabel:SetText("Immersion")
        local immersionHint = general:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        immersionHint:SetPoint("TOPLEFT", immersionLabel, "BOTTOMLEFT", 0, -5)
        immersionHint:SetText("World-first presentation and native fallbacks")
        local immersionButton = CreateFrame("Button", nil, general, "UIPanelButtonTemplate")
        immersionButton:SetSize(102, 27)
        immersionButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -22, -88)
        immersionButton:SetScript("OnClick", function()
            Logres:SetPreference("immersionEnabled",
                not Logres:GetPreference("immersionEnabled"), "settings-panel")
            self:Refresh()
        end)
        self.immersionButton = immersionButton

        local activeLabel = general:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        activeLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 22, -158)
        activeLabel:SetText("Active Quest")
        local activeHint = general:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        activeHint:SetPoint("TOPLEFT", activeLabel, "BOTTOMLEFT", 0, -5)
        activeHint:SetText("Optional single-quest ambient presentation")
        local activeButton = CreateFrame("Button", nil, general, "UIPanelButtonTemplate")
        activeButton:SetSize(102, 27)
        activeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -22, -154)
        activeButton:SetScript("OnClick", function()
            Logres:SetPreference("activeQuestEnabled",
                not Logres:GetPreference("activeQuestEnabled"), "settings-panel")
            self:Refresh()
        end)
        self.activeButton = activeButton

        local enemyLabel = general:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        enemyLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 22, -224)
        enemyLabel:SetText("Screen-space Enemy Frame")
        local enemyHint = general:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        enemyHint:SetPoint("TOPLEFT", enemyLabel, "BOTTOMLEFT", 0, -5)
        enemyHint:SetText("Fallback retained until safe overhead attachment")
        local enemyButton = CreateFrame("Button", nil, general, "UIPanelButtonTemplate")
        enemyButton:SetSize(102, 27)
        enemyButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -22, -220)
        enemyButton:SetScript("OnClick", function()
            Logres:SetPreference("screenSpaceEnemyFrameEnabled",
                not Logres:GetPreference("screenSpaceEnemyFrameEnabled"), "settings-panel")
            self:Refresh()
        end)
        self.enemyButton = enemyButton

        local footer = general:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        footer:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 22, 18)
        footer:SetText("Changes persist. Additional options remain under development.")
        self:BuildNavigationPage()
        self:SelectPage("general")
        self:Refresh()
    end,
    OnEnable = function(self)
        self:SubscribePreferences(function() self:Refresh() end)
        self:OwnCleanup(Logres:SubscribeAmbientNPCPreferences(function()
            self:RefreshNavigation()
        end))
        self:Refresh()
    end,
    OnDisable = function(self)
        if self.frame then self.frame:Hide() end
    end,
})

-- Labels are presentation only; category identities and radius limits come
-- from the existing policy, so the panel never invents provider categories.
local CATEGORY_LABELS = {
    quest = "Available quest givers", flight = "Flight masters",
    inn = "Innkeepers", repair = "Repair", vendor = "Vendors",
    trainer = "Trainers", banker = "Bankers", auction = "Auctioneers",
    stable = "Stable masters", battle = "Battlemasters",
    healer = "Spirit healers", guide = "Spirit guides", tabard = "Tabard designers",
    petition = "Petitioners", barber = "Barbers", reforge = "Reforgers",
    transmog = "Transmogrifiers",
}

function SettingsPanel:BuildNavigationPage()
    local page = self.navigationPage
    local function label(text, x, y, template)
        local widget = page:CreateFontString(nil, "OVERLAY", template or "GameFontNormal")
        widget:SetPoint("TOPLEFT", page, "TOPLEFT", x, y)
        widget:SetText(text)
        return widget
    end
    label("Ambient NPC discovery", 22, -91)
    label("Only nearby NPC markers; focused quests and tracking are unchanged.",
        22, -111, "GameFontHighlightSmall")
    local minRadius, maxRadius = Logres:GetAmbientNPCRadiusBounds()
    self.radiusLabel = label("Discovery distance", 22, -137)
    local slider = CreateFrame("Slider", nil, page)
    slider:SetPoint("TOPLEFT", page, "TOPLEFT", 22, -159)
    slider:SetSize(466, 18)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(minRadius, maxRadius)
    slider:SetValueStep(1)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    local rail = slider:CreateTexture(nil, "BACKGROUND")
    rail:SetPoint("LEFT", slider, "LEFT", 5, 0)
    rail:SetPoint("RIGHT", slider, "RIGHT", -5, 0)
    rail:SetHeight(4)
    rail:SetColorTexture(0.44, 0.35, 0.20, 0.95)
    slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    slider:EnableMouse(true)
    self.radiusSlider = slider
    slider:SetScript("OnValueChanged", function(_, value)
        if self.refreshingNavigation then return end
        local yards = math.max(minRadius, math.min(maxRadius, math.floor(value + 0.5)))
        Logres:SetPreference("ambientNPCRadius", yards, "navigation-settings-radius")
        self:RefreshNavigation()
    end)
    label(tostring(minRadius) .. " yd", 22, -180, "GameFontDisableSmall")
    local maxLabel = page:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    maxLabel:SetPoint("TOPRIGHT", page, "TOPRIGHT", -22, -180)
    maxLabel:SetText(tostring(maxRadius) .. " yd")
    self.categoryButtons = {}
    local categories = Logres:GetAmbientNPCCategories()
    local rows = math.ceil(#categories / 2)
    label("NPC categories", 22, -205)
    for index, kind in ipairs(categories) do
        local key = "ambientNPC_" .. kind
        local column = math.floor((index - 1) / rows)
        local row = (index - 1) % rows
        local x, y = 22 + column * 240, -229 - row * 24
        local name = label(CATEGORY_LABELS[kind] or kind, x, y - 4, "GameFontHighlightSmall")
        name:SetWidth(168)
        name:SetJustifyH("LEFT")
        local button = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        button:SetSize(54, 22)
        button:SetPoint("TOPLEFT", page, "TOPLEFT", x + 171, y)
        button:SetScript("OnClick", function()
            Logres:SetPreference(key, not Logres:GetPreference(key), "navigation-settings-category")
            self:RefreshNavigation()
        end)
        self.categoryButtons[kind] = button
    end
    local actionY = -229 - rows * 24 - 12
    local function action(text, x, enabled, resetRadius)
        local button = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        button:SetSize(146, 26)
        button:SetPoint("TOPLEFT", page, "TOPLEFT", x, actionY)
        button:SetText(text)
        button:SetScript("OnClick", function()
            Logres:SetAmbientNPCAll(enabled, resetRadius, "navigation-settings-bulk")
            self:RefreshNavigation()
        end)
        return button
    end
    self.enableAllButton = action("Enable All", 22, true, false)
    self.disableAllButton = action("Disable All", 182, false, false)
    self.defaultsButton = action("Restore Defaults", 342, true, true)
    self.navigationFooter = label("", 22, actionY - 38, "GameFontDisableSmall")
    self.navigationHeight = -actionY + 65
end

function SettingsPanel:SelectPage(page)
    if page ~= "general" and page ~= "navigation" then return false end
    self.selectedPage = page
    if page == "navigation" then
        self.generalPage:Hide()
        self.frame:SetSize(510, self.navigationHeight)
        self.navigationPage:Show()
        self.generalTab:Enable()
        self.navigationTab:Disable()
    else
        self.navigationPage:Hide()
        self.frame:SetSize(430, 338)
        self.generalPage:Show()
        self.generalTab:Disable()
        self.navigationTab:Enable()
    end
    self:Refresh()
    return true
end

function SettingsPanel:RefreshNavigation()
    if not self.radiusSlider or self.refreshingNavigation then return end
    self.refreshingNavigation = true
    local policy = Logres:GetAmbientNPCPolicy()
    self.radiusSlider:SetValue(policy.radius)
    self.radiusLabel:SetText("Discovery distance: " .. policy.radius .. " yd")
    local count, total = 0, 0
    for kind, button in pairs(self.categoryButtons) do
        local enabled = policy.enabled[kind] == true
        button:SetText(enabled and "ON" or "OFF")
        total = total + 1
        if enabled then count = count + 1 end
    end
    self.navigationFooter:SetText(count .. " / " .. total .. " categories enabled. Changes persist.")
    self.refreshingNavigation = false
end

function SettingsPanel:Refresh()
    if not self.immersionButton or not self.activeButton or not self.enemyButton then return end
    self.immersionButton:SetText(Logres:GetPreference("immersionEnabled") and "ON" or "OFF")
    self.activeButton:SetText(Logres:GetPreference("activeQuestEnabled") and "ON" or "OFF")
    self.enemyButton:SetText(Logres:GetPreference("screenSpaceEnemyFrameEnabled") and "ON" or "OFF")
    self:RefreshNavigation()
end

function SettingsPanel:Toggle()
    if not self:IsEnabled() or not self.frame then return false end
    if self.frame:IsShown() then
        self.frame:Hide()
    else
        self:Refresh()
        self.frame:Show()
    end
    return true
end

function Logres:ToggleSettingsPanel()
    return SettingsPanel:Toggle()
end
