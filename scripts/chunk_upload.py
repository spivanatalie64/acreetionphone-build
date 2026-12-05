#!/usr/bin/env python3
"""Stream stdin to a GitHub release as split chunks.

Reads stdin in ~1.9 GB blocks; each block is written to a temp file,
uploaded to the given release tag with `gh release upload --clobber`,
then deleted -- so the peak extra disk is ONE chunk, not the whole
archive. Writes <prefix>-CHUNKS.sha256 next to the temp files at the
end (caller uploads it). Usage:

  tar --zstd -cf - . | python3 chunk_upload.py REPO TAG PREFIX

Requires GH_TOKEN in the environment and gh on PATH.
"""
import hashlib
import os
import subprocess
import sys
import tempfile

# Chunk size: release assets cap at 2 GB. Callers on a nearly
# full disk set CHUNK_BYTES smaller (e.g. 512 MB) so the temp
# file for one chunk cannot itself exhaust the disk mid-save
# (run 43's step-end save died exactly that way).
CHUNK = int(os.environ.get("CHUNK_BYTES", "1900000000"))


def main():
    repo, tag, prefix = sys.argv[1], sys.argv[2], sys.argv[3]
    tmpdir = tempfile.mkdtemp(prefix="chunks-")
    hashes = []
    idx = 0
    while True:
        block = sys.stdin.buffer.read(CHUNK)
        if not block:
            break
        name = f"{prefix}.{idx:03d}"
        path = os.path.join(tmpdir, name)
        with open(path, "wb") as f:
            f.write(block)
        digest = hashlib.sha256(block).hexdigest()
        hashes.append(f"{digest}  {name}")
        print(f"[chunk_upload] {name}: {len(block)} bytes sha256={digest}", flush=True)
        subprocess.run(
            ["gh", "release", "upload", tag, path, "--clobber", "-R", repo],
            check=True,
        )
        os.unlink(path)
        idx += 1
    sums = os.path.join(tmpdir, f"{prefix}-CHUNKS.sha256")
    with open(sums, "w") as f:
        f.write("\n".join(hashes) + "\n")
    subprocess.run(
        ["gh", "release", "upload", tag, sums, "--clobber", "-R", repo],
        check=True,
    )
    print(f"[chunk_upload] done: {idx} chunks", flush=True)


if __name__ == "__main__":
    main()
