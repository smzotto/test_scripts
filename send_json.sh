#!/bin/bash

# === Configuration ===
INPUT_FOLDER="./json_files"      # Folder containing JSON/text files
URL="https://example.com/endpoint"  # URL to send each file to
OUTPUT_LOG="./responses.log"     # File where responses will be stored

# Create log file if it doesn't exist
touch "$OUTPUT_LOG"

# Loop through all JSON or text files
for file in "$INPUT_FOLDER"/*.json "$INPUT_FOLDER"/*.txt; do
    # Skip if no files match
    [ -e "$file" ] || continue

    echo "Sending file: $file"

    # Send file and capture response + status code
    RESPONSE=$(curl -s -w "\nHTTP_STATUS:%{http_code}" \
        -H "Content-Type: application/json" \
        -d @"$file" \
        "$URL")

    # Extract status code
    HTTP_STATUS=$(echo "$RESPONSE" | sed -n 's/HTTP_STATUS://p')
    BODY=$(echo "$RESPONSE" | sed '/HTTP_STATUS:/d')

    # Log results
    {
        echo "=== $(date) ==="
        echo "File: $file"
        echo "Status: $HTTP_STATUS"
        echo "Response: $BODY"
        echo
    } >> "$OUTPUT_LOG"

    echo "Response logged."
done

echo "Done."
