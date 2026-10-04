#!/usr/bin/env Rscript
# Exploratory association: colocalized SNPs vs cognitive scores
# TEMPLATE - requires private clinical cohort (SCZ n=220, MD n=105)

suppressPackageStartupMessages({
  library(data.table)
  library(ggplot2)
})

CLINICAL_DATA <- "data/clinical/clinical_data.tsv"
COLOC_SUMMARY <- "results/coloc/coloc_summary.tsv"
OUT_DIR       <- "results/exploratory"
PP_H4_THRESHOLD <- 0.8
COGNITIVE_VARS <- c("MCCB_total", "RBANS_total", "RBANS_language",
                    "RBANS_memory", "RBANS_attention")
COVARIATES <- c("age", "sex", "BMI", "education",
                "illness_duration", "symptom_severity")

dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)

if (!file.exists(CLINICAL_DATA)) {
  stop(paste("Clinical data not found:", CLINICAL_DATA,
             "\nRequires private clinical cohort. See docs."))
}

clinical <- fread(CLINICAL_DATA)
coloc <- fread(COLOC_SUMMARY)
coloc <- coloc[PP.H4 > PP_H4_THRESHOLD]
if (nrow(coloc) == 0) stop("No colocalized regions with PP.H4 > ", PP_H4_THRESHOLD)

if (!("SNP" %in% colnames(coloc))) {
  warning("No SNP column in coloc summary. Using region IDs.")
  coloc[, SNP := paste0("chr", chr, ":", start, "-", end)]
}
snp_list <- unique(coloc$SNP)

results <- data.table()
for (snp in snp_list) {
  if (!(snp %in% colnames(clinical))) next
  for (cog in COGNITIVE_VARS) {
    if (!(cog %in% colnames(clinical))) next
    f <- sprintf("%s ~ %s + %s", cog, snp, paste(COVARIATES, collapse = " + "))
    fit <- tryCatch(lm(as.formula(f), data = clinical), error = function(e) NULL)
    if (is.null(fit)) next
    co <- summary(fit)$coefficients
    if (!(snp %in% rownames(co))) next
    results <- rbind(results, data.table(
      SNP = snp, Cognitive = cog,
      Beta = co[snp, "Estimate"],
      SE   = co[snp, "Std. Error"],
      P    = co[snp, "Pr(>|t|)"]))
  }
}

if (nrow(results) > 0) {
  results[, P_FDR := p.adjust(P, method = "fdr")]
  setorder(results, P)
  fwrite(results, file.path(OUT_DIR, "exploratory_association_results.tsv"),
         sep = "\t")
  print(results[P_FDR < 0.05])
}
