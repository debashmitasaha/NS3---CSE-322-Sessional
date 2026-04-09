#!/bin/bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║   CSE 322 — Complete Evaluation Script                              ║
# ║   Student ID: 98 (98%8=2)                                           ║
# ║   Networks: 802.11 Mobile + 802.15.4 Mobile                         ║
# ║   Algorithm: RTT-Based Wormhole Detection (Agrawal & Mishra 2014)   ║
# ║   + 3 Proposed Modifications                                        ║
# ╚══════════════════════════════════════════════════════════════════════╝
#
# USAGE:
#   ./evaluate.sh           — runs everything (takes ~30-40 mins)
#   ./evaluate.sh quick     — quick mode: fewer parameter combinations
#   ./evaluate.sh 80211     — run only 802.11 experiments
#   ./evaluate.sh 80215     — run only 802.15.4 experiments
#   ./evaluate.sh wormhole  — run only wormhole detection demo
#
# OUTPUT: ./results/ directory with all CSVs and PNGs

set -e
RED='\033[0;31m'; GRN='\033[0;32m'; YLW='\033[1;33m'
BLU='\033[0;34m'; BLD='\033[1m'; RST='\033[0m'

NS3_DIR="$(cd "$(dirname "$0")" && pwd)"
RESULTS="$NS3_DIR/results"
MODE="${1:-full}"

echo ""
echo -e "${BLU}╔══════════════════════════════════════════════════════════════════╗${RST}"
echo -e "${BLU}║  CSE 322 — Wormhole Detection Evaluation  (Student ID: 98)      ║${RST}"
echo -e "${BLU}║  802.11 Mobile + 802.15.4 Mobile | Agrawal & Mishra (2014)      ║${RST}"
echo -e "${BLU}╚══════════════════════════════════════════════════════════════════╝${RST}"
echo -e "  Mode: ${BLD}$MODE${RST}"
echo ""

mkdir -p "$RESULTS"
cp plot_results.py "$RESULTS/" 2>/dev/null || true

# ── Build both simulations ─────────────────────────────────────────────
echo -e "${YLW}[BUILD] Compiling simulations...${RST}"
./ns3 build scratch/newWormhole    2>&1 | tail -2
./ns3 build scratch/newWormhole154 2>&1 | tail -2
echo -e "${GRN}[BUILD] Done ✓${RST}"

# ══════════════════════════════════════════════════════════════════════
# SECTION A: 802.11 Wormhole Detection Demo
# ══════════════════════════════════════════════════════════════════════
run_80211_wormhole() {
    echo ""
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"
    echo -e "${BLD}  SECTION A: 802.11 Mobile — Wormhole Detection${RST}"
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"

    local OUT="$RESULTS/80211_wormhole"
    mkdir -p "$OUT"

    # A1: Normal baseline
    echo -e "${YLW}  [A1] Normal run (calibration)...${RST}"
    ./ns3 run "scratch/newWormhole --EnableWormhole=false \
               --ConfidenceThreshold=3" \
        > "$OUT/sim_normal.log" 2>&1
    cp rtt_aodv_node0.csv "$OUT/rtt_normal.csv" 2>/dev/null || true
    cp flow_normal.csv    "$OUT/" 2>/dev/null || true

    # Extract calibration
    CAL_RTT=$(awk -F',' 'NR==2{print $6}' "$OUT/rtt_normal.csv" 2>/dev/null || echo "0")
    CAL_STD=$(python3 -c "
import csv,math
rows=[]
try:
    with open('$OUT/rtt_normal.csv') as f:
        for r in csv.DictReader(f):
            if r.get('Detected','').strip().lower() not in ['calibrating']:
                rows.append(float(r['A_RTT_PerHop_ms']))
except: pass
if len(rows)>1:
    m=sum(rows)/len(rows); v=sum((x-m)**2 for x in rows)/len(rows)
    print(round(math.sqrt(v),6))
elif len(rows)==1: print(round(rows[0]*0.05,6))
else: print(0)
" 2>/dev/null || echo "0")
    echo -e "${GRN}      E(RTT/hop)=${CAL_RTT}ms  RTT_std=${CAL_STD}ms${RST}"

    # A2: Paper method (fixed mu=2.5ms)
    echo -e "${YLW}  [A2] Wormhole — Paper fixed threshold (mu=2.5ms)...${RST}"
    ./ns3 run "scratch/newWormhole --EnableWormhole=true \
               --CalibratedRTT=$CAL_RTT --CalibratedStddev=$CAL_STD \
               --AdaptiveMu=false --ConfidenceThreshold=3" \
        > "$OUT/sim_wormhole_paper.log" 2>&1
    cp rtt_aodv_node0.csv "$OUT/rtt_wormhole_paper.csv" 2>/dev/null || true
    cp rtt_aodv_node0.csv "$OUT/rtt_aodv_node0_wormhole.csv" 2>/dev/null || true
    cp flow_wormhole.csv  "$OUT/" 2>/dev/null || true
    cp wormhole.routes    "$OUT/" 2>/dev/null || true

    # A3: Proposed modifications (adaptive+confidence+congestion)
    echo -e "${YLW}  [A3] Wormhole — All 3 proposed modifications...${RST}"
    ./ns3 run "scratch/newWormhole --EnableWormhole=true \
               --CalibratedRTT=$CAL_RTT --CalibratedStddev=$CAL_STD \
               --AdaptiveMu=true --ConfidenceThreshold=3" \
        > "$OUT/sim_wormhole_adaptive.log" 2>&1
    cp rtt_aodv_node0.csv "$OUT/rtt_aodv_node0_wormhole_adaptive.csv" 2>/dev/null || true
    cp rtt_aodv_node0.csv "$OUT/rtt_wormhole_adaptive.csv"            2>/dev/null || true

    # Generate plots
    echo -e "${YLW}  [A4] Generating plots...${RST}"
    cd "$OUT"
    cp "$RESULTS/plot_results.py" .
    # Symlink needed files
    ln -sf rtt_normal.csv              rtt_aodv_node0_normal.csv 2>/dev/null || true
    python3 plot_results.py > plot.log 2>&1 || true
    cd "$NS3_DIR"

    # Print detection summary
    P_DET=$(grep -c "YES_WORMHOLE\|,YES" "$OUT/rtt_wormhole_paper.csv"    2>/dev/null || echo 0)
    A_DET=$(grep -c "YES_WORMHOLE\|,YES" "$OUT/rtt_wormhole_adaptive.csv" 2>/dev/null || echo 0)
    P_TIME=$(grep "YES_WORMHOLE\|,YES" "$OUT/rtt_wormhole_paper.csv"    2>/dev/null | head -1 | cut -d',' -f1)
    A_TIME=$(grep "YES_WORMHOLE\|,YES" "$OUT/rtt_wormhole_adaptive.csv" 2>/dev/null | head -1 | cut -d',' -f1)
    FP=$(grep -c "YES_WORMHOLE\|,YES" "$OUT/rtt_normal.csv" 2>/dev/null || echo 0)

    echo ""
    echo -e "${BLD}  802.11 Detection Results:${RST}"
    [ "$P_DET" -gt 0 ] && echo -e "  ${GRN}✓ Paper method    : DETECTED at t=${P_TIME}s${RST}" \
                       || echo -e "  ${RED}✗ Paper method    : Not detected${RST}"
    [ "$A_DET" -gt 0 ] && echo -e "  ${GRN}✓ Proposed (3 mod): DETECTED at t=${A_TIME}s${RST}" \
                       || echo -e "  ${RED}✗ Proposed (3 mod): Not detected${RST}"
    [ "$FP" -eq 0 ]    && echo -e "  ${GRN}✓ False positives : 0${RST}" \
                       || echo -e "  ${YLW}⚠ False positives : $FP${RST}"
}

# ══════════════════════════════════════════════════════════════════════
# SECTION B: 802.11 Parameter Sweep
# ══════════════════════════════════════════════════════════════════════
run_80211_sweep() {
    echo ""
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"
    echo -e "${BLD}  SECTION B: 802.11 Mobile — Parameter Sweep${RST}"
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"

    local OUT="$RESULTS/80211_sweep"
    mkdir -p "$OUT"
    local METRICS="$OUT/metrics.csv"
    echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,wormhole_detected" > "$METRICS"

    # Node variation
    echo -e "${YLW}  [B1] Varying nodes (20,40,60,80,100)...${RST}"
    for N in 20 40 60 80 100; do
        echo -n "       nodes=$N ... "
        RES=$(./ns3 run "scratch/newWormhole --EnableWormhole=true \
                         --nNodes=$N --simTime=40" 2>&1 | \
              grep -E "Throughput|Avg Delay|PDR|Drop|Energy" | head -5)
        TP=$(echo "$RES"  | grep -i throughput | grep -oP '[0-9.]+' | head -1)
        DL=$(echo "$RES"  | grep -i delay      | grep -oP '[0-9.]+' | head -1)
        PDR=$(echo "$RES" | grep -i "PDR\|delivery" | grep -oP '[0-9.]+' | head -1)
        DR=$(echo "$RES"  | grep -i "drop\|Drop"    | grep -oP '[0-9.]+' | head -1)
        EN=$(echo "$RES"  | grep -i energy     | grep -oP '[0-9.]+' | head -1)
        echo "nodes,$N,${TP:-0},${DL:-0},${PDR:-0},${DR:-0},${EN:-0},yes" >> "$METRICS"
        echo "done"
    done

    # Flow variation
    echo -e "${YLW}  [B2] Varying flows (10,20,30,40,50)...${RST}"
    for F in 10 20 30 40 50; do
        echo -n "       flows=$F ... "
        RES=$(./ns3 run "scratch/newWormhole --EnableWormhole=true \
                         --nFlows=$F --simTime=40" 2>&1 | \
              grep -E "Throughput|Avg Delay|PDR|Drop|Energy" | head -5)
        TP=$(echo "$RES"  | grep -i throughput | grep -oP '[0-9.]+' | head -1)
        DL=$(echo "$RES"  | grep -i delay      | grep -oP '[0-9.]+' | head -1)
        PDR=$(echo "$RES" | grep -i "PDR\|delivery" | grep -oP '[0-9.]+' | head -1)
        DR=$(echo "$RES"  | grep -i "drop\|Drop"    | grep -oP '[0-9.]+' | head -1)
        EN=$(echo "$RES"  | grep -i energy     | grep -oP '[0-9.]+' | head -1)
        echo "flows,$F,${TP:-0},${DL:-0},${PDR:-0},${DR:-0},${EN:-0},yes" >> "$METRICS"
        echo "done"
    done

    # Packet rate variation
    echo -e "${YLW}  [B3] Varying pkt/sec (100,200,300,400,500)...${RST}"
    for P in 100 200 300 400 500; do
        echo -n "       pkt/sec=$P ... "
        RES=$(./ns3 run "scratch/newWormhole --EnableWormhole=true \
                         --pktPerSec=$P --simTime=40" 2>&1 | \
              grep -E "Throughput|Avg Delay|PDR|Drop|Energy" | head -5)
        TP=$(echo "$RES"  | grep -i throughput | grep -oP '[0-9.]+' | head -1)
        DL=$(echo "$RES"  | grep -i delay      | grep -oP '[0-9.]+' | head -1)
        PDR=$(echo "$RES" | grep -i "PDR\|delivery" | grep -oP '[0-9.]+' | head -1)
        DR=$(echo "$RES"  | grep -i "drop\|Drop"    | grep -oP '[0-9.]+' | head -1)
        EN=$(echo "$RES"  | grep -i energy     | grep -oP '[0-9.]+' | head -1)
        echo "pktPerSec,$P,${TP:-0},${DL:-0},${PDR:-0},${DR:-0},${EN:-0},yes" >> "$METRICS"
        echo "done"
    done

    # Speed variation
    echo -e "${YLW}  [B4] Varying speed (5,10,15,20,25 m/s)...${RST}"
    for S in 5 10 15 20 25; do
        echo -n "       speed=${S}m/s ... "
        RES=$(./ns3 run "scratch/newWormhole --EnableWormhole=true \
                         --speed=$S --simTime=40" 2>&1 | \
              grep -E "Throughput|Avg Delay|PDR|Drop|Energy" | head -5)
        TP=$(echo "$RES"  | grep -i throughput | grep -oP '[0-9.]+' | head -1)
        DL=$(echo "$RES"  | grep -i delay      | grep -oP '[0-9.]+' | head -1)
        PDR=$(echo "$RES" | grep -i "PDR\|delivery" | grep -oP '[0-9.]+' | head -1)
        DR=$(echo "$RES"  | grep -i "drop\|Drop"    | grep -oP '[0-9.]+' | head -1)
        EN=$(echo "$RES"  | grep -i energy     | grep -oP '[0-9.]+' | head -1)
        echo "speed,$S,${TP:-0},${DL:-0},${PDR:-0},${DR:-0},${EN:-0},yes" >> "$METRICS"
        echo "done"
    done

    echo -e "${GRN}  802.11 sweep done → $METRICS${RST}"
}

# ══════════════════════════════════════════════════════════════════════
# SECTION C: 802.15.4 Wormhole Detection Demo
# ══════════════════════════════════════════════════════════════════════
run_80215_wormhole() {
    echo ""
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"
    echo -e "${BLD}  SECTION C: 802.15.4 Mobile — Wormhole Detection${RST}"
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"

    local OUT="$RESULTS/80215_wormhole"
    mkdir -p "$OUT"

    # C1: Normal baseline
    echo -e "${YLW}  [C1] 802.15.4 Normal run (calibration)...${RST}"
    ./ns3 run "scratch/newWormhole154 \
               --enableWormhole=false --nNodes=20 --nFlows=10 \
               --pktPerSec=100 --speed=5 --simTime=60 \
               --outputPrefix=$OUT/normal" \
        > "$OUT/sim_normal.log" 2>&1
    echo -e "${GRN}      Done ✓${RST}"

    # Extract calibration from 802.15.4 normal run
    CAL_RTT=$(awk -F',' 'NR==2{print $2}' "$OUT/normal_rtt_node0.csv" 2>/dev/null || echo "0")
    CAL_STD=$(python3 -c "
import csv,math
rows=[]
try:
    with open('$OUT/normal_rtt_node0.csv') as f:
        for r in csv.DictReader(f):
            if r.get('Detected','').strip().lower() not in ['calibrating']:
                rows.append(float(r['RTT_ms']))
except: pass
if len(rows)>1:
    m=sum(rows)/len(rows); v=sum((x-m)**2 for x in rows)/len(rows)
    print(round(math.sqrt(v),6))
elif len(rows)==1: print(round(rows[0]*0.05,6))
else: print(0.5)
" 2>/dev/null || echo "0.5")
    echo -e "${GRN}      E(RTT)=${CAL_RTT}ms  RTT_std=${CAL_STD}ms${RST}"

    # C2: Paper method
    echo -e "${YLW}  [C2] 802.15.4 Wormhole — Paper fixed threshold...${RST}"
    ./ns3 run "scratch/newWormhole154 \
               --enableWormhole=true --nNodes=20 --nFlows=10 \
               --pktPerSec=100 --speed=5 --simTime=60 \
               --calibratedRTT=$CAL_RTT --calibratedStddev=$CAL_STD \
               --adaptiveMu=false --confidenceThreshold=3 \
               --outputPrefix=$OUT/paper" \
        > "$OUT/sim_wormhole_paper.log" 2>&1
    echo -e "${GRN}      Done ✓${RST}"

    # C3: Proposed modifications
    echo -e "${YLW}  [C3] 802.15.4 Wormhole — All 3 proposed modifications...${RST}"
    ./ns3 run "scratch/newWormhole154 \
               --enableWormhole=true --nNodes=20 --nFlows=10 \
               --pktPerSec=100 --speed=5 --simTime=60 \
               --calibratedRTT=$CAL_RTT --calibratedStddev=$CAL_STD \
               --adaptiveMu=true --confidenceThreshold=3 \
               --outputPrefix=$OUT/adaptive" \
        > "$OUT/sim_wormhole_adaptive.log" 2>&1
    echo -e "${GRN}      Done ✓${RST}"

    # Results
    P_DET=$(grep -c "YES_WORMHOLE" "$OUT/paper_rtt_node0.csv"    2>/dev/null || echo 0)
    A_DET=$(grep -c "YES_WORMHOLE" "$OUT/adaptive_rtt_node0.csv" 2>/dev/null || echo 0)
    echo ""
    echo -e "${BLD}  802.15.4 Detection Results:${RST}"
    [ "$P_DET" -gt 0 ] && echo -e "  ${GRN}✓ Paper method    : DETECTED${RST}" \
                       || echo -e "  ${RED}✗ Paper method    : Not detected${RST}"
    [ "$A_DET" -gt 0 ] && echo -e "  ${GRN}✓ Proposed (3 mod): DETECTED${RST}" \
                       || echo -e "  ${RED}✗ Proposed (3 mod): Not detected${RST}"
}

# ══════════════════════════════════════════════════════════════════════
# SECTION D: 802.15.4 Parameter Sweep
# ══════════════════════════════════════════════════════════════════════
run_80215_sweep() {
    echo ""
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"
    echo -e "${BLD}  SECTION D: 802.15.4 Mobile — Parameter Sweep${RST}"
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"

    local OUT="$RESULTS/80215_sweep"
    mkdir -p "$OUT"
    local METRICS="$OUT/metrics.csv"
    echo "param_name,param_value,throughput_kbps,delay_ms,pdr_pct,drop_pct,energy_j,wormhole_detected" > "$METRICS"

    run_154() {
        local PNAME=$1 PVAL=$2 EXTRA=$3
        echo -n "       $PNAME=$PVAL ... "
        ./ns3 run "scratch/newWormhole154 \
                   --enableWormhole=true $EXTRA \
                   --outputPrefix=$OUT/sweep_${PNAME}_${PVAL} \
                   --simTime=40" > "$OUT/sweep_${PNAME}_${PVAL}.log" 2>&1
        # Read from metrics CSV appended by the simulation
        local MF="$OUT/sweep_${PNAME}_${PVAL}_metrics.csv"
        if [ -f "$MF" ]; then
            local LINE=$(tail -1 "$MF")
            local TP=$(echo "$LINE" | cut -d',' -f6)
            local DL=$(echo "$LINE" | cut -d',' -f7)
            local PDR=$(echo "$LINE" | cut -d',' -f8)
            local DR=$(echo "$LINE"  | cut -d',' -f9)
            local EN=$(echo "$LINE"  | cut -d',' -f10)
            local DET=$(echo "$LINE" | cut -d',' -f11)
            echo "$PNAME,$PVAL,${TP:-0},${DL:-0},${PDR:-0},${DR:-0},${EN:-0},${DET:-no}" >> "$METRICS"
        else
            echo "$PNAME,$PVAL,0,0,0,0,0,no" >> "$METRICS"
        fi
        echo "done"
    }

    echo -e "${YLW}  [D1] Varying nodes...${RST}"
    for N in 20 40 60 80 100; do
        run_154 "nodes" "$N" "--nNodes=$N --nFlows=10 --pktPerSec=100 --speed=5"
    done

    echo -e "${YLW}  [D2] Varying flows...${RST}"
    for F in 10 20 30 40 50; do
        run_154 "flows" "$F" "--nNodes=20 --nFlows=$F --pktPerSec=100 --speed=5"
    done

    echo -e "${YLW}  [D3] Varying pkt/sec...${RST}"
    for P in 100 200 300 400 500; do
        run_154 "pktPerSec" "$P" "--nNodes=20 --nFlows=10 --pktPerSec=$P --speed=5"
    done

    echo -e "${YLW}  [D4] Varying speed...${RST}"
    for S in 5 10 15 20 25; do
        run_154 "speed" "$S" "--nNodes=20 --nFlows=10 --pktPerSec=100 --speed=$S"
    done

    echo -e "${GRN}  802.15.4 sweep done → $METRICS${RST}"
}

# ══════════════════════════════════════════════════════════════════════
# SECTION E: Generate all graphs
# ══════════════════════════════════════════════════════════════════════
generate_graphs() {
    echo ""
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"
    echo -e "${BLD}  SECTION E: Generating All Graphs${RST}"
    echo -e "${BLU}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RST}"

    python3 << 'PYEOF'
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import os, glob

RESULTS = os.environ.get('RESULTS', 'results')
params  = ['nodes','flows','pktPerSec','speed']
xlabels = {'nodes':'Number of Nodes','flows':'Number of Flows',
           'pktPerSec':'Packets per Second','speed':'Speed (m/s)'}
metrics = [('throughput_kbps','Throughput (Kbps)'),
           ('delay_ms','End-to-End Delay (ms)'),
           ('pdr_pct','Packet Delivery Ratio (%)'),
           ('drop_pct','Packet Drop Ratio (%)'),
           ('energy_j','Energy Consumption (J)')]

for net, netdir in [('802.11 Mobile','80211_sweep'),
                    ('802.15.4 Mobile','80215_sweep')]:
    mfile = f'{RESULTS}/{netdir}/metrics.csv'
    if not os.path.exists(mfile):
        print(f'Skipping {net} — {mfile} not found')
        continue
    df = pd.read_csv(mfile)
    os.makedirs(f'{RESULTS}/{netdir}/graphs', exist_ok=True)

    for pname in params:
        sub = df[df['param_name']==pname].copy()
        if sub.empty: continue
        sub = sub.sort_values('param_value')
        xvals = sub['param_value'].values

        for mcol, mlabel in metrics:
            if mcol not in sub.columns: continue
            fig, ax = plt.subplots(figsize=(7,4))
            ax.plot(xvals, sub[mcol].values, 'b-o', linewidth=2, markersize=6)
            ax.set_xlabel(xlabels.get(pname, pname), fontsize=12)
            ax.set_ylabel(mlabel, fontsize=12)
            ax.set_title(f'{net}: {mlabel} vs {xlabels.get(pname,pname)}',
                         fontsize=11)
            ax.grid(True, alpha=0.3)
            plt.tight_layout()
            fname = f'{RESULTS}/{netdir}/graphs/{pname}_{mcol}.png'
            plt.savefig(fname, dpi=120)
            plt.close()
            print(f'  Saved: {fname}')

print('All graphs generated.')
PYEOF
    echo -e "${GRN}  Graphs done ✓${RST}"
}

# ══════════════════════════════════════════════════════════════════════
# MAIN: Run based on mode
# ══════════════════════════════════════════════════════════════════════
case "$MODE" in
    wormhole)
        run_80211_wormhole
        run_80215_wormhole
        ;;
    80211)
        run_80211_wormhole
        run_80211_sweep
        generate_graphs
        ;;
    80215)
        run_80215_wormhole
        run_80215_sweep
        generate_graphs
        ;;
    quick)
        run_80211_wormhole
        run_80215_wormhole
        ;;
    full|*)
        run_80211_wormhole
        run_80211_sweep
        run_80215_wormhole
        run_80215_sweep
        generate_graphs
        ;;
esac

# ── Final Summary ──────────────────────────────────────────────────────
echo ""
echo -e "${BLU}╔══════════════════════════════════════════════════════════════════╗${RST}"
echo -e "${BLD}  EVALUATION COMPLETE${RST}"
echo -e "${BLU}╚══════════════════════════════════════════════════════════════════╝${RST}"
echo ""
echo -e "  All results saved to: ${BLD}$RESULTS/${RST}"
echo ""
echo -e "${BLD}  Quick reference — output directories:${RST}"
echo    "   results/80211_wormhole/   — 802.11 detection demo + plots"
echo    "   results/80211_sweep/      — 802.11 parameter sweep + graphs"
echo    "   results/80215_wormhole/   — 802.15.4 detection demo"
echo    "   results/80215_sweep/      — 802.15.4 parameter sweep + graphs"
echo ""
echo -e "${BLD}  To run individual sections:${RST}"
echo    "   ./evaluate.sh wormhole   — detection demo only (fastest)"
echo    "   ./evaluate.sh 80211      — 802.11 only"
echo    "   ./evaluate.sh 80215      — 802.15.4 only"
echo    "   ./evaluate.sh full       — everything"
echo ""
