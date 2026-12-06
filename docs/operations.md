# Operations runbook

This runbook explains how to operate the Lab_on_Silicon environment without unintentionally recreating containers or losing challenge progress. During normal lab work, prefer the safe commands below and reserve destructive commands for planned maintenance.

## Safe commands (never destroy challenge progress)

- `make verify` — verifies the default Juice Shop target and lab isolation.
- `make verify TARGET=nodegoat` — verifies the NodeGoat target and lab isolation.
- `make shell` — opens a Bash shell in the Kali container.
- `make lab-juice` — starts the Juice Shop profile without rebuilding the full lab.
- `make lab-nodegoat` — starts the NodeGoat and MongoDB profile without rebuilding the full lab.
- `docker compose ps` — displays the status of currently active services.
- `docker compose logs <service>` — displays logs for a service without recreating its container.

## Destructive commands (recreate containers, wipe progress)

- `make up` — recreates all containers.
- `make reset` — performs a full teardown and rebuild.
- `make down` — removes containers.
- `docker compose up --build` — rebuilds images and may recreate containers.

## Why

OWASP Juice Shop resets its SQLite database when the application starts as part of its self-healing design. Recreating the Juice Shop container can therefore reset Score Board progress.

For this reason, infrastructure changes should be grouped into a planned maintenance window rather than performed during active challenge work.

Source: https://help.owasp-juice.shop/part1/running.html

## Scoped rebuild for tool changes

When tools must be added or updated, limit the rebuild to the Kali image whenever possible:

```bash
docker compose build kali
docker compose up -d --no-deps kali
```

The `--no-deps` option is important because it prevents Compose from unnecessarily recreating dependent services.

## Maintenance windows

Prefer one planned teardown over repeated infrastructure changes. Group pending changes together, then perform the maintenance sequence:

```bash
make down
make up
make verify
```

After the maintenance window is complete and verification passes, avoid destructive commands during active challenge work.

## Evidence discipline

Capture Score Board and terminal evidence at the moment each challenge is solved. Do not defer evidence collection until the end of the project.

Terminal evidence should clearly show the command that was run and the resulting output. Screenshots should be saved with the related challenge or documentation so that each result can be traced back to the work that produced it.

## Maintenance findings

### Package availability check in the isolated lab

Before modifying the Kali Dockerfile, package availability for `ffuf` and `jq` was checked with the prescribed Compose command:

```bash
docker compose run --rm kali apt-cache policy ffuf jq
## Maintenance findings

### Package availability check in the isolated lab

Before modifying the Kali Dockerfile, package availability for `ffuf` and `jq` was checked with the prescribed Compose command:

```bash
docker compose run --rm kali apt-cache policy ffuf jq
```

The command could not locate either package because the existing Kali package index did not contain the required package information. Attempting `apt-get update` from the temporary Compose container also failed because the lab network intentionally blocks outbound internet access.

To verify availability without changing the lab's isolation configuration, the same Kali rolling base image was used in a disposable container:

```bash
docker run --rm kalilinux/kali-rolling sh -c 'apt-get update && apt-cache policy ffuf jq'
```

This check confirmed ARM64 candidate packages for both tools:

- `ffuf`: `2.3.0-1`
- `jq`: `1.8.2-1`

The lab's isolated network configuration was not changed for this verification.

### NodeGoat build context

The first full `make up` attempt stopped because `compose.yaml` referenced `build: ./nodegoat` before the NodeGoat source directory existed. A follow-up status check confirmed that no partial containers remained.

The NodeGoat source was then added from the official OWASP NodeGoat repository before the NodeGoat build was attempted again.

### NodeGoat startup behavior

The NodeGoat image built successfully, but the first container exited normally without producing application logs. Review of NodeGoat's upstream Compose configuration showed that the application expected an explicit startup sequence that waits for MongoDB, resets the database, and starts the application.

After adapting that startup behavior, NodeGoat remained running. Its logs confirmed a successful database connection and reset followed by the application listening on port `4000`.

### NodeGoat redirect behavior

A request from Kali to `http://nodegoat:4000` returned HTTP `302` with `Location: /login`. This confirmed that the application was reachable but redirected unauthenticated requests to its login page.

The isolation verification script was updated to follow normal HTTP redirects before evaluating the final status code. After this change, both:

- `make verify`
- `make verify TARGET=nodegoat`

completed successfully while outbound internet access from Kali remained blocked.

## `/ftp/` file-access pattern

The Confidential Document warm-up demonstrated that OWASP Juice Shop exposes files through the `/ftp/` directory. Browsing to `/ftp/` revealed several application files, including `acquisitions.md`.

Opening `acquisitions.md` provided access to the confidential Planned Acquisitions document and completed the Confidential Document challenge.

This warm-up establishes the `/ftp/` file-access pattern used by later challenges. The pattern is documented here so later file-access exercises can build on the same discovery without repeating the initial exploration.

Evidence: `Confidential-Document-Scoreboard.png`