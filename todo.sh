#!/bin/bash

# ─────────────────────────────────────────
#  To-Do List Application
#  Course: CPE 212 / EC 342 - Operating Systems
# ─────────────────────────────────────────

TASKS_FILE="tasks.csv"
TMP_FILE="tasks_tmp.csv"

if [ ! -f "$TASKS_FILE" ]; then
    echo "ID,Title,Status,Date" > "$TASKS_FILE"
fi

# ──────────────── HELPER FUNCTIONS ────────────────

get_next_id() {
    local max_id=0 id
    while IFS=',' read -r id rest; do
        [[ "$id" == "ID" ]] && continue
        [[ "$id" =~ ^[0-9]+$ ]] && [ "$id" -gt "$max_id" ] && max_id=$id
    done < "$TASKS_FILE"
    echo $((max_id + 1))
}

validate_date() {
    [[ "$1" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]
}

id_exists() {
    grep -q "^${1}," "$TASKS_FILE"
}

# ──────────────── FEATURE FUNCTIONS ────────────────

add_task() {
    echo ""
    read -rp "  Enter task title: " title

    if [ -z "$title" ]; then
        echo "  [ERROR] Title cannot be empty."; return
    fi
    if [[ "$title" == *","* ]]; then
        echo "  [ERROR] Title must not contain commas."; return
    fi

    read -rp "  Enter due date (YYYY-MM-DD) or press Enter to skip: " date

    if [ -z "$date" ]; then
        date="N/A"
    elif ! validate_date "$date"; then
        echo "  [ERROR] Invalid date format. Use YYYY-MM-DD."; return
    fi

    local id status="Pending"
    id=$(get_next_id)

    printf "%s,%s,%s,%s\n" "$id" "$title" "$status" "$date" >> "$TASKS_FILE"
    echo "  [OK] Task #${id} added successfully."
}

view_tasks() {
    echo ""
    # Count non-header, non-empty lines
    local total
    total=$(grep -c "." "$TASKS_FILE")
    total=$((total - 1))   # subtract header

    if [ "$total" -le 0 ]; then
        echo "  No tasks found."
        return
    fi

    printf "  %-5s %-30s %-12s %-12s\n" "ID" "Title" "Status" "Date"
    printf "  %s\n" "------------------------------------------------------------"

    while IFS=',' read -r id title status date; do
        [[ "$id" == "ID" ]] && continue
        [[ -z "$id" ]] && continue
        if [ "$status" = "Completed" ]; then
            printf "  \e[32m%-5s %-30s %-12s %-12s\e[0m\n" "$id" "$title" "$status" "$date"
        else
            printf "  \e[33m%-5s %-30s %-12s %-12s\e[0m\n" "$id" "$title" "$status" "$date"
        fi
    done < "$TASKS_FILE"
    echo ""
}

edit_task() {
    echo ""
    view_tasks
    read -rp "  Enter task ID to edit: " id

    if ! [[ "$id" =~ ^[0-9]+$ ]]; then
        echo "  [ERROR] ID must be a number."; return
    fi
    if ! id_exists "$id"; then
        echo "  [ERROR] Task #${id} not found."; return
    fi

    read -rp "  New title (Enter to keep current): " new_title
    read -rp "  New date YYYY-MM-DD (Enter to keep current): " new_date

    local current_line cur_title cur_status cur_date
    current_line=$(grep "^${id}," "$TASKS_FILE")
    cur_title=$(echo "$current_line"  | cut -d',' -f2)
    cur_status=$(echo "$current_line" | cut -d',' -f3)
    cur_date=$(echo "$current_line"   | cut -d',' -f4)

    [ -z "$new_title" ] && new_title="$cur_title"
    if [ -z "$new_date" ]; then
        new_date="$cur_date"
    elif ! validate_date "$new_date"; then
        echo "  [ERROR] Invalid date format."; return
    fi
    if [[ "$new_title" == *","* ]]; then
        echo "  [ERROR] Title must not contain commas."; return
    fi

    > "$TMP_FILE"
    while IFS= read -r line; do
        if [[ "$line" == ${id},* ]]; then
            printf "%s,%s,%s,%s\n" "$id" "$new_title" "$cur_status" "$new_date" >> "$TMP_FILE"
        else
            echo "$line" >> "$TMP_FILE"
        fi
    done < "$TASKS_FILE"
    cp "$TMP_FILE" "$TASKS_FILE" && rm -f "$TMP_FILE"

    echo "  [OK] Task #${id} updated."
}

delete_task() {
    echo ""
    view_tasks
    read -rp "  Enter task ID to delete: " id

    if ! [[ "$id" =~ ^[0-9]+$ ]]; then
        echo "  [ERROR] ID must be a number."; return
    fi
    if ! id_exists "$id"; then
        echo "  [ERROR] Task #${id} not found."; return
    fi

    read -rp "  Are you sure? (y/n): " confirm
    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
        echo "  Cancelled."; return
    fi

    > "$TMP_FILE"
    while IFS= read -r line; do
        [[ "$line" == ${id},* ]] && continue
        echo "$line" >> "$TMP_FILE"
    done < "$TASKS_FILE"
    cp "$TMP_FILE" "$TASKS_FILE" && rm -f "$TMP_FILE"

    echo "  [OK] Task #${id} deleted."
}

mark_completed() {
    echo ""
    view_tasks
    read -rp "  Enter task ID to mark as completed: " id

    if ! [[ "$id" =~ ^[0-9]+$ ]]; then
        echo "  [ERROR] ID must be a number."; return
    fi
    if ! id_exists "$id"; then
        echo "  [ERROR] Task #${id} not found."; return
    fi

    local cur_status
    cur_status=$(grep "^${id}," "$TASKS_FILE" | cut -d',' -f3)
    if [ "$cur_status" = "Completed" ]; then
        echo "  [INFO] Task #${id} is already completed."; return
    fi

    > "$TMP_FILE"
    while IFS= read -r line; do
        if [[ "$line" == ${id},* ]]; then
            echo "$line" | awk -F',' -v OFS=',' '{$3="Completed"; print}' >> "$TMP_FILE"
        else
            echo "$line" >> "$TMP_FILE"
        fi
    done < "$TASKS_FILE"
    cp "$TMP_FILE" "$TASKS_FILE" && rm -f "$TMP_FILE"

    echo "  [OK] Task #${id} marked as Completed."
}

# ──────────────── MAIN MENU ────────────────

show_menu() {
    echo ""
    echo "  ╔══════════════════════════════╗"
    echo "  ║      To-Do List Manager      ║"
    echo "  ╚══════════════════════════════╝"
    echo "  1) Add Task"
    echo "  2) View Tasks"
    echo "  3) Edit Task"
    echo "  4) Delete Task"
    echo "  5) Mark Task as Completed"
    echo "  6) Exit"
    echo ""
}

while true; do
    show_menu
    read -rp "  Choose an option [1-6]: " choice
    case $choice in
        1) add_task ;;
        2) view_tasks ;;
        3) edit_task ;;
        4) delete_task ;;
        5) mark_completed ;;
        6) echo "  Goodbye!"; exit 0 ;;
        *) echo "  [ERROR] Invalid option. Please choose 1-6." ;;
    esac
done
