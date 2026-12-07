# Deployment

Production runs on a Scaleway `STARDUST1-S` VM managed by Terraform, behind a Cloudflare Tunnel (`fitness.valentinmouret.io`), with a 10 GB Scaleway Block Storage volume for Docker/containerd, Tailscale-only admin SSH, and nightly `pg_dump` backups to Scaleway Object Storage with Healthchecks.io alerting.

See the authoritative guide: [deploy/scaleway/README.md](scaleway/README.md).

*(The previous OVH Ubuntu + Dokploy + Caddy deployment was retired in November 2026; see git history for historical OVH notes.)*
