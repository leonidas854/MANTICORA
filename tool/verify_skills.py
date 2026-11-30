#!/usr/bin/env python3
"""Verify the repository's complete, pinned skill snapshots without network access."""
import hashlib
import json
from pathlib import Path
import sys

root = Path(__file__).resolve().parent.parent
manifest = json.loads((root / 'docs/skills-lock.json').read_text())
errors = []
count = 0
for skill in manifest['skills']:
    directory = root / skill['directory']
    expected = skill['files_sha256']
    actual = {p.relative_to(directory).as_posix() for p in directory.rglob('*')
              if p.is_file() and '__pycache__' not in p.parts and p.suffix != '.pyc'}
    for missing in set(expected) - actual:
        errors.append(f"Missing: {skill['name']}/{missing}")
    for extra in actual - set(expected):
        errors.append(f"Untracked: {skill['name']}/{extra}")
    for name in actual & set(expected):
        count += 1
        if hashlib.sha256((directory / name).read_bytes()).hexdigest() != expected[name]:
            errors.append(f"Changed: {skill['name']}/{name}")
if errors:
    print('\n'.join(errors), file=sys.stderr)
    sys.exit(1)
print(f"Verified {len(manifest['skills'])} skills, {count} files.")
