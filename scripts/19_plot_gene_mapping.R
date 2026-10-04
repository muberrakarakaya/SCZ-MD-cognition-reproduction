#!/usr/bin/env Rscript
# =====================================================================
# Figure 8: Gene count per trait pair
# Figure 9: DLX1/DLX2 locus zoom (Chr2:172.4-173.4 Mb)
# =====================================================================

suppressPackageStartupMessages({
  library(ggplot2)
  library(data.table)
})

GM_DIR  <- "results/gene_mapping"
OUT_DIR <- "figures"
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)

# ---------------------------------------------------------------------
# Fig 8 - Gene count per trait pair
# ---------------------------------------------------------------------
cat("Figure 8: Gene count per trait pair...\n")

gene_files <- list.files(GM_DIR, pattern = "^genes_.*\\.txt$", full.names = TRUE)
counts <- data.table(trait_pair = character(), n_genes = integer())

for (f in gene_files) {
  name <- sub("\\.txt$", "", sub("^genes_", "", basename(f)))
  genes <- readLines(f)
  genes <- genes[!is.na(genes) & genes != ""]
  counts <- rbind(counts, data.table(trait_pair = name, n_genes = length(genes)))
}

counts[, trait_pair := factor(trait_pair, levels = trait_pair[order(n_genes)])]

p8 <- ggplot(counts, aes(x = trait_pair, y = n_genes)) +
  geom_bar(stat = "identity", fill = "#4A90E2", alpha = 0.85) +
  geom_text(aes(label = n_genes), hjust = -0.3, size = 3.5) +
  coord_flip() +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Genes mapped per trait pair",
       subtitle = "Positional mapping (refGene hg19, +/- 10 kb)",
       x = NULL, y = "Number of genes") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.major.y = element_blank(),
        plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(size = 10, color = "gray30"))

ggsave(file.path(OUT_DIR, "fig8_gene_count.png"),
       p8, width = 8, height = 5, dpi = 300)
cat("  Saved: figures/fig8_gene_count.png\n")

# ---------------------------------------------------------------------
# Fig 9 - DLX1/DLX2 locus zoom
# ---------------------------------------------------------------------
cat("Figure 9: DLX1/DLX2 locus...\n")

CHR   <- 2
START <- 172400000
END   <- 173400000

bim <- fread("data/ref/1000G_EUR/2.bim", header = FALSE,
             col.names = c("CHR", "SNP", "CM", "BP", "A1", "A2"))

# NOTE: prep files use P (not Z)
load_trait <- function(path, label) {
  d <- fread(cmd = sprintf("gzcat %s", path), header = TRUE)
  d <- d[!is.na(SNP) & SNP != "" & !is.na(P)]
  d <- merge(d, bim[, .(SNP, BP)], by = "SNP")
  d <- d[BP >= START & BP <= END]
  d[, logP := -log10(as.numeric(P))]
  d[, trait := label]
  d
}

md <- load_trait("data/processed/md_prepared.tsv.gz", "MD")
rt <- load_trait("data/processed/reaction_time_neale.tsv.gz", "Reaction time")

combined <- rbind(
  md[, .(SNP, BP, logP, trait)],
  rt[, .(SNP, BP, logP, trait)]
)

# Gene positions
genes_bed <- data.table(
  gene  = c("DLX1", "DLX2", "DLX2-DT"),
  start = c(172950234, 172964165, 172967733),
  end   = c(172954401, 172967628, 172974710),
  y     = c(2, 4.5, 7)
)

colors <- c("MD" = "#4A90E2", "Reaction time" = "#E27B4A")

p9 <- ggplot() +
  geom_point(data = combined,
             aes(BP / 1e6, logP, color = trait),
             size = 1.2, alpha = 0.7) +
  scale_color_manual(values = colors, name = NULL) +
  geom_segment(data = genes_bed,
               aes(x = start / 1e6, xend = end / 1e6, y = y, yend = y),
               color = "#2C3E50", linewidth = 2.5) +
  geom_text(data = genes_bed,
            aes(x = (start + end) / 2e6, y = y + 0.8, label = gene),
            size = 3.5, fontface = "bold", color = "#2C3E50") +
  geom_hline(yintercept = -log10(5e-8), linetype = "dotted",
             color = "red", linewidth = 0.5) +
  annotate("text", x = START / 1e6, y = -log10(5e-8) + 0.3,
           label = "P = 5e-8", hjust = 0, size = 3, color = "red") +
  labs(title = "DLX1/DLX2 locus at Chr2:172.4-173.4 Mb",
       subtitle = "MD x Reaction time colocalization (PP.H4 = 0.734)",
       x = "Position (Mb)", y = "-log10(P)") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 13),
        plot.subtitle = element_text(size = 10, color = "gray30"),
        legend.position = "top")

ggsave(file.path(OUT_DIR, "fig9_DLX_locus.png"),
       p9, width = 9, height = 5.5, dpi = 300)
cat("  Saved: figures/fig9_DLX_locus.png\n")

cat("\nDone.\n")
