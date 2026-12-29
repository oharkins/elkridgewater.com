# Hosted zone and mail

The public hosted zone is `Z00255081MZG0VX12GNJP`. The domain is already delegated to that zone’s Route 53 nameservers. Do not create a second hosted zone for `elkridgewater.com`. A second zone would get different nameservers and would not be the zone the registrar is using.

The zone already contains:

- MX `10 mail.postale.io.`
- TXT `v=spf1 mx ~all`

Website setup adds alias records for the apex and `www`. It does not replace the record set of the zone. Leave MX and TXT unchanged.

At the time hosting was added, the zone had no apex or `www` A record. `www.elkridgewater.com` did not resolve.
