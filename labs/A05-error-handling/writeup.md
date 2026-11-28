# Challenge Writeup: A05 Security Misconfiguration — Error Handling

## Metadata

- **OWASP Top 10 (2021):** A05 Security Misconfiguration
- **Juice Shop category:** Security Misconfiguration
- **Challenge name:** Error Handling
- **Difficulty:** 1★
- **Docker availability:** Enabled
- **Juice Shop version:** v20.3.0
- **Date completed:** 2026-11-28
- **Student:** Kaitlyn Olcay
- **Tools used:** Browser, Juice Shop Score Board, Kali Linux, curl

## 1. Vulnerability Summary

Improper error handling can expose information about an application's internal environment that should not normally be visible to a user. Instead of returning a simple, controlled error message, an application may reveal technical details that help someone understand how the application is built or where its files and components are located.

This challenge demonstrates **CWE-209: Generation of Error Message Containing Sensitive Information**. During testing, Juice Shop returned an HTTP 500 error that exposed the Express framework version, internal application paths, and a stack trace. In a real application, information like this could help an attacker learn more about the application's technology and internal structure, which could assist with planning additional attacks.

## 2. Reconnaissance

Testing began from the Kali container on the isolated `lab-net` network. Before attempting to trigger an error, I sent a normal request to the Juice Shop application to establish a baseline response.

Command:

`curl -i http://juice-shop:3000/`

The application responded with `HTTP/1.1 200 OK` and returned the normal Juice Shop HTML. This confirmed that Kali could communicate with the Juice Shop container and provided a normal response for comparison.

Next, I requested a nonexistent API endpoint to observe how the application handled an invalid request.

Command:

`curl -i http://juice-shop:3000/api/does-not-exist`

Instead of returning a simple error response, Juice Shop returned `HTTP/1.1 500 Internal Server Error`. The response also revealed technical information including the Express framework version, internal `/juice-shop/` file paths, and a detailed stack trace. These details showed that the application was exposing internal information through its error handling.

## 3. Exploitation

After confirming that Juice Shop responded normally to a valid request, I tested how the application handled a request to an invalid API endpoint.

From the Kali container, I sent the following request:

`curl -i http://juice-shop:3000/api/does-not-exist`

The application returned `HTTP/1.1 500 Internal Server Error`. Rather than providing a generic error message, the response exposed additional technical information, including the Express framework version, internal application file paths, and a detailed stack trace.

The exposed information demonstrated improper error handling because internal implementation details that would normally remain hidden were included in the response. After generating this error, the Juice Shop Score Board confirmed that the **Error Handling** challenge had been successfully completed.

## 4. Evidence

Two pieces of evidence were captured to document successful completion of the challenge.

### Error Response Evidence

The terminal capture shows the malformed request returning `HTTP/1.1 500 Internal Server Error`. The response exposed information that should not normally be shown to a user, including the Express framework version, internal `/juice-shop/` file paths, and a detailed stack trace.

![A05 Error Handling terminal evidence showing the exposed stack trace](a05-error-handling-stack-trace.png)

### Score Board Evidence

After the error was triggered, the Juice Shop Score Board marked **Error Handling** as successfully solved. This provides confirmation from the application that the challenge condition was met.

![A05 Error Handling challenge marked as solved on the Juice Shop Score Board](a05-error-handling-scoreboard.png)

## 5. Remediation

In a real application, detailed internal error information should not be returned to the user. Errors should be handled consistently and should provide users with a simple message that does not reveal unnecessary technical details.

To reduce this risk:

- Return generic error messages to users instead of stack traces or internal debugging information.
- Do not expose internal file paths, framework details, or other implementation information in error responses.
- Handle unexpected requests through centralized server-side error handling so responses are consistent.
- Record detailed technical errors in protected server-side logs where authorized administrators can review them instead of displaying them to users.
- Disable development or debugging error output in production environments.

These controls would allow developers and administrators to retain the information needed for troubleshooting while preventing unnecessary internal details from being exposed to users.

## 6. References

- OWASP Juice Shop. *Security Misconfiguration*. https://help.owasp-juice.shop/part2/security-misconfiguration.html
- MITRE CWE. *CWE-209: Generation of Error Message Containing Sensitive Information*. https://cwe.mitre.org/data/definitions/209.html
- OWASP. *OWASP Top 10:2021 — A05 Security Misconfiguration*. https://owasp.org/Top10/A05_2021-Security_Misconfiguration/