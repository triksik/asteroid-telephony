# Telephony test image CI draft (rubyfish)

Local, push-ready draft prepared 2026-12-19. Nothing published; no
repo created. Builds a flashable AsteroidOS image with the telephony
patches applied, so the day a data dock arrives it's flash-and-test.

## Contents
- `.github/workflows/build-telephony-image.yml` — manual-dispatch-only
  workflow (no push trigger), concurrency group `telephony-image`
  with queueing, so it never competes with Cosmic Surf or other heavy
  CI; coordinate dispatch timing across repos manually as agreed.
- `patches/` — the three patches: mic capability (meta-smartwatch),
  mic export + packaging (meta-asteroid).
- `scripts/verify-rootfs.sh` — proof step run in CI before upload.

## What it builds
AsteroidOS **master** (wrynose layers via upstream `prepare-build.sh
rubyfish`), because the patches are based on meta-asteroid /
meta-smartwatch master. Verified locally: the patches do **not**
apply to the 2.0/walnascar release branches. Artifacts:
`asteroid-rubyfish-boot.img`, `asteroid-image-rubyfish*.rootfs.ext4`,
image manifest, `SHA512SUMS`.

Workflow flow: reclaim runner disk → host deps → clone asteroid
master (pre-cloning meta-smartwatch first: upstream master
prepare-build.sh discovers devices before cloning layers, so a cold
tree rejects rubyfish — workaround documented in the workflow) →
apply patches with `git apply --check` first, fail loudly → restore
sstate → configure (public sstate mirror + hashserve upstream,
rm_work, no ptest/SPDX/mirror tarballs) → build in 3×105 min chunks
with daemon-kill + sstate checkpoint between chunks (Cosmic Surf
lessons) → verify → upload.

## Verification (proof, not just green)
`verify-rootfs.sh` fails the run unless: `ofono` is in the image
manifest, boot+rootfs exist, and via `debugfs` on the ext4:
`/etc/bluetooth/main.conf` has `ControllerMode = dual`,
`/etc/pulse/default.pa` has `headset=ofono`,
`/etc/asteroid/machine.conf` has `HAS_MICROPHONE = true` and
`HAS_SPEAKER = true`, and `/usr/sbin/ofonod` exists.

## Disk / time expectations
GitHub-hosted public-repo runner assumed (4 vCPU/16 GB, ~14 GB disk
before reclaim). Full image cold build will not fit one 6 h job
reliably; expect the first dispatch(es) to end "incomplete, re-run
to resume" from sstate checkpoints. Sstate-only caching (downloads
not cached; they blew the 10 GB repo cache cap on Cosmic Surf).
Public sstate mirror should cut the cold build substantially but is
unproven for this layer set.

## To publish and run (needs Achraf's go-ahead)
1. Create a public repo (name his choice; dull name/description, no
   announcement — quiet mode as agreed).
2. Push `ci-draft/` contents as repo root. Expect GitHub write
   approval cards; the workflow file may need the browser route if
   the GitHub App lacks workflows permission (as on other repos).
3. Dispatch manually, timed so no other heavy CI is running.
4. Re-dispatch to resume until green + verified; download artifacts.

## Honest unverified points
- Never run: layer combination, patch application on fresh master
  clones in CI, mirror/hashserve config, artifact filenames, and
  debugfs paths are checked against sources, not a real build.
  Patches reverse-check cleanly against the local clones they came
  from; upstream master may drift and break `git apply` (by design,
  loudly).
- meta-smartphone is pinned by SHA in prepare-build.sh; full clone
  handles it, but that SHA's fetchability wasn't independently
  verified (repo HEAD resolves).
- Image may exceed rootfs space with oFono added; unknown until built.
- Nothing here proves HFP works — that needs the watch and dock.
