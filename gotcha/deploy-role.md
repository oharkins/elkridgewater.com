# Deploy role

`hugo.toml` has CloudFront distribution `EI376F4DKH90S`, and the workflow assumes `arn:aws:iam::860588163062:role/elkridgewater.com_Deployment_Role`.

The deploy role trusts only the `main` branch of this repository. Pull requests build and do not receive AWS credentials.

This repository was created on 2026-11-20, after GitHub began issuing immutable OIDC subjects. The token subject is `repo:oharkins@5509758/elkridgewater.com@1465692926:ref:refs/heads/main`. A trust policy that allows only `repo:oharkins/elkridgewater.com:ref:refs/heads/main` fails with `Not authorized to perform sts:AssumeRoleWithWebIdentity`.

Before the account ID was filled in, a push to `main` failed with `The web identity token provided could not be validated`.
