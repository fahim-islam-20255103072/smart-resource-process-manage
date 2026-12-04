#!/bin/bash
# run.sh : Single-command launcher for Smart Resource & Process Manage

cd "$(dirname "$0")" || exit 1
chmod +x *.sh 2>/dev/null || true
exec bash main.sh
