# Working on Aurelius

Read Aurelius.md completely before work. It is the owner's source of truth.
Read README.md, SYSTEM-INVENTORY.md and docs/ next. Check git status and
preserve other work. Do not install on Ryoku, change its settings, firmware or disks, grant persistent
agent privileges or touch existing VMs. Obtain explicit owner approval for
live-host changes or destructive work. Verify the machine and disk first.

The owner replaced VirtualBox throughout Aurelius.md with QEMU/KVM
and Virtual Machine Manager (virt-manager via libvirt) on 2026-12-16.
Keep the original handoff intact. Develop and test in a dedicated QEMU
guest only. Use disposable
virtual storage, no raw disks. Keep physical hardware definitions out of
the guest. Preserve stable locked NixOS with integrated Home Manager,
Hyprland and Qt 6/QML Quickshell. Follow docs/ownership.md. Never put
private machine identifiers, credentials, raw logs or keys in Git.

Work in the order in Aurelius.md. Keep the graphical idle cap at
1,000,000,000 bytes. Keep guest and physical evidence separate. Ask for
screenshots before fixing the bar design. Do not weaken manual unlock,
hibernation, offline operation or privacy to make a test pass.

Update the relevant docs and README status in the same change. Explain
the setting, owner file, reason, test and undo in plain language. Record
checks run, failures, uncertainties and next command. Never count evaluation
as boot evidence. Keep milestone one open until every criterion passes.

## Public GitHub workflow

The owner superseded the local-only publication instruction in Aurelius.md
on 2026-12-16. Publish reviewed project work to Minior4eto/Aurelius on
GitHub. This is public. Keep personal diagnostics in ignored private/
and measurements/ directories. Never publish the original private Git
history. Inspect remote main before publishing and preserve concurrent
edits. Never force push. If local and remote histories differ, use the
GitHub connector to apply reviewed file changes on top of remote main.

After each coding session, publish the tested changes and open a fresh
GitHub issue for each distinct change. Group related implementation,
tests and documentation together. Include the commit link, what changed,
why, checks performed, open work and how to undo it. Verify the commit
and issue links and report any publication failures to the owner.

For the future installer, aim for 3–3.5 decimal GB total and keep the
ISO within 4 GB. See docs/installation-media.md. Keep the graphical idle
RAM limit and installed disk size separate from the media budget.
