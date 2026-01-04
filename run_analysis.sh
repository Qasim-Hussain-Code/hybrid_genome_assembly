#!/bin/bash

# Create logs directory
mkdir -p logs

# Set log files
ERROR_LOG="logs/errors_$(date +%Y%m%d_%H%M%S).log"
FULL_LOG="logs/full_$(date +%Y%m%d_%H%M%S).log"

echo "Starting analysis at $(date)" | tee -a "$FULL_LOG"
echo "Error log: $ERROR_LOG"
echo "Full log: $FULL_LOG"

# Run analysis.sh and capture output
bash analysis.sh 2>&1 | tee -a "$FULL_LOG"

# Extract errors to separate file
grep -i "error\|failed\|cannot\|not found\|exception\|traceback\|fatal" "$FULL_LOG" > "$ERROR_LOG"

echo ""
echo "========================================"
echo "Analysis completed at $(date)"
echo "========================================"
echo "Full log saved to: $FULL_LOG"
echo "Errors saved to: $ERROR_LOG"
echo ""
echo "Error summary:"
echo "----------------------------------------"
cat "$ERROR_LOG"
