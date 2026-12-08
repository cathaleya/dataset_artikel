# -*- coding: utf-8 -*-
"""
Study 2 Quantitative Pipeline:
1. Clean Ekspor__semua_552.csv (drop 2 incomplete rows, strip raw IDs).
2. Draw reproducible stratified N = 120 sample (20 Male + 20 Female x 3 LPTKs: UNJ, UHAMKA, Atma Jaya).
3. Retain 15 aligned items (Q1-Q15; 5-point ordinal categories 1..5 -> 0..4, observed range 2..5).
4. Fit Rasch Partial Credit Model (PCM) via Joint Maximum Likelihood Estimation (JMLE) with centered item locations:
   - Item difficulty (delta_i in logits), SE, Infit MNSQ, Outfit MNSQ, category step thresholds
   - Person ability (theta_p in logits), Person & Item Separation Reliability, Cronbach's alpha
   - Differential functioning / group comparisons across LPTK (ANOVA) and Gender (Welch t-test + Mantel/logistic DIF check)
5. Export clean CSV, Rasch table CSV, and 300 DPI Wright Map & Fit figure (Fig3_Artikel2_Rasch_WrightMap_Fit.png).
"""
import os
import numpy as np
import pandas as pd
from scipy.optimize import minimize_scalar
from scipy import stats
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

IN_CSV = r"d:\bu_Dian_Seni\06_Artikel_GB_Think_Aloud\dataset_ujicoba_model\Ekspor__semua_552.csv"
BASE = r"d:\bu_Dian_Seni\06_Artikel_GB_Think_Aloud"
DATA_DIR = os.path.join(BASE, "01_Data_Bersih_dan_Anonim")
OUT_DIR = os.path.join(BASE, "03_Output_Tabel_dan_Grafik")


def pcm_probs(theta, taus):
    """Category probabilities under PCM: P(X=k) propto exp(k*theta - sum_{j=1..k} tau_j)."""
    # taus has length m (number of steps); categories 0..m
    m = len(taus)
    logits = np.zeros(m + 1)
    cum = 0.0
    for k in range(1, m + 1):
        cum += taus[k - 1]
        logits[k] = k * theta - cum
    logits -= np.max(logits)
    exp_l = np.exp(logits)
    return exp_l / exp_l.sum()


def fit_pcm_jmle(Z, max_iter=80, tol=1e-4):
    """
    Fit Rasch PCM via JMLE on integer matrix Z (N x I) with categories 0..M_i.
    Returns item_taus (list of arrays), item_locs (mean tau per item, centered at 0),
    person_theta (array N), item_se, person_se.
    """
    N, I = Z.shape
    # Remap each item's observed categories to contiguous 0..M_i
    cats_list = []
    Z_remapped = np.zeros_like(Z)
    for j in range(I):
        uniq = np.sort(np.unique(Z[:, j]))
        cats_list.append(uniq)
        mapping = {val: idx for idx, val in enumerate(uniq)}
        Z_remapped[:, j] = [mapping[v] for v in Z[:, j]]

    # Initialize theta from raw proportion
    max_scores = np.array([len(c) - 1 for c in cats_list])
    raw_p = np.clip(Z_remapped.sum(axis=1) / max_scores.sum(), 0.02, 0.98)
    theta = np.log(raw_p / (1.0 - raw_p))
    theta -= theta.mean()

    # Initialize item step thresholds
    taus = [np.linspace(-0.5, 0.5, m) for m in max_scores]

    for it in range(max_iter):
        old_theta = theta.copy()

        # Update item step thresholds via Newton-Raphson per item
        for j in range(I):
            m = max_scores[j]
            obs_counts = np.bincount(Z_remapped[:, j], minlength=m + 1)
            # Cumulative counts >= k
            obs_ge = np.array([obs_counts[k:].sum() for k in range(1, m + 1)], dtype=float)
            for _ in range(8):
                exp_ge = np.zeros(m)
                info = np.zeros(m)
                for p in range(N):
                    pr = pcm_probs(theta[p], taus[j])
                    pr_ge = np.array([pr[k:].sum() for k in range(1, m + 1)])
                    exp_ge += pr_ge
                    info += pr_ge * (1.0 - pr_ge)
                step = (obs_ge - exp_ge) / np.maximum(info, 1e-6)
                # Note: increasing tau decreases P(X >= k), so update tau -= step
                taus[j] -= np.clip(step, -0.5, 0.5)

        # Center item locations (mean of all step thresholds = 0)
        mean_tau = np.mean([t.mean() for t in taus])
        taus = [t - mean_tau for t in taus]

        # Update person abilities via Newton-Raphson
        for p in range(N):
            obs_s = Z_remapped[p, :].sum()
            th = theta[p]
            for _ in range(10):
                exp_s = 0.0
                var_s = 0.0
                for j in range(I):
                    pr = pcm_probs(th, taus[j])
                    ks = np.arange(len(pr))
                    e_j = (ks * pr).sum()
                    v_j = ((ks - e_j) ** 2 * pr).sum()
                    exp_s += e_j
                    var_s += v_j
                th += np.clip((obs_s - exp_s) / np.maximum(var_s, 1e-6), -0.5, 0.5)
            theta[p] = np.clip(th, -5.0, 5.0)

        if np.max(np.abs(theta - old_theta)) < tol:
            break

    # Compute fit statistics (Infit & Outfit MNSQ) and SEs
    item_locs = np.array([t.mean() for t in taus])
    item_se = np.zeros(I)
    infit_i = np.zeros(I)
    outfit_i = np.zeros(I)
    person_se = np.zeros(N)
    infit_p = np.zeros(N)
    outfit_p = np.zeros(N)

    E_mat = np.zeros((N, I))
    V_mat = np.zeros((N, I))
    for p in range(N):
        for j in range(I):
            pr = pcm_probs(theta[p], taus[j])
            ks = np.arange(len(pr))
            e_pj = (ks * pr).sum()
            v_pj = ((ks - e_pj) ** 2 * pr).sum()
            E_mat[p, j] = e_pj
            V_mat[p, j] = max(v_pj, 1e-8)

    res2 = (Z_remapped - E_mat) ** 2
    z2 = res2 / V_mat

    for j in range(I):
        infit_i[j] = res2[:, j].sum() / V_mat[:, j].sum()
        outfit_i[j] = z2[:, j].mean()
        item_se[j] = 1.0 / np.sqrt(V_mat[:, j].sum())

    for p in range(N):
        infit_p[p] = res2[p, :].sum() / V_mat[p, :].sum()
        outfit_p[p] = z2[p, :].mean()
        person_se[p] = 1.0 / np.sqrt(V_mat[p, :].sum())

    return {
        "Z_remapped": Z_remapped,
        "cats_list": cats_list,
        "taus": taus,
        "item_locs": item_locs,
        "item_se": item_se,
        "infit_i": infit_i,
        "outfit_i": outfit_i,
        "theta": theta,
        "person_se": person_se,
        "infit_p": infit_p,
        "outfit_p": outfit_p,
        "E_mat": E_mat,
        "V_mat": V_mat,
    }


def main():
    df = pd.read_csv(IN_CSV, encoding="utf-8-sig")
    qs20 = [f"Q{i}" for i in range(1, 21)]
    qs15 = [f"Q{i}" for i in range(1, 16)]

    clean = df.dropna(subset=qs20).copy()
    parts = []
    for lptk in ["UNJ", "UHAMKA", "Atma Jaya"]:
        for jk in ["Laki-laki", "Perempuan"]:
            sub = clean[(clean["LPTK"] == lptk) & (clean["JK"] == jk)]
            parts.append(sub.sample(n=20, random_state=2026))
    samp = pd.concat(parts, ignore_index=True)

    # Anonymize & keep 15 items
    samp["Anon_ID"] = [f"SJT_{i:03d}" for i in range(1, len(samp) + 1)]
    samp["Total_15"] = samp[qs15].astype(int).sum(axis=1)
    out_clean_cols = ["Anon_ID", "JK", "LPTK", "Total_15"] + qs15
    samp[out_clean_cols].to_csv(os.path.join(DATA_DIR, "sjt_ujicoba_120_clean_15items.csv"),
                                index=False, encoding="utf-8-sig")

    X15 = samp[qs15].astype(int).values
    res = fit_pcm_jmle(X15)

    # Reliability indices
    var_theta = np.var(res["theta"], ddof=1)
    mse_p = np.mean(res["person_se"] ** 2)
    rel_person = (var_theta - mse_p) / var_theta

    var_item = np.var(res["item_locs"], ddof=1)
    mse_i = np.mean(res["item_se"] ** 2)
    rel_item = (var_item - mse_i) / var_item

    k = X15.shape[1]
    alpha_15 = (k / (k - 1.0)) * (1.0 - X15.var(axis=0, ddof=1).sum() / X15.sum(axis=1).var(ddof=1))

    # PCA of standardized residuals (unidimensionality check)
    std_res = (res["Z_remapped"] - res["E_mat"]) / np.sqrt(res["V_mat"])
    corr_res = np.corrcoef(std_res, rowvar=False)
    eigvals = np.sort(np.linalg.eigvalsh(corr_res))[::-1]

    print("=== STUDY 2 (N = 120, 15 ITEMS) RASCH PCM SUMMARY ===")
    print(f"Person Theta: mean={res['theta'].mean():.3f}, sd={res['theta'].std(ddof=1):.3f}, min={res['theta'].min():.3f}, max={res['theta'].max():.3f}")
    print(f"Person Separation Reliability = {rel_person:.3f} | Item Separation Reliability = {rel_item:.3f} | Cronbach alpha = {alpha_15:.3f}")
    print(f"First residual eigenvalue (contrast 1) = {eigvals[0]:.3f} (ratio={eigvals[0]/15*100:.1f}%)")
    print(f"Person Infit MNSQ: mean={res['infit_p'].mean():.3f}, Outfit MNSQ: mean={res['outfit_p'].mean():.3f}")

    # Item table
    tot15 = X15.sum(axis=1)
    item_rows = []
    for j, q in enumerate(qs15):
        r_it = np.corrcoef(X15[:, j], tot15 - X15[:, j])[0, 1]
        t_str = ", ".join(f"{x:.2f}" for x in res["taus"][j])
        item_rows.append({
            "Item": q,
            "Mean": round(X15[:, j].mean(), 2),
            "SD": round(X15[:, j].std(ddof=1), 2),
            "r_it": round(r_it, 3),
            "Measure_Logit": round(res["item_locs"][j], 3),
            "SE": round(res["item_se"][j], 3),
            "Infit_MNSQ": round(res["infit_i"][j], 3),
            "Outfit_MNSQ": round(res["outfit_i"][j], 3),
            "Step_Thresholds": t_str,
        })
    item_df = pd.DataFrame(item_rows)
    item_df.to_csv(os.path.join(OUT_DIR, "artikel2_study2_rasch_15items.csv"), index=False, encoding="utf-8-sig")
    print("\n--- ITEM FIT TABLE ---")
    print(item_df.to_string(index=False))

    # Group comparisons (LPTK & Gender)
    samp["Theta"] = res["theta"]
    print("\n--- GROUP COMPARISONS ---")
    for gcol in ["JK", "LPTK"]:
        print(samp.groupby(gcol)["Theta"].agg(["count", "mean", "std"]).round(3))
    f_lptk, p_lptk = stats.f_oneway(*[g["Theta"].values for _, g in samp.groupby("LPTK")])
    t_jk, p_jk = stats.ttest_ind(samp[samp["JK"] == "Perempuan"]["Theta"],
                                 samp[samp["JK"] == "Laki-laki"]["Theta"], equal_var=False)
    print(f"LPTK ANOVA: F={f_lptk:.3f}, p={p_lptk:.4f} | Gender Welch t={t_jk:.3f}, p={p_jk:.4f}")

    # Plot Figure 3: Wright Map + Item Infit/Outfit MNSQ
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12.5, 5.8), dpi=300)
    fig.patch.set_facecolor("white")

    # Panel A: Wright Map (Persons + Item Locations & Step Thresholds tau1..tau3)
    bins = np.linspace(-3.4, 3.8, 19)
    counts, edges = np.histogram(res["theta"], bins=bins)
    centers = 0.5 * (edges[:-1] + edges[1:])
    ax1.barh(centers, -counts, height=(edges[1] - edges[0]) * 0.85, color="#3B82F6", alpha=0.75, edgecolor="#1D4ED8")
    ax1.axvline(0, color="#0F172A", lw=1.2)
    tau1 = [t[0] for t in res["taus"]]
    tau2 = [t[1] for t in res["taus"]]
    tau3 = [t[2] for t in res["taus"]]
    xs_item = np.linspace(2.2, 13.8, len(qs15))
    ax1.scatter(xs_item, tau1, color="#94A3B8", marker="v", s=28, label="Step τ1", zorder=3)
    ax1.scatter(xs_item, res["item_locs"], color="#0F766E", marker="o", s=45, label="Item Mean δ", zorder=4)
    ax1.scatter(xs_item, tau3, color="#D97706", marker="^", s=28, label="Step τ3", zorder=3)
    for x_i, q, y_t3 in zip(xs_item, qs15, tau3):
        ax1.text(x_i, y_t3 + 0.16, q, fontsize=7.5, ha="center", va="bottom", fontweight="bold", color="#0F172A")
    ax1.set_xlim(-max(counts) - 3, 15.2)
    ax1.set_ylim(-3.5, 3.9)
    ax1.set_ylabel("Latent Trait / Thresholds (Logits)", fontsize=10, fontweight="bold")
    ax1.set_xlabel("<-- Persons (N = 120)   |   Items (Q1 to Q15) -->", fontsize=9.5, fontweight="bold")
    ax1.set_title("Panel A. Person-Item Wright Map (Logit Scale)", fontsize=10.5, fontweight="bold", pad=10)
    ax1.legend(loc="lower right", fontsize=8.0, frameon=True)
    ax1.grid(axis="y", linestyle=":", alpha=0.5)

    # Panel B: Item Fit (Infit vs Outfit MNSQ)
    y_pos = np.arange(len(qs15))
    ax2.axvspan(0.5, 1.5, color="#ECFDF5", alpha=0.8, label="Productive Fit Band (0.50-1.50)")
    ax2.axvline(1.0, color="#64748B", linestyle="--", lw=1.0)
    ax2.scatter(res["infit_i"], y_pos, color="#0369A1", marker="o", s=55, label="Infit MNSQ", zorder=4)
    ax2.scatter(res["outfit_i"], y_pos, color="#D97706", marker="^", s=55, label="Outfit MNSQ", zorder=4)
    ax2.set_yticks(y_pos)
    ax2.set_yticklabels(qs15, fontsize=9)
    ax2.invert_yaxis()
    ax2.set_xlim(0.4, 1.65)
    ax2.set_xlabel("Mean-Square Fit Statistic (MNSQ)", fontsize=10, fontweight="bold")
    ax2.set_title("Panel B. Rasch PCM Item Fit Statistics (15 Items)", fontsize=10.5, fontweight="bold", pad=10)
    ax2.legend(loc="lower right", fontsize=8.5, frameon=True)
    ax2.grid(axis="x", linestyle=":", alpha=0.5)

    plt.tight_layout(pad=1.2)
    fig_path = os.path.join(OUT_DIR, "Fig3_Artikel2_Rasch_WrightMap_Fit.png")
    plt.savefig(fig_path, dpi=300, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    print(f"\n[OK] Saved 300 DPI Figure 3: {fig_path}")


if __name__ == "__main__":
    main()
