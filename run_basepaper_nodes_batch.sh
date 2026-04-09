#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   chmod +x run_basepaper_nodes_batch.sh
#   ./run_basepaper_nodes_batch.sh [output_dir] [node_batch]
#
# Example step runs:
#   ./run_basepaper_nodes_batch.sh basepaper_results_step "20,40"
#   ./run_basepaper_nodes_batch.sh basepaper_results_step "60,80"
#
# The script appends/updates rows in:
#   <output_dir>/80211/metrics.csv
# Then regenerates graphs from cumulative results.

NS3_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="${1:-$NS3_DIR/basepaper_results_step}"
NODE_BATCH="${2:-20,40}"
NET="${NET:-80211}"   # 80211 or 802154

SIM_TIME="${SIM_TIME:-25}"
FLOWS="${FLOWS:-8}"
PKT_PER_SEC="${PKT_PER_SEC:-80}"
SPEED="${SPEED:-5}"
COVERAGE_SIDE="${COVERAGE_SIDE:-500}"
TX_POWER_DBM="${TX_POWER_DBM:-20}"   # 802.11 only
ENABLE_FLOW_MONITOR="${ENABLE_FLOW_MONITOR:-true}"
ENABLE_ENERGY_MODEL="${ENABLE_ENERGY_MODEL:-true}"
RUN_TIMEOUT_SEC="${RUN_TIMEOUT_SEC:-0}"
NICE_LEVEL="${NICE_LEVEL:-10}"
ADAPTIVE_MU="${ADAPTIVE_MU:-false}"  # false=paper, true=proposed
COMPARE_WORMHOLE="${COMPARE_WORMHOLE:-true}"  # true=run both attack OFF and ON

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

# Prevent warning in plot script when running one-network batches.
if [[ ! -f "$OUT_DIR/$OTHER_NET/metrics.csv" ]]; then
  echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,detected" \
    > "$OUT_DIR/$OTHER_NET/metrics.csv"
fi

echo "=== Base-Paper Node Batch Runner ($NET) ==="
echo "Output dir : $OUT_DIR"
echo "Node batch : $NODE_BATCH"
echo "SimTime    : ${SIM_TIME}s"
echo "Flows/PPS  : ${FLOWS}/${PKT_PER_SEC}"
echo "FlowMonitor: $ENABLE_FLOW_MONITOR"
echo "EnergyModel: $ENABLE_ENERGY_MODEL"
echo "AdaptiveMu : $ADAPTIVE_MU"
echo "Compare ON/OFF: $COMPARE_WORMHOLE"
echo "Timeout    : $RUN_TIMEOUT_SEC (0 = disabled)"
echo "Nice level : $NICE_LEVEL"
echo

cd "$NS3_DIR"
echo "[1/3] Building $SIM_SCRIPT ..."
./ns3 build "$SIM_SCRIPT" >/dev/null

upsert_metrics_row() {
  local csv="$1"
  local node_value="$2"
  local row="$3"
  local tmp
  tmp="$(mktemp)"

  awk -F',' -v OFS=',' -v node="$node_value" -v new_row="$row" '
    BEGIN { replaced = 0 }
    NR == 1 { print; next }
    ($1 == "nodes" && $2 == node) {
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

IFS=', ' read -r -a NODES <<< "$NODE_BATCH"

echo "[2/3] Running node cases ..."
for n in "${NODES[@]}"; do
  [[ -z "$n" ]] && continue
  if ! [[ "$n" =~ ^[0-9]+$ ]]; then
    echo "Skipping invalid node value: $n"
    continue
  fi

  run_one_mode() {
    local mode_tag="$1"
    local enable_wormhole="$2"
    local metrics_file="$3"
    local prefix="$RAW_DIR/run_nodes_${n}_${mode_tag}"
    local log="$LOG_DIR/${NET}_nodes_${n}_${mode_tag}.log"
    local run_metrics="${prefix}_metrics.csv"
    local run_args rc line tp delay pdr drop energy detected row

    echo "  -> nodes=$n [${mode_tag}]"
    if [[ "$NET" == "80211" ]]; then
      run_args="$SIM_SCRIPT \
        --EnableWormhole=${enable_wormhole} \
        --AdaptiveMu=${ADAPTIVE_MU} \
        --nNodes=${n} \
        --nFlows=${FLOWS} \
        --pktPerSec=${PKT_PER_SEC} \
        --speed=${SPEED} \
        --simTime=${SIM_TIME} \
        --mobility=true \
        --coverageSide=${COVERAGE_SIDE} \
        --txPowerDbm=${TX_POWER_DBM} \
        --enableFlowMonitor=${ENABLE_FLOW_MONITOR} \
        --enableEnergyModel=${ENABLE_ENERGY_MODEL} \
        --outputPrefix=${prefix} \
        --enableDebugArtifacts=false"
    else
      run_args="$SIM_SCRIPT \
        --enableWormhole=${enable_wormhole} \
        --adaptiveMu=${ADAPTIVE_MU} \
        --nNodes=${n} \
        --nFlows=${FLOWS} \
        --pktPerSec=${PKT_PER_SEC} \
        --speed=${SPEED} \
        --simTime=${SIM_TIME} \
        --mobility=true \
        --coverageSide=${COVERAGE_SIDE} \
        --outputPrefix=${prefix}"
    fi

    rc=0
    if [[ "$RUN_TIMEOUT_SEC" -gt 0 ]]; then
      timeout "${RUN_TIMEOUT_SEC}s" nice -n "$NICE_LEVEL" ./ns3 run "$run_args" > "$log" 2>&1 || rc=$?
    else
      nice -n "$NICE_LEVEL" ./ns3 run "$run_args" > "$log" 2>&1 || rc=$?
    fi

    if [[ "$rc" -ne 0 ]]; then
      if [[ "$rc" -eq 124 ]]; then
        echo "     [${mode_tag}] timed out after ${RUN_TIMEOUT_SEC}s (skipped). See $log"
        return
      fi
      if [[ -f "$run_metrics" ]]; then
        echo "     [${mode_tag}] warning: exit code $rc, but metrics file exists; keeping this run."
      else
        echo "     [${mode_tag}] run failed with code $rc (skipped). See $log"
        return
      fi
    fi

    if [[ ! -f "$run_metrics" ]]; then
      echo "  !! [${mode_tag}] Missing metrics file for nodes=$n. Check $log"
      return
    fi

    line="$(tail -1 "$run_metrics")"
    IFS=',' read -r _ _ _ _ _ tp delay pdr drop energy detected <<< "$line"
    row="nodes,${n},${tp:-0},${delay:-0},${pdr:-0},${drop:-0},${energy:-0},${detected:-no}"
    upsert_metrics_row "$metrics_file" "$n" "$row"
    echo "     [${mode_tag}] throughput=${tp:-0} kbps, delay=${delay:-0} ms, pdr=${pdr:-0}%"
  }

  if [[ "$COMPARE_WORMHOLE" == "true" ]]; then
    run_one_mode "normal" "false" "$METRICS_FILE_NORMAL"
  fi
  run_one_mode "wormhole" "true" "$METRICS_FILE_WORM"
done

echo "[3/3] Regenerating graphs from cumulative metrics ..."
cp "$METRICS_FILE_WORM" "$METRICS_FILE_LEGACY"
python3 "$NS3_DIR/plot_basepaper_results.py" --results-dir "$OUT_DIR" >/dev/null

echo
echo "Done."
echo "Metrics CSV (wormhole): $METRICS_FILE_WORM"
echo "Metrics CSV (normal)  : $METRICS_FILE_NORMAL"
echo "Node graphs : $OUT_DIR/graphs/$NET/nodes_throughput_kbps.png"
echo "Logs        : $LOG_DIR"
