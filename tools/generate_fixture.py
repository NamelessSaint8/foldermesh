"""Generate the fixed Foldermesh MVP reference fixture using CPython 3.12."""

from hashlib import sha256
from pathlib import Path
from random import Random
import sys


def generate(output):
    output.mkdir(parents=True)
    random = Random(0)
    digest = sha256()
    total_bytes = 0
    for index in range(500_000):
        name = f"{index // 10000:02d}/{index // 250 % 40:02d}/{index:06d}.dat"
        path = output / name
        if index % 250 == 0:
            path.parent.mkdir(parents=True)
        size = 65_536 if index % 20 == 0 else 1024 + index % 7169
        data = random.randbytes(size)
        path.write_bytes(data)
        digest.update(name.encode("ascii") + b"\0" + data)
        total_bytes += size
    print(f"500000 files, {total_bytes} bytes, sha256 {digest.hexdigest()}")


if __name__ == "__main__":
    if sys.version_info[:2] != (3, 12) or len(sys.argv) != 2:
        sys.exit("Usage with Python 3.12: python tools/generate_fixture.py NEW_OUTPUT_DIR")
    generate(Path(sys.argv[1]))
