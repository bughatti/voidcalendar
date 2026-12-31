# Changelog

## 1.0.0 — 2026-12-31

- **VoidCalendar is now part of VoidScout** (its Calendar part). Updating installs VoidScout; your data moves over by itself the first time it loads.
- This version is a small stub: it runs nothing and only keeps your data until VoidScout has taken it over. Keep it until each character that used VoidCalendar has logged in once, then you can remove it.

## [0.2.18] — 2026-12-30

- Thin borders and rounded edges no longer get cut off or vanish at some screen sizes, and every Void window has the same rounded Void look.
- Void hub window: cleaner Dungeons and Quest Book pages, boss chips never overlap, closed raids are left out of For you now.
- Void minimap button: each addon is listed once, named by what's inside it, and the list of Void addons says which addon each merged one lives in now.

## [0.2.17] — 2026-12-28

- **Resize any Void box: hold Ctrl + Alt and roll the mouse wheel over it.** It grows or shrinks around its middle, keeps its size and its spot after a reload, and comes back to the same place when you shrink it again next to the edge of the screen. The plain mouse wheel stays the camera's.
- The calendar window resizes and keeps its size.
- **The VoidHub window and its add-on list resize the same way.**

## [0.2.16] — 2026-12-05

Every fix below was found by testing on WoW Forever and retail.

- **Fixed: editing an event saved nothing.** You saw "Event updated", but the event kept its old time and settings. Edit now saves on the first click.
- **Fixed: the first Edit click said "Couldn't load event for editing".** It opens on the first click now.
- **Fixed: editing an event made in another time zone moved it.** Saving it unchanged shifted it by the gap between the zones. Edit now shows the time in the event's own zone.
- **Fixed: "Paste here" in "My time" could land a day off.** The copy now lands on the day you picked.
- **Fixed: events showed a day late in "My time".** A raid at 12:00 AM server time on the 9th is 11:00 PM on the 8th if you're an hour behind the realm, but it showed on the 9th as "11:00PM". Events now sit on their date in your time, in the month view and in the VoidHub window's calendar pages.
- **Fixed: the event's type is kept.** A Raid event named "VoidCal test" showed as a Guild Event, and Edit re-saved it as one. The category now comes from the type you picked. "Guild Event" is saved as a meeting, so it comes back as a Guild Event too.
- **Fixed (WoW Forever): you were listed twice on your own events.** The second row was "Vede-" with "(pending)", and the class count doubled.
- **Fixed: "Cross-region:" showed on your own realm's events.** On Forever the line was blank. It now shows only for an event made on a realm in another region.
- **WoW Forever:** event tips say "Raid", not "Normal Raid". Forever has no raid difficulties.
- **The Edit window's button says "Save"**, not "Create Event".
- **A long event title cut short by other addons' buttons** shows in full when you hover it.
- **VoidHub window:**
  - The month view's "+N more" no longer hides under the third event.
  - The Start page's next event shows its time and skips events that already started today.
  - Holidays already under way say "Running now".

## [0.2.15] — 2026-12-03

- **VoidHub window:** VoidDungeon is listed as part of VoidMap now (it moved into VoidMap 0.4.0).
- **VoidHub window:** the PvP rank page marks your next rank on its bar; with VoidHonor installed, its voidscout.io sharing switches show there too; a new VoidLayer picture.

## [0.2.14] — 2026-11-30

- **VoidHub window (WoW Forever): no more redrawing over and over.** Its pages redraw only when something they're waiting for arrives. The Quest Book page used to redraw whenever any item loaded anywhere in the game (tooltips, the Auction House), and the gear upgrade pages could redraw every second with a short pause.

## [0.2.13] — 2026-11-29

- **VoidHub window, Start page:** the weather where you are, next to your zone, with an animated sky behind your name: rain, snow, a sandstorm, the sun by day, or the moon and stars on a clear night.
- **VoidHub window:** new pictures for VoidHonor (the battleground box with its capture timers) and VoidChat (the Trade board) on the pages of Void addons you don't have yet.

## [0.2.12] — 2026-11-25

- **VoidHub window (WoW Forever):** right-click the VoidHub minimap button (or type /vhub) for every Void addon in one window: quests, layers, gear, gold, professions, combat, dungeons and more, each drawn from its own addon, with a Start page for what to do right now. Addons you don't have show a screenshot and how to get them. Shift + right-click opens Copy settings from another character. It comes inside every Void addon: nothing extra to install.

## [0.2.11] — 2026-11-21

- **Fixed on WoW Forever: per-character settings.** The game stopped telling addons your realm's name, so your character's own settings were no longer loaded or saved. They are again, from where they were saved before.

## [0.2.10] — 2026-11-12

- **Fixed: a side of a box could be missing**, e.g. the right line of the recipes box and its buttons when the game window is an odd number of pixels wide. Every Void box now always shows all four border lines.

## [0.2.9] — 2026-11-12

- **The event details, new event and log windows and the reminder pop-ups can be dragged** and stay where you put them, even after a restart.
- **Void hub button:** left-click opens one panel with all your Void addons by name, grouped, each with its own on/off switches (it replaces the ring of icons), with a background slider. The hub's info window now stays where you put it.

## [0.2.8] — 2026-11-10

### Fixed (WoW Forever)
- Event types on Forever are Raid, Dungeon, PvP, Guild Event and Other (no Heroic / Mythic / Mythic+).

## [0.2.7] — 2026-11-09

- **Fixed: box borders missing a side.** Depending on where a window sat on screen, its left, right or bottom line could vanish. Borders are now exactly one screen pixel and can't round away.

## [0.2.6] — 2026-11-02

### Changed
- **Settings are per character.** Each character keeps its own VoidCalendar settings, and a new character starts with the settings of the one you played last, so nothing resets when you update. Right-click the Void hub icon by your minimap and pick **Copy settings from...** to take another character's settings for one Void addon or all of them. Reminders and Tentative marks are per character too, since invites differ by character.

## [0.2.5] — 2026-11-02

### Changed
- **Void hub icon:** your Void addons now pop out in rings around the hub icon, fanning away from the minimap, instead of one long column. The pop-up also works while another addon moves or fades the minimap.

## [0.2.4] — 2026-11-01

### Changed
- **Void hub icon:** the list of Void addons is up to date (adds VoidGather and VoidSweep, refreshed descriptions).

## [0.2.3] — 2026-10-25

### Fixed
- **Next / Previous month showed the wrong month.** From October, Next jumped to December, and event rows could point at the wrong month. Reminders and Paste had the same mix-up.
- **Australian and New Zealand realms** switch to and from daylight saving on the right dates and hours. Events far in the future use the time offset of their own date.
- **Creating an event** uses the same realm time as the calendar shows, and checks the date and time are valid. Closing an edit with Escape no longer turns your next new event into an "update".
- **Event details mixed up between months.** An event on the same day number in another month could show this one's sign-ups.
- **Editing an event** no longer re-opens it, doubles its type prefix, or loses its reminder. Changing the month while editing can no longer save your changes onto a different event.
- **Your own events named "Weekly ..."** (or "Bonus ...") no longer hide with "Hide Blizzard events".
- **Delete and withdraw** re-check that the slot still holds the same event before acting.
- **Reminders** are cancelled when you decline or withdraw. The reminder scan no longer leaves the calendar on another month.
- **Invite all** works across realms. Community events follow Blizzard's rules.
- The calendar redraws after you change the time-zone switch. The right-click menu stays on screen, and long event titles keep room beside other addons' icons.

## [0.2.2] — 2026-10-15

### Fixed
- **ESC now closes the calendar**, like any other window.

## [0.2.1] — 2026-10-14

### Changed
- Updated for WoW 12.1.5 — no longer shows as out of date.

## [0.2.0] — 2026-10-06

### New
- **"My time" switch** in the header: ON shows every event in your computer's time zone, OFF shows server time exactly as scheduled. Hover any event to see both.

### Fixed
- **Event times on non-Pacific realms were wrong.** VoidCalendar assumed every US realm runs on Pacific time; it now reads your realm's actual time zone from the game clock (daylight saving included). The header shows the difference, e.g. "Realm +2h".
- The calendar window can no longer open partly off screen.
- The version number is correct again.
- The Void addons info panel (`/vhub info`) now lists only the addons you can actually get, with up-to-date descriptions.

## [0.1.12] — 2026-08-19

### Changed
- Main slash command is now `/vcal` (was `/vc`). `/voidcal` and `/voidcalendar` unchanged.
  Frees `/vc` to avoid colliding with other addons.

## [0.1.11] — 2026-08-11

### Changed
- Compatibility with patch 12.1 "Curse of Ula'tek" (TOC interface bump to 12.1).

## [0.1.10] — 2026-06-20

### Compatibility
- Updated for WoW **12.0.7** (Sporefall). Verified every C_* API call against the patched client — all present; no code changes needed.

All notable changes to VoidCalendar will be documented here.

## [0.1.9] — 2026-06-10

### Fixed
- **Decline / Tentative button labels actually update now.** The buttons are custom backdrop frames, not Blizzard `UIPanelButtonTemplate`s — they had no native `SetText` method, so the `frame.btnDecline:SetText("Can't make it")` calls from Refresh() silently no-op'd and the buttons kept showing "Decline" / "Tentative" even though the print messages referenced "Can't make it" / "Tentative (local)". `makeBtn` now exposes its label FontString as `b.lbl` and adds a `SetText` shim that pipes through, so the relabel calls take effect immediately.

## [0.1.8] — 2026-06-10

### Added
- **Confirmation popup before sign-up withdrawal.** Clicking "Can't make it" on a sign-up event now opens a StaticPopup ("Withdraw from event 'X'? This removes you from the sign-up list and the event will drop off your calendar.") with Withdraw / Cancel buttons. Prevents accidental losses (the bug that cost the user two events earlier today).
- **Local snapshot of every withdrawn event** stored in `VoidCalendarDB.withdrawnEvents`. Captures title, description, calendar type, start time, leader, and the full roster (names + classes + statuses) as of the moment you withdrew. Capped to 50 most recent.
- **`/vcal withdrawn`** (also `/vc snapshot`) lists the last 10 withdrawn events with their start time and roster count. Lets you verify what you withdrew from and who else was on the list.

## [0.1.7] — 2026-06-10

### Changed
- **Tentative on sign-up events: now a LOCAL-ONLY flag** (correcting 0.1.6 again). User confirmed that even Blizzard's stock UI spins on "Syncing..." forever when you click Tentative on a Signed Up entry — so the server really does reject the state change for sign-up events. Tentative button is still visible (relabeled "Tentative (local)" on sign-up events), but clicking it just sets a flag in `VoidCalendarDB.localTentative[<eventID>]` instead of calling `C_Calendar.EventTentative()`. Server status stays Signed Up so the leader's roster is unchanged, but the user's own UI shows the Tentative badge in amber on their row.
- Auto-clears the local flag when the user re-clicks Sign Up (re-committing) or Can't Make It (withdrawing — the event leaves their view).

## [0.1.6] — 2026-06-10

### Fixed
- **Tentative button restored on sign-up events.** I had hidden it in 0.1.1 thinking the server didn't support Tentative on sign-up events — but Blizzard's stock calendar has the button there and `EventTentative()` does work on sign-up events (transitions Signed Up → Tentative server-side). Now the button is visible and routes to `C_Calendar.EventTentative()` for both invitation and sign-up events, matching Blizzard's UI. This is the right way to say "I might not make it but don't withdraw me from the roster" on a sign-up event — Decline still withdraws (destructive), Tentative keeps you in the roster as uncertain.

## [0.1.5] — 2026-06-10

### Fixed
- **Blz button now actually opens the Blizzard calendar.** The previous click handler called `ToggleCalendar()` directly, but `Hooks.lua` overrides that global (and hooks `CalendarFrame:OnShow`) to route Blizzard's calendar back to ours — so the click was just toggling VoidCalendar. Now uses the existing `VC.Hooks:OpenBlizzCalendar()` helper which calls the saved original `_origToggle`, and sets `VC._allowBlizz = true` so the OnShow hook lets the stock frame stay visible. One-shot `OnHide` listener restores `_allowBlizz = false` so subsequent Y / minimap presses go back to VoidCalendar.

## [0.1.4] — 2026-06-10

### Fixed
- **Blz button position**: now sits in the empty corridor between the "Blizz" toggle and the month/year title (left of the year, not overlapping anything). Title's left edge re-anchored to the button's right edge so they can never share space.
- **Blz click was silently invisible**: clicking the button DID call `ToggleCalendar()` correctly, but Blizzard's `CalendarFrame` opens behind our window (lower frame strata) — from the user's POV the click looked like a no-op. The handler now hides VoidCalendar's frame first so the stock calendar has the screen to itself.

## [0.1.3] — 2026-06-10

### Fixed
- **Blz button now actually opens the Blizzard calendar.** The 0.1.2 click handler called the deprecated `LoadAddOn` global before `ToggleCalendar()`. In 12.0.5 the bare `LoadAddOn` was replaced with `C_AddOns.LoadAddOn`, and on some builds referencing the old name silently no-ops in a way that left `ToggleCalendar` un-callable. New handler trusts `ToggleCalendar()` to do its own load (it calls `Calendar_LoadUI()` → `UIParentLoadAddOn("Blizzard_Calendar")` internally) and falls back to `C_AddOns.LoadAddOn` + `Calendar_Show` only if that's missing.
- **Blz button moved right by 12px** so it doesn't overlap the month/year text.

## [0.1.2] — 2026-06-10

### Added
- **"Blz" button** in the calendar header (right of the month/year text) that opens Blizzard's stock calendar UI. Useful escape hatch when VoidCalendar's cached view doesn't match a fresh server invite that just landed.

## [0.1.1] — 2026-06-10

### Fixed
- **Guild events were invisible to guildies.** Left-click-to-create-on-a-day defaulted to PLAYER audience (a personal event only visible to people invited by name). The audience picker existed only as a right-click context menu entry that wasn't discoverable. Now there's a "Visible to" dropdown right in the create-event popup: Personal / Guild / Community. Right-click context menu still works and pre-selects the matching audience.
- **"Decline" did nothing on sign-up events.** Sign-up events are opt-in (you click Sign Up), not invitation-based, so `C_Calendar.EventDecline` silently no-ops on them — Blizzard never wired a "declined" state for sign-up events. Decline now routes to `EventRemoveInvite` (withdraw sign-up) when invoked on a sign-up event, and prints an explanatory message that the event will drop from the user's calendar afterward.
- **"Tentative" did nothing on sign-up events** for the same reason. Now hidden on sign-up events in the View Event popup.
- **"Remove" was redundant with the new Decline behavior on sign-up events.** Hidden on sign-up events to remove the two-buttons-do-the-same-thing confusion. Still available for invitation events where it has distinct meaning ("decline + clear the invite from my view").

### Internal
- Decline / Tentative now use `VC.EventStore.IsSignUpEvent(einfo)` for the routing branch. Refresh() runs the same predicate to set button visibility + label.

## [0.1.0] — 2026-05-24

Initial release.

### Features
- Full Blizzard calendar replacement (Y key intercept, `/vc` slash)
- Server time + local time shown on every event with full DST handling
- Cross-region timezone detection: Oceanic / Brazilian / 50+ EU realms
  auto-resolved; US realms via Pacific fallback
- Per-class signup roster: 13 class icons across the event popup with
  count badges; greyed when no one of that class signed up
- Custom event creation with timezone dropdown — input your local time,
  addon auto-converts to server time before storage
- Audience-aware events: Personal / Guild / Community from a single
  right-click menu on a day cell
- Color-coded categories: Mythic / Heroic / Normal raid, M+, PvP, system
- Per-event timezone override via right-click → "Set TZ"
- Cursor-positioned context menu for right-click actions
- Edit + Delete on owned events (uses Blizzard's ContextMenuSelectEvent
  + ContextMenuEventRemove state machine — the only path that actually
  works in 12.0.5; OpenEvent+RemoveEvent silently no-ops)
- Auto-refresh on `CALENDAR_OPEN_EVENT` + `CALENDAR_UPDATE_INVITE_LIST`
- Bundled VoidHub minimap button (cooperative election with other
  Void* addons — only one button on the minimap regardless of how many
  Void* addons you have installed)

### Known limitations
- Some EU realms share names with US realms (Stormrage, Sargeras, ...).
  For ambiguous cases the addon assumes your own region — override
  per-event if wrong.
- Class info for cross-realm invites can briefly return nil right after
  opening an event; addon auto-refreshes when data arrives.
- No mobile/web calendar sync — this is an in-game replacement only.
