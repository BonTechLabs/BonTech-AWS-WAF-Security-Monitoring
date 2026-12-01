# Validation and incident investigation

## Verified findings from captured project screens

| ID | Control / test | Evidence | Outcome |
|---|---|---|---|
| T01 | WAF API path rule | Rule editor: URI path `/api/status.json`, exact string, request matches statement, Block | Configured |
| T02 | Negative HTTP response | PowerShell `curl.exe -i` response **HTTP/1.1 403 Forbidden** on 2026-12-01 03:24:03 UTC | PASS |
| T03 | Full request logging | WAF Configure Logging success banner; CloudWatch group `aws-waf-logs-BonTech-WAF-WebACL`; log events present | PASS |
| T04 | Rule-source correlation | WAF sampled request at 22:24:03 GMT-05 from `35.150.248.0` / US, `/api/status.json`, BLOCK | PASS |
| T05 | Alarm | Datapoint 1.0 at 03:24:00 UTC; alarm `OK -> ALARM` at 03:25:02 UTC | PASS |
| T06 | SNS notification | AWS Notifications email received with matching alarm name / threshold | PASS |
| T07 | Dashboard | Recorded snapshot 83 total, 72 allow, 11 block, 13.3% blocked | PASS, time-range specific |
| T08 | Automatic block/deny and automated remediation | WAF block demonstrated; no independent automated remediation action shown | PREVENTION PASS / REMEDIATION NOT TESTED |
| T09 | Foreign-source sample | `45.91.64.10` shown as `RU`, request `/`, BLOCK | OBSERVED, intent unknown |

## Cross-correlation

1. The authorized test made an HTTP request at **Tue, 01 Dec 2026 03:24:03 GMT**.
2. The web ACL’s `BonTech-Block-API-Status` sample at **Mon Nov 30 2026 22:24:03 GMT-05** is the same instant.
3. CloudWatch recorded a blocked-request datapoint in minute **03:24 UTC**.
4. CloudWatch alarm transitioned to ALARM at **03:25:02 UTC**. Elapsed time request → alarm = **59 seconds**.
5. AWS Notifications email shows alarm name, state change, period and threshold.

## What the data does **not** prove
- A **403** alone does not prove WAF caused it. WAF logs/sample + rule correlation add evidence.
- A source in Russia is not evidence of an attack without further investigation.
- Sampled requests are **not** exhaustive traffic logs.
- Dashboard values from a rolling interval cannot be compared as if permanent cumulative totals.
- SNS email received is **not** proof that a Lambda remediation routine ran.
- This lab used HTTP 80; it is not a TLS deployment.

## Follow-up incident playbook (optional)
Open WAF Web ACL → Sampled requests → select `BonTech-Block-API-Status` → inspect `BLOCK` rows. For complete event detail open CloudWatch Logs / Log Analytics, select correct log group/time window, filter `action="BLOCK"`, then correlate `httpRequest.clientIp`, `country`, `uri`, `terminatingRuleId`, request ID where present, and timestamp. Preserve screenshots. Escalate suspicious patterns only with corroborating context.
