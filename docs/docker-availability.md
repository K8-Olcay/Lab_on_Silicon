# Docker Availability and Challenge Limitations

This document records known challenge availability limitations in OWASP Juice Shop v20.3.0 when running inside the Docker-based Lab_on_Silicon environment.

Documenting these limitations ensures that unavailable challenges are treated as known environmental constraints rather than unexplained failures. Challenge availability should be reconfirmed against the pinned Juice Shop version if the project changes versions.

## 1. XSS Availability (A03 Context)

Juice Shop disables several classic XSS challenges when running in Docker.

| XSS Challenge | Docker Status |
|---|---|
| DOM XSS | Enabled |
| Reflected XSS | Disabled |
| HTTP-Header XSS | Disabled |
| CSP Bypass | Disabled |
| Client-side XSS Protection | Disabled |
| API-only XSS | Disabled |

Lab_on_Silicon uses **Login Admin**, a SQL injection challenge, for A03: Injection. Therefore, these Docker-related XSS limitations do not affect the project's selected A03 challenge or its planned OWASP Top 10 coverage.

The limitation is documented because users attempting the classic reflected, header-based, or other unavailable XSS exercises in the Docker environment could otherwise encounter unexpected failures. The project's A03 challenge was selected with this constraint understood rather than discovered accidentally during testing.

## NodeGoat XSS Coverage

Although several Juice Shop XSS challenges are unavailable in Docker, NodeGoat provides a reproducible XSS demonstration through its A9 Insecure Components exercise.

The running NodeGoat target uses `marked@0.3.5`, and the Memos exercise demonstrated that tutorial provided Markdown could produce a link that executed JavaScript when clicked. This restores hands on XSS coverage within the contained lab without changing Juice Shop's Docker safety restrictions.

NodeGoat therefore supplements Juice Shop where Docker availability limits hands on XSS testing while preserving the project's isolated lab design.

## 2. A08 Insecure Deserialization

All three Insecure Deserialization challenges are disabled when Juice Shop is running in Docker.

| Challenge | Difficulty | Docker Status |
|---|---|---|
| Blocked RCE DoS | 5★ | Disabled |
| Successful RCE DoS | 6★ | Disabled |
| Memory Bomb | 5★ | Disabled |

Juice Shop disables these challenges in containerized environments because of the risk that exploitation could affect the Docker host.

For Lab_on_Silicon, **Blocked RCE DoS** is retained as the designated reference challenge for A08: Software and Data Integrity Failures, but it cannot be executed in the current Docker-based environment. A08 is therefore documented as a known MVP gap, with future expansion of the lab providing a potential path to close the coverage gap.

## 3. Other Affected Challenges

Security Misconfiguration also includes a Docker-specific limitation:

- **Deprecated Interface** is Docker-disabled.
- **Error Handling** is enabled.
- **Login Support Team** is enabled.

Because Error Handling is enabled, it serves as Lab_on_Silicon's selected hands-on challenge for A05: Security Misconfiguration.

Challenge availability is specific to the pinned Juice Shop version used by this project. If the Juice Shop tag changes in the future, availability should be confirmed against that version's `challenges.yml` before the mapping or lab documentation is updated.