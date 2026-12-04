# syntax=docker/dockerfile:1.7

ARG DEBIAN_BASE=debian:13.8-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
ARG TRANSMISSION_VERSION=4.1.0

FROM ${DEBIAN_BASE} AS runtime-root

ARG TRANSMISSION_VERSION
ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/transmission-docker"
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get -y upgrade \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        jq \
        tini \
        transmission-cli \
        transmission-daemon \
        tzdata \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 1000 transmission \
    && useradd --uid 1000 --gid 1000 --home-dir /config --shell /usr/sbin/nologin --create-home transmission \
    && mkdir -p /config /downloads/complete /downloads/incomplete /watch \
    && chown -R 1000:1000 /config /downloads /watch

COPY --chmod=0755 scripts/entrypoint.sh /usr/local/bin/transmission-entrypoint
COPY --chmod=0755 scripts/healthcheck.sh /usr/local/bin/transmission-healthcheck

# ---- Final stage: flattened rootfs (zero base-upgrade waste in Dive) ----
FROM scratch AS runtime

ARG TRANSMISSION_VERSION
ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/transmission-docker"

# hadolint ignore=DL3067
COPY --from=runtime-root / /

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

ENV TZ=Etc/UTC \
    RPCPORT=9091 \
    PEERPORT=51413 \
    TR_USER=""

VOLUME ["/config", "/downloads", "/watch"]
EXPOSE 9091/tcp 51413/tcp 51413/udp

USER 1000:1000

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD ["/usr/local/bin/transmission-healthcheck"]

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/transmission-entrypoint"]

LABEL org.opencontainers.image.title="Transmission BitTorrent Daemon (Debian 13)" \
      org.opencontainers.image.description="Hardened, rootless multi-arch Transmission BitTorrent daemon and WebUI on Debian 13 (trixie-slim) with 0 fixable CVEs, maintained by Daniel G. Cosenza from FNX Labs." \
      org.opencontainers.image.url="https://hub.docker.com/r/dgcosenza/transmission" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.documentation="${IMAGE_SOURCE}#readme" \
      org.opencontainers.image.version="${TRANSMISSION_VERSION}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.licenses="GPL-2.0-or-later AND MIT" \
      org.opencontainers.image.vendor="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.authors="Daniel G. Cosenza from FNX Labs" \
      io.github.dgcosenza.transmission.upstream_version="${TRANSMISSION_VERSION}"
