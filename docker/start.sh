#!/bin/sh
set -e

# Render provides PORT at runtime; 10000 is its documented default.
PORT_VALUE="${PORT:-10000}"

php artisan migrate --force --no-interaction

# PHP's Apache module requires prefork; disable any conflicting MPM first.
a2dismod mpm_event 2>/dev/null || true
a2enmod mpm_prefork

sed -i "s/Listen 80/Listen ${PORT_VALUE}/" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${PORT_VALUE}>/" /etc/apache2/sites-available/000-default.conf

exec apache2-foreground
