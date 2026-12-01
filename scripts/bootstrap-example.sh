#!/usr/bin/env bash
# RECONSTRUCTION / OPTIONAL EXAMPLE ONLY.
# The user's exact historical EC2 user-data script was not available.
# This example creates a basic static endpoint using Apache on Ubuntu.
# Requires an instance with permitted outbound apt access, private networking,
# and a correctly scoped ALB->EC2 TCP/80 security group rule.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y apache2
mkdir -p /var/www/html/api
cat > /var/www/html/api/status.json <<'JSON'
{"service":"BonTech-WAF-demo","status":"ok"}
JSON
systemctl enable apache2
systemctl restart apache2
curl --fail --silent --show-error http://localhost/api/status.json
# In production use TLS at the load balancer, least-privilege IAM, and a proper
# deployed application. Test healthy target before enabling WAF path block.
