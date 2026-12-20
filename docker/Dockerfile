# syntax=docker/dockerfile:1.7
FROM lejianwen/rustdesk-api:v2.7@sha256:ed35016339d3bcadf15c7bb3ae8490af1e3950c33f58fd2261ae009b94f5de45

ADD --checksum=sha256:4b0c0907e6762814c31850e0e6c6762c385571d4656eb8725852b0b1586713b6 \
  https://github.com/just-containers/s6-overlay/releases/download/v3.2.0.0/s6-overlay-noarch.tar.xz \
  /tmp/s6-overlay-noarch.tar.xz
ADD --checksum=sha256:ad982a801bd72757c7b1b53539a146cf715e640b4d8f0a6a671a3d1b560fe1e2 \
  https://github.com/just-containers/s6-overlay/releases/download/v3.2.0.0/s6-overlay-x86_64.tar.xz \
  /tmp/s6-overlay-x86_64.tar.xz

RUN set -eux; \
  tar -C / -Jxpf /tmp/s6-overlay-noarch.tar.xz; \
  tar -C / -Jxpf /tmp/s6-overlay-x86_64.tar.xz; \
  rm -f /tmp/s6-overlay-noarch.tar.xz /tmp/s6-overlay-x86_64.tar.xz; \
  ln -sfn /run /var/run

COPY rootfs /

ENV RELAY=relay.example.com
ENV ENCRYPTED_ONLY=0

EXPOSE 21114 21115 21116 21116/udp 21117 21118 21119

HEALTHCHECK --interval=10s --timeout=5s CMD /usr/bin/healthcheck.sh

WORKDIR /app

VOLUME /app/data

VOLUME /data

ENTRYPOINT ["/init"]
