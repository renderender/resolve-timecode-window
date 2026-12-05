"""Regression tests for explicit timecode input and Resolve jump handling."""
import contextlib
import io
import json
import sys
import types
import unittest
from unittest.mock import patch
from bridge import jump_timecode, perform_jump


class JumpTest(unittest.TestCase):
    def test_paste_and_standard_input(self):
        self.assertEqual(jump_timecode(" 01020324\n", 25, False, False), "01:02:03:24")
        self.assertEqual(jump_timecode("01:02:03:49", 50, False, False), "01:02:03:49")

    def test_numeric_shortcuts(self):
        for value, expected in [
            ("01002000", "01:00:20:00"),
            ("1234", "00:12:34:00"),
            ("21300", "00:02:13:00"),

            ("010020", "00:01:00:20"),
            (" 0000\n", "00:00:00:00"),
            ("595924", "00:59:59:24"),
        ]:
            with self.subTest(value=value):
                self.assertEqual(jump_timecode(value, 25, False, False), expected)
        for value in ["1260", "600000", "29900", "1990000", "１２３４"]:
            with self.subTest(value=value), self.assertRaises(ValueError):
                jump_timecode(value, 25, False, False)

    def test_timeline_start_hour(self):
        for value in ["213", "0213", "21300", "021300"]:
            with self.subTest(value=value):
                self.assertEqual(jump_timecode(value, 25, False, False, "01:00:00:00"), "01:02:13:00")
        self.assertEqual(jump_timecode("0213", 25, False, False, "10:30:00:00"), "10:02:13:00")
        self.assertEqual(jump_timecode("03021300", 25, False, False, "01:00:00:00"), "03:02:13:00")
        with self.assertRaises(ValueError):
            jump_timecode("1234567", 25, False, False, "01:00:00:00")
        with self.assertRaises(ValueError):
            jump_timecode("213", 25, False, False, None)

    def test_interlaced_fields(self):
        self.assertEqual(jump_timecode("10:00:03.10", 50, True, False), "10:00:03:20")
        self.assertEqual(jump_timecode("10:00:03:10*", 50, True, False), "10:00:03:21")

    def test_invalid_inputs(self):
        for value in ["01:60:00:00", "24:00:00:00", "01:00:00:25", "01:02:03:--", "xyz"]:
            with self.subTest(value=value), self.assertRaises(ValueError):
                jump_timecode(value, 25, False, False)
        with self.assertRaises(ValueError):
            jump_timecode("01:02:03:01*", 50, False, False)

    def test_drop_frame(self):
        with self.assertRaises(ValueError):
            jump_timecode("00:01:00;00", 29.97, False, True)
        self.assertEqual(jump_timecode("00:10:00:00", 29.97, False, True), "00:10:00;00")

    def test_current_timeline_and_rejection(self):
        calls = []
        timeline = types.SimpleNamespace(
            GetSetting=lambda key: {"timelineFrameRate": "25", "timelineDropFrameTimecode": "0"}.get(key),
            GetStartTimecode=lambda: "01:00:00:00",
            GetStartFrame=lambda: 0, GetEndFrame=lambda: 100,
            GetMarkInOut=lambda: {},
            SetCurrentTimecode=lambda value: calls.append(value) or False,
        )
        project = types.SimpleNamespace(GetCurrentTimeline=lambda: timeline)
        resolve = types.SimpleNamespace(GetProjectManager=lambda: types.SimpleNamespace(GetCurrentProject=lambda: project))
        module = types.SimpleNamespace(scriptapp=lambda name: resolve)
        output = io.StringIO()
        with patch.dict(sys.modules, {"DaVinciResolveScript": module}), contextlib.redirect_stdout(output):
            self.assertEqual(perform_jump("01000001"), 1)
        self.assertEqual(calls, ["01:00:00:01"])
        self.assertFalse(json.loads(output.getvalue())["ok"])


if __name__ == "__main__":
    unittest.main()
