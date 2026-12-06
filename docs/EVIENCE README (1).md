# Execution evidence

Collected on 4 December 2026. The evidence below is recorded in the local project. This documentation update does not replace raw evidence.

| File | Purpose |
|---|---|
| environment.txt | Tool versions and prerequisite checks |
| setup-validation.txt | Repeated setup and hash verification |
| service-validation.txt | HTTP, PID, logs, duplicate startup and recovery |
| networking-outputs.txt | Hostname, DNS, TCP and HTTP trace |
| fault-01-wrong-port.txt | Wrong-port diagnosis and recovery |
| fault-02-stopped-service.txt | Stopped-service diagnosis and restart |
| fault-03-permissions.txt | Permission failure and recovery |
| health-check-results.txt | Exit codes 0, 1 and 0 |
| qa-repeated-shutdown.txt | Safe stop and repeated stop |
| qa-port-conflict.txt | Occupied port and unrelated listener protection |
| qa-stale-pid.txt | Stale record and unrelated process protection |
| qa-fresh-clone.txt | Reproducibility from feature branch |
| qa-security-review.txt | Initial tracked-file and ignore-rule review |

13 text files, 552 lines before final normalization/redaction. Screenshots have not been independently reviewed. Add actual screenshots of the running page and relevant test outputs; redact personal paths, usernames, host identifiers and any secrets. Keep raw runtime logs and PID files ignored. Do not publish secrets or hypothetical output. Current-file redaction does not erase earlier Git history.
