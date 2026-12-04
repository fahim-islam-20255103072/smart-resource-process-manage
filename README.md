# Smart Resource & Process Manager

An interactive **Operating Systems** simulation tool written in **Bash**, focused on **Process Management** and **CPU Scheduling** with PCB tables, ASCII Gantt Charts, and side-by-side algorithm comparison.

## Features

1. **Process Management (`process.sh`)**
   - Create processes manually or generate random processes
   - Display Process Control Block (PCB) table (`PID`, `AT`, `BT`, `Priority`)

2. **CPU Scheduling (`scheduling.sh`)**
   - **FCFS** (First Come First Served)
   - **SJF** (Shortest Job First, Non-preemptive)
   - **Priority** (Non-preemptive, `1` = highest priority)
   - **Round Robin** (Preemptive with configurable Time Quantum `1-20`)
   - **SRTF** (Shortest Remaining Time First, Preemptive)
   - ASCII **Gantt Chart** for every algorithm
   - **Compare ALL**: side-by-side table comparing Average Waiting Time (`Avg WT`), Average Turnaround Time (`Avg TAT`), Average Response Time (`Avg RT`), and Context Switches

## Project Structure

```text
smart-resource-process-manager/
├── main.sh          # Main menu, file checks, SIGINT trap, module loader
├── run.sh           # Single-command launcher
├── utils.sh         # Shared input validation (read_int), formatting (center), pause
├── process.sh       # Process creation & PCB table
├── scheduling.sh    # CPU scheduling algorithms, Gantt chart & Compare ALL
└── README.md
```

## How to Run

### Linux / macOS / WSL / Git Bash (Windows)
```bash
bash run.sh
```
Or directly:
```bash
chmod +x *.sh
./main.sh
```

> **Requirements:** Bash and standard Unix utilities (`awk`, `sort`).
