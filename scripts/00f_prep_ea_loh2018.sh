#!/usr/bin/env bash
set -eo pipefail
export LC_ALL=C

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p data/processed logs

IN="data/raw/ea_loh2018/ea_gcst90029013.vcf.gz"
OUT="data/processed/educational_attainment_loh2018.tsv.gz"
N=461457   # Loh 2018 EA N (paper'dan)

echo "[$(date '+%H:%M:%S')] Parsing Loh 2018 VCF..."

gzcat "$IN" | grep -v '^##' | awk -F'\t' -v OFS='\t' -v n="$N" '
  NR==1 {
    print "SNP","A1","A2","P","BETA","SE","N","INFO","FRQ"
    next
  }
  {
    snp = $3      # ID
    a2  = $4      # REF (non-effect)
    a1  = $5      # ALT (effect)
    if (snp == "." || snp == "") next

    # INFO column: parse AF
    af = "0.5"
    n_info = split($8, info_arr, ";")
    for (i = 1; i <= n_info; i++) {
      if (info_arr[i] ~ /^AF=/) {
        af = info_arr[i]
        sub(/^AF=/, "", af)
      }
    }

    # Sample column ($10): split by ":" → ES:SE:LP:AF:ID
    n_fmt = split($10, fmt_arr, ":")
    es = fmt_arr[1]
    se = fmt_arr[2]
    lp = fmt_arr[3]

    # LP = -log10(P) → P = 10^(-LP)
    p = exp(-lp * log(10))

    if (es == "" || se == "" || lp == "") next

    print snp, a1, a2, p, es, se, n, "1", af
  }
' | gzip -c > "$OUT"

echo "[$(date '+%H:%M:%S')] Done: $OUT"
ls -lh "$OUT"
gzcat "$OUT" | awk 'NR<=4' | tr '\t' '|'
gzcat "$OUT" | wc -l
