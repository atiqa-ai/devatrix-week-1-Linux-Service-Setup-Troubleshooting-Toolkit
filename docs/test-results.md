# QA test plan and results

Results below are based on the supplied terminal outputs from 4 December 2026 (PKT). Expected results remain the acceptance criteria. Tests ran as a normal user on the Linux lab machine.

| ID | Test | Expected result | Status | Actual result / evidence |
|---|---|---|---|---|
| TC01 | Check required tools and pidfd capability | Setup prerequisites succeed | PASS | Prerequisite helper exit 0; all five Bash scripts syntax-valid ([environment.txt](../evidence/environment.txt)) |
| TC02 | Fresh setup | Working directory, page, log and lab file created | PASS | Runtime page, log and permission test file created ([setup-validation.txt](../evidence/setup-validation.txt)) |
| TC03 | Repeat setup; compare hashes of existing page and log before/after | Existing content preserved | PASS | Three SHA-256 checks OK after repeated setup ([setup-validation.txt](../evidence/setup-validation.txt)) |
| TC04 | Start service | Correct PID record and HTTP 200 | PASS | PID 110973 and HTTP 200 ([service-validation.txt](../evidence/service-validation.txt)) |
| TC05 | Inspect logs | Request appears in service log | PASS | GET and HEAD requests recorded ([service-validation.txt](../evidence/service-validation.txt)) |
| TC06 | Duplicate start | Same PID; no duplicate managed process | PASS | PID unchanged: 110973 ([service-validation.txt](../evidence/service-validation.txt)) |
| TC07 | Port occupied by a separate lab process | Start refuses; other process untouched | PASS | Start exit 1; PID 114209 survived ([qa-port-conflict.txt](../evidence/qa-port-conflict.txt)) |
| TC08 | Stop service | Managed process terminates; PID record removed | PASS | Stop exit 0; PID record removed; no listener ([qa-repeated-shutdown.txt](../evidence/qa-repeated-shutdown.txt)) |
| TC09 | Repeat stop | No unrelated process signalled | PASS | Second stop exit 0; no process signalled ([qa-repeated-shutdown.txt](../evidence/qa-repeated-shutdown.txt)) |
| TC10 | Stale PID record referencing an unrelated lab process | Guard refuses to signal unrelated process | PASS | Command line mismatch; PID 114250 survived; stale record removed ([qa-stale-pid.txt](../evidence/qa-stale-pid.txt)) |
| TC11 | Trace request with getent, ss, curl | Address, port and HTTP status explained | PASS | localhost resolved; TCP 8080 connected; HTTP 200 ([networking-outputs.txt](../evidence/networking-outputs.txt)) |
| TC12 | Wrong-port fault | Failure diagnosed; correct port responds | PASS | Port 8081 refused; curl exit 7; port 8080 returned 200 ([fault-01-wrong-port.txt](../evidence/fault-01-wrong-port.txt)) |
| TC13 | Stopped-service fault | Failure diagnosed; restart restores response | PASS | Original PID absent; curl exit 7; new PID 112606 and HTTP 200 ([fault-02-stopped-service.txt](../evidence/fault-02-stopped-service.txt)) |
| TC14 | Permission fault | Read failure diagnosed; restoring permission recovers access | PASS | 644 → 000 → 644; cat exit 1 during fault; HTTP 200 → 404 → 200 ([fault-03-permissions.txt](../evidence/fault-03-permissions.txt)) |
| TC15 | Health check when service running | Exit 0 and healthy output | PASS | Exit 0; expected page verified before and after recovery ([health-check-results.txt](../evidence/health-check-results.txt)) |
| TC16 | Health check when service stopped | Nonzero exit and unhealthy output | PASS | Exit 1 with service stopped ([health-check-results.txt](../evidence/health-check-results.txt)) |
| TC17 | Fresh clone in a different directory | README steps reproduce toolkit | PASS | Feature branch cloned; setup twice; HTTP 200; healthy; stopped; clean tree ([qa-fresh-clone.txt](../evidence/qa-fresh-clone.txt)) |
| TC18 | Review tracked files and sanitized evidence | No secrets, runtime logs or PID files tracked | PARTIAL | No runtime files tracked; ignore rules verified; keyword check limited; evidence sanitization and history review outstanding ([qa-security-review.txt](../evidence/qa-security-review.txt)) |
| TC19 | Feature branch and PR | Health change reviewable; mentor review requested/recorded | PARTIAL | Branch pushed at ae12c1b; PR URL and mentor review unconfirmed ([feature/health-check](https://github.com/atiqa-ai/devatrix-week-1-Linux-Service-Setup-Troubleshooting-Toolkit/tree/feature/health-check); [git-workflow.md](git-workflow.md)) |

## Actual results summary

Lab environment: Linux; Python 3.14.4, Git 2.53.0, curl 8.18.0, iproute2 6.19.0. Date: 4 December 2026. Passed: 17/19 (89.47%); failed: 0; partial: 2. This is a count of acceptance cases, not a grade. A browser favicon request returned 404 because the icon was absent; the main page returned 200. The permission fault intentionally returned HTTP 404 despite the file existing. The stale-record test does not reproduce an actual kernel PID-reuse race. The fresh-clone test was on the same machine. The keyword scan is not a comprehensive secret scan, and previously committed personal paths remain in history. Mentor review and final submission are not confirmed. Use only disposable lab processes for safety testing. Stop the original toolkit before fresh-clone testing.
