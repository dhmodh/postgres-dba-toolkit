```markdown
## PostgreSQL DBA Toolkit

PostgreSQL DBA Toolkit is a **psql-based, menu-driven utility** that gives DBAs and developers a quick view into the health and activity of a PostgreSQL database.

It is built entirely from SQL and `psql` scripts – no external application server required.

---

## Features

- **Interactive menu in `psql`**
  - Simple text menu with numbered options.
  - Loops automatically until you choose to quit.

- **Core reports**
  - **1 – Database information**: basic info about the current database and server.
  - **2 – Largest tables**: top tables by size.
  - **3 – Active queries**: currently running queries from `pg_stat_activity`.
  - **4 – Blocking locks**: who is blocking whom, and for how long.
  - **5 – Index usage**: index scan statistics and potential under-used indexes.

- **Performance & maintenance reports**
  - **6 – Connection statistics**: connections per database, cache hit ratio, and session states.
  - **7 – Autovacuum activity**: tables with dead tuples and current vacuum/autovacuum progress.
  - **8 – Long-running transactions**: long transactions and idle-in-transaction sessions.
  - **9 – Index bloat (estimate)**: large indexes with usage stats (approximate bloat insight).
  - **10 – Top queries (`pg_stat_statements`)**: heaviest queries by total execution time (requires `pg_stat_statements`).

---

## Project structure

At the top of the project:

```text
Postgres_DBA/
  demo.sql                 # (optional) sample/demo SQL file
  start.psql               # main entry point: interactive psql menu

  init/
    generate_menu.sh       # original helper script to generate a simple start.psql

  menu/
    main.menu              # menu definition used by generate_menu.sh (not required for runtime)

  sql/
    1_db_info.sql          # option 1 – database information
    2_table_sizes.sql      # option 2 – largest tables
    3_active_queries.sql   # option 3 – active queries
    4_locks.sql            # option 4 – blocking locks
    5_index_usage.sql      # option 5 – index usage
    6_connection_stats.sql # option 6 – connections & cache hit ratio
    7_autovacuum_activity.sql
                           # option 7 – autovacuum / vacuum progress
    8_long_running_tx.sql  # option 8 – long-running / idle in transaction
    9_index_bloat_estimate.sql
                           # option 9 – large indexes and usage stats
    10_top_queries_pg_stat_statements.sql
                           # option 10 – top queries from pg_stat_statements
    q.sql                  # (unused helper) example of quit script
```

> **Note**: The base directory path is set inside `start.psql` via `\set BASEDIR '...'`.  
> If you move this project, update that path accordingly.

---

## Requirements

- **PostgreSQL** 12+ (tested on 16.x).
- Access to the `psql` client.
- A user with sufficient privileges to read the standard monitoring views:
  - `pg_stat_database`
  - `pg_stat_activity`
  - `pg_locks`
  - `pg_stat_all_tables`
  - `pg_stat_all_indexes`
  - `pg_stat_progress_vacuum`
- For **option 10 (Top queries)**:
  - The `pg_stat_statements` extension must be installed and loaded.

---

## Enabling `pg_stat_statements` (for option 10)

If `pg_stat_statements` is not already enabled on your server, a superuser should:

1. **Edit `postgresql.conf`** and set:

   ```conf
   shared_preload_libraries = 'pg_stat_statements'
   ```

   If other libraries are also used:

   ```conf
   shared_preload_libraries = 'pg_stat_statements,auto_explain'
   ```

2. **Restart PostgreSQL** so the library is loaded.

3. **Enable the extension in your database**:

   ```sql
   CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
   ```

Once this is in place, menu option **10** will show the top statements instead of printing enablement instructions.

---

## How to run the toolkit

1. **Clone or copy the project** to your machine.

2. **Adjust the base directory in `start.psql` if needed**  
   At the top of `start.psql`:

   ```psql
   \set BASEDIR '/Users/youruser/Project/Postgres_DBA'
   ```

   Replace the path with the absolute path to the project directory on your system.

3. **Connect to your PostgreSQL instance with `psql`**:

   ```bash
   psql -h <host> -p <port> -U <user> -d <database>
   ```

4. **Run the main menu script inside `psql`**:

   ```psql
   \i /absolute/path/to/Postgres_DBA/start.psql
   ```

5. **Use the interactive menu**:

   - Type a number **1–10** and press Enter to run a report.
   - After each report, press Enter when prompted to return to the menu.
   - Type `q` and press Enter to exit the toolkit and quit `psql`.

---

## PostgreSQL DBA Toolkit

PostgreSQL DBA Toolkit is a **psql-based, menu-driven utility** that gives DBAs and developers a quick view into the health and activity of a PostgreSQL database.

It is built entirely from SQL and `psql` scripts – no external application server required.

---

## `.psql` vs `.sql` – Important concept

This project intentionally separates **control logic** from **database queries** by using two different file types.

### `.psql` files (client-side, run by `psql`)

`.psql` files are executed by the **`psql` client**, not by PostgreSQL itself. They are responsible for **orchestration and user interaction**.

They may contain:

* `\echo` – print menu text and messages
* `\prompt` – read user input
* `\set` – define variables
* `\i` – include and execute other files
* Simple control flow (menus, loops)
* SQL statements (which `psql` then sends to the server)

In this toolkit:

* **`start.psql`** is the main entry point
* It displays the menu, reads your choice, and dispatches to the correct `.sql` file

> `.psql` files control *how* things run.

---

### `.sql` files (server-side, run by PostgreSQL)

`.sql` files contain **pure SQL only**. They are executed by the **PostgreSQL server**.

They may contain:

* `SELECT`, `WITH`, `JOIN`, `CASE`
* Queries against `pg_stat_*` views
* DDL (`CREATE EXTENSION`, etc.) if needed

They must **NOT** contain:

* `\i`, `\set`, `\prompt`, `\echo`
* Any `psql` backslash commands

In this toolkit:

* Each menu option corresponds to **one `.sql` file** in the `sql/` directory
* Example: option `2` runs `sql/2_table_sizes.sql`

> `.sql` files control *what* is queried.

---

### Why this separation matters

Keeping `.psql` and `.sql` responsibilities separate avoids common errors such as:

```
ERROR: syntax error at or near "\\"
```

This error happens when a `psql` command (like `\i`) is accidentally sent to the PostgreSQL server.

**Rule of thumb:**

* If a line starts with `\` → it belongs in a `.psql` file
* If it is valid SQL → it belongs in a `.sql` file

This design makes the toolkit:

* Easier to reason about
* Safer to run in production
* Simple to extend and debug

---

## How this toolkit works (summary)

1. You start the toolkit by running `start.psql` inside `psql`.
2. `start.psql` prints a menu and asks for input.
3. Based on the input, `psql` includes the corresponding `.sql` file.
4. PostgreSQL executes the SQL and returns results.
5. Control returns to `start.psql`, which shows the menu again.

This clear separation is the reason the toolkit remains reliable and portable across PostgreSQL versions.

---

## Customization tips

- **Change the base directory**  
  If you move the project, edit `\set BASEDIR` in `start.psql`.

- **Add your own menu items**
  1. Create a new SQL script in the `sql/` directory, e.g. `11_my_report.sql`.
  2. Add a new line to the menu section in `start.psql`, e.g.

     ```psql
     \echo '11 - My custom report'
     ```

  3. Extend the `SELECT` in `start.psql` to compute a new flag (e.g. `is_11`).
  4. Add another `\elif :is_11` block that `\i`’s your new SQL file.

- **Secure access**
  - Run this toolkit from a user with read-only or monitoring permissions when possible.
  - For production environments, consider creating a dedicated monitoring role.

---
