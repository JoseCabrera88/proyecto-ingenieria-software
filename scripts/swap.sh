#!/bin/bash

# Blue-Green Deployment Swap Script
# Usage: ./scripts/swap.sh [blue|green]

TARGET=${1:-green}
NGINX_CONF="./nginx/blue-green.conf"

if [ "$TARGET" != "blue" ] && [ "$TARGET" != "green" ]; then
  echo "Usage: ./swap.sh [blue|green]"
  exit 1
fi

echo "Checking $TARGET environment..."
HEALTH_URL="http://localhost:$([ "$TARGET" = "blue" ] && echo "3001" || echo "3002")/health"
STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$HEALTH_URL")

if [ "$STATUS" != "200" ]; then
  echo "ERROR: $TARGET environment is not healthy (HTTP $STATUS)"
  echo "Aborting swap to prevent downtime."
  exit 1
fi

echo "$TARGET is healthy. Performing swap..."

# Update Nginx upstream
cat > "$NGINX_CONF" <<EOF
upstream backend_active {
    server ${TARGET}:3000;
}

server {
    listen 80;
    server_name localhost;

    location / {
        proxy_pass http://backend_active;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_cache_bypass \$http_upgrade;
    }
}
EOF

# Reload Nginx
docker-compose -f docker-compose.blue-green.yml exec nginx nginx -s reload

echo "Swap completed! Traffic now routes to: $TARGET"
