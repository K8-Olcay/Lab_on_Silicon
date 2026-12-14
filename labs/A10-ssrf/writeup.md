# Challenge Writeup: A10 Server-Side Request Forgery (SSRF) — NodeGoat Research

## Metadata

- **OWASP Top 10 (2021):** A10 — Server-Side Request Forgery (SSRF)
- **NodeGoat feature:** Research
- **Challenge name:** SSRF — Air-Gapped Adaptation
- **Difficulty:** N/A
- **Docker availability:** Enabled
- **Target:** OWASP NodeGoat
- **Date completed:** 2026-12-13
- **Student:** Kaitlyn Olcay
- **Tools used:** Browser, Docker Compose, Kali Linux, Python HTTP server, Node.js

## 1. Vulnerability Summary

OWASP A10: Server-Side Request Forgery (SSRF) occurs when an application accepts a user controlled URL and makes a server side request without properly validating the destination. A relevant weakness is CWE-918: Server Side Request Forgery (SSRF).

In this lab, NodeGoat's Research feature builds a URL from user supplied parameters and sends the request with `needle.get()`. By directing this request to the internal Kali container, NodeGoat was able to contact a host on the lab's container network. In a real application, SSRF could allow an attacker to make the server access internal systems or other destinations that the attacker could not normally reach directly.

## 2. Reconnaissance

The NodeGoat Research feature was first tested with the external Yahoo Finance URL provided in the lab instructions. The page displayed the stock information heading but returned no stock data, which was consistent with the lab's restricted outbound network access.

The Research route was then inspected in `app/routes/research.js`. The code showed that NodeGoat combines the user controlled `url` and `symbol` parameters and passes the result to `needle.get()`, causing the server to make the HTTP request.

The source review also showed that `symbol` must contain a value before the request is made. This guided the internal test by using `url=http://kali:8080` and `symbol=/`, which combine to form `http://kali:8080/`.

## 3. Exploitation

A Python HTTP server was started inside the Kali container to provide a controlled internal destination:

`docker compose exec kali python3 -m http.server 8080`

A Python HTTP server was used instead of `nc` because NodeGoat's request handling expects a valid HTTP response. Using `python3 -m http.server` provides a well formed response and allows the SSRF behavior to be demonstrated without introducing an unrelated NodeGoat crash.

The authenticated Research request was triggered from the browser using:

`http://127.0.0.1:4000/research?url=http://kali:8080&symbol=/`

From the authenticated NodeGoat Research page, the request parameters were set to `url=http://kali:8080` and `symbol=/`. NodeGoat combined these values into `http://kali:8080/` and issued the request from the server.

The Kali listener recorded an inbound `GET / HTTP/1.1` request with a `200` response. This demonstrated that user controlled input in the Research feature could cause the NodeGoat server to make a request to another host on the internal container network.

## 4. Evidence

The external Research request returned no stock data, supporting the expected outbound network restriction in the lab.

![External request returned no stock data](../../docs/screenshots/a10-nodegoat-external-request-failed.png)

The NodeGoat source shows that the Research route builds a URL from user-controlled input and passes it to `needle.get()`.

![NodeGoat Research route source code](../../docs/screenshots/a10-nodegoat-ssrf-source-code.png)

The Kali HTTP server recorded the internal request after the NodeGoat Research page was directed to `http://kali:8080/`. The second `GET / HTTP/1.1` entry is the SSRF demonstration; the earlier entry was produced during the connectivity check.

![Kali listener receiving the NodeGoat request](../../docs/screenshots/a10-nodegoat-ssrf-kali-listener.png)

Together, the source code and listener evidence show that user controlled input caused the NodeGoat server to issue an HTTP request to another host within the isolated container network.

## 5. Remediation

The Research feature should not allow users to freely control the destination of server side requests. User supplied URLs should be validated against an allowlist of approved protocols, hosts, and ports before a request is made.

As defense in depth, internal services should be separated through network segmentation and unnecessary internal or outbound connections should be blocked by default. These controls reduce the chance that an SSRF vulnerability could be used to reach internal systems or other unauthorized destinations.

## 6. References

- OWASP. **OWASP Top 10:2021 — A10: Server-Side Request Forgery (SSRF).**  
  https://owasp.org/Top10/A10_2021-Server-Side_Request_Forgery_%28SSRF%29/

- OWASP. **NodeGoat.**  
  https://github.com/OWASP/NodeGoat

- MITRE. **CWE-918: Server-Side Request Forgery (SSRF).**  
  https://cwe.mitre.org/data/definitions/918.html

- Python Software Foundation. **`http.server` Documentation.**  
  https://docs.python.org/3/library/http.server.html