# Deploy placeholders

Hosting is applied. `hugo.toml` has CloudFront distribution `EI376F4DKH90S`, and the workflow assumes `arn:aws:iam::860588163062:role/elkridgewater.com_Deployment_Role`.

Before those values were filled in, pull request builds succeeded and a push to `main` failed while assuming the role. The failure was `The web identity token provided could not be validated`, which is what the placeholder account ID produced.

The deploy role trusts only the `main` branch of `oharkins/elkridgewater.com`. Pull requests still build only.
