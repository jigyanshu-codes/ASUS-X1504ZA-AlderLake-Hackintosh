#!/bin/bash
#      ██╗██╗ ██████╗██╗   ██╗ █████╗ ███╗   ██╗███████╗██╗  ██╗██╗   ██╗
#      ██║██║██╔════╝╚██╗ ██╔╝██╔══██╗████╗  ██║██╔════╝██║  ██║██║   ██║
#      ██║██║██║  ███╗╚████╔╝ ███████║██╔██╗ ██║███████╗███████║██║   ██║
# ██   ██║██║██║   ██║ ╚██╔╝  ██╔══██║██║╚██╗██║╚════██║██╔══██║██║   ██║
# ╚█████╔╝██║╚██████╔╝  ██║   ██║  ██║██║ ╚████║███████║██║  ██║╚██████╔╝
#  ╚════╝ ╚═╝ ╚═════╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝ ╚═════╝
#   XeGfx Tuner | Copyright (c) 2026 Jigyanshu Thakur (jigyanshu-codes)
#   https://github.com/jigyanshu-codes/ASUS-X1504ZA-AlderLake-Hackintosh
#
# Applies locked XeGfx + IntelHybridCores performance tuning safely after boot.
# Skips automatically if XeGfx booted in unaccelerated fallback mode.
# Keep hc_boost=0 and vm_pool=512 (hc_boost=1 starved WindowServer on 2 P-cores;
# vm_pool=1024 doubled wired RAM and triggered heavy compression).
for _ in $(seq 1 30); do
  st=$(/usr/sbin/sysctl -n debug.xegfx_stage 2>/dev/null || echo 0)
  if [ "$st" = "7" ]; then
    # Iris Xe minimum clock floor (RP0 = 1200 MHz on i5-1235U; use 1000 for quieter fan)
    /usr/sbin/sysctl -w debug.xegfx_freq_min=1200 >/dev/null 2>&1
    # 512 MB page pool (sweet spot on 20 GB RAM)
    /usr/sbin/sysctl -w debug.xegfx_vm_pool=512 >/dev/null 2>&1
    # IntelHybridCores: 15 W on battery, 28 W on AC (official Intel cTDP L2 max)
    /usr/sbin/sysctl -w debug.hc_pl1=15,28 >/dev/null 2>&1
    # IntelHybridCores: Mode 4 (strict Apple Silicon-style E-core background isolation)
    /usr/sbin/sysctl -w debug.hc_mode=4 >/dev/null 2>&1
    # Keep forced P-core boosting off so WindowServer stays responsive
    /usr/sbin/sysctl -w debug.hc_boost=0 >/dev/null 2>&1
    exit 0
  fi
  sleep 2
done
exit 0
