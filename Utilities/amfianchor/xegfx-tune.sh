#!/bin/bash
# Applies locked XeGfx + IntelHybridCores performance tuning safely after boot.
# Skips automatically if XeGfx booted in unaccelerated fallback mode.
for _ in $(seq 1 30); do
  st=$(/usr/sbin/sysctl -n debug.xegfx_stage 2>/dev/null || echo 0)
  if [ "$st" = "7" ]; then
    # Iris Xe minimum clock floor (RP0 = 1200 MHz on i5-1235U; use 1000 for quieter fan)
    /usr/sbin/sysctl -w debug.xegfx_freq_min=1200 >/dev/null 2>&1
    # 512 MB page pool (dropped pool_new misses from 43% -> 5% on 20 GB RAM)
    /usr/sbin/sysctl -w debug.xegfx_vm_pool=512 >/dev/null 2>&1
    # IntelHybridCores: 15 W on battery, 25 W on AC (ASUS cTDP L2 = 28 W)
    /usr/sbin/sysctl -w debug.hc_pl1=15,25 >/dev/null 2>&1
    # IntelHybridCores: Mode 4 (strict Apple Silicon-style E-core background isolation)
    /usr/sbin/sysctl -w debug.hc_mode=4 >/dev/null 2>&1
    exit 0
  fi
  sleep 2
done
exit 0
