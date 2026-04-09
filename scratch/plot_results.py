#!/usr/bin/env python3
"""
plot_results.py
Generates:
  1. Table 1  — RTT estimation (matches paper's Table 1)
  2. Figure 2a — Throughput in presence of wormhole
  3. Figure 2b — Goodput in presence of wormhole

Run BOTH simulations first:
  ./ns3 run "scratch/newWormhole --EnableWormhole=true"
  ./ns3 run "scratch/newWormhole --EnableWormhole=false"

Then run this script from the ns-3.45-wormhole directory:
  python3 plot_results.py
"""

import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.ticker as ticker
import os
import sys

# ── File paths (relative to ns-3.45-wormhole directory) ──────────────────────
RTT_WORMHOLE = "rtt_wormhole.csv"
RTT_NORMAL   = "rtt_normal.csv"
FLOW_WORM    = "flow_wormhole.csv"
FLOW_NORM    = "flow_normal.csv"

# ── Check files exist ─────────────────────────────────────────────────────────
missing = [f for f in [RTT_WORMHOLE, RTT_NORMAL, FLOW_WORM, FLOW_NORM]
           if not os.path.exists(f)]
if missing:
    print("ERROR: Missing files:", missing)
    print("Run both simulations first (EnableWormhole=true and false)")
    sys.exit(1)

# ─────────────────────────────────────────────────────────────────────────────
# 1.  TABLE 1 — RTT Estimation
# ─────────────────────────────────────────────────────────────────────────────
rtt_w = pd.read_csv(RTT_WORMHOLE)

# Convert ns to ms for readability
rtt_w["OldRTT_ms"]      = rtt_w["OldRTT_ns"]      / 1e6
rtt_w["NewRTT_ms"]      = rtt_w["NewRTT_ns"]      / 1e6
rtt_w["ExpectedRTT_ms"] = rtt_w["ExpectedRTT_ns"] / 1e6
rtt_w["Diff_ms"]        = (rtt_w["NewRTT_ms"] - rtt_w["ExpectedRTT_ms"]).abs()
rtt_w["Detected"]       = rtt_w["Diff_ms"] > 2.5

# Print Table 1 (first 15 rows matching paper style)
table = rtt_w[["SimTime_s", "OldRTT_ms", "NewRTT_ms", "ExpectedRTT_ms",
               "Diff_ms", "Detected"]].head(15)

print("\n" + "="*80)
print("TABLE 1 — RTT Estimation Over Packet Transmission (Wormhole ON)")
print("="*80)
print(f"{'SimTime(s)':<14} {'Old RTT(ms)':<15} {'New RTT(ms)':<15} "
      f"{'Exp RTT(ms)':<14} {'|A-E|(ms)':<12} {'Detected'}")
print("-"*80)
for _, row in table.iterrows():
    print(f"{row.SimTime_s:<14.4f} {row.OldRTT_ms:<15.4f} {row.NewRTT_ms:<15.4f} "
          f"{row.ExpectedRTT_ms:<14.1f} {row.Diff_ms:<12.4f} "
          f"{'YES ***' if row.Detected else 'No'}")
print("="*80)
print(f"mu threshold = 2.5 ms  |  Total samples = {len(rtt_w)}")
print()

# Save Table 1 as CSV
table.to_csv("table1_rtt.csv", index=False)
print("Table 1 saved to: table1_rtt.csv")

# ─────────────────────────────────────────────────────────────────────────────
# 2.  RTT Over Time Plot (bonus — shows wormhole vs normal)
# ─────────────────────────────────────────────────────────────────────────────
rtt_n = pd.read_csv(RTT_NORMAL)
rtt_n["NewRTT_ms"] = rtt_n["NewRTT_ns"] / 1e6
rtt_w["NewRTT_ms"] = rtt_w["NewRTT_ns"] / 1e6

fig0, ax0 = plt.subplots(figsize=(10, 4))
ax0.plot(rtt_w["SimTime_s"], rtt_w["NewRTT_ms"],
         color="red",  label="With Wormhole",    linewidth=1.2)
ax0.plot(rtt_n["SimTime_s"], rtt_n["NewRTT_ms"],
         color="blue", label="Without Wormhole", linewidth=1.2, linestyle="--")
ax0.axhline(y=40.0,  color="green",  linestyle=":",  linewidth=1, label="E(RTT) = 40ms")
ax0.axhline(y=42.5,  color="orange", linestyle=":",  linewidth=1, label="mu threshold (42.5ms)")
ax0.set_xlabel("Simulation Time (s)")
ax0.set_ylabel("RTT (ms)")
ax0.set_title("RTT Over Time: Wormhole vs Normal")
ax0.legend()
ax0.grid(True, alpha=0.3)
plt.tight_layout()
plt.savefig("rtt_comparison.png", dpi=150)
print("RTT comparison plot saved to: rtt_comparison.png")

# ─────────────────────────────────────────────────────────────────────────────
# 3.  FIGURE 2a — Throughput in presence of wormhole
# ─────────────────────────────────────────────────────────────────────────────
flow_w = pd.read_csv(FLOW_WORM)
flow_n = pd.read_csv(FLOW_NORM)

# Filter only the main data flow (Node0 -> Node3)
main_src = "10.0.1.1"
main_dst = "10.0.1.4"

def get_main_flow(df):
    mask = (df["Src"] == main_src) & (df["Dst"] == main_dst)
    return df[mask]

main_w = get_main_flow(flow_w)
main_n = get_main_flow(flow_n)

# For x-axis "Nodes" — we use FlowId as a proxy for node involvement
# To match paper's style, we show throughput per flow across all flows
nodes_w = flow_w["FlowId"].values
tput_w  = flow_w["Throughput_Kbps"].values
nodes_n = flow_n["FlowId"].values
tput_n  = flow_n["Throughput_Kbps"].values

fig1, ax1 = plt.subplots(figsize=(8, 5))
ax1.plot(nodes_w, tput_w, "r-o", linewidth=2, markersize=5, label="With Wormhole")
ax1.plot(nodes_n, tput_n, "b--s", linewidth=2, markersize=5, label="Without Wormhole")
ax1.set_xlabel("Flow ID (Node involvement)")
ax1.set_ylabel("Throughput (Kbps)")
ax1.set_title("AODV Throughput in Presence of Wormhole")
ax1.legend()
ax1.grid(True, alpha=0.3)
ax1.xaxis.set_major_locator(ticker.MaxNLocator(integer=True))
plt.tight_layout()
plt.savefig("throughput_comparison.png", dpi=150)
print("Figure 2a saved to: throughput_comparison.png")

# ─────────────────────────────────────────────────────────────────────────────
# 4.  FIGURE 2b — Goodput in presence of wormhole
# ─────────────────────────────────────────────────────────────────────────────
gput_w = flow_w["Goodput_Kbps"].values
gput_n = flow_n["Goodput_Kbps"].values

fig2, ax2 = plt.subplots(figsize=(8, 5))
ax2.plot(nodes_w, gput_w, "r-o", linewidth=2, markersize=5, label="With Wormhole")
ax2.plot(nodes_n, gput_n, "b--s", linewidth=2, markersize=5, label="Without Wormhole")
ax2.set_xlabel("Flow ID (Node involvement)")
ax2.set_ylabel("Goodput (Kbps)")
ax2.set_title("AODV Goodput in Presence of Wormhole")
ax2.legend()
ax2.grid(True, alpha=0.3)
ax2.xaxis.set_major_locator(ticker.MaxNLocator(integer=True))
plt.tight_layout()
plt.savefig("goodput_comparison.png", dpi=150)
print("Figure 2b saved to: goodput_comparison.png")

# ─────────────────────────────────────────────────────────────────────────────
# 5.  Summary printout
# ─────────────────────────────────────────────────────────────────────────────
print("\n" + "="*50)
print("SUMMARY")
print("="*50)

if not main_w.empty:
    print(f"Main flow (Node0->Node3) WITH wormhole:")
    print(f"  Throughput : {main_w['Throughput_Kbps'].values[0]:.2f} Kbps")
    print(f"  Goodput    : {main_w['Goodput_Kbps'].values[0]:.2f} Kbps")
    print(f"  Lost pkts  : {main_w['LostPackets'].values[0]}")
    print(f"  Avg delay  : {main_w['AvgDelay_ms'].values[0]:.2f} ms")

if not main_n.empty:
    print(f"Main flow (Node0->Node3) WITHOUT wormhole:")
    print(f"  Throughput : {main_n['Throughput_Kbps'].values[0]:.2f} Kbps")
    print(f"  Goodput    : {main_n['Goodput_Kbps'].values[0]:.2f} Kbps")
    print(f"  Lost pkts  : {main_n['LostPackets'].values[0]}")
    print(f"  Avg delay  : {main_n['AvgDelay_ms'].values[0]:.2f} ms")

first_detection = rtt_w[rtt_w["Detected"]].head(1)
if not first_detection.empty:
    t = first_detection["SimTime_s"].values[0]
    d = first_detection["Diff_ms"].values[0]
    print(f"\nWormhole first detected at t={t:.4f}s")
    print(f"  |A(RTT)-E(RTT)| = {d:.4f}ms  > mu=2.5ms")
else:
    print("\nNo wormhole detection triggered.")

print("\nOutput files:")
print("  table1_rtt.csv           — Table 1 data")
print("  rtt_comparison.png       — RTT over time")
print("  throughput_comparison.png — Figure 2a")
print("  goodput_comparison.png    — Figure 2b")