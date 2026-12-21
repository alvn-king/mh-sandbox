#!/bin/sh
# Seed the dev user's key into the (persistent) /home/dev volume on every start,
# fix ownership of a fresh volume, then run sshd in the foreground.
set -e
mkdir -p /home/dev/.ssh
chmod 700 /home/dev/.ssh
touch /home/dev/.ssh/authorized_keys
# Ensure the primary key is present WITHOUT clobbering keys the agent's add-key
# endpoint appended later (append-if-missing, not overwrite).
if [ -n "$PUBKEY" ]; then
  grep -qxF "$PUBKEY" /home/dev/.ssh/authorized_keys || echo "$PUBKEY" >> /home/dev/.ssh/authorized_keys
fi
chmod 600 /home/dev/.ssh/authorized_keys
# Per-sandbox SSH host keys: generated once on first start, kept on the
# persistent volume so the box's identity survives restarts (no "host key
# changed" warnings), unique per sandbox, and readable by root only.
HK=/home/dev/.mh-hostkeys
mkdir -p "$HK"
for t in ed25519 ecdsa rsa; do
  [ -s "$HK/ssh_host_${t}_key" ] || ssh-keygen -q -t "$t" -N "" -f "$HK/ssh_host_${t}_key"
done
chown -R root:root "$HK"
chmod 700 "$HK"
chmod 600 "$HK"/ssh_host_*_key
# Give dev its home back, skipping the root-only host-key folder.
find /home/dev -path "$HK" -prune -o -exec chown dev:dev {} +
# gVisor + a user-defined Docker network keeps the embedded 127.0.0.11 resolver,
# which does not forward under runsc, so DNS-by-name fails. Point at a public
# resolver directly (egress cage allows public, blocks metadata + RFC1918).
# Proven on SEA2 2026-12-20: with this line, getent + curl-by-name work.
printf 'nameserver 1.1.1.1\nnameserver 1.0.0.1\n' > /etc/resolv.conf 2>/dev/null || true
exec /usr/sbin/sshd -D -e
