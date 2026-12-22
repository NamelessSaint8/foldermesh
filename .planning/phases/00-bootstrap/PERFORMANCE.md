# Performance reference protocol

Use release builds and an already-connected peer on the same LAN. Record the switch or Wi-Fi band, measured RTT, desktop CPU, logical cores, memory, SSD model and filesystem, and the OS version and build on each of the four reference devices.

## Fixture

- Generate 500,000 ordinary files numbered `0` through `499999`. Name file `n` as `%02d/%02d/%06d.dat`, using `n // 10000`, `(n // 250) % 40`, and `n` respectively.
- Every twentieth file is 65,536 bytes. For other files the size in bytes is `1024 + n % 7169`. Generate contents in ascending file order with one CPython 3.12 `random.Random(0)` instance and `randbytes(size)` for every file. Preserve the original fixture and copy it before each destructive scenario.
- Exercise an already-connected peer with bulk backlog while the 64 KiB test file changes. Measure app startup from process launch to interactive Slint with the last indexed summary. Measure save-to-pending and save-to-confirmation from the close of the final local write. Measure provider opens from the system request to the returned content descriptor. Use the MVP targets and retain the trace timestamps for watcher, hash, commit, transport, and peer apply.
- Take 30 samples per latency scenario and use nearest-rank p95. For desktop responsiveness, take 30 paired launches for each of immediately after sign-in and during bulk indexing. Record three 15-minute idle traces per desktop. Use deterministic ordering tests for repeated priority requests and ordinary queue progress. Preserve failed runs and their cause alongside the reports.

The physical reference machines, exact OS builds, LAN setup, and fixture manifest remain to be assigned and captured before Milestone 0 closes.
