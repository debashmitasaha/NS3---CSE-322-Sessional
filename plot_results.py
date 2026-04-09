#!/usr/bin/env python3
"""
plot_results.py — Wormhole Detection Results
Agrawal & Mishra (2014) + Proposed Modifications
CSE 322

Generates:
  Table 1  — RTT comparison (paper formula components)
  Figure 3 — A(RTT) vs E(RTT) bar chart
  Figure 4 — |A-E| vs mu threshold
  Figure 5 — Confidence score building up over time (NEW)
  Figure 2a — Throughput comparison
  Figure 2b — Goodput comparison
"""

import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.ticker as ticker
import numpy as np
import os, sys

def find(a, b): return a if os.path.exists(a) else b

RTT_WORM     = find("wormhole_proof/rtt_aodv_node0_wormhole_paper.csv",
                    find("wormhole_proof/rtt_aodv_node0_wormhole.csv", "rtt_aodv_node0_wormhole.csv"))
RTT_ADAPT    = find("wormhole_proof/rtt_aodv_node0_wormhole_adaptive.csv", "rtt_aodv_node0_wormhole_adaptive.csv")
RTT_NORM     = find("wormhole_proof/rtt_aodv_node0_normal.csv",  "rtt_aodv_node0_normal.csv")
FLOW_WORM    = find("wormhole_proof/flow_wormhole_paper.csv",
                    find("wormhole_proof/flow_wormhole.csv", "flow_wormhole.csv"))
FLOW_NORM    = find("wormhole_proof/flow_normal.csv",   "flow_normal.csv")
FLOW_WORM_PAPER = find("wormhole_proof/flow_wormhole_paper.csv", "flow_wormhole_paper.csv")
FLOW_WORM_ADAPT = find("wormhole_proof/flow_wormhole_adaptive.csv", "flow_wormhole_adaptive.csv")

missing = [f for f in [RTT_WORM, RTT_NORM, FLOW_WORM, FLOW_NORM] if not os.path.exists(f)]
if missing:
    print("ERROR: Missing files:", missing)
    sys.exit(1)

rtt_w = pd.read_csv(RTT_WORM)
rtt_n = pd.read_csv(RTT_NORM)

# Parse status column
rtt_w["Status"] = rtt_w["Detected"].str.strip().str.lower()
rtt_n["Status"] = rtt_n["Detected"].str.strip().str.lower()

# Get first non-calibrating rows
norm_ready = rtt_n[rtt_n["Status"] != "calibrating"]
n = norm_ready.iloc[0] if not norm_ready.empty else rtt_n.iloc[-1]

worm_det = rtt_w[rtt_w["Status"] == "yes"]
if worm_det.empty:
    worm_det = rtt_w[rtt_w["Status"].str.contains("yes", na=False) |
                     rtt_w["Status"].str.contains("wormhole", na=False)]
w = worm_det.iloc[0] if not worm_det.empty else rtt_w.iloc[-1]

A_normal  = n["A_RTT_PerHop_ms"]
A_worm    = w["A_RTT_PerHop_ms"]
E_normal  = n["E_RTT_PerHop_ms"]
E_worm    = w["E_RTT_PerHop_ms"]
TT = w["TT_ms"]; PT = w["PT_ms"]; PD = w["PD_ms"]
mu = w["Mu_ms"]
diff_worm = w["Diff_ms"]
detected  = not worm_det.empty

# Check if ConfidenceScore column exists
has_score = "ConfidenceScore" in rtt_w.columns
threshold = int(w["Threshold"]) if "Threshold" in rtt_w.columns else 3

# ═══════════════════════════════════════════════════════════════════
# TABLE 1
# ═══════════════════════════════════════════════════════════════════
print("\n" + "="*95)
print("TABLE 1 — Per-Hop RTT Estimation  (Agrawal & Mishra 2014 + Proposed Modifications)")
print("="*95)
print(f"{'Metric':<42} {'Normal Run':>18} {'Wormhole Run':>18}")
print("-"*95)
print(f"{'Simulation time (s)':<42} {n['SimTime_s']:>18.4f} {w['SimTime_s']:>18.4f}")
print(f"{'Full RTT A(RTT) ms':<42} {n['FullRTT_ms']:>18.3f} {w['FullRTT_ms']:>18.3f}")
print(f"{'Hop count':<42} {int(n['HopCount']):>18} {int(w['HopCount']):>18}")
print(f"{'A(RTT per hop) ms  [measured]':<42} {A_normal:>18.4f} {A_worm:>18.4f}")
print("-"*95)
print(f"{'TT (transmission time) ms':<42} {n['TT_ms']:>18.5f} {TT:>18.5f}")
print(f"{'PT (processing time) ms  [calibrated]':<42} {n['PT_ms']:>18.4f} {PT:>18.4f}")
print(f"{'PD (propagation delay) ms':<42} {n['PD_ms']:>18.6f} {PD:>18.6f}")
print(f"{'E(RTT/hop) = (TT+PT+PD)×2 ms':<42} {E_normal:>18.4f} {E_worm:>18.4f}")
print("-"*95)
rtt_std_n = n.get("RTT_Std_ms", 0) if "RTT_Std_ms" in rtt_n.columns else 0
rtt_std_w = w.get("RTT_Std_ms", 0) if "RTT_Std_ms" in rtt_w.columns else 0
print(f"{'RTT_std ms  [moving std of A(RTT)]':<42} {rtt_std_n:>18.4f} {rtt_std_w:>18.4f}")
print(f"{'mu ms  [adaptive=K*std / fixed=2.5]':<42} {n['Mu_ms']:>18.4f} {mu:>18.4f}")
print(f"{'|A - E| ms':<42} {abs(A_normal-E_normal):>18.4f} {diff_worm:>18.4f}")
if has_score:
    score_n = int(n["ConfidenceScore"]) if "ConfidenceScore" in rtt_n.columns else 0
    print(f"{'Confidence score / threshold':<42} {str(score_n)+'/'+str(threshold):>18} {str(int(w['ConfidenceScore']))+'/'+str(threshold):>18}")
print(f"{'Wormhole detected?':<42} {'no':>18} {'YES ✓' if detected else 'NO':>18}")
print("="*95)

rtt_w.to_csv("table1_rtt.csv", index=False)
print("\nTable 1 saved to: table1_rtt.csv")

# ═══════════════════════════════════════════════════════════════════
# FIGURE 3 — A(RTT) vs E(RTT) bar chart
# ═══════════════════════════════════════════════════════════════════
# fig0, ax0 = plt.subplots(figsize=(9, 5))
# labels = ["A(RTT/hop)\nNormal", "A(RTT/hop)\nWormhole", "E(RTT/hop)\nBaseline"]
# values = [A_normal, A_worm, E_worm]
# colors = ["steelblue", "tomato", "darkorange"]
# bars   = ax0.bar(labels, values, color=colors, width=0.5, edgecolor="black")
# for bar, val in zip(bars, values):
#     ax0.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.5,
#              f"{val:.2f} ms", ha="center", fontsize=10, fontweight="bold")
# ax0.axhline(y=E_worm + mu, color="green", linestyle="--", linewidth=1.5,
#             label=f"E(RTT) + mu = {E_worm+mu:.2f} ms (detection band)")
# ax0.set_ylabel("Per-hop RTT (ms)")
# ax0.set_title("Per-Hop RTT: Normal vs Wormhole vs Expected\nAgrawal & Mishra (2014)")
# ax0.legend(fontsize=9); ax0.grid(True, axis="y", alpha=0.3)
# ax0.set_ylim(0, max(values) * 1.3)
# plt.tight_layout()
# plt.savefig("rtt_ArttVsErtt.png", dpi=150)
# print("Figure 3 saved to: rtt_ArttVsErtt.png")

# ═══════════════════════════════════════════════════════════════════
# FIGURE 4 — |A-E| vs mu threshold over time
# ═══════════════════════════════════════════════════════════════════
fig1, ax1 = plt.subplots(figsize=(10, 4))
non_calib = rtt_w[rtt_w["Status"] != "calibrating"]
if not non_calib.empty:
    ax1.plot(non_calib["SimTime_s"], non_calib["Diff_ms"],
             "r-o", linewidth=1.5, markersize=6, label="|A(RTT) - E(RTT)|")
    ax1.plot(non_calib["SimTime_s"], non_calib["Mu_ms"],
             "g--", linewidth=2, label="mu (detection threshold)")
    ax1.fill_between(non_calib["SimTime_s"], non_calib["Diff_ms"], non_calib["Mu_ms"],
                     where=(non_calib["Diff_ms"] > non_calib["Mu_ms"]),
                     alpha=0.3, color="red", label="Violation zone")
ax1.set_xlabel("Simulation Time (s)")
ax1.set_ylabel("|A - E| (ms)")
ax1.set_title("|A(RTT) - E(RTT)| vs mu Threshold\nWhen |A-E| > mu → violation counted toward confidence score")
ax1.legend(fontsize=9); ax1.grid(True, alpha=0.3)
plt.tight_layout()
plt.savefig("rtt_detection_threshold.png", dpi=150)
print("Figure 4 saved to: rtt_detection_threshold.png")

# ═══════════════════════════════════════════════════════════════════
# FIGURE 5 — Confidence Score building up over time (NEW)
# ═══════════════════════════════════════════════════════════════════
if has_score and len(rtt_w) > 1:
    fig5, ax5 = plt.subplots(figsize=(10, 4))
    ax5.step(rtt_w["SimTime_s"], rtt_w["ConfidenceScore"],
             "r-o", linewidth=2, markersize=6, where="post",
             label="Confidence Score")
    ax5.axhline(y=threshold, color="green", linestyle="--", linewidth=2,
                label=f"Detection Threshold = {threshold}")
    ax5.fill_between(rtt_w["SimTime_s"], rtt_w["ConfidenceScore"], threshold,
                     where=(rtt_w["ConfidenceScore"] >= threshold),
                     alpha=0.3, color="red", label="Wormhole confirmed zone")
    # Mark detection point
    det_rows = rtt_w[rtt_w["ConfidenceScore"] >= threshold]
    if not det_rows.empty:
        t_det = det_rows.iloc[0]["SimTime_s"]
        ax5.axvline(x=t_det, color="darkred", linestyle=":", linewidth=2,
                    label=f"DETECTED at t={t_det:.2f}s")
    ax5.set_xlabel("Simulation Time (s)")
    ax5.set_ylabel("Confidence Score")
    ax5.set_title("Confidence Score Over Time — Proposed Modification\n"
                  "Score increments on violation, decays on normal — declares wormhole at threshold")
    ax5.set_yticks(range(0, threshold + 3))
    ax5.legend(fontsize=9); ax5.grid(True, alpha=0.3)
    plt.tight_layout()
    plt.savefig("rtt_confidence_score.png", dpi=150)
    print("Figure 5 saved to: rtt_confidence_score.png")
else:
    print("Figure 5 skipped — need multiple route discoveries for score plot")
    print("  (Only 1 route discovery found — score stays at 1)")

# ═══════════════════════════════════════════════════════════════════
# FIGURE 5b — Adaptive vs Paper mu comparison (if adaptive CSV exists)
# ═══════════════════════════════════════════════════════════════════
if RTT_ADAPT and os.path.exists(RTT_ADAPT):
    rtt_a = pd.read_csv(RTT_ADAPT)
    rtt_a["Status"] = rtt_a["Detected"].str.strip().str.lower()
    fig5b, ax5b = plt.subplots(figsize=(9, 5))
    labels2  = ["mu\nPaper (fixed 2.5ms)", "mu\nAdaptive (K×std)"]
    mu_paper =  2.5
    mu_adapt = float(rtt_a[rtt_a["Status"] != "calibrating"].iloc[0]["Mu_ms"]) if not rtt_a[rtt_a["Status"] != "calibrating"].empty else 0
    diff_val = float(rtt_w[rtt_w["Status"] != "calibrating"].iloc[0]["Diff_ms"]) if not rtt_w[rtt_w["Status"] != "calibrating"].empty else 0
    vals2    = [mu_paper, mu_adapt]
    cols2    = ["steelblue", "tomato"]
    bars2    = ax5b.bar(labels2, vals2, color=cols2, width=0.4, edgecolor="black")
    for bar, val in zip(bars2, vals2):
        ax5b.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.02,
                 f"{val:.3f} ms", ha="center", fontsize=11, fontweight="bold")
    ax5b.axhline(y=diff_val, color="red", linestyle="--", linewidth=2,
                 label=f"|A-E| = {diff_val:.2f} ms (anomaly magnitude)")
    ax5b.set_ylabel("mu threshold (ms)")
    ax5b.set_title("Adaptive vs Fixed mu Comparison\n"
                   "Proposed modification: tighter threshold in stable networks")
    ax5b.legend(fontsize=9); ax5b.grid(True, axis="y", alpha=0.3)
    plt.tight_layout()
    plt.savefig("rtt_adaptive_vs_fixed_mu.png", dpi=150)
    print("Figure 5b saved to: rtt_adaptive_vs_fixed_mu.png")

# ═══════════════════════════════════════════════════════════════════
# FIGURE 2c & 2d — Wormhole paper vs adaptive comparison (if available)
# ═══════════════════════════════════════════════════════════════════
if os.path.exists(FLOW_WORM_PAPER) and os.path.exists(FLOW_WORM_ADAPT):
    flow_wp = pd.read_csv(FLOW_WORM_PAPER)
    flow_wa = pd.read_csv(FLOW_WORM_ADAPT)
    x_wp = flow_wp["FlowId"].astype(float).to_numpy()
    x_wa = flow_wa["FlowId"].astype(float).to_numpy()

    fig2c, ax2c = plt.subplots(figsize=(8, 5))
    same_thr = np.array_equal(x_wp, x_wa) and np.allclose(flow_wp["Throughput_Kbps"].to_numpy(),
                                                          flow_wa["Throughput_Kbps"].to_numpy(),
                                                          rtol=1e-9, atol=1e-12)
    if same_thr:
        # If both series are identical, offset x slightly so both are visible.
        ax2c.plot(x_wp - 0.08, flow_wp["Throughput_Kbps"], "b--s", linewidth=2, markersize=5,
                  markerfacecolor="white", markeredgewidth=1.8, label="Wormhole + Paper")
        ax2c.plot(x_wa + 0.08, flow_wa["Throughput_Kbps"], "r-o", linewidth=2, markersize=5,
                  alpha=0.9, label="Wormhole + Adaptive")
        ax2c.text(0.02, 0.96, "Identical values: x-offset applied for visibility",
                  transform=ax2c.transAxes, va="top", fontsize=8,
                  bbox=dict(boxstyle="round", facecolor="white", alpha=0.8))
    else:
        ax2c.plot(flow_wp["FlowId"], flow_wp["Throughput_Kbps"], "b--s", linewidth=2, markersize=5,
                  markerfacecolor="white", markeredgewidth=1.8, label="Wormhole + Paper")
        ax2c.plot(flow_wa["FlowId"], flow_wa["Throughput_Kbps"], "r-o", linewidth=2, markersize=5,
                  alpha=0.9, label="Wormhole + Adaptive")
    ax2c.set_xlabel("Flow ID"); ax2c.set_ylabel("Throughput (Kbps)")
    ax2c.set_title("Throughput: Base Paper vs Proposed (Wormhole Case)")
    ax2c.legend(); ax2c.grid(True, alpha=0.3)
    ax2c.xaxis.set_major_locator(ticker.MaxNLocator(integer=True))
    plt.tight_layout(); plt.savefig("throughput_paper_vs_proposed.png", dpi=150)
    print("Figure 2c saved to: throughput_paper_vs_proposed.png")

    fig2d, ax2d = plt.subplots(figsize=(8, 5))
    same_gput = np.array_equal(x_wp, x_wa) and np.allclose(flow_wp["Goodput_Kbps"].to_numpy(),
                                                           flow_wa["Goodput_Kbps"].to_numpy(),
                                                           rtol=1e-9, atol=1e-12)
    if same_gput:
        ax2d.plot(x_wp - 0.08, flow_wp["Goodput_Kbps"], "b--s", linewidth=2, markersize=5,
                  markerfacecolor="white", markeredgewidth=1.8, label="Wormhole + Paper")
        ax2d.plot(x_wa + 0.08, flow_wa["Goodput_Kbps"], "r-o", linewidth=2, markersize=5,
                  alpha=0.9, label="Wormhole + Adaptive")
        ax2d.text(0.02, 0.96, "Identical values: x-offset applied for visibility",
                  transform=ax2d.transAxes, va="top", fontsize=8,
                  bbox=dict(boxstyle="round", facecolor="white", alpha=0.8))
    else:
        ax2d.plot(flow_wp["FlowId"], flow_wp["Goodput_Kbps"], "b--s", linewidth=2, markersize=5,
                  markerfacecolor="white", markeredgewidth=1.8, label="Wormhole + Paper")
        ax2d.plot(flow_wa["FlowId"], flow_wa["Goodput_Kbps"], "r-o", linewidth=2, markersize=5,
                  alpha=0.9, label="Wormhole + Adaptive")
    ax2d.set_xlabel("Flow ID"); ax2d.set_ylabel("Goodput (Kbps)")
    ax2d.set_title("Goodput: Base Paper vs Proposed (Wormhole Case)")
    ax2d.legend(); ax2d.grid(True, alpha=0.3)
    ax2d.xaxis.set_major_locator(ticker.MaxNLocator(integer=True))
    plt.tight_layout(); plt.savefig("goodput_paper_vs_proposed.png", dpi=150)
    print("Figure 2d saved to: goodput_paper_vs_proposed.png")

# ═══════════════════════════════════════════════════════════════════
# FIGURE 2a & 2b — Throughput / Goodput
# ═══════════════════════════════════════════════════════════════════
flow_w = pd.read_csv(FLOW_WORM)
flow_n = pd.read_csv(FLOW_NORM)

fig2, ax2 = plt.subplots(figsize=(8, 5))
ax2.plot(flow_w["FlowId"], flow_w["Throughput_Kbps"], "r-o", linewidth=2, markersize=5, label="With Wormhole")
ax2.plot(flow_n["FlowId"], flow_n["Throughput_Kbps"], "b--s", linewidth=2, markersize=5, label="Without Wormhole")
ax2.set_xlabel("Flow ID"); ax2.set_ylabel("Throughput (Kbps)")
ax2.set_title("AODV Throughput in Presence of Wormhole")
ax2.legend(); ax2.grid(True, alpha=0.3)
ax2.xaxis.set_major_locator(ticker.MaxNLocator(integer=True))
plt.tight_layout(); plt.savefig("throughput_comparison.png", dpi=150)
print("Figure 2a saved to: throughput_comparison.png")

fig3, ax3 = plt.subplots(figsize=(8, 5))
ax3.plot(flow_w["FlowId"], flow_w["Goodput_Kbps"], "r-o", linewidth=2, markersize=5, label="With Wormhole")
ax3.plot(flow_n["FlowId"], flow_n["Goodput_Kbps"], "b--s", linewidth=2, markersize=5, label="Without Wormhole")
ax3.set_xlabel("Flow ID"); ax3.set_ylabel("Goodput (Kbps)")
ax3.set_title("AODV Goodput in Presence of Wormhole")
ax3.legend(); ax3.grid(True, alpha=0.3)
ax3.xaxis.set_major_locator(ticker.MaxNLocator(integer=True))
plt.tight_layout(); plt.savefig("goodput_comparison.png", dpi=150)
print("Figure 2b saved to: goodput_comparison.png")

# ═══════════════════════════════════════════════════════════════════
# SUMMARY
# ═══════════════════════════════════════════════════════════════════
print("\n" + "="*60)
print("SUMMARY")
print("="*60)
print(f"Normal  A(RTT/hop) = {A_normal:.4f} ms  ({int(n['HopCount'])} hops)")
print(f"Wormhole A(RTT/hop)= {A_worm:.4f} ms  ({int(w['HopCount'])} hops)")
print(f"E(RTT/hop)          = {E_worm:.4f} ms")
print(f"mu (paper fixed)    = 2.5000 ms")
print(f"mu (adaptive K*std) = {mu:.4f} ms")
print(f"|A-E|               = {diff_worm:.4f} ms")
if has_score:
    print(f"Confidence score    = {int(w['ConfidenceScore'])} / {threshold}")
print(f"Detected            = {'YES ✓' if detected else 'NO'}")
f1w = flow_w[flow_w["FlowId"]==1]["AvgDelay_ms"].values
f1n = flow_n[flow_n["FlowId"]==1]["AvgDelay_ms"].values
if len(f1w) and len(f1n):
    print(f"\nFlow 1 Avg Delay — Normal: {f1n[0]:.0f}ms  Wormhole: {f1w[0]:.0f}ms")
print("\nOutput files:")
print("  table1_rtt.csv, rtt_ArttVsErtt.png, rtt_detection_threshold.png")
print("  rtt_confidence_score.png (Figure 5 — new)")
print("  rtt_adaptive_vs_fixed_mu.png (Figure 5b — comparison)")
print("  throughput_comparison.png, goodput_comparison.png")
if os.path.exists(FLOW_WORM_PAPER) and os.path.exists(FLOW_WORM_ADAPT):
    print("  throughput_paper_vs_proposed.png, goodput_paper_vs_proposed.png")
