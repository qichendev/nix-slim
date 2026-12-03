ARG NIX_IMAGE=nixos/nix:latest@sha256:746280551ddc1c72177d1a597c05eacac86dfaa18d5d649bf86411278bcd5470
FROM ${NIX_IMAGE} AS assemble

SHELL ["/bin/sh", "-e", "-o", "pipefail", "-c"]
RUN nix_path="$(readlink -f "$(command -v nix)")" && \
    shell_path="$(readlink -f /bin/sh)" && \
    cert_path="$(readlink -f "$SSL_CERT_FILE")" && \
    mkdir -p /image/bin /image/etc/nix /image/etc/ssl/certs /image/root /image/tmp && \
    nix-store --export $(nix-store -qR "${nix_path%/bin/nix}" "${shell_path%/bin/bash}") | \
        nix-store --store /image --import > /dev/null && \
    for program in "${nix_path%/bin/nix}"/bin/*; do \
        ln -s "$program" "/image/bin/${program##*/}"; \
    done && \
    ln -s "$shell_path" /image/bin/sh && \
    ln -s "$shell_path" /image/bin/bash && \
    mkdir -p /image/nix/var/nix/gcroots && \
    ln -s "${nix_path%/bin/nix}" /image/nix/var/nix/gcroots/nix && \
    ln -s "${shell_path%/bin/bash}" /image/nix/var/nix/gcroots/shell && \
    cp "$cert_path" /image/etc/ssl/certs/ca-certificates.crt && \
    printf '%s\n' 'root:x:0:0:root:/root:/bin/sh' > /image/etc/passwd && \
    printf '%s\n' 'root:x:0:' > /image/etc/group && \
    printf '%s\n' 'sandbox = false' 'build-users-group =' \
        'experimental-features = nix-command flakes' > /image/etc/nix/nix.conf && \
    chmod 1777 /image/tmp

FROM scratch
COPY --from=assemble /image/ /
ENV PATH=/bin HOME=/root SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
CMD ["/bin/sh"]
