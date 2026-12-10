#!/bin/bash
set -euo pipefail

# Update package lists
apt update

# Upgrade all packages
apt upgrade -y

# Install essential packages
apt install -y \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release

# Set timezone to UTC
timedatectl set-timezone UTC
