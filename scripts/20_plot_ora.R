#!/usr/bin/env Rscript
# =====================================================================
# Figure 10: SCZ x RT ORA bar chart (top GO terms)
# Figure 11: Trait x Pathway heatmap
# =====================================================================

suppressPackageStartupMessages({
  library(ggplot2)
  library(data.table)
})

ORA_DIR <- "results/ora/output"
OUT_DIR <- "figures"
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)

# ---------------------------------------------------------------------
# Fig 10 - SCZ x RT ORA top terms
# ---------------------------------------------------------------------
cat("Figure 10: SCZ x RT ORA top terms...\n")

gp_file <- file.path(ORA_DIR, "scz_reaction_time_gprofiler.tsv")
if (!file.exists(gp_file)) stop("Missing: ", gp_file)

gp <- fread(gp_file)
gp <- gp[order(p_value)]
top <- head(gp, 15)
top[, term_name := factor(term_name, levels = rev(term_name))]

p10 <- ggplot(top, aes(x = term_name, y = -log10(p_value),
                       fill = source)) +
  geom_bar(stat = "identity", alpha = 0.85) +
  coord_flip() +
  scale_fill_manual(values = c("GO:BP" = "#4A90E2",
                                "KEGG"  = "#E27B4A",
                                "REAC"  = "#5CB85C"),
                    name = "Source") +
  labs(title = "SCZ x Reaction time: top enriched pathways",
       subtitle = "36 genes, 56 significant terms (gprofiler2)",
       x = NULL, y = "-log10(P)") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.major.y = element_blank(),
        plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(size = 10, color = "gray30"))

ggsave(file.path(OUT_DIR, "fig10_scz_rt_ora.png"),
       p10, width = 9, height = 6, dpi = 300)
cat("  Saved: figures/fig10_scz_rt_ora.png\n")

# ---------------------------------------------------------------------
# Fig 11 - Trait x Pathway heatmap
# ---------------------------------------------------------------------
cat("Figure 11: Trait x Pathway heatmap...\n")

# Load all gprofiler outputs
files <- list.files(ORA_DIR, pattern = "_gprofiler\\.tsv$", full.names = TRUE)
all_terms <- list()

for (f in files) {
  name <- sub("_gprofiler\\.tsv$", "", basename(f))
  d <- fread(f)
  if (nrow(d) == 0) next
  d <- d[order(p_value)]
  d <- head(d, 5)  # top 5 per trait
  d[, trait := name]
  all_terms[[length(all_terms) + 1]] <- d[, .(trait, term_name, p_value)]
}

if (length(all_terms) > 0) {
  terms_dt <- rbindlist(all_terms, fill = TRUE)

  # Use -log10(p) as value
  terms_dt[, score := -log10(p_value)]

  # Get top 20 unique terms
  top_terms <- terms_dt[, .(max_score = max(score)), by = term_name]
  top_terms <- top_terms[order(-max_score)]
  top20 <- head(top_terms$term_name, 20)

  sub <- terms_dt[term_name %in% top20]

  # Fill missing combos with 0
  grid <- CJ(trait = unique(sub$trait), term_name = top20)
  grid <- merge(grid, sub[, .(trait, term_name, score)],
                by = c("trait", "term_name"), all.x = TRUE)
  grid[is.na(score), score := 0]

  grid[, trait := factor(trait,
    levels = c("scz_reaction_time", "md_reaction_time",
               "scz_educational_attainment", "md_educational_attainment",
               "scz_verbal_numerical", "md_verbal_numerical",
               "scz_memory"))]
  grid[, term_name := factor(term_name,
    levels = rev(top20))]

  p11 <- ggplot(grid, aes(trait, term_name, fill = score)) +
    geom_tile(color = "white", linewidth = 0.5) +
    scale_fill_gradient(low = "#FFFFFF", high = "#B2182B",
                        name = "-log10(P)") +
    labs(title = "Top enriched terms across trait pairs",
         subtitle = "Top 5 terms per pair (gprofiler2, FDR < 0.05)",
         x = NULL, y = NULL) +
    theme_minimal(base_size = 11) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 9),
          axis.text.y = element_text(size = 8),
          panel.grid = element_blank(),
          plot.title = element_text(face = "bold"),
          plot.subtitle = element_text(size = 10, color = "gray30"))

  ggsave(file.path(OUT_DIR, "fig11_pathway_heatmap.png"),
         p11, width = 11, height = 8, dpi = 300)
  cat("  Saved: figures/fig11_pathway_heatmap.png\n")
} else {
  cat("  No data for Fig 11\n")
}

cat("\nDone.\n")
