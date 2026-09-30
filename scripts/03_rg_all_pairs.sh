#!/usr/bin/env bash
set -eo pipefail

# ============================================================
# LDSC --rg for all 15 pairwise combinations
# (LDSC --rg with N files gives only N-1 pairs against the first;
#  we run all pairs explicitly)
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p results/ldsc logs

REF_LD="data/ref/eur_w_ld_chr/"
W_LD="data/ref/eur_w_ld_chr/"

TRAITS=(
  scz
  md
  reaction_time
  memory
  verbal_numerical
  educational_attainment
)

N=${#TRAITS[@]}

# Combine all pairwise results into one file
OUT="results/ldsc/rg_all_pairs.tsv"
echo -e "p1\tp2\trg\tse\tz\tp\th2_obs_1\th2_obs_se_1\th2_int_1\th2_int_se_1\tgcov_int\tgcov_int_se" > "$OUT"

for ((i=0; i<N; i++)); do
  for ((j=i+1; j<N; j++)); do
    t1="${TRAITS[$i]}"
    t2="${TRAITS[$j]}"
    echo "=== $t1 vs $t2 ==="

    python external/ldsc/ldsc.py \
      --rg "data/processed/${t1}.sumstats.gz,data/processed/${t2}.sumstats.gz" \
      --ref-ld-chr "$REF_LD" \
      --w-ld-chr "$W_LD" \
      --out "results/ldsc/rg_${t1}_${t2}" \
      2>&1 | tail -3

    # Parse summary line
    grep -E "^data/processed" "results/ldsc/rg_${t1}_${t2}.log" >> "$OUT" 2>/dev/null || true
  done
done

echo
echo "============================================================"
echo "All pairwise correlations:"
echo "============================================================"
cat "$OUT"
