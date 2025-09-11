#!/usr/bin/env bash

LIVOX_SAMPLE="$HOME/Livox-SDK/build/sample/lidar_lvx_file/lidar_lvx_sample"
BROADCAST_CODE=""
SCAN_TIME=
OUTDIR="$HOME/lvx_data"

mkdir -p "$OUTDIR"

while true; do
  TS=$(date +%F_%H-%M-%S)
  OUT="$OUTDIR/scan_${TS}.lvx"

  echo "[$(date +'%F %T')] Starting 10s capture…"

  # Run for 10 seconds; this blocks until finished
  "$LIVOX_SAMPLE" -c "$BROADCAST_CODE" -t $SCAN_TIME

  # Once it exits, move the latest file into OUTDIR
  LATEST=$(ls -1t ./*.lvx 2>/dev/null | head -n1)
  if [ -n "$LATEST" ]; then
    mv -f "$LATEST" "$OUT"
    echo "[$(date +'%F %T')] Finished capture → $OUT"
  else
    echo "[$(date +'%F %T')] ERROR: no LVX file produced!"
  fi
done
