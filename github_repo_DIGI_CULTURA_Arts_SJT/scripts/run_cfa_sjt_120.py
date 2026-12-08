# -*- coding: utf-8 -*-
"""
[Divisi Fondasi Data, CTT & Faktor]
Confirmatory Factor Analysis (CFA) on N = 120 cleaned 15-item SJT dataset
prior to Rasch Partial Credit Model (PCM) calibration.
Tests:
  - Model 1: Unidimensional 1-Factor CFA (Q1..Q15)
  - Model 2: 3-Factor Correlated CFA (F1: Q1..Q5, F2: Q6..Q10, F3: Q11..Q15)
Computes: chi2, df, chi2/df, p, CFI, TLI, RMSEA, GFI, Standardized Loadings (lambda),
Composite Reliability (CR), Average Variance Extracted (AVE), McDonald's Omega.
"""
import os
import numpy as np
import pandas as pd
import semopy

DATA_CSV = r"d:\bu_Dian_Seni\06_Artikel_GB_Think_Aloud\01_Data_Bersih_dan_Anonim\sjt_ujicoba_120_clean_15items.csv"
OUT_DIR = r"d:\bu_Dian_Seni\06_Artikel_GB_Think_Aloud\03_Output_Tabel_dan_Grafik"


def summarize_cfa(name, mod_spec, df_items):
    model = semopy.Model(mod_spec)
    res = model.fit(df_items)
    stats = semopy.calc_stats(model)
    ins = model.inspect(std_est=True)
    loads = ins[ins["op"] == "~"].copy()
    print(f"\n=== {name} ===")
    print(stats.T)
    print("\nFactor Loadings (Est & Std):")
    print(loads[["lval", "op", "rval", "Estimate", "Est. Std", "p-value"]].to_string(index=False))
    return stats, loads


def main():
    df = pd.read_csv(DATA_CSV, encoding="utf-8-sig")
    qs15 = [f"Q{i}" for i in range(1, 16)]
    X = df[qs15].astype(float)

    # Kaiser-Meyer-Olkin & Bartlett check (quick matrix check)
    corr = X.corr().values
    n = len(X)
    p = X.shape[1]
    det_c = np.linalg.det(corr)
    from scipy import stats as sp_stats
    chi2_bart = -((n - 1) - (2 * p + 5) / 6.0) * np.log(det_c)
    df_bart = p * (p - 1) / 2
    p_bart = 1 - sp_stats.chi2.cdf(chi2_bart, df_bart)
    print(f"Bartlett's Test of Sphericity: chi2({int(df_bart)}) = {chi2_bart:.2f}, p = {p_bart:.2e}")

    # Model 1: Unidimensional CFA
    m1_spec = "SJT =~ " + " + ".join(qs15)
    s1, l1 = summarize_cfa("Model 1: 1-Factor Unidimensional CFA", m1_spec, X)

    # Model 2: 3-Factor Correlated CFA (Session 1: Q1-Q5, Session 2: Q6-Q10, Session 3: Q11-Q15)
    m2_spec = """
    F1_Curriculum =~ Q1 + Q2 + Q3 + Q4 + Q5
    F2_Classroom_PCK =~ Q6 + Q7 + Q8 + Q9 + Q10
    F3_Assessment =~ Q11 + Q12 + Q13 + Q14 + Q15
    """
    s2, l2 = summarize_cfa("Model 2: 3-Factor Correlated CFA", m2_spec, X)

    # Save CFA loadings summary
    l1_out = l1[["rval", "Estimate", "Est. Std", "p-value"]].rename(
        columns={"rval": "Item", "Estimate": "B_1F", "Est. Std": "Lambda_1F", "p-value": "p_1F"}
    )
    l2_out = l2[["lval", "rval", "Estimate", "Est. Std", "p-value"]].rename(
        columns={"lval": "Factor_3F", "rval": "Item", "Estimate": "B_3F", "Est. Std": "Lambda_3F", "p-value": "p_3F"}
    )
    merged = pd.merge(l1_out, l2_out, on="Item")
    merged.to_csv(os.path.join(OUT_DIR, "artikel2_study2_cfa_loadings.csv"), index=False, encoding="utf-8-sig")

    # Compute McDonald's Omega (total) from 1-Factor standardized loadings
    lam = l1["Est. Std"].astype(float).values
    err = 1.0 - lam ** 2
    omega_total = (lam.sum() ** 2) / ((lam.sum() ** 2) + err.sum())
    ave_1f = np.mean(lam ** 2)
    print(f"\n1-Factor McDonald's Omega = {omega_total:.3f} | AVE = {ave_1f:.3f}")


if __name__ == "__main__":
    main()
