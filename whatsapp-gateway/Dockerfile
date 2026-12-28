# OpenWA (https://github.com/dxqxwm6ctk-spec/OpenWA, v0.23.3) plus a small
# wrapper that keeps its data in Postgres, for hosts without a persistent disk.
FROM ghcr.io/rmyndharis/openwa:0.23.3@sha256:c00b5b589446ce7dd6177f1b871789284bcfbe3612189ba109465025eb0ad4ec
COPY persist.js /usr/local/lib/khutwa/persist.js
ENTRYPOINT ["dumb-init", "--single-child", "--", "node", "/usr/local/lib/khutwa/persist.js"]
CMD ["/usr/local/bin/docker-entrypoint.sh", "node", "dist/main"]
