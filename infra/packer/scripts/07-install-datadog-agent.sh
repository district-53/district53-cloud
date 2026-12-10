#!/bin/bash

set -euo pipefail

curl -fsSL -o /tmp/install_dd.sh https://install.datadoghq.com/scripts/install_script_agent7.sh

export DD_INSTALL_ONLY=true
export DD_API_KEY=placeholder
export DD_SITE="datadoghq.eu"
export DD_AGENT_MAJOR_VERSION=7

chmod +x /tmp/install_dd.sh
cd /tmp
./install_dd.sh

systemctl stop datadog-agent || true
systemctl disable datadog-agent
rm -rf /opt/datadog-agent/run/*
rm -f /tmp/install_dd.sh
