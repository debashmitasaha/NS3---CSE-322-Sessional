#!/usr/bin/env bash
set -u
set -o pipefail

NS3_DIR="$(cd "$(dirname "$0")" && pwd)"
SCRIPT="scratch/newWormhole_basepaper"
OUT_DIR="${1:-$NS3_DIR/basepaper_step_runs}"
NODES=(20 30 40 50 60 70 80)
FULL_NODE_CAP="${FULL_NODE_CAP:-60}"

mkdir -p "$OUT_DIR"

echo "Output directory: $OUT_DIR"
echo "Building $SCRIPT ..."
"$NS3_DIR/ns3" build "$SCRIPT" >/dev/null
if [ $? -ne 0 ]; then
    echo "Build failed. Stop."
    exit 1
fi

last_ok=0
echo ""
echo "=== Phase 1: Lightweight staged runs (safer for low-RAM PCs) ==="
for n in "${NODES[@]}"; do
    flows=$((n / 8))
    if [ "$flows" -lt 4 ]; then flows=4; fi
    if [ "$flows" -gt 10 ]; then flows=10; fi

    if [ "$n" -le 40 ]; then
        sim_time=25
        pps=80
    elif [ "$n" -le 60 ]; then
        sim_time=20
        pps=60
    else
        sim_time=15
        pps=40
    fi

    prefix="$OUT_DIR/run_nodes_${n}_lite"
    cmd="$SCRIPT --nNodes=$n --nFlows=$flows --pktPerSec=$pps --simTime=$sim_time --enableFlowMonitor=false --enableEnergyModel=false --txPowerDbm=20 --outputPrefix=$prefix"

    echo ""
    echo "[lite] nodes=$n flows=$flows pktPerSec=$pps simTime=$sim_time"
    if "$NS3_DIR/ns3" run "$cmd" >"${prefix}.log" 2>&1; then
        last_ok=$n
        grep -E "Throughput|Avg Delay|PDR|Drop Ratio|Energy|Detected" "${prefix}.log" | tail -6
        sleep 1
    else
        echo "Run failed or was killed at nNodes=$n. See ${prefix}.log"
        break
    fi
done

if [ "$last_ok" -eq 0 ]; then
    echo ""
    echo "No staged run completed. Try lower load manually:"
    echo "  ./ns3 run \"$SCRIPT --nNodes=20 --nFlows=4 --pktPerSec=40 --simTime=10 --enableFlowMonitor=false --enableEnergyModel=false --txPowerDbm=18\""
    exit 1
fi

echo ""
echo "Highest stable node count in lightweight mode: $last_ok"
echo ""
echo "=== Phase 2: One full-metrics run at highest stable count ==="

full_nodes=$last_ok
if [ "$full_nodes" -gt "$FULL_NODE_CAP" ]; then
    full_nodes="$FULL_NODE_CAP"
fi

full_flows=$((full_nodes / 8))
if [ "$full_flows" -lt 4 ]; then full_flows=4; fi
if [ "$full_flows" -gt 8 ]; then full_flows=8; fi

full_prefix="$OUT_DIR/run_nodes_${full_nodes}_full"
full_cmd="$SCRIPT --nNodes=$full_nodes --nFlows=$full_flows --pktPerSec=60 --simTime=20 --enableFlowMonitor=true --enableEnergyModel=true --txPowerDbm=20 --outputPrefix=$full_prefix"

echo "[full] nodes=$full_nodes flows=$full_flows pktPerSec=60 simTime=20"
if "$NS3_DIR/ns3" run "$full_cmd" >"${full_prefix}.log" 2>&1; then
    echo "Full run completed. Key summary:"
    grep -E "Throughput|Avg Delay|PDR|Drop Ratio|Energy|Detected" "${full_prefix}.log" | tail -6
else
    echo "Full run could not finish. You still have lightweight results up to nNodes=$last_ok."
    echo "Try full mode with lower load:"
    echo "  ./ns3 run \"$SCRIPT --nNodes=$full_nodes --nFlows=4 --pktPerSec=40 --simTime=15 --txPowerDbm=18\""
fi

echo ""
echo "Done. Logs and CSV files are in: $OUT_DIR"
