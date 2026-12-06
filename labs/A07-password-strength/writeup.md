# Challenge Writeup: A07 Identification & Authentication Failures — Password Strength

## Metadata

- **OWASP Top 10 (2021):** A07 Identification & Authentication Failures
- **Juice Shop category:** Broken Authentication
- **Challenge name:** Password Strength
- **Difficulty:** 2★
- **Docker availability:** Enabled
- **Juice Shop version:** v20.3.0
- **Date completed:** 2026-12-06
- **Student:** Kaitlyn Olcay
- **Tools used:** Safari Web Inspector, ffuf, Kali Linux

## 1. Vulnerability Summary

The Password Strength challenge demonstrates the security risk created when an application allows weak passwords for important accounts. Even when authentication is functioning correctly, a weak password can make an account easier to compromise through password guessing.

For this exercise, the goal is to authenticate to the administrator account without using SQL injection. The challenge therefore focuses on password strength and authentication security rather than bypassing the login logic through an injection vulnerability.

## 2. Reconnaissance

The Juice Shop login process was first examined using Safari Web Inspector. A normal failed login attempt showed that authentication requests are sent to:

`/rest/user/login`

The request uses the `POST` method and sends data using the `application/json` content type. The failed test request returned HTTP `401 Unauthorized` and displayed the message `Invalid email or password`.

This observation was important because the login endpoint expects a JSON request body rather than traditional form encoded data.

The Kali toolchain was also verified before testing. The initial running Kali container did not contain the newly added `ffuf` and `jq` tools because it was still using the older image. Kali was rebuilt and recreated using the scoped rebuild process so that the vulnerable application containers did not need to be recreated.

After the scoped rebuild, `ffuf` was available at `/usr/bin/ffuf`, `jq` was installed, and the custom lab wordlist was present at:

`/opt/wordlists/lab-common-passwords.txt`

The wordlist contained 79 entries.

## 3. Exploitation

Testing was performed only inside the isolated Lab_on_Silicon environment against the local OWASP Juice Shop instance.

The test used the administrator login endpoint identified during reconnaissance and the custom lab wordlist. The run completed the full wordlist with zero reported request errors.

The configured failure response was `Invalid email or password`. No response remained as a successful candidate after filtering the failed authentication responses.

At this stage, the small lab wordlist did not successfully identify the administrator password, and the Password Strength challenge remained unsolved on the Juice Shop Score Board.

### Wordlist methodology

The test used `kali/wordlists/lab-common-passwords.txt`, a deliberately small 79 entry wordlist derived from the SecLists `Passwords/Common-Credentials/10-million-password-list-top-100.txt` list.

The reduced list was chosen to keep the Lab_on_Silicon image lightweight and to allow password strength testing to complete quickly in an educational environment. This represents a tradeoff: a smaller wordlist makes testing faster and easier to reproduce, but it provides less password coverage than a larger collection.

The 79 entry lab wordlist did not succeed in identifying the administrator password during this test. This result is retained as part of the challenge evidence rather than expanding the lab wordlist solely to force a successful result.

For a realistic authorized security engagement, a tester could use a more comprehensive and appropriately scoped password collection, such as the full SecLists collection or `rockyou`, subject to the engagement's authorization and rules of engagement.

The login endpoint accepts JSON request bodies. `ffuf` supports sending a custom JSON body, which fits this API structure. A form oriented authentication workflow would not directly match the JSON request observed in Safari Web Inspector, so the request format must be considered when selecting a testing tool.

### Successful verification

The intentionally small 79-entry lab wordlist did not identify the administrator password, so that result was preserved rather than changing the wordlist solely to force a successful match.

After documenting the limited wordlist result, external OWASP Juice Shop challenge references were consulted to identify the known weak administrator credential. The administrator email address, `admin@juice-sh.op`, was already provided in the project instructions, while the external challenge references identified the weak password as `admin123`.

The credential was then tested manually through the normal Juice Shop login interface. Authentication succeeded without using SQL injection.

The Juice Shop Score Board was checked after the successful login and confirmed completion of the 2★ Password Strength challenge.

## 4. Evidence

Evidence collected during the challenge includes:

- Safari Web Inspector showing a `POST` request to `/rest/user/login` with `Content-Type: application/json`.
- Kali verification showing `ffuf` and `jq` installed after the scoped rebuild.
- Verification that the custom lab wordlist contained 79 entries.
- `A07-ffuf-wordlist-no-match.png`, showing the completed wordlist test with zero request errors and no successful candidate.
- Manual verification that the known weak administrator credential successfully authenticated without SQL injection.
- `A07-Password-Strength-Scoreboard.png`, showing the Password Strength challenge marked as solved on the Juice Shop Score Board.

### Wordlist test evidence

![A07 ffuf wordlist test](../../docs/screenshots/A07-ffuf-wordlist-no-match.png)

*Figure 1. The deliberately small 79-entry lab wordlist completed without identifying a successful administrator password candidate.*

### Challenge completion evidence

![A07 Password Strength Score Board](../../docs/screenshots/A07-Password-Strength-Scoreboard.png)

*Figure 2. Juice Shop Score Board confirming successful completion of the Password Strength challenge.*

Together, the evidence documents both stages of the exercise: the intentionally limited wordlist test and the later successful verification of the weak administrator credential.

## 5. Remediation

Applications should enforce password requirements that discourage weak and easily guessed credentials, particularly for privileged accounts. Authentication systems should also use appropriate protections against repeated password guessing attempts.

Password security should be supported by additional authentication controls rather than relying on password complexity alone. Privileged accounts require particular care because compromise of an administrative account can provide access to sensitive application functions.

## 6. References

- OWASP Top 10 (2021): Identification and Authentication Failures
- OWASP Juice Shop v20.3.0
- OWASP Juice Shop Companion Guide
- SecLists — `Passwords/Common-Credentials/10-million-password-list-top-100.txt`
- ffuf documentation