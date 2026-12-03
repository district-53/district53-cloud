#!/bin/bash
set -euo pipefail

# SSM Agent is pre-installed on Ubuntu AMIs, just update it
sudo snap refresh amazon-ssm-agent || sudo snap install amazon-ssm-agent --classic

# Verify status
sudo systemctl status snap.amazon-ssm-agent.amazon-ssm-agent.service --no-pager || true
