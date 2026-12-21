# mh-sandbox

Base image for ModernHost.co AI sandboxes: a persistent SSH dev box (Debian 13 +
OpenSSH) that runs under gVisor, with a persistent `/home/dev` volume.

- Key-only SSH as `dev`. Password and root login are disabled.
- **No SSH host keys are baked into the image.** Each sandbox generates its own
  host keys on first start and keeps them on its persistent volume, readable by
  root only, so every box has a unique identity that survives restarts.

## Security note

`v1` (Debian 12) generated its SSH host keys at build time, so every sandbox
started from it shared one host key that anyone pulling the public image could
read. No customer sandbox ever ran on `v1`. It is retired; use `v2` or later.
