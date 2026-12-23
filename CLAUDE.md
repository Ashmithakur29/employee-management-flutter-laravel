# Notes for AI coding agents

Rules for any AI agent (Claude Code, Cursor, Codex, ...) working on this repo.

## Read first
- `SPEC.md` is the source of truth. Read it before changing anything.
  If a change needs a different behaviour, update `SPEC.md` first.

## Where things live
- `backend/`: Laravel REST API. `frontend/`: Flutter app.
- The highlight rule (active AND more than 5 years) lives ONLY in
  `backend/app/Models/Employee.php`. The Flutter app must not re-calculate it;
  it uses `is_highlighted` from the API. The SQL filter (`highlighted` scope)
  and the PHP method share `highlightCutoffDate()`: keep it that way.
- Flutter code is organised by feature, then by layer:
  `lib/features/<feature>/data` (models, repository, HTTP),
  `logic` (controllers), `ui` (screens, widgets). Shared code is in `lib/core/`.
  UI never calls HTTP directly; it goes through the repository.

## Code style
- Keep the code simple and easy for a beginner to follow.
- Write comments in English that explain **what** the code does and **why**.
- Use clear, plain folder and file names.
- Do not add a new package unless it clearly helps; explain why in the
  change.

## Before you finish a change
Run all of these and make sure they pass:

```bash
cd backend  && php artisan test && vendor/bin/pint --test
cd frontend && flutter analyze && flutter test
```

Add or update tests for every behaviour you change.
