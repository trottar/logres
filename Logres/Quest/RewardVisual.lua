-- P0248: purely additive, non-interactive Logres quest reward presentation.
-- Reward identity and texture are supplied by QuestDialogue's guarded source.
local _, Logres = ...
local Visual = {}
Logres.QuestRewardVisual = Visual

local MAX_CARDS = 6
local SLOT_WIDTH = 256
local SLOT_HEIGHT = 34
local SLOT_PITCH = 42
local BASE_HEIGHT = 320
local GOLD = { 0.77, 0.60, 0.32, 0.95 }
local WHITE = "Interface\\Buttons\\WHITE8x8"
-- A passive reward row may show a standard item tooltip, never choose/claim.
local function showRewardTooltip(button)
    local tooltip = GameTooltip
    if not tooltip or type(tooltip.SetOwner)~="function" then return end
    if not button.itemLink and not button.itemID then return end
    if not pcall(tooltip.SetOwner,tooltip,button,"ANCHOR_RIGHT") then return end
    local ok = false
    if button.itemLink and type(tooltip.SetHyperlink)=="function" then
        ok = pcall(tooltip.SetHyperlink,tooltip,button.itemLink)
    end
    if not ok and button.itemID and type(tooltip.SetItemByID)=="function" then
        ok = pcall(tooltip.SetItemByID,tooltip,button.itemID)
    end
    if not ok then pcall(tooltip.Hide,tooltip); return end
    local shown=pcall(tooltip.Show,tooltip)
    -- Shift comparison is a client UI feature, not a gameplay mutation.
    if type(IsShiftKeyDown)=="function" and type(GameTooltip_ShowCompareItem)=="function" then
        local shiftOK,shift = pcall(IsShiftKeyDown)
        if shiftOK and shift==true then
            pcall(GameTooltip_ShowCompareItem,tooltip,true)
        end
    end
    return shown
end

-- Tooltip ownership is shared by real mouse hover and virtual controller
-- highlight. Only hide a tooltip still owned by the exact reward card.
local function hideRewardTooltip(button)
    if button and type(Logres.HideOwnedTooltip)=="function" then Logres:HideOwnedTooltip(button) end
end

function Visual:ClearControllerInspection()
    local old=self.controllerInspection
    self.controllerInspection=nil
    if old then hideRewardTooltip(old.button) end
end

function Visual:InspectControllerTarget(button)
    local valid=false
    if button then
        for _,slot in ipairs(self.slots) do
            if slot==button and slot:IsVisible() and (slot.itemID or slot.itemLink) then valid=true;break end
        end
    end
    if not valid then self:ClearControllerInspection();return false end
    local old=self.controllerInspection
    -- Already guarded, addon-owned item identity. Never reassert a tooltip
    -- on each Refresh, and never steal a later unrelated tooltip.
    if old and old.button==button and old.id==button.itemID and old.link==button.itemLink then return old.issued end
    self:ClearControllerInspection()
    local entry={button=button,id=button.itemID,link=button.itemLink}
    self.controllerInspection=entry
    entry.issued=showRewardTooltip(button)==true
    return entry.issued
end

function Visual.New(root, objectiveText)
    local self = setmetatable(
        { root = root, objectiveText = objectiveText, slots = {} },
        { __index = Visual }
    )
    for i = 1, MAX_CARDS do
        local slot = CreateFrame("Button", nil, root)
        slot:SetSize(SLOT_WIDTH, SLOT_HEIGHT)
        slot:SetPoint(
            "TOPLEFT", root, "TOPLEFT",
            46 + ((i - 1) % 2) * 274,
            -235 - math.floor((i - 1) / 2) * SLOT_PITCH
        )
        -- Live rewards are passive. Only synthetic preview choices gain clicks.
        slot:EnableMouse(false)
        slot:RegisterForClicks("LeftButtonUp")
        local wash = slot:CreateTexture(nil, "BACKGROUND")
        wash:SetAllPoints(slot)
        wash:SetTexture(WHITE)
        wash:SetVertexColor(0.12, 0.10, 0.075, 0.72)
        local rule = slot:CreateTexture(nil, "BORDER")
        rule:SetTexture(WHITE)
        rule:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 0.32)
        rule:SetHeight(1)
        rule:SetPoint("BOTTOMLEFT", slot, "BOTTOMLEFT", 0, 0)
        rule:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", 0, 0)
        local iconBorder = slot:CreateTexture(nil, "ARTWORK")
        iconBorder:SetTexture(WHITE)
        iconBorder:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 0.80)
        iconBorder:SetSize(32, 32)
        iconBorder:SetPoint("LEFT", slot, "LEFT", 1, 0)
        local icon = slot:CreateTexture(nil, "OVERLAY")
        icon:SetSize(28, 28)
        icon:SetPoint("CENTER", iconBorder, "CENTER", 0, 0)
        local label = slot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetPoint("LEFT", slot, "LEFT", 41, 0)
        label:SetSize(174, 28)
        label:SetJustifyH("LEFT")
        label:SetJustifyV("MIDDLE")
        label:SetWordWrap(false)
        label:SetTextColor(0.90, 0.83, 0.67, 1)
        local count = slot:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        count:SetPoint("RIGHT", slot, "RIGHT", -7, 0)
        count:SetSize(31, 25)
        count:SetJustifyH("RIGHT")
        count:SetTextColor(0.95, 0.75, 0.40, 1)
        slot.wash = wash
        slot.rule = rule
        slot:SetScript("OnEnter", function(button)
            if self.previewChoiceHandler and button.choiceIndex then
                button.wash:SetVertexColor(0.28, 0.21, 0.11, 0.90)
            end
            showRewardTooltip(button)
        end)
        slot:SetScript("OnLeave", function(button)
            hideRewardTooltip(button)
            self:PaintPreviewChoices()
        end)
        slot:SetScript("OnClick", function(button)
            -- The view emits only an authored preview ordinal; it NEVER
            -- selects/claims an actual quest reward.
            if self.previewChoiceHandler and button.choiceIndex then
                self.previewChoiceHandler(button.choiceIndex)
            elseif self.liveChoiceHandler and button.nativeChoiceIndex then
                self.liveChoiceHandler(button.nativeChoiceIndex)
            end
        end)
        slot.icon = icon
        slot.iconBorder = iconBorder
        slot.label = label
        slot.count = count
        slot:Hide()
        self.slots[i] = slot
    end
    return self
end

-- Cosmetic selection belongs to this shared reward renderer; the owning
-- quest controller decides whether preview interaction is permissible.
function Visual:PaintPreviewChoices()
    for i = 1, MAX_CARDS do
        local slot = self.slots[i]
        local interactive = self.previewChoiceHandler ~= nil
            and slot.choiceIndex ~= nil and slot:IsShown()
        slot:EnableMouse(interactive)
        local liveInteractive = self.liveChoiceHandler ~= nil
            and slot.nativeChoiceIndex ~= nil and slot:IsShown()
        -- Hover-only rows remain read-only; click ownership stays in
        -- preview or guarded live completion controller callbacks.
        if liveInteractive or (not interactive and (slot.itemLink or slot.itemID)) then
            slot:EnableMouse(true)
        end
        local selected = (interactive
            and slot.choiceIndex == self.previewSelectedChoice)
            or (liveInteractive
                and slot.nativeChoiceIndex == self.liveSelectedChoice)
        if selected then
            slot.wash:SetVertexColor(0.34, 0.23, 0.08, 0.96)
            slot.rule:SetVertexColor(1.00, 0.83, 0.42, 1.00)
            slot.label:SetText("SELECTED  " .. slot.choiceName)
            slot.label:SetTextColor(1.00, 0.86, 0.48, 1.00)
        else
            slot.wash:SetVertexColor(0.12, 0.10, 0.075, 0.72)
            slot.rule:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 0.32)
            if slot.choiceIndex then
                slot.label:SetText("CHOICE  " .. slot.choiceName)
            end
            slot.label:SetTextColor(0.90, 0.83, 0.67, 1)
        end
    end
end

function Visual:SetPreviewChoiceHandler(handler)
    if type(handler) ~= "function" then return false end
    self.previewChoiceHandler = handler
    self.previewSelectedChoice = nil
    self:PaintPreviewChoices()
    return true
end

-- Live choices are visually selectable only when the owning
-- completion controller has acquired the native fallback snapshot.
function Visual:SetLiveChoiceHandler(handler, selectedIndex)
    if self.previewChoiceHandler or type(handler) ~= "function" then
        return false
    end
    self.liveChoiceHandler = handler
    self.liveSelectedChoice = selectedIndex
    self:PaintPreviewChoices()
    return true
end

-- Restore hover-only behavior and remove live choice click ownership.
function Visual:ClearLiveChoiceHandler()
    self.liveChoiceHandler = nil
    self.liveSelectedChoice = nil
    self:PaintPreviewChoices()
    return true
end

function Visual:SelectPreviewChoice(index)
    if not self.previewChoiceHandler
        or type(index) ~= "number" or index < 1
        or index > (self.choiceCount or 0)
        or index ~= math.floor(index)
    then return false, "preview-choice-unavailable" end
    self.previewSelectedChoice = index
    self:PaintPreviewChoices()
    return true, "preview-choice-selected"
end

function Visual:Reset()
    self:ClearControllerInspection()
    self.previewChoiceHandler = nil
    self.previewSelectedChoice = nil
    self.liveChoiceHandler = nil
    self.liveSelectedChoice = nil
    self.choiceCount = 0
    for i = 1, MAX_CARDS do
        self.slots[i]:Hide()
        self.slots[i]:EnableMouse(false)
        self.slots[i].choiceIndex = nil
        self.slots[i].choiceName = nil
        self.slots[i].itemID = nil
        self.slots[i].itemLink = nil
        self.slots[i].nativeChoiceIndex = nil
        self.slots[i].icon:SetTexture(nil)
    end
    self.root:SetHeight(BASE_HEIGHT)
    self.objectiveText:ClearAllPoints()
    self.objectiveText:SetPoint("TOP", self.root, "TOP", 0, -233)
end

function Visual:Present(cards, footer)
    self:Reset()
    local n = math.min(#cards, MAX_CARDS)
    if n == 0 then return false end
    local choiceIndex = 0
    for i = 1, n do
        local card = cards[i]
        local slot = self.slots[i]
        -- Sanitized identity is supplied only by the dialogue controller.
        slot.itemID = card.itemID
        slot.itemLink = card.itemLink
        slot.nativeChoiceIndex = card.nativeChoiceIndex
        if card.kind == "choice" then
            choiceIndex = choiceIndex + 1
            slot.choiceIndex = choiceIndex
            slot.choiceName = card.name
        end
        slot.label:SetText((card.kind == "choice" and "CHOICE  " or "") .. card.name)
        slot.count:SetText(card.quantity > 1 and ("x" .. tostring(card.quantity)) or "")
        if card.icon then
            slot.icon:SetTexture(card.icon)
            slot.icon:Show()
            slot.iconBorder:Show()
        else
            slot.icon:Hide()
            slot.iconBorder:Hide()
        end
        slot:Show()
    end
    self.choiceCount = choiceIndex
    local rows = math.ceil(n / 2)
    -- Reserve room below the unchanged narrative body; no floating stock overlay.
    self.root:SetHeight(349 + rows * SLOT_PITCH)
    self.objectiveText:ClearAllPoints()
    self.objectiveText:SetPoint(
        "TOP", self.root, "TOP", 0, -247 - rows * SLOT_PITCH
    )
    self.objectiveText:SetText(footer)
    self:PaintPreviewChoices()
    return true
end
