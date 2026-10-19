#!/bin/bash
set -e

apt-get update
apt-get install -y docker.io
systemctl enable --now docker

if docker container inspect web >/dev/null 2>&1; then
    docker start web
else
    docker run -d \
        --restart unless-stopped \
        --name web \
        -p 8080:80 \
        nginx:stable
fi