#!/usr/bin/env bash
# One-time setup. Run on a computer that already has AWS credentials.
#   ./infra/setup.sh
#
# Uses the existing hosted zone and the existing us-west-2 bucket.
# Does not create a second hosted zone and does not change MX or TXT records.
set -euo pipefail

cd "$(dirname "$0")/.."

STACK=elkridgewater-com
STACK_REGION=us-east-1
BUCKET=elkridgewater.com
BUCKET_REGION=us-west-2
ZONE_ID=Z00255081MZG0VX12GNJP
DOMAIN=elkridgewater.com

output() {
  aws cloudformation describe-stacks \
    --region "$STACK_REGION" \
    --stack-name "$STACK" \
    --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" \
    --output text
}

account_id="$(aws sts get-caller-identity --query Account --output text)"

zone_name="$(aws route53 get-hosted-zone --id "$ZONE_ID" --query 'HostedZone.Name' --output text)"
if [ "$zone_name" != "${DOMAIN}." ]; then
  echo "Hosted zone ${ZONE_ID} is ${zone_name}, expected ${DOMAIN}."
  exit 1
fi

echo "Hosted zone ${ZONE_ID} nameservers:"
aws route53 get-hosted-zone --id "$ZONE_ID" --query 'DelegationSet.NameServers' --output text | tr '\t' '\n'

expected="$(aws route53 get-hosted-zone --id "$ZONE_ID" --query 'DelegationSet.NameServers' --output text | tr '\t' '\n' | sed 's/\.$//' | sort)"
actual="$(dig +short NS "$DOMAIN" @8.8.8.8 | sed 's/\.$//' | sort)"
if [ "$expected" != "$actual" ]; then
  echo "Public NS records do not match hosted zone ${ZONE_ID} yet."
  echo "Point the registrar at the nameservers above, then run ./infra/setup.sh again."
  exit 2
fi

bucket_region="$(aws s3api get-bucket-location --bucket "$BUCKET" --query 'LocationConstraint' --output text 2>/dev/null || true)"
if [ "$bucket_region" = "None" ] || [ "$bucket_region" = "null" ]; then
  bucket_region=us-east-1
fi
if [ -z "$bucket_region" ]; then
  echo "Creating bucket ${BUCKET} in ${BUCKET_REGION}."
  aws s3api create-bucket \
    --bucket "$BUCKET" \
    --region "$BUCKET_REGION" \
    --create-bucket-configuration "LocationConstraint=${BUCKET_REGION}"
  bucket_region="$BUCKET_REGION"
fi
if [ "$bucket_region" != "$BUCKET_REGION" ]; then
  echo "Bucket ${BUCKET} is in ${bucket_region}, expected ${BUCKET_REGION}."
  exit 1
fi

aws s3api put-public-access-block \
  --bucket "$BUCKET" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

aws s3api put-bucket-encryption \
  --bucket "$BUCKET" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

oidc_arn="arn:aws:iam::${account_id}:oidc-provider/token.actions.githubusercontent.com"
if ! aws iam get-open-id-connect-provider --open-id-connect-provider-arn "$oidc_arn" >/dev/null 2>&1; then
  thumbprint="$(echo | openssl s_client -servername token.actions.githubusercontent.com -connect token.actions.githubusercontent.com:443 2>/dev/null | openssl x509 -fingerprint -sha1 -noout | awk -F= '{print tolower($2)}' | tr -d ':')"
  aws iam create-open-id-connect-provider \
    --url https://token.actions.githubusercontent.com \
    --client-id-list sts.amazonaws.com \
    --thumbprint-list "$thumbprint"
fi

aws cloudformation deploy \
  --region "$STACK_REGION" \
  --stack-name "$STACK" \
  --template-file infra/site.yaml \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides "HostedZoneId=${ZONE_ID}" \
  --no-fail-on-empty-changeset

distribution_id="$(output DistributionId)"

aws s3api put-bucket-policy \
  --bucket "$BUCKET" \
  --region "$BUCKET_REGION" \
  --policy "$(cat <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowCloudFrontRead",
      "Effect": "Allow",
      "Principal": { "Service": "cloudfront.amazonaws.com" },
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::${BUCKET}/*",
      "Condition": {
        "StringEquals": {
          "AWS:SourceArn": "arn:aws:cloudfront::${account_id}:distribution/${distribution_id}"
        }
      }
    }
  ]
}
EOF
)"

echo "Account: ${account_id}"
echo "Distribution: ${distribution_id}"
echo "Deploy role: $(output DeploymentRoleArn)"
echo "Put the distribution ID in hugo.toml and the account ID in the deploy workflow."
echo "Leave the MX and TXT records in hosted zone ${ZONE_ID} unchanged."
