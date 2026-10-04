#!/usr/bin/env python3
"""
Parse FUMA output and prepare gene lists for WebGestalt ORA.

Usage:
    python3 scripts/17_prep_ora_input.py
"""

import os
import csv

FUMA_GENES  = "results/fuma/genes.txt"
REGIONS_SUM = "results/fuma/fuma_regions_summary.tsv"
OUT_DIR     = "results/ora"

os.makedirs(OUT_DIR, exist_ok=True)


def main():
    if not os.path.exists(FUMA_GENES):
        print("ERROR: {} not found.".format(FUMA_GENES))
        print("Run FUMA SNP2GENE first and place genes.txt in results/fuma/")
        return

    print("Reading {}".format(FUMA_GENES))
    genes = []
    with open(FUMA_GENES, "r") as f:
        reader = csv.DictReader(f, delimiter="\t")
        cols = reader.fieldnames or []
        sym_col = None
        for c in ["symbol", "gene", "gene_symbol"]:
            if c in cols:
                sym_col = c
                break
        if sym_col is None:
            print("No gene symbol column found. Columns: {}".format(cols))
            return
        for row in reader:
            sym = row.get(sym_col, "").strip()
            if sym and sym != "NA":
                genes.append(sym)

    genes = sorted(set(genes))
    print("  Unique genes: {}".format(len(genes)))

    all_path = os.path.join(OUT_DIR, "genes_all.txt")
    with open(all_path, "w") as f:
        for g in genes:
            f.write("{}\n".format(g))
    print("Saved: {}".format(all_path))

    if not os.path.exists(REGIONS_SUM):
        print("No regions summary - skipping per-pair lists.")
        return

    pairs = set()
    with open(REGIONS_SUM, "r") as f:
        reader = csv.DictReader(f, delimiter="\t")
        for row in reader:
            pairs.add((row["trait1"], row["trait2"]))

    for t1, t2 in sorted(pairs):
        out_path = os.path.join(OUT_DIR, "genes_{}_{}.txt".format(t1, t2))
        with open(out_path, "w") as f:
            for g in genes:
                f.write("{}\n".format(g))
        print("  {} x {} -> {}".format(t1, t2, out_path))

    print("\nDone.")


if __name__ == "__main__":
    main()
