#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(ggplot2)
  library(data.table)
})

rg <- fread("results/ldsc/rg_all_pairs.tsv")

short <- c("scz"="SCZ", "md"="MD", "reaction_time"="RT",
           "memory"="Memory", "verbal_numerical"="VNR",
           "educational_attainment"="EA")

rg[, t1 := gsub("data/processed/|\\.sumstats\\.gz", "", p1)]
rg[, t2 := gsub("data/processed/|\\.sumstats\\.gz", "", p2)]

traits <- c("scz","md","reaction_time","memory","verbal_numerical","educational_attainment")
labels <- short[traits]
n <- length(labels)

mat <- matrix(0, n, n, dimnames = list(labels, labels))
for (i in 1:nrow(rg)) {
  t1 <- rg$t1[i]; t2 <- rg$t2[i]; g <- rg$gcov_int[i]
  mat[short[t1], short[t2]] <- g
  mat[short[t2], short[t1]] <- g
}

df <- expand.grid(Trait1 = labels, Trait2 = labels, stringsAsFactors = FALSE)
df$gcov_int <- as.vector(mat)

# Flag cells with high overlap
df$label <- sprintf("%.3f", df$gcov_int)
df$high <- ifelse(df$gcov_int > 0.05 & df$Trait1 != df$Trait2, "*", "")

df$Trait1 <- factor(df$Trait1, levels = labels)
df$Trait2 <- factor(df$Trait2, levels = rev(labels))

p <- ggplot(df, aes(Trait1, Trait2, fill = gcov_int)) +
  geom_tile(color = "white", linewidth = 0.5) +
  geom_text(aes(label = paste0(label, high)), color = "black", size = 3) +
  scale_fill_gradient2(low = "#FFFFFF", mid = "#FEE08B", high = "#D73027",
                       midpoint = 0.05, name = "gcov_int") +
  labs(title = "Cross-trait genetic covariance intercept",
       subtitle = "Cells with * exceed gcov_int = 0.05 (sample overlap warning)",
       x = NULL, y = NULL) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid = element_blank(),
    axis.text = element_text(size = 11, face = "bold"),
    plot.title = element_text(face = "bold"),
    plot.subtitle = element_text(size = 9, color = "gray30")
  ) +
  coord_fixed()

ggsave("figures/fig5_overlap.png", p, width = 7, height = 6, dpi = 300)
cat("Saved: figures/fig5_overlap.png\n")
