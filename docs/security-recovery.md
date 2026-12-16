# Safety and recovery

The first guest is a disposable console with plain ext4, no personal data,
no SSH, a firewall and password-based local administration. Keep clipboard,
shared folders, USB passthrough and drag-and-drop disabled. Use NAT without
port forwarding. Keep secrets out of the Nix store. No telemetry, mandatory
online identity or automatic uploads. Keep diagnostics usable offline.

Before experiments take a powered-off snapshot. For a broken update,
select the previous generation in systemd-boot, verify login and compare
readlink -f /run/current-system with the recorded working path. Revert
the offending source commit and rebuild inside the VM. If no generation
boots, restore the guest snapshot, accounting for newer guest data lost.
A Git revert changes source only. Neither Git nor a generation restores
personal files.

On a separate fresh guest disk later, test EFI, LUKS2, LVM, Btrfs and
persistent encrypted swap. Require a passphrase on cold boot and resume.
Test the hardened kernel incrementally with a known working fallback.
Evaluate Secure Boot separately. Require offline header backup and an
independent encrypted backup with a successful sample restore. Preserve
Ryoku until real hardware qualification and explicit migration approval.
