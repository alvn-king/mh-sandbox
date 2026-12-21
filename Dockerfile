# ModernHost.co Dev Sandbox base image (v2): a persistent sshd under gVisor.
# Debian 13. NO SSH host keys are baked in: this image is public, so any key in
# it would be shared by every sandbox and readable by anyone who pulls it.
# Each sandbox generates its own host keys on first start (entrypoint.sh) and
# keeps them on its persistent volume, root-only, so they survive restarts.
FROM debian:13-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979

LABEL org.opencontainers.image.title="mh-sandbox" \
      org.opencontainers.image.description="ModernHost Dev Sandbox base image: a persistent SSH dev box (Debian + OpenSSH) under gVisor, with a persistent /home volume and a caged egress network." \
      org.opencontainers.image.source="https://github.com/alvn-king/mh-sandbox"

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      openssh-server ca-certificates curl iproute2 procps \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /run/sshd \
 && rm -f /etc/ssh/ssh_host_* \
 && useradd -m -s /bin/bash -u 1000 dev \
 && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config \
 && sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config \
 && sed -i 's/^#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config \
 && printf 'HostKey /home/dev/.mh-hostkeys/ssh_host_ed25519_key\nHostKey /home/dev/.mh-hostkeys/ssh_host_ecdsa_key\nHostKey /home/dev/.mh-hostkeys/ssh_host_rsa_key\n' \
      > /etc/ssh/sshd_config.d/10-mh-hostkeys.conf

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 22
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
