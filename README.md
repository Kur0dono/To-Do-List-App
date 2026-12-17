# To-Do List App

A two-screen Flutter to-do app for Android, built with Riverpod and GoRouter.

## Features

- **Home screen:** shows every to-do, newest first. Tap **Add** to create one (title required, description optional).
- **Mark done:** tap the checkbox; the title is crossed out.
- **Delete with Undo:** swipe a to-do to the left, then tap **Undo** on the snackbar to bring it back.
- **Details screen:** tap a to-do to see its title and full description. Tap the pencil icon to edit it.

## What it exercises

| Topic | Where |
|---|---|
| Theme | Material 3 light and dark themes from one seed colour, following the system setting: `lib/app/theme.dart` |
| Routing and navigation | GoRouter with `/` and `/todos/:id`: `lib/app/router.dart` |
| State management | A Riverpod `Notifier` holds the list and its operations: `lib/features/todos/presentation/todos_providers.dart` |
| Animation | Hero transition of the title from the list to the details screen, animated colour fade when a to-do is completed, swipe-to-dismiss |

## Project structure

```
lib/
  main.dart                    ProviderScope + MaterialApp.router
  app/                         router and theme
  domain/models.dart           Todo model
  features/todos/presentation/
    home_screen.dart           screen 1: the list
    todo_detail_screen.dart    screen 2: details
    todos_providers.dart       Riverpod state
    widgets/todo_form_sheet.dart  add/edit bottom sheet
test/widget_test.dart          add → mark done → delete with Undo → edit
```

## Run

```
flutter pub get
flutter run      # on an Android device or emulator
flutter test
```

## AI usage

- **Tool:** Claude Code (Anthropic's AI coding assistant).
- **What it did:** wrote the code and tests from the assignment brief, following the folder structure of the course sample repository (bits-ride-demo).
- **What I did:** gave it the requirements, reviewed the code, ran the app and the tests on Android, and recorded the demo.
- **Justification:** the goal of the assignment is to practise theme setting, routing, animation, state management and navigation. Using AI for the boilerplate let me spend my time reading and testing how each of those parts works, rather than typing it out.
