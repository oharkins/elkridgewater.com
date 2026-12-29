# 2026-11-20 — Hugo scaffold

The repository started as a Hugo marketing site patterned on the Lark Alert site shape: hand-written layouts, content files, and a GitHub Actions workflow that builds on pull requests and deploys on `main`.

Landed in this pass:

- `hugo.toml`, layouts, minimal CSS, and the three pages `/`, `/services/`, and `/contact/`
- Extensionless stubs `static/services` and `static/contact`
- Deploy workflow aimed at `s3://elkridgewater.com` in `us-west-2`
- Placeholders for the AWS account ID and CloudFront distribution ID

The first production deploy on `main` failed at AWS login because the workflow still had `ACCOUNT_ID` and the deploy role did not exist yet. Pull request builds succeeded.
