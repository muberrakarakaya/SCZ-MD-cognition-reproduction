#!/usr/bin/env python3
"""
Prepare FUMA SNP2GENE input from colocalized regions.

For each colocalized region (PP.H4 > threshold), extract all SNPs
in the region from each trait's prep file. Union them per region and
write a FUMA-compatible input file.

Usage:
    python3 scripts/16_prep_fuma_input.py
"""

import os
import csv
import gzip

COLOC_SUMMARY   = "results/coloc/coloc_summary.tsv"
OUT_DIR         = "results/fuma"
BIM_DIR         = "data/ref/1000G_EUR"
PP_H4_THRESHOLD = 0.8

TRAIT_FILES = {
    "scz":                    "data/processed/scz_prepared.tsv.gz",
    "md":                     "data/processed/md_prepared.tsv.gz",
    "reaction_time":          "data/processed/reaction_time_neale.tsv.gz",
    "memory":                 "data/processed/memory_fixed.tsv.gz",
    "verbal_numerical":       "data/processed/verbal_numerical_fixed.tsv.gz",
    "educational_attainment": "data/processed/educational_attainment_loh2018.tsv.gz",
}

os.makedirs(OUT_DIR, exist_ok=True)


def load_bim_lookup():
    lookup = {}
    for c in range(1, 23):
        path = os.path.join(BIM_DIR, "{}.bim".format(c))
        if not os.path.exists(path):
            continue
        with open(path, "r") as f:
            for line in f:
                parts = line.rstrip("\n").split("\t")
                if len(parts) < 4:
                    continue
                lookup[parts[1]] = (int(parts[0]), int(parts[3]))
    return lookup


def load_coloc_regions():
    regions = []
    with open(COLOC_SUMMARY, "r") as f:
        reader = csv.DictReader(f, delimiter="\t")
        for row in reader:
            try:
                pp4 = float(row["PP.H4"])
            except (KeyError, ValueError):
                continue
            if pp4 > PP_H4_THRESHOLD:
                regions.append({
                    "t1":    row["trait1"],
                    "t2":    row["trait2"],
                    "chr":   int(row["chr"]),
                    "start": int(row["start"]),
                    "end":   int(row["end"]),
                    "pp4":   pp4,
                })
    return regions


def extract_region(trait, chrom, start, end, bim):
    path = TRAIT_FILES.get(trait)
    if not path or not os.path.exists(path):
        return {}
    result = {}
    with gzip.open(path, "rt") as f:
        header = f.readline().rstrip("\n").split("\t")
        if "SNP" not in header or "P" not in header:
            return {}
        idx_snp = header.index("SNP")
        idx_p   = header.index("P")
        for line in f:
            parts = line.rstrip("\n").split("\t")
            if len(parts) <= max(idx_snp, idx_p):
                continue
            snp = parts[idx_snp]
            p   = parts[idx_p]
            if not snp or not p or p == "NA":
                continue
            if snp not in bim:
                continue
            c, bp = bim[snp]
            if c != chrom or bp < start or bp > end:
                continue
            try:
                pval = float(p)
            except ValueError:
                continue
            if snp not in result or pval < result[snp]:
                result[snp] = pval
    return result


def main():
    print("Loading BIM lookup...")
    bim = load_bim_lookup()
    print("  SNPs in BIM: {}".format(len(bim)))

    print("Loading colocalized regions (PP.H4 > {})...".format(PP_H4_THRESHOLD))
    regions = load_coloc_regions()
    print("  Regions: {}".format(len(regions)))

    summary_path = os.path.join(OUT_DIR, "fuma_regions_summary.tsv")
    with open(summary_path, "w") as f:
        f.write("trait1\ttrait2\tchr\tstart\tend\tPP.H4\tn_snps\toutput_file\n")
        for i, r in enumerate(regions, 1):
            t1, t2 = r["t1"], r["t2"]
            chr_, start, end, pp4 = r["chr"], r["start"], r["end"], r["pp4"]
            print("[{}/{}] {} x {} chr{}:{}-{} (PP.H4={:.4f})".format(
                i, len(regions), t1, t2, chr_, start, end, pp4))
            s1 = extract_region(t1, chr_, start, end, bim)
            s2 = extract_region(t2, chr_, start, end, bim)
            combined = dict(s1)
            for s, p in s2.items():
                if s not in combined or p < combined[s]:
                    combined[s] = p
            if not combined:
                f.write("{}\t{}\t{}\t{}\t{}\t{:.4f}\t0\t-\n".format(
                    t1, t2, chr_, start, end, pp4))
                continue
            out_name = "fuma_input_{}_{}_chr{}_{}_{}.txt".format(t1, t2, chr_, start, end)
            out_path = os.path.join(OUT_DIR, out_name)
            with open(out_path, "w") as out:
                out.write("SNP\tP\n")
                for snp, p in sorted(combined.items(), key=lambda x: x[1]):
                    out.write("{}\t{:.6e}\n".format(snp, p))
            print("  {} SNPs -> {}".format(len(combined), out_name))
            f.write("{}\t{}\t{}\t{}\t{}\t{:.4f}\t{}\t{}\n".format(
                t1, t2, chr_, start, end, pp4, len(combined), out_name))
    print("\nSaved: {}".format(summary_path))


if __name__ == "__main__":
    main()
