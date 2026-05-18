# To-Do List Application
**Course:** CPE 212 / EC 342 - Operating Systems  
**Pharos University in Alexandria**

---

## How to Run

```bash
chmod +x todo.sh
./todo.sh
```

---

## Implemented Features

| # | Feature | Description |
|---|---------|-------------|
| 1 | Add Task | Enter a title and optional due date (YYYY-MM-DD) |
| 2 | View Tasks | Displays all tasks in a formatted table (color-coded) |
| 3 | Edit Task | Update title and/or date of an existing task |
| 4 | Delete Task | Remove a task by its ID (with confirmation) |
| 5 | Mark as Completed | Changes task status from Pending → Completed |
| 6 | Persistent Storage | All tasks saved in `tasks.csv` |

---

## Bash Concepts Used

- **Variables** — used throughout (IDs, titles, dates, status)
- **Conditionals** — `if/elif/else` for validation; `case` for menu
- **Loops** — `while` for main menu loop; `for` to iterate task lines
- **Functions** — each feature is its own function (`add_task`, `view_tasks`, etc.)
- **Arrays** — `mapfile -t lines` loads CSV into array for iteration
- **File Handling** — `cut`, `grep`, `awk`, redirection (`>`, `>>`) on `tasks.csv`
- **Input Validation** — checks for empty input, invalid date format, non-numeric IDs, commas in title

---

## CSV Format

```
ID,Title,Status,Date
1,Buy groceries,Pending,2026-05-20
2,Submit project,Completed,2026-05-18
```

---

## Group Members

| Name                  | ID        |
|-----------------------|-----------|
| Yahya Ahmed Fouad     | 202102839 |
| Tarek Rafek Metwally  | 202302520 |

---

## Special Notes

- Titles **must not** contain commas (CSV delimiter).
- Date format is strictly `YYYY-MM-DD` or leave blank for N/A.
- Completed tasks show in **green**, pending in **yellow** (requires color-supporting terminal).
