# Link Management Database - SQL Scripts

This folder contains modular SQL scripts for creating and maintaining the **Link Management Database**.
The scripts are split into logical parts to keep them short, focused, and easier to maintain.

## Files

1. **schema/2025_08_12_tables.sql**
   Creates all core tables and history tables:
   - `users`, `projects`, `links`, `project_links`
   - `users_history`, `projects_history`, `links_history`

2. **schema/2025_08_12_views.sql**
   Creates API-friendly read-only views:
   - `view_users`, `view_projects`, `view_links`, `view_project_links`

3. **schema/2025_08_12_triggers.sql**
   Creates triggers for automatic history logging on `INSERT`, `UPDATE`, and `DELETE` events in `users`, `projects`, and `links`.

## Execution Order

When setting up a new database, execute the scripts in this order:

```text
schema/2025_08_12_tables.sql
schema/2025_08_12_views.sql
schema/2025_08_12_triggers.sql
```

## Recommended Workflow

- Keep scripts **modular** for easier updates.
- If table structure changes → update `schema/2025_08_12_tables.sql` and re-run.
- If view definitions change → update `schema/2025_08_12_views.sql` and re-run.
- If trigger logic changes → update `schema/2025_08_12_triggers.sql` and re-run.

## Apply & Rollback Scripts

For convenience, two helper scripts are provided to manage schema updates and rollbacks:

- **apply_patches.sh**
  Applies all SQL scripts in `schema/` and `patches/` in chronological order.  
  Supports:
  - `--dry-run` → Show which scripts *would* be applied without executing them
  - `--until YYYY-MM-DD` → Apply only scripts up to a certain date
  - `--after YYYY-MM-DD` → Apply only scripts created after a certain date

- **rollback_patches.sh**
  Executes rollback scripts from the `rollback/` directory in reverse chronological order.  
  Supports:
  - `--dry-run` → Show which rollback scripts *would* run without executing them
  - `--until YYYY-MM-DD` → Roll back only to a specific date
  - `--after YYYY-MM-DD` → Roll back only changes applied after a specific date

> **Tip:** Always run `--dry-run` before applying or rolling back to verify the list of scripts.

## Notes

- The database uses **MariaDB 10** with `utf8mb4` charset and `utf8mb4_unicode_ci` collation.
- The `url` column in `links` is `VARCHAR(2048)` to allow a `UNIQUE` index.
- `changed_by` in history tables is set to `NULL` by default.  
  The API can set it dynamically using a user-defined session variable (`SET @actor_user_id = <id>`).

---
**Author:** SASD GmbH by ChatGPT
**Version:** 1.0
