#!/usr/bin/env Rscript
# =====================================================================
# ORA using gprofiler2 and clusterProfiler
# Terminal alternative to WebGestalt website
#
# Input :  results/gene_mapping/genes_<t1>_<t2>.txt
# Output:  results/ora/output/<name>_gprofiler.tsv
#          results/ora/output/<name>_clusterProfiler.tsv
# =====================================================================

suppressPackageStartupMessages({
  library(gprofiler2)
  library(clusterProfiler)
  library(org.Hs.eg.db)
  library(data.table)
})

GENE_DIR <- "results/gene_mapping"
OUT_DIR  <- "results/ora/output"
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)

gene_files <- list.files(GENE_DIR, pattern = "^genes_.*\\.txt$",
                         full.names = TRUE)
if (length(gene_files) == 0) {
  stop("No gene lists found in ", GENE_DIR)
}

summary_rows <- list()

for (gf in gene_files) {
  name <- sub("\\.txt$", "", sub("^genes_", "", basename(gf)))
  cat(sprintf("\n════════════════════════════════════════\n"))
  cat(sprintf("  ORA: %s\n", name))
  cat(sprintf("════════════════════════════════════════\n"))

  genes <- readLines(gf)
  genes <- unique(genes[!is.na(genes) & genes != ""])
  cat(sprintf("  %d genes\n", length(genes)))

  if (length(genes) < 5) {
    cat("  Too few genes - skipping\n")
    next
  }

  # --- gprofiler2 ---
  tryCatch({
    gp <- gost(query = genes, organism = "hsapiens",
               sources = c("GO:BP", "KEGG", "REAC"),
               correction_method = "fdr",
               user_threshold = 0.05,
               evcodes = FALSE)
    if (!is.null(gp) && !is.null(gp$result) && nrow(gp$result) > 0) {
      gp_dt <- as.data.table(gp$result)
      fwrite(gp_dt, file.path(OUT_DIR, paste0(name, "_gprofiler.tsv")),
             sep = "\t")
      cat(sprintf("  gprofiler2: %d significant terms\n", nrow(gp_dt)))
      print(head(gp_dt[, .(source, term_name, p_value, term_size)], 5))
      summary_rows[[length(summary_rows) + 1]] <- data.table(
        trait_pair = name, tool = "gprofiler2",
        n_terms = nrow(gp_dt), top_term = gp_dt$term_name[1])
    } else {
      cat("  gprofiler2: no significant terms\n")
    }
  }, error = function(e) cat("  gprofiler2 error:", e$message, "\n"))

  # --- clusterProfiler (GO-BP) ---
  tryCatch({
    eg <- bitr(genes, fromType = "SYMBOL", toType = "ENTREZID",
               OrgDb = org.Hs.eg.db, drop = TRUE)
    if (nrow(eg) > 0) {
      ego <- enrichGO(gene = eg$ENTREZID, OrgDb = org.Hs.eg.db,
                      ont = "BP", pAdjustMethod = "BH",
                      pvalueCutoff = 0.05, qvalueCutoff = 0.05,
                      readable = TRUE)
      ego_df <- as.data.frame(ego)
      if (nrow(ego_df) > 0) {
        fwrite(as.data.table(ego_df),
               file.path(OUT_DIR, paste0(name, "_clusterProfiler.tsv")),
               sep = "\t")
        cat(sprintf("  clusterProfiler GO-BP: %d significant terms\n",
                    nrow(ego_df)))
      } else {
        cat("  clusterProfiler: no significant GO terms\n")
      }
    }
  }, error = function(e) cat("  clusterProfiler error:", e$message, "\n"))
}

# Save summary
if (length(summary_rows) > 0) {
  fwrite(rbindlist(summary_rows),
         file.path(OUT_DIR, "ORA_summary.tsv"), sep = "\t")
  cat("\nSummary saved.\n")
}

cat("\nDone. Results in ", OUT_DIR, "\n")
