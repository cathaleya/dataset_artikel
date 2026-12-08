# Supplementary Materials: Family Welfare Education (PKK) and Youth Eco-Coping (N = 330)

This repository contains the **blinded** supplementary materials, anonymized dataset, and reproducible R analysis script supporting the manuscript:

> *Does Family Welfare Education Differentiate Youth Eco-Coping? A Comparative and Typological Study of Indonesian University Students*

*(Author and institutional identifiers are omitted to preserve double-anonymized peer review.)*

## Repository Contents

| File | Description |
| :--- | :--- |
| `Supplementary_Material_SSHO.docx` / `.md` | Supplementary Tables S1–S4 (WLSMV CFA, 1-vs-3 factor LRT, AVE/ω/HTMT, MLR invariance, and K = 2/4 cluster summaries) and Appendix A (30-item bilingual Indonesian–English instrument). |
| `SSHO_Full_N330_Clean.csv` | Anonymized complete-case dataset (`N = 330`: 209 PKK, 121 non-PKK). |
| `01_analisis_komparatif_dan_kluster_ssho.R` | Reproducible R script (`readr`, `dplyr`, `psych`, `cluster`, `mclust`, `lavaan`, `semTools`) using relative paths (`"."`). |
| `HASIL_ANALISIS_R_SSHO.txt` | Full R console output log. |
| `Tabel_1_Komparasi_PKK_vs_NonPKK_R.csv` | Welch's *t*-tests, Cohen's *d*, and Mann-Whitney *U* comparisons (`RQ1`). |
| `Tabel_2_Profil_Kluster_6Dimensi_R.csv` | Six-dimension K-means cluster profiles (`K = 3`, `RQ2`). |
| `Tabel_3_Validasi_Eksternal_Kluster_R.csv` | Cross-tabulation of major enrollment by cluster (`RQ3`). |
| `Tabel_4_CFA_WLSMV_R.csv` | Ordinal WLSMV 3-factor CFA fit indices for Scales `X`, `Z`, and `Y`. |

## Reproducibility Instructions

1. Clone or download this folder and set your R working directory to the repository root.
2. Ensure required R packages are installed: `readr`, `dplyr`, `psych`, `cluster`, `mclust`, `lavaan`, `semTools`.
3. Run `source("01_analisis_komparatif_dan_kluster_ssho.R")` in R or RStudio.
