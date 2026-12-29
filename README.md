# elkridgewater.com

Public marketing site for **Elk Ridge Water Services**. Built with [Hugo](https://gohugo.io/).

Agent notes: `AGENTS.md`, `history/`, and `gotcha/`.

## Pages

| URL | Source | Purpose |
| --- | --- | --- |
| `/` | `content/_index.md` | Home |
| `/services/` | `content/services.md` | Water truck and daylighting |
| `/contact/` | `content/contact.md` | Contact details from `hugo.toml` |

## Local development

Requires Hugo **0.166.0+**.

```bash
hugo server
hugo --gc --minify
```

Contact details live in `hugo.toml` under `[params]`. Deploy settings are under `[deployment]` (bucket `elkridgewater.com` in `us-west-2`).

## Deploy

A pull request builds the site. A push to `main` builds and deploys through `.github/workflows/hugo-build-deploy-s3.yml`.

One-time hosting setup, on a computer with AWS credentials:

```bash
./infra/setup.sh
```

The script uses the existing hosted zone `Z00255081MZG0VX12GNJP` and the existing `us-west-2` bucket. It prints the CloudFront distribution ID and the AWS account ID. Put the distribution ID in `hugo.toml` and the account ID in the deploy workflow, then push to `main`.

## Infrastructure

- Hosted zone: `Z00255081MZG0VX12GNJP`
- Bucket: `s3://elkridgewater.com` (`us-west-2`)
- Stack: `infra/site.yaml` in `us-east-1` (CloudFront certificate, distribution, DNS aliases, GitHub OIDC role)
- Mail records already in the zone stay in place: MX `mail.postale.io` and the SPF TXT record
