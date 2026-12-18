from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

from summarize_junit import summarize_reports


class TestSummarizeReports(unittest.TestCase):
    def test_combines_reports_from_two_jobs(self):
        summary = summarize_reports(sorted(Path("reports").glob("*.xml")))
        self.assertEqual(summary.total, 4)
        self.assertEqual(summary.skipped, 1)
        self.assertEqual(summary.failed, [])

    def test_failed_test_and_setup_error_block_the_release(self):
        with TemporaryDirectory() as directory:
            report = Path(directory) / "failed.xml"
            report.write_text(
                '<testsuite><testcase classname="checkout" name="refund"><failure/></testcase>'
                '<testcase name="start_database"><error/></testcase></testsuite>'
            )
            result = subprocess.run(
                [sys.executable, "summarize_junit.py", str(report)], capture_output=True, text=True
            )
        self.assertEqual(result.returncode, 1)
        self.assertIn("FAILED checkout.refund", result.stdout)
        self.assertIn("FAILED start_database", result.stdout)

    def test_empty_report_is_rejected(self):
        with TemporaryDirectory() as directory:
            report = Path(directory) / "empty.xml"
            report.write_text("<testsuite/>")
            with self.assertRaisesRegex(ValueError, "No test cases"):
                summarize_reports([report])
