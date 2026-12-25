#!/bin/bash

set -e

MIHOMO_VERSION="1.19.36"

ARCH="${1:-$(uname -m)}"

case "$ARCH" in
    x86_64) MIHOMO_RELEASE_FILENAME="mihomo-linux-amd64-v2-v${MIHOMO_VERSION}.gz" ;;
    aarch64) MIHOMO_RELEASE_FILENAME="mihomo-linux-arm64-v${MIHOMO_VERSION}.gz" ;;
    armv7l|armv7) MIHOMO_RELEASE_FILENAME="mihomo-linux-armv7-v${MIHOMO_VERSION}.gz" ;;
    *) echo "Unsupported architecture: $ARCH"; exit 1 ;;
esac

MIHOMO_URL="https://github.com/MetaCubeX/mihomo/releases/download/v${MIHOMO_VERSION}/${MIHOMO_RELEASE_FILENAME}"
METADB_URL="https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/geoip.metadb"
GEOSITE_URL="https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/geosite.dat"
WEBUI_URL="https://github.com/MetaCubeX/metacubexd/archive/refs/heads/gh-pages.zip"

APP_DIR="./app"
RES_DIR="$APP_DIR/res"

mkdir -p "$RES_DIR"

echo "====> [1/4] Downloading geoip database."
curl -L -o "$RES_DIR/geoip.metadb" "$METADB_URL"

echo "====> [2/4] Downloading geosite database."
curl -L -o "$RES_DIR/geosite.dat" "$GEOSITE_URL"

echo "====> [3/4] Downloading mihomo core binary."
curl -L -o "$APP_DIR/mihomo.gz" "$MIHOMO_URL"
gzip -d -c "$APP_DIR/mihomo.gz" > "$APP_DIR/mihomo"
rm -f "$APP_DIR/mihomo.gz"

echo "====> [4/4] Downloading web ui files."
curl -L -o "$RES_DIR/ui.zip" "$WEBUI_URL"
unzip -q "$RES_DIR/ui.zip" -d "$RES_DIR"
EXTRACTED_UI_DIR=$(find "$RES_DIR" -maxdepth 1 -mindepth 1 -type d | head -n 1)
mv "$EXTRACTED_UI_DIR" "$RES_DIR/WEBUI"
rm -f "$RES_DIR/ui.zip"

echo "====> Pre-build process completed successfully."
