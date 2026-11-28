# OWASP Top 10 (2021) Challenge Mapping

This document defines the formal mapping between the OWASP Top 10 (2021) categories and the selected OWASP Juice Shop v20.3.0 challenges used in Lab_on_Silicon.

The mapping provides one designated challenge for each OWASP Top 10 category while documenting Docker availability, difficulty, and project status. Where Juice Shop's official challenge categorization differs from the OWASP Top 10 mapping used by this project, the decision and reasoning are documented below.

## Challenge Mapping

| OWASP Top 10 (2021) | Selected Challenge | Juice Shop Category | Difficulty | Docker Status | Week 5 Status |
|---|---|---|---|---|---|
| A01 Broken Access Control | Admin Section | Broken Access Control | 2★ | Enabled | Solve this week |
| A02 Cryptographic Failures | Nested Easter Egg | Cryptographic Issues | 4★ | Enabled | Deferred |
| A03 Injection | Login Admin | Injection | 2★ | Enabled | Solve this week |
| A04 Insecure Design | Privacy Policy Inspection | Security through Obscurity | 3★ | Enabled | Deferred |
| A05 Security Misconfiguration | Error Handling | Security Misconfiguration | 1★ | Enabled | Solve this week |
| A06 Vulnerable & Outdated Components | Legacy Typosquatting | Vulnerable Components | 4★ | Enabled | Deferred |
| A07 Identification & Authentication Failures | Password Strength | Broken Authentication | 2★ | Enabled | Deferred |
| A08 Software & Data Integrity Failures | Blocked RCE DoS | Insecure Deserialization | 5★ | Docker-disabled | Documented gap |
| A09 Logging & Monitoring Failures | Access Log | Observability Failures | 4★ | Enabled | Deferred |
| A10 Server-Side Request Forgery (SSRF) | SSRF | Broken Access Control (official Juice Shop category) | 6★ | Enabled | Deferred |

## Mapping Decisions

### A08: Software and Data Integrity Failures

Juice Shop disables all three Insecure Deserialization challenges when running in Docker for safety reasons. For this project, **Blocked RCE DoS** is the designated reference challenge for A08. Because this challenge cannot be executed in the Docker-based Lab_on_Silicon environment, A08 is documented as a known MVP coverage gap rather than represented as a completed hands-on exercise.

This limitation is intentional and transparent. Future expansion of the lab may provide an alternative target capable of safely supporting hands-on testing for this category.

### A10: Server-Side Request Forgery (SSRF)

The Juice Shop challenge table officially categorizes the **SSRF** challenge under Broken Access Control. Lab_on_Silicon maps this challenge to **A10:2021 Server-Side Request Forgery (SSRF)** because it provides a more direct and pedagogically useful representation of the OWASP Top 10 category.

This mapping is therefore a deliberate project decision rather than an attempt to reproduce Juice Shop's internal challenge categories exactly. The SSRF challenge has a difficulty of **6★**, so it is deferred to a later offense week rather than being completed during Week 5.