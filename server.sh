#!/bin/bash

# Server Process - Reads submissions from FIFO queue and processes them
# OS Concept: Server Process, IPC (Named Pipes), Synchronization

# Configuration
FIFO_QUEUE="submission_queue"
SUBMISSIONS_FILE="Submissions.txt"
LOG_FILE="exam.log"
LOCK_DIR="server.lock"
SERVER_PID_FILE="server.pid"

# Lock function using mkdir (atomic operation, portable alternative to flock)
acquire_lock() {
    local lock_name="$1"
    local max_attempts=100
    local attempt=0
    
    while [ $attempt -lt $max_attempts ]; do
        if mkdir "$lock_name" 2>/dev/null; then
            return 0  # Lock acquired
        fi
        sleep 0.01  # Wait 10ms before retry
        attempt=$((attempt + 1))
    done
    return 1  # Failed to acquire lock
}

# Release lock function
release_lock() {
    local lock_name="$1"
    rmdir "$lock_name" 2>/dev/null
}

# Cleanup function
cleanup() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] SERVER: Shutting down..." | tee -a "$LOG_FILE"
    release_lock "$LOCK_DIR"
    rm -f "$SERVER_PID_FILE"
    exit 0
}

trap cleanup SIGINT SIGTERM

# Initialize
echo "$$" > "$SERVER_PID_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] SERVER: Starting server process (PID: $$)" | tee -a "$LOG_FILE"

# Create FIFO if it doesn't exist
if [ ! -p "$FIFO_QUEUE" ]; then
    mkfifo "$FIFO_QUEUE"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] SERVER: Created FIFO queue: $FIFO_QUEUE" | tee -a "$LOG_FILE"
fi

# Initialize Submissions.txt
> "$SUBMISSIONS_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] SERVER: Initialized $SUBMISSIONS_FILE" | tee -a "$LOG_FILE"

# Counter for processed submissions
PROCESSED_COUNT=0

echo "[$(date '+%Y-%m-%d %H:%M:%S')] SERVER: Ready to process submissions (Round Robin order)..." | tee -a "$LOG_FILE"
echo "SERVER: Listening on $FIFO_QUEUE..." 

# Main processing loop - Round Robin
# Open FIFO for reading (this will block until data is available)
exec 3< "$FIFO_QUEUE"

while true; do
    # Read from FIFO (blocking read - maintains order)
    # This will block until data is available or FIFO is closed
    if read -r submission_data <&3 2>/dev/null; then
        # Increment counter outside subshell so it persists
        PROCESSED_COUNT=$((PROCESSED_COUNT + 1))
        
        # Acquire lock before writing to Submissions.txt
        if acquire_lock "$LOCK_DIR"; then
            timestamp=$(date '+%Y-%m-%d %H:%M:%S')
            
            # Parse submission data (format: STUDENT_ID|ANSWER|SUBMIT_TIMESTAMP)
            IFS='|' read -r student_id answer submit_timestamp <<< "$submission_data"
            
            # Write to Submissions.txt with lock protection
            echo "[$timestamp] Student $student_id submitted at $submit_timestamp | Answer: $answer" >> "$SUBMISSIONS_FILE"
            
            # Log the processing
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] SERVER: Processed submission #$PROCESSED_COUNT from Student $student_id (Original time: $submit_timestamp)" | tee -a "$LOG_FILE"
            
            # Release lock
            release_lock "$LOCK_DIR"
        else
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] SERVER: ERROR - Failed to acquire lock for submission" | tee -a "$LOG_FILE"
        fi
    else
        # EOF reached (all writers closed) or read failed
        # Check if FIFO still exists and has writers
        # If not, we can exit, but for safety, just continue waiting
        # The run_exam.sh script will kill this server when done
        sleep 0.1
    fi
done

# Close file descriptor
exec 3<&-

