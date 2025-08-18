#!/bin/bash
set -e

# Wait for Chroma to be available (optional, but recommended)
until curl -s "${CHROMA_URL}" >/dev/null; do
  echo "Waiting for Chroma at ${CHROMA_URL}..."
  sleep 2
done

# Run schema initialization
python3 chroma-schema/schema.py

# Start the main app
exec uvicorn main:app --host "::" --port 5000 --workers 4