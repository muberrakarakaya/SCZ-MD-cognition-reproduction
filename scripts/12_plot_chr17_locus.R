#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(ggplot2)
  library(data.table)
  library(patchwork)
})

CHR <- 17
START <- 700000
END   <- 1900000

# Reference bim for positions
bim <- fread(sprintf("data/ref/1000G_EUR/%d.bim", CHR), header = FALSE,
             col.names = c("CHR", "SNP", "CM", "BP", "A1g", "A2g"))

load_region <- function(trait) {
  f <- sprintf("data/processed/%s.sumstats.gz", trait)
  d <- fread(cmd = sprintf("gzcat %s", f), header = TRUE)
  d <- d[!is.na(SNP) & SNP != "" & !is.na(Z) & !is.na(N)]
  d <- merge(d, bim[, .(SNP, BP)], by = "SNP")
  d <- d[BP >= START & BP <= END]
  # Compute P from Z (2-sided)
  d[, P := 2 * pnorm(-abs(Z))]
  d[, logP := -log10(P)]
  d
}

scz <- load_region("scz")
rt  <- load_region("reaction_time")
scz[, trait := "SCZ"]
rt[, trait := "Reaction time"]

# Lead SNPs to annotate
scz_lead <- "rs4790084"
rt_lead  <- "rs12452627"

combined <- rbind(
  scz[, .(SNP, BP, logP, trait)],
  rt[,  .(SNP, BP, logP, trait)]
)

# Custom colors
colors <- c("SCZ" = "#4A90E2", "Reaction time" = "#E27B4A")

p <- ggplot(combined, aes(BP / 1e6, logP, color = trait)) +
  geom_point(size = 1.2, alpha = 0.7) +
  scale_color_manual(values = colors, name = NULL) +
  # Lead SNP vertical lines
  geom_vline(xintercept = scz[SNP == scz_lead, BP] / 1e6,
             linetype = "dashed", color = "#4A90E2", linewidth = 0.7) +
  geom_vline(xintercept = rt[SNP == rt_lead, BP] / 1e6,
             linetype = "dashed", color = "#E27B4A", linewidth = 0.7) +
  # Genome-wide significance line
  geom_hline(yintercept = -log10(5e-8), linetype = "dotted",
             color = "red", linewidth = 0.5) +
  annotate("text", x = START / 1e6, y = -log10(5e-8) + 0.3,
           label = "P = 5e-8", hjust = 0, size = 3, color = "red") +
  labs(title = "Colocalization at Chr17: SCZ and reaction time",
       subtitle = sprintf("Region: %.2f-%.2f Mb (PP.H4 = 0.977)", START/1e6, END/1e6),
       x = "Position (Mb)", y = "-log10(P)") +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(size = 10, color = "gray30"),
    legend.position = "top"
  )

dir.create("figures", showWarnings = FALSE)
ggsave("figures/fig4_chr17_locus.png", p, width = 8, height = 5, dpi = 300)
cat("Saved: figures/fig4_chr17_locus.png\n")
