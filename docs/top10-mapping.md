# OWASP Top 10 (2021) Challenge Mapping

This document defines the formal mapping between the OWASP Top 10 (2021) categories and the selected OWASP Juice Shop v20.3.0 challenges used in Lab_on_Silicon.

The mapping provides one designated challenge for each OWASP Top 10 category while documenting Docker availability, difficulty, and project status. Where Juice Shop's official challenge categorization differs from the OWASP Top 10 mapping used by this project, the decision and reasoning are documented below.

## Challenge Mapping

| OWASP Top 10 (2021) | Selected Challenge | Target / Category | Difficulty | Prerequisite | Docker Status | Project Status |
|---|---|---|---|---|---|---|
| A01 Broken Access Control | Admin Section | Juice Shop / Broken Access Control | 2★ | None | Enabled | Completed |
| A02 Cryptographic Failures | Nested Easter Egg | Juice Shop / Cryptographic Issues | 4★ | Easter Egg (4★) | Enabled | Deferred |
| A03 Injection | Login Admin | Juice Shop / Injection | 2★ | None | Enabled | Completed |
| A04 Insecure Design | Privacy Policy Inspection | Juice Shop / Security through Obscurity | 3★ | None | Enabled | In progress |
| A05 Security Misconfiguration | Error Handling | Juice Shop / Security Misconfiguration | 1★ | None | Enabled | Completed |
| A06 Vulnerable & Outdated Components | Legacy Typosquatting | Juice Shop / Vulnerable Components | 4★ | Forgotten Developer Backup (4★) | Enabled | Deferred |
| A07 Identification & Authentication Failures | Password Strength | Juice Shop / Broken Authentication | 2★ | None | Enabled | In progress |
| A08 Software & Data Integrity Failures | Blocked RCE DoS | Juice Shop / Insecure Deserialization | 5★ | N/A | Docker-disabled | Documented gap |
| A09 Logging & Monitoring Failures | Access Log | Juice Shop / Observability Failures | 4★ | Confidential Document warm-up | Enabled | In progress |
| A10 Server-Side Request Forgery (SSRF) | Research SSRF | NodeGoat / `/research` | N/A | None | Enabled | NodeGoat confirmed |

## Mapping Decisions

### A08: Software and Data Integrity Failures

Juice Shop disables all three Insecure Deserialization challenges when running in Docker for safety reasons. For this project, **Blocked RCE DoS** is the designated reference challenge for A08. Because this challenge cannot be executed in the Docker-based Lab_on_Silicon environment, A08 is documented as a known MVP coverage gap rather than represented as a completed hands-on exercise.

This limitation is intentional and transparent. Future expansion of the lab may provide an alternative target capable of safely supporting hands-on testing for this category.

### A10: Server-Side Request Forgery (SSRF)

### A10: Server-Side Request Forgery (SSRF)

The original Lab_on_Silicon mapping selected the OWASP Juice Shop SSRF challenge for A10. That challenge remains available in Juice Shop, but its prerequisite path depends on Server-side Template Injection (SSTi), which is disabled in the Docker environment.

NodeGoat was evaluated as a second vulnerable application target to determine whether the lab could provide independent SSRF coverage without relying on the blocked prerequisite.

The evaluation confirmed that NodeGoat provides a genuine SSRF exercise through its `/research` functionality. The `ssrf.html` tutorial describes the server-side request behavior, and `app/routes/research.js` shows that request-controlled URL data is used by the server when making the outbound request.

NodeGoat also built and ran successfully as an ARM64 image in the Lab_on_Silicon environment. The application connected to MongoDB 4.4, initialized its database, remained reachable from Kali on the private lab network, and passed the target-aware isolation verification.

For these reasons, Lab_on_Silicon now uses **NodeGoat Research SSRF** as the designated hands-on exercise for A10. The Juice Shop SSRF challenge remains documented as available but prerequisite-blocked in this Docker-based 

## NodeGoat category audit

NodeGoat was evaluated as a second vulnerable application target to determine whether Lab_on_Silicon could expand beyond OWASP Juice Shop. Because NodeGoat's tutorials are based on an older OWASP Top 10 structure, candidate categories were reviewed against the OWASP Top 10 (2021) categories used by this project.

| Candidate Category | NodeGoat Evidence | Audit Result |
|---|---|---|
| A10 Server-Side Request Forgery (SSRF) | `ssrf.html` and `app/routes/research.js` demonstrate server-side fetching through the `/research` functionality. | Confirmed |
| A06 Vulnerable & Outdated Components | `a9.html` discusses vulnerable software components and insecure npm dependencies. The NodeGoat image build also reported vulnerable dependencies during installation. | Confirmed |
| A02 Cryptographic Failures | `a6.html` discusses sensitive data protection, encryption at rest and in transit, and risks associated with missing or weak encryption. | Confirmed |
| A03 Injection | `a1.html` explicitly discusses SQL and NoSQL injection and demonstrates how improperly handled input can affect database queries. | Confirmed |
| XSS | `a3.html` documents reflected and stored XSS, input validation, and context-specific output encoding. | Confirmed |

### NodeGoat decision

NodeGoat is viable as a second Lab_on_Silicon target. The application built successfully as an ARM64 image, connected to MongoDB 4.4, initialized its database, remained reachable from Kali on the private lab network, and passed target-aware isolation verification.

The category audit also confirmed that NodeGoat provides relevant exercises or instructional coverage for multiple security categories. Most importantly for the current mapping, NodeGoat provides direct A10 SSRF coverage without relying on the Docker-disabled Juice Shop SSTi prerequisite.

The successful evaluation demonstrates that Lab_on_Silicon can grow beyond a single vulnerable application while preserving the project's ARM64 and network-isolation requirements.

The NodeGoat evaluation used upstream revision `c5cb68a7084e4ae7dcc60e6a98768720a81841e8`, preserving the exact source revision tested in the Lab_on_Silicon environment.