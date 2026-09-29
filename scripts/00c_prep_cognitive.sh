#!/usr/bin/env bash
set -eo pipefail

# ============================================================
# Cognitive traits (remaining 3): memory, verbal_numerical,
# educational_attainment
# Output columns: SNP A1 A2 P BETA SE N INFO FRQ
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p data/processed logs

TRAITS=(
  "memory"
  "verbal_numerical"
  "educational_attainment"
)

FILES=(
  "data/raw/cog/27046643-GCST003498-EFO_0004350.h.tsv.gz"
  "data/raw/cog/27046643-GCST003496-EFO_0004784.h.tsv.gz"
  "data/raw/cog/29844566-GCST006268-EFO_0008393.h.tsv.gz"
)

NS=(
  112067
  36035
  111114
)

for i in "${!TRAITS[@]}"; do
  trait="${TRAITS[$i]}"
  IN="${FILES[$i]}"
  N="${NS[$i]}"
  OUT="data/processed/${trait}_prepared.tsv.gz"

  echo "============================================================"
  echo "[$(date '+%H:%M:%S')] Preparing: $trait"
  echo "  Input : $IN"
  echo "  Output: $OUT"
  echo "  N     : $N"
  echo "============================================================"

  if [[ ! -e "$IN" ]]; then
    echo "ERROR: $IN not found"
    continue
  fi

  gzcat "$IN" \
    | tr -d '\r' \
    | awk -F'\t' -v OFS='\t' -v n="$N" '
        NR==1 {
          for (i=1; i<=NF; i++) {
            if ($i=="hm_rsid")                    idx_rsid = i
            if ($i=="hm_variant_id")              idx_vid  = i
            if ($i=="hm_effect_allele")           idx_a1   = i
            if ($i=="hm_other_allele")            idx_a2   = i
            if ($i=="p_value")                    idx_p    = i
            if ($i=="hm_beta")                    idx_beta = i
            if ($i=="standard_error")             idx_se   = i
            if ($i=="hm_effect_allele_frequency") idx_frq  = i
            if ($i=="hm_code")                    idx_code = i
          }
          print "SNP","A1","A2","P","BETA","SE","N","INFO","FRQ"
          next
        }
        {
          code = $idx_code + 0
          if (code < 1 || code > 13) next

          snp = $idx_rsid
          if (snp == "" || snp == "NA") snp = $idx_vid
          if (snp == "" || snp == "NA") next
          if (snp !~ /^rs[0-9]+$/) next

          a1 = $idx_a1
          a2 = $idx_a2
          if (a1 == "" || a1 == "NA") next
          if (a2 == "" || a2 == "NA") next

          p    = $idx_p
          beta = $idx_beta
          if (p    == "" || p    == "NA") next
          if (beta == "" || beta == "NA") next

          se  = (idx_se  && $idx_se  != "NA") ? $idx_se  : "NA"
          frq = (idx_frq && $idx_frq != "NA") ? $idx_frq : "NA"

          print snp, a1, a2, p, beta, se, n, "NA", frq
        }
      ' \
    | gzip -c > "$OUT"

  size=$(du -h "$OUT" | cut -f1)
  echo "[$(date '+%H:%M:%S')] Done: $OUT ($size)"
  gzcat "$OUT" | awk 'NR<=3' | tr '\t' '|'
  echo
done

echo "============================================================"
echo "[$(date '+%H:%M:%S')] All remaining cognitive traits prepared."
echo "============================================================"
