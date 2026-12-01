# Exact naming convention register

## Principle
Use `BonTech-WAF-<Function>[-AZ]` for WAF project AWS resources. The exact names below were recovered from this project's conversations and screenshots. Where an actual AWS name was not preserved, the value is **unverified** and must not be confused with a newly invented original.

| Section | Recorded name | Settings / purpose | Confidence |
|---|---|---|---|
| AWS Region | `us-east-1` | N. Virginia | Verified |
| VPC | `BonTech-WAF-Troubleshooting-VPC` | `10.30.0.0/16` | Recovered |
| Public subnet A | `BonTech-Public-A` | `10.30.1.0/24` | Recovered |
| Public subnet B | `BonTech-Public-B` | `10.30.2.0/24` | Recovered |
| Private subnet A | `BonTech-Private-A` | `10.30.3.0/24` | Recovered |
| Private subnet B | `BonTech-Private-B` | `10.30.4.0/24` | Recovered |
| Internet gateway | `BonTech-WAF-IGW` | Public subnet internet routing | Recovered |
| Public route table | `BonTech-WAF-Public-RT` | `0.0.0.0/0` → IGW (replay intent) | Recovered |
| Private route table | `BonTech-WAF-Private-RT` | Default private egress via NAT (replay intent) | Recovered |
| NAT gateway | `BonTech-WAF-NAT-GW` | Private outbound traffic | Recovered |
| ALB security group | `BonTech-WAF-ALB-SG` | Front-end inbound HTTP lab traffic | Recovered |
| EC2 security group | `BonTech-WAF-EC2-SG` | App traffic from ALB SG | Recovered |
| EC2 A | `BonTech-WAF-EC2-A` | Application instance | Recovered |
| EC2 B | `BonTech-WAF-EC2-B` | Application instance | Recovered |
| Target group | `BonTech-WAF-TG` | ALB target routing | Recovered |
| Application Load Balancer | `BonTech-WAF-ALB` | Public front end | Verified |
| Web ACL | `BonTech-WAF-WebACL` | Regional WAF associated with ALB | Verified |
| WAF rule | `BonTech-Block-API-Status` | Exact URI `/api/status.json` → BLOCK | Verified |
| WAF logs | `aws-waf-logs-BonTech-WAF-WebACL` | CloudWatch Log Group, 5-day retention | Verified |
| CloudWatch alarm | `BonTech-WAF-BlockedRequests-Alarm` | BlockedRequests >=1 / 1 minute | Verified |
| CloudWatch dashboard | `BonTech-Security-Monitoring-Dashboard` | Monitoring widgets | Verified |
| SNS topic | `BonTechWAFSecurityAlert` | Security notifications | Recovered |
| Legacy separate alarm | `BonTech-Rejected-Traffic-Alarm` | Earlier alarm: Insufficient data | Verified present; unrelated test |
| ALB observed DNS | `bontech-waf-alb-200816767.us-east-1.elb.amazonaws.com` | Test endpoint, may be temporary | Verified test |

## Metric widget titles (observed)
- `BonTech WAF - Allowed vs Blocked Traffic`
- `BonTech WAF - Total Incoming Requests`
- `BonTech WAF - Total Blocked Requests`
- `BonTech WAF - Total Allowed Requests`
- `BonTech WAF - Blocked Request Percentage`
- `BonTech WAF - Security Alarm Status`

## Important exclusions
Do **not** replace a missing name with a resource from **BonTech Project 3** (`BonTech-Project3-VPC`, `BonTech-App-TG`, `BonTech-Project3-ALB`) or the separate Cognito WAF lab (`BonTech-Cognito-WAF`, `BonTech-Block-France`). These are different projects.

## Details not yet evidenced verbatim
Exact subnet IDs, all resource IDs, actual EC2 AMI/instance types, exact cloud-init/user-data, precise EC2 placement and health-check configuration, original WAF Web ACL default action, metric missing-data behavior, exact SNS email address and original test question. Check AWS screenshots/configuration before asserting these details.
