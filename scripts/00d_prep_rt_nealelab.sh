#!/usr/bin/env bash
set -eo pipefail
export LC_ALL=C

# ============================================================
# Reaction time (Neale Lab UKB Round 2, field 20023 irnt)
# → LDSC-compatible TSV
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p data/processed logs

RT_FILE="data/raw/rt_nealelab/20023_irnt.gwas.tsv.bgz"
VAR_FILE="data/raw/rt_nealelab/variants.tsv.bgz"
OUT="data/processed/reaction_time_neale.tsv.gz"

echo "[$(date '+%H:%M:%S')] Building variant → rsid map (from column 6)..."
gzcat "$VAR_FILE" | \
  awk -F'\t' -v OFS='\t' 'NR>1 && $6 ~ /^rs/ {print $1, $6}' \
  > /tmp/variant_to_rsid.tsv

echo "  Map size: $(wc -l < /tmp/variant_to_rsid.tsv) SNPs"
echo "  First 3: "
head -3 /tmp/variant_to_rsid.tsv

echo "[$(date '+%H:%M:%S')] Preparing RT file..."
gzcat "$RT_FILE" | \
  awk -F'\t' -v OFS='\t' '
    BEGIN {
      while ((getline line < "/tmp/variant_to_rsid.tsv") > 0) {
        split(line, a, "\t")
        rsid[a[1]] = a[2]
      }
    }
    NR==1 { print "SNP","A1","A2","P","BETA","SE","N","INFO","FRQ"; next }
    {
      variant = $1
      if (!(variant in rsid)) next
      snp = rsid[variant]

      # Parse variant: chr:pos:ref:alt
      n_parts = split(variant, vp, ":")
      ref = vp[3]   # other allele
      alt = vp[4]   # effect allele

      beta = $8
      se   = $9
      p    = $11
      n    = $5
      frq  = $3

      if (beta == "NA" || p == "NA") next
      if (beta == "" || p == "") next

      print snp, alt, ref, p, beta, se, n, "1", frq
    }
  ' | gzip -c > "$OUT"

echo "[$(date '+%H:%M:%S')] Done: $OUT"
ls -lh "$OUT"
echo "First 5 rows:"
gzcat "$OUT" | awk 'NR<=5' | tr '\t' '|'
echo "Total lines:"
gzcat "$OUT" | wc -l
