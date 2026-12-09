local ADDON_NAME, ADDON = ...

-- For debugging purpose. When users post errors, this should get included in the dump.
ADDON.AddonVersion = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version")
ADDON.ClientVersion = GetBuildInfo()
ADDON.ClientLocale = GetLocale()
ADDON.ClientRegion = GetCurrentRegionName()

ADDON.isRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
ADDON.isForever = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
ADDON.isClassic = not ADDON.isRetail and not ADDON.isForever

-- see: https://www.townlong-yak.com/framexml/live/Blizzard_SharedXML/CallbackRegistry.lua
ADDON.Events = CreateFromMixins(EventRegistry)
ADDON.Events:OnLoad()
ADDON.Events:SetUndefinedEventsAllowed(true)

local function InitUI()
    local updateUI = function ()
        if MountJournal:IsShown() then
            ADDON:FilterMounts()
        end
    end
    EventRegistry:RegisterCallback("MountJournal.OnShow", updateUI, ADDON_NAME.."-show.update")
    ADDON.Events:RegisterFrameEventAndCallback("ZONE_CHANGED", updateUI, 'init')
    ADDON.Events:RegisterFrameEventAndCallback("ZONE_CHANGED_INDOORS", updateUI, 'init')

    -- MOUNT_JOURNAL_SEARCH_UPDATED is also triggered with favorite updates. Lags heavy when MJ is shown and profiles are switched.
    MountJournal:UnregisterEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    ADDON.Events:RegisterCallback("OnFavoritesChanged", function()
        MountJournal_UpdateMountList()
    end, 'init')

    MountJournal.searchBox:SetScript("OnTextChanged", function()
        SearchBoxTemplate_OnTextChanged(MountJournal.searchBox)
        ADDON:FilterMounts()
    end)
end

function ADDON:ResetIngameFilter()
    -- reset default filter settings
    C_MountJournal.SetCollectedFilterSetting(LE_MOUNT_JOURNAL_FILTER_COLLECTED, true)
    C_MountJournal.SetCollectedFilterSetting(LE_MOUNT_JOURNAL_FILTER_NOT_COLLECTED, true)
    C_MountJournal.SetCollectedFilterSetting(LE_MOUNT_JOURNAL_FILTER_UNUSABLE, true)
    C_MountJournal.SetAllSourceFilters(true)
    C_MountJournal.SetSearch("")
    C_MountJournal.SetAllTypeFilters(true)
end
ADDON:ResetIngameFilter()

-- Some mounts can have encrypted Assets. Here we check the FileId of the Icon. If the Texture doesn't load,
-- it's probably encrypted. So we ignore the Mount.
local function ignoreEncryptedMounts(files)
    local mountId, fileId = next(files)
    if not mountId then
        return
    end

    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(1, 1)
    f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20) -- move offscreen so you shouldn't see it

    local tex = f:CreateTexture()
    tex:SetAllPoints()

    local elapsed = 0
    f:SetScript("OnUpdate", function (_, delta)
        elapsed = elapsed + delta
        if elapsed > 1 or tex:IsObjectLoaded() then
            if not tex:IsObjectLoaded() then
                ADDON.DB.Ignored[mountId] = true
            end
            tex:SetTexture(nil)

            files[mountId] = nil
            mountId, fileId = next(files)
            if not mountId then
                f:Hide()
                return
            end

            elapsed = 0
            tex:SetTexture(fileId)
        end
    end)
    tex:SetTexture(fileId)
    f:Show()
end
local function intersectTableKeys(tbl, keysToKeep)
    local result = {}

    for key, val in pairs(tbl) do
        if nil ~= keysToKeep[key] then
            result[key] = val
        elseif type(key) == "string" and type(val) == "table" then
            local subResult = intersectTableKeys(val, keysToKeep)
            if not TableIsEmpty(subResult) then
                result[key] = subResult
            end
        end
    end

    return result
end
local function CleanupDatabase()
    local mountIds = C_MountJournal.GetMountIDs()
    mountIds = CopyValuesAsKeys(mountIds)
    if not ADDON.isRetail then
        ADDON.DB.Ignored = intersectTableKeys(ADDON.DB.Ignored, mountIds)
    end
    mountIds = tFilter(mountIds, function(mountId) return not ADDON.DB.Ignored[mountId] end, false)

    ADDON.DB.Colors = intersectTableKeys(ADDON.DB.Colors, mountIds)
    ADDON.DB.Customization = intersectTableKeys(ADDON.DB.Customization, mountIds)
    ADDON.DB.Family = intersectTableKeys(ADDON.DB.Family, mountIds)
    ADDON.DB.Restrictions = intersectTableKeys(ADDON.DB.Restrictions, mountIds)
    ADDON.DB.Tradable = intersectTableKeys(ADDON.DB.Tradable, mountIds)

    if not ADDON.isRetail then
        ADDON.DB.FeatsOfStrength = intersectTableKeys(ADDON.DB.FeatsOfStrength, mountIds)

        local keysToCheck, iconsToCheck = {sourceType = true, filterFunc = true}, {}
        for mountId, _ in pairs(mountIds) do
            local _, spellId, icon, _, _, _, _, _, _, shouldHideOnChar = C_MountJournal.GetMountInfoByID(mountId)
            keysToCheck[spellId] = true
            if shouldHideOnChar and mountId > 2700 then
                iconsToCheck[mountId] = icon
            end
        end
        ADDON.DB.Source = intersectTableKeys(ADDON.DB.Source, keysToCheck)
        ignoreEncryptedMounts(iconsToCheck)
    end
end

local loggedIn = false
local function initialize()
    if MountJournal then
        ADDON.Events:UnregisterFrameEvent("ADDON_LOADED")
        ADDON.Events:TriggerEvent("OnJournalLoaded")
        ADDON.Events:UnregisterEventsByEventTable({"OnJournalLoaded"})
    end

    if not loggedIn and IsLoggedIn() then
        loggedIn = true
        CleanupDatabase()
        ADDON:ResetIngameFilter()
        ADDON.Events:TriggerEvent("OnInit")
        ADDON.Events:TriggerEvent("OnLogin")
        ADDON.Events:TriggerEvent("AfterLogin")
        ADDON.Events:UnregisterEventsByEventTable({"OnInit", "OnLogin", "AfterLogin"})
        ADDON.Events:UnregisterFrameEvent("PLAYER_ENTERING_WORLD")
    end
end

ADDON.Events:RegisterFrameEventAndCallback("PLAYER_ENTERING_WORLD", function(_, isLogin, isReload)
    if isLogin or isReload then
        initialize()
        if not MountJournal then
            ADDON.Events:RegisterFrameEventAndCallback("ADDON_LOADED", initialize, 'init')
        end
    end
end, "init")

EventRegistry:RegisterCallback("MountJournal.OnShow", function()
    -- MountJournal gets always initially shown before switching to the actual tab.
    if CollectionsJournal_GetTab(CollectionsJournal) == COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS and not ADDON.initialized then
        if C_CVar.GetCVarBool("onlyShowCollectedItemsInJournal") then
            C_CVar.SetCVar("onlyShowCollectedItemsInJournal", 0)
        end

        InitUI()
        ADDON.initialized = true
        C_Timer.After(0, function()
            -- EventRegistry might crash when removing an callback while looping through all callbacks
            EventRegistry:UnregisterCallback("MountJournal.OnShow", ADDON_NAME)
        end)

        ADDON.Events:TriggerEvent("preloadUI")
        ADDON.Events:TriggerEvent("loadUI")
        ADDON.Events:TriggerEvent("postloadUI")
        ADDON.Events:UnregisterEventsByEventTable({"preloadUI", "loadUI", "postloadUI"})

        local selected = ADDON.Api:GetSelected()
        if selected == nil or selected == select(12, C_MountJournal.GetDisplayedMountInfo(1)) then
            local dataprovider = ADDON.Api:GetDataProvider()
            if dataprovider:GetSize() > 0 then
                ADDON.Api:SetSelected(dataprovider:Find(1).mountID)
            end
        end
    end
end, ADDON_NAME)
