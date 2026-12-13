# Challenge Writeup: A06 Vulnerable and Outdated Components — NodeGoat a9 Vulnerable Components

## Metadata

- **OWASP Top 10 (2021):** A06 — Vulnerable and Outdated Components
- **NodeGoat category:** A9 — Insecure Components
- **Challenge name:** Vulnerable Components (`marked@0.3.5`)
- **Difficulty:** N/A
- **Docker availability:** Enabled
- **Target:** OWASP NodeGoat
- **Date completed:** 2026-12-12
- **Student:** Kaitlyn Olcay
- **Tools used:** NodeGoat tutorial, browser, Docker Compose, npm

## 1. Vulnerability Summary

OWASP A06: Vulnerable and Outdated Components addresses the risks of using software libraries, frameworks, or dependencies with known security weaknesses. A relevant weakness is CWE-1104: Use of Unmaintained Third-Party Components.

In this lab, NodeGoat uses the vulnerable `marked@0.3.5` Markdown parser. The vulnerability was demonstrated through the Memos feature, where specially crafted Markdown was rendered as a link that executed JavaScript when clicked. In a real application, vulnerable dependencies can expose users or application data to attacks even when the rest of the application is functioning as intended.

## 2. Reconnaissance

The NodeGoat A9 Insecure Components tutorial was reviewed to understand the vulnerable dependency and how the Memos feature processes Markdown input. The tutorial identified the Marked library as the component involved in the demonstration.

Because NodeGoat required authentication, the application's `artifacts/db-reset.js` seed script was inspected to locate the provided test credentials rather than assuming a username and password. After logging in, the Memos feature was identified as the location used to test the tutorial-provided Markdown input.

The installed Marked version was also verified directly from the running NodeGoat container:

`docker compose exec nodegoat npm list marked --depth=0`

The command confirmed that NodeGoat was using `marked@0.3.5`, providing a clear target for the vulnerability demonstration.

## 3. Exploitation

After logging into NodeGoat, the Memos feature was used to test the Markdown strings provided in the A9 Insecure Components tutorial. The first test rendered only `)`, while the second produced a blank memo. The third test successfully rendered **“I'm here!”** as a clickable link.

Clicking the **“I'm here!”** link caused JavaScript to execute and displayed an alert containing `1`. This demonstrated that the vulnerable Marked component allowed the tutorial-provided input to produce executable JavaScript through the application's Markdown processing.

## 4. Evidence

The installed dependency was verified from the running NodeGoat container. The terminal output confirms that the application uses `marked@0.3.5`.

![NodeGoat installed Marked version](../../docs/screenshots/a06-nodegoat-marked-version.png)

The vulnerability was successfully demonstrated through the Memos feature. Clicking the tutorial-provided Markdown link caused JavaScript to execute and display an alert containing `1`.

![NodeGoat Marked XSS alert](../../docs/screenshots/a06-nodegoat-marked-xss-alert.png)

Together, these results confirm the vulnerable component version and demonstrate its insecure behavior within the authorized Lab_on_Silicon environment.

## 5. Remediation

The vulnerable `marked@0.3.5` dependency should be replaced with a maintained version that addresses the known security weakness. Applications should also track dependency versions, regularly scan them for known vulnerabilities, and apply security updates in a timely manner.

As defense in depth, applications should validate and safely handle user-controlled content before rendering it in the browser. Combining secure input handling with regular dependency monitoring reduces the risk created by vulnerable third-party components.

## 6. References

- OWASP. **OWASP Top 10:2021 — A06: Vulnerable and Outdated Components.**  
  https://owasp.org/Top10/A06_2021-Vulnerable_and_Outdated_Components/

- OWASP. **NodeGoat.**  
  https://github.com/OWASP/NodeGoat

- MITRE. **CWE-1104: Use of Unmaintained Third-Party Components.**  
  https://cwe.mitre.org/data/definitions/1104.html

- Snyk. **Vulnerability Report for OWASP/NodeGoat — `marked@0.3.5`.**  
  https://snyk.io/test/github/OWASP/NodeGoat