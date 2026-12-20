"""Offline checks for the DICES workflow. No API connection or engine required."""
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

import drafts
import qa


class Checks(unittest.TestCase):
    def test_bad_runs(self):
        for log in ["", "script failed", "4 checks, 1 failures",
                    "ERROR: failed\n4 checks, 0 failures", "FAIL test\n4 checks, 0 failures",
                    "WARNING: leak\n4 checks, 0 failures", "0 checks, 0 failures"]:
            self.assertTrue(qa.evaluate("v19", 0, log)[1])
        self.assertTrue(qa.evaluate("interface", 0, "UI completed; failures: 1")[1])
        self.assertTrue(qa.evaluate("v19", 1, "4 checks, 0 failures")[1])

    def test_good_runs(self):
        for name, result in [("input", "Input checks 4 failures 0"), ("v19", "V19 4 checks, 0 failures"),
                             ("test_runner", "4 passed / 0 failed"), ("v7", "V7 4 passed, 0 failed")]:
            self.assertEqual(qa.evaluate(name, 0, result), (4, []))

    def test_limited_payload_and_cache(self):
        calls = []

        def send(payload):
            calls.append(json.loads(payload))
            return "Gain %d chips"

        with TemporaryDirectory() as path:
            folder = Path(path)
            for status in ("new", "cached"):
                result = drafts.draft_text("en", "Получите %d фишек", folder, send)
                self.assertEqual(result, (status, "Gain %d chips"))
            with self.assertRaises(ValueError):
                drafts.draft_text("copy", "Gain %d chips", folder, send)
            self.assertEqual(len(calls), 1)
            self.assertEqual(calls[0]["model"], "gpt-oss-120b")
            self.assertEqual(calls[0]["messages"][1]["content"], "Получите %d фишек")

    def test_reject(self):
        for text in ["", "x" * 601, "func example():", "C:\\Users\\Private", "a@b.org",
                     "token = abc", "https://example.org", "A\x1bB"]:
            with self.assertRaises(ValueError):
                drafts.validate(text)
        for text in ["Get 2", "Get %s", "Get %d; exit", ""]:
            with self.assertRaises(ValueError):
                drafts.checked("en", "Получите %d", text)

    def test_retry_after(self):
        with TemporaryDirectory() as path:
            def limited(_):
                raise drafts.QuotaError(120)
            folder = Path(path)
            with self.assertRaises(drafts.QuotaError):
                drafts.draft_text("en", "Кубик", folder, limited)
            with self.assertRaisesRegex(ValueError, "provider cooldown"):
                drafts.draft_text("en", "Грань", folder, limited)

    def test_no_fallback(self):
        with TemporaryDirectory() as path:
            def unavailable(_):
                raise OSError()
            with self.assertRaises(OSError):
                drafts.draft_text("en", "Кубик", Path(path), unavailable)
            self.assertEqual(list(Path(path).glob("*.txt")), [])


if __name__ == "__main__":
    unittest.main()
