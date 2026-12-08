# figures/generate_figures_1_to_3.R — Generate 300-dpi Figure 1, Figure 2 (updated y-axis), and Figure 3
dir.create("figures", showWarnings = FALSE, recursive = TRUE)
source("R/00_setup_packages.R")

# Figure 1: Blind-Spot Paradox Conceptual Comparison
df1 <- data.frame(
  Stage = factor(c("1. Row Screening\n(longstring, IRV, D2)",
                   "2. Network Modeling\n(EGA, bootEGA, UVA)",
                   "3. Column & Block Audit\n(FDR, MRPI, SOI_Flag)"),
                 levels = c("1. Row Screening\n(longstring, IRV, D2)",
                            "2. Network Modeling\n(EGA, bootEGA, UVA)",
                            "3. Column & Block Audit\n(FDR, MRPI, SOI_Flag)")),
  Detection = c(0.00, 0.00, 1.00),
  Status = c("Blind to Fixed Marginals", "No Provenance Gate (96-100% EGA Recovery)", "Intercepts Exact Block Constraints")
)

p1 <- ggplot(df1, aes(x = Stage, y = Detection * 100, fill = Status)) +
  geom_col(width = 0.55) +
  geom_text(aes(label = paste0(round(Detection * 100, 1), "%\n", Status)), vjust = -0.3, size = 3.6) +
  scale_y_continuous(limits = c(0, 120)) +
  labs(
    title = "Figure 1. The Blind-Spot Paradox in Ordinal Network Psychometrics",
    subtitle = "Row-level screens and EGA structural checks pass fixed-marginal blocks; column-level FDR flags them",
    x = NULL, y = "Anomaly Detection / Flag Rate (%)"
  ) +
  theme_bw(base_size = 11) +
  theme(legend.position = "none")

ggsave("figures/Figure1_BRM_BlindSpot_Paradox.png", p1, width = 8.5, height = 4.6, dpi = 300)

# Figure 2: FDR_min distribution across all 8 Regimes (Multinomial Null)
sim_raw <- read.csv("outputs/brm_simulation_raw.csv")
p2 <- ggplot(sim_raw, aes(x = Regime, y = FDR_min, fill = Regime)) +
  geom_boxplot(alpha = 0.85, outlier.size = 1) +
  geom_hline(yintercept = 0.25, linetype = "dashed", color = "red", linewidth = 0.8) +
  facet_wrap(~ N, labeller = label_both) +
  labs(
    title = "Column-Level Dispersion Ratio (FDR_min) Separates Authentic vs. Fixed-Marginal Matrices",
    subtitle = "Dashed line marks 0.25 diagnostic threshold across 8 regimes (5,200 datasets)",
    x = "Data-Generating Regime",
    y = "Minimum Dimension FDR (Observed SD / Multinomial Null Median)"
  ) +
  theme_bw(base_size = 11) +
  theme(
    axis.text.x = element_text(angle = 25, hjust = 1),
    legend.position = "none",
    plot.margin = margin(10, 12, 10, 28)
  )

ggsave("figures/Figure2_BRM_FDR_Separation.png", p2, width = 9.5, height = 5.4, dpi = 300)

# Figure 3: Calibrated Decision Workflow Gate
df3 <- data.frame(
  x = c(1, 2, 3, 4),
  y = c(1, 1, 1, 1),
  Label = c("Step 1:\nReverse-Code &\nRow Clean",
            "Step 2:\nscreen_ordinal_ega()\n(B = 2,000)",
            "Step 3A (Flagged):\nFDR_min < 0.25 &\np_FDR < 0.025/K",
            "Step 3B (Cleared):\nRun UVA(), EGA(),\n& bootEGA()")
)

p3 <- ggplot(df3, aes(x = x, y = y)) +
  geom_tile(aes(fill = factor(x)), width = 0.78, height = 0.48, color = "black") +
  geom_text(aes(label = Label), size = 3.5, fontface = "bold") +
  geom_segment(aes(x = 1.42, xend = 1.58, y = 1, yend = 1), arrow = arrow(length = unit(0.2, "cm"))) +
  geom_segment(aes(x = 2.42, xend = 2.58, y = 1, yend = 1), arrow = arrow(length = unit(0.2, "cm"))) +
  geom_segment(aes(x = 2.42, xend = 3.58, y = 0.85, yend = 0.85), linetype = "dashed", arrow = arrow(length = unit(0.2, "cm"))) +
  ylim(0.6, 1.4) +
  labs(title = "Figure 3. Recommended Pre-Modeling Provenance Gate for EGAnet Workflows", x = NULL, y = NULL) +
  theme_void(base_size = 11) +
  theme(legend.position = "none", plot.title = element_text(hjust = 0.5, face = "bold"))

ggsave("figures/Figure3_BRM_Workflow.png", p3, width = 9.5, height = 3.6, dpi = 300)
message("Saved Figure1, Figure2, and Figure3 PNGs.")
