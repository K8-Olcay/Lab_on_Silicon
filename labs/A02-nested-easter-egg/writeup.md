# Challenge Writeup: A02 Cryptographic Failures — Nested Easter Egg

## Metadata

- **OWASP Top 10 (2021):** A02 Cryptographic Failures
- **Juice Shop category:** Cryptographic Issues
- **Challenge name:** Nested Easter Egg
- **Difficulty:** ★★★★
- **Docker availability:** Enabled
- **Juice Shop version:** v20.3.0
- **Date completed:** 2026-12-12
- **Student:** Kaitlyn Olcay
- **Tools used:** Safari, curl, Kali Linux, base64, tr

## 1. Vulnerability Summary

Cryptographic failures occur when an application does not adequately protect information that should remain confidential. The Nested Easter Egg challenge demonstrates the risk of relying on security through obscurity and weak encoding instead of strong cryptographic protection.

The prerequisite Easter Egg revealed a Base64-encoded value. Decoding that value produced text that was further obscured with ROT13. Because both transformations were easily reversible and required no secret key, they concealed the information without securely protecting it. In a real application, using similar methods for sensitive information could allow an unauthorized user to recover data that was intended to remain hidden.

This challenge also reinforced a pattern encountered during the A04 Privacy Policy Inspection challenge, where obscured information could be transformed back into readable content. Recognizing that pattern helped identify the unusual decoded text as another layer to investigate.

## 2. Reconnaissance

Reconnaissance for the Nested Easter Egg challenge began with the Base64-encoded string recovered from the prerequisite Easter Egg challenge. That value was obtained from the `eastere.gg` file in the Juice Shop `/ftp/` directory after using the `%2500.md` file-access bypass.

The encoded value was examined as the starting point for the nested challenge. Because the output appeared to be Base64, the next step was to decode it inside the Kali Linux container and examine the result. This approach also followed the pattern seen during the A04 Privacy Policy Inspection challenge, where obscured information required further transformation to reveal its meaning.

## 3. Exploitation

The Nested Easter Egg was completed inside the authorized Lab_on_Silicon environment. After entering the Kali Linux container with `make shell`, the Base64 value recovered from the prerequisite Easter Egg challenge was decoded:

`echo 'L2d1ci9xcmlmL25lci9mYi9zaGFhbC9ndXJsL3V2cS9uYS9ybmZncmUvcnR0L2p2Z3V2YS9ndXIvcm5mZ3JlL3J0dA==' | base64 -d`

This produced another obscured value:

`/gur/qrif/ner/fb/shaal/gurl/uvq/na/rnfgre/rtt/jvguva/gur/rnfgre/rtt`

Because the result was not a usable path, ROT13 was applied:

`echo '/gur/qrif/ner/fb/shaal/gurl/uvq/na/rnfgre/rtt/jvguva/gur/rnfgre/rtt' | tr 'A-Za-z' 'N-ZA-Mn-za-m'`

The decoded result was:

`/the/devs/are/so/funny/they/hid/an/easter/egg/within/the/easter/egg`

The resulting path was opened on the local Juice Shop application at port 3000. The page displayed the hidden nested Easter egg, a rotating golden Earth in space, and the Nested Easter Egg challenge was marked as solved.

## 4. Evidence

The Nested Easter Egg challenge was successfully completed in the Lab_on_Silicon environment. The terminal capture shows the Base64 and ROT13 decoding process used to reveal the hidden path.

![Nested Easter Egg decoding](../../docs/screenshots/nested-easter-egg-decoding.png)

The Juice Shop Score Board confirms that the Nested Easter Egg challenge was successfully solved.

![Nested Easter Egg Score Board](../../docs/screenshots/nested-easter-egg-scoreboard.png)

## 5. Remediation

Applications should not rely on Base64, ROT13, or other reversible transformations to protect sensitive information. These techniques may obscure data, but they do not provide meaningful cryptographic protection because they can be reversed without a secret key.

Sensitive data should instead be protected using appropriate, modern cryptographic controls and secure key management. Server side access controls should also prevent unauthorized users from retrieving sensitive files or information in the first place. Using strong cryptography together with proper access controls provides defense in depth and reduces the risk of exposed information being recovered by an unauthorized user.

## 6. References

- OWASP Foundation. **OWASP Top 10:2021 — A02: Cryptographic Failures.**  
  https://owasp.org/Top10/A02_2021-Cryptographic_Failures/

- OWASP Foundation. **OWASP Juice Shop.**  
  https://owasp.org/www-project-juice-shop/

- OWASP Foundation. **Pwning OWASP Juice Shop — Official Companion Guide.**  
  https://pwning.owasp-juice.shop/

- GNU Coreutils. **base64 documentation.**  
  https://www.gnu.org/software/coreutils/manual/html_node/base64-invocation.html

- GNU Coreutils. **tr documentation.**  
  https://www.gnu.org/software/coreutils/manual/html_node/tr-invocation.html