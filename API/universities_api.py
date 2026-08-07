#!/usr/bin/env python3
"""Fetch university data by country and filter it by state/province availability."""

from __future__ import annotations

import argparse
import json
import re
import shutil
import textwrap
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

import pandas as pd


API_URL = "http://universities.hipolabs.com/search"
OUTPUT_COLUMNS = ["Name", "Web pages", "Country", "Domains", "State Province"]
MIN_COLUMN_WIDTHS = [10, 14, 10, 12, 14]
PREFERRED_COLUMN_WIDTHS = [24, 36, 18, 30, 20]


def list_to_text(value: Any) -> str:
    """Turn API arrays into a readable value for a Pandas table / CSV."""
    if isinstance(value, list):
        return ", ".join(str(item) for item in value)
    return "" if pd.isna(value) else str(value)


def filename_safe(value: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", value.lower()).strip("_") or "country"


def parse_arguments() -> argparse.Namespace:
    script_dir = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(
        description="Create a university table from the Hipolabs Universities API."
    )
    parser.add_argument(
        "country",
        help='Country search keyword, for example: "United States".',
    )
    parser.add_argument(
        "--state-province",
        choices=("missing", "present", "all"),
        default="missing",
        help=(
            "Filter state-province values: missing (default) selects records without one; "
            "present selects records with one; all disables this filter."
        ),
    )
    parser.add_argument(
        "--output",
        type=Path,
        help="Optional destination CSV path.",
    )
    parser.add_argument(
        "--max-display",
        type=int,
        default=20,
        help="Maximum rows displayed in the terminal (default: 20; use 0 to show all rows).",
    )
    return parser.parse_args()


def fetch_universities(country: str) -> list[dict[str, Any]]:
    # urlencode ensures that search keywords such as "United States" are passed safely.
    request_url = f"{API_URL}?{urlencode({'country': country})}"
    request = Request(request_url, headers={"Accept": "application/json"})
    try:
        with urlopen(request, timeout=30) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except HTTPError as error:
        raise RuntimeError(f"API returned HTTP {error.code}: {error.reason}") from error
    except URLError as error:
        raise RuntimeError(f"Unable to connect to the Universities API: {error.reason}") from error

    if not isinstance(payload, list):
        raise ValueError("Unexpected API response: expected a JSON list.")
    return payload


def create_table(records: list[dict[str, Any]], filter_mode: str) -> pd.DataFrame:
    raw = pd.DataFrame(records)
    source_columns = ["name", "web_pages", "country", "domains", "state-province"]
    raw = raw.reindex(columns=source_columns)

    state_province = raw["state-province"].fillna("").astype(str).str.strip()
    if filter_mode == "missing":
        raw = raw.loc[state_province.eq("")].copy()
    elif filter_mode == "present":
        raw = raw.loc[state_province.ne("")].copy()

    table = raw.rename(
        columns={
            "name": "Name",
            "web_pages": "Web pages",
            "country": "Country",
            "domains": "Domains",
            "state-province": "State Province",
        }
    )
    for column in ("Web pages", "Domains", "State Province"):
        table[column] = table[column].map(list_to_text)

    return table.reindex(columns=OUTPUT_COLUMNS).sort_values("Name", na_position="last")


def get_column_widths() -> list[int]:
    """Fit a readable five-column table into the current terminal when possible."""
    terminal_width = max(76, min(shutil.get_terminal_size(fallback=(120, 24)).columns, 150))
    available_width = terminal_width - 16
    minimum_total = sum(MIN_COLUMN_WIDTHS)
    preferred_total = sum(PREFERRED_COLUMN_WIDTHS)

    if available_width >= preferred_total:
        return PREFERRED_COLUMN_WIDTHS.copy()
    if available_width <= minimum_total:
        return MIN_COLUMN_WIDTHS.copy()

    extra_width = available_width - minimum_total
    preferred_extra = preferred_total - minimum_total
    widths = [
        minimum + round(extra_width * (preferred - minimum) / preferred_extra)
        for minimum, preferred in zip(MIN_COLUMN_WIDTHS, PREFERRED_COLUMN_WIDTHS)
    ]
    while sum(widths) > available_width:
        widest = max(range(len(widths)), key=widths.__getitem__)
        if widths[widest] == MIN_COLUMN_WIDTHS[widest]:
            break
        widths[widest] -= 1
    while sum(widths) < available_width:
        narrowest = min(range(len(widths)), key=widths.__getitem__)
        widths[narrowest] += 1
    return widths


def wrap_cell(value: Any, width: int) -> list[str]:
    text = "" if pd.isna(value) else str(value)
    return textwrap.wrap(
        text,
        width=width,
        break_long_words=True,
        break_on_hyphens=False,
        replace_whitespace=False,
    ) or [""]


def format_console_table(table: pd.DataFrame) -> str:
    """Render a compact, wrapped ASCII table for Windows CMD and PowerShell."""
    widths = get_column_widths()
    border = "+-" + "-+-".join("-" * width for width in widths) + "-+"

    def row_line(cells: list[str]) -> str:
        return "| " + " | ".join(
            cell.ljust(width) for cell, width in zip(cells, widths)
        ) + " |"

    lines = [border, row_line(OUTPUT_COLUMNS), border]
    for values in table.itertuples(index=False, name=None):
        wrapped_cells = [wrap_cell(value, width) for value, width in zip(values, widths)]
        row_height = max(len(cell) for cell in wrapped_cells)
        for line_index in range(row_height):
            lines.append(
                row_line(
                    [
                        cell[line_index] if line_index < len(cell) else ""
                        for cell in wrapped_cells
                    ]
                )
            )
        lines.append(border)
    return "\n".join(lines)


def main() -> None:
    args = parse_arguments()
    if args.max_display < 0:
        raise ValueError("--max-display must be zero or a positive integer.")
    output_path = args.output or (
        Path(__file__).resolve().parent
        / f"universities_{filename_safe(args.country)}_{args.state_province}.csv"
    )

    records = fetch_universities(args.country)
    table = create_table(records, args.state_province)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    table.to_csv(output_path, index=False)

    print(f"Country parameter : {args.country}")
    print(f"State filter      : {args.state_province}")
    print(f"Rows returned     : {len(table)}")
    print(f"Output saved to   : {output_path}")
    if table.empty:
        print("\nNo data matched the selected filter.")
    else:
        display_table = table if args.max_display == 0 else table.head(args.max_display)
        print("\nUniversity table:")
        print(format_console_table(display_table))
        if len(display_table) < len(table):
            print(
                f"Showing {len(display_table)} of {len(table)} rows. "
                "The CSV output contains all rows."
            )


if __name__ == "__main__":
    main()
