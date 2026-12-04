# GuardDuty

GuardDuty was already enabled in this account and region (detector created in September 2025, findings published every six hours). This project uses that detector and does not manage it with Terraform, because disabling or deleting it during cleanup would remove protection that existed before the lab.

## Findings

| Finding | Severity | Real or sample |
|---|---|---|
| `Stealth:S3/ServerAccessLoggingDisabled` | 2.0 (low) | **Real**, from October 2026. Server access logging was turned off on a `cf-templates-...` bucket, which CloudFormation creates automatically for console template uploads. Unrelated to this lab and very likely benign. |
| `UnauthorizedAccess:EC2/SSHBruteForce` | 2.0 (low) | **Sample** |
| `Recon:EC2/PortProbeUnprotectedPort` | 2.0 (low) | **Sample** |
| `CryptoCurrency:EC2/BitcoinTool.B!DNS` | 8.0 (high) | **Sample** |

The samples were generated to show what findings for an internet-facing EC2 host would look like:

```bash
aws guardduty create-sample-findings --region eu-west-1 \
  --detector-id DETECTOR_ID \
  --finding-types 'UnauthorizedAccess:EC2/SSHBruteForce' 'Recon:EC2/PortProbeUnprotectedPort' 'CryptoCurrency:EC2/BitcoinTool.B!DNS'
```

Use single quotes: in double quotes, bash treats `!DNS` as history expansion and does not run the command.

Sample findings refer to the non-existent instance `i-99999999`, are titled `[SAMPLE]` in the console, and carry `"sample": true` in `Service.AdditionalInfo`. Evidence is in `../../evidence/aws/`.

## Cleanup

Archive the three sample findings after review so they do not appear as active findings for other users of the account. Leave the detector enabled.
