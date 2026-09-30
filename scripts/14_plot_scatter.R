#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(ggplot2)
  library(data.table)
  library(patchwork)
})

# ---- Panel 1: h2 ----
h2 <- data.table(
  trait = c("SCZ", "MD", "RT", "Memory", "VNR", "EA"),
  our   = c(0.2896, 0.0453, 0.0810, 0.0636, 0.4699, 0.1278),
  paper = c(0.1589, 0.0211, 0.0676, 0.0436, 0.1912, 0.1641)
)

r_h2 <- cor(h2$paper, h2$our, method = "pearson")

p1 <- ggplot(h2, aes(paper * 100, our * 100)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray50") +
  geom_point(size = 4, color = "#4A90E2") +
  geom_text(aes(label = trait), hjust = -0.3, vjust = 0.5, size = 3.5) +
  labs(title = "Heritability (h2SNP)",
       subtitle = sprintf("Pearson r = %.2f", r_h2),
       x = "Paper (%)", y = "This reproduction (%)") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(size = 10, color = "gray30")) +
  coord_fixed()

# ---- Panel 2: rg ----
rg <- data.table(
  pair  = c("SCZ-MD", "SCZ-RT", "SCZ-Memory", "SCZ-VNR", "SCZ-EA",
            "MD-RT", "MD-Memory", "MD-VNR", "MD-EA",
            "RT-Memory", "RT-VNR", "RT-EA",
            "Memory-VNR", "Memory-EA", "VNR-EA"),
  our   = c(0.352, -0.223, -0.288, 0.052, 0.009,
            -0.017, -0.233, -0.265, -0.244,
            0.168, 0.021, 0.082,
            0.731, 0.758, 1.000),
  paper = c(0.341, -0.256, -0.283, -0.320, 0.030,
            0.000, -0.244, -0.244, -0.265,
            0.240, 0.180, 0.100,
            0.453, 0.103, 0.756)
)

r_rg <- cor(rg$paper, rg$our, method = "pearson")

p2 <- ggplot(rg, aes(paper, our)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray50") +
  geom_hline(yintercept = 0, linetype = "dotted", color = "gray70") +
  geom_vline(xintercept = 0, linetype = "dotted", color = "gray70") +
  geom_point(size = 3, color = "#E27B4A", alpha = 0.8) +
  labs(title = "Genetic correlation (rg)",
       subtitle = sprintf("Pearson r = %.2f", r_rg),
       x = "Paper", y = "This reproduction") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(size = 10, color = "gray30")) +
  coord_fixed()

combined <- p1 + p2 +
  plot_annotation(
    title = "Reproduction vs paper: heritability and genetic correlations",
    theme = theme(plot.title = element_text(face = "bold", size = 14))
  )

ggsave("figures/fig6_scatter.png", combined, width = 11, height = 5.5, dpi = 300)
cat("Saved: figures/fig6_scatter.png\n")
