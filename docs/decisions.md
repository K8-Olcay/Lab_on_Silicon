# Design Decisions

This document records the key architecture and security decisions made for Lab_on_Silicon. Each decision explains the project context, the approach selected, and the benefit of that choice.

## ADR-001: Egress Closed After Setup, Not Before

**Context:** Initial setup required outbound access to build the Kali image and pull the required container images. Once the runtime toolset was established, continued outbound access created unnecessary risk.

**Decision:** Disable IP masquerading on `lab-net` after setup was complete.

**Benefit:** Running lab containers are prevented from reaching the internet, making the environment provably contained rather than only partially isolated. Docker image pulls and builds remain unaffected because they use the Docker daemon's network rather than `lab-net`.

## ADR-002: Service-Scoped Rebuilds for Tool Changes

**Context:** Recreating the Juice Shop container resets its SQLite database, which can erase completed challenge progress.

**Decision:** When Kali requires new tools or configuration changes, rebuild only the Kali service with `docker compose build kali && docker compose up -d --no-deps kali`.

**Benefit:** Rebuilding only Kali preserves Juice Shop challenge progress, while `--no-deps` prevents Docker Compose from unnecessarily recreating dependent services.

## ADR-003: Per-Target Compose Profiles

**Context:** Juice Shop and NodeGoat have different runtime requirements, including NodeGoat's dependency on MongoDB.

**Decision:** Assign separate `juice` and `nodegoat` Compose profiles while leaving Kali unprofiled. Use `make lab-juice` or `make lab-nodegoat` to start only the services required for the selected target.

**Benefit:** Each target starts with only the services it needs and can begin from a known fresh state. Because `docker compose down` does not automatically stop inactive profiled services, `make down` and `make reset` use `--profile "*"` to include all profiles.

## ADR-004: NodeGoat Supersedes Juice Shop for A06 and A10

**Context:** The selected Juice Shop A06 challenge required a difficult prerequisite and OSINT, while its A10 SSRF path depended on a Docker disabled prerequisite.

**Decision:** Map A06 to NodeGoat `a9` using the vulnerable `marked@0.3.5` component and A10 to NodeGoat's `/research` SSRF vulnerability.

**Benefit:** Both categories become reproducible, prerequisite free exercises within the isolated lab, increasing executable OWASP Top 10 coverage from 7 to 9 of 10 categories.

## ADR-005: A02 Stays with Juice Shop

**Context:** NodeGoat's A02-adjacent tutorial page is primarily a reading exercise, and its described attack mechanics would require network sniffing or database access that is not reproducible within the air gapped lab.

**Decision:** Keep A02 mapped to Juice Shop's Nested Easter Egg challenge and accept its Easter Egg prerequisite.

**Benefit:** A02 remains a real, executable exercise rather than a conceptual demonstration, while keeping the lab's isolation and safety controls intact.

## ADR-006: A Kali Listener Instead of the Tutorial's External Attacker Site

**Context:** NodeGoat's SSRF tutorial uses an external attacker controlled site, but Lab_on_Silicon intentionally blocks outbound internet access from running containers.

**Decision:** Use an HTTP listener on Kali at `http://kali:8080` as the controlled SSRF destination instead of an external host.

**Benefit:** This keeps the exercise fully offline while demonstrating the more relevant SSRF risk of a server reaching an internal resource it should not normally access. The failed external request provides evidence that egress remains closed, while the successful Kali request demonstrates that the SSRF vulnerability is still exploitable inside the isolated network. The Kali listener also provides timestamped evidence that NodeGoat initiated the internal HTTP request.

## ADR-007: No Web UI That Executes Docker Commands

**Context:** A web interface with controls such as "Start Testing" would require access to Docker in order to start and manage lab containers.

**Decision:** Use a static catalog generated from the project manifest together with `make` targets instead of allowing the web interface to execute Docker commands.

**Benefit:** This avoids exposing the Docker socket through a local web endpoint and prevents the project from introducing an unnecessary command execution risk. The static catalog also remains usable offline, which supports the lab's isolation focused design.

## ADR-008: A08 Remains a Documented Gap

**Context:** Juice Shop's deserialization challenges are Docker disabled, while NodeGoat does not provide an equivalent deserialization exercise for A08.

**Decision:** Keep A08 as a documented coverage gap rather than enabling `NODE_ENV=unsafe` simply to force an executable challenge.

**Benefit:** This preserves the lab's safety model instead of weakening isolation for the sake of complete category coverage. Documenting the limitation and identifying it as a future roadmap item provides a more honest representation of the project's capabilities and trade offs.