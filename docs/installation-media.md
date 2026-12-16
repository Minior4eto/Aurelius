# Installation media

The owner set a preferred total of **3.0–3.5 GB** for the future Aurelius
installer on 2026-12-16. Treat 4.0 GB as the outer limit. Count decimal
bytes in the complete distributed ISO, including all boot partitions.
The virtual disk, installed system size and idle RAM are separate budgets.

Run `bash tools/media-size.sh path/to/aurelius.iso` on each candidate.
The exact byte count decides the result. A smaller image is acceptable
if complete. Above 3.5 GB review the largest packages, duplicated store
paths, extra kernels and optional workloads first. Above 4 GB the check
fails. Never remove recovery or security features to pass. Check boot,
installation and recovery separately. To revise the budget, update the
script, boundary tests and this document together.

## Reference measurement

The stock NixOS Minimal 26.11.2683.1a164748c5d5 x86_64 ISO measured
1,766,227,968 bytes. The arithmetic difference to 3.5 GB is
1,733,772,032 bytes. Actual compressed size depends on shared packages,
compression and which installation dependencies ship offline. No Aurelius
ISO has been built. The stock media is only a comparison point.

The local SHA-256 matched the [publisher checksum](https://releases.nixos.org/nixos/26.11/nixos-26.11.2683.1a164748c5d5/nixos-minimal-26.11.2683.1a164748c5d5-x86_64-linux.iso.sha256) on 2026-12-16.

```
166135d9f23be2d40d6485a9e982b70f93c5e1b9b7e343122c276a4bbf2c723a
```
