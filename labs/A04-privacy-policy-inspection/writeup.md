# Challenge Writeup: A04 Insecure Design — Privacy Policy Inspection

## Metadata

- **OWASP Top 10 (2021):** A04 Insecure Design
- **Juice Shop category:** Security through Obscurity
- **Challenge name:** Privacy Policy Inspection
- **Difficulty:** 3★
- **Docker availability:** Enabled
- **Juice Shop version:** v20.3.0
- **Date completed:** 2026-12-04
- **Student:** Kaitlyn Olcay
- **Tools used:** Safari, Safari Web Inspector

## 1. Vulnerability Summary

The Privacy Policy Inspection challenge demonstrates the weakness of relying on hidden or obscure information as a security mechanism. Information that is present in a web application's client-side content can potentially be discovered even when it is not obvious during normal use.

In this challenge, portions of the Privacy Policy contained specially marked text that provided clues to a hidden application path. The information was visible in the page's HTML through browser developer tools.

Lab_on_Silicon maps this exercise to A04 Insecure Design because the challenge demonstrates a design decision that relies on obscurity rather than a meaningful security control. Hidden paths and unusual client-side presentation should not be treated as protection for sensitive functionality.

## 2. Reconnaissance

The challenge began by visiting and reading the OWASP Juice Shop Privacy Policy. This also completed the introductory 1★ Privacy Policy challenge.

While reviewing the policy, several portions of text displayed an unusual glowing or highlighted effect when the pointer moved over them. Because the challenge hint referred to "particularly hot sections," these areas were examined more closely.

Safari Web Inspector was used to inspect the HTML associated with the highlighted text. The suspicious elements used the CSS class:

```html
<span class="hot">...</span>
```

Inspecting the page revealed six relevant text fragments:

1. `http://127.0.0.1`
2. `We may also`
3. `instruct you`
4. `to refuse all`
5. `reasonably necessary`
6. `responsibility`

The fragments appeared inside otherwise ordinary Privacy Policy text, making the hidden information easy to overlook during a normal reading of the page.

## 3. Exploitation

The text contained in the `hot` elements was interpreted as components of a hidden application path.

Spaces were converted into path separators and the fragments were combined in their original order. The Juice Shop port was included with the local host address.

This produced the following path:

```text
http://127.0.0.1:3000/we/may/also/instruct/you/to/refuse/all/reasonably/necessary/responsibility
```

The reconstructed path was visited in the browser.

The important security lesson was not simply discovering an unusual URL. The challenge demonstrated that obscuring information inside ordinary page content does not provide meaningful protection when the information remains accessible to the client.

The technique also provides useful preparation for later challenges that use hidden or encoded information. Recognizing that apparently ordinary content may contain deliberately concealed clues will be useful when investigating the A02 challenge.

## 4. Evidence

The primary completion evidence is:

- `A04-Privacy-Policy-Inspection-Scoreboard.png`

The screenshot shows **Privacy Policy Inspection** highlighted as solved on the OWASP Juice Shop Score Board under the Security through Obscurity category.

Additional reconnaissance evidence included Safari Web Inspector views showing the `class="hot"` elements embedded within the Privacy Policy.

Together, this evidence demonstrates both the discovery process and successful completion of the 3★ challenge.

## 5. Remediation

Security-sensitive resources should never depend on hidden URLs, unusual naming, CSS styling, or other forms of obscurity for protection.

Applications should enforce authorization on the server for any resource that should not be publicly accessible. A user who discovers or directly requests a hidden path should still be denied access unless the user's identity and permissions authorize that access.

Client-side HTML, JavaScript, CSS, and other resources delivered to a browser should also be treated as discoverable. Sensitive information should not be placed in client-side content with the expectation that users will not inspect it.

Defense in depth can include strong server-side authorization, careful review of information exposed to the browser, and testing for sensitive information or hidden functionality that may unintentionally be accessible to unauthenticated users.

## 6. References

- OWASP Top 10 (2021): A04 Insecure Design
- OWASP Juice Shop v20.3.0
- OWASP Juice Shop Companion Guide — Security through Obscurity
- Safari Web Inspector