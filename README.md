# Focus Todos — Session 33 / Week 17 (API Calling)

Flutter todo app that loads **real todo data from a public REST API**, using the same clean layers as Session 31:

**UI → Controller → API Helper (Service) → HTTP → Model**

**Branch:** `lecture-33-week-17-api-todo`  
**Repository:** https://github.com/devDoniaAlhosin/todo-app-hive-bloc.git

## Screenshots

Screenshots are stored in [`screenshots/`](screenshots/).

### API pagination (4 per page)
![API todos with page controls](screenshots/04_api_pagination_page.png)

## Session goal

After local NoSQL (Hive), this lecture moves to **network calls**:

1. Fetch a list of todos from a real API  
2. Create / update / delete through HTTP  
3. Paginate by **pages** with `limit` + `skip` (Prev / Next)  
4. Handle empty list + network failures gracefully  
5. Keep UI free of HTTP code (all calls live in the service helper)

## Real API (DummyJSON)

| Item | Value |
|------|--------|
| Docs | [dummyjson.com/docs/todos](https://dummyjson.com/docs/todos) |
| List (page) | `GET /todos?limit=4&skip=0` |
| Create | `POST /todos/add` |
| Update | `PUT /todos/{id}` |
| Delete | `DELETE /todos/{id}` |
| Package | `http` |

Pagination response shape:

```json
{ "todos": [...], "total": 254, "skip": 0, "limit": 4 }
```

## Architecture

```
UI (TodoScreen)
  → TodoController
    → ApiHelper (service)
      → DummyJSON HTTP API
        → TodoModel / TodoPage
```

| Layer | File | Role |
|-------|------|------|
| Model | `lib/models/todo_model.dart` | `fromApi` |
| Page | `lib/models/todo_page.dart` | `todos`, `total`, `skip`, `limit` |
| Service | `lib/service/api_helper.dart` | GET (paged) / POST / PUT / DELETE + network errors |
| Controller | `lib/controllers/todo_controller.dart` | Load page, next/previous, CRUD, filters |
| UI | `lib/screens/todo_screen.dart` | Page controls + empty / offline states |

## Pagination (by pages)

- Page size: **4** todos per page
- Page `N` uses `skip = (N - 1) * 4` and `limit = 4`
- List shows the current 4 items, then the pagination bar appears (when `total > 4`)
- Bottom bar: **Previous** · `Page X of Y` · **Next**
- Lazy-loading **skeleton** cards pulse while each page is fetching
- No infinite scroll / load-more

## Empty & error handling

| Case | UI |
|------|----|
| Loading first page | Spinner |
| No internet / DNS / timeout | Offline icon + friendly message + **Retry** |
| Other API failure | Error message + **Retry** |
| API returned 0 todos | Empty state + pull to refresh |
| Filter has no matches | “Nothing here” |
| Action failed (add/update/delete/page change) | SnackBar |

## Features

- Real DummyJSON todos on startup  
- Page-based pagination (`limit` / `skip`)  
- Pull to refresh  
- Add / update status / delete  
- Filters: All / Pending / In Progress / Done  
- Focus Studio UI  

## Getting started

```bash
git checkout lecture-33-week-17-api-todo
flutter pub get
flutter run
```

Needs internet (`AndroidManifest` already has `INTERNET`).

```bash
flutter test
```

## How to use

1. Launch — page 1 loads from DummyJSON.  
2. Use **Previous / Next** to change pages.  
3. Pull down to refresh the current page.  
4. If offline, tap **Retry** after reconnecting.  
5. Add / toggle / delete as usual.  

## Related branches

See `master` README for the lecture-branch map.
