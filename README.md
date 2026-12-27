# asteroid-telephony

Trying to get phone calls working on AsteroidOS over Bluetooth (HFP
hands-free, phone stays the gateway). This repo just builds a test
image for rubyfish with the patches in `patches/` applied on top of
AsteroidOS master.

The patches:

- `0001-meta-smartwatch-microphone-capability.patch` — adds
  `MACHINE_HAS_MICROPHONE` to the machine configs, based on the
  feature matrix on the website.
- `0002-meta-asteroid-export-microphone.patch` — exports it into
  `/etc/asteroid/machine.conf` like the speaker one.
- `0001-telephony-packaging.patch` — BlueZ dual mode instead of
  LE-only, PulseAudio `headset=ofono`, and ofono installed only on
  watches with both a mic and a speaker.

Run the workflow manually from the Actions tab. It builds in chunks
and caches sstate between runs, so if a run ends incomplete just run
it again. Before uploading, `scripts/verify-rootfs.sh` checks the
image actually contains ofono and the config changes.

Notes:

- Patches are against master, they don't apply to the 2.0 branches.
- Not tested on a real watch yet. I don't have a data dock for mine,
  so for now this only proves it builds.
