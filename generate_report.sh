#!/bin/bash

# Report Generator - Analyzes submissions and generates metrics
# OS Concept: Data Analysis, File Processing

LOG_FILE="exam.log"
SUBMISSIONS_FILE="Submissions.txt"
REPORT_FILE="Report.txt"

# Initialize report
> "$REPORT_FILE"

echo "========================================" >> "$REPORT_FILE"
echo "ONLINE EXAM SUBMISSION SYSTEM - REPORT" >> "$REPORT_FILE"
echo "Generated: $(date '+%Y-%m-%d %H:%M:%S')" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# Count total submission attempts
TOTAL_ATTEMPTS=$(grep -c "STUDENT.*Attempting to submit" "$LOG_FILE" 2>/dev/null || echo "0")

# Count successful submissions (queued)
SUCCESSFUL_QUEUED=$(grep -c "Successfully queued submission" "$LOG_FILE" 2>/dev/null || echo "0")

# Count processed submissions
PROCESSED=$(grep -c "Processed submission" "$LOG_FILE" 2>/dev/null || echo "0")

# Count entries in Submissions.txt
FINAL_SUBMISSIONS=$(wc -l < "$SUBMISSIONS_FILE" 2>/dev/null | tr -d ' ' || echo "0")

# Calculate success rate
if [ "$TOTAL_ATTEMPTS" -gt 0 ]; then
    if command -v bc >/dev/null 2>&1; then
        SUCCESS_RATE=$(echo "scale=2; ($PROCESSED / $TOTAL_ATTEMPTS) * 100" | bc)
    else
        # Fallback calculation using awk
        SUCCESS_RATE=$(awk "BEGIN {printf \"%.2f\", ($PROCESSED / $TOTAL_ATTEMPTS) * 100}")
    fi
else
    SUCCESS_RATE=0
fi

# Extract submission details
echo "METRICS" >> "$REPORT_FILE"
echo "-------" >> "$REPORT_FILE"
echo "Total Submission Attempts: $TOTAL_ATTEMPTS" >> "$REPORT_FILE"
echo "Successfully Queued: $SUCCESSFUL_QUEUED" >> "$REPORT_FILE"
echo "Processed by Server: $PROCESSED" >> "$REPORT_FILE"
echo "Final Submissions Stored: $FINAL_SUBMISSIONS" >> "$REPORT_FILE"
echo "Submission Success Rate: ${SUCCESS_RATE}%" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# Timestamp order analysis
echo "TIMESTAMP ORDER ANALYSIS" >> "$REPORT_FILE"
echo "------------------------" >> "$REPORT_FILE"
if [ -f "$SUBMISSIONS_FILE" ] && [ -s "$SUBMISSIONS_FILE" ]; then
    echo "Submissions processed in order:" >> "$REPORT_FILE"
    cat "$SUBMISSIONS_FILE" >> "$REPORT_FILE"
else
    echo "No submissions found." >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"

# Process synchronization analysis
echo "SYNCHRONIZATION ANALYSIS" >> "$REPORT_FILE"
echo "------------------------" >> "$REPORT_FILE"
if [ "$PROCESSED" -eq "$TOTAL_ATTEMPTS" ] && [ "$PROCESSED" -eq "$FINAL_SUBMISSIONS" ]; then
    echo "✓ All submissions processed successfully" >> "$REPORT_FILE"
    echo "✓ No submissions lost" >> "$REPORT_FILE"
    echo "✓ Synchronization maintained" >> "$REPORT_FILE"
else
    echo "⚠ Warning: Submission count mismatch detected" >> "$REPORT_FILE"
    echo "  - Attempts: $TOTAL_ATTEMPTS" >> "$REPORT_FILE"
    echo "  - Processed: $PROCESSED" >> "$REPORT_FILE"
    echo "  - Stored: $FINAL_SUBMISSIONS" >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"

# OS Concepts demonstrated
echo "OS CONCEPTS DEMONSTRATED" >> "$REPORT_FILE"
echo "------------------------" >> "$REPORT_FILE"
echo "1. Process Management:" >> "$REPORT_FILE"
echo "   - Server Process: Reads from queue" >> "$REPORT_FILE"
echo "   - Student Processes: Submit answers concurrently" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "2. Inter-Process Communication (IPC):" >> "$REPORT_FILE"
echo "   - Named Pipes (FIFO): submission_queue" >> "$REPORT_FILE"
echo "   - Shared Buffer: FIFO acts as submission queue" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "3. Synchronization:" >> "$REPORT_FILE"
echo "   - File Locking (flock): Prevents race conditions" >> "$REPORT_FILE"
echo "   - Atomic Operations: Ensures data integrity" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "4. Round Robin Processing:" >> "$REPORT_FILE"
echo "   - FIFO maintains submission order" >> "$REPORT_FILE"
echo "   - Server processes in timestamp order" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# Display report
cat "$REPORT_FILE"

