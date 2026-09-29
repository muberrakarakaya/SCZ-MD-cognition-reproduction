#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# SCZ: convert PGC VCF summary statistics to LDSC-compatible TSV
#
# Input : data/raw/scz/scz2022_primary.vcf.tsv.gz
# Output: data/processed/scz_prepared.tsv.gz
#
# Source columns (PGC SCZ wave 3, Trubetskoy et al. 2022):
#   1=CHROM 2=ID 3=POS 4=A1 5=A2 6=FCAS 7=FCON 8=IMPINFO
#   9=BETA 10=SE 11=PVAL 12=NGT 13=DIRE 14=NCAS 15=NCON 16=NEFFDIV2
#
# Output columns:
#   SNP A1 A2 P BETA SE N INFO FRQ
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]}")/.."

IN="data/raw/scz/scz2022_primary.vcf.tsv.gz"
OUT="data/processed/scz_prepared.tsv.gz"
mkdir -p data/processed

echo "============================================================"
echo "Preparing SCZ: $IN"
echo "============================================================"

gzcat "$IN" \
  | grep -v '^##' \
  | awk -v OFS='\t' '
      NR==1 {
        print "SNP","A1","A2","P","BETA","SE","N","INFO","FRQ"
        next
      }
      {
        n   = $14 + $15    # NCAS + NCON
        frq = $7           # FCON (control allele frequency)
        print $2, $4, $5, $11, $9, $10, n, $8, frq
      }
  ' \
  | gzip -c > "$OUT"

echo "Done. First 3 lines:"
gzcat "$OUT" | head -3
echo
echo "Total lines (incl. header):"
gzcat "$OUT" | wc -l
