# Deploy placeholders

Until hosting is applied, two placeholders block publish:

- `hugo.toml` has `cloudFrontDistributionID = 'REPLACE_ME'`
- the workflow role ARN still contains `ACCOUNT_ID`

Pull request builds succeed with those placeholders, because they stop before AWS login. A push to `main` builds, then fails while assuming the role. The failure seen on `main` was `The web identity token provided could not be validated`, which is what the placeholder account ID produces.

Run `./infra/setup.sh` with AWS credentials, then replace both placeholders with the printed values. The deploy role trusts only the `main` branch of `oharkins/elkridgewater.com`.
