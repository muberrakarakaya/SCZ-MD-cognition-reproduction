#!/usr/bin/env bash
# NO set -e
export LC_ALL=C
cd ~/Desktop/scz-md-cognition-repro

out="results/coloc/coloc_summary.tsv"
printf "trait1\ttrait2\tchr\tstart\tend\tnsnp\tPP.H0\tPP.H1\tPP.H2\tPP.H3\tPP.H4\n" > "$out"

for f in results/coloc/output/*.tsv; do
  [[ -f "$f" ]] || continue
  base=$(basename "$f" .tsv)

  # Parse filename: t1_t2_chrN_start_end
  chr=$(echo "$base"   | grep -oE '_chr[0-9]+_' | grep -oE '[0-9]+')
  start=$(echo "$base" | sed -E 's/.*_chr[0-9]+_([0-9]+)_[0-9]+$/\1/')
  end=$(echo "$base"   | sed -E 's/.*_([0-9]+)$/\1/')

  # Trait1/trait2 — bilinen trait isimlerinden birini başta ara
  for t in scz md reaction_time memory verbal_numerical educational_attainment; do
    if [[ "$base" == ${t}_* ]]; then
      t1="$t"
      rest="${base#${t}_}"
      for t2c in reaction_time memory verbal_numerical educational_attainment scz md; do
        if [[ "$rest" == ${t2c}_chr* ]]; then
          t2="$t2c"
          break
        fi
      done
      break
    fi
  done

  h4=$(grep "PP.H4.abf" "$f" | awk '{print $2}')
  nsnps=$(grep "nsnps" "$f" | head -1 | awk '{print $2}')
  h0=$(grep "PP.H0.abf" "$f" | awk '{print $2}')
  h1=$(grep "PP.H1.abf" "$f" | awk '{print $2}')
  h2=$(grep "PP.H2.abf" "$f" | awk '{print $2}')
  h3=$(grep "PP.H3.abf" "$f" | awk '{print $2}')

  printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" \
    "$t1" "$t2" "$chr" "$start" "$end" "$nsnps" "$h0" "$h1" "$h2" "$h3" "$h4" >> "$out"
done

echo "Summary: $out"
echo "Total results: $(tail -n +2 $out | wc -l)"
