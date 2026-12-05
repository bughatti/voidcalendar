----------------------------------------------------------------------
-- VoidCalendar TimeUtil — server↔player local time conversion
--
-- WoW calendar events are stored in *server local time* (e.g. Pacific
-- for US realms). This module converts them to/from the player's OS
-- local timezone so we can display BOTH on every event.
--
-- Method: at PLAYER_LOGIN we compute the offset between server clock
-- and player clock by comparing:
--   - C_DateAndTime.GetCurrentCalendarTime()  (server's wall clock)
--   - date("*t", GetServerTime())             (same UTC moment in player tz)
-- We refresh the offset hourly to handle DST transitions during a session.
----------------------------------------------------------------------
local function dbg(fmt, ...) if VoidSpy and VoidSpy.Log then VoidSpy:Log("VoidCalendar", fmt, ...) end end

local VC = VoidCalendar
local TimeUtil = VC:NewModule("TimeUtil")
VC.TimeUtil = TimeUtil

----------------------------------------------------------------------
-- Calendar events are stored in the CREATOR's REGION standard TZ:
--   NA event   → Pacific  (PDT/PST)
--   OC event   → Sydney   (AEST/AEDT)
--   EU event   → Central Europe (CET/CEST)
--   BR event   → Brasília (BRT)
--   etc.
--
-- See RealmData.lua for the realm→region map and DST handling.
-- Conversion algorithm:
--   1. Read event's hour/min as if they were player-local (time() does this)
--   2. Shift by (playerOffset - creatorRegionOffset) to get true UTC
--   3. date("*t", trueUtc) gives player-local view
----------------------------------------------------------------------

-- Player's OS UTC offset in seconds (negative for west of UTC).
-- ts optional: the offset in effect at that moment (DST), default now.
local function _getPlayerOffsetSec(ts)
    local pzStr = (ts and date("%z", ts) or date("%z")) or "+0000"
    local sign = (pzStr:sub(1,1) == "-") and -1 or 1
    local zh = tonumber(pzStr:sub(2,3)) or 0
    local zm = tonumber(pzStr:sub(4,5)) or 0
    return sign * (zh * 3600 + zm * 60)
end

-- Optional manual override (e.g., for a specific event the user knows is mis-detected)
TimeUtil._serverOffsetOverride = nil

----------------------------------------------------------------------
-- YOUR REALM'S real UTC offset, measured — not assumed.
-- (Until 2026-10-06 every US realm was assumed to be Pacific, which put
-- events on Eastern/Central/Mountain realms hours off.)
--   realm wall clock : C_DateAndTime.GetCurrentCalendarTime()
--   true UTC         : GetServerTime()
-- time(realmWall) interprets the table in the PLAYER's tz, so
--   realmOffset = playerOffset + (time(realmWall) - utc), rounded to 15 min.
-- For a different date we shift by the region's DST change between now and then.
----------------------------------------------------------------------
local _realmCache, _realmCacheAt
local function _measureRealmOffsetNow()
    if _realmCache and _realmCacheAt and (GetTime() - _realmCacheAt) < 300 then return _realmCache end
    local c = C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime and C_DateAndTime.GetCurrentCalendarTime()
    local utc = GetServerTime and GetServerTime()
    if not (c and c.year and utc) then return nil end
    local wall = time({ year = c.year, month = c.month, day = c.monthDay,
                        hour = c.hour or 0, min = c.minute or 0, sec = 0 })
    if not wall then return nil end
    local off = _getPlayerOffsetSec() + (wall - utc)
    off = math.floor(off / 900 + 0.5) * 900
    _realmCache, _realmCacheAt = off, GetTime()
    return off
end

-- Realm offset on a given date: measured now, adjusted if DST differs then.
local function _realmOffsetOn(year, month, day)
    local now = _measureRealmOffsetNow()
    if not now then return nil end
    if VC.RealmData and VC.RealmData.DstShift then
        local t = date("*t")
        return now + VC.RealmData:DstShift(year, month, day, t.year, t.month, t.day)
    end
    return now
end
TimeUtil.GetRealmOffsetOn = function(_, y, m, d) return _realmOffsetOn(y, m, d) end

-- Resolve the event's source TZ offset. Priority:
--   1. Per-event override stored in VoidCalendarDB.eventTzOverrides[eventKey]
--   2. Manual global override (TimeUtil._serverOffsetOverride)
--   3. Creator on a realm in ANOTHER region (Oceanic/Brazil/EU) → that region's tz
--   4. Your realm's measured tz (events are scheduled in server time)
local function _resolveSourceOffset(year, month, day, creator, eventKey)
    if eventKey and VoidCalendarDB and VoidCalendarDB.eventTzOverrides then
        local h = VoidCalendarDB.eventTzOverrides[eventKey]
        if type(h) == "number" then return h * 3600 end
    end
    if TimeUtil._serverOffsetOverride then return TimeUtil._serverOffsetOverride end
    if VC.RealmData then
        local region = VC.RealmData:GetRegionForCreator(creator)
        if region and region ~= VC.RealmData:GetDefaultRegion() then
            return VC.RealmData:GetTzInfo(creator, year, month, day).offset
        end
    end
    local measured = _realmOffsetOn(year, month, day)
    if measured then return measured end
    if VC.RealmData then
        local info = VC.RealmData:GetTzInfo(creator, year, month, day)
        return info.offset
    end
    -- Last-ditch fallback if RealmData hasn't loaded yet: Pacific
    -- (US DST roughly March 8 - Nov 1)
    local m = month
    local inDst = (m > 3 and m < 11) or (m == 3 and day >= 8) or (m == 11 and day < 8)
    return inDst and -7 * 3600 or -8 * 3600
end

-- Returns the player↔source delta (positive = player ahead of source TZ).
-- creator/eventKey optional; if omitted, uses Pacific default.
function TimeUtil:GetOffsetSeconds(creator, year, month, day, eventKey)
    if not year then
        local t = date("*t")
        year, month, day = t.year, t.month, t.day
    end
    return _getPlayerOffsetSec() - _resolveSourceOffset(year, month, day, creator, eventKey)
end

-- Convert a server-side calendar event into a true UTC Unix timestamp.
-- Display with date("*t", ...) to get player-local view.
-- Seconds since 1970 for a wall clock read AS IF it were UTC: pure date math (H. Hinnant's days_from_civil).
-- time() reads the fields in the PLAYER's zone and shifts a time inside the player's skipped spring-forward
-- hour, so zone conversions use this instead (Codex, 2026-12-05).
function TimeUtil:WallAsUtc(y, m, d, h, mi)
    if not (y and m and d) then return nil end
    local yy = (m <= 2) and (y - 1) or y
    local era = math.floor(yy / 400)
    local yoe = yy - era * 400
    local mp = (m + 9) % 12
    local doy = math.floor((153 * mp + 2) / 5) + d - 1
    local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
    return (era * 146097 + doe - 719468) * 86400 + (h or 0) * 3600 + (mi or 0) * 60
end

function TimeUtil:ServerEventToPlayerUnix(year, month, day, hour, minute, creator, eventKey)
    -- The event's wall clock in its source zone -> the true UTC moment (same result as the old
    -- time() + player offset form, without its error in the player's spring-forward hour).
    local wall = self:WallAsUtc(year, month, day, hour, minute)
    if not wall then return nil end
    local sourceOff = _resolveSourceOffset(year, month, day, creator, eventKey)
    return wall - sourceOff
end

-- True only for an event whose creator is on a realm in ANOTHER region (tz from RealmData).
-- "REALM" = your own realm's measured time and "OVERRIDE" = a manual tz: neither is cross-region.
-- (Until 2026-12-05 every own-realm event said "Cross-region: <your realm>", and on WoW Forever,
-- where GetRealmName() is blank, "Cross-region:" with nothing after it.)
function TimeUtil:IsCrossRegion(tzInfo)
    if type(tzInfo) ~= "table" or tzInfo.region == "REALM" or tzInfo.region == "OVERRIDE" then
        return false
    end
    if type(tzInfo.realm) ~= "string" or tzInfo.realm == "" then return false end
    local home = VC.RealmData and VC.RealmData:GetDefaultRegion()
    return tzInfo.region ~= nil and tzInfo.region ~= home
end

-- Get full TZ info for an event (region, abbr, offset, etc.)
function TimeUtil:GetEventTzInfo(year, month, day, creator, eventKey)
    if eventKey and VoidCalendarDB and VoidCalendarDB.eventTzOverrides then
        local h = VoidCalendarDB.eventTzOverrides[eventKey]
        if type(h) == "number" then
            return {
                region = "OVERRIDE", realm = nil,
                offset = h * 3600,
                abbr   = ("UTC%+d"):format(h),
                displayName = "Manual Override",
            }
        end
    end
    if TimeUtil._serverOffsetOverride then
        local h = TimeUtil._serverOffsetOverride / 3600
        return {
            region = "OVERRIDE", realm = nil,
            offset = TimeUtil._serverOffsetOverride,
            abbr   = ("UTC%+d"):format(h),
            displayName = "Manual Override",
        }
    end
    if VC.RealmData then
        local info = VC.RealmData:GetTzInfo(creator, year, month, day)
        -- Same region as you → the event is in your realm's (measured) time.
        if info.region == VC.RealmData:GetDefaultRegion() then
            local off = _realmOffsetOn(year, month, day)
            if off then
                local h = off / 3600
                return {
                    region = "REALM", realm = GetRealmName(),
                    offset = off,
                    abbr   = (h == math.floor(h)) and ("UTC%+d"):format(h) or ("UTC%+.1f"):format(h),
                    displayName = "Realm time",
                }
            end
        end
        return info
    end
    return { region = "US", realm = nil, offset = -7 * 3600, abbr = "PDT", displayName = "Pacific (fallback)" }
end

-- Format a player-local Unix timestamp as "10:00 PM"
function TimeUtil:FormatPlayerTime(unixTs, fmt)
    if not unixTs then return "—" end
    return date(fmt or "%I:%M %p", unixTs):gsub("^0", "")
end

-- Format server time directly from the event table (no conversion)
function TimeUtil:FormatServerTime(hour, minute, fmt)
    local h12 = hour
    local ampm = "AM"
    if h12 == 0 then h12 = 12
    elseif h12 == 12 then ampm = "PM"
    elseif h12 > 12 then h12 = h12 - 12; ampm = "PM"
    end
    return string.format(fmt or "%d:%02d %s", h12, minute or 0, ampm)
end

-- Get current server calendar (server's wall clock)
function TimeUtil:GetCurrentServerCalendar()
    local c = C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime and C_DateAndTime.GetCurrentCalendarTime()
    if not c or not c.year then return nil end
    return {
        year  = c.year,
        month = c.month,
        day   = c.monthDay,
        hour  = c.hour or 0,
        min   = c.minute or 0,
        weekday = c.weekday or 1,
    }
end

function TimeUtil:Init()
    -- Nothing to initialize — offset is computed on demand per-event.
    dbg("TimeUtil ready (server TZ default: Pacific, override: %s)",
        tostring(TimeUtil._serverOffsetOverride))
end
