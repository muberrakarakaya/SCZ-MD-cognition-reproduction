#!/usr/bin/env bash
# NO set -e, NO pipefail
export LC_ALL=C
cd ~/Desktop/scz-md-cognition-repro

PAIR="$1"
t1="${PAIR%%:*}"
t2="${PAIR##*:}"

echo "════════════════════════════════════════"
echo "Pair: $t1 × $t2"
echo "════════════════════════════════════════"

f1="results/coloc/${t1}_all_clumps.tsv"
f2="results/coloc/${t2}_all_clumps.tsv"

if [[ ! -f "$f1" ]]; then echo "MISSING: $f1"; exit 1; fi
if [[ ! -f "$f2" ]]; then echo "MISSING: $f2"; exit 1; fi

# Leads
awk -F'\t' 'NR>1 {print $1, $4, $3, $5}' "$f1" | sort -k1,1n -k2,2n > /tmp/${t1}_leads.txt
awk -F'\t' 'NR>1 {print $1, $4, $3, $5}' "$f2" | sort -k1,1n -k2,2n > /tmp/${t2}_leads.txt

n1=$(wc -l < /tmp/${t1}_leads.txt)
n2=$(wc -l < /tmp/${t2}_leads.txt)
echo "  $t1: $n1 leads, $t2: $n2 leads"

if [[ "$n1" -eq 0 ]]; then echo "No leads for $t1"; exit 0; fi
if [[ "$n2" -eq 0 ]]; then echo "No leads for $t2"; exit 0; fi

# Windows
awk -v OFS='\t' -v w=500000 '{print $1, $2-w, $2+w, $3, $4}' /tmp/${t1}_leads.txt > /tmp/${t1}_win.txt
awk -v OFS='\t' -v w=500000 '{print $1, $2-w, $2+w, $3, $4}' /tmp/${t2}_leads.txt > /tmp/${t2}_win.txt

# Candidates
out="results/coloc/candidates_${t1}_${t2}.tsv"
printf "CHR\tSTART\tEND\t%s_lead\t%s_lead\n" "$t1" "$t2" > "$out"

awk -v OFS='\t' '
  NR==FNR {c1[NR]=$1; s1[NR]=$2; e1[NR]=$3; snp1[NR]=$4; n1=NR; next}
  {
    for (i=1; i<=n1; i++) {
      if (c1[i]==$1 && s1[i] <= $3 && e1[i] >= $2) {
        start = (s1[i] > $2) ? s1[i] : $2
        end   = (e1[i] < $3) ? $3 : e1[i]
        print $1, start, end, snp1[i], $4
      }
    }
  }
' /tmp/${t1}_win.txt /tmp/${t2}_win.txt >> "$out"

n_cand=$(tail -n +2 "$out" | wc -l | tr -d ' ')
echo "  Candidates: $n_cand"

if [[ "$n_cand" -eq 0 ]]; then echo "No candidates"; exit 0; fi

i=0
while IFS=$'\t' read -r chr start end snp1 snp2; do
  i=$((i+1))
  printf "\r  [%d/%d] chr%s:%s-%s      " "$i" "$n_cand" "$chr" "$start" "$end"
  Rscript scripts/06_coloc.R "$t1" "$t2" "$chr" "$start" "$end" \
    > "logs/coloc_${t1}_${t2}_chr${chr}_${start}.log" 2>&1 || true
done < <(tail -n +2 "$out")
echo
echo "  DONE"
