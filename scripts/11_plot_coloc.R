#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(ggplot2)
  library(data.table)
})

d <- fread("results/coloc/coloc_summary.tsv")

p <- ggplot(d, aes(x = PP.H4)) +
  geom_histogram(bins = 30, fill = "#4A90E2", color = "white", alpha = 0.9) +
  geom_vline(xintercept = c(0.6, 0.8), linetype = "dashed",
             color = c("orange", "red"), linewidth = 0.8) +
  annotate("text", x = 0.6, y = Inf, label = "supportive\n(0.6)",
           vjust = 1.5, hjust = -0.1, color = "orange", size = 3) +
  annotate("text", x = 0.8, y = Inf, label = "strong\n(0.8)",
           vjust = 1.5, hjust = -0.1, color = "red", size = 3) +
  labs(title = "Colocalization PP.H4 distribution",
       subtitle = "148 coloc.abf tests across 8 trait pairs",
       x = "PP.H4 (probability of shared causal variant)",
       y = "Number of tests") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

ggsave("figures/fig3_coloc_ppH4.png", p, width = 7, height = 5, dpi = 300)
cat("Saved: figures/fig3_coloc_ppH4.png\n")
