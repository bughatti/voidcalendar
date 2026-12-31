----------------------------------------------------------------------
-- VoidCalendar 1.0: a stub. Calendar moved into VoidScout (the VoidScout grouping, 2026-12-31: "combining = one real
-- addon"). This addon runs nothing; it only keeps VoidCalendar's saved data (VoidCalendarDB, VoidCalendarLog, VoidCalendarCharDB) loadable.
-- VoidScout lists it in OptionalDeps, so it loads first and VoidScout takes that data over while VoidScout loads
-- (VoidScout\Parts.lua), once per account and once per character. VoidScout stands its copy down only for VoidCalendar
-- versions before 1.
----------------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    local P = _G.VoidScoutParts
    if not P then
        print("|cff00c7ffVoidCalendar|r: the calendar is part of |cff00c7ffVoidScout|r now (0.38 or newer). Install, update or turn on VoidScout to get it back; your data waits here until then.")
    elseif P.calendarHandedOver then
        C_Timer.After(8, function()
            print("|cff00c7ffVoidCalendar|r: your calendar data (events, reminders, settings) is in |cff00c7ffVoidScout|r now. Keep VoidCalendar installed until each character that used it has logged in once: their own settings move over then.")
        end)
    end
end)
