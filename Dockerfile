FROM alpine

ARG TARGETARCH
ARG TARGETVARIANT
ARG VERSION=v1.4.1
ARG REPO=liandu2024/s-ui

ENV TZ=Asia/Shanghai
WORKDIR /app

RUN set -ex; \
    apk add --no-cache --upgrade bash tzdata ca-certificates nftables curl tar; \
    case "${TARGETARCH}/${TARGETVARIANT}" in \
      amd64/*) SUI_PLATFORM="amd64" ;; \
      arm64/*) SUI_PLATFORM="arm64" ;; \
      arm/v7) SUI_PLATFORM="armv7" ;; \
      arm/v6) SUI_PLATFORM="armv6" ;; \
      arm/v5) SUI_PLATFORM="armv5" ;; \
      386/*) SUI_PLATFORM="386" ;; \
      s390x/*) SUI_PLATFORM="s390x" ;; \
      *) echo "unsupported platform: ${TARGETARCH}/${TARGETVARIANT}" >&2; exit 1 ;; \
    esac; \
    ASSET_URL="https://github.com/${REPO}/releases/download/${VERSION}/s-ui-linux-${SUI_PLATFORM}.tar.gz"; \
    echo "Downloading ${ASSET_URL}"; \
    curl -fsSL "${ASSET_URL}" -o /tmp/s-ui.tar.gz; \
    tar -xzf /tmp/s-ui.tar.gz -C /tmp; \
    cp /tmp/s-ui/sui /app/sui; \
    chmod +x /app/sui; \
    rm -rf /tmp/s-ui /tmp/s-ui.tar.gz

COPY entrypoint.sh /app/
RUN chmod +x /app/entrypoint.sh
ENTRYPOINT [ "./entrypoint.sh" ]
