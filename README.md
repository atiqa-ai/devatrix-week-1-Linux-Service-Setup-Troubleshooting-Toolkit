# Linux Service Setup & Troubleshooting Toolkit

**Devatrix Technologies — Week 1 | Linux, Git & Networking Foundations**

A Linux service should be easy to start, straightforward to diagnose when it fails, and safe to stop. This toolkit automates those operations for a local HTTP service and provides a reproducible lab for investigating network, process and file permission failures.

## Overview

Manual service setup can lead to inconsistent configurations, duplicate processes and unsafe shutdowns. This project uses Bash to automate service management, Python to serve a sample HTML page, and standard Linux utilities to investigate failures and verify recovery.

The toolkit covers:

- Idempotent setup with prerequisite checks and runtime directory creation.
- Controlled service startup and shutdown with PID tracking and persistent logs.
- Health checks for process identity, TCP listening address, HTTP status and expected page content.
- DNS, hostname resolution, TCP and HTTP request investigation.
- Controlled fault simulations, root cause analysis and recovery.
- Process safety testing, fresh-clone validation and Git-based collaboration.

## Technology Stack

| Technology | Purpose |
| --- | --- |
| Bash | Setup, lifecycle automation and health checks |
| Python 3 | Local HTTP server and process identity validation |
| Linux `/proc` and pidfd | Process inspection and safe signalling |
| curl | HTTP requests, response validation and connectivity testing |
| ss | TCP listening port inspection |
| getent / nslookup | Hostname resolution and DNS investigation |
| Git / GitHub | Version control, feature branches and pull requests |
| HTML / CSS | Sample application served by the toolkit |

## Architecture

```text
Linux lab
  |
  +-- Bash lifecycle scripts (setup / start / stop)
  |     +-- Python process guard
  |     +-- Lifecycle lock and PID record
  |     +-- Service logs
  |
  +-- Python HTTP server (127.0.0.1:8080)
  |     +-- run/www/index.html
  |     +-- run/www/permission-test.txt
  |
  +-- Health check (process + TCP port + HTTP response)
```

The service binds to the loopback interface and listens on TCP port 8080 by default. Runtime content is stored in `run/www/`; service logs and the process identity record remain outside the served directory.

Before signalling a process, the Python helper checks its ownership, executable, command line, start time and boot ID. Shutdown uses SIGTERM through a Linux pidfd rather than signalling an unverified numeric PID. A lifecycle lock serializes setup, startup and shutdown operations.

## Repository Structure

```text
.
├── src/
│   ├── common.sh
│   ├── setup.sh
│   ├── start.sh
│   ├── stop.sh
│   ├── health.sh
│   ├── process_guard.py
│   └── web/index.html
├── docs/                    # Networking, troubleshooting, QA and Git workflow
├── evidence/                # Recorded test outputs and visual evidence
├── .env.example
├── .gitignore
├── dependencies.txt
└── README.md
```

The complete structure includes the health-check feature and final QA evidence. The `run/` and `logs/` directories are created locally during setup and excluded from version control.

## Getting Started

### Prerequisites

Use a personal Linux lab environment as a non-root user. The toolkit requires Bash, Python 3.9+ with Linux pidfd support, Git, curl, `ss`, `getent` and standard Linux utilities. See [dependencies.txt](dependencies.txt) for details.

On compatible Ubuntu systems, install missing dependencies if needed:

```bash
sudo apt install python3 git curl iproute2 libc-bin procps coreutils util-linux grep bash
```

No Python packages, cloud accounts or paid infrastructure are required. Do not run the toolkit itself with `sudo`.

### Clone the repository

The complete health-check implementation was tested on `feature/health-check`. Until that feature is merged, clone the tested branch:

```bash
git clone --branch feature/health-check https://github.com/atiqa-ai/devatrix-week-1-Linux-Service-Setup-Troubleshooting-Toolkit.git
cd devatrix-week-1-Linux-Service-Setup-Troubleshooting-Toolkit
```

### 1. Set up the environment

```bash
./src/setup.sh
./src/setup.sh
```

Setup creates the runtime directory, sample page, permission-test file and log file. Running it again preserves existing runtime content. The lab test confirmed that all three file checksums remained unchanged after repeated setup.

<img src="https://github.com/user-attachments/assets/49c075f5-1a6b-49db-b79a-44e3827bbf2a" alt="Repeated setup and SHA-256 file integrity checks" width="1100" />

### 2. Start the service

```bash
./src/start.sh
curl --noproxy '*' -i http://127.0.0.1:8080/
```

Open `http://127.0.0.1:8080/` in a browser on the same Linux machine. The sample application returned HTTP 200 during testing. Repeating the startup command while the managed service was running preserved its PID.

<img src="https://github.com/user-attachments/assets/23cd371a-380d-4cf5-9f4d-c20597a27191" alt="Devatrix sample application running on localhost port 8080" width="1000" />

### 3. Check service health

```bash
./src/health.sh
head -n 1 run/service.pid
ss -ltnp 'sport = :8080'
tail -n 20 logs/service.log
```

The health script verifies process identity, the listening endpoint, HTTP 200 and expected application content. It returns exit code 0 for a healthy service and a nonzero code when validation fails.

<img src="https://github.com/user-attachments/assets/bae40cfb-3813-4c92-84e0-3223d0a653a1" alt="Service health check showing PID, TCP port and HTTP validation" width="1100" />

### 4. Stop the service

```bash
./src/stop.sh
```

The stop script terminates only the verified managed process and removes its PID record. Repeated shutdown was tested successfully without signalling another process.

### Configuration

| Setting | Value |
| --- | --- |
| Bind address | `127.0.0.1` |
| Default port | `8080` |
| Runtime web directory | `run/www/` |
| PID record | `run/service.pid` |
| Service log | `logs/service.log` |

To use a different unused, non-privileged port, stop the existing service first:

```bash
./src/stop.sh
SERVICE_PORT=8082 ./src/start.sh
./src/health.sh
```

The health and stop scripts read the recorded port. `.env.example` documents the configuration; the scripts do not automatically load `.env` files. Examples elsewhere in the documentation use port 8080.

Setup does not overwrite an existing runtime page or repair intentionally restricted file permissions. After editing the source page, stop the service and explicitly copy the updated page to the runtime directory if needed:

```bash
./src/stop.sh
cp src/web/index.html run/www/index.html
```

## Networking Investigation

The lab traced a request from hostname resolution through the TCP connection to the HTTP response. The `localhost` name resolved to loopback addresses, an external DNS lookup resolved `example.com`, and curl connected to the service on `127.0.0.1:8080` and received HTTP 200.

```bash
getent hosts localhost
getent ahostsv4 localhost
ss -ltnp 'sport = :8080'
curl --noproxy '*' -4 -v http://localhost:8080/
```

See the [networking investigation](docs/networking.md) and [recorded network outputs](evidence/networking-outputs.txt).

## Troubleshooting and Recovery

Three controlled failures were reproduced in the lab. Each was investigated using Linux diagnostic commands and resolved by addressing its root cause.

| Failure scenario | Observed symptom | Corrective action | Recovery |
| --- | --- | --- | --- |
| Wrong port | Connection refused; curl exit 7 | Request the actual listening port, 8080 | HTTP 200 |
| Stopped service | No listener; curl exit 7 | Restart the managed service | HTTP 200 |
| File permission failure | Permission denied; HTTP 404 | Restore the test file permissions from `000` to `644` | HTTP 200 |

The permission test demonstrated that an HTTP 404 does not always mean the file is missing. The file still existed, but Python's HTTP server could not read it. File inspection identified the permission problem, and restoring access recovered the response.

<img src="https://github.com/user-attachments/assets/fa0f795b-9ead-4cef-90fb-10dcda96e3d5" alt="File permission fault showing denied access and successful HTTP recovery" width="1100" />

See [troubleshooting notes](docs/troubleshooting.md) for the investigation steps, root causes and recorded evidence.

## Process Safety and QA

Safety tests confirmed that the toolkit rejected startup when another process occupied port 8080, refused to signal an unrelated process referenced by a stale PID record, removed that stale record and handled repeated shutdown safely.

<img src="https://github.com/user-attachments/assets/80ecd7e4-41eb-423e-803b-2b4731e50789" alt="Occupied-port and stale PID protection test outputs" width="1100" />

### Test Results

The following results were recorded on 4 December 2026 using a normal Linux user account. The tested environment included Python 3.14.4, Git 2.53.0, curl 8.18.0 and iproute2 6.19.0.

| Validation | Observed result |
| --- | --- |
| Setup integrity | 3/3 SHA-256 checks passed |
| Mandatory fault scenarios | 3/3 reproduced and resolved |
| Health-check scenarios | 3/3 passed (healthy, stopped, recovered) |
| Duplicate startup | Original PID preserved |
| Occupied-port and stale PID protection | Unrelated test processes remained running |
| Fresh-clone reproducibility | Setup twice, startup, HTTP 200, health check and shutdown passed |
| Overall QA acceptance cases | 17 passed, 0 failed, 2 partial (19 total) |

The verified acceptance-case completion rate was **89.47% (17/19)**. This is a test-case count, not an official grade. The outstanding cases concern final repository security review and pull-request collaboration. The security check found no tracked runtime files or actual credentials in the displayed keyword matches, but it was not a comprehensive secret scan.

Fresh-clone testing was performed in a separate directory on the same machine using the GitHub feature branch. It completed with a clean working tree. The stale PID test used a disposable unrelated process; it did not reproduce an actual kernel PID-reuse race.

## Documentation and Evidence

| Resource | Contents |
| --- | --- |
| [Networking investigation](docs/networking.md) | Hostname resolution, DNS, TCP ports and HTTP tracing |
| [Troubleshooting scenarios](docs/troubleshooting.md) | Failure symptoms, diagnostics, root causes and recovery |
| [QA test plan and results](docs/test-results.md) | Acceptance criteria and actual execution results |
| [Git workflow](docs/git-workflow.md) | Feature-branch workflow and collaboration records |
| [Execution evidence](evidence/) | Recorded terminal output and QA evidence files |
| [Screenshot evidence](evidence/screenshots.md) | Visual record of setup, operation, troubleshooting and safety testing |

## Limitations

This toolkit is designed for an educational, single-user Linux lab, not production service hosting. It does not provide TLS, authentication, external network exposure, automatic restart or persistence across reboot. Linux pidfd support is required.

Runtime files persist between executions. A malformed process record or an interrupted startup may require manual investigation; do not terminate arbitrary processes to resolve a conflict. Keep the repository and runtime directories under the lab user's control, and do not serve sensitive directories. Cross-machine compatibility has not been independently tested.

## Git Workflow and Submission

- [Public GitHub repository](https://github.com/atiqa-ai/devatrix-week-1-Linux-Service-Setup-Troubleshooting-Toolkit)
- [Health-check feature branch](https://github.com/atiqa-ai/devatrix-week-1-Linux-Service-Setup-Troubleshooting-Toolkit/tree/feature/health-check)
- [Pull requests](https://github.com/atiqa-ai/devatrix-week-1-Linux-Service-Setup-Troubleshooting-Toolkit/pulls): health-check PR creation and mentor review not yet confirmed.
- Lab implementation and functional testing: completed and recorded; final security review and submission remain unconfirmed.

## Attribution and References

Developed for Devatrix Technologies, DevOps Engineer & Cloud Infrastructure, Week 1 (2026–27). The project follows the assignment's local-lab scope and originality and attribution requirements.

- [Python HTTP server documentation](https://docs.python.org/3/library/http.server.html)
- [Python OS interfaces and pidfd documentation](https://docs.python.org/3/library/os.html)
- [curl manual](https://curl.se/docs/manpage.html)
- [Git documentation](https://git-scm.com/docs)
- [Ubuntu command line tutorial](https://ubuntu.com/tutorials/command-line-for-beginners)
