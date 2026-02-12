#!/usr/bin/env python3
"""
Run the API Testing via Browser test suite.

Usage:
    python scripts/run_tests.py
    python scripts/run_tests.py --suite 01_http_requests
    python scripts/run_tests.py --include smoke
    python scripts/run_tests.py --help
"""

import argparse
import logging
import subprocess
import sys
from pathlib import Path

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
)
logger = logging.getLogger(__name__)

PROJECT_ROOT = Path(__file__).resolve().parent.parent
TESTS_DIR = PROJECT_ROOT / "tests"
OUTPUT_DIR = PROJECT_ROOT / "output"


def main() -> int:
    parser = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--suite",
        type=str,
        default=None,
        help="Run a specific test suite file (without .robot extension)",
    )
    parser.add_argument(
        "--include",
        type=str,
        default=None,
        help="Include tests with the given tag",
    )
    parser.add_argument(
        "--exclude",
        type=str,
        default=None,
        help="Exclude tests with the given tag",
    )
    parser.add_argument(
        "--loglevel",
        type=str,
        default="INFO",
        choices=["TRACE", "DEBUG", "INFO", "WARN", "ERROR"],
        help="Robot Framework log level (default: INFO)",
    )
    parser.add_argument(
        "--output-dir",
        type=str,
        default=str(OUTPUT_DIR),
        help=f"Output directory for results (default: {OUTPUT_DIR})",
    )
    args = parser.parse_args()

    cmd = [
        sys.executable,
        "-m",
        "robot",
        "--outputdir",
        args.output_dir,
        "--loglevel",
        args.loglevel,
    ]

    if args.include:
        cmd.extend(["--include", args.include])
    if args.exclude:
        cmd.extend(["--exclude", args.exclude])

    if args.suite:
        suite_path = TESTS_DIR / f"{args.suite}.robot"
        if not suite_path.exists():
            logger.error(f"Suite not found: {suite_path}")
            return 1
        cmd.append(str(suite_path))
    else:
        cmd.append(str(TESTS_DIR))

    logger.info(f"Running: {' '.join(cmd)}")
    result = subprocess.run(cmd, cwd=str(PROJECT_ROOT))
    if result.returncode == 0:
        logger.info("All tests passed!")
    else:
        logger.warning(f"Tests finished with return code {result.returncode}")
    logger.info(f"Results available at: {args.output_dir}")
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
