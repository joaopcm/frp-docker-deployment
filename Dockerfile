FROM alpine:latest

ARG FRP_VERSION=0.61.1

RUN apk add --no-cache gettext curl tar && \
    ARCH=$(uname -m) && \
    if [ "$ARCH" = "x86_64" ]; then ARCH="amd64"; elif [ "$ARCH" = "aarch64" ]; then ARCH="arm64"; fi && \
    curl -fSL "https://github.com/fatedier/frp/releases/download/v${FRP_VERSION}/frp_${FRP_VERSION}_linux_${ARCH}.tar.gz" -o frp.tar.gz && \
    tar -xzf frp.tar.gz && \
    mv frp_${FRP_VERSION}_linux_${ARCH}/frps /usr/bin/frps && \
    rm -rf frp.tar.gz frp_${FRP_VERSION}_linux_${ARCH} && \
    apk del curl tar

COPY frps.template.toml /etc/frp/frps.template.toml
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 7000 7500 8080

ENTRYPOINT ["/entrypoint.sh"]
