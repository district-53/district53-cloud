#!/bin/bash

set -euo pipefail

VERSION=18

apt update
apt install -y "postgresql-${VERSION}" "postgresql-client-${VERSION}" python3-psycopg2

systemctl stop postgresql
systemctl disable postgresql
