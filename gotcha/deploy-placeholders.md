# Deploy placeholders

Hosting is applied. `hugo.toml` has CloudFront distribution `EI376F4DKH90S`, and the workflow assumes `arn:aws:iam::860588163062:role/elkridgewater.com_Deployment_Role`.

Before those values were filled in, pull request builds succeeded and a push to `main` failed while assuming the role. The failure was `The web identity token provided could not be validated`, which is what the placeholder account ID produced.

The deploy role trusts only the `main` branch of this repository. Pull requests still build only.

This repository was created on 2026-11-20, after GitHub began issuing immutable OIDC subjects. The token subject is `repo:oharkins@5509758/elkridgewater.com@1465692926:ref:refs/heads/main`. A trust policy that allows only `repo:oharkins/elkridgewater.com:ref:refs/heads/main` fails with `Not authorized to perform sts:AssumeRoleWithWebIdentity`.
