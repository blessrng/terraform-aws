#!/bin/bash
set -e

mkdir -p /usr/local/bin

# Ensure the SSM Agent is running
if snap list amazon-ssm-agent >/dev/null 2>&1; then
    snap start amazon-ssm-agent
else
    apt-get update
    apt-get install -y amazon-ssm-agent
    systemctl enable --now amazon-ssm-agent
fi

apt-get update
apt-get install -y docker.io
systemctl enable --now docker

docker run \
  -d \
  --restart unless-stopped \
  --name web \
  -p 8080:8000 \
  ghcr.io/blessrng/terraform-aws:f768280423830780d626074f9dfdfc6904b389f1

cat > /usr/local/bin/deploy-app.sh <<'DEPLOY_SCRIPT'
${deploy_script}
DEPLOY_SCRIPT

chmod 755 /usr/local/bin/deploy-app.sh