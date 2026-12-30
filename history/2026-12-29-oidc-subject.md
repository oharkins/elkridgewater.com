# 2026-12-29 — OIDC subject

The first deploy after the live account and distribution IDs were merged built the site and then failed while assuming `elkridgewater.com_Deployment_Role`. AWS returned `Not authorized to perform sts:AssumeRoleWithWebIdentity`.

The role trusted `repo:oharkins/elkridgewater.com:ref:refs/heads/main`. This repository was created on 2026-11-20, so GitHub issues the immutable subject `repo:oharkins@5509758/elkridgewater.com@1465692926:ref:refs/heads/main`. The trust policy in `infra/site.yaml` now matches that subject.
