#!/bin/bash

# Quick test script to verify the system works

echo "Testing Online Exam Submission System..."
echo ""

# Clean up any existing files
rm -f submission_queue *.lock server.pid Submissions.txt exam.log Report.txt

# Make scripts executable
chmod +x *.sh

# Test 1: Start server
echo "Test 1: Starting server..."
./server.sh > /dev/null 2>&1 &
SERVER_PID=$!
sleep 1

if kill -0 "$SERVER_PID" 2>/dev/null; then
    echo "✓ Server started successfully (PID: $SERVER_PID)"
else
    echo "✗ Server failed to start"
    exit 1
fi

# Test 2: Submit from student
echo ""
echo "Test 2: Student S1 submitting..."
./student.sh "S1" "Answer: Option A"
sleep 1

# Test 3: Check if submission was processed
if [ -f "Submissions.txt" ] && grep -q "Student S1" "Submissions.txt"; then
    echo "✓ Submission processed successfully"
else
    echo "✗ Submission not found in Submissions.txt"
fi

# Test 4: Multiple students
echo ""
echo "Test 3: Multiple students submitting..."
./student.sh "S2" "Answer: Option B" &
./student.sh "S3" "Answer: Option C" &
./student.sh "S4" "Answer: Option D" &
wait
sleep 2

# Test 5: Check log file
if [ -f "exam.log" ]; then
    LOG_LINES=$(wc -l < exam.log)
    echo "✓ Log file created with $LOG_LINES entries"
else
    echo "✗ Log file not created"
fi

# Test 6: Generate report
echo ""
echo "Test 4: Generating report..."
./generate_report.sh > /dev/null 2>&1

if [ -f "Report.txt" ]; then
    echo "✓ Report generated successfully"
    echo ""
    echo "Report preview:"
    head -20 Report.txt
else
    echo "✗ Report not generated"
fi

# Cleanup
echo ""
echo "Cleaning up..."
kill "$SERVER_PID" 2>/dev/null
rm -f submission_queue *.lock server.pid

echo ""
echo "Test complete!"

