#!/usr/bin/env bash
set -eo pipefail

# ============================================================
# LDSC munge_sumstats.py for all 7 traits
#
# SCZ, MD, MD_sensitivity : INFO and MAF filters active
# Cognitive traits        : INFO and MAF filters active
#                           (INFO=1 and FRQ=0.5 filled in _fixed)
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p data/processed logs

MUNGE="external/ldsc/munge_sumstats.py"
HM3="data/ref/w_hm3.snplist"

run_munge() {
  local trait="$1"
  local infile="$2"
  echo "============================================================"
  echo "[$(date '+%H:%M:%S')] Munge: $trait"
  echo "  Input: $infile"
  echo "============================================================"
  python "$MUNGE" \
    --sumstats "$infile" \
    --out "data/processed/${trait}" \
    --merge-alleles "$HM3" \
    --a1 A1 --a2 A2 --p P \
    --signed-sumstats BETA,0 \
    --info-min 0.9 --maf-min 0.01 \
    --chunksize 500000 \
    2>&1 | tee "logs/munge_${trait}.log" | tail -20
  echo "[$(date '+%H:%M:%S')] Done: data/processed/${trait}.sumstats.gz"
  echo
}

run_munge "scz"                      "data/processed/scz_prepared.tsv.gz"
run_munge "md"                       "data/processed/md_prepared.tsv.gz"
run_munge "md_sensitivity"           "data/processed/md_sensitivity_prepared.tsv.gz"
run_munge "reaction_time"            "data/processed/reaction_time_fixed.tsv.gz"
run_munge "memory"                   "data/processed/memory_fixed.tsv.gz"
run_munge "verbal_numerical"         "data/processed/verbal_numerical_fixed.tsv.gz"
run_munge "educational_attainment"   "data/processed/educational_attainment_fixed.tsv.gz"

echo "============================================================"
echo "[$(date '+%H:%M:%S')] All munge steps complete."
echo "============================================================"
ls -lh data/processed/*.sumstats.gz
