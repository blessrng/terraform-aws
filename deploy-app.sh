#!/bin/bash
set -euo pipefail

NEW_IMAGE="${1:?Usage: deploy-app.sh IMAGE}"

CONTAINER_NAME="web"
PORT_MAPPING="8080:8000"

echo "Pulling image: $NEW_IMAGE"
docker pull "$NEW_IMAGE"

OLD_IMAGE=""
if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    OLD_IMAGE=$(docker inspect \
        --format '{{.Config.Image}}' \
        "$CONTAINER_NAME")

    echo "Previous image: $OLD_IMAGE"
    docker stop "$CONTAINER_NAME"
    docker rm "$CONTAINER_NAME"
fi

echo "Starting new container"

if ! docker run -d \
    --restart unless-stopped \
    --name "$CONTAINER_NAME" \
    -p "$PORT_MAPPING" \
    "$NEW_IMAGE"; then
    echo "Failed to start new container"
else
    echo "Container created successfully"
fi

echo "Checking application health"

HEALTHY=false

for attempt in 1 2 3 4 5; do
    if curl --fail --silent http://127.0.0.1:8080/health; then
        HEALTHY=true
        break
    fi
    sleep 2
done

if [ "$HEALTHY" = true ]; then
    echo "Deployment successful"
    exit 0
fi

echo "Health check failed"

docker stop "$CONTAINER_NAME" || true
docker rm "$CONTAINER_NAME" || true

if [ -n "$OLD_IMAGE" ]; then
    echo "Rolling back to $OLD_IMAGE"

    docker run -d \
        --restart unless-stopped \
        --name "$CONTAINER_NAME" \
        -p "$PORT_MAPPING" \
        "$OLD_IMAGE"
fi

exit 1