#!/usr/bin/env bash
set -eo pipefail
export LC_ALL=C

# ============================================================
# PLINK clumping for all 7 traits across all 22 chromosomes
#
# Input : data/processed/*_prepared.tsv.gz (or *_fixed.tsv.gz)
# Output: results/coloc/{trait}_chr{N}.clumped
#         results/coloc/{trait}_all_clumps.tsv (merged)
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p results/coloc logs

REF_BASE="data/ref/1000G_EUR"
P_THRESH=5e-8
R2_THRESH=0.1
KB_THRESH=500

# ------------------------------------------------------------
# Generate clump input (SNP + P) for each trait
# ------------------------------------------------------------
declare_trait_files() {
  echo "scz:data/processed/scz_prepared.tsv.gz"
  echo "md:data/processed/md_prepared.tsv.gz"
  echo "reaction_time:data/processed/reaction_time_fixed.tsv.gz"
  echo "memory:data/processed/memory_fixed.tsv.gz"
  echo "verbal_numerical:data/processed/verbal_numerical_fixed.tsv.gz"
  echo "educational_attainment:data/processed/educational_attainment_fixed.tsv.gz"
}

echo "=== Step 1: Generate clump inputs ==="
declare_trait_files | while IFS=: read -r trait file; do
  out="/tmp/${trait}_for_clump.txt"
  gzcat "$file" | \
    awk -F'\t' -v OFS='\t' 'NR==1{print "SNP","P"; next} $1!="NA" && $4!="NA" {print $1, $4}' \
    > "$out"
  echo "  $trait → $out ($(wc -l < "$out") SNPs)"
done

echo
echo "=== Step 2: Clump each trait × chromosome ==="

declare_trait_files | while IFS=: read -r trait file; do
  echo
  echo "════════════════════════════════════════"
  echo "Clumping: $trait"
  echo "════════════════════════════════════════"

  merged="results/coloc/${trait}_all_clumps.tsv"
  echo -e "CHR\tF\tSNP\tBP\tP\tTOTAL\tNSIG\tS05\tS01\tS001\tS0001\tSP2" > "$merged"

  for chr in $(seq 1 22); do
    plink \
      --bfile "${REF_BASE}/${chr}" \
      --clump "/tmp/${trait}_for_clump.txt" \
      --clump-p1 "$P_THRESH" \
      --clump-r2 "$R2_THRESH" \
      --clump-kb "$KB_THRESH" \
      --out "results/coloc/${trait}_chr${chr}" \
      > /dev/null 2>&1

    if [[ -f "results/coloc/${trait}_chr${chr}.clumped" ]]; then
      # Skip header, add to merged
      tail -n +2 "results/coloc/${trait}_chr${chr}.clumped" >> "$merged"
    fi
  done

  n_clumps=$(tail -n +2 "$merged" | wc -l)
  echo "  → $n_clumps clumps total for $trait"
done

echo
echo "════════════════════════════════════════"
echo "All clumping complete."
echo "════════════════════════════════════════"
ls -lh results/coloc/*_all_clumps.tsv
