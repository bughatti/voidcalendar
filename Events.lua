----------------------------------------------------------------------
-- VoidCalendar Events — reads C_Calendar data + classifies events
--
-- We pull events from Blizzard's calendar API and tag them with a
-- category (raid / dungeon / holiday / pvp / other) used for color
-- coding in the grid.
----------------------------------------------------------------------
local function dbg(fmt, ...) if VoidSpy and VoidSpy.Log then VoidSpy:Log("VoidCalendar", fmt, ...) end end

local VC = VoidCalendar
local Events = VC:NewModule("Events")
VC.Events = Events

-- Classify a Blizzard calendar event into one of our color categories:
--   blizzard    — official Blizzard holidays/festivals/events (orange)
--   pvp         — PvP brawls, arenas, BGs (red)
--   raidNormal  — Normal-difficulty raids (blue)
--   raidHeroic  — Heroic-difficulty raids (purple)
--   raidMythic  — Mythic-difficulty raids (gold/orange)
--   mplus       — Mythic+ dungeons (teal)
--   dungeon     — generic dungeons (light blue)
--   guild       — generic guild/player events (cyan)
--   other       — uncategorized (grey)
local function classify(ev)
    local ct    = ev.calendarType or ""
    local et    = ev.eventType    or 0
    local title = (ev.title or ""):lower()

    -- Blizzard-broadcast holidays/festivals always win
    if ct == "HOLIDAY" or ct == "RAID_LOCKOUT" or ct == "RAID_RESET" or ct == "DARKMOON" then
        return "blizzard"
    end
    -- Some 12.0 events come through with eventType 0 for HOLIDAY too. Only guess for
    -- events no player made: eventType 0 is also Raid, so "Weekly Raid" would hide.
    local userMade = ct == "PLAYER" or ct == "GUILD_EVENT" or ct == "GUILD_ANNOUNCEMENT"
        or ct == "COMMUNITY_EVENT"
    if et == 0 and not userMade and (title:find("faire") or title:find("week") or title:find("holiday")
                  or title:find("festival") or title:find("brawl: ") or title:find("bonus")) then
        return "blizzard"
    end

    -- A player-made event carries the type its maker picked: that decides the category, the
    -- title only adds the raid difficulty / Mythic+ the type can't hold. (Until 2026-12-05 the
    -- title alone decided, so a "Raid" event named "VoidCal test" showed as a Guild Event and
    -- Edit re-saved it as one.)
    local ET = Enum and Enum.CalendarEventType
    if userMade and ET and type(et) == "number" then
        if et == ET.Raid then
            if title:find("mythic") then return "raidMythic" end
            if title:find("heroic") then return "raidHeroic" end
            return "raidNormal"
        elseif et == ET.Dungeon then
            if title:find("mythic+", 1, true) or title:find("m%+") or title:match("%+%d+")
               or title:find("keystone") then
                return "mplus"
            end
            return "dungeon"
        elseif et == ET.PvP then
            return "pvp"
        elseif et == ET.Meeting then
            return "guild"
        elseif et == ET.Other then
            return "other"
        end
    end

    -- PvP-specific keywords (broader than just raid difficulty)
    if title:find("pvp") or title:find("brawl") or title:find("battleground")
       or title:find("arena") or title:find("rated") or title:find("conquest") then
        return "pvp"
    end

    -- Mythic+ runs (key levels, M+ language)
    if title:find("mythic+", 1, true) or title:find("m%+")
       or title:match("%+%d+")       -- "+10" or similar
       or title:find("keystone") or title:find("key push") then
        return "mplus"
    end

    -- Raid difficulty — check most-specific first
    local hasRaidWord = title:find("raid") or title:find("voidspire")
                     or title:find("dreamrift") or title:find("quel'danas")
                     or title:find("manaforge")
    if title:find("mythic") and hasRaidWord then return "raidMythic" end
    if title:find("heroic") and hasRaidWord then return "raidHeroic" end
    if title:find("normal") and hasRaidWord then return "raidNormal" end
    if title:find("mythic") then return "raidMythic" end   -- "Mythic Voidspire" without "raid"
    if title:find("heroic") then return "raidHeroic" end
    if hasRaidWord then return "raidNormal" end             -- assume Normal if difficulty not specified

    -- Regular dungeons
    if title:find("dungeon") or title:find("delve") then
        return "dungeon"
    end

    -- Generic guild/player event
    if ct == "GUILD_EVENT" or ct == "PLAYER" or ct == "GUILD_ANNOUNCEMENT" or ct == "COMMUNITY" then
        return "guild"
    end

    return "other"
end

-- Returns a list of events for a given month-offset and day.
-- Each event: { title, startHour, startMin, endHour, endMin, category, calendarType, hasInvite, raw }
function Events:GetEvents(monthOffset, day)
    if not C_Calendar or not C_Calendar.GetNumDayEvents then return {} end
    -- GetDayEvent is SecretInChatMessagingLockdown: classify()'s string
    -- work on a secret title would throw. Return nothing until it lifts.
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
       and C_ChatInfo.InChatMessagingLockdown() then
        return {}
    end
    local n = C_Calendar.GetNumDayEvents(monthOffset, day) or 0
    local result = {}
    for i = 1, n do
        local ev = C_Calendar.GetDayEvent(monthOffset, day, i)
        if ev then
            local startTime = ev.startTime or {}
            local endTime = ev.endTime or {}
            table.insert(result, {
                idx        = i,
                title      = ev.title or "Untitled",
                description= ev.description or "",
                startHour  = startTime.hour or 0,
                startMin   = startTime.minute or 0,
                startYear  = startTime.year,
                startMonth = startTime.month,
                startDay   = startTime.monthDay or day,
                endHour    = endTime.hour or 0,
                endMin     = endTime.minute or 0,
                eventType  = ev.eventType,
                calendarType = ev.calendarType,
                texture    = ev.iconTexture,
                inviteStatus = ev.inviteStatus,
                modStatus  = ev.modStatus,
                category   = classify(ev),
                -- hasInvite = the player has any invite at all (status is set
                -- to a real value, not nil or a secret). Note Enum.CalendarStatus
                -- is 0-indexed so the old `> 0` check was wrong — Invited (0)
                -- would have failed it. Any non-nil clean status = invited.
                hasInvite  = ev.inviteStatus ~= nil
                             and not (issecretvalue and issecretvalue(ev.inviteStatus)),
                -- creator: try every field the day-summary might use; fall back
                -- to a cached value populated by EventDetail when the user opens it.
                creator    = ev.creator or ev.invitedBy or (Events._creatorCache and Events._creatorCache[i .. "@" .. (startTime.year or 0) .. "-" .. (startTime.month or 0) .. "-" .. (startTime.monthDay or day)]),
                raw        = ev,
            })
        end
    end
    return result
end

-- Events of the month at API offset `mo`, by the day they are SHOWN on:
--   buckets[day] = { ev, ... }   each ev also has ev._mo / ev._sday = its own API offset + server day
-- With "My time" (primaryTimeIs == "local") an event goes on its LOCAL date: a raid at 12:00 AM server
-- on the 9th is 11:00 PM on the 8th for a player an hour behind the realm, and it sat on the 9th as
-- "11:00PM", a day late (seen 2026-12-05). The last day of the month before and the first day of the
-- month after are read too, since an event can cross into this month. Time order is kept.
-- Used by the month grid and the VoidHub calendar pages; clicks open the event by _mo/_sday.
function Events:GetMonthBuckets(mo)
    local buckets = {}
    if not (C_Calendar and C_Calendar.GetMonthInfo) then return buckets end
    local mi = C_Calendar.GetMonthInfo(mo)
    if not (mi and mi.numDays) then return buckets end
    local useLocal = VC.GetDB and VC:GetDB().primaryTimeIs == "local"
    local infoCache = {}
    local function monthOf(m)
        if infoCache[m] == nil then infoCache[m] = C_Calendar.GetMonthInfo(m) or false end
        return infoCache[m] or nil
    end
    local function addDay(m, sday)
        local qm = monthOf(m)
        for _, e in ipairs(self:GetEvents(m, sday) or {}) do
            local d
            -- A multi-day event (holidays: Call to Arms, Darkmoon Faire) reports its FIRST day's start on every
            -- day it runs, so it stays on its server days: moving only the first day put two copies on the
            -- next day when that day shifted forward. Only one-day events move to their local date.
            local isStartDay = qm and e.startYear == qm.year and e.startMonth == qm.month and e.startDay == sday
            -- (the game's own multi-day marker; not the end date: a raid from 11 PM to 2 AM is one event)
            local nsd = e.raw and e.raw.numSequenceDays
            local multiDay = type(nsd) == "number" and not (issecretvalue and issecretvalue(nsd)) and nsd > 1
            if useLocal and (multiDay or not isStartDay) then
                if m == mo then d = sday end
            elseif useLocal then
                local evKey = string.format("%04d-%02d-%02d:%02d%02d:%s",
                    e.startYear or 0, e.startMonth or 0, e.startDay or 0,
                    e.startHour or 0, e.startMin or 0, tostring(e.title or ""):sub(1, 32))
                local pUnix = e.startYear and VC.TimeUtil and VC.TimeUtil:ServerEventToPlayerUnix(
                    e.startYear, e.startMonth, e.startDay, e.startHour, e.startMin, e.creator, evKey)
                local lt = pUnix and date("*t", pUnix)
                if lt then
                    if lt.year == mi.year and lt.month == mi.month then d = lt.day end
                elseif m == mo then
                    d = sday
                end
            elseif m == mo then
                d = sday
            end
            if d then
                e._mo, e._sday = m, sday
                buckets[d] = buckets[d] or {}
                table.insert(buckets[d], e)
            end
        end
    end
    if useLocal then
        local prev = C_Calendar.GetMonthInfo(mo - 1)
        if prev and prev.numDays then addDay(mo - 1, prev.numDays) end
    end
    for d = 1, mi.numDays do addDay(mo, d) end
    if useLocal then addDay(mo + 1, 1) end
    -- Time order inside a day box (a box shows 3): events pulled in from the day before/after, or with
    -- their own time zone, arrive out of order. Multi-day holidays (already running) stay on top.
    if useLocal then
        for _, list in pairs(buckets) do
            for i, e in ipairs(list) do
                local nsd = e.raw and e.raw.numSequenceDays
                local multi = type(nsd) == "number" and not (issecretvalue and issecretvalue(nsd)) and nsd > 1
                local u
                if not multi and e.startYear and VC.TimeUtil then
                    local evKey = string.format("%04d-%02d-%02d:%02d%02d:%s",
                        e.startYear or 0, e.startMonth or 0, e.startDay or 0,
                        e.startHour or 0, e.startMin or 0, tostring(e.title or ""):sub(1, 32))
                    u = VC.TimeUtil:ServerEventToPlayerUnix(e.startYear, e.startMonth, e.startDay,
                        e.startHour, e.startMin, e.creator, evKey)
                end
                e._sortU, e._sortI = u or -1, i
            end
            table.sort(list, function(a, b)
                if a._sortU ~= b._sortU then return a._sortU < b._sortU end
                return a._sortI < b._sortI
            end)
        end
    end
    return buckets
end

-- Creator cache populated by EventDetail when user opens an event.
-- Persists for the session so grid display can use it after the first open.
Events._creatorCache = {}

function Events:CacheCreator(idx, year, month, day, creator)
    if not creator then return end
    local key = idx .. "@" .. (year or 0) .. "-" .. (month or 0) .. "-" .. (day or 0)
    self._creatorCache[key] = creator
end

function Events:Init()
    dbg("Events module init")
end
