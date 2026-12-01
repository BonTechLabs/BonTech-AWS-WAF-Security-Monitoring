# Evidence ledger and screenshot publication status

The user supplied original AWS Console / PowerShell screenshots during construction. **This GitHub repository currently contains narrative evidence summaries and drawn SVG illustrations; it does not claim the originals have been pushed as screenshots.** A separate downloadable evidence archive was prepared from the screenshot files available in the ChatGPT workspace. Review and manually upload the sanitized originals under `evidence/screenshots/` if needed.

| Evidence group | What captured images demonstrate | Status |
|---|---|---|
| VPC, subnet, route and NAT setup | Historical build screenshots from Nov 2026; exact names/CIDRs recovered from conversation | Source images available locally; GitHub image upload pending |
| ALB / target configuration | Web ACL associated with internet-facing ALB, custom URI block rule | Config/result described; image upload pending |
| WAF rule fix | `If a request matches the statement` and exact URI rule; browser HTTP 403 | Screenshot recorded; image upload pending |
| WAF logging | Log group creation; retention 5 days; logging enabled confirmation | Screenshot recorded; image upload pending |
| Logs Insights | Blocked requests by IP/country/URI and ALLOW/BLOCK actions | Screenshot recorded; image upload pending |
| CloudWatch dashboard | Widgets, traffic charts and recorded values 83/72/11/13.3% | Screenshot recorded; image upload pending |
| PowerShell HTTP response | `curl.exe -i` returned HTTP 403 at 03:24:03 UTC | Screenshot recorded; image upload pending |
| CloudWatch alarm email | `OK -> ALARM` at 03:25:02 UTC, threshold 1 | Screenshot recorded; image upload pending |
| WAF sampled requests | `BonTech-Block-API-Status`, source US IP, BLOCK on `/api/status.json` | Screenshot recorded; image upload pending |

## Illustration vs. observed screenshot
The images in `graphs/` and `architecture/` are **SVG reconstructions**. They contain grounded labels and chart values, but must never be presented as screen captures or as continuous, directly sampled traffic telemetry.

## Privacy and safety review before public upload
Images may reveal AWS account IDs, usernames, email addresses, ALB DNS, public IPs, internal account identifiers and possibly application details. Crop/redact non-essential identifiers and avoid publishing authentication details. Keep originals as private archives if unsure. **Do not fabricate a screenshot** to fill a missing step.

## Chart interpretation note
Recorded dashboard screenshot: `Total incoming=83`, `Allowed=72`, `Blocked=11`, `Blocked percent=13.3%`. The drawn graph uses these values as **a one-time snapshot**, not a line chart of observed per-minute measurements.
