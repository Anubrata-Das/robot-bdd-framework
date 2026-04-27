"""
============================================================================
Test Runner Script
============================================================================
Enterprise test runner with environment selection, tag filtering,
parallel execution support, and automatic report generation.

Usage:
    python utils/run_tests.py                         # Run all tests (dev)
    python utils/run_tests.py --env staging           # Run against staging
    python utils/run_tests.py --tags smoke,get        # Run tagged tests
    python utils/run_tests.py --suite bdd             # Run BDD tests only
    python utils/run_tests.py --env prod --tags smoke  # Prod smoke tests
    python utils/run_tests.py --dryrun                # Syntax check only
============================================================================
"""

import argparse
import subprocess
import sys
import os
from pathlib import Path
from datetime import datetime


def get_project_root() -> Path:
    """Get the project root directory."""
    return Path(__file__).parent.parent


def build_robot_command(args) -> list:
    """Build the robot command from parsed arguments."""
    project_root = get_project_root()
    cmd = ["robot"]

    # Environment variable
    env = args.env or os.environ.get("ENV", "dev")
    cmd.extend(["--variable", f"ENV:{env}"])

    # Output directory
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    output_dir = project_root / "results" / env / timestamp
    cmd.extend(["--outputdir", str(output_dir)])

    # Listener
    listener_path = project_root / "listeners" / "custom_listener.py"
    if listener_path.exists():
        cmd.extend(["--listener", f"{listener_path}:report_dir={output_dir}"])

    # Tags
    if args.tags:
        for tag in args.tags.split(","):
            cmd.extend(["--include", tag.strip()])

    if args.exclude:
        for tag in args.exclude.split(","):
            cmd.extend(["--exclude", tag.strip()])

    # Log level
    log_level = args.loglevel or "INFO"
    cmd.extend(["--loglevel", log_level])

    # Dry run
    if args.dryrun:
        cmd.append("--dryrun")

    # Test suite selection
    if args.suite:
        suite_map = {
            "bdd": project_root / "tests" / "bdd",
            "get": project_root / "tests" / "01_basic_get_tests.robot",
            "post": project_root / "tests" / "02_post_tests.robot",
            "crud": project_root / "tests" / "03_put_patch_delete_tests.robot",
            "auth": project_root / "tests" / "04_authentication_tests.robot",
            "datadriven": project_root / "tests" / "05_data_driven_tests.robot",
            "advanced": project_root / "tests" / "06_advanced_tests.robot",
            "all": project_root / "tests",
        }
        test_path = suite_map.get(args.suite.lower(), project_root / "tests")
        cmd.append(str(test_path))
    else:
        cmd.append(str(project_root / "tests"))

    return cmd


def main():
    parser = argparse.ArgumentParser(
        description="Enterprise Robot Framework Test Runner",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python utils/run_tests.py                          Run all tests (dev env)
  python utils/run_tests.py --env staging             Run against staging
  python utils/run_tests.py --tags smoke              Run only smoke tests
  python utils/run_tests.py --suite bdd               Run BDD tests only
  python utils/run_tests.py --env prod --tags smoke   Prod smoke tests
  python utils/run_tests.py --dryrun                  Syntax validation
  python utils/run_tests.py --tags smoke --exclude performance
        """,
    )

    parser.add_argument(
        "--env", "-e",
        choices=["dev", "staging", "prod", "local"],
        default=None,
        help="Target environment (default: dev)",
    )
    parser.add_argument(
        "--tags", "-t",
        default=None,
        help="Comma-separated tags to include (e.g., smoke,get)",
    )
    parser.add_argument(
        "--exclude", "-x",
        default=None,
        help="Comma-separated tags to exclude (e.g., performance,slow)",
    )
    parser.add_argument(
        "--suite", "-s",
        default=None,
        help="Suite to run: bdd, get, post, crud, auth, datadriven, advanced, all",
    )
    parser.add_argument(
        "--loglevel", "-l",
        choices=["TRACE", "DEBUG", "INFO", "WARN", "ERROR"],
        default=None,
        help="Log level (default: INFO)",
    )
    parser.add_argument(
        "--dryrun", "-d",
        action="store_true",
        help="Dry run — validate syntax without executing",
    )

    args = parser.parse_args()

    # Build and display command
    cmd = build_robot_command(args)
    env = args.env or os.environ.get("ENV", "dev")

    print(f"\n{'=' * 60}")
    print(f"  ROBOT FRAMEWORK TEST RUNNER")
    print(f"{'=' * 60}")
    print(f"  Environment : {env}")
    print(f"  Tags        : {args.tags or 'all'}")
    print(f"  Exclude     : {args.exclude or 'none'}")
    print(f"  Suite       : {args.suite or 'all'}")
    print(f"  Dry Run     : {args.dryrun}")
    print(f"  Command     : {' '.join(cmd)}")
    print(f"{'=' * 60}\n")

    # Execute
    result = subprocess.run(cmd, cwd=str(get_project_root()))
    sys.exit(result.returncode)


if __name__ == "__main__":
    main()
