#!/usr/bin/env bash
set -e

# Ensure required directories exist
mkdir -p /.composer /run/php /var/www/html

# Set permissions for Composer home
chmod -R 777 /.composer

# Run custom command or start supervisor
if [ $# -gt 0 ]; then
    exec "$@"
else
    exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf
fi
