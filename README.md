# HabitTracker

A Flutter habit tracker for Android and iOS with dark and light themes.

## Features

- Add, edit and delete habits, with form validation
- Daily check-offs with a progress summary
- Current and best streaks (today only breaks a streak once the day is over)
- Tap any of the last 28 days on a habit's page to correct its history
- Weekly completion chart with navigation to earlier weeks
- Reminder notifications with a chosen time and weekdays
- Dark theme switch under Appearance on the Reminders screen; the choice is remembered
- All data is saved on the phone with shared_preferences; no account or server

## Run

FORGE creates the native projects. The Android notification permissions and receivers are already in the included manifest.

```
flutter pub get
flutter run
flutter test
```

## Good to know

- The app starts in the dark theme until you switch it.
- Android reminders use inexact alarms, so they may arrive a little after the chosen time. This avoids the special exact-alarm permission.
- On iOS, a notification may not show a banner while the app is open.
- Reminders are rescheduled whenever the app opens or resumes. After a daylight-saving or time-zone change, open the app once to realign them.
- Reminders are general check-ins and are sent even if all habits are already done that day.
- Uninstalling the app or clearing its storage deletes its data.
