# Online Exam Submission System - Case Study 68

## Overview
This system demonstrates Inter-Process Communication (IPC) concepts using shell scripting. Students submit exam answers simultaneously through an online portal, and submissions are queued and stored securely on the server.

## OS Concepts Mapped

### 1. **Process Management**
- **Server Process**: `server.sh` - Main process that reads and processes submissions
- **Student Processes**: `student.sh` - Multiple concurrent processes submitting answers
- **Process Creation**: Background jobs (`&`) and process spawning

### 2. **Inter-Process Communication (IPC)**
- **Named Pipes (FIFO)**: `submission_queue` - Acts as shared buffer
- **Message Passing**: Students write to FIFO, server reads from FIFO
- **Shared Buffer**: FIFO maintains submission order (Round Robin)

### 3. **Synchronization**
- **File Locking**: `flock` command prevents race conditions
- **Mutual Exclusion**: Lock files ensure atomic operations
- **Prevents Data Loss**: Synchronization guarantees no overwrites

### 4. **Round Robin Processing**
- FIFO maintains first-in-first-out order
- Server processes submissions in timestamp order
- Fairness and integrity maintained

## File Structure

```
.
├── server.sh           # Server process (reads from queue)
├── student.sh          # Student process (submits answers)
├── run_exam.sh         # Main orchestrator
├── generate_report.sh  # Report generator
├── Submissions.txt     # Final processed submissions (generated)
├── exam.log           # Detailed operation log (generated)
├── Report.txt         # Metrics and analysis (generated)
└── README.md          # This file
```

## How to Run

1. **Make scripts executable:**
   ```bash
   chmod +x *.sh
   ```

2. **Run the exam system:**
   ```bash
   ./run_exam.sh
   ```

3. **Check outputs:**
   - `Submissions.txt` - All processed submissions with timestamps
   - `exam.log` - Detailed log of all operations
   - `Report.txt` - Metrics including success rate

## Manual Testing

### Start server manually:
```bash
./server.sh
```

### Submit from different terminals (simulating students):
```bash
# Terminal 1
./student.sh S1 "Answer: Option A"

# Terminal 2
./student.sh S2 "Answer: Option B"

# Terminal 3
./student.sh S3 "Answer: Option C"
```

## Key Features

1. **Prevents Loss of Submissions**
   - File locking ensures atomic writes
   - FIFO guarantees message delivery
   - Server processes all queued submissions

2. **Maintains Timestamp Order (Round Robin)**
   - FIFO maintains submission order
   - Server processes in sequence
   - Timestamps preserved

3. **Synchronization**
   - `flock` prevents concurrent write conflicts
   - Lock files ensure mutual exclusion
   - No race conditions

## Metrics Tracked

- **Submission Success Rate**: Percentage of successful submissions
- **Total Attempts**: Number of submission attempts
- **Processed Count**: Submissions successfully processed
- **Timestamp Order**: Verification of order maintenance

## Viva Points

1. **Process vs Thread**: These are separate processes (not threads)
2. **IPC Mechanism**: Named pipes (FIFO) for communication
3. **Synchronization**: File locking using `flock`
4. **Shared Buffer**: FIFO acts as bounded buffer
5. **Round Robin**: FIFO maintains order automatically
6. **Race Conditions**: Without locks, submissions could overwrite
7. **Process Coordination**: Server and students coordinate via FIFO

## Cleanup

The system automatically cleans up:
- Lock files
- Server process
- Temporary files

Manual cleanup:
```bash
rm -f submission_queue *.lock server.pid
```

