# QA test plan and results

All lab tests are **pending**. Expected results below are acceptance criteria, not claims of execution. Run as a normal user on the personal Linux VM. Capture actual outputs and mark pass/fail after verification.

| ID | Test | Expected result | Status |
|---|---|---|---|
| TC01 | Check required tools and pidfd capability | Setup prerequisites succeed | Pending |
| TC02 | Fresh setup | Working directory, page, log and lab file created | Pending |
| TC03 | Repeat setup; compare hashes of existing page and log before/after | Existing content preserved | Pending |
| TC04 | Start service | Correct PID record and HTTP 200 | Pending |
| TC05 | Inspect logs | Request appears in service log | Pending |
| TC06 | Duplicate start | Same PID; no duplicate managed process | Pending |
| TC07 | Port occupied by a separate lab process | Start refuses; other process untouched | Pending |
| TC08 | Stop service | Managed process terminates; PID record removed | Pending |
| TC09 | Repeat stop | No unrelated process signalled | Pending |
| TC10 | Stale PID record referencing an unrelated lab process | Guard refuses to signal unrelated process | Pending |
| TC11 | Trace request with getent, ss, curl | Address, port and HTTP status explained | Pending |
| TC12 | Wrong-port fault | Failure diagnosed; correct port responds | Pending |
| TC13 | Stopped-service fault | Failure diagnosed; restart restores response | Pending |
| TC14 | Permission fault | Read failure diagnosed; restoring permission recovers access | Pending |
| TC15 | Health check when service running | Exit 0 and healthy output | Pending |
| TC16 | Health check when service stopped | Nonzero exit and unhealthy output | Pending |
| TC17 | Fresh clone in a different directory | README steps reproduce toolkit | Pending |
| TC18 | Review tracked files and sanitized evidence | No secrets, runtime logs or PID files tracked | Pending |
| TC19 | Feature branch and PR | Health change reviewable; mentor review requested/recorded | Pending |

## Actual results summary

Lab environment: pending. Date: pending. Passed: not measured. Failed: not measured. Defects and limitations observed: pending. Mentor review: pending. For TC07 and TC10 use only a disposable process created by the tester; do not manipulate other services. Stop the original toolkit before fresh-clone testing to avoid a port conflict.
