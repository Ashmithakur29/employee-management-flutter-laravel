<p align="center">
  <img src="frontend/assets/logo.png" width="96" alt="StaffBoard logo">
</p>

<h1 align="center">StaffBoard</h1>

An Employee Management app built with **Laravel + MySQL + Flutter**.

It shows all employees. Every employee who is **active** and has more than
**5 years** of service is highlighted in **green**.

- [SPEC.md](SPEC.md): the specification, written before the code.
- [CLAUDE.md](CLAUDE.md): the rules given to the AI coding agent.

## Screenshots

| Welcome | Team list | 5+ years filter | Dark mode |
|---|---|---|---|
| <img src="screenshots/1-welcome.png" width="200"> | <img src="screenshots/2-team-list.png" width="200"> | <img src="screenshots/3-green-filter.png" width="200"> | <img src="screenshots/4-dark-mode.png" width="200"> |

---

## What you need

| Tool | Version | Check with |
|---|---|---|
| PHP | 8.3 or newer | `php -v` |
| Composer | 2.x | `composer -V` |
| MySQL | 8.x | `mysql --version` |
| Flutter | 3.41 or newer | `flutter --version` |
| Chrome | any | |
| Android Studio | only for the Android emulator (optional) | |

In `php.ini`, make sure `extension=pdo_mysql` is turned on.

---

## How to run

### Step 1: Get the code

```bash
git clone https://github.com/Ashmithakur29/employee-management-flutter-laravel.git
cd employee-management-flutter-laravel
```

### Step 2: Set up the backend

```bash
cd backend
composer install
```

Create the settings file:

```bash
copy .env.example .env        # Windows
cp .env.example .env          # Mac / Linux
```

```bash
php artisan key:generate
```

> The settings use MySQL user `root` with **no password**.
> If your MySQL has a password, open `backend/.env` and set `DB_PASSWORD`.

### Step 3: Create the database

Make sure MySQL is running, then run:

```bash
mysql -u root -e "CREATE DATABASE employee_management"
php artisan migrate --seed
```

This creates the `employees` table and adds **30 sample employees**.
You do not need to add any data yourself.

### Step 4: Start the backend

```bash
php artisan serve
```

Keep this terminal open.

To check it works, open <http://127.0.0.1:8000/api/employees> in the
browser. You should see the employees as JSON.

### Step 5: Start the app

Open a **second terminal**:

```bash
cd frontend
flutter pub get
```

Then run it in **one** of these ways:

| Where | Command |
|---|---|
| **Web (Chrome)** | `flutter run -d chrome` |
| **Android emulator** | Start an emulator from Android Studio, then run `flutter run` |
| **Real Android phone** | See below |

On web and the emulator, the app connects to the backend by itself.

**Real Android phone** (phone and computer on the same Wi-Fi, phone
connected by USB with USB debugging on):

```bash
# In the backend terminal: stop the server (Ctrl+C) and start it like this
php artisan serve --host=0.0.0.0 --port=8000

# In the app terminal: use your computer's IP (find it with ipconfig)
flutter run --dart-define=API_BASE_URL=http://192.168.1.5:8000
```

### Step 6: Use the app

1. The welcome screen opens. Press **View team**.
2. You see the team list. **Green cards** are the active employees with more
   than 5 years. They also have a **"5+ years"** badge.
3. Try the search box, the filter chips, the department filter and sort.
4. Tap any card to see that employee's details.
5. Use the moon/sun button to switch between light and dark theme.

---

## Run the tests (optional)

```bash
# Backend tests (MySQL not needed)
cd backend
php artisan test

# App tests (backend not needed)
cd frontend
flutter test
```

---

## Common problems

| Problem | Fix |
|---|---|
| The app says "Could not reach the server" | The backend is not running. Do Step 4, then press **Retry** |
| `Access denied for user 'root'` | Put your MySQL password in `backend/.env` (`DB_PASSWORD`) |
| `Unknown database 'employee_management'` | Run the `CREATE DATABASE` command from Step 3 |
| `could not find driver` | Turn on `extension=pdo_mysql` in `php.ini` |
| Android asks for licences | Run `flutter doctor --android-licenses` and type `y` |

---

## Features

- **Green highlight** for active employees with more than 5 years, plus a
  "5+ years" badge.
- **Search** by name, email, job title or department.
- **Filters:** All, Active, Inactive, 5+ years, and by department.
- **Sort** by name, longest serving or newest joiners.
- **Loads 10 employees at a time**; more load as you scroll.
- **Employee details** screen.
- **Light and dark theme.**

## How it works

```
Flutter app  --->  Laravel API  --->  MySQL
             <---     JSON     <---
```

The app asks the API for employees. Laravel reads them from MySQL and decides
who is green (`is_highlighted`). The app shows the list and paints those
cards green.

## API

| Endpoint | Returns |
|---|---|
| `GET /api/employees` | Employees, 10 per page. Optional: `search`, `status`, `department`, `sort`, `direction`, `page` |
| `GET /api/employees/summary` | Total, active, inactive and green counts, and the departments |

---

Built spec-first with an AI coding agent (Claude Code): the spec was written
first, then the code was built and checked part by part against it.
