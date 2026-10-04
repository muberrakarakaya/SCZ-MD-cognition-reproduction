#!/usr/bin/env Rscript
# =====================================================================
# Positional gene mapping - terminal alternative to FUMA SNP2GENE
#
# Maps SNPs from colocalized regions to nearby genes using UCSC refGene
# (hg19). Window: +/- 10 kb around each gene.
#
# Input :  results/fuma/fuma_input_*.txt      (SNP + P)
#          data/ref/genes/refGene_hg19.txt.gz
#          data/ref/1000G_EUR/*.bim
# Output:  results/gene_mapping/genes_by_region.tsv
#          results/gene_mapping/genes_<t1>_<t2>.txt
# =====================================================================

suppressPackageStartupMessages({
  library(data.table)
})

FUMA_DIR  <- "results/fuma"
BIM_DIR   <- "data/ref/1000G_EUR"
GENE_FILE <- "data/ref/genes/refGene_hg19.txt.gz"
OUT_DIR   <- "results/gene_mapping"
WINDOW    <- 10000   # 10 kb

dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)

# ---------------------------------------------------------------------
# Load gene positions from refGene
# ---------------------------------------------------------------------
cat("Loading refGene...\n")
genes <- fread(cmd = sprintf("gzcat %s", GENE_FILE),
               header = FALSE, sep = "\t", quote = "",
               colClasses = "character")

# refGene columns: bin, name, chrom, strand, txStart, txEnd, ...
#                  ..., name2 (gene symbol, column 13)
setnames(genes, c("V3", "V5", "V6", "V13"),
                c("chrom", "txStart", "txEnd", "symbol"),
         skip_absent = TRUE)

genes[, chrom := sub("^chr", "", chrom)]
genes[, chrom := suppressWarnings(as.integer(chrom))]
genes[, txStart := suppressWarnings(as.integer(txStart))]
genes[, txEnd   := suppressWarnings(as.integer(txEnd))]

genes <- genes[!is.na(chrom) & !is.na(txStart) & !is.na(txEnd)]
genes <- genes[symbol != "" & !is.na(symbol)]

# Collapse to gene-level coordinates
genes <- genes[, .(start = min(txStart), end = max(txEnd)),
               by = .(chrom, symbol)]
cat(sprintf("  %d unique genes\n", nrow(genes)))

# ---------------------------------------------------------------------
# Load 1000G BIM positions
# ---------------------------------------------------------------------
cat("Loading BIM positions...\n")
bim_all <- list()
for (c in 1:22) {
  f <- file.path(BIM_DIR, paste0(c, ".bim"))
  if (!file.exists(f)) next
  d <- fread(f, header = FALSE,
             col.names = c("CHR", "SNP", "CM", "BP", "A1", "A2"))
  bim_all[[length(bim_all) + 1]] <- d
}
bim <- rbindlist(bim_all)
setkey(bim, SNP)
cat(sprintf("  %d SNPs loaded\n", nrow(bim)))

# ---------------------------------------------------------------------
# Process each FUMA input file
# ---------------------------------------------------------------------
input_files <- list.files(FUMA_DIR, pattern = "^fuma_input_.*\\.txt$",
                          full.names = TRUE)
cat(sprintf("Processing %d region files...\n\n", length(input_files)))

all_genes <- list()

for (f in input_files) {
  base <- sub("\\.txt$", "", sub("^fuma_input_", "", basename(f)))
  # Example: scz_reaction_time_chr17_782979_1802979
  parts <- strsplit(base, "_")[[1]]
  chr_idx <- grep("^chr", parts)[1]
  t1 <- parts[1]
  t2 <- paste(parts[2:(chr_idx - 1)], collapse = "_")
  region_chr <- as.integer(sub("^chr", "", parts[chr_idx]))

  cat(sprintf("[%s] %s x %s (chr%d)\n", base, t1, t2, region_chr))

  # Read SNPs
  snps <- fread(f, header = TRUE, sep = "\t")
  if (nrow(snps) == 0) { cat("  no SNPs in file\n"); next }

  # Merge with BIM to get positions
  snps <- merge(snps[, .(SNP)], bim[, .(SNP, BP)],
                by = "SNP")
  if (nrow(snps) == 0) { cat("  no SNPs matched BIM\n"); next }

  snp_start <- min(snps$BP)
  snp_end   <- max(snps$BP)

  # Genes within region +/- WINDOW
  hit <- genes[chrom == region_chr &
               end >= (snp_start - WINDOW) &
               start <= (snp_end + WINDOW)]

  if (nrow(hit) == 0) {
    cat("  no genes in window\n")
    next
  }

  hit[, `:=`(region    = base,
             trait1    = t1,
             trait2    = t2,
             chr       = region_chr,
             snp_start = snp_start,
             snp_end   = snp_end,
             n_snps    = nrow(snps))]

  all_genes[[length(all_genes) + 1]] <- hit
  cat(sprintf("  %d genes\n", nrow(hit)))
}

# ---------------------------------------------------------------------
# Save
# ---------------------------------------------------------------------
if (length(all_genes) > 0) {
  combined <- rbindlist(all_genes, fill = TRUE)
  fwrite(combined, file.path(OUT_DIR, "genes_by_region.tsv"), sep = "\t")
  cat(sprintf("\nSaved all genes: %s (%d rows)\n",
              file.path(OUT_DIR, "genes_by_region.tsv"), nrow(combined)))

  # Per trait-pair gene lists
  for (key in unique(paste(combined$trait1, combined$trait2, sep = "___"))) {
    sp <- strsplit(key, "___")[[1]]
    t1 <- sp[1]; t2 <- sp[2]
    sub <- combined[trait1 == t1 & trait2 == t2]
    uniq <- unique(sub$symbol[!is.na(sub$symbol) & sub$symbol != ""])
    out_file <- file.path(OUT_DIR, sprintf("genes_%s_%s.txt", t1, t2))
    writeLines(uniq, out_file)
    cat(sprintf("  %s x %s: %d genes -> %s\n",
                t1, t2, length(uniq), basename(out_file)))
  }
} else {
  cat("No genes mapped.\n")
}

cat("\nDone.\n")
