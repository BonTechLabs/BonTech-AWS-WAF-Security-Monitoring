# BonTech AWS WAF console playbook (click-by-click)

**Purpose:** Re-create the documented lab. **Evidence labels:** **Original** = name/setting observed in records; **Replay** = console procedure offered for reproducibility, not proof that every historical click was captured. AWS Console labels can change.

### 0. Prerequisites
1. AWS Console → region selector → **US East (N. Virginia)** / `us-east-1`.
2. Confirm IAM permissions for VPC, EC2, ELB, WAFv2, CloudWatch Logs, CloudWatch, and SNS. Set a budget. Lab will incur potential EC2, ALB, NAT, and logs charges.

### 1. Create VPC (**Original name/CIDR**)
1. Search **VPC** → **Your VPCs** → **Create VPC**.
2. Choose **VPC only** if creating each named resource manually; Name tag: **BonTech-WAF-Troubleshooting-VPC**; IPv4 CIDR: **10.30.0.0/16**; IPv6 optional/none for IPv4 replay.
3. Click **Create VPC**; verify State **Available**. The exact wizard mode originally used is not recovered.

### 2. Create subnets (**Original plan**)
1. VPC → **Subnets** → **Create subnet**; select the VPC.
2. Add `BonTech-Public-A`, AZ A, `10.30.1.0/24`; `BonTech-Public-B`, distinct AZ B, `10.30.2.0/24`.
3. Add `BonTech-Private-A`, AZ A, `10.30.3.0/24`; `BonTech-Private-B`, AZ B, `10.30.4.0/24`. AWS exact AZ letter can vary by account, so verify distinct physical AZs.
4. Click **Create subnet**. For the two public subnets, use **Actions → Edit subnet settings → Enable auto-assign public IPv4 address** where needed; this setting is not a substitute for IGW routing.

### 3. IGW, route tables, NAT (**Original names; associations must be checked**)
1. VPC → **Internet gateways** → **Create internet gateway** → Name `BonTech-WAF-IGW` → **Create** → **Actions → Attach to VPC**.
2. VPC → **Route tables** → **Create route table** → Name `BonTech-WAF-Public-RT` → select VPC → **Create**. **Routes → Edit routes → Add route**: `0.0.0.0/0` → Internet Gateway above → **Save**. **Subnet associations → Edit** → select both public subnets.
3. VPC → **NAT gateways** → **Create NAT gateway** → Name `BonTech-WAF-NAT-GW` → place in one **public** subnet; choose **Public** connectivity; assign an Elastic IP; click **Create**. Wait for **Available**. This is a single-NAT lab and introduces an AZ dependency.
4. **Route tables → Create route table** `BonTech-WAF-Private-RT` → VPC. **Routes → Edit routes → Add route** `0.0.0.0/0` → NAT gateway → **Save**. **Subnet associations** → select both private subnets. Confirm the actual associations on the AWS account; this guide is a replay template, not a captured configuration dump.

### 4. Security groups (**Original names**)
1. EC2 → **Security Groups → Create security group**: `BonTech-WAF-ALB-SG` in the VPC. Lab ingress **HTTP TCP/80** from authorized internet clients (for general internet-facing ALB this may be `0.0.0.0/0`); egress to application SG / targets per needed protocol. Production: HTTPS 443.
2. Create `BonTech-WAF-EC2-SG` in same VPC. Inbound **HTTP TCP/80** with **Source = BonTech-WAF-ALB-SG**, **not** open world-wide; for management prefer Session Manager and no SSH exposure.
3. Validate both groups belong to the same VPC. Exact original rule sets may have included additional entries and must be audited rather than assumed.

### 5. EC2 application targets (**Original names; bootstrap not recovered**)
1. EC2 → **Instances → Launch instances**. Name `BonTech-WAF-EC2-A`; choose an approved Linux AMI and instance size; select the correct private subnet/VPC, **BonTech-WAF-EC2-SG**, IAM role supporting SSM as needed.
2. In **Advanced details → User data**, configure a reproducible HTTP server that serves `/api/status.json`; the original script is **not recovered** and must not be presented as verbatim. Ensure the application actually listens on target port 80.
3. Repeat for `BonTech-WAF-EC2-B` in another AZ/private subnet. Verify target security group rules, network connectivity, outbound software installation access (NAT), and application response from inside the VPC.

### 6. Target group and ALB (**Original names**)
1. EC2 → **Target Groups → Create target group** → Target type **Instances** → name **BonTech-WAF-TG** → HTTP, port 80 → choose VPC.
2. Set an application-valid health check path, **verify the target group health-check setting in the actual environment** (earlier project discussion mentioned `/api/status.json`, but do not rely on that as a verified final health check path). Register both healthy EC2 targets and create.
3. EC2 → **Load Balancers → Create load balancer → Application Load Balancer**. Name **BonTech-WAF-ALB**; **Internet-facing**, IPv4; select two public subnets in separate AZs; choose **BonTech-WAF-ALB-SG**.
4. Listener **HTTP:80** → default action **Forward** to **BonTech-WAF-TG** → **Create**. Check target health and response before WAF blocking. Note the observed lab endpoint in commands; it may no longer resolve when lab is deleted.

### 7. AWS WAF (**Original names/rule settings**)
1. Search **WAF & Shield** → **Protection packs (web ACLs)** → **Create protection pack (web ACL)**.
2. Select regional scope **US East (N. Virginia)**; enter **BonTech-WAF-WebACL**, associate the **BonTech-WAF-ALB** resource.
3. **Add custom rule** → rule name **BonTech-Block-API-Status** → inspect **URI path**; match type **Exactly matches string**; string `/api/status.json`; text transformation **None**; action **Block**.
4. Set **If a request = matches the statement**, not its inverse. This was the crucial real troubleshooting correction after initial failed blocking.
5. Turn on relevant rule metrics and sampled requests, save/confirm web ACL association, test endpoint from browser or PowerShell, and expect **403**.

### 8. CloudWatch log group and WAF logging (**Original**)
1. CloudWatch → **Logs → Log management → Create log group** → name **aws-waf-logs-BonTech-WAF-WebACL** → retention **5 days** → Create.
2. WAF → select **BonTech-WAF-WebACL** → **Logging & metrics / Configure logging** → **Enable logging** → destination **Amazon CloudWatch Logs** → log group above → **Save**.
3. Confirm WAF logging **Enabled** and sampled requests **Enabled**. Filters/redaction are policy-specific; do not silently omit sensitive headers in production.

### 9. SNS email notification (**Original topic**)
1. Search **SNS** → **Topics → Create topic** → Standard → name `BonTechWAFSecurityAlert`.
2. **Create subscription** → protocol **Email**, endpoint your authorized analyst email → Create. Open confirmation email and click the subscription confirmation link.
3. Verify the subscription is **Confirmed**, never store the address publicly.

### 10. CloudWatch alarm (**Original name and tested settings**)
1. CloudWatch → **Alarms → Create alarm → Select metric → WAFV2 → Region, Rule, WebACL**; pick **BlockedRequests** for WebACL `BonTech-WAF-WebACL` / rule `BonTech-Block-API-Status`. Prefer the dimension matching the test scenario.
2. Statistic **Sum**, period **1 minute**; threshold **Static**, **Greater/Equal**, value **1**, **1 of 1** datapoints.
3. Action **In alarm → Send notification to SNS topic BonTechWAFSecurityAlert**.
4. Name **BonTech-WAF-BlockedRequests-Alarm** → **Create alarm**. Alarm actions must be enabled. Missing-data behavior should be reviewed explicitly; historical setting was not captured.

### 11. CloudWatch security dashboard (**Original**)
1. CloudWatch → **Dashboards → Create dashboard** → **BonTech-Security-Monitoring-Dashboard**.
2. **Add widget → Metrics → Line** with **AllowedRequests** and **BlockedRequests**, same WebACL; **Sum** and chosen period; title **BonTech WAF - Allowed vs Blocked Traffic**.
3. **Add widget → Metrics → Number**; use math expression `SUM(METRICS())` with appropriately selected WebACL allow/block metrics for incoming requests; title **BonTech WAF - Total Incoming Requests**. Avoid accidentally selecting a Cognito web ACL metric.
4. Add **Number** widget for **BlockedRequests**, title **BonTech WAF - Total Blocked Requests**. Add separate **Number** for **AllowedRequests**, title **BonTech WAF - Total Allowed Requests**.
5. Add a math widget titled **BonTech WAF - Blocked Request Percentage**. For `m1=AllowedRequests`, `m2=BlockedRequests`, expression `100*m2/(m1+m2)`; display only expression `e1`. Confirm same WebACL/time window and check zero denominator handling. Use correct **Time range value** for aggregate snapshots, not only **Latest value**.
6. Add **Alarms → Alarm status** widget, select `BonTech-WAF-BlockedRequests-Alarm`, title **BonTech WAF - Security Alarm Status**.
7. **Save dashboard** explicitly (Autosave was Off). After adding or resizing widgets, save again.

### 12. PowerShell test and investigation (**Executed**)
1. Open Windows PowerShell normally (administrator privileges **not required**).
2. Run `curl.exe -i "http://bontech-waf-alb-200816767.us-east-1.elb.amazonaws.com/api/status.json"`.
3. Record `HTTP/1.1 403 Forbidden`. If using literal `YOUR-APPLICATION-URL`, curl reports `Could not resolve host` because it was a placeholder.
4. In WAF → WebACL → **Sampled requests** → metric dropdown **BonTech-Block-API-Status** → look for URI, IP and **BLOCK**; screenshot showed the matching event at **22:24:03 GMT-05:00**.
5. CloudWatch → **Alarms** → alarm above → **History**; review **OK -> ALARM** and one-minute datapoint. Confirm an SNS email at **03:25:02 UTC**.
6. CloudWatch → **Logs → Log Analytics / Logs Insights** → select log group `aws-waf-logs-BonTech-WAF-WebACL`, set a time range including the test, and run the read-only query from `commands/POWERSHELL.md`.
7. Verify dashboards may show rolling-window differences; do not interpret a single latest-period value as the three-hour total.

### 13. Decommission
1. Preserve sanitized evidence, terminate unnecessary instances, ALB, NAT/EIP, and logging resources after use.
2. Check AWS Billing and Cost Explorer; delete only resources created for this lab, never shared production dependencies.
