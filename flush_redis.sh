#!/usr/bin/env bash
# Flushes all C.A.C.C.A. counters from Redis.
# Usage: ./flush_redis.sh [container_name_or_id]
#
# If no argument is given, the script auto-detects the running Redis container.

set -e

if [ -n "$1" ]; then
    CONTAINER="$1"
else
    CONTAINER=$(docker ps --filter "ancestor=redis:alpine" --format "{{.Names}}" | head -1)
    if [ -z "$CONTAINER" ]; then
        echo "ERROR: no running Redis container found. Start the stack first, or pass the container name as argument."
        exit 1
    fi
fi

echo "Flushing Redis in container: $CONTAINER"
docker exec "$CONTAINER" redis-cli FLUSHALL
echo "Done – all counters reset."
