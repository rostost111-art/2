#!/usr/bin/env bash
# process_task.sh
# Виконання завдань з процесами (п.1 і п.2)
# Під Ubuntu 20.04/22.04/24.04

CONFIG_FILE="$HOME/.proc_config"
SNAPSHOT_FILE="$HOME/process_snapshot.txt"

# -------------------------------
# Функція для динамічного моніторингу процесів
# -------------------------------
show_dynamic_processes() {
    clear
    echo "===== [1] Динамічний список процесів ====="
    echo "Оновлення кожні 3 секунди (Ctrl+C для виходу)"
    echo
    echo "Використовується команда 'top' у режимі сортування за пам’яттю."
    echo "------------------------------------------"
    sleep 2

    # Використання top у режимі сортування за пам’яттю (Shift+M)
    top -o %MEM
}

# -------------------------------
# Завершення процесу
# -------------------------------
kill_process() {
    read -p "Введіть PID процесу, який потрібно завершити: " pid
    if ps -p "$pid" > /dev/null 2>&1; then
        kill "$pid" && echo "Процес $pid завершено." || echo "Не вдалося завершити процес."
    else
        echo "Процес з PID=$pid не знайдено."
    fi
}

# -------------------------------
# Збереження конфігурації
# -------------------------------
save_config() {
    echo "sort=memory" > "$CONFIG_FILE"
    echo "refresh_rate=3" >> "$CONFIG_FILE"
    echo "theme=light" >> "$CONFIG_FILE"
    echo "Конфігурацію збережено у $CONFIG_FILE"
}

# -------------------------------
# Вивід збереженої конфігурації
# -------------------------------
show_config() {
    if [[ -f "$CONFIG_FILE" ]]; then
        echo "===== Вміст збереженої конфігурації ====="
        cat "$CONFIG_FILE"
    else
        echo "Файл конфігурації ще не створений."
    fi
}

# -------------------------------
# Статичний знімок N процесів
# -------------------------------
snapshot_processes() {
    read -p "Введіть кількість процесів (N): " N
    echo "===== [2] Статичний знімок $N процесів ====="
    echo "PID | PPID | USER | STAT | START | ELAPSED | CMD"
    echo "-----------------------------------------------"

    ps -eo pid,ppid,user,stat,lstart,etime,cmd --sort=lstart | head -n "$((N+1))" | tee "$SNAPSHOT_FILE"

    echo
    echo "Результат збережено у файл: $SNAPSHOT_FILE"
}

# -------------------------------
# Меню користувача
# -------------------------------
while true; do
    echo
    echo "============== МЕНЮ =============="
    echo "1) Вивести динамічний список процесів"
    echo "2) Завершити процес (kill)"
    echo "3) Зберегти конфігурацію"
    echo "4) Показати вміст конфігурації"
    echo "5) Статичний знімок N процесів"
    echo "0) Вихід"
    echo "=================================="
    read -p "Ваш вибір: " choice

    case $choice in
        1) show_dynamic_processes ;;
        2) kill_process ;;
        3) save_config ;;
        4) show_config ;;
        5) snapshot_processes ;;
        0) echo "Вихід..."; exit 0 ;;
        *) echo "Невірний вибір." ;;
    esac
done
