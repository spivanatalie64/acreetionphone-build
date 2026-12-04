# acreetionphone-build

Build-only CI repo for **AcreetionPhone**, Natalie's Android OS
(a LineageOS-based GSI). This repo contains NO suite source code --
only GitHub Actions workflows, the product overlay snapshot, and
scripts. It exists because the GSI base image is built from LineageOS
source on free GitHub-hosted runners, and public repos get the runner
size and minutes that a source build needs.

## What it does

Per Natalie's binding correction (2026-12-03): the base is **our own
source build** of the LineageOS GSI target -- not any third-party
prebuilt GSI. LineageOS 22.2 (the tree this project standardized on;
the GSI does not need device trees).

- `sync-tree.yml` -- shallow, current-branch-only `repo sync` of
  LineageOS 22.2 on a disk-reclaimed runner; the synced tree is
  tarred (without `.repo`) into split chunks and stored as assets on
  the rolling `tree-cache` release, so the expensive sync runs once.
- `build-gsi.yml` -- restores the tree + ccache (persisted as a
  release asset between runs), injects the Acreetion product overlay
  (`device/acreetion/gsi` + `vendor/acreetion`), lunches
  `acreetion_gsi_arm64-bp1a-userdebug`, and builds `systemimage`.
  ccache is saved back even on timeout/failure, so a cold first build
  that hits the job cap resumes warm on the next run -- the first
  build is the expensive one; incremental rebuilds after it are not.
  A finished `system.img` is published to a `gsi-base-<date>` release.

The base image then goes to the assembly stage in
`spivanatalie64/acreetion-rom` (removals, suite prebuilts from the
public F-Droid repo, verification), which publishes the flashable
AcreetionPhone GSI. Boot testing happens on real hardware; nothing
here claims a boot.

Free-runner engineering used, deliberately: aggressive disk
reclamation (maximize-build-space), shallow sync, swap, ccache
persistence across runs, split sync/build jobs with release-asset
handoff. Runner: public-repo standard (4 vCPU / 16 GB RAM).
