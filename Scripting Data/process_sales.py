#!/usr/bin/env python3
"""Merge, clean, deduplicate, and aggregate the PARKEE branch transaction CSV files."""

from __future__ import annotations

import argparse
from pathlib import Path

import pandas as pd


REQUIRED_COLUMNS = {
    "transaction_id",
    "branch",
    "date",
    "product_id",
    "quantity",
    "price",
    "customer_id",
}
SOURCE_FILES = ("branch_a.csv", "branch_b.csv", "branch_c.csv")


def parse_arguments() -> argparse.Namespace:
    script_dir = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(
        description="Process transaction files and calculate sales total per branch."
    )
    parser.add_argument(
        "--input-dir",
        type=Path,
        default=script_dir,
        help="Directory containing branch_a.csv, branch_b.csv, and branch_c.csv.",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=script_dir / "total_sales_per_branch.csv",
        help="Path for the generated CSV file.",
    )
    parser.add_argument(
        "--combined-output",
        type=Path,
        default=script_dir / "combined_transactions.csv",
        help="Path for the cleaned CSV that contains all source files after they are combined.",
    )
    return parser.parse_args()


def read_transactions(input_dir: Path) -> pd.DataFrame:
    frames: list[pd.DataFrame] = []

    for filename in SOURCE_FILES:
        file_path = input_dir / filename
        if not file_path.is_file():
            raise FileNotFoundError(f"Input file not found: {file_path}")

        frame = pd.read_csv(file_path)
        frame.columns = frame.columns.str.strip()
        missing_columns = REQUIRED_COLUMNS - set(frame.columns)
        if missing_columns:
            missing = ", ".join(sorted(missing_columns))
            raise ValueError(f"{file_path.name} is missing required columns: {missing}")
        frames.append(frame)

    return pd.concat(frames, ignore_index=True)


def clean_and_aggregate(transactions: pd.DataFrame) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Apply the cleaning rules and return cleaned data plus total sales by branch."""
    cleaned = transactions.dropna(subset=["transaction_id", "date", "customer_id"]).copy()

    cleaned["date"] = pd.to_datetime(cleaned["date"], errors="coerce")
    cleaned = cleaned.dropna(subset=["date"])
    cleaned["quantity"] = pd.to_numeric(cleaned["quantity"], errors="raise")
    cleaned["price"] = pd.to_numeric(cleaned["price"], errors="raise")

    # Sort newest first, then retain one row for each transaction_id.
    cleaned = (
        cleaned.sort_values(["transaction_id", "date"], ascending=[True, False], kind="stable")
        .drop_duplicates(subset="transaction_id", keep="first")
        .copy()
    )
    cleaned["total"] = cleaned["quantity"] * cleaned["price"]

    totals = (
        cleaned.groupby("branch", as_index=False)["total"]
        .sum()
        .sort_values("branch")
        .reset_index(drop=True)
    )
    return cleaned, totals


def main() -> None:
    args = parse_arguments()
    transactions = read_transactions(args.input_dir)
    cleaned, totals = clean_and_aggregate(transactions)

    args.combined_output.parent.mkdir(parents=True, exist_ok=True)
    # Save the combined dataset after all cleaning rules and deduplication.
    # The aggregation-only "total" column is excluded so this remains transaction data.
    cleaned.drop(columns="total").to_csv(args.combined_output, index=False)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    totals.to_csv(args.output, index=False)

    print(f"Rows before cleaning : {len(transactions)}")
    print(f"Rows after cleaning  : {len(cleaned)}")
    print(f"Cleaned combined CSV  : {args.combined_output}")
    print(f"Output saved to      : {args.output}")
    print("\nTotal sales per branch:")
    print(totals.to_string(index=False))


if __name__ == "__main__":
    main()
