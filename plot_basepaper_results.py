#!/usr/bin/env python3
"""
Generate parameter-sweep graphs for base-paper wormhole experiments.
Creates 40 graphs by default:
  2 networks x 4 parameters x 5 metrics.
"""

from __future__ import annotations

import argparse
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd


NETWORKS = [
    ("80211", "802.11"),
    ("802154", "802.15.4"),
]

PARAMS = [
    ("nodes", "Number of Nodes"),
    ("flows", "Number of Flows"),
    ("pktPerSec", "Packets per Second"),
    ("speed", "Speed (m/s)"),
]

PARAMS_WITH_COVERAGE = [
    *PARAMS,
    ("coverageSide", "Coverage Side (m)"),
]

METRICS = [
    ("throughput_kbps", "Network Throughput (Kbps)"),
    ("delay_ms", "End-to-End Delay (ms)"),
    ("pdr_pct", "Packet Delivery Ratio (%)"),
    ("drop_pct", "Packet Drop Ratio (%)"),
    ("energy_j", "Energy Consumption (J)"),
]


def _extract_series(df: pd.DataFrame, param_key: str, metric_key: str) -> tuple[pd.Series, pd.Series] | None:
    if metric_key not in df.columns:
        return None
    sub = df[df["param_name"] == param_key].copy()
    if sub.empty:
        return None
    sub["param_value"] = pd.to_numeric(sub["param_value"], errors="coerce")
    sub[metric_key] = pd.to_numeric(sub[metric_key], errors="coerce")
    sub = sub.dropna(subset=["param_value", metric_key]).sort_values("param_value")
    if sub.empty:
        return None
    return sub["param_value"], sub[metric_key]


def plot_one_or_compare(
    net_label: str,
    param_label: str,
    metric_label: str,
    out_file: Path,
    normal_series: tuple[pd.Series, pd.Series] | None,
    worm_series: tuple[pd.Series, pd.Series] | None,
) -> bool:
    if normal_series is None and worm_series is None:
        return False

    plt.figure(figsize=(7, 4.2))
    same_series = False
    if normal_series is not None and worm_series is not None:
        nx, ny = normal_series
        wx, wy = worm_series
        same_series = (
            len(nx) == len(wx)
            and np.array_equal(nx.to_numpy(), wx.to_numpy())
            and np.allclose(ny.to_numpy(), wy.to_numpy(), rtol=1e-9, atol=1e-12)
        )

    if normal_series is not None:
        x_vals, y_vals = normal_series
        if same_series:
            x_vals = x_vals - 0.08
        plt.plot(
            x_vals,
            y_vals,
            "s--",
            linewidth=2,
            markersize=6,
            color="steelblue",
            label="No Wormhole",
            markerfacecolor="white",
            markeredgewidth=1.6,
        )
    if worm_series is not None:
        x_vals, y_vals = worm_series
        if same_series:
            x_vals = x_vals + 0.08
        plt.plot(
            x_vals,
            y_vals,
            "o-",
            linewidth=2,
            markersize=6,
            color="tomato",
            label="With Wormhole",
        )

    plt.xlabel(param_label)
    plt.ylabel(metric_label)
    if normal_series is not None and worm_series is not None:
        plt.title(f"{net_label} | Wormhole vs No Wormhole\n{metric_label} vs {param_label}")
        plt.legend()
        if same_series:
            plt.text(
                0.02,
                0.96,
                "Equal values: slight x-offset added for visibility",
                transform=plt.gca().transAxes,
                va="top",
                fontsize=8,
                bbox=dict(boxstyle="round", facecolor="white", alpha=0.8),
            )
    else:
        only_label = "With Wormhole" if worm_series is not None else "No Wormhole"
        plt.title(f"{net_label} | {only_label}\n{metric_label} vs {param_label}")
    plt.grid(True, alpha=0.3)
    plt.tight_layout()
    plt.savefig(out_file, dpi=140)
    plt.close()
    return True


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--results-dir",
        default="basepaper_results",
        help="Directory produced by run_basepaper_sweep.sh",
    )
    parser.add_argument(
        "--include-coverage",
        action="store_true",
        help="Include coverageSide graphs (disabled by default).",
    )
    args = parser.parse_args()

    results_dir = Path(args.results_dir).resolve()
    graphs_root = results_dir / "graphs"
    graphs_root.mkdir(parents=True, exist_ok=True)

    total_graphs = 0

    for net_key, net_label in NETWORKS:
        net_dir = results_dir / net_key
        metrics_worm_csv = net_dir / "metrics_wormhole.csv"
        metrics_norm_csv = net_dir / "metrics_normal.csv"
        metrics_legacy_csv = net_dir / "metrics.csv"

        has_compare_pair = metrics_worm_csv.exists() and metrics_norm_csv.exists()
        if has_compare_pair:
            df_worm = pd.read_csv(metrics_worm_csv)
            df_norm = pd.read_csv(metrics_norm_csv)
        elif metrics_legacy_csv.exists():
            # Backward compatibility: old runs only had wormhole metrics.csv
            df_worm = pd.read_csv(metrics_legacy_csv)
            df_norm = pd.DataFrame()
        elif metrics_worm_csv.exists() or metrics_norm_csv.exists():
            df_worm = pd.read_csv(metrics_worm_csv) if metrics_worm_csv.exists() else pd.DataFrame()
            df_norm = pd.read_csv(metrics_norm_csv) if metrics_norm_csv.exists() else pd.DataFrame()
        else:
            print(f"[WARN] Missing metrics for {net_label} under {net_dir}; skipping")
            continue

        out_dir = graphs_root / net_key
        out_dir.mkdir(parents=True, exist_ok=True)

        params = PARAMS_WITH_COVERAGE if args.include_coverage else PARAMS
        for param_key, param_label in params:
            for metric_key, metric_label in METRICS:
                out_file = out_dir / f"{param_key}_{metric_key}.png"
                plotted = plot_one_or_compare(
                    net_label=net_label,
                    param_label=param_label,
                    metric_label=metric_label,
                    out_file=out_file,
                    normal_series=_extract_series(df_norm, param_key, metric_key) if not df_norm.empty else None,
                    worm_series=_extract_series(df_worm, param_key, metric_key) if not df_worm.empty else None,
                )
                if plotted:
                    total_graphs += 1

    print(f"Generated {total_graphs} graph(s) under: {graphs_root}")


if __name__ == "__main__":
    main()
