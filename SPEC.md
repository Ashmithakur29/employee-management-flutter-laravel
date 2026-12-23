# StaffBoard: Specification

StaffBoard is the Employee Management app built for this exercise.

This spec is written **before** the code for each version. The code follows
it and the tests check it. If the code and this file ever disagree, this file
is the source of truth and the code is the bug.

| Version | What it added |
|---|---|
| v1 | The exercise as given: list all employees, highlight active employees with more than 5 years in green. |
| v2 | StaffBoard: welcome screen, team overview numbers, search, filters, sorting, detail page, dark mode, accessibility, 30 sample employees. |

---

## 1. Goal

1. Show **all employees**.
2. Highlight in **green** every employee who is **active** AND has
   **completed more than 5 years** with the organization.
3. (v2) Make that rule easy to **see, explore and check**: a reviewer can
   filter to the highlighted people, open anyone, and read *why* they are or
   are not green.

| Part | Technology |
|---|---|
| Backend (REST API) | PHP 8.4 + Laravel 13 |
| Database | MySQL 8.4 |
| Frontend | Flutter (Web and Android) |

---

## 2. Scope

### In scope
- One database table: `employees`, with **30 sample employees** that cover
  every case of the highlight rule.
- A read-only REST API with **search, filters and sorting** done on the
  server, plus a **summary** endpoint for the overview numbers.
- Flutter screens: **Welcome**, **Team list**, **Employee detail**.
- Light and dark theme, and an accessibility baseline (section 8).
- Automated tests for the backend and the frontend.

### Out of scope (on purpose)
| Not built | Why |
|---|---|
| Create / edit / delete employees | The exercise asks to *display* employees. Kept read-only so every line can be explained and tested. |
| Login / authentication | No personal data beyond demo data; adds setup cost for reviewers. |

---

## 3. Data model

Table: **`employees`** (unchanged from v1)

| Column | Type | Rules | Example |
|---|---|---|---|
| `id` | big integer | primary key, auto increment | `1` |
| `name` | string | required | `Priya Sharma` |
| `email` | string | required, unique | `priya.sharma@example.com` |
| `job_title` | string | required | `Salon Manager` |
| `department` | string | required | `Management` |
| `joining_date` | date | required, never in the future | `2017-10-22` |
| `is_active` | boolean | required, default `true` | `true` |
| `created_at`, `updated_at` | timestamp | filled by Laravel | |

---

## 4. Business rule: who is highlighted

```
is_highlighted = is_active AND joining_date < (today - 5 years)
```

Plain English: the employee is still working with us **and** joined **more
than** 5 full years ago.

| Case | `is_active` | Time with organization | Highlighted? |
|---|---|---|---|
| A | true | more than 5 years | **Yes (green)** |
| B | true | less than 5 years | No |
| C | false | more than 5 years | No (they are not active) |
| D | false | less than 5 years | No |
| E (edge) | true | **exactly** 5 years today | No ("more than 5" means 5 is not enough) |
| F (edge) | true | 5 years and 1 day | **Yes** |

Decisions:
- **The rule lives in the backend only**, in `Employee.php`. The API sends
  `is_highlighted`; the app only paints it. Web, Android and any future
  client always agree.
- The same rule is also needed **inside the database query** (for the
  "highlighted" filter). Both versions use the same cut-off date method, and
  a test checks that the filter returns exactly the green employees.
- "Today" is the server's current date (Laravel timezone, UTC by default).

---

## 5. API contract

### 5.1 `GET /api/employees`

Returns employees that match the optional query parameters.

| Parameter | Allowed values | Default | Meaning |
|---|---|---|---|
| `search` | text, up to 100 characters | (none) | Matches name, email, job title or department, ignoring upper/lower case |
| `status` | `all`, `active`, `inactive`, `highlighted` | `all` | Filter by status. `highlighted` = active and more than 5 years |
| `department` | text, up to 100 characters | (none) | Exact department name, e.g. `Hair` |
| `sort` | `name`, `joining_date` | `name` | Sort column |
| `direction` | `asc`, `desc` | `asc` | Sort direction. `joining_date` + `asc` = longest serving first |
| `page` | 1, 2, 3, ... | `1` | Which page of 10 employees. The answer also has `meta.current_page`, `meta.last_page` and `meta.total` |

Ties are broken by name, then id, so the order is always the same.

**Response `200 OK`**

```json
{
  "data": [
    {
      "id": 1,
      "name": "Priya Sharma",
      "email": "priya.sharma@example.com",
      "job_title": "Salon Manager",
      "department": "Management",
      "joining_date": "2017-10-22",
      "is_active": true,
      "years_of_service": 9,
      "is_highlighted": true
    }
  ]
}
```

- Dates are always `YYYY-MM-DD`. Booleans are real JSON booleans.
- No match gives `{ "data": [] }`.
- An invalid parameter (for example `status=retired`) gives **`422`** with
  Laravel's standard body: `{ "message": "...", "errors": { "status": ["..."] } }`.

### 5.2 `GET /api/employees/summary`

Numbers for the overview at the top of the Team screen. Always counts the
**whole** team, not the filtered list.

```json
{
  "data": {
    "total": 30,
    "active": 24,
    "inactive": 6,
    "highlighted": 11,
    "highlight_after_years": 5,
    "departments": ["Beauty", "Finance", "Front Desk", "Hair", "Management", "Marketing", "Spa"]
  }
}
```

Both endpoints are read-only, need no login, and allow CORS so the Flutter
web app (on another port) can call them.

---

## 6. Screens (Flutter)

### 6.1 Welcome screen
1. Animated StaffBoard logo: a black square with a team icon fades and
   grows in.
2. App name and one line on what the app does fade in.
3. A **View team** button opens the Team screen.
4. If the device asks for reduced motion, everything is shown at once with
   no animation.

### 6.2 Team screen
1. App bar: logo + "StaffBoard", a **Refresh** button and a **theme** button
   (light / dark).
2. **Overview tiles** (from the summary endpoint): Team size, Active now,
   5+ years (green), Departments. Numbers count up once.
3. **Search box**: results update while typing, after a short pause
   (debounce, so the server is not called on every key press).
4. **Status chips**: All, Active, Inactive, 5+ years.
5. **Department** and **Sort by** dropdowns (Name A-Z, Name Z-A, Longest
   serving, Newest joiners).
6. A results line "Showing 8 of 30 employees" (announced to screen readers)
   and a **Clear filters** button when any filter is on.
7. One card per employee: initials avatar, name, job title, department,
   joining date, years of service, Active/Inactive label. Highlighted cards
   have a **green background, a green left border and a "5+ years" badge**.
   Tapping a card opens the detail screen.
8. States: first-load spinner; full-screen error with **Retry** if nothing
   could be loaded; a thin progress bar while a filter is reloading; an
   empty state ("No employees match your filters" + Clear filters).
9. Pull down to refresh; content is centred and limited in width on wide
   screens.

### 6.3 Employee detail screen
1. Large avatar (animates from the card), name, job title, status and badge.
2. Details: email, department, job title, joining date, years of service.

### 6.4 Theme
Follows the device setting at start. The theme button switches between light
and dark. Both themes have their own green that meets contrast rules.

The backend address is set in one config file and can be changed when
running: `--dart-define=API_BASE_URL=http://<ip>:8000`.

---

## 7. Architecture

### Backend (Laravel)
```
Request -> ListEmployeesRequest (validates query parameters)
        -> EmployeeController   (thin: builds the query, returns JSON)
        -> Employee model       (business rule + query scopes)
        -> EmployeeResource     (exact JSON shape)
```

### Frontend (Flutter, feature-first)
```
ui (screens + widgets)  ->  logic (EmployeeListController)  ->  data (EmployeeRepository -> HTTP)
```
- **data**: models, and a repository that hides HTTP. The screens never see
  JSON or URLs.
- **logic**: one `ChangeNotifier` controller holds the screen state (filters,
  results, loading, errors). It debounces search and ignores out-of-date
  responses.
- **ui**: widgets only draw the state and send user actions to the
  controller.
- Only one package is added (`http`); Flutter's own `ChangeNotifier` is enough for state.

---

## 8. Accessibility baseline

| Requirement | How |
|---|---|
| Colour is never the only signal | Highlighted cards also have a badge with the text "5+ years" and an icon |
| Text contrast meets WCAG AA (4.5:1) | In both themes |
| Every button has a label for screen readers | Tooltips and semantic labels |
| Tap targets at least 48 x 48 | Material defaults |
| Cards are read as one sentence | e.g. "Priya Sharma, Salon Manager, Management. Active. 9 years. Highlighted: active for more than 5 years." |
| Large text works | Layouts wrap or scroll instead of cutting text |
| Respects reduced motion | Welcome animation is skipped |
| Result changes are announced | The "Showing X of Y" line is a live region |
| Keyboard works on web | All controls are standard focusable widgets |

---

## 9. Acceptance criteria

- [ ] The seeder creates 30 employees covering cases A to F (11 highlighted).
- [ ] `GET /api/employees` returns the format in 5.1, with correct values for cases A to F.
- [ ] Search, status, department, sort and direction work alone and together.
- [ ] Invalid parameters return 422 with a clear error.
- [ ] The `highlighted` filter returns exactly the employees whose `is_highlighted` is true.
- [ ] `GET /api/employees/summary` returns correct counts and departments.
- [ ] The app opens on the animated welcome screen and goes to the Team screen.
- [ ] Only highlighted employees are green, and they also show the badge.
- [ ] Search, chips, dropdowns, Clear filters, detail screen and theme switch work.
- [ ] Helpful error with Retry when the API is down.
- [ ] Accessibility checks in section 8 pass.
- [ ] Backend and frontend tests pass.
- [ ] The README explains how to set up and run everything from scratch.

---

## 10. Test plan

| Layer | What is tested | Tool |
|---|---|---|
| Backend unit | The highlight rule: cases A to F | PHPUnit |
| Backend feature | JSON format, only the right people are highlighted, search, the "5+ years" filter, 422 for a bad status | PHPUnit |
| Frontend unit | Calling the API and reading the answer, errors, the list controller (load, error, retry) | flutter_test |
| Frontend widget | Green card only when highlighted, the Team screen and the "5+ years" chip | flutter_test |
| Manual | Chrome and Android against real MySQL data | by hand |

Backend tests run on in-memory SQLite, so anyone can run them without MySQL.
The app itself always runs on MySQL.
