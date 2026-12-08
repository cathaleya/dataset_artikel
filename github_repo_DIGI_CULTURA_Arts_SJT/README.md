# DIGI-CULTURA Arts Classroom Management SJT: Think-Aloud QCA, CFA, and Rasch PCM Validation

De-identified datasets, reproducible analysis scripts, and publication outputs supporting the two-phase MADEL study submitted to *Teaching and Teacher Education* (Elsevier).

## Ethical Approval & Anonymization
- **Ethical Clearance:** LPPM Universitas Negeri Jakarta (Approval No. `1251/UN-39.14/PT.01.05/XII/2026`).
- All participant identifiers have been stripped and replaced with non-identifiable codes (`mhs_01`–`mhs_09` in Phase 1; `SJT_001`–`SJT_120` in Phase 2). Raw `.webm` audio recordings and institutional linkage keys are excluded to protect participant privacy.

## Repository Structure

```text
├── data/
│   ├── mahasiswa_ppg_clean_coded_anonymized.csv   # Phase 1: 494 raw -> 456 unique valid think-aloud turns (n = 9)
│   └── sjt_ujicoba_120_clean_15items.csv          # Phase 2: Stratified balanced sample (N = 120 across 3 LPTKs, Q1-Q15)
├── scripts/
│   ├── analyze_mahasiswa_ppg.py                   # Phase 1 data hygiene, deterministic Mayring QCA, Figure 2 heatmap
│   ├── run_cfa_sjt_120.py                         # Phase 2 1-factor vs. 3-factor DIGI-CULTURA CFA (semopy)
│   └── calibrate_sjt_120_rasch.py                 # Phase 2 Rasch Partial Credit Model (JMLE), DIF/ANOVA, Figure 3 Wright Map
├── outputs/
│   ├── artikel2_mhs_qca_by_sjt.csv
│   ├── artikel2_mhs_by_session.csv
│   ├── artikel2_mhs_by_probing_stage.csv
│   ├── artikel2_study2_cfa_loadings.csv
│   ├── artikel2_study2_rasch_15items.csv
│   ├── Fig1_Artikel2_MADEL_Model_Design.jpg
│   ├── Fig2_Artikel2_Mahasiswa_QCA_Heatmap.png
│   ├── Fig3_Artikel2_Rasch_WrightMap_Fit.png
│   └── Fig4_Artikel2_DIGI_CULTURA_Model_Design.jpg
├── LICENSE
└── README.md
```

## Quick Reproduction (Python 3.10+)
```bash
pip install pandas numpy scipy semopy matplotlib openpyxl
python scripts/run_cfa_sjt_120.py
python scripts/calibrate_sjt_120_rasch.py
```

## Authors
- **Dian Herdiati** (Corresponding Author, `dherdiati@unj.ac.id`) — Universitas Negeri Jakarta
- **Ruslina Irianty** — Universitas Negeri Jakarta
