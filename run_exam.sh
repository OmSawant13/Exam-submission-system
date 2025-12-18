#!/bin/bash

# Main Exam Orchestrator - Starts server and spawns student processes
# OS Concept: Process Management, Process Creation, Coordination

# Configuration
LOG_FILE="exam.log"
REPORT_FILE="Report.txt"
SUBMISSIONS_FILE="Submissions.txt"
FIFO_QUEUE="submission_queue"
SERVER_PID_FILE="server.pid"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Cleanup function
cleanup() {
    echo -e "\n${YELLOW}Cleaning up...${NC}"
    
    # Stop server if running
    if [ -f "$SERVER_PID_FILE" ]; then
        SERVER_PID=$(cat "$SERVER_PID_FILE")
        if kill -0 "$SERVER_PID" 2>/dev/null; then
            kill "$SERVER_PID" 2>/dev/null
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] SYSTEM: Stopped server (PID: $SERVER_PID)" | tee -a "$LOG_FILE"
        fi
        rm -f "$SERVER_PID_FILE"
    fi
    
    # Remove lock files and directories
    rm -f *.lock
    rm -rf *.lock 2>/dev/null  # Remove lock directories
    
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] SYSTEM: Cleanup complete" | tee -a "$LOG_FILE"
}

trap cleanup EXIT INT TERM

# Initialize log file
> "$LOG_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] =========================================" | tee -a "$LOG_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] ONLINE EXAM SUBMISSION SYSTEM - START" | tee -a "$LOG_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] =========================================" | tee -a "$LOG_FILE"

# Make scripts executable
chmod +x server.sh student.sh

echo -e "${GREEN}Starting Online Exam Submission System...${NC}"
echo ""

# Start server in background
echo -e "${YELLOW}Starting server process...${NC}"
./server.sh > /dev/null 2>&1 &
SERVER_PID=$!

# Wait for server to initialize
sleep 1

# Check if server started successfully
if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    echo "ERROR: Server failed to start!"
    exit 1
fi

echo -e "${GREEN}Server started (PID: $SERVER_PID)${NC}"
echo ""

# Simulate exam scenario
echo -e "${YELLOW}Simulating exam submissions...${NC}"
echo ""

# Student submissions with different timestamps
# Format: Student submits at specific time with answer

# Store all student PIDs
ALL_STUDENT_PIDS=()

echo "Student S1 submitting at 10:00..."
(sleep 0.1; ./student.sh "S1" "Answer1: Option A") &
ALL_STUDENT_PIDS+=($!)

echo "Student S2 submitting at 10:01..."
(sleep 0.2; ./student.sh "S2" "Answer2: Option B") &
ALL_STUDENT_PIDS+=($!)

echo "Student S3 submitting at 10:02..."
(sleep 0.3; ./student.sh "S3" "Answer3: Option C") &
ALL_STUDENT_PIDS+=($!)

echo "Student S4 submitting at 10:03..."
(sleep 0.4; ./student.sh "S4" "Answer4: Option D") &
ALL_STUDENT_PIDS+=($!)

echo "Student S5 submitting at 10:04..."
(sleep 0.5; ./student.sh "S5" "Answer5: Option A") &
ALL_STUDENT_PIDS+=($!)

# Simulate simultaneous submissions (stress test)
echo ""
echo -e "${YELLOW}Simulating simultaneous submissions (stress test)...${NC}"
for i in {6..15}; do
    (sleep 0.$((i-5)); ./student.sh "S$i" "Answer$i: Option $((RANDOM % 4 + 1))") &
    ALL_STUDENT_PIDS+=($!)
done

# Wait for all student processes to complete
echo ""
echo -e "${YELLOW}Waiting for all submissions to complete...${NC}"

# Simple approach: wait fixed time (longest sleep is ~1 second, so 2 seconds is safe)
# This avoids issues with wait command and subshells
sleep 2

# Give server time to process all submissions  
sleep 2

# Generate report
echo ""
echo -e "${YELLOW}Generating report...${NC}"
./generate_report.sh

# Display results
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}EXAM SUBMISSION SYSTEM - RESULTS${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Check the following files:"
echo "  - $SUBMISSIONS_FILE (Processed submissions)"
echo "  - $LOG_FILE (Detailed log)"
echo "  - $REPORT_FILE (Metrics and analysis)"
echo ""

# Stop server
cleanup

echo -e "${GREEN}Exam system shutdown complete.${NC}"

