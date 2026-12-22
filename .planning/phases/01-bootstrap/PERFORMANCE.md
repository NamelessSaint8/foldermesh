# MVP performance reference protocol

Use release builds and an already-connected peer on the same LAN. Record the switch or Wi-Fi band, measured RTT, desktop CPU, logical cores, memory, SSD model and filesystem, and the OS version and build on each of the four reference devices.

## Fixture

- Generate 500,000 ordinary files numbered `0` through `499999`. Name file `n` as `%02d/%02d/%06d.dat`, using `n // 10000`, `(n // 250) % 40`, and `n` respectively.
- Every twentieth file is 65,536 bytes. For other files the size in bytes is `1024 + n % 7169`. Generate contents in ascending file order with one CPython 3.12 `random.Random(0)` instance and `randbytes(size)` for every file. Preserve the original fixture and copy it before each destructive scenario.
- Run `python tools/generate_fixture.py target/perf-v1` once to create the reference tree. The command reports byte count and a SHA-256 digest over the ordered relative paths and contents. Use the same digest when comparing results across machines.
- Exercise an already-connected peer with bulk backlog while the 64 KiB test file changes. Measure app startup from process launch to interactive Slint with the last indexed summary. Measure save-to-pending and save-to-confirmation from the close of the final local write. Measure provider opens from the system request to the returned content descriptor. Use the MVP targets and retain the trace timestamps for watcher, hash, commit, transport, and peer apply.
- Take 30 samples per latency scenario and use nearest-rank p95. For desktop responsiveness, take 30 paired launches for each of immediately after sign-in and during bulk indexing. Record three 15-minute idle traces per desktop. Use deterministic ordering tests for repeated priority requests and ordinary queue progress. Preserve failed runs and their cause alongside the reports.

The generated fixture contains 500,000 files and 3,822,558,205 bytes. Its ordered digest is `a9e3b97698be2bc002d8419cd590e1aa3d83b79cf76f543d79f344c0d8519155`.

The available Windows test machine is a reference candidate with Windows 11 Pro build 26300, an Intel Core i9-13900K (32 logical processors), 64 GB RAM, and a WD Black SN750 SE NVMe fixture volume formatted as NTFS. Confirm the Windows candidate and assign the reference Mac, iPhone, Android phone, and LAN before closing Milestone 0.
