#!/usr/bin/env python3
"""Offline build: compile the task dialog with JPEXS and generate its SWF delta."""
import argparse
import json
from pathlib import Path
import subprocess
from patch_client import reconstruct_client
from task_client_fix import HERE, SOURCES, PATCH, make_patch, apply_task_fix


def build(ffdec):
    output = HERE / 'state/task-fix-build'
    output.mkdir(parents=True, exist_ok=True)
    original = reconstruct_client()
    (output / 'original.swf').write_bytes(original)
    subprocess.run(['java', '-Xmx512m', '-XX:ActiveProcessorCount=2', '-jar', str(ffdec.resolve()),
                    '-replace', str(output / 'original.swf'), str(output / 'patched.swf'),
                    *[argument for name, source in SOURCES.items() for argument in (name, str(source))]], check=True, cwd=output)
    patched = (output / 'patched.swf').read_bytes()
    PATCH.write_text(json.dumps(make_patch(original, patched), separators=(',', ':')) + '\n')
    apply_task_fix(original)
    print(f'Built and verified {PATCH} ({PATCH.stat().st_size} bytes)')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--ffdec', type=Path, required=True, help='Path to ffdec.jar (JPEXS 26.6.0)')
    build(parser.parse_args().ffdec)
