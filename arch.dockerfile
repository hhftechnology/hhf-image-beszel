# Independently packaged, exact official release artifact; MIT provenance in PROVENANCE.md and LICENSE.
ARG GO_IMAGE=golang@sha256:d545147393d9f53226bb60624f0f53a6173493c9d3eb456ec800e15b9152036e
FROM ${GO_IMAGE} AS common
USER 0
FROM common AS fetch-amd64
ADD --checksum=sha256:5d385a58e8a15088934addda65d66ba9833fd7d0fb58af9671cd60bc24439a5c https://github.com/henrygd/beszel/releases/download/v0.22.0/beszel_linux_amd64.tar.gz /tmp/app
FROM common AS fetch-arm64
ADD --checksum=sha256:89292308ab721fe4f2fcb203bc997b75b7a2a9b602e5bb5a00d99022eb28173b https://github.com/henrygd/beszel/releases/download/v0.22.0/beszel_linux_arm64.tar.gz /tmp/app
FROM fetch-${TARGETARCH} AS assemble
RUN --network=none set -eux; mkdir -p /out/usr/local/bin /out/usr/share/licenses/app /out/etc/ssl/certs /out/tmp /tmp/unpack; chmod 1777 /out/tmp; tar -xzf /tmp/app -C /tmp/unpack; cp /tmp/unpack/beszel /out/usr/local/bin/hub; cp /tmp/unpack/LICENSE /out/usr/share/licenses/app/release-LICENSE; mkdir -p /out/beszel/var; cp /etc/ssl/certs/ca-certificates.crt /out/etc/ssl/certs/; printf 'root:x:0:0:root:/root:/sbin/nologin\napp:x:1000:1000:App:/app:/sbin/nologin\n' > /out/etc/passwd; printf 'root:x:0:\napp:x:1000:\n' > /out/etc/group; mkdir -p /out/app; chown -R 1000:1000 /out/app /out/beszel/var
COPY build/health.go /tmp/health.go
RUN --network=none CGO_ENABLED=0 GOTOOLCHAIN=local go build -trimpath -ldflags='-s -w' -o /out/usr/local/bin/http-probe /tmp/health.go

FROM scratch
LABEL org.opencontainers.image.title="HHF beszel" org.opencontainers.image.version="0.22.0" org.opencontainers.image.licenses="MIT AND MIT"
ENV HOME=/app
COPY --from=assemble /out/ /
COPY licenses/upstream /usr/share/licenses/app/upstream-LICENSE
COPY LICENSE /usr/share/licenses/hhf-recipe/LICENSE
COPY --from=common /usr/local/go/LICENSE /usr/share/licenses/hhf-runtime/GO-LICENSE
COPY --from=common /usr/local/go/PATENTS /usr/share/licenses/hhf-runtime/GO-PATENTS
COPY --from=common /usr/share/doc/ca-certificates/copyright /usr/share/licenses/hhf-runtime/CA-CERTIFICATES-COPYRIGHT
USER 1000:1000
WORKDIR /beszel
VOLUME ["/beszel/var"]
EXPOSE 8090
HEALTHCHECK --interval=5s --timeout=2s --start-period=15s CMD ["/usr/local/bin/http-probe","http://127.0.0.1:8090/api/health"]
ENTRYPOINT ["/usr/local/bin/hub"]
CMD ["serve","--dir=/beszel/var","--http=0.0.0.0:8090"]
