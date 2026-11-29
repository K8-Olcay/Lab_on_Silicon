# Challenge Writeup: A01 Broken Access Control — Admin Section

## Metadata

- **OWASP Top 10 (2021):** A01 Broken Access Control
- **Juice Shop category:** Broken Access Control
- **Challenge name:** Admin Section
- **Difficulty:** ★★
- **Docker availability:** Enabled
- **Juice Shop version:** v20.3.0
- **Date completed:** 2026-11-29
- **Student:** Kaitlyn Olcay
- **Tools used:** Safari Web Inspector, curl, Kali Linux

## 1. Vulnerability Summary

Broken access control occurs when an application does not properly restrict what a user is allowed to access or do. Authentication determines who a user is, while authorization determines what that user is permitted to access. Administrative areas are especially sensitive because they can expose functionality and information that should only be available to authorized administrators.

The Admin Section challenge demonstrates why access to privileged functionality must be carefully controlled. During testing, direct access to the administration route while unauthenticated was denied. However, after obtaining an administrator authenticated session through the intentionally vulnerable Juice Shop login, the same administration route became accessible and the challenge was completed.

This challenge relates to **CWE-284: Improper Access Control**, which describes situations where a system does not correctly restrict access to a resource. In a real application, weaknesses in access control could allow an unauthorized user to reach sensitive pages or perform actions outside the permissions intended for that user. Access control decisions should therefore be enforced using trusted server side authorization checks rather than relying on hidden routes or client side controls alone.

## 2. Reconnaissance

Reconnaissance began by examining the Juice Shop client side application for references to administrative functionality. From the Kali container, the application's `main.js` file was searched for references containing the word `admin`:

    curl -s http://juice-shop:3000/main.js | grep -oiE '.{0,60}admin.{0,80}' | head

The output revealed references to an `administration` component and administrative API functionality. It also showed code associated with an authorization check for the administrator role. This indicated that an administrative section existed even though it was not presented as a normal navigation option.

The discovered route was then tested in the browser by navigating to:

    http://127.0.0.1:3000/#/administration

While unauthenticated, Juice Shop denied access and displayed the message **"you are not allowed to access this page."** This was an important result because it demonstrated that simply discovering the hidden route was not sufficient to access the administrative interface.

The login process was examined next using Safari Web Inspector. A login attempt was submitted using dummy credentials while the Network panel recorded the request. The application returned **401 Unauthorized** and displayed **"Invalid email or password."** Inspection of the captured request showed that Juice Shop submitted the login through:

    POST /rest/user/login HTTP/1.1

The request used `application/json`, and the Request Data section showed the email and password values submitted through the login form. This confirmed the login endpoint and request structure without assuming how authentication worked.

Additional server side reconnaissance was performed from the Kali container against an administrative API endpoint discovered in the client side code:

    curl -i http://juice-shop:3000/rest/admin/application-version

The request returned **HTTP/1.1 200 OK** with the following response:

    {"version":"20.3.0"}

This showed that this specific administrative API endpoint returned the application version without an authenticated session. However, this result did not by itself provide access to the Administration section or complete the challenge.

The reconnaissance established three important facts before exploitation began: the Administration section existed at a discoverable client side route, direct unauthenticated access to that section was denied, and the application's authentication request could be observed through the browser's developer tools. These observations guided the next phase of testing toward obtaining an authorized administrator session before attempting to access the Administration section again.

## 3. Exploitation

After reconnaissance showed that direct unauthenticated access to the Administration section was denied, the next step was to obtain an administrator authenticated session within the intentionally vulnerable Juice Shop environment.

Using the Juice Shop login page, the following value was entered in the email field:

    ' OR 1=1--

A dummy value of `test` was entered in the password field. The email input uses a Boolean condition that evaluates as true as part of a SQL injection authentication bypass. When the login form was submitted, Juice Shop accepted the request and created an authenticated session.

After the administrator authenticated session was established, the previously discovered Administration route was visited again:

    http://127.0.0.1:3000/#/administration

This time, the Administration section loaded successfully. This was different from the earlier unauthenticated test, in which the same route returned the message **"you are not allowed to access this page."**

The successful result demonstrated an important difference between discovering a restricted route and having sufficient privileges to access it. The route itself was discoverable through the application's client side code, but the initial access attempt was denied. After administrator authentication was obtained, the restricted Administration section became accessible.

The SQL injection used to obtain the administrator session is documented here because it was part of the process required to complete this test. The SQL injection vulnerability itself is examined separately in the project's A03 Login Admin challenge.

## 4. Evidence

The following evidence documents the investigation and successful completion of the Admin Section challenge.

### Route Discovery

The initial reconnaissance identified the hidden `administration` route in the Juice Shop client side code. This provided the location of the administrative interface and established the starting point for testing access controls.

![Administration route discovered during reconnaissance](evidence/a01-admin-section-route-recon.png)

### Unauthenticated Access Denied

The Administration section was first accessed without an authenticated session. Juice Shop responded with **"you are not allowed to access this page."** This demonstrated that discovering the route alone was not enough to gain access.

![Unauthenticated access to the Administration section was denied](evidence/a01-admin-section-access-denied.png)

### Login Request Reconnaissance

Safari Web Inspector was used to inspect the application's authentication request. The captured request showed that the login form submitted data to:

    POST /rest/user/login HTTP/1.1

The original test used dummy credentials and returned `401 Unauthorized`. This confirmed the login endpoint and request structure before further testing.

![Safari Web Inspector showing the Juice Shop login request](evidence/a01-login-request-recon.png)

### Administrative API Observation

A request was made from Kali to an administrative API endpoint discovered during reconnaissance:

    curl -i http://juice-shop:3000/rest/admin/application-version

The endpoint returned:

    HTTP/1.1 200 OK

with the response:

    {"version":"20.3.0"}

This demonstrated that this specific endpoint returned version information without an authenticated session. It did not, by itself, provide access to the Administration section.

![Unauthenticated request to the administrative application-version endpoint](evidence/a01-admin-api-unauthenticated.png)

### Administrator-Authenticated Session

An administrator authenticated session was successfully established through the intentionally vulnerable Juice Shop login. This provided the required privileges for the next Administration section access test.

![Administrator-authenticated Juice Shop session](evidence/a01-admin-authenticated-session.png)

### Successful Administration Section Access

After administrator authentication, the previously discovered route was accessed again:

    http://127.0.0.1:3000/#/administration

The Administration section loaded successfully, in contrast to the earlier unauthenticated attempt that was denied.

![Successful access to the Juice Shop Administration section](evidence/a01-admin-section-success.png)

### Score Board Confirmation

The Juice Shop Score Board showed **Admin Section** as solved. This is the primary evidence that the challenge was completed successfully.

![Juice Shop Score Board showing the Admin Section challenge solved](evidence/a01-admin-section-scoreboard.png)

## 5. Remediation

Administrative functionality should be protected by authorization controls that are enforced on the server. The application should verify that a user is both authenticated and assigned the appropriate administrative role before allowing access to administrative pages, data, or actions. Client side route guards can improve the user experience, but they should not be treated as the primary security control because client side application code and routes can be inspected by users.

A secure implementation should follow a **deny-by-default** approach. Requests for administrative resources should be rejected unless the server has positively verified that the current user has the required privileges. The same authorization rules should be applied consistently to both the administrative interface and its supporting API endpoints.

The application should also follow the **principle of least privilege**, giving each account only the permissions required for its intended role. Administrative access should be limited to users who genuinely require it, and session management should ensure that privileges cannot continue to be used after a session is no longer valid.

As additional defense in depth measures, the application should log failed access control attempts and monitor repeated attempts to reach restricted resources. Authorization controls should also be included in security testing so developers can verify that unauthenticated users and users with lower privileges cannot access administrative functionality.

These controls would reduce the risk of unauthorized users gaining access to sensitive administrative functionality even if they discover the location of an administrative route or endpoint.

## 6. References

- **OWASP Top 10:2021 — A01: Broken Access Control**  
  https://owasp.org/Top10/A01_2021-Broken_Access_Control/

- **MITRE CWE-284 — Improper Access Control**  
  https://cwe.mitre.org/data/definitions/284.html

- **OWASP Authorization Cheat Sheet**  
  https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html

- **OWASP Juice Shop — Official Project Repository**  
  https://github.com/juice-shop/juice-shop

- **Pwning OWASP Juice Shop — Official Companion Guide**  
  https://pwning.owasp-juice.shop/