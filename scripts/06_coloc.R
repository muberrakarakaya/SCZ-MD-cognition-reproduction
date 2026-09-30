#!/usr/bin/env Rscript
# ============================================================
# Colocalization using coloc.abf
# Usage: 06_coloc.R <trait1> <trait2> <chr> <start> <end>
# ============================================================

suppressPackageStartupMessages({
  library(coloc)
  library(data.table)
})

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 5) {
  stop("Usage: 06_coloc.R <trait1> <trait2> <chr> <start> <end>")
}

t1 <- args[1]; t2 <- args[2]
chr <- as.integer(args[3])
start <- as.integer(args[4]); end <- as.integer(args[5])

cat(sprintf("Colocalization: %s vs %s\n", t1, t2))
cat(sprintf("Region: chr%d:%d-%d (%d kb)\n", chr, start, end, (end-start)/1000))

# --------------------------------------------------------
# Load sumstats (LDSC munged: SNP A1 A2 Z N)
# --------------------------------------------------------
load_region <- function(trait, chr, start, end) {
  f <- sprintf("data/processed/%s.sumstats.gz", trait)
  d <- fread(cmd = sprintf("gzcat %s", f), header = TRUE, data.table = TRUE)
  # Clean empty
  d <- d[!is.na(SNP) & SNP != "" & !is.na(Z) & !is.na(N)]
  # Get position from bim
  bim <- fread(sprintf("data/ref/1000G_EUR/%d.bim", chr), header = FALSE,
               col.names = c("CHR", "SNP", "CM", "BP", "A1g", "A2g"))
  d <- merge(d, bim[, .(SNP, BP)], by = "SNP")
  d[BP >= start & BP <= end]
}

d1 <- load_region(t1, chr, start, end)
d2 <- load_region(t2, chr, start, end)
cat(sprintf("  %s: %d SNPs\n", t1, nrow(d1)))
cat(sprintf("  %s: %d SNPs\n", t2, nrow(d2)))

# Merge by SNP
common <- merge(d1[, .(SNP, A1, A2, Z, N, BP)],
                d2[, .(SNP, A1, A2, Z, N, BP)],
                by = c("SNP", "BP"),
                suffixes = c("_1", "_2"))

# Allele-consistent only
common <- common[(A1_1 == A1_2 & A2_1 == A2_2) | (A1_1 == A2_2 & A2_1 == A1_2)]
# Flip Z for reversed allele pairs
common[A1_1 != A1_2, Z_2 := -Z_2]

cat(sprintf("  Common SNPs: %d\n", nrow(common)))

if (nrow(common) < 30) stop("Too few common SNPs")

setkey(common, BP)

# --------------------------------------------------------
# Build coloc datasets (from Z + N)
# --------------------------------------------------------
build_ds <- function(d, Zcol, Ncol) {
  list(
    beta = d[[Zcol]] / sqrt(d[[Ncol]]),
    varbeta = 1 / d[[Ncol]],
    snp = d$SNP,
    position = d$BP,
    N = median(d[[Ncol]]),
    MAF = rep(0.5, nrow(d)),
    type = "quant"
  )
}

ds1 <- build_ds(common, "Z_1", "N_1")
ds2 <- build_ds(common, "Z_2", "N_2")

# --------------------------------------------------------
# Run coloc.abf
# --------------------------------------------------------
cat("\nRunning coloc.abf...\n")
res <- coloc.abf(dataset1 = ds1, dataset2 = ds2)

cat("\n============================================================\n")
cat("Posterior probabilities (H0-H4):\n")
print(res$summary)

# Save
out_dir <- "results/coloc/output"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
out_file <- sprintf("%s/%s_%s_chr%d_%d_%d.tsv",
                    out_dir, t1, t2, chr, start, end)
write.table(res$summary, out_file, sep = "\t", quote = FALSE, row.names = TRUE)
cat(sprintf("\nSaved: %s\n", out_file))

cat("\n=== KEY ===\n")
cat(sprintf("PP.H0 (no assoc):         %.4f\n", res$summary["PP.H0.abf"]))
cat(sprintf("PP.H1 (t1 only):          %.4f\n", res$summary["PP.H1.abf"]))
cat(sprintf("PP.H2 (t2 only):          %.4f\n", res$summary["PP.H2.abf"]))
cat(sprintf("PP.H3 (both, distinct):   %.4f\n", res$summary["PP.H3.abf"]))
cat(sprintf("PP.H4 (both, SHARED):     %.4f\n", res$summary["PP.H4.abf"]))
