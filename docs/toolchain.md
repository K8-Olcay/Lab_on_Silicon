INSTALLED VERSIONS:

HomeBrew 
    - HomeBrew 7.0.10

    Command to INSTALL:
                    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"


Docker CLI
    - Docker version 29.9.2

    Command to INSTALL Docker and Compose:
                                        brew install docker docker-compose

Docker Compose
    - Docker Compose version 5.6.1

    Docker Compose CLI Plugin Setup:
        mkdir -p ~/.docker/cli-plugins
        ln -sfn "$(brew --prefix)/opt/docker-compose/bin/docker-compose" ~/.docker/cli-plugins/docker-compose

    Verification:
    docker compose version

    Result: Docker Compose version 5.6.1


Colima
    - Colima 0.10.3

    Command to INSTALL:
                    brew install colima

    Command to START:
                    colima start --cpu 4 --memory 12 --disk 80 --vm-type vz --vz-rosetta --mount-type virtiofs


Lima (Colima Dependency)
    - Lima 2.2.1
    installed with Colima command


OTHER COMMANDS USED:

PULL KALI:
            docker pull kalilinux/kali-rolling

RUN KALI:
            docker run --rm -it kalilinux/kali-rolling /bin/bash

            screenshots/Kali Shell.png

            Figure 1. Kali Linux container running on Apple Silicon.

PULL JUICE SHOP:
                docker pull bkimminich/juice-shop:v20.3.0

RUN JUICE SHOP:
                docker run -d --name juice-shop-test -p 127.0.0.1:3000:3000 bkimminich/juice-shop:v20.3.0
                
                screenshots/Juice Shop Welcome Page.png

                Figure 2. OWASP Juice Shop running in the lab environment.

VERIFICATION RESULTS:

Kali Linux Verification-
OS: Kali GNU/Linux Rolling
Architecture: aarch64
Nmap Check: which nmap returned no result.
Installed Packages: apt list --installed | wc -l returned 80

Juice Shop Verification-
Application loaded successfully at:
http://127.0.0.1:3000
Container status verified with:
docker ps
Result:
127.0.0.1:3000->3000/tcp

ARM64 VERIFICATION-
Kali:
docker inspect kalilinux/kali-rolling --format '{{.Architecture}}'
Result: arm64

Juice Shop:
docker inspect bkimminich/juice-shop:v20.3.0 --format '{{.Architecture}}'
Result: arm64


ISSUES ENCOUNTERED:

1) Rosetta 2 Warning
    When starting Colima with the --vz-rosetta option, the following warning appeared:
        Unable to enable Rosetta: Rosetta2 is not installed
    Colima continued starting successfully despite the warning. Running colima status confirmed that Colima was operating with the following configuration:
        Virtualization: macOS Virtualization.Framework
        Architecture: aarch64
        Runtime: Docker
        Mount type: virtiofs

    Resolution - No immediate change was required. Colima was allowed to continue running natively using the aarch64 architecture. Rosetta can be installed later if testing requires an x86_64/amd64-only container.

## Toolchain update — 2026-12-03

### Kali tooling

The Kali lab image was extended with two additional command-line tools:

- `ffuf` — added for web fuzzing and JSON-based request testing.
- `jq` — added for parsing and inspecting JSON output.

Package availability was verified before the Dockerfile was modified. Because the lab network intentionally blocks outbound internet access, the original Compose-based package check could not refresh the Kali package index. Availability was therefore verified using a disposable container based on the same `kalilinux/kali-rolling` image without changing the lab's isolation configuration.

The package check identified the following ARM64 candidates:

- `ffuf`: `2.3.0-1`
- `jq`: `1.8.2-1`

### Lab wordlist

A deliberately small password wordlist was added at:

`kali/wordlists/lab-common-passwords.txt`

The entries were selected from:

- Source: SecLists — `Passwords/Common-Credentials/10-million-password-list-top-100.txt`
- Repository: https://github.com/danielmiessler/SecLists
- License: MIT

The smaller list keeps the lab image lightweight and makes controlled lab exercises faster. For realistic authorized security testing, a larger purpose-appropriate wordlist should be used.

Additional provenance information is recorded in `kali/wordlists/README.md`.

### Scoped Kali rebuilds

When Kali tooling must be changed without recreating the vulnerable application targets, rebuild only the Kali image:

```bash
docker compose build kali
docker compose up -d --no-deps kali
```

The `--no-deps` option limits the operation to Kali rather than unnecessarily recreating related services.

For normal challenge work, infrastructure should remain unchanged after the planned maintenance window. Operational guidance is documented in `docs/operations.md`.