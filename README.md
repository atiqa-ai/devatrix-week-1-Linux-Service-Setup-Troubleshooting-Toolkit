[# Linux Service Setup & Troubleshooting Toolkit

Devatrix Technologies — Week 1: Linux, Git & Networking Foundations.

## Problem and solution

Manual service setup, unreliable process identification and unclear network failures make basic Linux operations difficult to reproduce. This toolkit automates local service setup, startup and shutdown, captures logs, verifies service health and provides a structured troubleshooting lab. The application is a small HTML page served by Python's standard-library HTTP server.

## Requirements

Use a personal Linux lab VM as a non-root user, with Bash, Python 3.9+, Linux pidfd support, Git, curl, ss, getent and standard utilities. See [dependencies.txt](dependencies.txt). No pip packages, cloud accounts or paid services are required. On compatible Ubuntu systems, missing tools can be installed with `sudo apt install python3 git curl iproute2 libc-bin procps coreutils util-linux grep bash` if necessary. Do not run the toolkit itself with sudo.

## Architecture

`Bash scripts -> Python HTTP server -> local HTML page`

The server binds to 127.0.0.1 (loopback) on TCP port 8080 by default. The source page is copied into `run/www/`; logs and process identity are kept outside the served directory. The Python helper validates process ownership, command line, executable, start time and boot ID before sending SIGTERM through a Linux pidfd. A lifecycle lock serializes setup, start and stop operations.

## Setup and operation

From the repository root:

```bash
./src/setup.sh
./src/setup.sh
./src/start.sh
curl --noproxy '*' -i http://127.0.0.1:8080/
./src/health.sh
head -n 1 run/service.pid
ss -ltnp 'sport = :8080'
tail -n 20 logs/service.log
./src/stop.sh
```

The health script is introduced through the required feature-branch pull request. The full sequence assumes that change is present. `setup.sh` preserves existing runtime page, permission-test file and logs; after editing the source page, stop the service and explicitly copy the updated source to `run/www/index.html` if desired. Setup does not automatically repair an intentionally restricted file.

The default port is 8080; to start on an alternative unused non-privileged port, use `SERVICE_PORT=8082 ./src/start.sh`. Stop the existing instance first. Health and stop read the port from the recorded process identity. `.env.example` documents the configuration; scripts do not automatically source `.env` files. Commands in the documentation assume the default port.

## Verified lab results — 4 December 2026

| Validation | Observed result |
|---|---|
| Setup idempotency | Two consecutive setups; all three SHA-256 checks passed |
| Local HTTP service | HTTP 200; 1,162-byte HTML page; loopback port 8080 |
| Duplicate startup | PID unchanged (110973) |
| Wrong port / stopped service | Connection refused (curl exit 7); HTTP 200 restored |
| File permissions | Mode 644 → 000 → 644; HTTP 200 → 404 → 200 |
| Health check | Healthy / stopped / recovered exit codes 0 / 1 / 0 |
| Occupied port | Start refused (exit 1); disposable listener survived |
| Stale PID record | Unrelated sleep process survived; stale record removed |
| Fresh clone | Setup twice, start, HTTP 200, health and stop succeeded |

17 of 19 planned acceptance tests passed. Repository security review and PR/mentor review remain partial. No failed acceptance tests were reported. Tests ran on the user's Linux lab machine with Python 3.14.4, Git 2.53.0, curl 8.18.0 and iproute2 6.19.0. Fresh-clone testing used the feature branch on the same machine, not a separate machine. 
<img width="1821" height="992" alt="image" src="https://github.com/user-attachments/assets/beeebad2-003f-4a7c-942f-7ea88b875569" />


## Investigation and testing

- [Networking investigation](docs/networking.md)
- [Troubleshooting scenarios](docs/troubleshooting.md)
- [QA test plan and results](docs/test-results.md)
- [Git workflow](docs/git-workflow.md)
- [Evidence directory](evidence/README.md)

## Known limits

This is an educational, single-user Linux lab, not a production HTTP server or service supervisor. No TLS, authentication, external exposure, persistence across reboot, or automatic restart is provided. Requires Linux pidfd support; the setup script checks it. The runtime page and log persist between runs. If the identity record is malformed, or a process cannot be safely identified, inspect manually instead of killing arbitrary processes. If a start is interrupted before its PID record is written, an untracked listener may need manual investigation. The project assumes the repository and runtime directories are controlled by the lab user. Do not point it at sensitive directories or use it on other machines.

## Attribution

Assignment: Devatrix Technologies, DevOps Engineer & Cloud Infrastructure, Week 1 brief (2026–27). Technical references for learning: [Python http.server](https://docs.python.org/3/library/http.server.html), [Python os](https://docs.python.org/3/library/os.html), [curl manual](https://curl.se/docs/manpage.html), [Git documentation](https://git-scm.com/docs), [Ubuntu command line tutorial](https://ubuntu.com/tutorials/command-line-for-beginners). Review and understand the implementation before submitting; follow the program's originality and attribution policy.

## Submission

Public repository: [https://github.com/atiqa-ai/devatrix-week-1-Linux-Service-Setup-Troubleshooting-Toolkit](https://github.com/atiqa-ai/devatrix-week-1-Linux-Service-Setup-Troubleshooting-Toolkit).
Health-check branch: `feature/health-check`. Pull request URL: pending confirmation.
Mentor review: pending.
Lab execution: functional and safety tests verified. Final evidence sanitization, screenshots and portal submission: pending confirmation.
](https://github.com/atiqa-ai/devatrix-week-1-Linux-Service-Setup-Troubleshooting-Toolkit/tree/feature/health-check)
