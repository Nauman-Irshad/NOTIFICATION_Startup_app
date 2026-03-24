# NOTIFICATION_Startup_app

## Idea

This app is a personal discipline and focus system.

The concept is simple: every day, you must write exactly 6 meaningful targets.  
When all 6 targets are filled and submitted, the daily reminder is cleared.  
This forces daily planning and keeps focus on what matters most.

## Core Workflow

1. Open app and enter 6 targets for today.
2. Submit targets to lock them for the day.
3. Clear the active notification only after submission.
4. Save each day into history for review.

## Features

- Daily "6 Targets" input flow.
- Submit button enabled only when all 6 tasks are filled.
- Local persistence using SharedPreferences.
- History screen to view past targets by date.
- Desktop bridge to Python scripts for:
  - saving/fetching history
  - generating a wallpaper from daily targets

## Tech Stack

- Flutter (UI and app logic)
- Provider (state management)
- SharedPreferences (local storage)
- Python backend scripts (desktop helpers)

## Future Vision

- Turn this into a strict startup founder routine app.
- Add analytics for daily consistency and streaks.
- Add cloud sync and account login.
- Add smart reminders based on behavior.
