# Challenge Writeup: A09 Security Logging and Monitoring Failures — Access Log

## Metadata

- **OWASP Top 10 (2021):** A09 Security Logging and Monitoring Failures
- **Juice Shop category:** Observability Failures
- **Challenge name:** Access Log
- **Difficulty:** 4★
- **Docker availability:** Enabled
- **Juice Shop version:** v20.3.0
- **Date completed:** 2026-12-06
- **Student:** Kaitlyn Olcay
- **Tools used:** Safari, Safari Web Inspector

## 1. Vulnerability Summary

The Access Log challenge demonstrates the risk of exposing server log files through a web application. Access logs can contain information about requests made to an application and should not normally be publicly accessible.

Lab_on_Silicon maps this challenge to A09 Security Logging and Monitoring Failures because it focuses on application logging and the handling of log data. However, the weakness demonstrated by this specific challenge is more accurately described as **log file exposure or information disclosure** rather than a failure to detect or monitor malicious activity.

A more complete A09 exercise would demonstrate an attack occurring without adequate logging or alerting and then show how improved logging or monitoring allows that activity to be detected. That broader scenario is not demonstrated by this Juice Shop challenge and remains a gap for future Lab_on_Silicon expansion.

## 2. Reconnaissance

The investigation began with the `/ftp/` directory previously discovered during the Confidential Document warm-up.

The directory contained several files, but no access-log file was directly listed. A normal request for `acquisitions.md` was inspected with Safari Web Inspector and showed the file being requested through the `/ftp/` route.

During additional reconnaissance, requesting `suspicious_errors.yml` returned the following error:

```text
403 Error: Only .md and .pdf files are allowed!
```

This demonstrated that the `/ftp/` file-serving feature applies file-extension restrictions.

Another file in the directory was named:

`incident-support.kdbx`

The filename provided an important clue toward the application's **support** functionality. The file itself did not need to be downloaded or opened for the Access Log challenge.

Following the support clue led to the application's support log area:

```text
http://127.0.0.1:3000/support/logs
```

The page displayed server-side files including access logs.

## 3. Exploitation

After identifying the exposed support log directory, the application displayed access log files through the web interface.

One of the listed access log entries was selected. Safari attempted to download the file, but downloading or opening the log was not necessary to complete the challenge.

Accessing the exposed log entry was sufficient to demonstrate that a server access log was reachable through the web application.

The Juice Shop Score Board was checked immediately afterward and confirmed that the 4★ Access Log challenge had been successfully completed.

The successful path in this Lab_on_Silicon environment was therefore based on discovering the support log area from application clues rather than modifying or rebuilding any lab infrastructure.

## 4. Evidence

The following evidence was captured:

- ![A09 Access Log directory showing exposed server log files](../../docs/screenshots/A09-Access-Log-Directory.png) — shows the exposed support log directory and the available access-log files.
- ![A09 Access Log challenge solved on the Juice Shop Score Board](../../docs/screenshots/A09-Access-Log-Scoreboard.png) — shows the Access Log challenge marked as solved on the OWASP Juice Shop Score Board.

The directory screenshot demonstrates that server access logs were exposed through the application. The Score Board screenshot confirms successful completion of the challenge.

### A09 scope and limitation note

Although this challenge is mapped to A09 Security Logging and Monitoring Failures for the project, the demonstrated weakness is primarily **exposure of log information**.

The exercise does not demonstrate an attack going undetected because logging was absent or ineffective, nor does it demonstrate detection after monitoring controls are enabled. A stronger hands on A09 exercise would include those behaviors.

For this reason, a custom logging and detection exercise remains appropriate for the Lab_on_Silicon expansion roadmap.

## 5. Remediation

Server access logs should not be publicly accessible through unauthenticated application routes.

Access to operational logs should be restricted according to least privilege principles. If authorized administrators or support personnel require log access, the application should enforce authentication and server side authorization before providing that information.

Sensitive log information should also be protected from unnecessary exposure. Logging systems should be designed so that useful security events can be collected and monitored without making the underlying log files publicly accessible.

For broader A09 protection, applications should also generate meaningful security events, protect log integrity, monitor for suspicious activity, and support timely alerting and investigation.

## 6. References

- OWASP Top 10 (2021): A09 Security Logging and Monitoring Failures
- OWASP Juice Shop v20.3.0
- OWASP Juice Shop Companion Guide — Observability Failures
- Safari Web Inspector