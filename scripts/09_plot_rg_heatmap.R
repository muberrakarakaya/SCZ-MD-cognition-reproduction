#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(ggplot2)
  library(data.table)
})

# Read rg results
rg <- fread("results/ldsc/rg_all_pairs.tsv")

# Short trait names
short <- c(
  "scz" = "SCZ",
  "md" = "MD",
  "reaction_time" = "RT",
  "memory" = "Memory",
  "verbal_numerical" = "VNR",
  "educational_attainment" = "EA"
)

# Clean file paths
rg[, t1 := gsub("data/processed/|\\.sumstats\\.gz", "", p1)]
rg[, t2 := gsub("data/processed/|\\.sumstats\\.gz", "", p2)]

# Traits order
traits <- c("scz", "md", "reaction_time", "memory",
            "verbal_numerical", "educational_attainment")

# Build symmetric matrix manually (avoid melt)
labels <- short[traits]
n <- length(labels)
mat <- matrix(NA, n, n, dimnames = list(labels, labels))

for (i in 1:nrow(rg)) {
  t1 <- rg$t1[i]; t2 <- rg$t2[i]; r <- rg$rg[i]
  mat[short[t1], short[t2]] <- r
  mat[short[t2], short[t1]] <- r
}
diag(mat) <- 1

# Convert to data.frame manually (no melt)
df <- expand.grid(Trait1 = labels, Trait2 = labels, stringsAsFactors = FALSE)
df$rg <- as.vector(mat)

# Ensure trait order
df$Trait1 <- factor(df$Trait1, levels = labels)
df$Trait2 <- factor(df$Trait2, levels = rev(labels))

# Plot
p <- ggplot(df, aes(Trait1, Trait2, fill = rg)) +
  geom_tile(color = "white", linewidth = 0.5) +
  geom_text(aes(label = sprintf("%.2f", rg)), color = "black", size = 3.5) +
  scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B",
                       midpoint = 0, limits = c(-1, 1),
                       name = "Genetic\ncorrelation") +
  labs(title = "Genetic correlations between SCZ, MD, and cognitive traits",
       subtitle = "LDSC results, 15 pairwise tests",
       x = NULL, y = NULL) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid = element_blank(),
    axis.text = element_text(size = 11, face = "bold"),
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(size = 10, color = "gray30")
  ) +
  coord_fixed()

dir.create("figures", showWarnings = FALSE)
ggsave("figures/fig1_rg_heatmap.png", p, width = 7, height = 6, dpi = 300)
cat("Saved: figures/fig1_rg_heatmap.png\n")
