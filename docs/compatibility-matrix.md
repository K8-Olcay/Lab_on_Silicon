# Compatibility Matrix

This document records the tested compatibility of the main Lab_on_Silicon components on the ARM64 lab environment.

| Component | Version | ARM64 Native? | Status | Notes |
|---|---|---|---|---|
| `kalilinux/kali-rolling` | Pinned build | Yes | Working | Minimal Kali base with required lab tools added through the Dockerfile |
| `bkimminich/juice-shop` | v20.3.0 | Yes | Working | A08 and most XSS challenges are Docker-disabled |
| NodeGoat | 1.3.0 | Yes | Working | Runs on the NodeGoat container built for `linux/arm64`; legacy runtime accepted within the contained lab |
| `mongo` | 4.4 | Yes | Working | Required by NodeGoat; legacy/EOL dependency retained for compatibility |
| NodeGoat a6 (A02 claim) | N/A | N/A | Not usable | Reading-focused page rather than a reproducible hands-on exercise for this lab |

## Accepted Risks

NodeGoat and its MongoDB dependency rely on legacy runtime components that would not be appropriate choices for a new production application. They are retained only because they support the intentionally vulnerable NodeGoat training target inside the isolated Lab_on_Silicon environment.

This risk is accepted because the environment is designed for controlled security education, uses restricted container networking, and does not treat these legacy components as production ready software. Future compatibility work should continue to document these dependencies rather than hiding or silently upgrading them in ways that could change the behavior of the training exercises.