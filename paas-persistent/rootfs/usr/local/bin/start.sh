#!/bin/sh
mkdir -p /tmp/lists /etc/app/feed
sed -i "s/__YOUR_UUID__/${APP_UUID}/g" /etc/app/core.yaml
sed -i "s/__YOUR_FEED_TOKEN__/${FEED_TOKEN}/g" /etc/app/edge.conf
: > /tmp/feed.txt
for cc in JP KR US CA VN TH MX AR AE EC HU UA RU; do
  lower=$(echo "$cc" | tr 'A-Z' 'a-z')
  echo "vless://${APP_UUID}@${PUBLIC_DOMAIN}:443?encryption=none&security=tls&sni=${PUBLIC_DOMAIN}&fp=chrome&type=ws&host=${PUBLIC_DOMAIN}&path=%2Fch%2F${lower}#${cc}-Home" >> /tmp/feed.txt
done
base64 /tmp/feed.txt | tr -d '\n' > /etc/app/feed/list.txt
for f in /etc/app/seeds/*.yaml; do
  b=$(basename "$f")
  [ -f "/tmp/lists/$b" ] || cp "$f" "/tmp/lists/$b"
done
GOMEMLIMIT=280MiB /usr/local/bin/core -d /tmp -f /etc/app/core.yaml &
GOMEMLIMIT=48MiB /usr/local/bin/refresh &
exec env GOMEMLIMIT=64MiB /usr/local/bin/edge run --config /etc/app/edge.conf --adapter caddyfile
