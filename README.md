# Focus Todos — Lecture 31 (Hive + Helper + Controller)

Flutter todo app built in the **Session 31** lecture style after NoSQL (Hive):

**UI → Controller → Service Helper → Hive → Model**

**Branch:** `lecture-31-hive-todo`  
**Repository:** https://github.com/devDoniaAlhosin/todo-app-hive-bloc.git

> `master` keeps the earlier Hive + Bloc version. This branch matches the lecture structure (Model / HiveHelper / Controller / UI).

## What Session 31 solves

1. **UI must not talk to Hive directly** — all CRUD goes through `HiveHelper`.
2. **Todo `id` is not entered by the user** — it starts `null`, then Hive’s `box.add` creates an `int` key that becomes the id.
3. **Clear layers** — Model (data), Service helper (database), Controller (logic), UI (screens).

## Architecture

```
UI (TodoScreen)
  → TodoController
    → HiveHelper (service)
      → Hive box (`lecture31_todos`)
        → TodoModel / Map
```

| Lecture name | Our file | Role |
|---|---|---|
| Model | `lib/models/todo_model.dart` | Fields + `toMap` / `fromMap` |
| Service / Helper | `lib/service/hive_helper.dart` | `addTodo`, `getTodos`, `updateTodo`, `deleteTodo` |
| Controller | `lib/controllers/todo_controller.dart` | Load / add / toggle / delete; notifies UI |
| UI | `lib/screens/todo_screen.dart` | Screens + dialogs only |

### How `id` is handled

- User types **title only**.
- `HiveHelper.addTodo` calls `box.add(map)` — Hive generates the key.
- On read, each key is attached as `id` so the list is never null after save.

## Features

- Add todo (title only; id auto-generated)
- Toggle complete / incomplete
- Delete todo
- Persist with Hive (survives app restart)
- Progress summary (`X of Y completed`)
- Focus Studio UI (ink / mist / coral)

## Project structure

```
lib/
  main.dart
  models/
    todo_model.dart
  service/
    hive_helper.dart
  controllers/
    todo_controller.dart
  screens/
    todo_screen.dart
  theme/
    app_colors.dart
    app_theme.dart
```

## Tech stack

- Flutter
- hive / hive_flutter
- google_fonts (Plus Jakarta Sans)

## Getting started

```bash
git checkout lecture-31-hive-todo
flutter pub get
flutter run
```

Tests:

```bash
flutter test
```

## How to use

1. Launch the app — todos load from Hive via the controller.
2. Tap **Add task**, enter a title (no id field).
3. Checkbox toggles completed; delete removes the item.
4. Each card shows `id: <hive key>` so you can see the auto id.
5. Close and reopen — data persists.
