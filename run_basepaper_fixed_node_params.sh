#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   chmod +x run_basepaper_fixed_node_params.sh
#   ./run_basepaper_fixed_node_params.sh [output_dir] [node]
#
# Example:
#   ./run_basepaper_fixed_node_params.sh basepaper_results_by_node 20
#   ./run_basepaper_fixed_node_params.sh basepaper_results_by_node 40
#
# This script keeps nNodes fixed and sweeps:
#   - flows
#   - pktPerSec
#   - speed (mobility=true)
#   - coverageSide (mobility=false)
# Then it regenerates graphs from cumulative metrics for that fixed node.

NS3_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_OUT="${1:-$NS3_DIR/basepaper_results_by_node}"
FIXED_NODE="${2:-20}"
NET="${NET:-80211}"   # 80211 or 802154

SIM_TIME="${SIM_TIME:-20}"
BASE_FLOWS="${BASE_FLOWS:-6}"
BASE_PKT_PER_SEC="${BASE_PKT_PER_SEC:-60}"
BASE_SPEED="${BASE_SPEED:-5}"

FLOWS_LIST="${FLOWS_LIST:-6,10,14,18,22}"
PKT_LIST="${PKT_LIST:-40,60,80,100,120}"
SPEED_LIST="${SPEED_LIST:-5,10,15,20,25}"
TX_RANGE_METERS="${TX_RANGE_METERS:-250}"
COVERAGE_MULTIPLIERS="${COVERAGE_MULTIPLIERS:-1,2,3,4,5}"

COVERAGE_SIDE="${COVERAGE_SIDE:-500}"
TX_POWER_DBM="${TX_POWER_DBM:-20}"   # 802.11 only
ENABLE_FLOW_MONITOR="${ENABLE_FLOW_MONITOR:-true}"
ENABLE_ENERGY_MODEL="${ENABLE_ENERGY_MODEL:-true}"
RUN_TIMEOUT_SEC="${RUN_TIMEOUT_SEC:-0}"
NICE_LEVEL="${NICE_LEVEL:-10}"
ADAPTIVE_MU="${ADAPTIVE_MU:-false}"  # false=paper, true=proposed
COMPARE_WORMHOLE="${COMPARE_WORMHOLE:-true}"  # true=run both attack OFF and ON

OUT_DIR="$ROOT_OUT/node_${FIXED_NODE}"
if [[ "$NET" != "80211" && "$NET" != "802154" ]]; then
  echo "Invalid NET='$NET'. Use NET=80211 or NET=802154."
  exit 1
fi

OTHER_NET="802154"
if [[ "$NET" == "802154" ]]; then
  OTHER_NET="80211"
fi

SIM_SCRIPT="scratch/newWormhole_basepaper"
if [[ "$NET" == "802154" ]]; then
  SIM_SCRIPT="scratch/newWormhole154_basepaper"
fi

RAW_DIR="$OUT_DIR/$NET/raw"
LOG_DIR="$OUT_DIR/logs"
METRICS_FILE_WORM="$OUT_DIR/$NET/metrics_wormhole.csv"
METRICS_FILE_NORMAL="$OUT_DIR/$NET/metrics_normal.csv"
METRICS_FILE_LEGACY="$OUT_DIR/$NET/metrics.csv"

mkdir -p "$RAW_DIR" "$LOG_DIR" "$OUT_DIR/graphs/$NET" "$OUT_DIR/$OTHER_NET"
export MPLCONFIGDIR="$OUT_DIR/.mplconfig"
mkdir -p "$MPLCONFIGDIR"

if [[ ! -f "$METRICS_FILE_WORM" ]]; then
  echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,detected" > "$METRICS_FILE_WORM"
fi
if [[ ! -f "$METRICS_FILE_NORMAL" ]]; then
  echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,detected" > "$METRICS_FILE_NORMAL"
fi
if [[ ! -f "$OUT_DIR/$OTHER_NET/metrics.csv" ]]; then
  echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,detected" \
    > "$OUT_DIR/$OTHER_NET/metrics.csv"
fi

echo "=== Base-Paper Fixed-Node Sweep ($NET) ==="
echo "Node       : $FIXED_NODE"
echo "Output dir : $OUT_DIR"
echo "SimTime    : ${SIM_TIME}s"
echo "FlowMonitor: $ENABLE_FLOW_MONITOR"
echo "EnergyModel: $ENABLE_ENERGY_MODEL"
echo "AdaptiveMu : $ADAPTIVE_MU"
echo "Compare ON/OFF: $COMPARE_WORMHOLE"
echo "Timeout    : $RUN_TIMEOUT_SEC (0 = disabled)"
echo "Nice level : $NICE_LEVEL"
echo "TxRange    : ${TX_RANGE_METERS}m (for static coverage sweep)"
echo

cd "$NS3_DIR"
echo "[1/3] Building $SIM_SCRIPT ..."
./ns3 build "$SIM_SCRIPT" >/dev/null

upsert_metrics_row() {
  local csv="$1"
  local p_name="$2"
  local p_val="$3"
  local row="$4"
  local tmp
  tmp="$(mktemp)"

  awk -F',' -v OFS=',' -v pn="$p_name" -v pv="$p_val" -v new_row="$row" '
    BEGIN { replaced = 0 }
    NR == 1 { print; next }
    ($1 == pn && $2 == pv) {
      if (!replaced) {
        print new_row
        replaced = 1
      }
      next
    }
    { print }
    END {
      if (!replaced) {
        print new_row
      }
    }
  ' "$csv" > "$tmp"

  mv "$tmp" "$csv"
}

run_case() {
  local param_name="$1"
  local param_value="$2"
  local flows="$3"
  local pps="$4"
  local speed="$5"
  local mobility="$6"
  local coverage_side="$7"
  local enable_wormhole="$8"
  local metrics_file="$9"
  local mode_tag="${10}"

  local prefix="$RAW_DIR/run_${param_name}_${param_value}_${mode_tag}"
  local log="$LOG_DIR/${NET}_${param_name}_${param_value}_${mode_tag}.log"
  local run_metrics="${prefix}_metrics.csv"

  echo "  -> ${param_name}=${param_value} [${mode_tag}] (node=${FIXED_NODE}, flows=${flows}, pps=${pps}, speed=${speed}, mobility=${mobility}, area=${coverage_side}m)"

  local run_args
  if [[ "$NET" == "80211" ]]; then
    run_args="$SIM_SCRIPT \
      --EnableWormhole=${enable_wormhole} \
      --AdaptiveMu=${ADAPTIVE_MU} \
      --nNodes=${FIXED_NODE} \
      --nFlows=${flows} \
      --pktPerSec=${pps} \
      --speed=${speed} \
      --simTime=${SIM_TIME} \
      --mobility=${mobility} \
      --coverageSide=${coverage_side} \
      --txPowerDbm=${TX_POWER_DBM} \
      --enableFlowMonitor=${ENABLE_FLOW_MONITOR} \
      --enableEnergyModel=${ENABLE_ENERGY_MODEL} \
      --outputPrefix=${prefix} \
      --enableDebugArtifacts=false"
  else
    run_args="$SIM_SCRIPT \
      --enableWormhole=${enable_wormhole} \
      --adaptiveMu=${ADAPTIVE_MU} \
      --nNodes=${FIXED_NODE} \
      --nFlows=${flows} \
      --pktPerSec=${pps} \
      --speed=${speed} \
      --simTime=${SIM_TIME} \
      --mobility=${mobility} \
      --coverageSide=${coverage_side} \
      --outputPrefix=${prefix}"
  fi

  local rc=0
  if [[ "$RUN_TIMEOUT_SEC" -gt 0 ]]; then
    timeout "${RUN_TIMEOUT_SEC}s" nice -n "$NICE_LEVEL" ./ns3 run "$run_args" > "$log" 2>&1 || rc=$?
  else
    nice -n "$NICE_LEVEL" ./ns3 run "$run_args" > "$log" 2>&1 || rc=$?
  fi

  if [[ "$rc" -ne 0 ]]; then
    if [[ "$rc" -eq 124 ]]; then
      echo "     timed out after ${RUN_TIMEOUT_SEC}s (skipped). See $log"
      return
    fi
    if [[ -f "$run_metrics" ]]; then
      echo "     warning: exit code $rc, but metrics file exists; keeping this run."
    else
      echo "     run failed with code $rc (skipped). See $log"
      return
    fi
  fi

  if [[ ! -f "$run_metrics" ]]; then
    echo "     missing metrics file (skipped). See $log"
    return
  fi

  local line tp delay pdr drop energy detected row
  line="$(tail -1 "$run_metrics")"
  IFS=',' read -r _ _ _ _ _ tp delay pdr drop energy detected <<< "$line"
  row="${param_name},${param_value},${tp:-0},${delay:-0},${pdr:-0},${drop:-0},${energy:-0},${detected:-no}"
  upsert_metrics_row "$metrics_file" "$param_name" "$param_value" "$row"

  echo "     [${mode_tag}] throughput=${tp:-0} kbps, delay=${delay:-0} ms, pdr=${pdr:-0}%"
}

parse_list_to_array() {
  local raw="$1"
  IFS=', ' read -r -a PARSED <<< "$raw"
  printf '%s\n' "${PARSED[@]}"
}

echo "[2/3] Running parameter sweeps at fixed node=${FIXED_NODE} ..."

run_case_compare() {
  local param_name="$1"
  local param_value="$2"
  local flows="$3"
  local pps="$4"
  local speed="$5"
  local mobility="$6"
  local coverage_side="$7"

  if [[ "$COMPARE_WORMHOLE" == "true" ]]; then
    run_case "$param_name" "$param_value" "$flows" "$pps" "$speed" "$mobility" "$coverage_side" \
      "false" "$METRICS_FILE_NORMAL" "normal"
  fi
  run_case "$param_name" "$param_value" "$flows" "$pps" "$speed" "$mobility" "$coverage_side" \
    "true" "$METRICS_FILE_WORM" "wormhole"
}

while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  [[ "$f" =~ ^[0-9]+$ ]] || continue
  run_case_compare "flows" "$f" "$f" "$BASE_PKT_PER_SEC" "$BASE_SPEED" "true" "$COVERAGE_SIDE"
done < <(parse_list_to_array "$FLOWS_LIST")

while IFS= read -r p; do
  [[ -z "$p" ]] && continue
  [[ "$p" =~ ^[0-9]+$ ]] || continue
  run_case_compare "pktPerSec" "$p" "$BASE_FLOWS" "$p" "$BASE_SPEED" "true" "$COVERAGE_SIDE"
done < <(parse_list_to_array "$PKT_LIST")

while IFS= read -r s; do
  [[ -z "$s" ]] && continue
  [[ "$s" =~ ^[0-9]+$ ]] || continue
  run_case_compare "speed" "$s" "$BASE_FLOWS" "$BASE_PKT_PER_SEC" "$s" "true" "$COVERAGE_SIDE"
done < <(parse_list_to_array "$SPEED_LIST")

while IFS= read -r m; do
  [[ -z "$m" ]] && continue
  [[ "$m" =~ ^[0-9]+$ ]] || continue
  cov_side=$((TX_RANGE_METERS * m))
  run_case_compare "coverageSide" "$cov_side" "$BASE_FLOWS" "$BASE_PKT_PER_SEC" "$BASE_SPEED" "false" "$cov_side"
done < <(parse_list_to_array "$COVERAGE_MULTIPLIERS")

echo "[3/3] Regenerating graphs for node=${FIXED_NODE} ..."
cp "$METRICS_FILE_WORM" "$METRICS_FILE_LEGACY"
python3 "$NS3_DIR/plot_basepaper_results.py" --results-dir "$OUT_DIR" >/dev/null

echo
echo "Done."
echo "Metrics CSV (wormhole): $METRICS_FILE_WORM"
echo "Metrics CSV (normal)  : $METRICS_FILE_NORMAL"
echo "Graphs dir  : $OUT_DIR/graphs/$NET"
