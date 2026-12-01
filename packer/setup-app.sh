#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y docker.io

sudo systemctl enable docker
sudo systemctl start docker

sudo docker pull "$APP_IMAGE"

sudo tee /etc/systemd/system/terraform-lab-app.service > /dev/null <<EOF
[Unit]
Description=Terraform Lab Docker Application
Requires=docker.service
After=docker.service

[Service]
Type=simple
ExecStartPre=-/usr/bin/docker rm -f terraform-lab-app
ExecStart=/usr/bin/docker run --pull=never --name terraform-lab-app -p 8080:8000 $APP_IMAGE
ExecStop=/usr/bin/docker stop terraform-lab-app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable terraform-lab-app.service