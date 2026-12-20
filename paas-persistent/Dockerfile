FROM golang:1.23-alpine AS refreshbuild
WORKDIR /src
COPY refresh/ ./
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /refresh .

FROM python:3.12-alpine AS seeds
WORKDIR /work
COPY scripts/build_seeds.py ./
RUN python3 build_seeds.py --countries JP,KR,US,CA,VN,TH,MX,AR,AE,EC,HU,UA,RU --max-per-country 4 --out /seeds && ls -l /seeds

FROM alpine:3.20
RUN apk add --no-cache ca-certificates curl gzip && curl -fsSL -o /tmp/core.gz https://github.com/MetaCubeX/mihomo/releases/download/v1.19.33/mihomo-linux-amd64-gvisor-v1.19.33.gz && gzip -dc /tmp/core.gz > /usr/local/bin/core && curl -fsSL -o /usr/local/bin/edge "https://caddyserver.com/api/download?os=linux&arch=amd64" && chmod +x /usr/local/bin/core /usr/local/bin/edge && rm -f /tmp/core.gz
COPY rootfs/ /
COPY --from=refreshbuild /refresh /usr/local/bin/refresh
COPY --from=seeds /seeds/ /etc/app/seeds/
RUN chmod +x /usr/local/bin/start.sh /usr/local/bin/core /usr/local/bin/edge /usr/local/bin/refresh && mkdir -p /etc/app/feed /tmp/lists
EXPOSE 8080
CMD ["/bin/sh", "/usr/local/bin/start.sh"]
