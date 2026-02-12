#!/usr/bin/env python3
"""
Set up the testing environment by installing dependencies and initializing
the Browser library (Playwright browsers).

Usage:
    python scripts/setup_environment.py
    python scripts/setup_environment.py --skip-browser-install
    python scripts/setup_environment.py --help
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
REQUIREMENTS = PROJECT_ROOT / "requirements.txt"


def run_command(cmd: list[str], description: str) -> bool:
    """Run a shell command and return True if successful."""
    logger.info(f"{description}...")
    logger.info(f"  Command: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        logger.error(f"  Failed: {result.stderr.strip()}")
        return False
    if result.stdout.strip():
        for line in result.stdout.strip().split("\n")[-5:]:
            logger.info(f"  {line}")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--skip-browser-install",
        action="store_true",
        help="Skip installing Playwright browser binaries",
    )
    args = parser.parse_args()

    logger.info("Setting up API Testing via Browser environment")

    # Step 1: Install Python dependencies
    if not run_command(
        [sys.executable, "-m", "pip", "install", "-r", str(REQUIREMENTS)],
        "Installing Python dependencies",
    ):
        return 1

    # Step 2: Initialize Browser library (node modules + browsers)
    if not args.skip_browser_install:
        if not run_command(
            [sys.executable, "-m", "Browser.entry", "init"],
            "Initializing Browser library (installing Node.js modules and Playwright browsers)",
        ):
            logger.warning(
                "Browser init failed. You may need to run 'rfbrowser init' manually."
            )
            return 1
    else:
        logger.info("Skipping browser binary installation (--skip-browser-install)")

    logger.info("Environment setup complete!")
    logger.info("Run tests with: python scripts/run_tests.py")
    return 0


if __name__ == "__main__":
    sys.exit(main())
