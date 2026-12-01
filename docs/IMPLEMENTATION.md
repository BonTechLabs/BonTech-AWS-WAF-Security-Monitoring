# End-to-end implementation: BonTech AWS WAF Security Monitoring

## Objective and scope
The project began as an AWS security troubleshooting and protective-monitoring exercise. The practical objective was to build a working application path, enforce a rule on a sensitive API route, observe traffic with AWS WAF and CloudWatch, alert an analyst when a request is blocked, and investigate the event using recorded evidence. The actual captured implementation includes the VPC, subnets and routing, EC2 targets behind an ALB, WAF Web ACL, CloudWatch Logs, metric alarm, SNS email and monitoring dashboard. This implementation is distinct from the separate **Amazon Cognito + geolocation WAF + Lambda pre-sign-up** lab and from the separate BonTech Project 3.

## Phase 1 — Network foundation
The project was performed in AWS US East (N. Virginia), `us-east-1`. The VPC was named `BonTech-WAF-Troubleshooting-VPC` with `10.30.0.0/16`. Four non-overlapping /24 subnets were planned across two Availability Zones: `BonTech-Public-A` `10.30.1.0/24`, `BonTech-Public-B` `10.30.2.0/24`, `BonTech-Private-A` `10.30.3.0/24`, `BonTech-Private-B` `10.30.4.0/24`. The public route table `BonTech-WAF-Public-RT` provided a default route via `BonTech-WAF-IGW`; private routing used `BonTech-WAF-Private-RT` and a NAT gateway `BonTech-WAF-NAT-GW` for intended private outbound connectivity. Exact subnets/route associations for every EC2 instance are not fully established by the saved source evidence; the playbook marks validation requirements rather than inventing those outcomes.

Two public subnets accommodate an internet-facing Application Load Balancer across zones, while private subnets provide a place for application instances without direct inbound internet exposure. The Internet Gateway enables public internet routing; NAT offers outbound-only IPv4 connectivity when properly connected and routed. A single NAT gateway can create an Availability Zone dependency and cross-zone data charges; multi-AZ NAT is a production resiliency improvement.

## Phase 2 — Instance and network security
The front-end security group was `BonTech-WAF-ALB-SG`; the back-end security group was `BonTech-WAF-EC2-SG`. The intended least-privilege relationship is inbound TCP/80 on the ALB for this HTTP lab, and inbound TCP/80 to EC2 only from the ALB security group. The documented EC2 names are `BonTech-WAF-EC2-A` and `BonTech-WAF-EC2-B`. These were application servers; they were not individual load balancers. Instance-type, AMI, exact user-data script and resource IDs are not fully recoverable here, so this archive does not pretend to contain the exact bootstrap code executed. For recreation, use a simple authorized HTTP server that responds to `/api/status.json` and verify it works through the ALB **before** enabling the blocking rule.

## Phase 3 — Application Load Balancer and target group
Target group `BonTech-WAF-TG` was built to route web requests to the application targets. The ALB was named `BonTech-WAF-ALB`. The lab used an HTTP listener on port 80. Verify the target group's configured health-check path and that health checks succeed; a path actively blocked by WAF can be difficult to interpret when troubleshooting. The user tested a path `/api/status.json`; avoid claiming the target-health-check path is verified without consulting target group settings. The actual observed ALB DNS name was `bontech-waf-alb-200816767.us-east-1.elb.amazonaws.com` (this is a public testing endpoint, not a secret, but review before reusing).

## Phase 4 — AWS WAF preventive control
A regional web ACL `BonTech-WAF-WebACL` protected the ALB. The custom rule `BonTech-Block-API-Status` matched the request **URI path** when the path **exactly matches string** `/api/status.json`, with text transformation **None** and action **Block**. A configuration error was discovered when the request-match logic was not set to **matches the statement**; after correcting it, the browser and PowerShell tests returned HTTP 403. Set a deliberate default action according to the application policy; the observed sample includes allowed requests and blocked requests.

A test from a US-geolocated IP was blocked because the rule matched the path, **not because the country was US**. A separate foreign IP also appeared in sampled requests, but the screenshot alone cannot establish its intent.

## Phase 5 — Monitoring and telemetry
WAF request logging was enabled for the web ACL with destination type **Amazon CloudWatch Logs** and group `aws-waf-logs-BonTech-WAF-WebACL`; the group used **5-day retention**. WAF sampled requests were enabled. The WAFV2 metrics `AllowedRequests` and `BlockedRequests` were graphed using the appropriate web ACL dimensions and **Sum** statistic. A CloudWatch dashboard `BonTech-Security-Monitoring-Dashboard` was saved with line and number widgets showing allowed vs. blocked activity, incoming requests, blocked requests, allowed requests, percentage and alarm status.

The original percentage math expression used `100*m2/(m1+m2)` where `m1 = AllowedRequests`, `m2 = BlockedRequests`. WAF percentage displays depend on evaluation window and aggregation; for total-over-range counts, use comparable sums over the same time range and periods, and ensure that inputs refer to **the same web ACL**. A Number widget showing **Latest value** can differ from an entire-range total; the final screenshots show totals after setting **Time range value** as appropriate.

## Phase 6 — Alerting
SNS topic `BonTechWAFSecurityAlert` was configured with an email subscription, which was confirmed. CloudWatch alarm `BonTech-WAF-BlockedRequests-Alarm` was created on the WAF `BlockedRequests` metric with threshold **>= 1** over a **1-minute** period (1 of 1 datapoints). The alarm actions were enabled and delivered an AWS Notifications email. A second, older alarm `BonTech-Rejected-Traffic-Alarm` appeared as **Insufficient data** and is separate from the validated WAF alarm.

## Phase 7 — Testing, observation and analysis
PowerShell 5.1 used `curl.exe -i "http://bontech-waf-alb-200816767.us-east-1.elb.amazonaws.com/api/status.json"`. The server returned `HTTP/1.1 403 Forbidden` with `Server: awselb/2.0`, recorded at **2026-12-01 03:24:03 GMT**. The previous attempted command used the literal `YOUR-APPLICATION-URL` placeholder, resulting in curl error (6) and no AWS request; replacing it with the actual ALB hostname fixed the issue.

The SNS email reported `OK -> ALARM` at **2026-12-01 03:25:02 UTC**, because the datapoint at **03:24:00 UTC** was 1.0 and met the threshold >=1. The WAF sampled request list recorded a blocked request on the same endpoint at **2026-11-30 22:24:03 GMT-05:00** (same instant). Thus a **59-second** observed request-to-alarm interval is supported by the screenshots. Notification delivery time was observed, but end-to-end email latency was not rigorously benchmarked.

The dashboard later displayed 83 incoming, 72 allowed, 11 blocked and **13.3%** blocked, consistent with `11/83*100` rounded to one decimal. Those values are a **three-hour snapshot** and are not a proof of monotonic traffic counters. One more allowed request appeared while the alarm was in ALARM; do not assume the dashboard’s blocked counter must increase with every alarm state change because the chart time ranges, metric periods and publishing/evaluation intervals may differ.

## Phase 8 — Investigation
WAF sampling isolated the custom blocking metric, client IP `35.150.248.0`, country `US`, URI `/api/status.json`, action `BLOCK`, with an entry matching the test timestamp. Earlier CloudWatch Logs Insights investigations successfully filtered for `action = "BLOCK"`, counted blocked requests by source IP/country and URI, and grouped overall requests by action. A separate sample showed `45.91.64.10` labeled RU requesting `/`; no maliciousness determination was made.

## Outcome and limitations
The lab demonstrates access denial, request inspection, WAF logging, CloudWatch metric and dashboard configuration, a threshold alarm, SNS email delivery and event correlation. It **does not** establish automated remediation or production-grade HTTPS. The exact source exercise and the original bootstrapping code need to be reattached before being claimed as a verbatim reconstruction.

## Review questions with model answers
**Why separate ALB and EC2 security groups?** To keep public ingress confined to the ALB while allowing EC2 app ports only from the ALB SG.  
**Why an Internet Gateway plus NAT?** An IGW supplies the public internet path; NAT offers controlled outbound IPv4 for private hosts without inbound sessions initiated from the internet.  
**Why CloudWatch as well as WAF?** WAF prevents matching requests; CloudWatch detects and presents traffic trends and alarm conditions.  
**Why use Sum for request counts?** To count observed requests within metric periods rather than average individual periods.  
**Why is a 403 not enough to prove the full security system?** It shows a denial but not which rule caused it, whether logging succeeded or whether alarms/notifications fired.  
**Why investigate sampled requests?** They reveal which path/rule/source/action was involved and support distinguishing controlled tests from unexplained traffic.

## Cleanup and security
Remove the lab when not in use: ALB, NAT gateway, EC2, Elastic IPs, logging, CloudWatch alarms and other chargeable resources. Use least-privilege IAM and never commit credentials. For production, use HTTPS, multi-AZ resilience, minimum-required ingress, log retention review, redaction, alarm tuning and change control.
