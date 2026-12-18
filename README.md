# To-Do List App

A two-screen Flutter to-do app for Android, built with Riverpod and GoRouter.

## Features

- **Home screen:** shows every to-do, newest first. Tap **Add** to create one (title required, description optional).
- **Mark done:** tap the checkbox; the title is crossed out.
- **Delete with Undo:** swipe a to-do to the left, then tap **Undo** on the snackbar to bring it back.
- **Details screen:** tap a to-do to see its title and full description. Tap the pencil icon to edit it.
- **Saved on the device:** to-dos are still there after the app is closed and reopened.

## Keeping data after a restart (shared_preferences)

`shared_preferences` stores small key-value data on the device. The app uses it like this:

1. `main()` opens storage before the app starts (`LocalTodoRepository.open()`) and hands it to Riverpod with `overrideWithValue`.
2. When `TodosNotifier` builds, it loads the saved list, so the first frame already shows your to-dos.
3. `listenSelf` saves the whole list as one JSON string every time it changes (add, edit, mark done, delete, undo).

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
  main.dart                    opens storage, ProviderScope + MaterialApp.router
  app/                         router and theme
  domain/
    models.dart                Todo model (+ JSON)
    todo_repository.dart       storage interface
  features/todos/
    data/local_todo_repository.dart  shared_preferences implementation
    presentation/
      home_screen.dart         screen 1: the list
      todo_detail_screen.dart  screen 2: details
      todos_providers.dart     Riverpod state
      widgets/todo_form_sheet.dart  add/edit bottom sheet
test/widget_test.dart          restart keeps data; add → mark done → delete with Undo → edit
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
- **What I did:** gave it the requirements, reviewed the code, ran the app and the tests on Android, and recorded the demo. I also made sure I understood how local storage works in the app: the to-do list is saved on the device with shared_preferences after every change and loaded again when the app starts, so it is kept after the app is closed.
- **Justification:** the goal of the assignment is to practise theme setting, routing, animation, state management and navigation. Using AI for the boilerplate let me spend my time reading and testing how each of those parts works, rather than typing it out.
