#!/usr/bin/env python3
"""
Compute SE from BETA and P for cognitive trait prepared files.
LDSC requires BETA + SE (or Z) to compute Z-scores.

Formula:
    Z = sign(BETA) * norm.isf(P/2)   # two-sided
    SE = |BETA| / |Z|

Usage:
    python 00d_compute_se.py <input.tsv.gz> <output.tsv.gz>
"""
import sys
import numpy as np
import pandas as pd
from scipy.stats import norm


def process(infile, outfile, chunksize=2_000_000):
    print(f"Reading: {infile}")
    reader = pd.read_csv(
        infile, sep='\t', compression='gzip',
        chunksize=chunksize, dtype=str
    )

    first = True
    total_rows = 0
    fixed_rows = 0

    for i, chunk in enumerate(reader):
        # Convert numeric columns
        beta = pd.to_numeric(chunk['BETA'], errors='coerce')
        p    = pd.to_numeric(chunk['P'],    errors='coerce')

        # Which rows need SE computed?
        se_col = chunk['SE'].astype(str)
        mask = se_col.isin(['NA', 'nan', '', 'None']) & beta.notna() & p.notna()

        # Compute SE only for those rows
        if mask.any():
            p_safe = np.clip(p[mask].values, 1e-300, 1.0)
            z_mag = norm.isf(p_safe / 2.0)                # two-sided
            z_mag = np.maximum(z_mag, 1e-300)
            se_new = np.abs(beta[mask].values) / z_mag
            chunk.loc[mask, 'SE'] = se_new
            fixed_rows += mask.sum()

        total_rows += len(chunk)

        # Write (header once)
        mode = 'w' if first else 'a'
        header = first
        chunk.to_csv(outfile, sep='\t', index=False,
                     compression='gzip', mode=mode, header=header)

        print(f"  chunk {i+1}: {len(chunk)} rows "
              f"(cumulative: {total_rows})", flush=True)
        first = False

    print(f"Done. Total: {total_rows} rows, fixed: {fixed_rows} rows")
    print(f"Output: {outfile}")


if __name__ == '__main__':
    if len(sys.argv) != 3:
        print("Usage: python 00d_compute_se.py <input.tsv.gz> <output.tsv.gz>")
        sys.exit(1)
    process(sys.argv[1], sys.argv[2])
