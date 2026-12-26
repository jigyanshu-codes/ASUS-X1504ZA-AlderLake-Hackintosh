#!/bin/bash
set -euo pipefail

# Re-signs /Library/GPUBundles/NVMTLDriverXe.bundle and /Library/GPUBundles/nvmtl-xe/*.dylib
# using your private local CA chain created by setup-ca.sh.
# Run this after installing or updating XeGfx.
# Script by Jigyanshu Thakur (jigyanshu-codes)

cat <<'BANNER'
     ██╗██╗ ██████╗██╗   ██╗ █████╗ ███╗   ██╗███████╗██╗  ██╗██╗   ██╗
     ██║██║██╔════╝╚██╗ ██╔╝██╔══██╗████╗  ██║██╔════╝██║  ██║██║   ██║
     ██║██║██║  ███╗╚████╔╝ ███████║██╔██╗ ██║███████╗███████║██║   ██║
██   ██║██║██║   ██║ ╚██╔╝  ██╔══██║██║╚██╗██║╚════██║██╔══██║██║   ██║
╚█████╔╝██║╚██████╔╝  ██║   ██║  ██║██║ ╚████║███████║██║  ██║╚██████╔╝
 ╚════╝ ╚═╝ ╚═════╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝ ╚═════╝
  XeGfx Re-Signer      |  Copyright (c) 2026 Jigyanshu Thakur (jigyanshu-codes)
  https://github.com/jigyanshu-codes/ASUS-X1504ZA-AlderLake-Hackintosh
BANNER
echo ""

SIGN_DIR="$HOME/xegfx-amfi-signing"
WORK_DIR="${WORK_DIR:-$HOME/amfianchor-build}"
RCODESIGN="$(command -v rcodesign || find "$WORK_DIR/rcodesign_bin" -name rcodesign -type f 2>/dev/null | head -n 1)"

if [ -z "$RCODESIGN" ] || [ ! -x "$RCODESIGN" ]; then
  echo "rcodesign not found. Run setup-ca.sh first or put rcodesign on PATH."
  exit 1
fi
if [ ! -f "$SIGN_DIR/leaf.key.pem" ]; then
  echo "Signing chain not found at $SIGN_DIR. Run setup-ca.sh first."
  exit 1
fi

BACKUP_DIR="$HOME/Desktop/GPUBundles-pre-amfianchor-$(date +%Y%m%d-%H%M%S)"
STAGE="$(mktemp -d /tmp/xegfx-resign.XXXXXX)"
trap 'rm -rf "$STAGE"' EXIT

echo "=== 1. Backing up /Library/GPUBundles -> $BACKUP_DIR ==="
mkdir -p "$BACKUP_DIR"
cp -R /Library/GPUBundles/NVMTLDriverXe.bundle "$BACKUP_DIR/"
cp -R /Library/GPUBundles/nvmtl-xe "$BACKUP_DIR/"

sign_macho() {
  local src="$1"
  local dst="$2"
  "$RCODESIGN" sign -C /dev/null --timestamp-url none \
    --pem-file "$SIGN_DIR/leaf.key.pem" \
    --pem-file "$SIGN_DIR/leaf.cert.pem" \
    --pem-file "$SIGN_DIR/intermediate.cert.pem" \
    --pem-file "$SIGN_DIR/root.cert.pem" \
    "$src" "$dst"
}

echo "=== 2. Signing /Library/GPUBundles/nvmtl-xe/*.dylib ==="
mkdir -p "$STAGE/nvmtl-xe"
for f in /Library/GPUBundles/nvmtl-xe/*.dylib; do
  base="$(basename "$f")"
  echo "  -> $base"
  sign_macho "$f" "$STAGE/nvmtl-xe/$base"
  sudo cp -p "$STAGE/nvmtl-xe/$base" "$f"
  sudo chown root:wheel "$f"
  sudo chmod 755 "$f"
done

echo "=== 3. Signing nested binaries inside NVMTLDriverXe.bundle ==="
cp -R /Library/GPUBundles/NVMTLDriverXe.bundle "$STAGE/NVMTLDriverXe.bundle"
for rel in \
  Contents/MacOS/air-runtime/libLLVM.dylib \
  Contents/MacOS/air-runtime/libzstd.1.dylib \
  Contents/MacOS/nvmtl-air-dis; do
  if [ -f "$STAGE/NVMTLDriverXe.bundle/$rel" ]; then
    echo "  -> $rel"
    sign_macho "$STAGE/NVMTLDriverXe.bundle/$rel" "$STAGE/tmp-bin"
    mv -f "$STAGE/tmp-bin" "$STAGE/NVMTLDriverXe.bundle/$rel"
    chmod 755 "$STAGE/NVMTLDriverXe.bundle/$rel"
  fi
done

echo "=== 4. Signing NVMTLDriverXe.bundle (creates full resource seal) ==="
sign_macho "$STAGE/NVMTLDriverXe.bundle" "$STAGE/NVMTLDriverXe-signed.bundle"
"$RCODESIGN" verify "$STAGE/NVMTLDriverXe-signed.bundle/Contents/MacOS/NVMTLDriverXe"

sudo rm -rf /Library/GPUBundles/NVMTLDriverXe.bundle
sudo ditto "$STAGE/NVMTLDriverXe-signed.bundle" /Library/GPUBundles/NVMTLDriverXe.bundle
sudo chown -R root:wheel /Library/GPUBundles/NVMTLDriverXe.bundle
sudo chmod -R go-w,a+rX /Library/GPUBundles/NVMTLDriverXe.bundle

echo "=== 5. Verify final signature ==="
"$RCODESIGN" print-signature-info /Library/GPUBundles/NVMTLDriverXe.bundle/Contents/MacOS/NVMTLDriverXe | grep -E "signature_verifies|common_name|team_id" | head -n 12
echo "RESIGN_COMPLETE"
