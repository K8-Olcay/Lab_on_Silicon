# OWASP Top 10 (2021) Challenge Mapping

This document defines the final mapping between the OWASP Top 10 (2021) categories and the hands on exercises selected for Lab_on_Silicon. The project uses OWASP Juice Shop and OWASP NodeGoat to provide reproducible exercises while preserving the lab's ARM64 compatibility and network-isolation requirements.

## Coverage Summary

Lab_on_Silicon provides hands-on coverage for **9 of the 10 OWASP Top 10 (2021) categories**. A08 remains a documented gap because the available Juice Shop deserialization challenges are disabled in Docker and NodeGoat does not provide an equivalent exercise.

## Challenge Mapping

| OWASP Top 10 (2021) | Target / Category | Selected Challenge | Difficulty | Prerequisite | Docker Status | Week Completed |
|---|---|---|---|---|---|---|
| A01 Broken Access Control | Juice Shop / Broken Access Control | Admin Section | 2★ | None | Enabled | Week 5 |
| A02 Cryptographic Failures | Juice Shop / Cryptographic Issues | Nested Easter Egg | 4★ | Easter Egg (4★) | Enabled | Week 7 |
| A03 Injection | Juice Shop / Injection | Login Admin | 2★ | None | Enabled | Week 5 |
| A04 Insecure Design | Juice Shop / Security through Obscurity | Privacy Policy Inspection | 3★ | None | Enabled | Week 6 |
| A05 Security Misconfiguration | Juice Shop / Security Misconfiguration | Error Handling | 1★ | None | Enabled | Week 5 |
| A06 Vulnerable & Outdated Components | NodeGoat / Using Components with Known Vulnerabilities | a9 — Vulnerable Components (`marked@0.3.5`) | N/A | None | Enabled | Week 7 |
| A07 Identification & Authentication Failures | Juice Shop / Broken Authentication | Password Strength | 2★ | None | Enabled | Week 6 |
| A08 Software & Data Integrity Failures | Juice Shop / Insecure Deserialization | Blocked RCE DoS | 5★ | N/A | Docker-disabled | N/A — documented gap |
| A09 Security Logging & Monitoring Failures | Juice Shop / Observability Failures | Access Log | 4★ | Confidential Document warm-up | Enabled | Week 6 |
| A10 Server-Side Request Forgery (SSRF) | NodeGoat / `/research` | Research SSRF | N/A | None | Enabled | Week 7 |

## Prerequisites

Most mapped exercises can be completed directly without another challenge being solved first.

- **A02 — Nested Easter Egg:** Requires completion of the **Easter Egg** challenge first. The prerequisite was completed and documented before the Nested Easter Egg exercise.
- **A06 — Vulnerable Components:** No prerequisite is required with the NodeGoat `a9` mapping.
- **A10 — Research SSRF:** No prerequisite is required with the NodeGoat `/research` mapping.

Moving A06 and A10 to NodeGoat removes the prerequisite chains that previously affected the selected Juice Shop exercises.

## A06 Supersession Note

The original A06 mapping used Juice Shop's Legacy Typosquatting challenge, which required a 4★ prerequisite and additional OSINT work.

The final mapping replaces that challenge with NodeGoat `a9` and its vulnerable `marked@0.3.5` dependency. This provides a prerequisite free, reproducible demonstration of a vulnerable third party component within the isolated lab.

The NodeGoat exercise also produced direct evidence of both the installed vulnerable version and its insecure behavior through the Memos feature.



### A08: Software and Data Integrity Failures

Juice Shop disables all three Insecure Deserialization challenges when running in Docker for safety reasons. For this project, **Blocked RCE DoS** is the designated reference challenge for A08. Because this challenge cannot be executed in the Docker-based Lab_on_Silicon environment, A08 is documented as a known MVP coverage gap rather than represented as a completed hands on exercise.

This limitation is intentional and transparent. Future expansion of the lab may provide an alternative target capable of safely supporting hands on testing for this category.

## A10 Mapping Justification

Juice Shop includes an SSRF challenge under its Broken Access Control category, but the selected path depends on a Docker disabled SSTi prerequisite. NodeGoat provides a cleaner A10 exercise through its `/research` route, where user controlled URL data is used to make a server side HTTP request.

For Lab_on_Silicon, the NodeGoat exercise was adapted to target an internal Kali HTTP listener rather than an external attacker controlled site. This keeps the exercise compatible with the lab's closed egress design while providing direct evidence that the NodeGoat server can be caused to reach another host on the internal container network.

## What Each Exercise Teaches

- **A01 — Broken Access Control:** Demonstrates how insufficient access controls can allow a user to reach administrative functionality that should be restricted.
- **A02 — Cryptographic Failures:** Demonstrates how encoded or insufficiently protected information can expose data that was intended to remain hidden.
- **A03 — Injection:** Demonstrates how untrusted input can alter an application's intended query behavior.
- **A04 — Insecure Design:** Demonstrates how sensitive functionality can be exposed through design choices even when it is not directly presented to the user.
- **A05 — Security Misconfiguration:** Demonstrates how overly detailed error handling can expose information useful to an attacker.
- **A06 — Vulnerable & Outdated Components:** Demonstrates how a known vulnerable third party dependency can introduce exploitable behavior into an application.
- **A07 — Identification & Authentication Failures:** Demonstrates the risk of allowing weak passwords and insufficient authentication protections.
- **A08 — Software & Data Integrity Failures:** Documents the risk associated with unsafe deserialization while identifying why hands on execution is intentionally unavailable in this Docker lab.
- **A09 — Security Logging & Monitoring Failures:** Demonstrates how exposed or inadequately protected log data can reveal information about application activity.
- **A10 — Server-Side Request Forgery (SSRF):** Demonstrates how user controlled input can cause a server to make requests to an unintended internal destination.

