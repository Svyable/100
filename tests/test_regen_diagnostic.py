"""Exercise regeneration diagnostics on real isolated Git repositories."""
import pathlib
import subprocess
import tempfile
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parents[1] / "scripts" / "regen_diagnostic.sh"


class RegenDiagnosticTests(unittest.TestCase):
    def test_clean_drift_error_and_partial(self):
        cases = {
            "clean": "pass",
            "drift": (
                "from pathlib import Path\n"
                "Path('docs/old').write_text('new\\n'); "
                "Path('docs/remove').unlink(); "
                "Path('docs/new').write_bytes(b'\\0new')"
            ),
            "error": "raise SystemExit(7)",
            "partial": (
                "from pathlib import Path\n"
                "Path('docs/old').write_text('partial\\n'); raise SystemExit(9)"
            ),
        }
        for mode, code in cases.items():
            with self.subTest(mode=mode), tempfile.TemporaryDirectory() as root, tempfile.TemporaryDirectory() as out:
                p = pathlib.Path(root)
                (p / "scripts").mkdir()
                (p / "docs").mkdir()
                (p / "docs/old").write_text("old\n")
                (p / "docs/remove").write_text("gone\n")
                (p / "scripts/regen.py").write_text(code)

                def git(*args):
                    return subprocess.check_output(["git", *args], cwd=root)

                git("init", "-q")
                git("add", ".")
                git("-c", "user.name=test", "-c", "user.email=test@example.com",
                    "commit", "-qm", "base")
                before = (p / ".git/index").read_bytes()
                result = subprocess.run(["bash", str(SCRIPT), out], cwd=root,
                                        capture_output=True)
                self.assertEqual(result.returncode, 0 if mode == "clean" else 1,
                                 result.stderr.decode())
                self.assertEqual((p / ".git/index").read_bytes(), before)
                o = pathlib.Path(out)
                self.assertEqual((o / "checkout-sha.txt").read_text().strip(),
                                 git("rev-parse", "HEAD").decode().strip())
                self.assertEqual(int((o / "regen-exit-code.txt").read_text()),
                                 {"clean": 0, "drift": 0, "error": 7, "partial": 9}[mode])
                patch = (o / "regeneration.patch").read_bytes()
                paths = (o / "changed-paths.txt").read_text()
                self.assertEqual(bool(patch), mode in ("drift", "partial"))
                if mode == "drift":
                    for path in ("docs/new", "docs/remove", "docs/old"):
                        self.assertIn(path, paths)
                    self.assertIn(b"GIT binary patch", patch)
                    git("reset", "--hard", "HEAD")
                    git("clean", "-fd")
                    git("apply", "--check", str(o / "regeneration.patch"))
                    git("apply", str(o / "regeneration.patch"))
                    self.assertEqual((p / "docs/new").read_bytes(), b"\0new")
                    self.assertFalse((p / "docs/remove").exists())
                    self.assertEqual((p / "docs/old").read_text(), "new\n")


if __name__ == "__main__":
    unittest.main()
