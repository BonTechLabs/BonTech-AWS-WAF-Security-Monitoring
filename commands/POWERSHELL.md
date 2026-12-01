# Commands, expressions and reproducible read-only investigations

## 1. Observed PowerShell request (EXECUTED; result VERIFIED)
Open PowerShell 5.1 as a standard user (no elevation necessary).

```powershell
curl.exe -i "http://bontech-waf-alb-200816767.us-east-1.elb.amazonaws.com/api/status.json"
```

Observed excerpt at **2026-12-01 03:24:03 GMT**:
```text
HTTP/1.1 403 Forbidden
Server: awselb/2.0
Date: Tue, 01 Dec 2026 03:24:03 GMT
Content-Type: text/html
Content-Length: 118
```

This exact hostname was observed during the lab. It is not guaranteed to remain live.

## 2. Troubleshooting failure (EXECUTED)
```powershell
curl.exe -i "YOUR-APPLICATION-URL/api/status"
```
Actual response: `curl: (6) Could not resolve host: YOUR-APPLICATION-URL`. The literal placeholder was not DNS-resolvable. Replace **the whole example host** with the actual DNS name of your own ALB, use the exact actual URI `/api/status.json`, and specify `http://` for this lab.

## 3. Read-only CloudWatch Logs Insights query (USED IN LAB)
Select **CloudWatch → Logs → Log Analytics → group aws-waf-logs-BonTech-WAF-WebACL**. The previous log analytics UI automatically inserted a `SOURCE ... START=-1h END=0s` line; in the classic editor select the log group and run the following pipeline only:

```sql
fields @timestamp, httpRequest.clientIp, httpRequest.country, httpRequest.uri,
       httpRequest.httpMethod, terminatingRuleId, action
| filter action = "BLOCK"
| sort @timestamp desc
| limit 20
```

Observed results: two blocked requests from the same US IP during one selected hourly window, `/api/status.json`, rule `BonTech-Block-API-Status`. This result is time-window-specific, not a permanent count.

### Aggregation: blocked source IP and country (USED)
```sql
fields httpRequest.clientIp, httpRequest.country
| filter action = "BLOCK"
| stats count(*) as BlockedRequests by httpRequest.clientIp, httpRequest.country
| sort BlockedRequests desc
| limit 10
```

### Aggregation: blocked URI (USED)
```sql
fields httpRequest.uri
| filter action = "BLOCK"
| stats count(*) as BlockedRequests by httpRequest.uri
| sort BlockedRequests desc
| limit 10
```

### Aggregation: traffic by action (USED)
```sql
fields action
| stats count(*) as TotalRequests by action
| sort TotalRequests desc
```

Observed one-hour query snapshot: `ALLOW=4`, `BLOCK=2`. Separate from the dashboard's three-hour snapshot.

## 4. CloudWatch metric math (OBSERVED dashboard)
On **Graphed metrics**, set both input metrics to **WAFV2 → same Region/WebACL**, statistic **Sum**:
- `m1 = AllowedRequests`
- `m2 = BlockedRequests`

Total incoming (example math shown in the lab):
```text
SUM(METRICS())
```
This only equals total allowed+blocked if exactly those two correctly dimensioned metrics are selected. For clarity, `m1+m2` expresses the same intent when only these inputs exist.

Blocked percentage:
```text
100*m2/(m1+m2)
```

The verified dashboard snapshot is `11 / (72+11) * 100 = 13.253...`, shown as **13.3%**. When the denominator is zero, math expressions may show missing data; use a guarded expression for reusable production dashboards.

## 5. Controlled, low-volume optional replay (EXAMPLE ONLY; NOT claimed executed)
```powershell
$url = "http://YOUR-OWN-ALB-DNS/api/status.json"
1..3 | ForEach-Object {
    curl.exe -s -o NUL -w "HTTP %{http_code}`n" $url
    Start-Sleep -Seconds 2
}
```

Use a currently valid hostname, authorized lab endpoints and a small request count. Never send an uncontrolled traffic flood. If the application uses HTTPS in future, change the scheme appropriately.

## 6. Evidence to capture
Screenshot of HTTP 403 and timestamp; WAF sampled request showing `BLOCK`; CloudWatch log event with `action`, `terminatingRuleId`, `httpRequest.uri`, `clientIp`, `country`; CloudWatch alarm **OK → ALARM** with 03:24 datapoint; SNS email; dashboard and widgets.
