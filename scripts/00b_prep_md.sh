#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# MD: convert PGC MDD 2025 TSV summary statistics
#     to LDSC-compatible TSV format
#
# Source columns (per PGC MDD 2025 README):
#   1=CHROM 2=POS 3=ID 4=EA 5=NEA 6=BETA 7=SE 8=PVAL
#   9=FCAS 10=FCON 11=IMPINFO 12=NEFF 13=NCAS 14=NCON
#
# Output columns:
#   SNP A1 A2 P BETA SE N INFO FRQ
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p data/processed

prep_md() {
  local IN="$1"
  local OUT="$2"
  local LABEL="$3"

  echo "============================================================"
  echo "$LABEL: preparing $IN"
  echo "============================================================"

  gzcat "$IN" \
    | grep -v '^##' \
    | awk -v OFS='\t' '
        NR==1 {
          print "SNP","A1","A2","P","BETA","SE","N","INFO","FRQ"
          next
        }
        {
          print $3, $4, $5, $8, $6, $7, $12, $11, $10
        }
      ' \
    | gzip -c > "$OUT"

  echo "Done. First 3 lines:"
  gzcat "$OUT" | head -3
  echo
  echo "Total lines:"
  gzcat "$OUT" | wc -l
  echo
}

# Main analysis: trans-ancestry, 23andMe excluded
prep_md "data/raw/md/mdd2025_div.tsv.gz" \
        "data/processed/md_prepared.tsv.gz" \
        "MD (main analysis)"

# Sensitivity: UK Biobank + 23andMe excluded
prep_md "data/raw/md/mdd2025_noUKBB_eur.tsv.gz" \
        "data/processed/md_sensitivity_prepared.tsv.gz" \
        "MD (sensitivity)"
