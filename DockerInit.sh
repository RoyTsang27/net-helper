#!/bin/sh
set -e
# $1 is Docker's TARGETARCH and $2 its TARGETVARIANT (v6/v7 on arm). The
# platform names match the release archives and the mtg-multi packages.
case $1 in
    amd64 | "")
        PLATFORM="amd64"
        ;;
    arm64 | armv8 | aarch64)
        PLATFORM="arm64"
        ;;
    arm | arm32 | armv7)
        PLATFORM="armv7"
        if [ "$2" = "v6" ]; then
            PLATFORM="armv6"
        fi
        ;;
    armv6)
        PLATFORM="armv6"
        ;;
    386 | i386)
        PLATFORM="386"
        ;;
    *)
        echo "DockerInit: unsupported architecture '$1'" >&2
        exit 1
        ;;
esac
case $PLATFORM in
    amd64)
        XRAY_ASSET="Xray-linux-64.zip"
        XRAY_SHA256="b651f7e1d9966ee2c1b1ee1bf8b52c72771824d3065dce96bbc8bcc19ed95f82"
        MTG_SHA256="583eeb93790e60c6b8472aabce7256a2f24d944e7a774bb023eab123bb4b8c1d"
        ;;
    arm64)
        XRAY_ASSET="Xray-linux-arm64-v8a.zip"
        XRAY_SHA256="64ed6858982a7f5eb85d88b811089063bd4f17561f4c8f44e0f1dc8e6f6430be"
        MTG_SHA256="1f5d62e78a421dd38339e985667500144b056dd938c3101409d05db5ab4f42e3"
        ;;
    armv7)
        XRAY_ASSET="Xray-linux-arm32-v7a.zip"
        XRAY_SHA256="19c51e08a6562705fb1cb032a84fd87df21d7e27b194f035be7e754dbe3a97b3"
        MTG_SHA256="aeb60b834f86aacc22cd1cdd9b17727eb56ef18c29060557118c3a9fafe9d562"
        ;;
    armv6)
        XRAY_ASSET="Xray-linux-arm32-v6.zip"
        XRAY_SHA256="955be2b84854ba566b2afc6c20186967e5a0ce7b2078e0f4e9a99e3aac662f38"
        MTG_SHA256="b4b5d5df219d8c64f4afebcf01cfb10f03b932abd23263e68f38312ad1e2359d"
        ;;
    386)
        XRAY_ASSET="Xray-linux-32.zip"
        XRAY_SHA256="225343a01db48e23c1d3091e7fa45971b0d12c20943927846a4a87da374e384d"
        MTG_SHA256="f66204a2cdc6cbe33b134efe64af018586f43053b6d440187ef99c5a86ca60b9"
        ;;
esac
# The panel looks binaries up by GOARCH; on arm Xray's is "arm32"
# (internal/xray/process.go) and mtg's plain "arm", as install.sh renames them.
case $PLATFORM in
    armv7 | armv6)
        XRAY_BIN="xray-linux-arm32"
        MTG_BIN="mtg-linux-arm"
        ;;
    *)
        XRAY_BIN="xray-linux-${PLATFORM}"
        MTG_BIN="mtg-linux-${PLATFORM}"
        ;;
esac
# Pin the versions and SHA-256 digests from GitHub release asset metadata.
fetch_verified() {
    url="$1"
    output="$2"
    sha256="$3"
    curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 -o "$output" "$url"
    printf '%s  %s\n' "$sha256" "$output" | sha256sum -c -
}

mkdir -p build/bin
cd build/bin

fetch_verified "https://github.com/XTLS/Xray-core/releases/download/v26.11.9/$XRAY_ASSET" "$XRAY_ASSET" "$XRAY_SHA256"
unzip "$XRAY_ASSET" xray
rm -f "$XRAY_ASSET"
mv xray "$XRAY_BIN"

MTG_PKG="mtg-multi-1.17.0-linux-${PLATFORM}"
fetch_verified "https://github.com/mhsanaei/mtg-multi/releases/download/v1.17.0/${MTG_PKG}.tar.gz" "${MTG_PKG}.tar.gz" "$MTG_SHA256"
tar -xzf "${MTG_PKG}.tar.gz" "${MTG_PKG}/mtg-multi"
mv "${MTG_PKG}/mtg-multi" "$MTG_BIN"
rm -rf "$MTG_PKG" "${MTG_PKG}.tar.gz"
chmod +x "$MTG_BIN"

fetch_verified "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/download/202612202206/geoip.dat" "geoip.dat" "ccffaf79d3d76e0474ebdf5c9abc33cd6912f68a22898abddf32c8c063f0eeef"
fetch_verified "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/download/202612202206/geosite.dat" "geosite.dat" "31d02d843e26c8d2cd99ddd914211b1c78bf70ebfac88ff77d27134ac8685602"
fetch_verified "https://github.com/chocolate4u/Iran-v2ray-rules/releases/download/202612201022/geoip.dat" "geoip_IR.dat" "61ea4efe0e7ae87e2f5f53c49a61156844405c4361995382f4bde2fc11250481"
fetch_verified "https://github.com/chocolate4u/Iran-v2ray-rules/releases/download/202612201022/geosite.dat" "geosite_IR.dat" "7f75525c4aeba4c2c0b19d64e9321d83cacd7467bd33b17d4cc156e7fa664857"
fetch_verified "https://github.com/runetfreedom/russia-v2ray-rules-dat/releases/download/202612210036/geoip.dat" "geoip_RU.dat" "2d96b40a49c9d72e57189fa156e90ce2eac42f3a54cf04dde8044bc1e0a9d577"
fetch_verified "https://github.com/runetfreedom/russia-v2ray-rules-dat/releases/download/202612210036/geosite.dat" "geosite_RU.dat" "013831b4a7d368b240d46b2fb89d90082bf7be533fe684b5e295fa9dff1989a9"
