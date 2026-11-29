# Challenge Writeup: A03 Injection — Login Admin

## Metadata

- **OWASP Top 10 (2021):** A03 Injection
- **Juice Shop category:** Injection
- **Challenge name:** Login Admin
- **Difficulty:** ★★
- **Docker availability:** Enabled
- **Juice Shop version:** v20.3.0
- **Date completed:** 2026-11-29
- **Student:** Kaitlyn Olcay
- **Tools used:** Safari Web Inspector, curl, sqlmap, Kali Linux

## 1. Vulnerability Summary

Injection vulnerabilities occur when untrusted user input is interpreted as part of a command or query instead of being handled only as data. SQL injection specifically affects database queries. If an application builds a SQL query using user controlled input without safely separating the input from the query structure, an attacker may be able to change how the query behaves.

The Login Admin challenge demonstrates a SQL injection vulnerability in the Juice Shop authentication process. The login form sends an email address and password to the application's login endpoint. During testing, normal invalid credentials were rejected as expected. However, a specially constructed value entered in the email field changed the logic of the authentication query and allowed an administrator authenticated session to be established without knowing the administrator's password.

This challenge relates to **CWE-89: Improper Neutralization of Special Elements used in an SQL Command ("SQL Injection")**. In a real application, a SQL injection vulnerability in an authentication endpoint could allow an attacker to bypass normal login controls or otherwise influence database queries. Authentication inputs should therefore be handled using parameterized queries or other safe database interfaces that keep user supplied data separate from SQL instructions.

This challenge also demonstrates why automated testing results should be validated rather than treated as definitive. During this assessment, sqlmap tested the captured JSON `email` parameter but did not automatically identify it as injectable. Controlled manual testing subsequently demonstrated the authentication bypass, and the Juice Shop Score Board confirmed successful completion of the Login Admin challenge.

## 2. Reconnaissance

Reconnaissance began at the Juice Shop login page using Safari Web Inspector. Before attempting the challenge, a normal failed login was generated using the following dummy credentials:

- **Email:** `test@test.com`
- **Password:** `test`

The application rejected the credentials and displayed **"Invalid email or password."** This established the expected behavior for an unsuccessful authentication attempt before testing the login for SQL injection.

With the Network panel open, the failed `login` request was inspected. The captured request showed that the login form submitted data to:

    POST /rest/user/login HTTP/1.1

The request used `application/json`, and the captured request body contained:

    {"email":"test@test.com","password":"test"}

The server returned **401 Unauthorized** for the dummy credentials. This confirmed both the login endpoint and the exact request structure before automated or manual SQL injection testing was performed.

Testing then moved to the Kali container. Connectivity from Kali to the Juice Shop container was confirmed with:

    curl http://juice-shop:3000

The request successfully returned the Juice Shop HTML, confirming that the target was reachable from Kali using the internal Docker service name `juice-shop`.

The captured login request was then reproduced with sqlmap against the internal Juice Shop endpoint. The test targeted the JSON `email` parameter using the same request data observed in Safari Web Inspector:

    sqlmap -u "http://juice-shop:3000/rest/user/login" --data='{"email":"test@test.com","password":"test"}' --headers="Content-Type: application/json" --ignore-code=401 -p email --no-keep-alive

sqlmap recognized the POST body as JSON and tested the custom POST parameter identified as `JSON email` using several SQL injection techniques. During the automated assessment, sqlmap ultimately reported that the `JSON email` parameter did not appear to be injectable.

This result was retained as part of the assessment evidence rather than being treated as proof that the vulnerability was absent. The automated result established that sqlmap did not independently confirm the injection using this test configuration. The login behavior was therefore validated manually during the exploitation phase.

## 3. Exploitation

After the captured login request was tested with sqlmap, controlled manual testing was used to validate the SQL injection vulnerability in the Juice Shop authentication process.

The following value was entered in the email field:

    ' OR 1=1--

A dummy value of `test` was entered in the password field.

The injected email value introduces a Boolean condition that evaluates as true. The comment characters at the end of the input cause the remaining portion of the vulnerable SQL statement, including the normal password comparison, to be ignored. As a result, the application's authentication query can return a matching user even though a valid email address and password were not supplied.

This behavior was different from the earlier control test using `test@test.com` and `test`, which returned **401 Unauthorized** and displayed **"Invalid email or password."** When the SQL injection input was submitted, Juice Shop instead established an authenticated administrator session without requiring the administrator's password.

This successful manual validation confirmed that user-controlled input in the login process could alter the intended behavior of the SQL query and bypass normal authentication. The result also demonstrated why the earlier sqlmap finding could not be treated as definitive: although the automated test did not identify the `JSON email` parameter as injectable, manual testing successfully reproduced the vulnerability.

After the authentication bypass succeeded, the Juice Shop Score Board showed the **Login Admin** challenge as solved, confirming successful completion of the challenge.

## 4. Evidence

The following evidence documents the reconnaissance, automated testing, manual validation, and successful completion of the Login Admin challenge.

### Login Request Reconnaissance

Safari Web Inspector was used to capture a normal failed authentication attempt using the dummy credentials `test@test.com` and `test`.

The application rejected the login attempt with **401 Unauthorized** and displayed **"Invalid email or password."** Inspection of the request confirmed the authentication endpoint:

    POST /rest/user/login HTTP/1.1

The Request Data showed that the login credentials were submitted as JSON:

    {"email":"test@test.com","password":"test"}

This established the expected behavior for invalid credentials and confirmed the exact endpoint and request structure before SQL injection testing began.

![Safari Web Inspector showing the failed login request and JSON request data](evidence/a03-login-request-recon.png)

### sqlmap Testing

After confirming connectivity between Kali and Juice Shop, sqlmap was pointed at the captured login endpoint using the same JSON request structure observed in Safari Web Inspector.

The automated test specifically evaluated the custom POST parameter identified by sqlmap as `JSON email`. sqlmap tested multiple SQL injection techniques but ultimately reported:

    (custom) POST parameter 'JSON email' does not seem to be injectable

and:

    all tested parameters do not appear to be injectable

This result was preserved as evidence rather than interpreted as proof that the vulnerability was absent. Controlled manual testing was used afterward to validate the login behavior directly.

![sqlmap testing the captured JSON email parameter from Kali](evidence/a03-sqlmap-test.png)

### Manual Authentication Bypass

Manual testing was performed using the SQL injection input documented in the exploitation section. Unlike the earlier control attempt using normal invalid credentials, the modified input resulted in a successful administrator-authenticated session without requiring the administrator's password.

This difference in application behavior provided direct manual validation of the SQL injection authentication bypass after the automated sqlmap test did not independently identify the parameter as injectable.

### Score Board Confirmation

The Juice Shop Score Board showed **Login Admin** as solved with its green completion indicator. This is the primary evidence that the challenge was completed successfully.

![Juice Shop Score Board showing the Login Admin challenge solved](evidence/a03-login-admin-scoreboard.png)

## 5. Remediation

The primary defense against SQL injection is to prevent user controlled input from being interpreted as part of a SQL command. Authentication values such as email addresses and passwords should be treated only as data and should never be directly concatenated into dynamically constructed SQL queries.

The application should use **parameterized queries or prepared statements** when interacting with the database. With parameterized queries, the SQL structure is defined separately from the values supplied by the user. This prevents characters entered into a login field from changing the intended structure or logic of the SQL statement.

Server side input validation should also be applied as an additional defense. For example, an email field can be checked to ensure that submitted input follows the format expected by the application. Input validation should supplement safe database handling rather than replace parameterized queries.

Authentication failures should return consistent, generic responses that do not reveal unnecessary information about the underlying database or query. Detailed database errors should be recorded securely for troubleshooting when appropriate rather than exposed directly to users.

Security testing should include both automated and manual validation of authentication inputs. Automated tools such as sqlmap can assist with identifying potential injection vulnerabilities, but their results should not be treated as the only source of verification. In this assessment, manual testing demonstrated the vulnerability even though the automated sqlmap test did not identify the parameter as injectable.

Together, these controls would prevent user supplied authentication data from changing the intended SQL query logic and significantly reduce the risk of an authentication bypass through SQL injection.

## 6. References

- **OWASP Top 10:2021 — A03: Injection**  
  https://owasp.org/Top10/A03_2021-Injection/

- **MITRE CWE-89 — Improper Neutralization of Special Elements used in an SQL Command ("SQL Injection")**  
  https://cwe.mitre.org/data/definitions/89.html

- **OWASP SQL Injection Prevention Cheat Sheet**  
  https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html

- **OWASP Juice Shop — Official Project Repository**  
  https://github.com/juice-shop/juice-shop

- **Pwning OWASP Juice Shop — Official Companion Guide**  
  https://pwning.owasp-juice.shop/

- **sqlmap — Official Project Repository and Documentation**  
  https://github.com/sqlmapproject/sqlmap