#!/bin/sh

# Make sure the webroot exists
mkdir -p /var/www/certbot
mkdir -p /etc/letsencrypt

# First-time issue if needed
if [ ! -f /etc/letsencrypt/live/local.agentic.com/fullchain.pem ]; then
  echo ">>> Initial certificate issuance"
  certbot certonly --webroot --webroot-path=/var/www/certbot \
    --email agentic@gmail.com --agree-tos --no-eff-email \
    -d local.agentic.com

fi

# Start renewal loop
while true; do
  echo ">>> Running certbot renew..."
  certbot renew
  echo ">>> Touching reload signal"
  touch /var/www/certbot/reload_nginx
  sleep 12h
done