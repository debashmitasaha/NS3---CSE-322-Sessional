#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   chmod +x run_basepaper_sweep.sh
#   ./run_basepaper_sweep.sh [output_dir]
#
# Default output dir:
#   ./basepaper_results

NS3_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="${1:-$NS3_DIR/basepaper_results}"
SIM_TIME="${SIM_TIME:-40}"
COMPARE_WORMHOLE="${COMPARE_WORMHOLE:-true}"  # true=run both attack OFF and ON

mkdir -p "$OUT_DIR/80211/raw" "$OUT_DIR/802154/raw" "$OUT_DIR/logs" "$OUT_DIR/graphs"

echo "=== Base-Paper Sweep (mu=2.5, adaptive off) ==="
echo "Output: $OUT_DIR"
echo "SimTime: ${SIM_TIME}s"
echo "Compare ON/OFF: ${COMPARE_WORMHOLE}"

cd "$NS3_DIR"

echo "[1/5] Building simulations..."
./ns3 build scratch/newWormhole_basepaper >/dev/null
./ns3 build scratch/newWormhole154_basepaper >/dev/null
echo "Build complete."

echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,detected" \
  > "$OUT_DIR/80211/metrics_wormhole.csv"
echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,detected" \
  > "$OUT_DIR/80211/metrics_normal.csv"
echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,detected" \
  > "$OUT_DIR/802154/metrics_wormhole.csv"
echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,detected" \
  > "$OUT_DIR/802154/metrics_normal.csv"

append_metrics_row() {
  local net_csv="$1"
  local param_name="$2"
  local param_value="$3"
  local metrics_file="$4"

  if [[ ! -f "$metrics_file" ]]; then
    echo "$param_name,$param_value,0,0,0,0,0,no" >> "$net_csv"
    return
  fi

  local line
  line="$(tail -1 "$metrics_file")"
  IFS=',' read -r _ _ _ _ _ tp delay pdr drop energy detected <<< "$line"
  echo "$param_name,$param_value,${tp:-0},${delay:-0},${pdr:-0},${drop:-0},${energy:-0},${detected:-no}" \
    >> "$net_csv"
}

run_80211_case() {
  local param_name="$1"
  local param_value="$2"
  local nodes="$3"
  local flows="$4"
  local pps="$5"
  local speed="$6"
  run_mode() {
    local mode_tag="$1"
    local enable_wormhole="$2"
    local metrics_csv="$3"
    local prefix="$OUT_DIR/80211/raw/run_${param_name}_${param_value}_${mode_tag}"
    local log="$OUT_DIR/logs/80211_${param_name}_${param_value}_${mode_tag}.log"
    echo "  802.11  $param_name=$param_value [${mode_tag}]"
    ./ns3 run "scratch/newWormhole_basepaper \
      --EnableWormhole=${enable_wormhole} \
      --AdaptiveMu=false \
      --nNodes=${nodes} \
      --nFlows=${flows} \
      --pktPerSec=${pps} \
      --speed=${speed} \
      --simTime=${SIM_TIME} \
      --mobility=true \
      --coverageSide=500 \
      --outputPrefix=${prefix} \
      --enableDebugArtifacts=false" > "$log" 2>&1
    append_metrics_row "$metrics_csv" "$param_name" "$param_value" "${prefix}_metrics.csv"
  }

  if [[ "$COMPARE_WORMHOLE" == "true" ]]; then
    run_mode "normal" "false" "$OUT_DIR/80211/metrics_normal.csv"
  fi
  run_mode "wormhole" "true" "$OUT_DIR/80211/metrics_wormhole.csv"
}

run_802154_case() {
  local param_name="$1"
  local param_value="$2"
  local nodes="$3"
  local flows="$4"
  local pps="$5"
  local speed="$6"
  run_mode() {
    local mode_tag="$1"
    local enable_wormhole="$2"
    local metrics_csv="$3"
    local prefix="$OUT_DIR/802154/raw/run_${param_name}_${param_value}_${mode_tag}"
    local log="$OUT_DIR/logs/802154_${param_name}_${param_value}_${mode_tag}.log"
    echo "  802.15.4  $param_name=$param_value [${mode_tag}]"
    ./ns3 run "scratch/newWormhole154_basepaper \
      --enableWormhole=${enable_wormhole} \
      --adaptiveMu=false \
      --nNodes=${nodes} \
      --nFlows=${flows} \
      --pktPerSec=${pps} \
      --speed=${speed} \
      --simTime=${SIM_TIME} \
      --mobility=true \
      --coverageSide=200 \
      --outputPrefix=${prefix}" > "$log" 2>&1
    append_metrics_row "$metrics_csv" "$param_name" "$param_value" "${prefix}_metrics.csv"
  }

  if [[ "$COMPARE_WORMHOLE" == "true" ]]; then
    run_mode "normal" "false" "$OUT_DIR/802154/metrics_normal.csv"
  fi
  run_mode "wormhole" "true" "$OUT_DIR/802154/metrics_wormhole.csv"
}

run_all_for_network() {
  local runner="$1"

  # Fixed baseline
  local base_nodes=20
  local base_flows=10
  local base_pps=100
  local base_speed=5

  for n in 20 40 60 80 100; do
    "$runner" "nodes" "$n" "$n" "$base_flows" "$base_pps" "$base_speed"
  done
  for f in 10 20 30 40 50; do
    "$runner" "flows" "$f" "$base_nodes" "$f" "$base_pps" "$base_speed"
  done
  for p in 100 200 300 400 500; do
    "$runner" "pktPerSec" "$p" "$base_nodes" "$base_flows" "$p" "$base_speed"
  done
  for s in 5 10 15 20 25; do
    "$runner" "speed" "$s" "$base_nodes" "$base_flows" "$base_pps" "$s"
  done
}

echo "[2/5] Running 802.11 sweeps..."
run_all_for_network run_80211_case

echo "[3/5] Running 802.15.4 sweeps..."
run_all_for_network run_802154_case

echo "[4/5] Generating graphs..."
cp "$OUT_DIR/80211/metrics_wormhole.csv" "$OUT_DIR/80211/metrics.csv"
cp "$OUT_DIR/802154/metrics_wormhole.csv" "$OUT_DIR/802154/metrics.csv"
python3 "$NS3_DIR/plot_basepaper_results.py" --results-dir "$OUT_DIR"

echo "[5/5] Done."
echo
echo "Results folder: $OUT_DIR"
echo "Metrics:"
echo "  $OUT_DIR/80211/metrics_wormhole.csv"
echo "  $OUT_DIR/80211/metrics_normal.csv"
echo "  $OUT_DIR/802154/metrics_wormhole.csv"
echo "  $OUT_DIR/802154/metrics_normal.csv"
echo "Graphs:"
echo "  $OUT_DIR/graphs/80211"
echo "  $OUT_DIR/graphs/802154"
echo
echo "Expected graph count: 40 (2 networks x 4 parameters x 5 metrics)"
