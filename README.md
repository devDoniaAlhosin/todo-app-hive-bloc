# Focus Todos — Session 33 / Week 17 (API Calling)

Flutter todo app that loads **real todo data from a public REST API**, using the same clean layers as Session 31:

**UI → Controller → API Helper (Service) → HTTP → Model**

**Branch:** `lecture-33-week-17-api-todo`  
**Repository:** https://github.com/devDoniaAlhosin/todo-app-hive-bloc.git

## Session goal

After local NoSQL (Hive), this lecture moves to **network calls**:

1. Fetch a list of todos from a real API  
2. Create / update / delete through HTTP  
3. Keep UI free of HTTP code (all calls live in the service helper)

## Real API

| Item | Value |
|------|--------|
| API | [JSONPlaceholder](https://jsonplaceholder.typicode.com/) |
| Endpoint | `GET/POST https://jsonplaceholder.typicode.com/todos` |
| Update | `PATCH https://jsonplaceholder.typicode.com/todos/{id}` |
| Delete | `DELETE https://jsonplaceholder.typicode.com/todos/{id}` |
| Package | `http` |

> JSONPlaceholder returns **real GET data**. POST / PATCH / DELETE respond with success but do **not** permanently store changes (demo API). The app still updates the on-screen list after each successful call.

## Architecture

```
UI (TodoScreen)
  → TodoController
    → ApiHelper (service)
      → JSONPlaceholder HTTP API
        → TodoModel
```

| Layer | File | Role |
|-------|------|------|
| Model | `lib/models/todo_model.dart` | `fromApi` / `toApiBody` |
| Service / Helper | `lib/service/api_helper.dart` | GET / POST / PATCH / DELETE |
| Controller | `lib/controllers/todo_controller.dart` | Load, add, status, delete; notifies UI |
| UI | `lib/screens/todo_screen.dart` | Screens + dialogs only |

### How `id` is handled

- User types **title** (+ picks status)  
- API response provides **`id`**  
- App never asks the user for an id  

### Status mapping

JSONPlaceholder only has `completed` (bool):

| API `completed` | App status |
|-----------------|------------|
| `false` | Pending (or In Progress while editing in-app) |
| `true` | Done |

## Features

- Load real todos from the API on startup  
- Pull to refresh  
- Add todo (POST)  
- Change status / toggle complete (PATCH)  
- Delete todo (DELETE)  
- Filters: All / Pending / In Progress / Done  
- Retry button if the first load fails  
- Focus Studio UI  

## Project structure

```
lib/
  main.dart
  models/
    todo_model.dart
    todo_status.dart
  service/
    api_helper.dart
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
- `http` (REST calls)  
- google_fonts (Plus Jakarta Sans)  

## Getting started

```bash
git checkout lecture-33-week-17-api-todo
flutter pub get
flutter run
```

Needs internet permission (already set in `AndroidManifest.xml`).

Tests:

```bash
flutter test
```

## How to use

1. Launch — app fetches todos from JSONPlaceholder.  
2. Pull down to refresh.  
3. Tap **Add task** to POST a new todo.  
4. Use status filters / badges / checkbox as usual.  
5. Delete removes the item via DELETE + local list update.  

## Related branches

See `master` README for the full lecture-branch map (Hive Session 31 → API Session 33).
