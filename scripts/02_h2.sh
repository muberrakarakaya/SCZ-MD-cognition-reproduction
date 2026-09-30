#!/usr/bin/env bash
set -eo pipefail

# ============================================================
# LDSC --h2 (SNP-based heritability) for 7 traits
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p results/ldsc logs

REF_LD="data/ref/eur_w_ld_chr/"
W_LD="data/ref/eur_w_ld_chr/"

TRAITS=(
  scz
  md
  md_sensitivity
  reaction_time
  memory
  verbal_numerical
  educational_attainment
)

for trait in "${TRAITS[@]}"; do
  echo "============================================================"
  echo "[$(date '+%H:%M:%S')] h2: $trait"
  echo "============================================================"
  python external/ldsc/ldsc.py \
    --h2 "data/processed/${trait}.sumstats.gz" \
    --ref-ld-chr "$REF_LD" \
    --w-ld-chr "$W_LD" \
    --out "results/ldsc/${trait}_h2" \
    2>&1 | tee "logs/h2_${trait}.log" | tail -15
  echo
done

echo "============================================================"
echo "[$(date '+%H:%M:%S')] All h2 complete."
echo "============================================================"
ls -lh results/ldsc/*.log
