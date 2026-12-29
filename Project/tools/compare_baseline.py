"""Compare a complete Slurm run with the original transport tables."""
import csv
from decimal import Decimal
from pathlib import Path
import sys

if len(sys.argv) != 2:
    sys.exit("Usage: python3 compare_baseline.py RUN_DATA_DIR")

baseline = Path(__file__).resolve().parents[1] / "data"
results = Path(sys.argv[1]).resolve()
if results == baseline:
    sys.exit("Expected a separate run directory, not the baseline")


def read_table(path):
    with path.open() as stream:
        header = next(stream).split()
        rows = [list(map(Decimal, line.split())) for line in stream]
    if not rows or any(len(row) != len(header) - 1 or not all(map(Decimal.is_finite, row)) for row in rows):
        sys.exit(f"{path}: empty, malformed or non-finite table")
    return header[1:], rows


writer = csv.writer(sys.stdout, lineterminator="\n")
writer.writerow(["file", "column", "rows", "different", "max_abs_error", "axis_at_max", "outside_tolerance"])
failed = False
for case in ("pristine", "gap1.0"):
    for quantity in ("kubo", "negf_cond", "negf_trans", "negf_iv"):
        name = f"{case}_{quantity}.dat"
        header, ref = read_table(baseline / name)
        actual_header, actual = read_table(results / name)
        if header != actual_header or len(ref) != len(actual):
            sys.exit(f"{name}: header or row count mismatch")
        for i, column in enumerate(header):
            # Axes and zero values must match. Allow one unit in the last
            # printed digit of each nonzero baseline measurement.
            errors = [abs(a[i] - b[i]) for a, b in zip(ref, actual)]
            worst = max(range(len(ref)), key=errors.__getitem__)
            outside = sum(error > (Decimal(1).scaleb(row[i].as_tuple().exponent) if i and row[i] else 0)
                          for error, row in zip(errors, ref))
            failed |= outside > 0
            writer.writerow([name, column, len(ref), len(ref) - errors.count(0),
                             errors[worst], ref[worst][0] if errors[worst] else "", outside])
if failed:
    sys.exit("Differences exceed tolerance; see outside_tolerance")
