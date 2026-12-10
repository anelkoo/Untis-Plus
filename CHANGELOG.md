# Changelog

## 0.4.1 (2026-12-10)

First published build of the 0.4 features (the 0.4.0 build failed, see that section for everything new).

### Fixed
- Android build: the phone calendar now uses a calendar library that still builds.
- Linux build and tests: starting with the system no longer needs an extra native library.

## 0.4.0 (2026-12-10)

### Added
- Tick off homework in the app. A note explains that ticks stay on this device, until you pick "Don't show again".
- Your own note per lesson, shown in the day and week view.
- Free rooms: which rooms have no lesson now or at a time you pick, and until when.
- Statistics: lessons per subject, cancellations and substitutions per month, missed lessons per month since the start of the school year.
- Evening reminder for homework due tomorrow (setting).
- Share the shown day or week as an image.
- Phone calendar: an own "Untis+" calendar with the next 4 weeks, kept up to date (setting, Android and iOS).
- Desktop: tray icon with the current and next lesson, closing hides to the tray, start with the system (setting).
- Privacy page and an error log you can share from the settings.

### Changed
- Lesson titles in the week view shrink to fit instead of wrapping when icons are shown.
- English texts reworded in several places.

## 0.3.10 (2026-12-10)

### Changed
- Settings are grouped: all look switches together under Appearance, then colours, then a new Timetable group (hide Now/Next, join lessons across breaks), then notifications.
- Glass design scrolls more smoothly on phones: lesson cards no longer each run their own blur.

## 0.3.9 (2026-12-09)

### Added
- Glass design setting: black and white, see-through frosted panes over soft white lights. Always dark.
- Setting for an evening message about the next day (from 5 pm): regular lessons, or which tests, cancellations, substitutions and room changes are coming.

## 0.3.8 (2026-12-09)

### Changed
- Change notifications show the date of each lesson, e.g. `Di 8.12. 08:00`.

## 0.3.7 (2026-12-02)

### Changed
- The zoom message is a rounded pill at the bottom. A new value replaces the old one right away instead of queueing.

## 0.3.6 (2026-12-02)

### Added
- Setting to join identical lessons across a break of up to 15 minutes (off by default).
- The app logo and name at the top of the menu.

### Changed
- Identical lessons now only join when they follow each other without a break, unless the new setting is on.
- When a lesson is replaced, the new one takes most of the column and the cancelled hours are one thin bar on the right with the number of hours that are gone, in the cancelled colour, like in WebUntis (week and day view).

## 0.3.5 (2026-12-02)

### Added
- Zoom the week view with two fingers (or Ctrl and + or -). A short message shows the zoom in %, and it is remembered.
- Colour setting for the background of lessons without a change.
- Setting to hide the Now and Next card in the day view.

### Changed
- Back-to-back lessons that are identical (same subject, teacher, room and no change or test) show as one long lesson.
- The colour picker is a colour wheel with a brightness slider.
- Cancelled lessons are muted red by default.
- Lessons in the modern design sit on a lighter gray.
- A replaced lesson shows next to the lesson it replaces in the day view, like in the week view.

### Fixed
- The settings list no longer hides behind the Android navigation bar.
- The app remembers whether you were on the day or the week view.

## 0.3.4 (2026-11-26)

### Added
- Class timetables: search for a class the same way you search for a teacher or a room.
- Open homework shows on its lesson: the text in the day list and lesson details, a book icon in the week view.
- The day list marks free time of 15 minutes or more between lessons.
- You can drag with the mouse to move to the next or previous day or week.

### Changed
- One "Other timetable" menu replaces the separate teacher and room search buttons.
- A line above the timetable says whose it is.
- On Windows and Linux the window can't be made too small anymore (minimum 360 × 480).

## 0.3.3 (2026-11-24)

### Added
- Tapping a test or a homework entry opens its lesson in the timetable.

### Changed
- Tests and homework rows have lines between them, and every second row is slightly darker.
- The timetable is the middle tab of the bottom bar.
- Lesson details, the colour picker and the teacher and room search open as a popup in a wide window and as a swipe-up sheet in a narrow one.
- README lists the current features.

## 0.3.2 (2026-11-24)

### Added
- Burger menu at the top left of every tab replaces the "More" tab (#5).
- The settings switch for one colour per lesson is now called "Simple design" (#1).

### Changed
- Substitutions, room changes and irregular lessons are filled completely, like tests (#3).
- The database lives in the app data folder instead of Documents. An existing database is moved on first start (#2).
- Linux keeps everything in `~/.local/share/untis-plus`.

### Fixed
- Windows taskbar icon (#4) and Linux window and taskbar icons.

## 0.3.1 (2026-11-24)

### Fixed
- Android build failed because of a broken string in the homework widget code, so 0.3.0 was never published. 0.3.1 contains everything from 0.3.0.

## 0.3.0 (2026-11-24, not published)

### Added
- Bottom bar with Timetable, Homework and Tests.
- Homework screen, grouped into overdue, today, tomorrow, this week, later and done.
- Two home screen widgets on Android and iOS: homework by tomorrow, homework this week.
- Tests screen listing the coming exams.
- Settings screen with custom colours and a switch for the modern lesson design.
- New app icon.

### Changed
- Absences, calendar export, settings and sign out moved out of the timetable menu.
- Android releases are signed with a fixed key. Updating from 0.2.1 or older needs one uninstall, which clears login and cache.
