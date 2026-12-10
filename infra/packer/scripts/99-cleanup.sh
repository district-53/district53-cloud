#!/bin/bash
set -euo pipefail

# Remove temporary files
rm -rf /tmp/*

# Clear apt cache
apt-get clean
apt-get autoclean
apt-get autoremove -y

# Clear logs
find /var/log -type f -name "*.log" -exec truncate -s 0 {} \;
rm -rf /var/log/*.gz

# Clear bash history
cat /dev/null > ~/.bash_history
history -c

# Clear cloud-init logs
cloud-init clean --logs --machine-id
