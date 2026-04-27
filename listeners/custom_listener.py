"""
============================================================================
Custom Robot Framework Listener
============================================================================
Enterprise-level test execution listener that provides:
- Real-time console reporting with pass/fail counts
- Test execution timing
- JSON summary report generation
- Failed test collection for re-run

Usage:
    robot --listener listeners/custom_listener.py tests/
============================================================================
"""

import json
import time
import os
from pathlib import Path
from datetime import datetime

# Module-level state (Robot Listener v3 at module level)
ROBOT_LISTENER_API_VERSION = 3

_start_time = None
_current_test_start = None
_report_dir = None
_results = None
_test_times = []


def _init_state():
    """Initialize or reset the listener state."""
    global _start_time, _report_dir, _results, _test_times
    _start_time = None

    # Write report next to RF output files
    _report_dir = Path(os.environ.get(
        "LISTENER_REPORT_DIR",
        str(Path(__file__).parent.parent / "results")
    ))
    _report_dir.mkdir(parents=True, exist_ok=True)

    _results = {
        "execution_id": datetime.now().strftime("%Y%m%d_%H%M%S"),
        "start_time": None,
        "end_time": None,
        "duration_seconds": 0,
        "environment": os.environ.get("ENV", "dev"),
        "total": 0,
        "passed": 0,
        "failed": 0,
        "skipped": 0,
        "pass_rate": 0.0,
        "suites": {},
        "failed_tests": [],
        "slowest_tests": [],
    }
    _test_times.clear()


# Initialize on import
_init_state()


# ============================================================================
# Suite Events
# ============================================================================

def start_suite(data, result):
    """Called when a test suite starts."""
    global _start_time
    if _start_time is None:
        _start_time = time.time()
        _results["start_time"] = datetime.now().isoformat()

    suite_key = data.name
    _results["suites"][suite_key] = {
        "total": 0,
        "passed": 0,
        "failed": 0,
        "tests": [],
    }


def end_suite(data, result):
    """Called when a test suite ends."""
    pass


# ============================================================================
# Test Events
# ============================================================================

def start_test(data, result):
    """Called when a test case starts."""
    global _current_test_start
    _current_test_start = time.time()


def end_test(data, result):
    """Called when a test case ends."""
    elapsed = time.time() - _current_test_start
    status = result.status

    # Update totals
    _results["total"] += 1
    if status == "PASS":
        _results["passed"] += 1
    elif status == "FAIL":
        _results["failed"] += 1
        _results["failed_tests"].append({
            "name": data.name,
            "suite": data.parent.name if data.parent else "",
            "message": result.message or "",
            "tags": list(data.tags),
        })
    elif status == "SKIP":
        _results["skipped"] += 1

    # Track timing
    test_info = {
        "name": data.name,
        "status": status,
        "duration_seconds": round(elapsed, 3),
    }
    _test_times.append(test_info)

    # Update suite-level stats
    suite_key = data.parent.name if data.parent else "Unknown"
    if suite_key in _results["suites"]:
        suite = _results["suites"][suite_key]
        suite["total"] += 1
        if status == "PASS":
            suite["passed"] += 1
        elif status == "FAIL":
            suite["failed"] += 1
        suite["tests"].append(test_info)


# ============================================================================
# Execution End
# ============================================================================

def close():
    """Called when the entire execution ends."""
    end_time = time.time()
    _results["end_time"] = datetime.now().isoformat()
    _results["duration_seconds"] = round(
        end_time - (_start_time or end_time), 2
    )

    # Calculate pass rate
    if _results["total"] > 0:
        _results["pass_rate"] = round(
            (_results["passed"] / _results["total"]) * 100, 1
        )

    # Find slowest tests (top 5)
    sorted_tests = sorted(
        _test_times, key=lambda x: x["duration_seconds"],
        reverse=True,
    )
    _results["slowest_tests"] = sorted_tests[:5]

    # Write JSON report
    report_file = _report_dir / "execution_summary.json"
    try:
        with open(report_file, "w", encoding="utf-8") as f:
            json.dump(_results, f, indent=2, ensure_ascii=False)
    except Exception as e:
        print(f"  [Listener] Warning: Could not write report: {e}")

    # Write failed tests list for re-run
    if _results["failed_tests"]:
        failed_file = _report_dir / "failed_tests.txt"
        try:
            with open(failed_file, "w", encoding="utf-8") as f:
                for test in _results["failed_tests"]:
                    f.write(f"{test['name']}\n")
        except Exception:
            pass

    # Print summary banner
    total = _results["total"]
    passed = _results["passed"]
    failed = _results["failed"]
    skipped = _results["skipped"]
    rate = _results["pass_rate"]
    duration = _results["duration_seconds"]

    print(f"\n{'=' * 60}")
    print(f"  EXECUTION SUMMARY")
    print(f"{'=' * 60}")
    print(f"  Environment : {_results['environment']}")
    print(f"  Total Tests : {total}")
    print(f"  Passed      : {passed}")
    print(f"  Failed      : {failed}")
    print(f"  Skipped     : {skipped}")
    print(f"  Pass Rate   : {rate}%")
    print(f"  Duration    : {duration}s")
    print(f"  Report      : {report_file}")
    print(f"{'=' * 60}\n")
