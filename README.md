# Smart Resource & Process Manager

An interactive **Operating Systems** simulation suite written in **Bash**, implementing core OS resource management algorithms with tabular outputs, ASCII visualizations, and algorithm comparisons.

## Features

1. **Process Management (`process.sh`)**
   - Create processes manually or generate random processes
   - Display Process Control Block (PCB) table (`PID`, `AT`, `BT`, `Priority`)

2. **CPU Scheduling (`scheduling.sh`)**
   - **FCFS** (First Come First Served)
   - **SJF** (Shortest Job First, Non-preemptive)
   - **Priority** (Non-preemptive)
   - **Round Robin** (Preemptive with configurable Time Quantum)
   - **SRTF** (Shortest Remaining Time First, Preemptive)
   - ASCII **Gantt Chart** for every algorithm
   - **Compare ALL**: side-by-side comparison of Average Waiting Time, Turnaround Time, Response Time, and Context Switches

3. **Deadlock Avoidance — Banker's Algorithm (`deadlock.sh`)**
   - Load textbook sample or custom `Allocation`, `Max`, and `Available` matrices
   - Compute `Need` matrix (`Need = Max - Allocation`)
   - **Safety Algorithm** to detect Safe State & print Safe Sequence (or Unsafe State warning)
   - **Resource Request Algorithm** with automatic safe-check & rollback if unsafe

4. **Disk Scheduling (`disk.sh`)**
   - Manual, random, or textbook sample request queue
   - **FCFS**, **SSTF**, **SCAN** (Elevator), and **C-SCAN** (Circular)
   - Total Head Movement, Average Seek Length, and ASCII head-movement track diagram
   - **Compare ALL** across all 4 disk algorithms

## Project Structure

```text
smart-resource-process-manager/
├── main.sh          # Main menu, file checks, SIGINT trap, module loader
├── run.sh           # Single-command launcher
├── utils.sh         # Shared input validation (read_int), formatting (center), pause
├── process.sh       # Process creation & PCB table
├── scheduling.sh    # CPU scheduling algorithms, Gantt chart & comparison
├── deadlock.sh      # Banker's Algorithm (Safety & Resource Request)
├── disk.sh          # Disk scheduling algorithms, ASCII graph & comparison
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
