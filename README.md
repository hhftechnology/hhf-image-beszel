# HHF Beszel 0.22.0
Independent HHF packaging of official Beszel release binary; not official upstream distribution. Rootless scratch runtime, persistent /beszel/var and internal HTTP 8090. Build with `docker build -f arch.dockerfile -t hhf-beszel:local .`. Run read-only with writable volume at /beszel/var and tmpfs /tmp. Start private setup and create unique admin credentials; never expose setup openly. Native amd64: real synthetic superuser creation/authentication and persisted restart passed. Agent pairing and production metric/alert retention remain separate gates. See PROVENANCE.md and NOTICE.

## Preview status

Source-only recipe. **No container image release is authorized.** The two native acceptance jobs are secretless and create local test images only. Passing those tests is not a release: exact-digest security scanning, complete corresponding-source/license and notice review, signing, and destination collision checks are separate gates. See the central [HHF Image Factory](https://github.com/hhftechnology/hhf-image-factory).
