#!/usr/bin/env bash
set -eo pipefail
export LC_ALL=C

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Trait → prefix mapping
TRAITS=(
  "scz:scz"
  "md:md"
  "reaction_time:rt_neale"
  "memory:memory"
  "verbal_numerical:verbal_numerical"
  "educational_attainment:ea_loh"
)

mkdir -p results/coloc

for entry in "${TRAITS[@]}"; do
  trait="${entry%%:*}"
  prefix="${entry##*:}"
  merged="results/coloc/${trait}_all_clumps.tsv"

  echo "Reparsing: $trait (prefix=${prefix})"

  # Header
  printf "CHR\tF\tSNP\tBP\tP\tTOTAL\tNSIG\tS05\tS01\tS001\tS0001\tSP2\n" > "$merged"

  n_total=0
  for chr in $(seq 1 22); do
    f="results/coloc/${prefix}_chr${chr}.clumped"
    if [[ -f "$f" ]]; then
      # Skip header, normalize whitespace to tabs
      tail -n +2 "$f" | \
        awk '{
          # Remove leading whitespace
          sub(/^[ \t]+/, "")
          # Collapse runs of whitespace into single tab
          gsub(/[ \t]+/, "\t")
          print
        }' >> "$merged"
      rows=$(( $(wc -l < "$f") - 1 ))
      n_total=$(( n_total + rows ))
    fi
  done

  n=$(tail -n +2 "$merged" | wc -l | tr -d ' ')
  echo "  → $n clumps"
done

echo
echo "Summary:"
for trait in scz md reaction_time memory verbal_numerical educational_attainment; do
  n=$(tail -n +2 "results/coloc/${trait}_all_clumps.tsv" 2>/dev/null | wc -l | tr -d ' ')
  printf "  %-25s %s\n" "$trait:" "$n"
done
