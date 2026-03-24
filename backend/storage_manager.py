import json
import os
import sys
from datetime import datetime

DATA_FILE = "tasks.json"

def load_tasks():
    if os.path.exists(DATA_FILE):
        with open(DATA_FILE, "r") as f:
            try:
                return json.load(f)
            except json.JSONDecodeError:
                return {}
    return {}

def save_tasks(tasks):
    with open(DATA_FILE, "w") as f:
        json.dump(tasks, f, indent=4)

def update_today_task(task_lines):
    tasks = load_tasks()
    today = datetime.today().strftime("%Y-%m-%d")
    tasks[today] = task_lines
    save_tasks(tasks)
    return True

if __name__ == "__main__":
    if len(sys.argv) > 1:
        command = sys.argv[1]
        if command == "get_today":
            tasks = load_tasks()
            today = datetime.today().strftime("%Y-%m-%d")
            print(json.dumps(tasks.get(today, [])))
        elif command == "save_today":
            lines = sys.argv[2:]
            if update_today_task(lines):
                print("SUCCESS")
        elif command == "get_history":
            print(json.dumps(load_tasks()))
