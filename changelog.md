---
title: Versions
format: html
toc: true
---

## v1.3.0

- 30-Dec-2026
- Calendars now follow the page's colors: Bootstrap themes, light/dark mode (including the live toggle), `brand.yml`, and RevealJS themes. This covers the grid, labels, time zones, current-time indicator, icons, and the detail, "more" and form popups. Event and calendar colors are the ones you set.
- Navigation buttons now use the page's Bootstrap button styling instead of fixed colors, and the date title uses the page text color. RevealJS and pages without Bootstrap get matching fallback styles.
- The color, border and shadow fields of `theme` are now isolated per calendar, so a custom theme no longer affects other calendars on the same page. Previously only `theme.common.backgroundColor` was isolated.
- When `theme.common.backgroundColor` is set, text and grid line colors are derived from it so they stay readable in both light and dark mode.
- Colors in `calendars`, `events` and `theme` can now differ between light and dark mode by setting `light` and `dark` instead of a single value. A single value is used in both modes.
- In RevealJS, calendars on a slide with its own `background-color` now use light or dark mode depending on that color, and the background is visible through the calendar.
- The default event colors now have a light and a dark variant.
- Event text and borders without a color are now black or white, whichever contrasts with the background. Previously they were always black.
- Added CSS variables such as `--toastui-accent` on `.toastui-calendar-root` for restyling calendars from your own stylesheet.
- The date title now uses the format `29 Mar - 4 Apr, 2026` in week view and `4 Apr, 2026` in day view. Month view is unchanged (`April 2026`).
- Improved the layout on narrow screens and in narrow containers: the title, date buttons and view buttons are centered on separate rows, weekdays are placed below the dates in the week header so that they no longer overlap, month weekdays line up with the dates, events use the full column, timed events wrap their text, popups fit the screen, and long paths wrap in error messages.
- Long time zone names are now cut off instead of overlapping each other, hours are no longer clipped when there are two time zones, and the time zone collapse button no longer covers the label next to it.
- Fixed custom fields in `popupDetailItems` being present but invisible in the detail popup.
- The playground calendar now follows light/dark mode and no longer scrolls sideways on narrow screens.
- Month view dates in RevealJS are now capped in size so that they fit the marker for today.

## v1.2.0

- 07-Oct-2026
- Added `autoHourRange` to automatically fill in whichever of `week.hourStart`/`week.hourEnd` isn't explicitly set, based on the exact min/max timed extent of the events (no padding), falling back to the full day when there are no timed events. Computed client-side at calendar initialization, after event times are resolved (see below), measuring each event in the same zone TOAST UI actually draws it in (`timezone.zones[0]` when configured, otherwise each viewer's own local clock) rather than a value fixed at Quarto render time.
- Event `start`/`end` values without a UTC offset are now resolved against `timezone.zones[0]`'s IANA zone (DST-aware, via the browser's `Intl` API) when `timezone` is configured, instead of each viewer's own local clock. Lets a fixed-venue schedule use plain wall-clock timestamps in source data (no manual `+02:00`/`+01:00`, no DST tracking) while still rendering the same time for every viewer. Values that already carry an explicit offset or `Z` are unaffected. With no `timezone` configured, naive timestamps keep the previous behavior.
- String `template.*` values (e.g. `template: { milestone: "Custom: ${title}" }`) are now converted into `${field}`-interpolating render functions, since YAML cannot express the JavaScript functions TOAST UI expects there. Previously, any string value in `template` was passed through as-is and TOAST UI calling it as a function threw uncaught, silently breaking every calendar rendered after it on the page.
- Metadata `events:` is no longer built or validated when `file` is also set, since `file` always wins. Previously an invalid field (e.g. a non-table `attendees`) in a discarded `events:` block could still surface a validation error.
- Events resolving to a YAML mapping instead of a list (from `events:` or a file) now produce a clear validation error (`events from <source> must be a list, not a mapping`) instead of failing silently later.
- `file` paths are now recognized as absolute on Windows (e.g. `C:\data\events.csv`), not just POSIX-style paths starting with `/`, so they resolve correctly regardless of the document's directory.
- Fixed validation error messages not rendering line breaks between multiple errors, caused by a literal `&#10;` check that `escape_html_attr` never actually produces.
- `navigation: "FALSE"` and other case variations are now recognized the same as `navigation: false`, matching the already-documented behavior.
- Fixed `theme.common.backgroundColor` bleeding across calendar instances: TOAST UI Calendar shares its theme state across every calendar on the page, so a custom background set on one instance could end up applied to other calendar instances on the same page too. Each instance's background is now reinforced via scoped CSS so it stays isolated regardless of other calendars on the page. Other `theme.*` fields are not covered by this fix (see README Limitations).

## v1.1.0

- Added `eventDetailItems` for optional details inside timed events and `popupDetailItems` for popup. Both are optional and default to none, while popup title and date remain visible. They accept any arbitrary field present in event data. Known TOAST UI fields retain native icons, while custom fields render as labeled values. Popup line-height slightly decreased.
- PNG icons replaced with SVG. Icons take the same color as text.
- Added `timeFormat`, defaulting to `24h`, to use a consistent clock for rendered timed events, time-grid labels, the current-time indicator, and detail popups. Allows switching between `24h` and `12h` formats.
- Fixed timed events shorter than 30 minutes overlapping adjacent, non-overlapping events.
- Date text in the header scale down for narrow screens to avoid overlap
- Event and popup formatting improved.

## v1.0.0

- 09-May-2026
- Initial shortcode extension created for TOAST UI Calendar.
- Bundled TOAST UI assets in extension assets directory.
- Added metadata-driven and inline shortcode configuration support.
- Added file-based event ingestion with configurable separators.
- Added custom navigation toolbar with view switching.
- Expanded README with full option and parameter documentation.
