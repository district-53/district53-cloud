#!/bin/bash
set -euo pipefail

# SSM Agent is pre-installed on Ubuntu AMIs, just update it
snap refresh amazon-ssm-agent || snap install amazon-ssm-agent --classic

# Verify status
systemctl status snap.amazon-ssm-agent.amazon-ssm-agent.service --no-pager || true
