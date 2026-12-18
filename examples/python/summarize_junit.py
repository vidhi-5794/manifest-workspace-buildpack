import argparse
from dataclasses import dataclass, field
from pathlib import Path
import sys
from xml.etree import ElementTree


@dataclass
class TestSummary:
    total: int = 0
    skipped: int = 0
    failed: list[str] = field(default_factory=list)


def summarize_reports(paths: list[Path]) -> TestSummary:
    summary = TestSummary()
    for path in paths:
        root = ElementTree.parse(path).getroot()
        if root.tag not in {"testsuite", "testsuites"}:
            raise ValueError(f"{path} is not a JUnit report")
        for case in root.iter("testcase"):
            summary.total += 1
            if case.find("failure") is not None or case.find("error") is not None:
                name = case.get("name", "(unnamed test)")
                suite = case.get("classname")
                summary.failed.append(f"{suite}.{name}" if suite else name)
            elif case.find("skipped") is not None:
                summary.skipped += 1
    if summary.total == 0:
        raise ValueError("No test cases found in the reports")
    return summary


def main() -> int:
    parser = argparse.ArgumentParser(description="Summarize JUnit XML reports from CI jobs.")
    parser.add_argument("reports", nargs="+", type=Path)
    args = parser.parse_args()

    try:
        summary = summarize_reports(args.reports)
    except (OSError, ElementTree.ParseError, ValueError) as error:
        parser.exit(2, f"{error}\n")

    failed = len(summary.failed)
    passed = summary.total - summary.skipped - failed
    print(f"{summary.total} tests: {passed} passed, {failed} failed, {summary.skipped} skipped")
    for name in summary.failed:
        print(f"FAILED {name}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
