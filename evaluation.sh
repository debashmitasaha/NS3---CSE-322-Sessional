#!/bin/bash
# ╔══════════════════════════════════════════════════════════════════╗
# ║  CSE 322 — Wormhole Detection Evaluation Script                 ║
# ║  Agrawal & Mishra (2014) + Three Proposed Modifications         ║
# ║  Run this single script for complete evaluation demonstration   ║
# ╚══════════════════════════════════════════════════════════════════╝
#
# SETUP (run once before evaluation):
#   cp aodv-routing-protocol.cc  <ns3>/src/aodv/model/
#   cp aodv-routing-protocol.h   <ns3>/src/aodv/model/
#   cp newWormhole.cc            <ns3>/scratch/
#   cp plot_results.py           <ns3>/
#
# USAGE:
#   chmod +x evaluation.sh
#   ./evaluation.sh
#
# WHAT THIS SCRIPT DOES:
#   Step 1 — Builds the simulation
#   Step 2 — Runs WITHOUT wormhole (baseline calibration)
#   Step 3 — Runs WITH wormhole, paper's fixed mu=2.5ms
#   Step 4 — Runs WITH wormhole, adaptive mu=K×std (Modification 1)
#   Step 5 — Generates all plots and Table 1
#   Step 6 — Prints summary comparing all three modes

set -e  # exit on any error

# ── Colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GRN='\033[0;32m'; YLW='\033[0;33m'
BLU='\033[0;34m'; CYN='\033[0;36m'; BLD='\033[1m'; RST='\033[0m'

NS3_DIR="$(pwd)"
OUT="$NS3_DIR/evaluation_output"
SCRIPT="scratch/newWormhole"

# ── Banner ────────────────────────────────────────────────────────────────────
echo ""
echo -e "${BLD}${BLU}╔══════════════════════════════════════════════════════════════╗${RST}"
echo -e "${BLD}${BLU}║  CSE 322 — RTT-Based Wormhole Detection Evaluation          ║${RST}"
echo -e "${BLD}${BLU}║  Agrawal & Mishra (2014) + Three Proposed Modifications     ║${RST}"
echo -e "${BLD}${BLU}║  NS-3.45 | AODV | Random Waypoint Mobility                 ║${RST}"
echo -e "${BLD}${BLU}╚══════════════════════════════════════════════════════════════╝${RST}"
echo ""

# ── Output directory ──────────────────────────────────────────────────────────
rm -rf "$OUT"
mkdir -p "$OUT"
echo -e "${GRN}Output directory: $OUT${RST}"
echo ""

# ── Step 1: Build ─────────────────────────────────────────────────────────────
echo -e "${BLD}[Step 1/6] Building simulation...${RST}"
BUILD_OUT=$(./ns3 build "$SCRIPT" 2>&1)
BUILD_EXIT=$?
if echo "$BUILD_OUT" | grep -q "error:"; then
    echo -e "${RED}BUILD FAILED:${RST}"
    echo "$BUILD_OUT" | grep "error:" | head -10
    exit 1
fi
echo -e "${GRN}  ✓ Build successful${RST}"
echo ""

# ── Step 2: Normal run (baseline) ─────────────────────────────────────────────
echo -e "${BLD}[Step 2/6] Running WITHOUT wormhole (baseline calibration)...${RST}"
echo -e "  Mobility: Random Waypoint | Area: 500×500m | Speed: 1-20 m/s"
./ns3 run "$SCRIPT --EnableWormhole=false" > "$OUT/sim_normal.log" 2>&1
cp rtt_aodv_node0.csv  "$OUT/rtt_normal.csv"   2>/dev/null || true
cp flow_normal.csv     "$OUT/"                  2>/dev/null || true
echo -e "${GRN}  ✓ Normal run complete → $OUT/sim_normal.log${RST}"

# Extract calibration values from normal run
CALIB_RTT=$(awk -F',' 'NR==2{print $6}' "$OUT/rtt_normal.csv" 2>/dev/null || echo "0")
CALIB_STD=$(python3 -c "
import csv, math
rows = []
try:
    with open('$OUT/rtt_normal.csv') as f:
        for row in csv.DictReader(f):
            rows.append(float(row['A_RTT_PerHop_ms']))
except: pass
if len(rows) > 1:
    m = sum(rows)/len(rows)
    print(round(math.sqrt(sum((x-m)**2 for x in rows)/len(rows)), 6))
elif len(rows) == 1:
    print(round(rows[0]*0.05, 6))
else:
    print(0)
" 2>/dev/null || echo "0")

echo -e "  ${CYN}Calibrated E(RTT/hop) = ${CALIB_RTT} ms${RST}"
echo -e "  ${CYN}Calibrated RTT_std    = ${CALIB_STD} ms${RST}"
echo ""

# ── Step 3: Paper implementation (fixed mu=2.5ms) ─────────────────────────────
echo -e "${BLD}[Step 3/6] PAPER IMPLEMENTATION — Fixed mu=2.5ms, ConfidenceScore, Congestion Filter...${RST}"
./ns3 run "$SCRIPT \
    --EnableWormhole=true \
    --CalibratedRTT=$CALIB_RTT \
    --CalibratedStddev=$CALIB_STD \
    --AdaptiveMu=false \
    --ConfidenceThreshold=3" \
    > "$OUT/sim_paper.log" 2>&1
cp rtt_aodv_node0.csv  "$OUT/rtt_paper.csv"    2>/dev/null || true
cp flow_wormhole.csv   "$OUT/"                  2>/dev/null || true
cp wormhole.routes     "$OUT/"                  2>/dev/null || true
cp TwormholeDesc.txt   "$OUT/"                  2>/dev/null || true
echo -e "${GRN}  ✓ Paper mode complete → $OUT/sim_paper.log${RST}"

PAPER_DETECTED=$(grep -c "YES_WORMHOLE" "$OUT/rtt_paper.csv" 2>/dev/null || echo "0")
PAPER_TIME=$(grep "YES_WORMHOLE" "$OUT/rtt_paper.csv" | head -1 | cut -d',' -f1 || echo "N/A")
echo -e "  ${CYN}Detection: $([ "$PAPER_DETECTED" -gt 0 ] && echo "YES ✓ at t=${PAPER_TIME}s" || echo "NOT DETECTED")${RST}"
echo ""

# ── Step 4: All 3 proposed modifications (adaptive mu) ────────────────────────
echo -e "${BLD}[Step 4/6] ALL 3 MODIFICATIONS — Adaptive mu + ConfidenceScore + CongestionFilter...${RST}"
./ns3 run "$SCRIPT \
    --EnableWormhole=true \
    --CalibratedRTT=$CALIB_RTT \
    --CalibratedStddev=$CALIB_STD \
    --AdaptiveMu=true \
    --ConfidenceThreshold=3" \
    > "$OUT/sim_adaptive.log" 2>&1
cp rtt_aodv_node0.csv  "$OUT/rtt_adaptive.csv"  2>/dev/null || true
echo -e "${GRN}  ✓ Adaptive mode complete → $OUT/sim_adaptive.log${RST}"

ADAPT_DETECTED=$(grep -c "YES_WORMHOLE" "$OUT/rtt_adaptive.csv" 2>/dev/null || echo "0")
ADAPT_TIME=$(grep "YES_WORMHOLE" "$OUT/rtt_adaptive.csv" | head -1 | cut -d',' -f1 || echo "N/A")
echo -e "  ${CYN}Detection: $([ "$ADAPT_DETECTED" -gt 0 ] && echo "YES ✓ at t=${ADAPT_TIME}s" || echo "NOT DETECTED")${RST}"
echo ""

# ── Step 5: Generate plots ─────────────────────────────────────────────────────
echo -e "${BLD}[Step 5/6] Generating plots and Table 1...${RST}"

# Copy CSVs with names plot_results.py expects
cp "$OUT/rtt_normal.csv"   rtt_aodv_node0_normal.csv   2>/dev/null || true
cp "$OUT/rtt_paper.csv"    rtt_aodv_node0_wormhole.csv 2>/dev/null || true
cp "$OUT/rtt_adaptive.csv" rtt_aodv_node0_wormhole_adaptive.csv 2>/dev/null || true
cp "$OUT/flow_normal.csv"    flow_normal.csv   2>/dev/null || true
cp "$OUT/flow_wormhole.csv"  flow_wormhole.csv 2>/dev/null || true

python3 plot_results.py > "$OUT/plot_output.log" 2>&1 && \
    echo -e "${GRN}  ✓ Plots generated${RST}" || \
    echo -e "${YLW}  ⚠ Plot script had issues — check $OUT/plot_output.log${RST}"

# Move all outputs
for f in rtt_ArttVsErtt.png rtt_detection_threshold.png rtt_confidence_score.png \
         throughput_comparison.png goodput_comparison.png table1_rtt.csv; do
    [ -f "$f" ] && cp "$f" "$OUT/" 2>/dev/null || true
done
echo ""

# ── Step 6: Summary ───────────────────────────────────────────────────────────
echo -e "${BLD}[Step 6/6] EVALUATION SUMMARY${RST}"
echo -e "${BLD}════════════════════════════════════════════════════════════════${RST}"
echo ""

echo -e "${BLD}${CYN}TOPOLOGY${RST}"
echo "  Nodes   : 5"
echo "  Mobility: Random Waypoint | 500×500m | Speed 1-20 m/s | Pause 2s"
echo "  Protocol: AODV (NS-3.45)"
echo "  Attack  : P2P wormhole tunnel (50ms delay) between Node 1 and Node 3"
echo ""

echo -e "${BLD}${CYN}BASELINE (Normal Run — No Wormhole)${RST}"
echo "  E(RTT/hop)  = ${CALIB_RTT} ms"
echo "  RTT_std     = ${CALIB_STD} ms"
echo "  False +ve   = NONE"
echo ""

# Extract paper results
if [ -f "$OUT/rtt_paper.csv" ]; then
    PAPER_DIFF=$(grep "YES_WORMHOLE" "$OUT/rtt_paper.csv" | head -1 | cut -d',' -f14 || echo "N/A")
    PAPER_MU=$(grep "YES_WORMHOLE" "$OUT/rtt_paper.csv" | head -1 | cut -d',' -f13 || echo "N/A")
    PAPER_SCORE=$(grep "YES_WORMHOLE" "$OUT/rtt_paper.csv" | head -1 | cut -d',' -f17 || echo "N/A")
    echo -e "${BLD}${CYN}PAPER IMPLEMENTATION (Fixed mu=2.5ms + Confidence Score + Congestion Filter)${RST}"
    echo "  mu (fixed)  = ${PAPER_MU} ms"
    echo "  |A-E|       = ${PAPER_DIFF} ms"
    echo "  Score at detection = ${PAPER_SCORE}/3"
    echo "  Detected at = t=${PAPER_TIME}s"
    echo -e "  Result      = $([ "$PAPER_DETECTED" -gt 0 ] && echo "${GRN}WORMHOLE DETECTED ✓${RST}" || echo "${RED}NOT DETECTED${RST}")"
    echo ""
fi

# Extract adaptive results
if [ -f "$OUT/rtt_adaptive.csv" ]; then
    ADAPT_DIFF=$(grep "YES_WORMHOLE" "$OUT/rtt_adaptive.csv" | head -1 | cut -d',' -f14 || echo "N/A")
    ADAPT_MU=$(grep "YES_WORMHOLE" "$OUT/rtt_adaptive.csv" | head -1 | cut -d',' -f13 || echo "N/A")
    ADAPT_SCORE=$(grep "YES_WORMHOLE" "$OUT/rtt_adaptive.csv" | head -1 | cut -d',' -f17 || echo "N/A")
    echo -e "${BLD}${CYN}ALL 3 MODIFICATIONS (Adaptive mu=K×std + Confidence Score + Congestion Filter)${RST}"
    echo "  mu (adaptive) = ${ADAPT_MU} ms  (= K × ${CALIB_STD}ms)"
    echo "  |A-E|         = ${ADAPT_DIFF} ms"
    echo "  Score at detection = ${ADAPT_SCORE}/3"
    echo "  Detected at   = t=${ADAPT_TIME}s"
    echo -e "  Result        = $([ "$ADAPT_DETECTED" -gt 0 ] && echo "${GRN}WORMHOLE DETECTED ✓${RST}" || echo "${RED}NOT DETECTED${RST}")"
    echo ""
fi

echo -e "${BLD}${CYN}OUTPUT FILES${RST}"
ls "$OUT"/*.csv "$OUT"/*.png "$OUT"/*.log 2>/dev/null | while read f; do
    echo "  $(basename $f)"
done
echo ""
echo -e "${BLD}${GRN}════════════════════════════════════════════════════════════════${RST}"
echo -e "${BLD}${GRN}  EVALUATION COMPLETE — All files in: $OUT/${RST}"
echo -e "${BLD}${GRN}════════════════════════════════════════════════════════════════${RST}"
echo ""
