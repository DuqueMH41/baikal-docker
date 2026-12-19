#!/bin/sh
set -e

echo "Baikal entrypoint starting..."

mkdir -p /var/www/baikal/config /var/www/baikal/Specific

echo "Fixing permissions..."
chown -R www-data:www-data /var/www/baikal/config /var/www/baikal/Specific || true

if [ ! -f /var/www/baikal/config/baikal.yaml ] && [ ! -f /var/www/baikal/config/baikal.base.php ]; then
    echo "Warning: no Baikal config file found in /var/www/baikal/config (check volume mount or run /admin setup)."
fi

echo "Starting Apache..."
exec apache2-foreground
