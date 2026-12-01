# BonTech AWS WAF Security Monitoring

**Hands-on AWS cloud security engineering case study** | Region: `us-east-1` | Evidence: 30 Nov–1 Dec 2026

This repository documents an **implemented and tested** AWS security monitoring lab: a two-AZ VPC and application load balancer protected by a regional AWS WAF web ACL, with CloudWatch metrics, full WAF request logging, a security dashboard, a CloudWatch alarm, and an SNS email notification. It includes reproduce-by-console instructions, PowerShell commands, engineering decisions, charts, and an evidence ledger.

> **Evidence integrity:** Configuration and observed results are differentiated. SVG figures are **illustrations reconstructed from recorded results, not screenshots**. Screenshots exist in the companion evidence archive; their publication in this GitHub repository is not yet verified. Unrecovered resource IDs, exact EC2 user-data code, and original examination wording are **not invented**.

## Verified security outcome

- **Prevention:** `GET /api/status.json` against the BonTech ALB returned **HTTP/1.1 403 Forbidden**.
- **Rule correlation:** WAF sampled requests showed `BonTech-Block-API-Status`, URI `/api/status.json`, source `35.150.248.0` (US), action `BLOCK`, and a test event at **2026-12-01 03:24:03 UTC**.
- **Detection:** `BonTech-WAF-BlockedRequests-Alarm` transitioned **OK → ALARM** on a `BlockedRequests` datapoint of **1** for 03:24 UTC; state change timestamp **03:25:02 UTC**.
- **Notification:** AWS Notifications delivered an email corresponding to that CloudWatch alarm.
- **Investigation:** WAF sample and CloudWatch log records showed relevant request attributes.
- **Dashboard snapshot:** 83 total inspected requests, 72 allowed, 11 blocked, **13.3% blocked** over the selected dashboard time range; the figure is a recorded snapshot, **not a lifetime total**.

The blocked request’s timestamp and the alarm transition are **59 seconds apart**. This is a single measured test interval, not a service-level guarantee.

## Architecture

![BonTech AWS WAF monitoring architecture](architecture/bontech-architecture.svg)

**Traffic path:** tester → public ALB → associated AWS WAF web ACL (allow/block evaluation) → target group → EC2 application targets. **Telemetry path:** AWS WAF → CloudWatch WAFV2 metrics / CloudWatch Logs → alarm → SNS email → analyst; dashboard shows metric trends. WAF evaluates associated traffic at the ALB; the visualization is conceptual, not a packet-level sequence.

## Repository contents

| Path | Contents |
|---|---|
| [architecture/](architecture/bontech-architecture.svg) | Labeled security architecture SVG |
| [docs/IMPLEMENTATION.md](docs/IMPLEMENTATION.md) | Narrative build explanation and configuration rationale |
| [playbook/CONSOLE-PLAYBOOK.md](playbook/CONSOLE-PLAYBOOK.md) | Chronological click-by-click AWS Console recreation |
| [naming/RESOURCE-NAMING.md](naming/RESOURCE-NAMING.md) | Original naming register, CIDR plan, and unverified fields |
| [commands/POWERSHELL.md](commands/POWERSHELL.md) | Executed / example CLI commands, responses and troubleshooting |
| [testing/VALIDATION.md](testing/VALIDATION.md) | Test cases, WAF evidence, alarm correlation, known limitations |
| [evidence/EVIDENCE-INDEX.md](evidence/EVIDENCE-INDEX.md) | Screen evidence inventory, what is verified and not yet uploaded |
| [graphs/traffic-summary.svg](graphs/traffic-summary.svg) | Dashboard snapshot chart (illustrative from recorded values) |
| [graphs/incident-timeline.svg](graphs/incident-timeline.svg) | Test-to-alarm timing illustration |

## Downloadable repository PDFs

The repository also contains standalone text-based PDFs generated from the reference documents:

- [Implementation report (PDF)](documentation/BonTech_WAF_Implementation_Report.pdf)
- [AWS Console playbook (PDF)](documentation/BonTech_WAF_Console_Playbook.pdf)
- [Naming conventions (PDF)](documentation/BonTech_WAF_Naming_Conventions.pdf)
- [Validation and evidence guide (PDF)](documentation/BonTech_WAF_Validation_Evidence.pdf)

The **separate companion ZIP** contains richer, illustrated PDFs and **nine genuine project screenshots** for the owner to review before sharing publicly. Those original screenshot images are deliberately **not** in the public GitHub repository because their account-level metadata needs a privacy review.

## Reusable example assets

- [Authorized low-volume PowerShell WAF test](scripts/test-waf.ps1) - reconstructed example, not the originally executed one-line command.
- [Ubuntu Apache user-data example](scripts/bootstrap-example.sh) - optional replay example, **not** claimed to be original historical EC2 bootstrapping code.
- [Custom URI rule JSON example](configs/waf-rule-example.json) - explanatory template; the `_evidence_status` field must be removed before calling AWS APIs.
- [Observed traffic counts (CSV)](evidence/observed-dashboard-snapshot.csv) and [correlated incident timestamps (CSV)](evidence/incident-correlation.csv).

## Verified naming highlights

`BonTech-WAF-Troubleshooting-VPC` | `BonTech-WAF-IGW` | `BonTech-WAF-Public-RT` | `BonTech-WAF-Private-RT` | `BonTech-WAF-NAT-GW` | `BonTech-WAF-ALB-SG` | `BonTech-WAF-EC2-SG` | `BonTech-WAF-EC2-A` / `-B` | `BonTech-WAF-TG` | `BonTech-WAF-ALB` | `BonTech-WAF-WebACL` | `BonTech-Block-API-Status` | `aws-waf-logs-BonTech-WAF-WebACL` | `BonTech-Security-Monitoring-Dashboard` | `BonTech-WAF-BlockedRequests-Alarm` | `BonTechWAFSecurityAlert`.

VPC CIDR: `10.30.0.0/16`. Public A/B: `10.30.1.0/24`, `10.30.2.0/24`. Private A/B: `10.30.3.0/24`, `10.30.4.0/24`. See naming register for the distinction between captured original names and suggested reconstruction.

## Safety and scope

Lab configuration is for resources owned by the operator. Restrict EC2 ingress to the ALB security group; do not expose the application instance directly to the internet. The ALB demonstration used HTTP:80, which is **not a production best practice**; production use requires HTTPS:443 with an ACM certificate and a secure redirect policy. Avoid uploading credentials, AWS IDs, tokens, sensitive traffic headers or private IP inventories without review. The test proves WAF blocking and notification; it does **not** prove that an identified foreign IP was malicious or that automated remediation ran.

## Quick replay

1. Build and validate networking, security groups, EC2, target group and ALB per the [console playbook](playbook/CONSOLE-PLAYBOOK.md).
2. Associate a regional WAF web ACL to the ALB and configure an **exact-match URI path** `/api/status.json` with action **Block**.
3. Enable sampling and WAF logging to `aws-waf-logs-BonTech-WAF-WebACL` (configured retention: **5 days**).
4. Configure CloudWatch Alarm `BlockedRequests >= 1` over a **60-second** period; target a confirmed SNS email subscription.
5. Execute the [PowerShell test](commands/POWERSHELL.md) from an authorized test host, verify HTTP 403 and correlate WAF log/sample timestamps and alarm email.
6. Review your billing and delete unneeded ALB, NAT gateway, EC2, CloudWatch Logs and other chargeable resources.

## What's next (optional, not part of the demonstrated test)

Structured Logs Insights incident reports, automated remediation with a Lambda runbook, managed WAF rule groups, HTTPS deployment, alarm tuning and infrastructure-as-code can be developed as separate enhancements.

---
**BonTech Labs — documented from the user's hands-on AWS Console, PowerShell and CloudWatch evidence.**
