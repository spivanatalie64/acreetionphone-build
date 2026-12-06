#!/usr/bin/env python3
"""Stream-restore a chunked release cache without holding all chunks.

Why this exists: the tree cache is ~27 GB of chunks that extract to
~85 GB. The old restore downloaded EVERY chunk first, then extracted
-- needing chunks (27 GB) + tree (85 GB) + the 16 GB swapfile on the
runner's single 150 GB disk at once. That overflows: build runs
15/18/19/20 all died inside the restore step with the runner agent
wedged (step stuck in_progress, no log blob -- the disk-full
signature). v2/v3 caches restored 6/6 when the tree was smaller and
no swapfile existed yet.

This script downloads ONE chunk, verifies its SHA-256 against the
release's <prefix>-CHUNKS.sha256, feeds it into the zstd|tar stream,
deletes it, and moves on. Peak extra disk: one ~1.9 GB chunk.
Integrity is per-chunk verified BEFORE the bytes enter the stream --
the same guarantee the old sha256sum -c over all chunks gave.

Usage: stream_restore.py TAG PREFIX DESTDIR [REPO]
Requires GH_TOKEN in the environment and gh on PATH.
"""
import hashlib
import os
import subprocess
import sys
import tempfile

DEFAULT_REPO = "spivanatalie64/acreetionphone-build"


def run(cmd):
    subprocess.run(cmd, check=True)


def download(tag, repo, name, work):
    # Retry transient gh/network failures (run 51 died at chunk
    # 14/15 with gh's "release not found" on a healthy release).
    import time
    for attempt in range(1, 5):
        try:
            run(["gh", "release", "download", tag, "-R", repo,
                 "-p", name, "-D", work])
            return
        except subprocess.CalledProcessError:
            if attempt == 4:
                raise
            print(f"[stream_restore] download of {name} failed "
                  f"(attempt {attempt}); retrying", flush=True)
            time.sleep(10 * attempt)


def main():
    tag, prefix, dest = sys.argv[1], sys.argv[2], sys.argv[3]
    repo = sys.argv[4] if len(sys.argv) > 4 else DEFAULT_REPO
    os.makedirs(dest, exist_ok=True)
    work = tempfile.mkdtemp(prefix="restore-")
    sums_name = f"{prefix}-CHUNKS.sha256"
    download(tag, repo, sums_name, work)
    entries = []
    with open(os.path.join(work, sums_name)) as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            digest, name = line.split(None, 1)
            entries.append((digest.lstrip("*"), name.lstrip("*").strip()))
    entries.sort(key=lambda e: e[1])
    print(f"[stream_restore] {len(entries)} chunks: {prefix} -> {dest}",
          flush=True)
    zstd = subprocess.Popen(["zstd", "-d", "-q", "-c"],
                            stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    tar = subprocess.Popen(["tar", "-xf", "-", "-C", dest],
                           stdin=zstd.stdout)
    zstd.stdout.close()
    try:
        for i, (digest, name) in enumerate(entries):
            path = os.path.join(work, name)
            download(tag, repo, name, work)
            h = hashlib.sha256()
            with open(path, "rb") as f:
                for block in iter(lambda: f.read(8 << 20), b""):
                    h.update(block)
            if h.hexdigest() != digest:
                raise SystemExit(
                    f"[stream_restore] SHA-256 MISMATCH for {name}")
            with open(path, "rb") as f:
                for block in iter(lambda: f.read(8 << 20), b""):
                    zstd.stdin.write(block)
            os.unlink(path)
            print(f"[stream_restore] fed {name} ({i + 1}/{len(entries)})",
                  flush=True)
        zstd.stdin.close()
    except BaseException:
        zstd.kill()
        tar.kill()
        raise
    rc_z = zstd.wait()
    rc_t = tar.wait()
    print(f"[stream_restore] zstd rc={rc_z} tar rc={rc_t}", flush=True)
    if rc_z or rc_t:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
