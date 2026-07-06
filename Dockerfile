FROM debian:trixie-slim

ARG S6_OVERLAY_VERSION=3.2.3.0
ARG TARGETARCH

ENV TIMEOUT=120 \
    PORT=2137 \
    S6_CMD_WAIT_FOR_SERVICES_MAXTIME=0

RUN apt-get update && apt-get install -y --no-install-recommends \
    bluez \
    bluez-tools \
    ca-certificates \
    webhook \
    wget \
    xz-utils \
    && rm -rf /var/lib/apt/lists/*

RUN wget -qO /tmp/s6-overlay-noarch.tar.xz "https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-noarch.tar.xz" && \
    tar -C / -Jxpf /tmp/s6-overlay-noarch.tar.xz && \
    if [ "$TARGETARCH" = "amd64" ]; then S6_ARCH="x86_64"; \
    elif [ "$TARGETARCH" = "arm64" ]; then S6_ARCH="aarch64"; \
    elif [ "$TARGETARCH" = "arm" ]; then S6_ARCH="armhf"; \
    else S6_ARCH="$TARGETARCH"; fi && \
    wget -qO /tmp/s6-overlay-${S6_ARCH}.tar.xz "https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-${S6_ARCH}.tar.xz" && \
    tar -C / -Jxpf /tmp/s6-overlay-${S6_ARCH}.tar.xz && \
    rm -f /tmp/*.tar.xz

COPY root/ /
COPY LICENSE /

ENTRYPOINT ["/init"]
