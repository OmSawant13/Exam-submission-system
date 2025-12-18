#!/bin/bash

# Student Process - Submits exam answers to the server
# OS Concept: Process (Student), IPC (Named Pipes), Synchronization

# Configuration
FIFO_QUEUE="submission_queue"
LOG_FILE="exam.log"
STUDENT_LOCK_DIR="student_submit.lock"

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

# Check if FIFO exists
if [ ! -p "$FIFO_QUEUE" ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: Submission queue not found!" | tee -a "$LOG_FILE"
    exit 1
fi

# Get parameters
STUDENT_ID="$1"
ANSWER="$2"

if [ -z "$STUDENT_ID" ] || [ -z "$ANSWER" ]; then
    echo "Usage: $0 <STUDENT_ID> <ANSWER>"
    exit 1
fi

# Generate submission timestamp
SUBMIT_TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
SUBMIT_EPOCH=$(date +%s)

# Log submission attempt
echo "[$SUBMIT_TIMESTAMP] STUDENT $STUDENT_ID: Attempting to submit answer: $ANSWER" | tee -a "$LOG_FILE"

# Write to FIFO with synchronization
# Format: STUDENT_ID|ANSWER|SUBMIT_TIMESTAMP
submission_data="$STUDENT_ID|$ANSWER|$SUBMIT_TIMESTAMP"

# Use file locking to ensure atomic write to FIFO
if acquire_lock "$STUDENT_LOCK_DIR"; then
    echo "$submission_data" > "$FIFO_QUEUE"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] STUDENT $STUDENT_ID: Successfully queued submission" | tee -a "$LOG_FILE"
    release_lock "$STUDENT_LOCK_DIR"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] STUDENT $STUDENT_ID: ERROR - Failed to acquire lock for submission" | tee -a "$LOG_FILE"
    exit 1
fi

exit 0

