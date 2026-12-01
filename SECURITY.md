# Security, lab boundaries, and public evidence policy

This is a defensive training project. Run PowerShell tests only against owned, authorized infrastructure and keep request volumes small. **Do not commit** AWS access keys, passwords, tokens, cookies, email recipients, private logs or other personal identifiers.

The original captured screenshots may include AWS account IDs and infrastructure metadata. They are available in the companion owner-downloaded ZIP but **have not been published as raw screenshots in this public GitHub repository**. Remove or mask unnecessary sensitive data before uploading them.

The project used HTTP:80 for the controlled demonstration. For production use HTTPS:443, ACM, a redirect from HTTP to HTTPS, strict ALB and EC2 security groups, private EC2 networking, CloudWatch Logs redaction/retention, cost monitoring and change control.

CloudWatch alarm and SNS email notification were verified. No automatic remediation by Lambda or other actions was established by this test. Foreign-geolocated IPs in WAF samples should not automatically be treated as malicious.

If reusing infrastructure code or the sample user-data script, note that those files are **illustrative recreations** rather than the verbatim code executed during the historical project.
