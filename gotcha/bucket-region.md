# Existing bucket region

`elkridgewater.com` already exists as an S3 bucket in `us-west-2`. S3 bucket names are global, so the hosting stack must not try to create that bucket again, and it must not create it in `us-east-1`.

`hugo.toml` and the deploy workflow stay on `us-west-2`.

CloudFront custom certificates must be in `us-east-1`. `infra/setup.sh` deploys `infra/site.yaml` in `us-east-1` and points the distribution at `elkridgewater.com.s3.us-west-2.amazonaws.com`. The bucket policy is applied in `us-west-2` after the distribution ID exists.

The `harkinstaxlaw.com` example creates its bucket in `us-east-1` because that site’s stack creates the bucket. Copying that region here would fight the bucket that already exists.
