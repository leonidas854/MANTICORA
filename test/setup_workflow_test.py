"""Regression checks for the Linux development launcher (no SDK downloads)."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class SetupWorkflowTest(unittest.TestCase):
    def run_setup(self, flutter_body, extra_env=None):
        env = dict(os.environ)
        env.update(extra_env or {})
        # Replace only the external SDK command; execute the real setup script.
        return subprocess.run(
            ["bash", "-c", 'flutter() { ' + flutter_body +
             '; }; export -f flutter; bash setup.sh test'],
            cwd=ROOT, env=env, capture_output=True, text=True, timeout=15,
        )

    def test_failed_tests_propagate_exit_status(self):
        result = self.run_setup('return 23')
        self.assertEqual(result.returncode, 23, result.stdout + result.stderr)
        self.assertNotIn('Listo.', result.stdout)

    def test_successful_tests_return_success(self):
        result = self.run_setup('return 0')
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def test_local_ocr_is_visible_to_flutter_without_changing_shell_config(self):
        with tempfile.TemporaryDirectory(prefix='manticora-ocr-env-') as tmp:
            prefix = Path(tmp) / 'ocr with spaces'
            binary = prefix / 'usr/bin/tesseract'
            binary.parent.mkdir(parents=True)
            (prefix / 'usr/lib').mkdir()
            (prefix / 'usr/share/tessdata').mkdir(parents=True)
            binary.write_text('#!/bin/sh\nprintf "LOCAL_OCR_OK\\n"\n')
            binary.chmod(0o755)
            result = self.run_setup(
                'tesseract --version && '
                '[ "$TESSDATA_PREFIX" = "$MANTICORA_OCR_ROOT/usr/share/tessdata" ] && '
                '[[ ":$LD_LIBRARY_PATH:" == *":$MANTICORA_OCR_ROOT/usr/lib:"* ]]',
                {'MANTICORA_OCR_ROOT': str(prefix)},
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertIn('LOCAL_OCR_OK', result.stdout)


if __name__ == '__main__':
    unittest.main()
