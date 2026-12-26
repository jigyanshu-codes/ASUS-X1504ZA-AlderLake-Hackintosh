#!/bin/bash
set -euo pipefail

# Generates your own private RSA signing chain + codeless AMFIAnchor injector kext
# following b00t0x/AMFIAnchor Docs/Signing.md.
# Private keys stay strictly in ~/xegfx-amfi-signing/ - NEVER commit or share them.
# Script by Jigyanshu Thakur (jigyanshu-codes)

cat <<'BANNER'
     ██╗██╗ ██████╗██╗   ██╗ █████╗ ███╗   ██╗███████╗██╗  ██╗██╗   ██╗
     ██║██║██╔════╝╚██╗ ██╔╝██╔══██╗████╗  ██║██╔════╝██║  ██║██║   ██║
     ██║██║██║  ███╗╚████╔╝ ███████║██╔██╗ ██║███████╗███████║██║   ██║
██   ██║██║██║   ██║ ╚██╔╝  ██╔══██║██║╚██╗██║╚════██║██╔══██║██║   ██║
╚█████╔╝██║╚██████╔╝  ██║   ██║  ██║██║ ╚████║███████║██║  ██║╚██████╔╝
 ╚════╝ ╚═╝ ╚═════╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝ ╚═════╝
  AMFIAnchor CA Setup  |  Copyright (c) 2026 Jigyanshu Thakur (jigyanshu-codes)
  https://github.com/jigyanshu-codes/ASUS-X1504ZA-AlderLake-Hackintosh
BANNER
echo ""

AMFIANCHOR_VER="${AMFIANCHOR_VER:-0.1.2}"
RCODESIGN_VER="${RCODESIGN_VER:-0.29.0}"
BUNDLE_NAME="${BUNDLE_NAME:-XeGfxLocalAnchor.kext}"
BUNDLE_ID="${BUNDLE_ID:-org.local.XeGfxLocalAnchor}"
ANCHOR_ID="${ANCHOR_ID:-org.local.xegfx-code-signing}"
CN_PREFIX="${CN_PREFIX:-Local XeGfx}"

SIGN_DIR="$HOME/xegfx-amfi-signing"
WORK_DIR="$HOME/amfianchor-build"
mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

echo "=== 1. Download AMFIAnchor $AMFIANCHOR_VER + helper scripts ==="
curl -fsSL -L -o AMFIAnchor.zip \
  "https://github.com/b00t0x/AMFIAnchor/releases/download/${AMFIANCHOR_VER}/AMFIAnchor-${AMFIANCHOR_VER}-Release.zip"
curl -fsSL -L -o signing-ca.cnf \
  "https://raw.githubusercontent.com/b00t0x/AMFIAnchor/main/Docs/signing-ca.cnf"
curl -fsSL -L -o make_injector.py \
  "https://raw.githubusercontent.com/b00t0x/AMFIAnchor/main/tools/make_injector.py"
rm -rf release && mkdir -p release
unzip -q -o AMFIAnchor.zip -d release

echo "=== 2. Download rcodesign $RCODESIGN_VER (x86_64-apple-darwin) ==="
curl -fsSL -L -o rcodesign.tar.gz \
  "https://github.com/indygreg/apple-platform-rs/releases/download/apple-codesign%2F${RCODESIGN_VER}/apple-codesign-${RCODESIGN_VER}-x86_64-apple-darwin.tar.gz"
rm -rf rcodesign_bin && mkdir -p rcodesign_bin
tar -xzf rcodesign.tar.gz -C rcodesign_bin

echo "=== 3. Generate local RSA signing chain in $SIGN_DIR ==="
umask 077
if [ -d "$SIGN_DIR" ]; then
  echo "Existing chain found at $SIGN_DIR - reusing it."
else
  mkdir -p "$SIGN_DIR"
  cd "$SIGN_DIR"
  PROFILE="$WORK_DIR/signing-ca.cnf"

  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out root.key.pem 2>/dev/null
  openssl req -new -x509 -sha256 -days 3650 -key root.key.pem \
    -subj "/CN=${CN_PREFIX} Root CA" -config "$PROFILE" -extensions root_ca -out root.cert.pem

  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out intermediate.key.pem 2>/dev/null
  openssl req -new -sha256 -key intermediate.key.pem \
    -subj "/CN=${CN_PREFIX} Code Signing CA" -config "$PROFILE" -out intermediate.csr.pem
  openssl x509 -req -sha256 -days 1825 -in intermediate.csr.pem \
    -CA root.cert.pem -CAkey root.key.pem -CAcreateserial \
    -extfile "$PROFILE" -extensions intermediate_ca -out intermediate.cert.pem

  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out leaf.key.pem 2>/dev/null
  openssl req -new -sha256 -key leaf.key.pem \
    -subj "/CN=${CN_PREFIX} Software Signing" -config "$PROFILE" -out leaf.csr.pem
  openssl x509 -req -sha256 -days 365 -in leaf.csr.pem \
    -CA intermediate.cert.pem -CAkey intermediate.key.pem -CAcreateserial \
    -extfile "$PROFILE" -extensions code_signing -out leaf.cert.pem

  openssl verify -CAfile root.cert.pem -untrusted intermediate.cert.pem leaf.cert.pem
fi

echo "=== 4. Build codeless anchor kext: $BUNDLE_NAME ==="
cd "$WORK_DIR"
rm -rf "$BUNDLE_NAME"
/usr/bin/python3 make_injector.py \
  --certificate "$SIGN_DIR/root.cert.pem" \
  --bundle "$BUNDLE_NAME" \
  --bundle-id "$BUNDLE_ID" \
  --anchor-id "$ANCHOR_ID"

echo ""
echo "DONE!"
echo "Copy these two kexts to EFI/OC/Kexts/ right after Lilu.kext (MinKernel 20.0.0, MaxKernel 25.99.99):"
echo "  1. $(find "$WORK_DIR/release" -name AMFIAnchor.kext -type d | head -n 1)"
echo "  2. $WORK_DIR/$BUNDLE_NAME  (ExecutablePath = empty string)"
echo "Then run: bash resign-xegfx.sh"
echo "Verify after boot #1: ioreg -r -c AMFIAnchor -l  (expect InstallStatus = 1)"
echo "Only AFTER InstallStatus = 1, remove amfi_get_out_of_my_way=1 from boot-args!"
