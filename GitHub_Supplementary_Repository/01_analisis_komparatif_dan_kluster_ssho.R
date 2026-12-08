# ==============================================================================
# 01_analisis_komparatif_dan_kluster_ssho.R
# Social Sciences & Humanities Open (SSHO, Elsevier) — N = 330 (PKK vs Non-PKK)
# Alur 3 Tahap Q1 (30 Butir -> 6 Dimensi -> LPA/K-Means -> Validasi Eksternal)
# Seluruh hasil tabel & log otomatis disimpan ke folder:
#   Current working directory (.)
# ==============================================================================

# --- 1. Muat Package ----------------------------------------------------------
library(readr)      # Impor & ekspor CSV
library(dplyr)      # Manipulasi data dan ringkasan deskriptif
library(psych)      # Reliabilitas Cronbach's alpha
library(cluster)    # Evaluasi silhouette kluster
library(mclust)     # Latent Profile Analysis (LPA) & Adjusted Rand Index (ARI)
library(lavaan)     # CFA WLSMV 3-faktor per skala & uji invariansi PKK vs Non-PKK
library(semTools)   # AVE, compRelSEM (omega), HTMT, & perbandingan fit

# --- 2. Lokasi Folder & Impor Data Bersih (N = 330) ---------------------------
data_dir <- "."
out_dir  <- "."

df <- read_csv(file.path(data_dir, "SSHO_Full_N330_Clean.csv"), show_col_types = FALSE)

# Mulai merekam seluruh output konsol ke file TXT di folder manuskrip
while (sink.number() > 0) sink()
log_file <- file.path(out_dir, "HASIL_ANALISIS_R_SSHO.txt")
sink(log_file, split = TRUE)

cat("=== HASIL ANALISIS R (N = 330) — SSHO PKK ===\n\n")

# --- 3. Tahap 1: Reliabilitas (30 Butir & Faset X) & Korelasi Bivariat --------
alpha_X <- psych::alpha(df %>% select(X1:X10))$total$raw_alpha
alpha_Z <- psych::alpha(df %>% select(Z1:Z10))$total$raw_alpha
alpha_Y <- psych::alpha(df %>% select(Y1:Y10))$total$raw_alpha
alpha_X_aff  <- psych::alpha(df %>% select(X1:X4))$total$raw_alpha
alpha_X_cog  <- psych::alpha(df %>% select(X5:X7))$total$raw_alpha
alpha_X_risk <- psych::alpha(df %>% select(X8:X10))$total$raw_alpha
cat(sprintf("Cronbach Alpha -> X: %.3f (aff=%.3f, cog=%.3f, risk=%.3f) | Z: %.3f | Y: %.3f\n\n",
            alpha_X, alpha_X_aff, alpha_X_cog, alpha_X_risk, alpha_Z, alpha_Y))

cor_mat <- cor(df %>% select(X_mean, Z_mean, Y_mean, Y_cop, Y_dom, Y_civ), use = "complete.obs")
cat("=== MATRIKS KORELASI BIVARIAT ===\n")
print(round(cor_mat, 3))

# --- 3b. CFA 3-Faktor per Skala (WLSMV Ordinal) & Invariansi Pengukuran --------
cat("\n=== CFA 3-FAKTOR PER SKALA (WLSMV) ===\n")
cfa_X <- '
  Aff =~ X1 + X2 + X3 + X4
  Cog =~ X5 + X6 + X7
  Rsk =~ X8 + X9 + X10
'
cfa_Z <- '
  Conv =~ Z1 + Z2 + Z3
  Val  =~ Z4 + Z5 + Z6 + Z7
  Mod  =~ Z8 + Z9 + Z10
'
cfa_Y <- '
  Cop =~ Y1 + Y2 + Y3
  Dom =~ Y4 + Y5 + Y6 + Y7
  Civ =~ Y8 + Y9 + Y10
'

fit_X <- lavaan::cfa(cfa_X, data = df, ordered = paste0("X", 1:10), estimator = "WLSMV")
fit_Z <- lavaan::cfa(cfa_Z, data = df, ordered = paste0("Z", 1:10), estimator = "WLSMV")
fit_Y <- lavaan::cfa(cfa_Y, data = df, ordered = paste0("Y", 1:10), estimator = "WLSMV")

# Bandingkan 3-faktor vs 1-faktor (validitas diskriminan subdimensi)
fit_X1 <- lavaan::cfa("X =~ X1+X2+X3+X4+X5+X6+X7+X8+X9+X10", data = df, ordered = paste0("X", 1:10), estimator = "WLSMV")
fit_Z1 <- lavaan::cfa("Z =~ Z1+Z2+Z3+Z4+Z5+Z6+Z7+Z8+Z9+Z10", data = df, ordered = paste0("Z", 1:10), estimator = "WLSMV")
fit_Y1 <- lavaan::cfa("Y =~ Y1+Y2+Y3+Y4+Y5+Y6+Y7+Y8+Y9+Y10", data = df, ordered = paste0("Y", 1:10), estimator = "WLSMV")
cat("\n--- Perbandingan 1-Faktor vs 3-Faktor (lavTestLRT) ---\n")
print(lavTestLRT(fit_X1, fit_X))
print(lavTestLRT(fit_Z1, fit_Z))
print(lavTestLRT(fit_Y1, fit_Y))

# Model 1-faktor 30 butir untuk uji Common-Method Variance (Harman CFA)
cfa_all1 <- paste("G =~", paste(c(paste0("X",1:10), paste0("Z",1:10), paste0("Y",1:10)), collapse = " + "))
fit_all1 <- lavaan::cfa(cfa_all1, data = df, ordered = c(paste0("X",1:10), paste0("Z",1:10), paste0("Y",1:10)), estimator = "WLSMV")
cat("\n--- CFA 1-Faktor 30 Butir (Harman CMV) ---\n")
print(round(fitMeasures(fit_all1, c("chisq.scaled","df.scaled","cfi.scaled","tli.scaled","rmsea.scaled","srmr")), 4))

fm_names <- c("chisq.scaled", "df.scaled", "pvalue.scaled", "cfi.scaled", "tli.scaled", "rmsea.scaled", "rmsea.ci.lower.scaled", "rmsea.ci.upper.scaled", "srmr")
cfa_tbl <- bind_rows(
  as_tibble(as.list(round(fitMeasures(fit_X, fm_names), 4))) %>% mutate(Scale = "X (Eco-Anxiety)", .before = 1),
  as_tibble(as.list(round(fitMeasures(fit_Z, fm_names), 4))) %>% mutate(Scale = "Z (Family Support)", .before = 1),
  as_tibble(as.list(round(fitMeasures(fit_Y, fm_names), 4))) %>% mutate(Scale = "Y (Eco-Coping)", .before = 1)
)
print(cfa_tbl)
write_csv(cfa_tbl, file.path(out_dir, "Tabel_4_CFA_WLSMV_R.csv"))

cat("\n--- Top 5 Modification Indices per Scale (WLSMV) ---\n")
for (item in list(list("X", fit_X), list("Z", fit_Z), list("Y", fit_Y))) {
  cat(sprintf("Top MI %s:\n", item[[1]]))
  print(head(lavaan::modindices(item[[2]], sort. = TRUE), 5)[, c("lhs","op","rhs","mi","epc")])
}

# Loading range, AVE, omega (compRelSEM), dan HTMT
cat("\n--- Loading Range, AVE, Omega, & HTMT ---\n")
for (item in list(list("X", fit_X, cfa_X), list("Z", fit_Z, cfa_Z), list("Y", fit_Y, cfa_Y))) {
  ld <- standardizedSolution(item[[2]]) %>% filter(op == "=~") %>% pull(est.std)
  cat(sprintf("%s loadings: [%.3f, %.3f]\n", item[[1]], min(ld), max(ld)))
  print(semTools::AVE(item[[2]]))
  print(semTools::compRelSEM(item[[2]]))
  print(round(semTools::htmt(item[[3]], data = df), 3))
}

cat("\n=== UJI INVARIANSI PENGUKURAN (PKK vs NON-PKK, MLR karena sel kosong kategori 4) ===\n")
for (sc in list(list("X", cfa_X), list("Z", cfa_Z), list("Y", cfa_Y))) {
  f_cfg <- lavaan::cfa(sc[[2]], data = df, group = "Group", estimator = "MLR")
  f_met <- lavaan::cfa(sc[[2]], data = df, group = "Group", group.equal = c("loadings"), estimator = "MLR")
  f_scl <- lavaan::cfa(sc[[2]], data = df, group = "Group", group.equal = c("loadings", "intercepts"), estimator = "MLR")
  cat(sprintf("Invariansi %s -> Configural CFI=%.3f (RMSEA=%.3f) | Metric CFI=%.3f (RMSEA=%.3f) | Scalar CFI=%.3f (RMSEA=%.3f)\n",
              sc[[1]], fitMeasures(f_cfg, "cfi.robust"), fitMeasures(f_cfg, "rmsea.robust"),
              fitMeasures(f_met, "cfi.robust"), fitMeasures(f_met, "rmsea.robust"),
              fitMeasures(f_scl, "cfi.robust"), fitMeasures(f_scl, "rmsea.robust")))
}

cat("\n=== UJI INVARIANSI PENGUKURAN WLSMV (GABUNG KATEGORI 3 & 4 PADA SKALA X/Z/Y) ===\n")
df_col <- df %>%
  mutate(across(all_of(c(paste0("X", 1:10), paste0("Z", 1:10), paste0("Y", 1:10))), ~ ifelse(. >= 3, 3, .)))
for (sc in list(list("X", cfa_X, paste0("X", 1:10)), list("Z", cfa_Z, paste0("Z", 1:10)), list("Y", cfa_Y, paste0("Y", 1:10)))) {
  tryCatch({
    f_cfg <- lavaan::cfa(sc[[2]], data = df_col, group = "Group", ordered = sc[[3]], estimator = "WLSMV")
    f_met <- lavaan::cfa(sc[[2]], data = df_col, group = "Group", group.equal = c("loadings"), ordered = sc[[3]], estimator = "WLSMV")
    f_scl <- lavaan::cfa(sc[[2]], data = df_col, group = "Group", group.equal = c("loadings", "thresholds"), ordered = sc[[3]], estimator = "WLSMV")
    cat(sprintf("WLSMV Invariansi %s (3-cat) -> Config CFI=%.3f (RMSEA=%.3f) | Metric CFI=%.3f (RMSEA=%.3f) | Scalar CFI=%.3f (RMSEA=%.3f)\n",
                sc[[1]], fitMeasures(f_cfg, "cfi.scaled"), fitMeasures(f_cfg, "rmsea.scaled"),
                fitMeasures(f_met, "cfi.scaled"), fitMeasures(f_met, "rmsea.scaled"),
                fitMeasures(f_scl, "cfi.scaled"), fitMeasures(f_scl, "rmsea.scaled")))
  }, error = function(e) cat(sprintf("WLSMV Invariansi %s error: %s\n", sc[[1]], e$message)))
}

# --- 4. Uji Komparatif PKK (n = 209) vs Non-PKK (n = 121) [RQ1] ---------------
vars_comp <- c("X_mean", "Z_mean", "Y_mean", "Z_conv", "Z_val", "Z_mod", "Y_cop", "Y_dom", "Y_civ")

comp_results <- lapply(vars_comp, function(v) {
  g1 <- df %>% filter(Group == "PKK") %>% pull(!!sym(v))
  g2 <- df %>% filter(Group == "Non-PKK") %>% pull(!!sym(v))
  wt <- t.test(g1, g2, var.equal = FALSE)
  mw <- wilcox.test(g1, g2)
  pooled_sd <- sqrt(((length(g1) - 1) * var(g1) + (length(g2) - 1) * var(g2)) / (length(g1) + length(g2) - 2))
  d_val <- (mean(g1) - mean(g2)) / pooled_sd
  tibble(
    Variable = v,
    PKK_M = round(mean(g1), 3), PKK_SD = round(sd(g1), 3),
    NonPKK_M = round(mean(g2), 3), NonPKK_SD = round(sd(g2), 3),
    Welch_t = round(as.numeric(wt$statistic), 3), p_t = round(wt$p.value, 4),
    Cohens_d = round(d_val, 3), MW_p = round(mw$p.value, 4)
  )
}) %>% bind_rows()

cat("\n=== TABEL KOMPARASI PKK vs NON-PKK (RQ1) ===\n")
print(comp_results)
write_csv(comp_results, file.path(out_dir, "Tabel_1_Komparasi_PKK_vs_NonPKK_R.csv"))

# --- 5. Tahap 2: Klaster 6 Dimensi (K-Means, Ward ARI, & LPA mclust) [RQ2] ----
dims_6   <- c("Z_conv", "Z_val", "Z_mod", "Y_cop", "Y_dom", "Y_civ")
X_scaled <- scale(df %>% select(all_of(dims_6)))
dist_mat <- dist(X_scaled, method = "euclidean")

cat("\n=== EVALUASI JUMLAH KLASTER (K = 2..5) ===\n")
set.seed(42)
for (k in 2:5) {
  km_k   <- kmeans(X_scaled, centers = k, nstart = 25)
  sil_k  <- mean(cluster::silhouette(km_k$cluster, dist_mat)[, 3])
  ward_k <- cutree(hclust(dist_mat, method = "ward.D2"), k = k)
  ari_k  <- mclust::adjustedRandIndex(km_k$cluster, ward_k)
  cat(sprintf("K = %d | Silhouette = %.3f | Ward-KMeans ARI = %.3f\n", k, sil_k, ari_k))
}

cat("\n=== LATENT PROFILE ANALYSIS (LPA mclust, G = 2..5) ===\n")
lpa_fit <- mclust::Mclust(X_scaled, G = 2:5, modelNames = "EEI")
print(summary(lpa_fit))

set.seed(42)
km3 <- kmeans(X_scaled, centers = 3, nstart = 25)
df$Cluster6 <- factor(km3$cluster)

# Uji sensitivitas klaster 4 dimensi (Z_mean + Y_cop, Y_dom, Y_civ)
dims_4 <- c("Z_mean", "Y_cop", "Y_dom", "Y_civ")
X_scaled4 <- scale(df %>% select(all_of(dims_4)))
set.seed(42)
km3_4dim <- kmeans(X_scaled4, centers = 3, nstart = 25)
ari_6vs4 <- mclust::adjustedRandIndex(km3$cluster, km3_4dim$cluster)
cat(sprintf("\n=== SENSITIVITAS KLASTER 4 DIMENSI vs 6 DIMENSI ===\nARI (6-dim vs 4-dim, K=3) = %.3f\n", ari_6vs4))
print(table(Dim6 = km3$cluster, Dim4 = km3_4dim$cluster))

cluster_summary <- df %>%
  group_by(Cluster6) %>%
  summarise(
    n = n(),
    across(c(all_of(dims_6), X_mean), list(M = ~round(mean(.), 3), SD = ~round(sd(.), 3)), .names = "{.col}_{.fn}"),
    .groups = "drop"
  )

cat("\n=== PROFIL KLASTER 6 DIMENSI (K = 3) ===\n")
print(cluster_summary)
write_csv(cluster_summary, file.path(out_dir, "Tabel_2_Profil_Kluster_6Dimensi_R.csv"))

cat("\n=== ANOVA, WELCH ANOVA & KRUSKAL-WALLIS ANTAR-KLASTER ===\n")
for (v in c(dims_6, "X_mean")) {
  fit_aov <- aov(as.formula(paste(v, "~ Cluster6")), data = df)
  sm <- summary(fit_aov)[[1]]
  eta2 <- sm$`Sum Sq`[1] / sum(sm$`Sum Sq`)
  w_aov <- oneway.test(as.formula(paste(v, "~ Cluster6")), data = df, var.equal = FALSE)
  kw <- kruskal.test(as.formula(paste(v, "~ Cluster6")), data = df)
  cat(sprintf("%-6s: F(2,327)=%6.2f (eta2=%.3f) | Welch F=%6.2f (p=%.2e) | KW H=%6.2f (p=%.2e)\n",
              v, sm$`F value`[1], eta2, as.numeric(w_aov$statistic), w_aov$p.value, as.numeric(kw$statistic), kw$p.value))
}

# --- 6. Tahap 3: Validasi Eksternal Kluster (Jurusan, Kampus, Usia) [RQ3] -----
cat("\n=== VALIDASI EKSTERNAL KLASTER ===\n")
tab_group <- table(df$Group, df$Cluster6)
print(tab_group)
print(chisq.test(tab_group))

tab_campus <- table(df$Campus_Clean, df$Cluster6)
print(tab_campus)
print(chisq.test(tab_campus))

print(kruskal.test(Age ~ Cluster6, data = df %>% filter(!is.na(Age))))

ext_df <- as.data.frame(tab_group) %>%
  rename(Group = Var1, Cluster6 = Var2, Count = Freq)
write_csv(ext_df, file.path(out_dir, "Tabel_3_Validasi_Eksternal_Kluster_R.csv"))

sink()
cat("Selesai! Semua hasil R tersimpan di:", out_dir, "\n")
