#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(ggplot2)
  library(data.table)
})

d <- data.table(
  trait = c("SCZ", "MD", "RT", "Memory", "VNR", "EA"),
  our   = c(0.2896, 0.0453, 0.0810, 0.0636, 0.4699, 0.1278),
  paper = c(0.1589, 0.0211, 0.0676, 0.0436, 0.1912, 0.1641)
)

# Reshape manually to long format
dl <- rbind(
  data.table(trait = d$trait, source = "This reproduction", h2 = d$our),
  data.table(trait = d$trait, source = "Paper",             h2 = d$paper)
)

dl[, trait := factor(trait, levels = c("SCZ", "MD", "RT", "Memory", "VNR", "EA"))]
dl[, source := factor(source, levels = c("This reproduction", "Paper"))]

p <- ggplot(dl, aes(trait, h2 * 100, fill = source)) +
  geom_bar(stat = "identity", position = position_dodge(0.8), width = 0.7) +
  scale_fill_manual(values = c("#4A90E2", "#E27B4A")) +
  labs(title = "SNP-based heritability: reproduction vs paper",
       y = "h2SNP (%)", x = NULL, fill = NULL) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.x = element_blank(),
    axis.text = element_text(size = 11),
    plot.title = element_text(face = "bold"),
    legend.position = "top"
  )

ggsave("figures/fig2_h2_comparison.png", p, width = 7, height = 5, dpi = 300)
cat("Saved: figures/fig2_h2_comparison.png\n")
