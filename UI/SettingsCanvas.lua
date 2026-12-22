-------------------------------------------------------------------------------
-- RetroRuns -- SettingsCanvas.lua
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Settings page, hosted in Options > AddOns as a canvas category.
-------------------------------------------------------------------------------

local RR = RetroRuns
local UI = RR.UI

-- RetroRuns settings, hosted in Options > AddOns as a canvas category. Left
-- nav rail of tabs (General / Appearance / Toaster); the right pane shows
-- the selected tab's controls. Controls are bound directly to RetroRunsDB.
-- Canvas categories carry no native "Defaults" button, so the footer Reset
-- button is the only reset control.

if not (Settings and Settings.RegisterCanvasLayoutCategory) then
    function UI.OpenSettings() end
    return
end

-- ---- Layout system -------------------------------------------------------
local PANEL_WIDTH   = 620
local PANEL_HEIGHT  = 560
local NAV_W         = 150     -- left tab rail width
local NAV_TOP       = -64     -- first tab y (below the title)
local TAB_H         = 30
local TAB_GAP       = 4
local CONTENT_X     = NAV_W + 28   -- right pane content left edge
local CONTENT_W     = PANEL_WIDTH - CONTENT_X - 24
local ROW_GAP       = 8
local SECTION_TOP   = -6      -- first control y within a page (raised to sit
                             -- closer to the title without colliding)
local CHECK_H       = 26
local LABELED_H     = 44
local SEG_FONT_SIZE = 15
local SUB_INDENT    = 18
local UNDERLINE_PIXELS = 1   -- physical pixels under the selected choice
local VALUE_X = 240   -- page-relative x for the value column. Sized to clear
                      -- the widest label, RR.L["Hide Blizzard Boss Banner:"] at 15pt
                      -- with its sub-indent. NOT offset by CONTENT_X since
                      -- controls anchor within the page, whose origin is
                      -- already at CONTENT_X)
local SLIDER_GEM_SIZE = 18
local SLIDER_GEM_TEX  = "Interface\\AddOns\\RetroRuns\\Media\\Panel\\divider-gem-white"
local SLIDER_TRACK_H  = 4

-- RetroRuns identity palette and fonts.
local COLOR_PINK    = { 0.95, 0.35, 0.78 }
local COLOR_CYAN    = { 0.30, 0.80, 1.00 }
local COLOR_LABEL   = { 1.00, 1.00, 1.00 }
local COLOR_DIM     = { 0.62, 0.62, 0.62 }
-- The pixel face renders only the RETRO/RUNS wordmark (ASCII); all other
-- canvas text uses the client's standard font so every locale's glyphs
-- render, and settings prose stays readable at small sizes.
local RETRO_FONT    = "Interface\\AddOns\\RetroRuns\\Media\\Fonts\\04B_03.TTF"
local CANVAS_FONT   = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local CONTROL_FONT_SIZE = 15   -- shared label size for all settings controls

local ICON_BUG      = "Interface\\AddOns\\RetroRuns\\Media\\Icons\\BugIcon"
local ICON_CHAT     = "Interface\\AddOns\\RetroRuns\\Media\\Icons\\ChatIcon"
local URL_GITHUB    = "https://github.com/PhotekWoW/RetroRuns/issues"
local URL_CURSE     = "https://www.curseforge.com/wow/addons/retroruns/comments"
local URL_DISCORD   = "https://discord.gg/achievements"

-- Styles a canvas FontString: the font first (SetText on a string with no
-- font errors at load), then text and color when given, and the 1px shadow.
local function StyleText(fs, size, color, text, font, flags)
    RR.SafeSetFont(fs, font or CANVAS_FONT, size, flags or "")
    if text then fs:SetText(text) end
    if color then fs:SetTextColor(unpack(color)) end
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 1)
    return fs
end

local function NewText(parent, size, color, text, font, flags)
    return StyleText(parent:CreateFontString(nil, "ARTWORK"), size, color, text, font, flags)
end

local panel = CreateFrame("Frame", "RetroRunsSettingsCanvas", UIParent)
panel:SetSize(PANEL_WIDTH, PANEL_HEIGHT)
panel:Hide()
-- Closing the settings panel always re-locks the toast position: the green
-- drag overlay is a settings-time affordance and shouldn't linger on screen.
-- Persist the locked state so the Lock checkbox reflects it on reopen.
panel:HookScript("OnHide", function()
    if RR.SetSetting then RR:SetSetting("toasterLocked", true) end
    if RR.LockToasterAnchor then RR:LockToasterAnchor() end
    if RR._toasterLootSummaryReset then RR._toasterLootSummaryReset() end
    if RR.SetSetting then RR:SetSetting("pickerLocked", true) end
    if UI.PickerBar then UI.PickerBar.Lock() end
end)

local function ApplyPanel()
    if UI.ApplySettings then UI.ApplySettings() end
end

local controls = {}   -- every control, for refresh-on-show and reset
local pairRows = {}   -- every On | Off pair, refreshed with the Toaster state
local RefreshToasterControls   -- forward declaration (defined below)

-- ---- Title (RETRO + RUNS, brand two-tone) --------------------------------
local titleRetro = NewText(panel, 22, COLOR_PINK, "RETRO", RETRO_FONT, "OUTLINE")
titleRetro:SetPoint("TOPLEFT", 24, -20)
local titleRuns = NewText(panel, 22, COLOR_CYAN, "RUNS", RETRO_FONT, "OUTLINE")
titleRuns:SetPoint("LEFT", titleRetro, "RIGHT", 2, 0)

-- "by Photek" credit trailing the wordmark, smaller and dim so it reads
-- as a subtitle rather than competing with the brand.
local titleBy = NewText(panel, 12, COLOR_DIM, RR.L["by Photek"])
titleBy:SetPoint("LEFT", titleRuns, "RIGHT", 6, -2)

-- Vertical divider between the nav rail and the content pane.
local railDivider = panel:CreateTexture(nil, "ARTWORK")
railDivider:SetColorTexture(COLOR_CYAN[1], COLOR_CYAN[2], COLOR_CYAN[3], 0.25)
railDivider:SetWidth(1)
railDivider:SetPoint("TOPLEFT", NAV_W + 8, NAV_TOP - 2)
railDivider:SetPoint("BOTTOMLEFT", NAV_W + 8, 48)

-- ---- Pages ---------------------------------------------------------------
-- Each tab has a page frame filling the content pane. Only the selected one
-- shows. A per-page cursor tracks layout as controls are added to it.
local pages = {}
local pageCursor = {}

local function NewPage()
    local page = CreateFrame("Frame", nil, panel)
    page:SetPoint("TOPLEFT", CONTENT_X, NAV_TOP)
    page:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -24, 48)
    page:Hide()
    pages[#pages + 1] = page
    pageCursor[page] = SECTION_TOP
    return page
end

-- ---- Control builders (operate on a given page) --------------------------

-- Everything in a page's value column, so the column can move as one.
local valueColumn = {}

-- control sits in the column at height y. indent shifts it right of the column;
-- minX is the x its own label needs it to clear.
local function AddToValueColumn(page, control, y, indent, minX)
    valueColumn[#valueColumn + 1] = { page = page, control = control, y = y,
                                      indent = indent, minX = minX }
end

-- A long translated label needs more room than VALUE_X. The whole page's column
-- moves out to the widest row, so the rows stay lined up in every language.
-- Returns each page's column.
local function AlignValueColumns()
    local columnX = {}
    for _, entry in ipairs(valueColumn) do
        columnX[entry.page] = math.max(columnX[entry.page] or VALUE_X,
                                       entry.minX - entry.indent)
    end
    for _, entry in ipairs(valueColumn) do
        entry.control:ClearAllPoints()
        -- Whole pixels: on a fractional x the 1px underline can fall between
        -- pixels and vanish at some UI scales.
        entry.control:SetPoint("TOPLEFT", entry.page, "TOPLEFT",
            math.ceil(columnX[entry.page] + entry.indent), entry.y)
    end
    return columnX
end

-- A tooltip over a row's label and its controls. Each of `choices`, when
-- given, adds a line of its own with the choice's name in white.
local function AddRowHint(parent, labelText, controls, title, hint, choices)
    local function ShowHint(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip_SetTitle(GameTooltip, title)
        GameTooltip_AddNormalLine(GameTooltip, hint)
        for _, choice in ipairs(choices or {}) do
            GameTooltip_AddNormalLine(GameTooltip,
                ("|cffffffff%s:|r %s"):format(choice.name, choice.text))
        end
        GameTooltip:Show()
    end
    local labelHover = CreateFrame("Frame", nil, parent)
    labelHover:SetAllPoints(labelText)
    labelHover:EnableMouse(true)
    labelHover:HookScript("OnEnter", ShowHint)
    labelHover:HookScript("OnLeave", GameTooltip_Hide)
    for _, control in ipairs(controls) do
        control:HookScript("OnEnter", ShowHint)
        control:HookScript("OnLeave", GameTooltip_Hide)
    end
end

-- A pair of clickable text buttons (e.g. Enable | Disable, On | Off). The
-- selected one is cyan with a magenta underline; the other is gray. getValue
-- returns the current bool; setValue(bool) writes it. opts.isOperable locks
-- the pair while it returns false; opts.hint is a tooltip over the row,
-- titled opts.hintTitle; opts.offNote is a line under the row, shown while the
-- pair is off.
local function AddButtonPair(page, label, indent, trueLabel, falseLabel, getValue, setValue, opts)
    opts = opts or {}
    indent = indent or 0
    local rowY = pageCursor[page]

    local lbl = NewText(page, SEG_FONT_SIZE, COLOR_LABEL, label)
    lbl:SetPoint("TOPLEFT", indent, rowY)
    lbl:SetJustifyH("LEFT")

    local function MakeBtn(text)
        local btn = CreateFrame("Button", nil, page)
        local fs = NewText(btn, SEG_FONT_SIZE, nil, text)
        btn.fs = fs
        -- Size the button from the rendered string metrics and anchor the text
        -- inside it. Sizing the button off its own child fontstring collapses
        -- to zero width unless the fontstring carries an external anchor, which
        -- only the leading button has; this gives every button a real rect.
        btn:SetSize(math.max(1, fs:GetStringWidth()), SEG_FONT_SIZE + 4)
        fs:SetPoint("TOPLEFT", btn, "TOPLEFT")
        -- Underline; shown only when selected.
        local ul = btn:CreateTexture(nil, "ARTWORK")
        ul:SetColorTexture(COLOR_PINK[1], COLOR_PINK[2], COLOR_PINK[3], 1)
        -- Two PHYSICAL pixels, snapped to the pixel grid, so every row's
        -- underline is the same thickness whatever fractional y the row
        -- lands on. Re-applied on Refresh so a scale change does not leave
        -- it stale.
        ul:SetHeight(UNDERLINE_PIXELS / (ul:GetEffectiveScale() or 1))
        if ul.SetSnapToPixelGrid then
            ul:SetSnapToPixelGrid(true)
        end
        ul:SetPoint("TOPLEFT", fs, "BOTTOMLEFT", 0, -2)
        ul:SetPoint("TOPRIGHT", fs, "BOTTOMRIGHT", 0, -2)
        ul:Hide()
        UI.BuildUnderlineDraw(ul)
        btn.underline = ul
        -- OnClick is wired below (MakeClick) so it can respect the operable gate.
        return btn
    end

    local trueBtn = MakeBtn(trueLabel)
    local sep = page:CreateFontString(nil, "ARTWORK")
    RR.SafeSetFont(sep, CANVAS_FONT, SEG_FONT_SIZE, "")
    sep:SetText("|")
    sep:SetTextColor(unpack(COLOR_DIM))
    local falseBtn = MakeBtn(falseLabel)

    -- A label too long for the row wraps beside the buttons instead of
    -- pushing them off the page.
    local pairW = trueBtn:GetWidth() + 6 + sep:GetStringWidth() + 6 + falseBtn:GetWidth()
    local maxLabelW = math.floor(CONTENT_W - 8 - indent - 12 - pairW)
    local labelW = lbl:GetStringWidth()
    if labelW > maxLabelW then
        lbl:SetWidth(maxLabelW)
        labelW = maxLabelW
    end

    -- An indented row indents its choices too, so the sub-rows read as a
    -- block under their parent rather than sharing its column, unless
    -- opts.flushChoices keeps them in the page's column. opts.followLabel
    -- skips the column and sets the choices just after the label. The column
    -- itself is settled once every row exists (AlignValueColumns).
    local labelEnd = indent + labelW + 12
    if opts.followLabel then
        trueBtn:SetPoint("TOPLEFT", page, "TOPLEFT", math.ceil(labelEnd), rowY)
    else
        AddToValueColumn(page, trueBtn, rowY, opts.flushChoices and 0 or indent, labelEnd)
    end
    sep:SetPoint("LEFT", trueBtn, "RIGHT", 6, 0)
    falseBtn:SetPoint("LEFT", sep, "RIGHT", 6, 0)

    pageCursor[page] = pageCursor[page]
        - math.max(CHECK_H + 4, math.ceil(lbl:GetStringHeight()) + 8)

    local offNote
    if opts.offNote then
        offNote = NewText(page, 12, COLOR_DIM, opts.offNote)
        offNote:SetPoint("TOPLEFT", indent, pageCursor[page])
        pageCursor[page] = pageCursor[page] - 18
    end

    local row = { label = lbl, trueBtn = trueBtn, sep = sep, falseBtn = falseBtn }
    local operable = true   -- when false, clicks are ignored and both dim

    local function MakeClick(value)
        return function()
            if not operable then return end
            setValue(value)
            if RefreshToasterControls then RefreshToasterControls() end
        end
    end
    trueBtn:SetScript("OnClick", MakeClick(true))
    falseBtn:SetScript("OnClick", MakeClick(false))

    -- The hint shows over the label and both choices.
    if opts.hint then
        AddRowHint(page, lbl, { trueBtn, falseBtn }, opts.hintTitle or label, opts.hint)
    end

    -- Locked while opts.isOperable returns false (e.g. Coin SFX when the
    -- Toaster is disabled). Selected button still underlines so the stored
    -- choice stays visible, just muted.
    function row.Refresh()
        operable = not opts.isOperable or opts.isOperable()
        local on = getValue()
        if offNote then offNote:SetShown(not on) end
        local selColor = operable and COLOR_CYAN or COLOR_DIM
        trueBtn.fs:SetTextColor(unpack(on and selColor or COLOR_DIM))
        falseBtn.fs:SetTextColor(unpack((not on) and selColor or COLOR_DIM))
        -- Mute the underline color when locked. SetColorTexture needs an explicit
        -- alpha; the COLOR_* tables carry only RGB, so pass 1 or it renders clear.
        -- Only the selected line is recolored: one shrinking away keeps its own.
        local ur, ug, ub = unpack(operable and COLOR_PINK or COLOR_DIM)
        local selectedBtn = on and trueBtn or falseBtn
        selectedBtn.underline:SetColorTexture(ur, ug, ub, 1)
        UI.SetUnderlineDrawn(trueBtn, on)
        UI.SetUnderlineDrawn(falseBtn, not on)
        local pixelHeight = UNDERLINE_PIXELS / (trueBtn.underline:GetEffectiveScale() or 1)
        trueBtn.underline:SetHeight(pixelHeight)
        falseBtn.underline:SetHeight(pixelHeight)
    end

    pairRows[#pairRows + 1] = row
    return row
end

-- A pair standing in for a checkbox: On | Off.
local function AddToggle(page, label, indent, getValue, setValue, opts)
    return AddButtonPair(page, label, indent, RR.L["On"], RR.L["Off"], getValue, setValue, opts)
end

-- indent sets the slider under the row it belongs to; its right end stays put.
local function AddSlider(page, label, minV, maxV, step, getValue, setValue, formatValue, indent)
    indent = indent or 0
    local container = CreateFrame("Frame", nil, page)
    container:SetSize(CONTENT_W - indent, LABELED_H)
    container:SetPoint("TOPLEFT", indent, pageCursor[page])

    local title = NewText(container, CONTROL_FONT_SIZE, COLOR_LABEL)
    title:SetPoint("TOPLEFT", 0, 0)

    local slider = CreateFrame("Slider", nil, container, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", 2, -18)
    slider:SetWidth(CONTENT_W - 8 - indent)
    slider:SetMinMaxValues(minV, maxV)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(false)   -- the thumb glides; the value still steps
    if slider.Low  then slider.Low:SetText("")  end
    if slider.High then slider.High:SetText("") end
    if slider.Text then slider.Text:SetText("") end

    -- A solid bar, cyan up to the pink gem thumb and dim past it, in place
    -- of the template's groove and knob.
    if slider.ClearBackdrop then slider:ClearBackdrop() end
    for _, region in ipairs({ slider:GetRegions() }) do
        if region:IsObjectType("Texture") then region:Hide() end
    end
    slider:SetThumbTexture(SLIDER_GEM_TEX)
    local thumb = slider:GetThumbTexture()
    thumb:SetSize(SLIDER_GEM_SIZE, SLIDER_GEM_SIZE)
    thumb:SetVertexColor(COLOR_PINK[1], COLOR_PINK[2], COLOR_PINK[3], 1)
    thumb:SetDrawLayer("OVERLAY")
    if thumb.SetTexelSnappingBias then
        thumb:SetTexelSnappingBias(0)
        thumb:SetSnapToPixelGrid(false)
    end
    thumb:Show()
    local track = slider:CreateTexture(nil, "BACKGROUND")
    track:SetColorTexture(COLOR_DIM[1], COLOR_DIM[2], COLOR_DIM[3], 0.35)
    track:SetHeight(SLIDER_TRACK_H)
    track:SetPoint("LEFT", 0, 0)
    track:SetPoint("RIGHT", 0, 0)
    local fill = slider:CreateTexture(nil, "ARTWORK")
    fill:SetColorTexture(COLOR_CYAN[1], COLOR_CYAN[2], COLOR_CYAN[3], 1)
    fill:SetHeight(SLIDER_TRACK_H)
    fill:SetPoint("LEFT", 0, 0)
    fill:SetPoint("RIGHT", thumb, "CENTER", 0, 0)

    local function refreshTitle(value) title:SetText(label .. ": " .. formatValue(value)) end
    local function SnapToStep(value) return math.floor((value / step) + 0.5) * step end
    -- A glide fires this every pixel; the setting changes only when the
    -- nearest step does.
    local appliedValue, refreshing
    slider:SetScript("OnValueChanged", function(_, value)
        -- A refresh shows the saved value, which may sit between steps
        -- (a corner drag saves whole percents); it never writes one back.
        if refreshing then return end
        value = SnapToStep(value)
        if value == appliedValue then return end
        appliedValue = value
        setValue(value)
        refreshTitle(value)
    end)
    -- On release the thumb settles onto the step it was showing.
    slider:HookScript("OnMouseUp", function(self)
        self:SetValue(SnapToStep(self:GetValue()))
    end)
    container.RR_Refresh = function()
        local value = getValue()
        refreshing = true
        slider:SetValue(value)
        refreshing = false
        appliedValue = value
        refreshTitle(value)
    end
    controls[#controls + 1] = container
    container.slider = slider   -- exposed so callers can enable/disable it
    pageCursor[page] = pageCursor[page] - (LABELED_H + ROW_GAP)
    return container
end

-- A labeled dropdown; opts.hint is a tooltip over the row, titled
-- opts.hintTitle or the label, with a line for each option carrying a hint,
-- named opt.hintName or its text.
local function AddDropdown(page, label, options, getValue, setValue, opts)
    opts = opts or {}
    local container = CreateFrame("Frame", nil, page)
    container:SetPoint("TOPLEFT", 0, pageCursor[page])

    local title = NewText(container, CONTROL_FONT_SIZE, COLOR_LABEL, label)
    title:SetPoint("TOPLEFT", 4, 0)
    title:SetWidth(CONTENT_W - 8)
    title:SetJustifyH("LEFT")
    -- A label too long for the row wraps and moves the dropdown down.
    local titleH = math.ceil(title:GetStringHeight())
    local wrapH = (titleH > CONTROL_FONT_SIZE * 1.5) and (titleH - CONTROL_FONT_SIZE) or 0
    container:SetSize(CONTENT_W, LABELED_H + wrapH)

    local dd = CreateFrame("DropdownButton", nil, container, "WowStyle1DropdownTemplate")
    dd:SetPoint("TOPLEFT", 0, -18 - wrapH)
    dd:SetWidth(CONTENT_W - 8)
    if UI.StyleDropdown then UI.StyleDropdown(dd) end
    -- After StyleDropdown, whose own OnEnter clears the template's tooltip.
    if opts.hint then
        local choices = {}
        for _, opt in ipairs(options) do
            if opt.hint then
                choices[#choices + 1] = { name = opt.hintName or opt.text, text = opt.hint }
            end
        end
        AddRowHint(container, title, { dd }, opts.hintTitle or label, opts.hint, choices)
        dd:HookScript("OnMouseDown", GameTooltip_Hide)
    end

    dd:SetupMenu(function(_, rootDescription)
        for _, opt in ipairs(options) do
            local radio = UI.MenuRadio(rootDescription, opt.text,
                function() return getValue() == opt.value end,
                function() setValue(opt.value) end)
            if opt.disabled and opt.disabled() then
                radio:SetEnabled(false)
                if opt.disabledTooltip then
                    radio:SetTooltip(function(tooltip)
                        GameTooltip_AddNormalLine(tooltip, opt.disabledTooltip)
                    end)
                end
            end
        end
    end)
    container.RR_Refresh = function()
        if dd.GenerateMenu then dd:GenerateMenu() end
    end
    controls[#controls + 1] = container
    pageCursor[page] = pageCursor[page] - (LABELED_H + wrapH + ROW_GAP)
    return container
end

-- A pink divider line with its cyan gem across the page at the cursor. The
-- caller advances the cursor.
local function AddGemDivider(page)
    local line = UI.MakeDividerLine(page)
    line:SetPoint("TOPLEFT", 0, pageCursor[page])
    line:SetPoint("TOPRIGHT", page, "TOPRIGHT", -8, pageCursor[page])
    UI.MakeDividerGem(page, line)
end

-- A page heading: a cyan title, an optional pink subtitle, and the gem
-- divider under them, both wrapped to the page width.
local function AddPageTitle(page, title, subtitle)
    local function AddHeadingLine(size, color, text)
        -- Width before text, so the height measures the wrapped string.
        local line = NewText(page, size, color)
        line:SetPoint("TOPLEFT", 0, pageCursor[page])
        line:SetWidth(CONTENT_W)
        line:SetJustifyH("LEFT")
        line:SetText(text)
        pageCursor[page] = pageCursor[page]
            - (math.max(size, math.ceil(line:GetStringHeight())) + 8)
    end
    AddHeadingLine(17, COLOR_CYAN, title)
    if subtitle then AddHeadingLine(12, COLOR_PINK, subtitle) end
    AddGemDivider(page)
    pageCursor[page] = pageCursor[page] - 14
end

-- ---- Footer buttons ------------------------------------------------------

local function MakeTextButton(label, x, y, width, onClick)
    local btn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btn:SetPoint("BOTTOMLEFT", x, y)
    btn:SetText(label)
    -- The width argument is a minimum: localized labels wider than the
    -- design width grow the button instead of overflowing it.
    local fit = (btn:GetTextWidth() or 0) + 24
    btn:SetSize(math.max(width or 160, fit), 24)
    btn:SetScript("OnClick", onClick)
    return btn
end

-- ---- Build the three pages -----------------------------------------------

local pageGeneral, pageAppearance, pageToaster, pageCustomize, pagePicker,
    pagePickerCustomize, pageMap, pageLocator, pageWhatsNew, pageHelp =
    NewPage(), NewPage(), NewPage(), NewPage(), NewPage(), NewPage(), NewPage(),
    NewPage(), NewPage(), NewPage()

-- Pages added since a player last looked. Each carries a tag on its tab, and
-- the main panel's settings button a [!], until the page has been opened.
local NEW_PAGES = { [pageLocator] = "locator" }

local function PageIsNew(page)
    local key = NEW_PAGES[page]
    if not key then return false end
    local seen = RR:GetSetting("settingsPagesSeen", nil)
    return not (type(seen) == "table" and seen[key] == true)
end

-- General (was "Behavior")
AddPageTitle(pageGeneral, RR.L["General"], RR.L["Startup, Boss Order & Transmog Defaults"])

AddDropdown(pageGeneral, RR.L["On Login Show RetroRuns"], {
        { value = "minimized", text = RR.L["Open minimized"],
          hint = RR.L["Just the small bar"] },
        { value = "full",      text = RR.L["Open full"],
          hint = RR.L["The whole panel"] },
        { value = "hidden",    text = RR.L["Don't open"],
          hint = RR.L["Stays closed until you open it"] },
    },
    function() return RR:GetSetting("launchMode", "minimized") end,
    function(value) RR:SetSetting("launchMode", value) end,
    { hint = RR.L["Sets how the RetroRuns panel opens when you log in. A /reload leaves it as it was."] })

AddDropdown(pageGeneral, RR.L["Boss Progress Display"], {
        { value = "rr", text = RR.L["Kill Order (Default)"],
          hint = RR.L["The order the route takes"] },
        { value = "ej", text = RR.L["Blizzard Journal Order"],
          hint = RR.L["The order in Blizzard's Adventure Guide"] },
    },
    function() return RR:GetSetting("bossOrderMode", "rr") end,
    function(value) RR:SetSetting("bossOrderMode", value); if UI.Update then UI.Update() end end,
    { hint = RR.L["Sets the order of the Boss Progress list. This doesn't change the route."] })

AddDropdown(pageGeneral, RR.L["Auto-skip optional bosses with nothing left to collect"], {
        { value = "on",     text = RR.L["On"],
          hint = RR.L["Auto-skips"] },
        { value = "off",    text = RR.L["Off"],
          hint = RR.L["Includes the boss anyway"] },
        { value = "prompt", text = RR.L["Prompt Me"],
          hint = RR.L["Asks you each run"] },
    },
    function() return RR:GetSetting("collectedSkipMode", "on") end,
    function(value)
        RR:ZoneLog(("collectedSkipMode: %s -> %s"):format(
            tostring(RR:GetSetting("collectedSkipMode", "on")), tostring(value)))
        RR:SetSetting("collectedSkipMode", value)
        RR:ComputeNextStep()
        if UI.Update then UI.Update() end
    end,
    { hint = RR.L["Sets what the addon does with a boss that has nothing left for you to collect."] })

AddDropdown(pageGeneral, RR.L["Default Transmog Filter"], {
        { value = "mine", text = RR.L["Show My Class"], hintName = RR.L["My Class"],
          hint = RR.L["Filter to your own class"] },
        { value = "all",  text = RR.L["Show All Classes"], hintName = RR.L["All Classes"],
          hint = RR.L["Filter to show all classes"] },
    },
    function() return RR:GetSetting("tmogDefaultClassFilter", "mine") end,
    function(value)
        RR:SetSetting("tmogDefaultClassFilter", value)
        if UI.RefreshTmogWindowIfShown then UI.RefreshTmogWindowIfShown() end
    end,
    { hint = RR.L["For bosses that drop class-specific loot, sets the default filter view."] })

AddToggle(pageGeneral, RR.L["Minimap Button:"], 0,
    function() return RR:GetSetting("showMinimap") ~= false end,
    function(value)
        RR:SetSetting("showMinimap", value)
        if RR.minimapButton then
            if value then RR.minimapButton:Show() else RR.minimapButton:Hide() end
        end
    end,
    { followLabel = true,
      offNote = RR.L["Type |cffffffff/rr|r to open the addon."] })

-- Appearance
AddPageTitle(pageAppearance, RR.L["Appearance"], RR.L["Font, Scale & Opacity"])

-- Font Size max is RR.FONT_SIZE_MAX (the size the fixed-width frame fits).
AddSlider(pageAppearance, RR.L["Font Size"], 10, RR.FONT_SIZE_MAX or 14, 1,
    function() return RR:GetSetting("fontSize", 12) end,
    function(value)
        RR:SetSetting("fontSize", value)
        ApplyPanel()
    end,
    function(value) return tostring(value) end)

-- Same range as the corner grips; both hold the panel's top-left in place.
AddSlider(pageAppearance, RR.L["Window Scale"],
    UI.ScaleGrips.MIN_SCALE * 100, UI.ScaleGrips.MAX_SCALE * 100, 5,
    function() return math.floor((RR:GetSetting("windowScale", 1.0) * 100) + 0.5) end,
    function(value)
        UI.ScaleGrips.SetMainScale(value / 100)
    end,
    function(value) return string.format("%.2fx", value / 100) end)

AddSlider(pageAppearance, RR.L["Panel Opacity"], 20, 100, 5,
    function() return math.floor((RR:GetSetting("panelOpacity", 1.0) * 100) + 0.5) end,
    function(value) RR:SetSetting("panelOpacity", value / 100); ApplyPanel() end,
    function(value) return string.format("%d%%", value) end)

AddDropdown(pageAppearance, RR.L["Body Font"], {
        { value = "standard", text = RR.L["Friz Quadrata (Default)"] },
        { value = "retro",    text = "04B_03",
          disabled = function() return not RR:FontStyleSupportsLocale("retro") end,
          disabledTooltip = RR.L["This font does not include the characters your game language requires."] },
        { value = "vt323",    text = "VT323",
          disabled = function() return not RR:FontStyleSupportsLocale("vt323") end,
          disabledTooltip = RR.L["This font does not include the characters your game language requires."] },
    },
    function() return RR:GetSetting("bodyFontStyle", "standard") end,
    function(value)
        RR:SetSetting("bodyFontStyle", value)
        ApplyPanel()
    end)

-- Toaster
-- A read-only Status line states the live truth (Active / Off / Travel to a
-- Supported Instance / Disabled in Timewalking or a holiday queue). Below it,
-- an Enable | Disable button pair sets the toast preference, followed by
-- indented On | Off sub-preferences (Loot Summary, Hide Blizzard Boss Banner,
-- Coin SFX). The selected button in each pair is
-- underlined to signal it is the active choice (and that these are clickable).
local COLOR_AMBER    = { 1.00, 0.55, 0.20 }   -- "travel to...", "disabled in..."
local COLOR_GREEN    = { 0.40, 0.90, 0.45 }   -- "active"
local COLOR_RED      = { 0.95, 0.35, 0.35 }   -- "manually disabled"
local STATUS_FONT_SIZE = 13   -- Active Status value only: "Travel to a
                              -- Supported Instance" overruns the row at
                              -- SEG_FONT_SIZE.

-- Tagline header for the Toaster tab.
AddPageTitle(pageToaster, RR.L["Toast what matters. Silence everything else."],
    RR.L["Quiet the Spam from Blizzard's Native Notifications"])

-- Read-only Status line: "Status:" + a state word set by Refresh.
local statusArrow, statusValue
local ARROW_TEX = "Interface\\AddOns\\RetroRuns\\Media\\Icons\\ArrowDown"
do
    NewText(pageToaster, SEG_FONT_SIZE, COLOR_LABEL, RR.L["Active Status:"])
        :SetPoint("TOPLEFT", 0, pageCursor[pageToaster])

    -- Arrow as a texture (Unicode arrow glyphs do not render in our fonts).
    -- White-authored money-frame arrows tint cleanly via SetVertexColor; the
    -- texture is swapped up/down and colored per-state in Refresh.
    statusArrow = pageToaster:CreateTexture(nil, "ARTWORK")
    statusArrow:SetSize(12, 12)
    statusArrow:SetTexture(ARROW_TEX)   -- white asset; tinted per-state below
    AddToValueColumn(pageToaster, statusArrow, pageCursor[pageToaster] - 2, 0, 0)

    -- The state word; Refresh sets its text and color.
    statusValue = NewText(pageToaster, STATUS_FONT_SIZE)
    statusValue:SetPoint("LEFT", statusArrow, "RIGHT", 5, 0)

    pageCursor[pageToaster] = pageCursor[pageToaster] - (CHECK_H + 4)
end

local function ToasterEnabled()
    return RR:GetSetting("toasterEnabled", false) ~= false
end

AddButtonPair(pageToaster, RR.L["Toaster:"], 0, RR.L["Enable"], RR.L["Disable"],
    ToasterEnabled,
    function(value) if RR.SetToaster then RR:SetToaster(value) end end,
    { hintTitle = RR.L["Toaster"],
      hint = RR.L["Inside supported instances, replaces Blizzard's loot and collection pop-ups with toasts for new appearances and special loot."] })

-- Sub-rows are operable only when the Toaster is enabled.
AddToggle(pageToaster, RR.L["Loot Summary:"], SUB_INDENT,
    function() return RR:GetSetting("toasterLootSummary", true) ~= false end,
    function(value) RR:SetSetting("toasterLootSummary", value) end,
    { isOperable = ToasterEnabled,
      hintTitle = RR.L["Loot Summary"],
      hint = RR.L["Consolidates the loot lines from each kill into one chat line, with |cffffffff[view]|r for the full list. Turn |cffffffffoff|r to keep Blizzard's own loot lines."] })

AddToggle(pageToaster, RR.L["Reputation Summary:"], SUB_INDENT,
    function() return RR:GetSetting("toasterReputationSummary", true) ~= false end,
    function(value) RR:SetSetting("toasterReputationSummary", value) end,
    { isOperable = ToasterEnabled,
      hintTitle = RR.L["Reputation Summary"],
      hint = RR.L["Consolidates the reputation lines from a fight into one chat line after combat ends, with |cffffffff[view]|r for each faction's gain."] })

-- Stored value means "suppress Blizzard's banner": On = hidden. Default on
-- (true) so the banner is hidden whenever the Toaster is active. Toggling it
-- live re-reconciles the suppression immediately.
AddToggle(pageToaster, RR.L["Hide Blizzard Boss Banner:"], SUB_INDENT,
    function() return RR:GetSetting("toasterHideBossBanner", true) ~= false end,
    function(value)
        RR:SetSetting("toasterHideBossBanner", value)
        if RR._RefreshToasterBannerSuppression then RR._RefreshToasterBannerSuppression() end
    end,
    { isOperable = ToasterEnabled,
      hintTitle = RR.L["Hide Blizzard Boss Banner"],
      hint = RR.L["Hides the loot list under Blizzard's boss kill banner, since the toasts and loot summary already show it. The banner itself still appears."] })

AddToggle(pageToaster, RR.L["Coin SFX:"], SUB_INDENT,
    function() return RR:GetSetting("toasterSound", true) ~= false end,
    function(value) RR:SetSetting("toasterSound", value) end,
    { isOperable = ToasterEnabled,
      hintTitle = RR.L["Coin SFX"],
      hint = RR.L["Plays a coin chime with each toast."] })

-- Spacing + divider separating the controls above from the preview below.
do
    pageCursor[pageToaster] = pageCursor[pageToaster] - 10
    AddGemDivider(pageToaster)
    pageCursor[pageToaster] = pageCursor[pageToaster] - 44
end

-- ---- Live toast preview --------------------------------------------------
-- A real (non-functional) sample batch rendered with the actual toast code, so
-- it always reflects the current look. A Play button replays the reveal. The
-- toast stack sits on the left; the two feature notes and the loot summary
-- preview stack in the right column.
do
    -- The whole preview region lives in one scaled-down container; layout math
    -- inside uses a container-local cursor, and the page cursor advances by the
    -- container's scaled height afterward.
    local PREVIEW_SCALE = 0.75
    pageCursor[pageToaster] = pageCursor[pageToaster] - 2 * (CHECK_H + 4)
    local container = CreateFrame("Frame", nil, pageToaster)
    container:SetScale(PREVIEW_SCALE)
    -- Width is divided by scale so the scaled frame still spans the page width.
    container:SetPoint("TOPLEFT", 0, pageCursor[pageToaster])
    container:SetWidth((CONTENT_W) / PREVIEW_SCALE)
    local cy = 0   -- container-local cursor (descends from the top)

    local lbl = NewText(container, CONTROL_FONT_SIZE, COLOR_LABEL, RR.L["Toaster Preview"])
    lbl:SetPoint("TOPLEFT", 0, cy)

    -- Host frame the sample batch is anchored within. Width fixed here;
    -- height is set below from the stack extent the batch reports.
    local host = CreateFrame("Frame", nil, container)
    host:SetWidth(220)

    if RR.BuildPreviewBatch then
        local group = RR:BuildPreviewBatch(host)
        RR._toasterPreviewGroup = group   -- handle for post-load font refresh

        -- Play button sits just right of the preview label. Both the label
        -- and the button text vary a lot by language, so the button sizes to
        -- its own text and the pair is kept clear of the right column: if
        -- they would reach it, the button drops onto its own line beneath
        -- the label instead of sliding under the notes.
        local play = CreateFrame("Button", nil, container, "UIPanelButtonTemplate")
        play:SetText(RR.L["Play"])
        local playW = math.max(60, math.ceil(play:GetTextWidth() + 20))
        play:SetSize(playW, 20)

        local RIGHT_X = 248
        local NOTE_W  = 200
        local labelW  = math.ceil(lbl:GetStringWidth())
        local playWrapped = (labelW + 10 + playW) > (RIGHT_X - 12)
        if playWrapped then
            play:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -6)
        else
            play:SetPoint("LEFT", lbl, "RIGHT", 10, 0)
        end

        -- The right column holds three stacked text blocks: the "Toasts only
        -- pop" note, the "Everything else" note, and the loot summary
        -- preview. The toast stack occupies the left column. Every vertical
        -- offset below is MEASURED from rendered text heights (floored at the
        -- font size in case metrics are unavailable at build), never assumed:
        -- translated strings wrap to different line counts, and fixed offsets
        -- sized for English collide in longer locales.
        local function blockHeight(fontString, fontSize)
            return math.max(fontSize, math.ceil(fontString:GetStringHeight()))
        end

        -- "Toasts only pop" note, top of the right column. Narrow width wraps
        -- it to a few lines beside the toast stack.
        local noteTop = cy - 30
        local note = NewText(container, 16, COLOR_PINK)
        note:SetPoint("TOPLEFT", RIGHT_X, noteTop)
        note:SetWidth(NOTE_W)
        note:SetJustifyH("LEFT")
        note:SetText(RR.L["Toasts only pop for new appearances or special loot."])

        -- Toast stack, left column, below the Preview/Play row. The host is
        -- sized to the stack's true extent (reported by the batch) so the
        -- legend can anchor below it without guessing. A wrapped Play button
        -- adds its own row, so the stack starts below that instead.
        cy = cy - 30 - (playWrapped and 26 or 0)
        local toastTop = cy
        local stackH = math.ceil(group.stackHeight or 170)
        host:SetSize(220, stackH)
        host:SetPoint("TOPLEFT", 8, cy)

        -- "Everything else" note flows below the first note's rendered
        -- bottom, whatever line count the locale produced.
        local note2Top = noteTop - blockHeight(note, 16) - 14
        local note2 = NewText(container, 16, COLOR_PINK)
        note2:SetPoint("TOPLEFT", RIGHT_X, note2Top)
        note2:SetWidth(NOTE_W)
        note2:SetJustifyH("LEFT")
        note2:SetText(RR.L["Everything else prints to chat in a summary."])

        -- Click-action legend, left column, below the sample toast stack.
        -- Each line is "gesture: action" in every locale; the gesture segment
        -- (up to the first colon) renders in the accent cyan so the three
        -- rows scan as a keybind table rather than a text blob. A line
        -- without a colon renders unstyled.
        local function StyleGestureLine(line)
            local colonAt = line:find(":", 1, true)
            if not colonAt then return line end
            return "|cff4DCCFF" .. line:sub(1, colonAt - 1) .. "|r"
                .. line:sub(colonAt)
        end
        local legendTop = toastTop - stackH - 10
        local legend = NewText(container, 16, COLOR_LABEL)
        legend:SetPoint("TOPLEFT", 8, legendTop)
        legend:SetWidth(NOTE_W + 28)
        legend:SetJustifyH("LEFT")
        legend:SetSpacing(4)
        legend:SetText(StyleGestureLine(RR.L["Ctrl+Left: Preview"]) .. "\n"
            .. StyleGestureLine(RR.L["Left-Click: Collections"]) .. "\n"
            .. StyleGestureLine(RR.L["Right-Click: Dismiss"]))

        -- Loot summary preview flows below the second note.
        local summaryTop = note2Top - blockHeight(note2, 16) - 16
        local summaryHdr = NewText(container, CONTROL_FONT_SIZE, COLOR_LABEL)
        summaryHdr:SetPoint("TOPLEFT", RIGHT_X, summaryTop)
        summaryHdr:SetWidth(CONTENT_W / PREVIEW_SCALE - RIGHT_X)
        summaryHdr:SetJustifyH("LEFT")
        summaryHdr:SetText(RR.L["Loot Summary Preview (in Chat)"])

        -- Left column's bottom edge: the legend's rendered extent. Held for
        -- the container-height computation at the end of this branch, which
        -- must clear BOTH columns.
        local leftBottom = legendTop - blockHeight(legend, 16)

        -- The summary line (always shown, carries the [view] link), then the
        -- "Looted:" expansion that [view] reveals. Both hold the column's
        -- width, so a long translation wraps inside the page.
        local PREFIX = "|cff4DCCFFR|cffF259C7R|r|cff7f7f7f:|r|r "
        local summaryRow = container:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        summaryRow:SetJustifyH("LEFT")
        summaryRow:SetPoint("TOPLEFT", summaryHdr, "BOTTOMLEFT", 0, -8)
        summaryRow:SetWidth(CONTENT_W / PREVIEW_SCALE - RIGHT_X)

        local expRows = {}
        local function buildExpRow(i, anchorTo)
            local cl = container:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            cl:SetJustifyH("LEFT")
            cl:SetPoint("TOPLEFT", anchorTo, "BOTTOMLEFT", 0, -4)
            cl:SetWidth(CONTENT_W / PREVIEW_SCALE - RIGHT_X)
            cl:Hide()
            expRows[i] = cl
            return cl
        end

        local function ResolveChatRows()
            summaryRow:SetText(PREFIX .. group:GetSummaryLine())
            local rows = group:GetExpansionRows()
            for j, text in ipairs(rows) do
                if expRows[j] then expRows[j]:SetText(PREFIX .. text) end
            end
        end

        local expansionRows = select(1, group:GetExpansionRows())
        local prev = summaryRow
        for i = 1, #expansionRows do
            prev = buildExpRow(i, prev)
        end
        ResolveChatRows()

        local shownOnce = false
        local function ShowExpansion()
            if shownOnce then return end   -- one-way reveal; ignore re-clicks
            shownOnce = true
            -- Cascade the rows in one-by-one, matching the live feature where
            -- ShowVendorList prints each line in sequence. Stagger via per-row
            -- timers; FontStrings can't OnUpdate, so use stock UIFrameFadeIn.
            for i, cl in ipairs(expRows) do
                cl:SetAlpha(0)
                cl:Show()
                C_Timer.After((i - 1) * 0.10, function()
                    UIFrameFadeIn(cl, 0.12, 0, 1)
                end)
            end
        end
        local function HideExpansion()
            shownOnce = false
            for _, cl in ipairs(expRows) do cl:Hide() end
        end
        -- Expose so closing the settings window resets this preview to its
        -- collapsed (pre-[view]-click) state, matching how it looks on open.
        RR._toasterLootSummaryReset = HideExpansion

        -- The page handles the preview's [view] link locally (reveal once),
        -- instead of routing to chat. Pattern mirrors the in-raid panel's
        -- hyperlink handlers. Link scheme matches the live one: addon:RetroRuns:vg:N.
        container:SetHyperlinksEnabled(true)
        container:SetScript("OnHyperlinkClick", function(_, link)
            if link and link:match("^addon:RetroRuns:vg:") then
                ShowExpansion()
            end
        end)

        -- Re-resolve names when the client returns item info (handles the
        -- first-open uncached case where names showed as "item:NNNN").
        local waiter = CreateFrame("Frame")
        waiter:RegisterEvent("GET_ITEM_INFO_RECEIVED")
        waiter:SetScript("OnEvent", function() ResolveChatRows() end)

        -- Play replays the toast reveal and re-collapses the expansion so the
        -- [view] click is demonstrable again, then cascades the summary in.
        play:SetScript("OnClick", function()
            if group.PlayReveal then group:PlayReveal() end
            HideExpansion()
            summaryRow:SetAlpha(0)
            C_Timer.After(1.0, function() UIFrameFadeIn(summaryRow, 0.15, 0, 1) end)
        end)

        -- Container bottom must clear BOTH columns: the loot summary
        -- preview's full extent on the right (header, summary line, and the
        -- [view]-revealed expansion rows at ~15px each, with a line spare for
        -- a summary that wraps), and the click-action legend on the left.
        local total = 2 + #expansionRows
        cy = math.min(leftBottom, summaryTop - 18 - (total * 15)) - 6
    else
        cy = cy - 30
        host:SetPoint("TOPLEFT", 8, cy)
        cy = cy - 178
    end

    -- Size the container to the content it holds, then advance the PAGE cursor
    -- by the container's *scaled* height so anything below it (the divider and
    -- bottom-anchored disclaimer) accounts for the shrink.
    local localHeight = -cy
    container:SetHeight(localHeight)
    pageCursor[pageToaster] = pageCursor[pageToaster] - (localHeight * PREVIEW_SCALE)
end

-- Disclaimer pinned to the panel's footer band, level with the bug/chat
-- icons, so it sits below the page content rather than within it. A yellow
-- [!] glyph at its left marks it as a standing caution.
do
    local disclaimer = NewText(panel, 12, { 0.6, 0.6, 0.6 })
    -- Confined to the right content pane, bottom-aligned to the footer icon
    -- baseline so long text wraps upward within the footer band.
    disclaimer:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", CONTENT_X + 16, 16)
    disclaimer:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -12, 16)
    disclaimer:SetJustifyH("LEFT")
    local footerNotes = {
        [pageToaster] = RR.L["Other addons with custom loot toast/chat notifications may produce duplicates. Examples: LS: Toasts, AllTheThings, etc."],
        [pageLocator] = RR.L["Radar only works inside instances when solo. In a party or raid, it turns off on its own."],
    }

    -- [!] rides the top line of the disclaimer, in the gutter.
    local flash = NewText(panel, 14, { 1, 1, 0 }, "[!]")
    flash:SetPoint("TOPRIGHT", disclaimer, "TOPLEFT", -4, 0)

    -- Panel children, so they show only on a tab that has a note.
    local function UpdateDisclaimerVisibility()
        local note
        for page, text in pairs(footerNotes) do
            if page:IsShown() then note = text end
        end
        if note then disclaimer:SetText(note) end
        disclaimer:SetShown(note ~= nil)
        flash:SetShown(note ~= nil)
    end
    panel.RR_UpdateDisclaimerVisibility = UpdateDisclaimerVisibility
    UpdateDisclaimerVisibility()
end

-- ---- Customize submenu page ----------------------------------------------
-- Indented under Toaster in the nav rail. Settings flow from the top; the
-- ratio-correct live mockup is pinned to the bottom of the page so it stays
-- put as more controls are added above it.
do
    AddPageTitle(pageCustomize, RR.L["Customize Toaster"], RR.L["Size, Position & Preview"])

    -- On = locked (default); Off surfaces the drag overlay to reposition the
    -- toasts.
    AddToggle(pageCustomize, RR.L["Lock toasts:"], 0,
        function() return RR:GetSetting("toasterLocked", true) end,
        function(locked)
            RR:SetSetting("toasterLocked", locked)
            if locked then
                if RR.LockToasterAnchor then RR:LockToasterAnchor() end
            else
                if RR.UnlockToasterAnchor then RR:UnlockToasterAnchor() end
            end
        end,
        { hintTitle = RR.L["Lock toasts"],
          hint = RR.L["Turn |cffffffffOFF|r to drag the toasters around, and back |cffffffffON|r to lock them"] })

    -- Toast scale (toasterScale, 0.5-1.5). Updates the mockup and live toasts.
    AddSlider(pageCustomize, RR.L["Toast Scale"], 50, 150, 5,
        function() return math.floor((RR:GetSetting("toasterScale", 1.0) * 100) + 0.5) end,
        function(value)
            RR:SetSetting("toasterScale", value / 100)
            if RR._toasterMock then RR._toasterMock:SetToastScale(value / 100) end
            if RR.ApplyToasterScale then RR:ApplyToasterScale() end
        end,
        function(value) return value .. "%" end)

    -- Toast duration (seconds, 1.5..8.0). Grayed while "remain until clicked"
    -- is on.
    local durationSlider = AddSlider(pageCustomize, RR.L["Toast Duration"], 1.5, 8.0, 0.5,
        function() return RR:GetSetting("toasterDuration", 5.0) end,
        function(value) RR:SetSetting("toasterDuration", value) end,
        function(value) return ("%.1fs"):format(value) end)

    -- Keep toasts up until clicked; grays the duration slider when on.
    local function ApplyDurationSliderState()
        local stay = RR:GetSetting("toasterStayUntilClick", false)
        if durationSlider and durationSlider.slider then
            if stay then durationSlider.slider:Disable()
            else durationSlider.slider:Enable() end
            durationSlider:SetAlpha(stay and 0.4 or 1.0)
        end
    end

    AddToggle(pageCustomize, RR.L["Toasts remain visible until right-clicked:"], 0,
        function() return RR:GetSetting("toasterStayUntilClick", false) end,
        function(value)
            RR:SetSetting("toasterStayUntilClick", value)
            ApplyDurationSliderState()
        end)
    -- Sync the slider's grayed state whenever the page refreshes (e.g. reopen
    -- or reset), not just on click.
    controls[#controls + 1] = { RR_Refresh = ApplyDurationSliderState }

    -- Live mockup pinned to the bottom of the page (stays put as settings grow
    -- above it). Its RR.L["Live Preview:"] label sits just above it, with
    -- Reset Position across from the label.
    if RR.BuildToasterMockup then
        local MOCK_SCALE = 0.5

        local mock = RR:BuildToasterMockup(pageCustomize, MOCK_SCALE)
        mock.frame:SetPoint("BOTTOMLEFT", pageCustomize, "BOTTOMLEFT", 8, 2)
        RR._toasterMock = mock   -- handle for live updates as controls change

        NewText(pageCustomize, CONTROL_FONT_SIZE, COLOR_LABEL, RR.L["Live Preview:"])
            :SetPoint("BOTTOMLEFT", mock.frame, "TOPLEFT", -8, 6)

        -- Returns the toasts to the default panel-anchored spot, clearing any
        -- custom dragged position. MakeTextButton positions on the panel, so
        -- it is re-anchored here.
        local resetPosBtn = MakeTextButton(RR.L["Reset Position"], 0, 0, 140, function()
            if RR.ResetToasterAnchor then RR:ResetToasterAnchor() end
        end)
        resetPosBtn:SetParent(pageCustomize)
        resetPosBtn:ClearAllPoints()
        resetPosBtn:SetPoint("BOTTOMRIGHT", mock.frame, "TOPLEFT", CONTENT_W - 16, 3)
    end
end

-- ---- What's New page -----------------------------------------------------
-- Renders the same release-notes body as the main-panel "What's New?" popup,
-- from the shared RR.WhatsNew data (via UI.BuildWhatsNewBody). Scrollable, so
-- the full last-N release set fits regardless of length.
do
    AddPageTitle(pageWhatsNew, RR.L["What's New"], RR.L["Release Notes for Recent Versions"])

    -- Scrollable body: ScrollFrame fills the page, scrollChild holds the
    -- wrapped notes. -22 right inset leaves room for the scrollbar.
    local scroll = CreateFrame("ScrollFrame", nil, pageWhatsNew, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 0, pageCursor[pageWhatsNew])
    scroll:SetPoint("BOTTOMRIGHT", pageWhatsNew, "BOTTOMRIGHT", -22, 0)

    local scrollChild = CreateFrame("Frame", nil, scroll)
    scrollChild:SetSize(CONTENT_W - 22, 1)
    scroll:SetScrollChild(scrollChild)

    local body = scrollChild:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    body:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, 0)
    body:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", 0, 0)
    body:SetJustifyH("LEFT")
    body:SetJustifyV("TOP")
    body:SetWordWrap(true)
    body:SetSpacing(2)

    -- Render the body lazily on show: RR.WhatsNew is static at load, but
    -- building on show keeps this in step with the popup and lets the
    -- scrollChild size to the rendered height after fonts are ready.
    local function RefreshWhatsNew()
        if not (UI and UI.BuildWhatsNewBody) then return end
        body:SetText(UI.BuildWhatsNewBody())
        local bodyHeight = body:GetStringHeight() or 0
        scrollChild:SetHeight(math.max(1, bodyHeight))
    end
    pageWhatsNew:HookScript("OnShow", RefreshWhatsNew)
    -- Also build once now in case the page is the first shown before any
    -- OnShow fires through the tab path.
    RefreshWhatsNew()
end

-- ---- Help page -----------------------------------------------------------
-- Command reference (mirrors the user-facing `/rr help` output verbatim) and
-- the GitHub / CurseForge links (same copy-URL popups as the footer icons).
do
    AddPageTitle(pageHelp, RR.L["Help"], RR.L["Commands, Links & Feedback"])

    -- Author credit + Discord, at the top of the page.
    NewText(pageHelp, 12, nil, RR.L["|cffF259C7Author:|r |cffffffffPhotek|r"])
        :SetPoint("TOPLEFT", 0, pageCursor[pageHelp])
    pageCursor[pageHelp] = pageCursor[pageHelp] - (12 + 6)

    local hangout = NewText(pageHelp, 12, COLOR_CYAN, RR.L["Known Hangout:"])
    hangout:SetPoint("TOPLEFT", 8, pageCursor[pageHelp])

    -- Clickable URL: white text with a Button overlay (FontStrings can't
    -- take clicks). Click opens the copy-URL popup, same as the link rows.
    local urlFS = NewText(pageHelp, 12, { 1, 1, 1 }, URL_DISCORD)
    urlFS:SetPoint("LEFT", hangout, "RIGHT", 6, 0)

    local urlBtn = CreateFrame("Button", nil, pageHelp)
    urlBtn:SetPoint("TOPLEFT", urlFS, "TOPLEFT", 0, 2)
    urlBtn:SetPoint("BOTTOMRIGHT", urlFS, "BOTTOMRIGHT", 0, -2)
    urlBtn:SetScript("OnClick", function()
        StaticPopup_Show("RETRORUNS_DISCORD_URL", nil, nil, { url = URL_DISCORD })
    end)
    urlBtn:SetScript("OnEnter", function(self)
        urlFS:SetTextColor(unpack(COLOR_CYAN))
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(RR.L["Copy the Discord invite"], 1, 1, 1)
        GameTooltip:Show()
    end)
    urlBtn:SetScript("OnLeave", function()
        urlFS:SetTextColor(1, 1, 1)
        GameTooltip:Hide()
    end)
    pageCursor[pageHelp] = pageCursor[pageHelp] - (12 + 12)

    -- Section: Commands -----------------------------------------------------
    NewText(pageHelp, 13, COLOR_PINK, RR.L["Commands"])
        :SetPoint("TOPLEFT", 0, pageCursor[pageHelp])
    pageCursor[pageHelp] = pageCursor[pageHelp] - (13 + 8)

    -- Command reference rows. Text is verbatim from the user-facing
    -- `/rr help` output in Core.lua -- keep the two in sync if either
    -- changes. The command token renders in cyan, its description in dim
    -- gray at a fixed column so descriptions line up.
    local CMD_COL  = 120  -- x-offset of the description column from the cmd
    local CMD_ROW_H = 12 + 6
    local commands = {
        { "/rr",            RR.L["toggle main panel"] },
        { "/rr status",     RR.L["current instance, step, kill state"] },
        { "/rr tmog",       RR.L["open transmog browser"] },
        { "/rr skips",      RR.L["account-wide raid skip status"] },
        { "/rr settings",   RR.L["open settings window"] },
    }
    for _, entry in ipairs(commands) do
        NewText(pageHelp, 12, COLOR_CYAN, entry[1])
            :SetPoint("TOPLEFT", 8, pageCursor[pageHelp])
        -- Width before text, so a long translation wraps and the height
        -- measures it.
        local description = NewText(pageHelp, 12, COLOR_DIM)
        description:SetPoint("TOPLEFT", 8 + CMD_COL, pageCursor[pageHelp])
        description:SetWidth(CONTENT_W - 8 - 8 - CMD_COL)
        description:SetJustifyH("LEFT")
        description:SetText(entry[2])
        pageCursor[pageHelp] = pageCursor[pageHelp]
            - math.max(CMD_ROW_H, math.ceil(description:GetStringHeight()) + 6)
    end

    pageCursor[pageHelp] = pageCursor[pageHelp] - 10

    -- Section: Links --------------------------------------------------------
    NewText(pageHelp, 13, COLOR_PINK, RR.L["Links"])
        :SetPoint("TOPLEFT", 0, pageCursor[pageHelp])
    pageCursor[pageHelp] = pageCursor[pageHelp] - (13 + 12)

    -- Each link row: a tinted icon button (opens a copy-URL popup) with a cyan
    -- label. Only the icon is clickable.
    local LINK_ICON   = 26
    local LINK_ROW_H  = LINK_ICON + 12

    -- helper: build one icon+label link row at the current page cursor.
    local function MakeLinkRow(texture, color, label, popupKey, url, tooltip)
        local rowY = pageCursor[pageHelp]

        local icon = CreateFrame("Button", nil, pageHelp)
        icon:SetSize(LINK_ICON, LINK_ICON)
        icon:SetPoint("TOPLEFT", 8, rowY)
        icon:SetNormalTexture(texture)
        icon:SetHighlightTexture(texture)
        local normal = icon:GetNormalTexture()
        if normal then normal:SetVertexColor(color[1], color[2], color[3]) end
        local hl = icon:GetHighlightTexture()
        if hl then hl:SetVertexColor(color[1], color[2], color[3]); hl:SetAlpha(0.4) end

        local fs = NewText(pageHelp, 13, COLOR_CYAN, label)
        -- Vertically center the label against the icon (icon spans rowY down
        -- to rowY-LINK_ICON; the label baseline sits at the icon's middle).
        fs:SetPoint("LEFT", icon, "RIGHT", 12, 0)

        local function open()
            StaticPopup_Show(popupKey, nil, nil, { url = url })
        end
        -- Icon hover brightens the label as a visual cue that the row is a
        -- link, even though only the icon takes the click.
        icon:SetScript("OnClick", open)
        icon:SetScript("OnEnter", function(self)
            fs:SetTextColor(1, 1, 1)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(tooltip, 1, 1, 1)
            GameTooltip:Show()
        end)
        icon:SetScript("OnLeave", function()
            fs:SetTextColor(unpack(COLOR_CYAN))
            GameTooltip:Hide()
        end)

        pageCursor[pageHelp] = pageCursor[pageHelp] - LINK_ROW_H
    end

    MakeLinkRow(ICON_CHAT, COLOR_CYAN, RR.L["Curseforge - Leave a comment"],
        "RETRORUNS_CHAT_URL", URL_CURSE, RR.L["Comments and feedback (CurseForge)"])
    MakeLinkRow(ICON_BUG, COLOR_PINK, RR.L["Github - Report a bug"],
        "RETRORUNS_BUG_URL", URL_GITHUB, RR.L["Report a bug (GitHub)"])
end

-- Map ---------------------------------------------------------------------
-- The world-map corner checkbox and these controls read the same settings,
-- and every path repaints through overlay:Refresh, so they cannot drift.

local function RepaintMapOverlay()
    if RetroRunsMapOverlay and RetroRunsMapOverlay.Refresh
        and WorldMapFrame and WorldMapFrame:IsShown() then
        RetroRunsMapOverlay:Refresh()
    end
end

AddPageTitle(pageMap, RR.L["Map"], RR.L["Markers & Boss Icons on the World Map"])

local function MapPoisEnabled()
    return RR:GetSetting("mapPois", true) ~= false
end

AddToggle(pageMap, RR.L["Map POIs:"], 0,
    MapPoisEnabled,
    function(value)
        RR:SetSetting("mapPois", value)
        RepaintMapOverlay()
    end,
    { hintTitle = RR.L["Map POIs"],
      hint = RR.L["Shows rares, vendors, treasure and other points of interest on the map inside an instance. The route still shows when this is |cffffffffoff|r."] })

-- Stored as SHOW, asked as HIDE, as the world-map menu asks it, so
-- nobody's saved value has to migrate. Locked while POIs are off.
AddToggle(pageMap, RR.L["Hide fully collected POIs:"], SUB_INDENT,
    function() return RR:GetSetting("showCollectedRares", true) == false end,
    function(value)
        RR:SetSetting("showCollectedRares", not value)
        RepaintMapOverlay()
    end,
    { isOperable = MapPoisEnabled, flushChoices = true })

AddToggle(pageMap, RR.L["Enhanced Boss Icons:"], 0,
    function() return RR:GetSetting("enhancedBossIcons", true) ~= false end,
    function(value) RR:SetSetting("enhancedBossIcons", value) end,
    { hintTitle = RR.L["Enhanced Boss Icons"],
      hint = RR.L["When hovering a boss icon, you will see the collection status for each item the boss drops"] })

-- Route colors: a swatch per color. A click opens the game's color picker,
-- and Cancel puts the saved color back.
local routeColorSwatches = {}
local routePreview, routePresetDropdown

local function RepaintRouteColors()
    for _, swatch in ipairs(routeColorSwatches) do swatch:RR_Refresh() end
    if routePresetDropdown then routePresetDropdown.RR_Refresh() end
    if routePreview then routePreview:Refresh() end
    RepaintMapOverlay()
end

-- Route color presets: a line color and an arrow color each. RetroRuns is
-- the brand pair, saved as no pick at all.
local function Hex(hex)
    return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255,
             tonumber(hex:sub(5, 6), 16) / 255 }
end

local ROUTE_PRESETS = {
    { value = "retroruns", text = RR.L["RetroRuns (Default)"], line = COLOR_PINK, arrow = COLOR_CYAN,
      brand = true },
    { value = "matrix",   text = RR.L["Matrix"], line = { 0.00, 0.75, 0.25 }, arrow = { 0.00, 0.00, 0.00 } },
    { value = "horde",    text = FACTION_HORDE or "Horde",
      line = { 0.80, 0.08, 0.08 }, arrow = { 1.00, 0.78, 0.10 } },
    { value = "alliance", text = FACTION_ALLIANCE or "Alliance",
      line = { 0.12, 0.35, 0.90 }, arrow = { 1.00, 0.78, 0.10 } },
    { value = "fel",      text = RR.L["Fel"],   line = { 0.40, 0.85, 0.05 }, arrow = { 0.45, 0.15, 0.75 } },
    { value = "frost",    text = RR.L["Frost"], line = { 0.20, 0.55, 0.95 }, arrow = { 0.60, 0.92, 1.00 } },
    { value = "ember",    text = RR.L["Ember"], line = { 1.00, 0.40, 0.05 }, arrow = { 1.00, 0.88, 0.25 } },
    { value = "void",     text = RR.L["Void"],  line = { 0.50, 0.15, 0.85 }, arrow = { 1.00, 0.35, 0.80 } },
    { value = "portal",   text = RR.L["Portal"],        line = Hex("008CFF"), arrow = Hex("FF7900") },
    { value = "emerald",  text = RR.L["Emerald Dream"], line = Hex("00BFA5"), arrow = Hex("D4FF00") },
    { value = "bloodmoon", text = RR.L["Blood Moon"],   line = Hex("DC143C"), arrow = Hex("F8FAFC") },
    { value = "lightforged", text = RR.L["Lightforged"], line = Hex("FFB800"), arrow = Hex("FFF4CF") },
    { value = "darkiron", text = RR.L["Dark Iron"],     line = Hex("383E49"), arrow = Hex("FF9D00") },
}

local function SameColor(first, second)
    for channel = 1, 3 do
        if math.abs(first[channel] - second[channel]) > 0.002 then return false end
    end
    return true
end

-- The preset the saved colors match, or "custom". Before the map overlay
-- loads there are no colors to read yet.
local function CurrentRoutePreset()
    if not RR.GetRouteColor then return nil end
    local line = RR:GetRouteColor("routeLineColor")
    local arrow = RR:GetRouteColor("routeArrowColor")
    for _, preset in ipairs(ROUTE_PRESETS) do
        if SameColor(line, preset.line) and SameColor(arrow, preset.arrow) then
            return preset.value
        end
    end
    return "custom"
end

local function ApplyRoutePreset(value)
    for _, preset in ipairs(ROUTE_PRESETS) do
        if preset.value == value then
            if preset.brand then
                RR:SetSetting("routeLineColor", nil)
                RR:SetSetting("routeArrowColor", nil)
            else
                RR:SetSetting("routeLineColor", { preset.line[1], preset.line[2], preset.line[3] })
                RR:SetSetting("routeArrowColor", { preset.arrow[1], preset.arrow[2], preset.arrow[3] })
            end
            RepaintRouteColors()
            return
        end
    end
end

-- The picker opens above the settings window and goes back to its own
-- layer when it closes.
local pickerStrata
local function OpenRouteColorPicker(key, swatch)
    if not (ColorPickerFrame and ColorPickerFrame.SetupColorPickerAndShow) then return end
    local before = RR:GetSetting(key)
    local start = RR:GetRouteColor(key)
    ColorPickerFrame:SetupColorPickerAndShow({
        r = start[1], g = start[2], b = start[3],
        hasOpacity = false,
        swatchFunc = function()
            local r, g, b = ColorPickerFrame:GetColorRGB()
            RR:SetSetting(key, { r, g, b })
            RepaintRouteColors()
        end,
        -- A press on this color's own swatch closes the picker and keeps the
        -- pick; a press anywhere else, Escape or Cancel puts it back.
        cancelFunc = function()
            if swatch:IsMouseOver() and IsMouseButtonDown() then
                swatch.pickerClosedAt = GetTime()
                return
            end
            RR:SetSetting(key, before)
            RepaintRouteColors()
        end,
    })
    if not pickerStrata then
        pickerStrata = ColorPickerFrame:GetFrameStrata()
        ColorPickerFrame:HookScript("OnHide", function(picker)
            if pickerStrata then
                picker:SetFrameStrata(pickerStrata)
                pickerStrata = nil
            end
        end)
    end
    ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG")
end

local function AddRouteColorRow(page, label, key)
    local rowY = pageCursor[page]
    local lbl = NewText(page, SEG_FONT_SIZE, COLOR_LABEL, label)
    lbl:SetPoint("TOPLEFT", 0, rowY)
    lbl:SetJustifyH("LEFT")

    local swatch = CreateFrame("Button", nil, page)
    swatch:SetSize(44, 16)
    local edge = swatch:CreateTexture(nil, "BACKGROUND")
    edge:SetAllPoints()
    edge:SetColorTexture(COLOR_DIM[1], COLOR_DIM[2], COLOR_DIM[3], 1)
    local color = swatch:CreateTexture(nil, "ARTWORK")
    color:SetPoint("TOPLEFT", 2, -2)
    color:SetPoint("BOTTOMRIGHT", -2, 2)
    AddToValueColumn(page, swatch, rowY - 1, 0, lbl:GetStringWidth() + 12)

    -- The press that closed the picker does not open it again.
    swatch:SetScript("OnMouseDown", function(self) self.pressedAt = GetTime() end)
    swatch:SetScript("OnClick", function(self)
        if self.pickerClosedAt and self.pickerClosedAt == self.pressedAt then
            self.pickerClosedAt = nil
            return
        end
        OpenRouteColorPicker(key, self)
    end)
    swatch:SetScript("OnEnter", function()
        edge:SetColorTexture(COLOR_CYAN[1], COLOR_CYAN[2], COLOR_CYAN[3], 1)
    end)
    swatch:SetScript("OnLeave", function()
        edge:SetColorTexture(COLOR_DIM[1], COLOR_DIM[2], COLOR_DIM[3], 1)
    end)
    AddRowHint(page, lbl, { swatch }, RR.L["Route Colors"],
        RR.L["Click to pick a color. Reset Here brings back the RetroRuns colors."])

    function swatch:RR_Refresh()
        local current = RR:GetRouteColor(key)
        color:SetColorTexture(current[1], current[2], current[3], 1)
    end
    controls[#controls + 1] = swatch
    routeColorSwatches[#routeColorSwatches + 1] = swatch
    pageCursor[page] = pageCursor[page] - (CHECK_H + 4)
end

AddGemDivider(pageMap)
pageCursor[pageMap] = pageCursor[pageMap] - 14

do
    -- "Custom" names a pair no preset matches; it is never picked.
    local options = {}
    for _, preset in ipairs(ROUTE_PRESETS) do
        options[#options + 1] = { text = preset.text, value = preset.value }
    end
    options[#options + 1] = { text = RR.L["Custom"], value = "custom",
        disabled = function() return true end }
    routePresetDropdown = AddDropdown(pageMap, RR.L["Route Color Preset:"], options,
        CurrentRoutePreset, ApplyRoutePreset)
end

AddRouteColorRow(pageMap, RR.L["Route Line Color:"], "routeLineColor")
AddRouteColorRow(pageMap, RR.L["Route Arrow Color:"], "routeArrowColor")

AddToggle(pageMap, RR.L["Animated Map Lines:"], 0,
    function() return RR:GetSetting("routeComet", true) ~= false end,
    function(value)
        RR:SetSetting("routeComet", value)
        RepaintRouteColors()
    end,
    { hintTitle = RR.L["Animated Map Lines"],
      hint = RR.L["A pulse runs along the route's arrows in the direction of travel. When disabled, the arrows remain static."] })

-- The sample route is drawn by the map overlay, which loads after this file.
local routePreviewHost = CreateFrame("Frame", nil, pageMap)
routePreviewHost:SetPoint("TOPLEFT", 0, pageCursor[pageMap])
routePreviewHost:SetSize(CONTENT_W - 8, 64)
routePreviewHost:SetScript("OnShow", function(host)
    if not routePreview and UI.BuildRoutePreview then
        routePreview = UI.BuildRoutePreview(host)
    end
    if routePreview then routePreview:Refresh() end
end)
pageCursor[pageMap] = pageCursor[pageMap] - (64 + ROW_GAP)

-- Radar: finding the way inside instances.
AddPageTitle(pageLocator, RR.L["Radar"],
    RR.L["Location Tracking Inside Instances"] .. " |cffff8c33" .. RR.L["(Experimental)"] .. "|r")

local radarStatusArrow, radarStatusValue
do
    NewText(pageLocator, SEG_FONT_SIZE, COLOR_LABEL, RR.L["Active Status:"])
        :SetPoint("TOPLEFT", 0, pageCursor[pageLocator])
    radarStatusArrow = pageLocator:CreateTexture(nil, "ARTWORK")
    radarStatusArrow:SetSize(12, 12)
    radarStatusArrow:SetTexture(ARROW_TEX)
    AddToValueColumn(pageLocator, radarStatusArrow, pageCursor[pageLocator] - 2, 0, 0)
    radarStatusValue = NewText(pageLocator, STATUS_FONT_SIZE)
    radarStatusValue:SetPoint("LEFT", radarStatusArrow, "RIGHT", 5, 0)
    pageCursor[pageLocator] = pageCursor[pageLocator] - (CHECK_H + 4)
end

local function RadarEnabled()
    return RR:GetSetting("radarEnabled", true) ~= false
end

-- Both features and both samples follow the Radar's own switch.
local function RefreshRadar()
    RR:RefreshMinimapRoute()
    RR:RefreshRouteDial()
    if UI.RefreshLocatorSamples then UI.RefreshLocatorSamples() end
end

AddButtonPair(pageLocator, RR.L["Radar:"], 0, RR.L["Enable"], RR.L["Disable"],
    RadarEnabled,
    function(value)
        RR:SetSetting("radarEnabled", value and true or false)
        RefreshRadar()
    end,
    { hintTitle = RR.L["Radar"],
      hint = RR.L["Location tracking inside instances: guidance on the minimap, and a dial that points the way."] })

local function MinimapRouteEnabled()
    return RadarEnabled() and RR:GetSetting("minimapRoute", true) == true
end

AddToggle(pageLocator, RR.L["Minimap Route:"], SUB_INDENT,
    function() return RR:GetSetting("minimapRoute", true) == true end,
    function(value)
        RR:SetSetting("minimapRoute", value)
        RR:RefreshMinimapRoute()
        if UI.RefreshLocatorSamples then UI.RefreshLocatorSamples() end
    end,
    { isOperable = RadarEnabled, flushChoices = true,
      hintTitle = RR.L["Minimap Route"],
      hint = RR.L["Draws the route on your minimap inside instances, so you can follow it without opening the map. Needs |cffffffffRotate Minimap|r turned |cffffffffoff|r."] })

AddToggle(pageLocator, RR.L["Animated Lines:"], SUB_INDENT * 2,
    function() return RR:GetSetting("minimapRouteComet", true) ~= false end,
    function(value)
        RR:SetSetting("minimapRouteComet", value)
        if UI.RefreshLocatorSamples then UI.RefreshLocatorSamples() end
    end,
    { isOperable = MinimapRouteEnabled, flushChoices = true,
      hintTitle = RR.L["Animated Lines"],
      hint = RR.L["A pulse runs along the route's arrows in the direction of travel. When disabled, the arrows remain static."] })

local function RouteDialEnabled()
    return RadarEnabled() and RR:GetSetting("routeDial", true) == true
end

AddToggle(pageLocator, RR.L["Radar Dial:"], SUB_INDENT,
    function() return RR:GetSetting("routeDial", true) == true end,
    function(value)
        RR:SetSetting("routeDial", value)
        RR:RefreshRouteDial()
        if UI.RefreshLocatorSamples then UI.RefreshLocatorSamples() end
    end,
    { isOperable = RadarEnabled, flushChoices = true,
      hintTitle = RR.L["Radar Dial"],
      hint = RR.L["Shows a small compass inside instances. The middle arrow is you. Line it up with the outside pointer to point the way. Drag to move it."] })

AddToggle(pageLocator, RR.L["Show Distance:"], SUB_INDENT * 2,
    function() return RR:GetSetting("routeDialDistance", true) == true end,
    function(value)
        RR:SetSetting("routeDialDistance", value)
        RR:ApplyRouteDialLook()
        if UI.RefreshLocatorSamples then UI.RefreshLocatorSamples() end
    end,
    { isOperable = RouteDialEnabled, flushChoices = true,
      hintTitle = RR.L["Show Distance"],
      hint = RR.L["Tracks remaining distance on the current stretch of the route."] })

-- The samples are drawn by the dial's file, which loads after this one.
local locatorPreview
local function RefreshLocatorPreview()
    if locatorPreview then locatorPreview:Refresh() end
end

-- Same range as the corner grips on the dial itself.
AddSlider(pageLocator, RR.L["Dial Scale"],
    UI.ScaleGrips.MIN_SCALE * 100, UI.ScaleGrips.MAX_SCALE * 100, 5,
    function() return math.floor((RR:GetSetting("routeDialScale", 0.8) * 100) + 0.5) end,
    function(value)
        RR:SetSetting("routeDialScale", value / 100)
        RR:ApplyRouteDialLook()
        RefreshLocatorPreview()
    end,
    function(value) return string.format("%.2fx", value / 100) end, SUB_INDENT * 2)

AddSlider(pageLocator, RR.L["Background Opacity"], 0, 100, 5,
    function() return math.floor((RR:GetSetting("routeDialOpacity", 0.5) * 100) + 0.5) end,
    function(value)
        RR:SetSetting("routeDialOpacity", value / 100)
        RR:ApplyRouteDialLook()
        RefreshLocatorPreview()
    end,
    function(value) return string.format("%d%%", value) end, SUB_INDENT * 2)

-- The samples' strip runs from the rail's divider to the window's right edge,
-- so they center between the two.
local locatorPreviewHost = CreateFrame("Frame", nil, pageLocator)
locatorPreviewHost:SetPoint("TOPLEFT", NAV_W + 8 - CONTENT_X, pageCursor[pageLocator])
locatorPreviewHost:SetSize(PANEL_WIDTH - NAV_W - 8, 130)
UI.RefreshLocatorSamples = RefreshLocatorPreview
locatorPreviewHost:SetScript("OnShow", function(host)
    if not locatorPreview and UI.BuildLocatorPreview then
        locatorPreview = UI.BuildLocatorPreview(host)
    end
    RefreshLocatorPreview()
end)
pageCursor[pageLocator] = pageCursor[pageLocator] - (130 + ROW_GAP)

-- Picker: the same shape as the Toaster page, a read-only Status line, the
-- Enable | Disable pair, and indented sub-preferences.
AddPageTitle(pagePicker, RR.L["Pick your difficulty before you zone in."],
    RR.L["Difficulties, Lockouts & Missing Appearances at Every Entrance"])

local pickerStatusArrow, pickerStatusValue
do
    NewText(pagePicker, SEG_FONT_SIZE, COLOR_LABEL, RR.L["Active Status:"])
        :SetPoint("TOPLEFT", 0, pageCursor[pagePicker])
    pickerStatusArrow = pagePicker:CreateTexture(nil, "ARTWORK")
    pickerStatusArrow:SetSize(12, 12)
    pickerStatusArrow:SetTexture(ARROW_TEX)
    AddToValueColumn(pagePicker, pickerStatusArrow, pageCursor[pagePicker] - 2, 0, 0)
    pickerStatusValue = NewText(pagePicker, STATUS_FONT_SIZE)
    pickerStatusValue:SetPoint("LEFT", pickerStatusArrow, "RIGHT", 5, 0)
    pageCursor[pagePicker] = pageCursor[pagePicker] - (CHECK_H + 4)
end

local function PickerEnabled()
    return RR:GetSetting("pickerEnabled", true) ~= false
end

local function RefreshPickerBar()
    if UI.PickerBar then UI.PickerBar.Refresh() end
end

AddButtonPair(pagePicker, RR.L["Picker:"], 0, RR.L["Enable"], RR.L["Disable"],
    PickerEnabled,
    function(value)
        RR:SetSetting("pickerEnabled", value and true or false)
        if RR.PickerTick then RR:PickerTick() end
    end,
    { hintTitle = RR.L["Picker"],
      hint = RR.L["Shows an instance's difficulties when you walk up to its entrance, so you can switch before zoning in."] })

AddToggle(pagePicker, RR.L["Show Lockouts:"], SUB_INDENT,
    function() return RR:GetSetting("pickerShowLockouts", true) ~= false end,
    function(value)
        RR:SetSetting("pickerShowLockouts", value)
        RefreshPickerBar()
    end,
    { isOperable = PickerEnabled,
      hintTitle = RR.L["Show Lockouts"],
      hint = RR.L["Shows how many bosses you've defeated on each difficulty this week."] })

AddToggle(pagePicker, RR.L["Show Missing Appearances:"], SUB_INDENT,
    function() return RR:GetSetting("pickerShowMissing", true) ~= false end,
    function(value)
        RR:SetSetting("pickerShowMissing", value)
        RefreshPickerBar()
    end,
    { isOperable = PickerEnabled,
      hintTitle = RR.L["Show Missing Appearances"],
      hint = RR.L["Shows how many appearances each difficulty still has for you."] })

AddToggle(pagePicker, RR.L["Selection SFX:"], SUB_INDENT,
    function() return RR:GetSetting("pickerSound", true) ~= false end,
    function(value) RR:SetSetting("pickerSound", value) end,
    { isOperable = PickerEnabled,
      hintTitle = RR.L["Selection SFX"],
      hint = RR.L["Plays a short sound when you switch difficulty."] })

-- Instance Limit: the hourly count, then one numbered row per instance
-- entered in the last hour, oldest first, each with the minutes until it frees.
do
    local ROW_H, LIST_FONT_SIZE = 18, 13
    local NAME_X, NAME_W, PLAYER_X = 26, 230, 262

    pageCursor[pagePicker] = pageCursor[pagePicker] - 6
    AddGemDivider(pagePicker)
    pageCursor[pagePicker] = pageCursor[pagePicker] - 14

    local limitLabel = NewText(pagePicker, SEG_FONT_SIZE, COLOR_CYAN, RR.L["Instance Limit:"])
    limitLabel:SetPoint("TOPLEFT", 0, pageCursor[pagePicker])
    local countText = NewText(pagePicker, SEG_FONT_SIZE)
    AddToValueColumn(pagePicker, countText, pageCursor[pagePicker], 0,
        limitLabel:GetStringWidth() + 12)
    pageCursor[pagePicker] = pageCursor[pagePicker] - (CHECK_H + 2)

    local listTop = pageCursor[pagePicker]
    local emptyText = NewText(pagePicker, LIST_FONT_SIZE, COLOR_DIM,
        RR.L["No instances entered in the last hour."])
    emptyText:SetPoint("TOPLEFT", 0, listTop)

    local listRows = {}
    local function AcquireListRow(index)
        local row = listRows[index]
        if row then return row end
        local y = listTop - (index - 1) * ROW_H
        row = {}
        -- Sized to its own text, right edge fixed, so "10." lines up under "9.".
        row.number = NewText(pagePicker, LIST_FONT_SIZE, COLOR_DIM, ("%d."):format(index))
        row.number:SetPoint("TOPRIGHT", pagePicker, "TOPLEFT", NAME_X - 6, y)
        row.name = NewText(pagePicker, LIST_FONT_SIZE, COLOR_LABEL)
        row.name:SetPoint("TOPLEFT", NAME_X, y)
        row.name:SetWidth(NAME_W)
        row.name:SetJustifyH("LEFT")
        row.name:SetWordWrap(false)
        row.player = NewText(pagePicker, LIST_FONT_SIZE, COLOR_DIM)
        row.player:SetPoint("TOPLEFT", PLAYER_X, y)
        row.player:SetPoint("RIGHT", pagePicker, "TOPRIGHT", -60, 0)
        row.player:SetJustifyH("LEFT")
        row.player:SetWordWrap(false)
        row.time = NewText(pagePicker, LIST_FONT_SIZE, COLOR_DIM)
        row.time:SetPoint("TOPRIGHT", pagePicker, "TOPRIGHT", -8, y)
        row.time:SetJustifyH("RIGHT")
        listRows[index] = row
        return row
    end

    local function RefreshInstanceLimitList()
        if not pagePicker:IsVisible() then return end
        countText:SetText(UI.InstanceLimitValueText and UI.InstanceLimitValueText() or "")
        local entries = RR.GetInstanceUseEntries and RR:GetInstanceUseEntries() or {}
        local realmSuffix = "-" .. (GetRealmName() or "")
        local fits = math.max(1, math.floor((pagePicker:GetHeight() + listTop) / ROW_H))
        local shown = math.min(#entries, fits)
        emptyText:SetShown(#entries == 0)
        for index = 1, shown do
            local entry = entries[index]
            local row = AcquireListRow(index)
            local zoneName = entry.instanceID and GetRealZoneText(entry.instanceID)
            if not zoneName or zoneName == "" then
                zoneName = tostring(entry.instanceID or "?")
            end
            local difficultyName = entry.difficultyID and GetDifficultyInfo(entry.difficultyID)
            row.name:SetText(difficultyName and ("%s (%s)"):format(zoneName, difficultyName)
                or zoneName)
            local player = entry.player or ""
            if player:sub(-#realmSuffix) == realmSuffix then
                player = player:sub(1, -#realmSuffix - 1)
            end
            local classHex = UI.ClassHex and UI.ClassHex(entry.class)
            row.player:SetText(classHex and ("|c%s%s|r"):format(classHex, player) or player)
            row.time:SetText(("%dm"):format(math.ceil(entry.secondsLeft / 60)))
            row.number:Show(); row.name:Show(); row.player:Show(); row.time:Show()
        end
        for index = shown + 1, #listRows do
            local row = listRows[index]
            row.number:Hide(); row.name:Hide(); row.player:Hide(); row.time:Hide()
        end
    end
    UI.RefreshInstanceLimitList = RefreshInstanceLimitList
    pagePicker:HookScript("OnShow", RefreshInstanceLimitList)
end

-- ---- Picker Customize submenu page ---------------------------------------
-- Indented under Picker in the nav rail, built like the Toaster's: the lock,
-- scale, and a live preview with Reset Position across from its label.
do
    AddPageTitle(pagePickerCustomize, RR.L["Customize Picker"], RR.L["Size, Position & Preview"])

    -- Off shows the bar (a sample away from an entrance) so it can be dragged.
    AddToggle(pagePickerCustomize, RR.L["Lock Position:"], 0,
        function() return RR:GetSetting("pickerLocked", true) end,
        function(locked)
            RR:SetSetting("pickerLocked", locked)
            if not UI.PickerBar then return end
            if locked then UI.PickerBar.Lock() else UI.PickerBar.Unlock() end
        end,
        { hintTitle = RR.L["Lock Position"],
          hint = RR.L["Turn |cffffffffOFF|r to drag the Picker around, and back |cffffffffON|r to lock it"] })

    AddSlider(pagePickerCustomize, RR.L["Picker Scale"], 50, 150, 5,
        function() return math.floor((RR:GetSetting("pickerScale", 1.0) * 100) + 0.5) end,
        function(value)
            RR:SetSetting("pickerScale", value / 100)
            if UI.PickerBar then UI.PickerBar.Refresh() end
        end,
        function(value) return value .. "%" end)

    -- The preview hangs from an unscaled holder under its label, so it grows
    -- down and right at any scale and its spot never moves.
    pageCursor[pagePickerCustomize] = pageCursor[pagePickerCustomize] - 10
    local previewLabel = NewText(pagePickerCustomize, CONTROL_FONT_SIZE, COLOR_LABEL,
        RR.L["Live Preview:"])
    previewLabel:SetPoint("TOPLEFT", 0, pageCursor[pagePickerCustomize])

    local resetPosBtn = MakeTextButton(RR.L["Reset Position"], 0, 0, 140, function()
        if UI.PickerBar then UI.PickerBar.ResetPosition() end
    end)
    resetPosBtn:SetParent(pagePickerCustomize)
    resetPosBtn:ClearAllPoints()
    resetPosBtn:SetPoint("BOTTOMRIGHT", previewLabel, "BOTTOMLEFT", CONTENT_W - 8, -3)
    pageCursor[pagePickerCustomize] = pageCursor[pagePickerCustomize] - (CONTROL_FONT_SIZE + 8)
    local previewHolder = CreateFrame("Frame", nil, pagePickerCustomize)
    previewHolder:SetSize(1, 1)
    previewHolder:SetPoint("TOPLEFT", 0, pageCursor[pagePickerCustomize])

    -- Built on first show, repainted on every visit.
    local preview
    pagePickerCustomize:HookScript("OnShow", function()
        if not preview and UI.PickerBar and UI.PickerBar.BuildPreview then
            preview = UI.PickerBar.BuildPreview(pagePickerCustomize)
            preview.maxWidth = CONTENT_W
            preview.frame:SetPoint("TOPLEFT", previewHolder, "TOPLEFT", 0, 0)
        end
        if preview then preview:Refresh() end
    end)
end

-- ---- Left nav tab rail ---------------------------------------------------

local tabs = {}
local selectedIndex = 1

local RefreshSampleToastFontsRef   -- forward declaration; assigned below

local function SelectTab(index)
    selectedIndex = index
    if PageIsNew(pages[index]) then
        local seen = RR:GetSetting("settingsPagesSeen", nil)
        if type(seen) ~= "table" then seen = {} end
        seen[NEW_PAGES[pages[index]]] = true
        RR:SetSetting("settingsPagesSeen", seen)
        UI.RefreshSettingsMarker()
    end
    -- Re-font the sample toasts on every tab selection. This runs on every
    -- settings open (programmatic and click paths both route through here),
    -- at a time when the world is up and font application is reliable --
    -- unlike the panel's OnShow, whose first-display firing on a Settings
    -- canvas is not certain, and unlike login-time attempts, which can
    -- silently not apply on a cold client start (worst after a client
    -- locale switch).
    if RefreshSampleToastFontsRef then RefreshSampleToastFontsRef() end
    for i, tab in ipairs(tabs) do
        local isSel = (i == index)
        pages[i]:SetShown(isSel)
        if isSel then
            tab.label:SetTextColor(unpack(COLOR_CYAN))
            tab.selMark:Show()
        else
            tab.label:SetTextColor(unpack(COLOR_LABEL))
            tab.selMark:Hide()
        end
    end
    -- The Toaster disclaimer + [!] glyph live in the panel footer (not on a
    -- page), so toggle them with the Toaster tab here.
    if panel.RR_UpdateDisclaimerVisibility then
        panel.RR_UpdateDisclaimerVisibility()
    end
    if panel.RR_UpdateResetHere then panel.RR_UpdateResetHere() end
end

local function MakeTab(index, text, page, withStatusDot, indented, yOffset)
    local tab = CreateFrame("Button", nil, panel)
    tab:SetSize(NAV_W - 16, TAB_H)
    -- yOffset nudges a tab off its even-spacing slot (positive = up). Used to
    -- pull the indented submenu tighter under its parent than the normal gap.
    tab:SetPoint("TOPLEFT", 16, NAV_TOP - (index - 1) * (TAB_H + TAB_GAP) + (yOffset or 0))

    local label = NewText(tab, 13, COLOR_LABEL, text)
    -- Submenu entries are indented so they read as a child of the tab above.
    label:SetPoint("LEFT", indented and 22 or 8, 0)
    tab.label = label

    if NEW_PAGES[page] then
        tab.newTag = NewText(tab, 10, COLOR_PINK, "NEW")
        tab.newTag:SetPoint("RIGHT", withStatusDot and -22 or -8, 0)
    end

    -- Selected marker: a small cyan bar on the left edge of the active tab.
    local selMark = tab:CreateTexture(nil, "ARTWORK")
    selMark:SetColorTexture(unpack(COLOR_CYAN))
    selMark:SetSize(3, TAB_H - 8)
    selMark:SetPoint("LEFT", 0, 0)
    selMark:Hide()
    tab.selMark = selMark

    -- Optional at-a-glance status dot at the tab's right edge (tinted by the
    -- owning tab's refresh logic). Used by the Toaster tab so the live
    -- state reads without opening the tab.
    if withStatusDot then
        local dot = tab:CreateTexture(nil, "ARTWORK")
        dot:SetTexture("Interface\\AddOns\\RetroRuns\\Media\\Icons\\StatusDot")
        dot:SetSize(9, 9)
        dot:SetPoint("RIGHT", -8, 0)
        tab.statusDot = dot
    end

    local hover = tab:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.08)

    tab:SetScript("OnClick", function() SelectTab(index) end)
    tabs[index] = tab
    return tab
end

MakeTab(1, RR.L["General"],     pageGeneral)
MakeTab(2, RR.L["Appearance"],  pageAppearance)
local toasterTab = MakeTab(3, RR.L["Toaster"], pageToaster, true)
-- Customize is indented and pulled up tight under Toaster (smaller gap than
-- the even slot). Help follows, shifted up by the same amount so the gap
-- below Customize reads as a normal tab gap rather than a double gap.
MakeTab(4, RR.L["Customize"],   pageCustomize, false, true, 10)
local pickerTab = MakeTab(5, RR.L["Picker"], pagePicker, true, false, 10)
MakeTab(6, RR.L["Customize"],   pagePickerCustomize, false, true, 20)
MakeTab(7, RR.L["Map"],         pageMap,       false, false, 20)
local radarTab = MakeTab(8, RR.L["Radar"], pageLocator, true, false, 20)
MakeTab(9, RR.L["What's New"],  pageWhatsNew,  false, false, 20)
MakeTab(10, RR.L["Help"],       pageHelp,      false, false, 20)

-- Shows the tag on each unopened new page's tab, and a breathing [!] on the
-- main panel's settings button while any is left.
local settingsAlert
function UI.RefreshSettingsMarker()
    local anyNew = false
    for index, tab in ipairs(tabs) do
        if tab.newTag then
            local isNew = PageIsNew(pages[index])
            tab.newTag:SetShown(isNew)
            anyNew = anyNew or isNew
        end
    end
    local button = RetroRunsUI and RetroRunsUI.settingsBtn
    if not button then return end
    if not settingsAlert then
        -- On a frame of its own, so it draws over the button's icon.
        local holder = CreateFrame("Frame", nil, button)
        holder:SetAllPoints(button)
        holder:SetFrameLevel(button:GetFrameLevel() + 2)
        settingsAlert = NewText(holder, 12, { 1, 1, 0 }, "[!]")
        settingsAlert:SetPoint("CENTER", button, "TOPRIGHT", -3, -3)
    end
    settingsAlert:SetShown(anyNew)
    UI.SetBreathing(settingsAlert, anyNew, 0.7)
end
UI.RefreshSettingsMarker()

-- The saved settings arrive after this file has run.
local markerEvents = CreateFrame("Frame")
markerEvents:RegisterEvent("PLAYER_LOGIN")
markerEvents:SetScript("OnEvent", function() UI.RefreshSettingsMarker() end)

-- ---- Footer: reset + feedback icons --------------------------------------
-- The Toaster and Picker on/off switches are not here: no reset turns a
-- feature on or off.
local RESET_DEFAULTS = {
    fontSize = 12, windowScale = 1.0, panelOpacity = 1.0,
    tmogScale = 1.0, skipsScale = 1.0, achievementsScale = 1.0,
    bodyFontStyle = "standard", launchMode = "minimized", bossOrderMode = "rr",
    tmogDefaultClassFilter = "mine", showMinimap = true, collectedSkipMode = "on",
    toasterLootSummary = true, toasterReputationSummary = true,
    toasterScale = 1.0, toasterLocked = true, toasterAnchor = nil,
    toasterDuration = 5.0, toasterStayUntilClick = false,
    toasterHideBossBanner = true, toasterSound = true,
    mapPois = true, showCollectedRares = true, enhancedBossIcons = true, routeComet = true,
    minimapRoute = true, minimapRouteComet = true, routeDial = true, routeDialAnchor = nil,
    routeDialScale = 0.8, routeDialOpacity = 0.5, routeDialDistance = true,
    pickerShowLockouts = true, pickerShowMissing = true, pickerSound = true,
    pickerScale = 1.0, pickerLocked = true, pickerAnchor = nil,
}

-- The settings each page owns, for Reset Here. Reset All takes them all.
local PAGE_RESET_KEYS = {
    [pageGeneral]    = { "launchMode", "bossOrderMode", "tmogDefaultClassFilter", "showMinimap",
                         "collectedSkipMode" },
    [pageAppearance] = { "fontSize", "windowScale", "panelOpacity", "bodyFontStyle",
                         "tmogScale", "skipsScale", "achievementsScale" },
    [pageToaster]    = { "toasterLootSummary", "toasterReputationSummary",
                         "toasterHideBossBanner", "toasterSound" },
    [pageCustomize]  = { "toasterScale", "toasterDuration", "toasterStayUntilClick",
                         "toasterLocked", "toasterAnchor" },
    [pageMap]        = { "mapPois", "showCollectedRares", "enhancedBossIcons",
                         "routeLineColor", "routeArrowColor", "routeComet" },
    [pageLocator]    = { "minimapRoute", "minimapRouteComet", "routeDial", "routeDialAnchor", "routeDialScale",
                         "routeDialOpacity", "routeDialDistance" },
    [pagePicker]     = { "pickerShowLockouts", "pickerShowMissing", "pickerSound" },
    [pagePickerCustomize] = { "pickerScale", "pickerLocked", "pickerAnchor" },
}

-- Reconcile the Toaster tab: the read-only Status word reflects live truth,
-- and every button pair, on any page, reflects its stored preference.
RefreshToasterControls = function()
    local appliesHere = RR:ToasterAppliesHere()
    local enabled     = RR:GetSetting("toasterEnabled", false) ~= false

    -- Resolve the live state once: color + (for the in-panel arrow) direction
    -- and label. Both the in-panel Active Status row and the at-a-glance tab dot
    -- use the same color so they never disagree.
    local stateColor, arrowUp, labelText
    if not enabled then
        stateColor, arrowUp, labelText = COLOR_RED,   false, RR.L["MANUALLY DISABLED"]
    elseif appliesHere then
        stateColor, arrowUp, labelText = COLOR_GREEN,  true, RR.L["ACTIVE"]
    elseif RR:IsTimewalkingRun() then
        stateColor, arrowUp, labelText = COLOR_AMBER, false, RR.L["Disabled in Timewalking"]
    elseif RR:IsHolidayQueueRun() then
        stateColor, arrowUp, labelText = COLOR_AMBER, false, RR.L["Disabled in Holiday Events"]
    else
        stateColor, arrowUp, labelText = COLOR_AMBER, false, RR.L["Travel to a Supported Instance"]
    end

    if statusValue then
        statusArrow:SetRotation(arrowUp and math.pi or 0)   -- asset points down
        statusArrow:SetVertexColor(unpack(stateColor))
        statusArrow:Show()
        statusValue:SetText(labelText)
        statusValue:SetTextColor(unpack(stateColor))
    end

    -- At-a-glance dot on the Toaster tab (visible without opening the tab).
    if toasterTab and toasterTab.statusDot then
        toasterTab.statusDot:SetVertexColor(unpack(stateColor))
    end

    -- Picker has no instance to wait for: it is active whenever enabled.
    local pickerOn = RR:GetSetting("pickerEnabled", true) ~= false
    local pickerColor = pickerOn and COLOR_GREEN or COLOR_RED
    if pickerStatusValue then
        pickerStatusArrow:SetRotation(pickerOn and math.pi or 0)
        pickerStatusArrow:SetVertexColor(unpack(pickerColor))
        pickerStatusValue:SetText(pickerOn and RR.L["ACTIVE"] or RR.L["MANUALLY DISABLED"])
        pickerStatusValue:SetTextColor(unpack(pickerColor))
    end
    if pickerTab and pickerTab.statusDot then
        pickerTab.statusDot:SetVertexColor(unpack(pickerColor))
    end

    -- Radar: on, off by hand, or on with the game not answering it.
    local radarState = RR.RadarStatus and RR:RadarStatus() or "on"
    local radarColor = (radarState == "on" and COLOR_GREEN)
        or (radarState == "off" and COLOR_RED) or COLOR_AMBER
    if radarStatusValue then
        radarStatusArrow:SetRotation(radarState == "on" and math.pi or 0)
        radarStatusArrow:SetVertexColor(unpack(radarColor))
        radarStatusValue:SetText((radarState == "on" and RR.L["ACTIVE"])
            or (radarState == "off" and RR.L["MANUALLY DISABLED"]) or RR.L["ACTIVE but Unavailable"])
        radarStatusValue:SetTextColor(unpack(radarColor))
    end
    if radarTab and radarTab.statusDot then
        radarTab.statusDot:SetVertexColor(unpack(radarColor))
    end

    for _, row in ipairs(pairRows) do row.Refresh() end
end

local function RefreshAllControls()
    for _, c in ipairs(controls) do
        if c.RR_Refresh then c:RR_Refresh() end
    end
    RefreshToasterControls()
end

-- Restores the given settings and re-applies only what they drive.
local function ResetKeys(keys)
    local reset = {}
    for _, key in ipairs(keys) do
        RR:SetSetting(key, RESET_DEFAULTS[key])
        reset[key] = true
    end

    -- The panel keeps its top-left corner through a scale reset.
    if reset.windowScale then UI.ScaleGrips.SetMainScale(RESET_DEFAULTS.windowScale) end
    ApplyPanel()
    if UI.Update then UI.Update() end
    if reset.showMinimap and RR.minimapButton then
        if RESET_DEFAULTS.showMinimap then RR.minimapButton:Show() else RR.minimapButton:Hide() end
    end
    if reset.tmogDefaultClassFilter and UI.RefreshTmogWindowIfShown then
        UI.RefreshTmogWindowIfShown()
    end
    if reset.minimapRoute then RR:RefreshMinimapRoute() end
    if reset.routeDial then
        RR:ApplyRouteDialLook()
        RR:RefreshRouteDial()
        if UI.RefreshLocatorSamples then UI.RefreshLocatorSamples() end
    end
    if reset.toasterScale then
        if RR._toasterMock then RR._toasterMock:SetToastScale(RESET_DEFAULTS.toasterScale) end
        if RR.ApplyToasterScale then RR:ApplyToasterScale() end
    end
    -- Position lock: clear any custom anchor and re-lock (hides the overlay).
    if reset.toasterAnchor and RR.ResetToasterAnchor then RR:ResetToasterAnchor() end
    if reset.toasterLocked and RR.LockToasterAnchor then RR:LockToasterAnchor() end
    if UI.PickerBar then
        if reset.pickerLocked then UI.PickerBar.Lock() end
        UI.PickerBar.Refresh()
    end
    if reset.routeLineColor or reset.routeArrowColor or reset.routeComet then
        RepaintRouteColors()
    end
    RefreshAllControls()
end

local function ResetAll()
    local keys = {}
    for _, pageKeys in pairs(PAGE_RESET_KEYS) do
        for _, key in ipairs(pageKeys) do keys[#keys + 1] = key end
    end
    ResetKeys(keys)
    -- The main panel back to its default spot, after the scale reset.
    RR:SetSetting("panelX", 0)
    RR:SetSetting("panelY", 0)
    RR:SetSetting("panelAnchorSet", false)
    if RR.RestorePanelPosition then RR:RestorePanelPosition("reset-all") end
    UI.ForgetWindowSpots()
    ApplyPanel()
end

local function ResetHere()
    local keys = PAGE_RESET_KEYS[pages[selectedIndex]]
    if keys then ResetKeys(keys) end
end

StaticPopupDialogs["RETRORUNS_RESET_ALL"] = {
    text = RR.L["Reset all RetroRuns settings?"],
    button1 = YES,
    button2 = NO,
    OnAccept = ResetAll,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

-- Both resets sit in the title row, right-aligned, sharing the band with the
-- RETRO RUNS wordmark.
local resetAllButton = MakeTextButton(RR.L["Reset All"], 24, 16, 110, function()
    StaticPopup_Show("RETRORUNS_RESET_ALL")
end)
resetAllButton:ClearAllPoints()
resetAllButton:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -24, -20)

local resetHereButton = MakeTextButton(RR.L["Reset Here"], 24, 16, 110, ResetHere)
resetHereButton:ClearAllPoints()
resetHereButton:SetPoint("RIGHT", resetAllButton, "LEFT", -8, 0)

-- Grayed on a tab with nothing to reset (What's New, Help).
panel.RR_UpdateResetHere = function()
    resetHereButton:SetEnabled(PAGE_RESET_KEYS[pages[selectedIndex]] ~= nil)
end
panel.RR_UpdateResetHere()

local columnX = AlignValueColumns()

-- A status can be a whole sentence ("Travel to a Supported Instance"), so it
-- wraps inside the page, past the arrow and its gap.
for page, statusText in pairs({ [pageToaster] = statusValue, [pagePicker] = pickerStatusValue }) do
    statusText:SetWidth(CONTENT_W - 8 - columnX[page] - 17)
    statusText:SetJustifyH("LEFT")
end

-- The sample toasts (Toaster page stack, Customize page mockup) baked their
-- typeface in at file-load time, before SavedVariables existed and while
-- client font loading can transiently fail. Re-resolve from the live setting
-- once the world is up.
local function RefreshSampleToastFonts()
    if RR._toasterPreviewGroup and RR._toasterPreviewGroup.RefreshFonts then
        RR._toasterPreviewGroup:RefreshFonts()
    end
    if RR._toasterMock and RR._toasterMock.RefreshFonts then
        RR._toasterMock:RefreshFonts()
    end
end
RefreshSampleToastFontsRef = RefreshSampleToastFonts

-- For changes made outside the window, such as a corner drag on the panel.
function UI.RefreshSettingsControls()
    if panel:IsShown() then RefreshAllControls() end
end

panel:SetScript("OnShow", function()
    RefreshAllControls()
    SelectTab(selectedIndex)
    -- Covers font-file loads that resolve after login and any path where the
    -- login-time refresh could not take.
    RefreshSampleToastFonts()
end)

-- The samples must render correctly the FIRST time the panel is displayed.
-- Measured ground truth (koKR/zhTW cold starts): during the login window,
-- SetFont on a font FILE can silently not apply -- pcall reports success
-- while the string keeps its prior face -- so no error-based fallback and
-- no fixed number of blind retries can guarantee the swap. The samples are
-- therefore built on a font OBJECT floor (see Toaster.lua's
-- ApplyToastFonts), which cannot no-op, making first paint legible in
-- every language; this loop then keeps re-attempting the sized body font
-- until GetFont on the live frame confirms it landed, so the intended face
-- and size arrive as soon as the client accepts them.
local function SampleToastFontsApplied()
    local mock = RR._toasterMock
    if not (mock and mock.toast and mock.toast.header) then return true end
    -- The samples follow the body font, as live toasts do.
    local wantFont = RR:GetBodyFont()
    if not wantFont then return true end
    local heldFont = mock.toast.header:GetFont()
    return heldFont ~= nil and heldFont:lower() == wantFont:lower()
end

-- Bounded backoff so a client that can never load the file (bad install)
-- does not retry forever; the SafeSetFont floor still renders in that case.
local sampleFontRetriesLeft = 8
local function RefreshSampleToastFontsUntilApplied()
    RefreshSampleToastFonts()
    if SampleToastFontsApplied() then return end
    if sampleFontRetriesLeft <= 0 then return end
    sampleFontRetriesLeft = sampleFontRetriesLeft - 1
    C_Timer.After(1, RefreshSampleToastFontsUntilApplied)
end

local sampleFontEventFrame = CreateFrame("Frame")
sampleFontEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
sampleFontEventFrame:SetScript("OnEvent", RefreshSampleToastFontsUntilApplied)

-- Public hook: re-evaluate the Toaster control state. Called from the
-- lifecycle reconcile so that if settings is open when the player enters or
-- leaves a supported raid, the master checkbox enables/grays in step. Cheap
-- and safe to call when the panel is hidden.
function UI.RefreshSettingsToasterState()
    if panel:IsShown() then
        RefreshToasterControls()
    end
end

SelectTab(1)

-- ---- Register ------------------------------------------------------------
local category = Settings.RegisterCanvasLayoutCategory(panel, "RetroRuns")
Settings.RegisterAddOnCategory(category)

function UI.OpenSettings()
    if Settings.OpenToCategory then
        Settings.OpenToCategory(category:GetID())
    end
    -- Always land on the first (General) tab. Without this, the panel reopens
    -- to whatever sub-tab was last selected -- so after using the Toaster
    -- shortcut once, the plain settings button would keep reopening on Toaster.
    SelectTab(1)
end

-- Open settings straight to the Toaster tab. Used by the main panel's
-- footer status, which is clickable as a shortcut to the Toaster controls.
function UI.OpenSettingsToToaster()
    UI.OpenSettings()
    SelectTab(3)
end

-- Open settings straight to the Picker tab. Used by the main panel's
-- footer instance limit.
function UI.OpenSettingsToPicker()
    UI.OpenSettings()
    SelectTab(5)
end

-- Open settings straight to the What's New tab. Used by the main panel's
-- footer "What's New?" link (replaces the old standalone popup window).
function UI.OpenSettingsToWhatsNew()
    UI.OpenSettings()
    SelectTab(9)
end
