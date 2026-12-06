# Project Execution & Validation Evidence

A service is not reliable simply because it starts. It must be reproducible, diagnosable, recoverable and safe to operate.

The following screenshots document the Linux Service Setup & Troubleshooting Toolkit through actual service execution, networking investigation, controlled fault simulations and process safety testing.

## 1. Service Setup & Operational Validation

### 1.1 Idempotent Setup

Validated repeated Bash setup execution without modifying existing application files or log contents. All three SHA-256 integrity checks passed.

<img width="1835" height="598" alt="Idempotent setup and file integrity verification" src="https://github.com/user-attachments/assets/49c075f5-1a6b-49db-b79a-44e3827bbf2a" />

### 1.2 Running Application

Successfully launched the Python HTTP service on `127.0.0.1:8080` and verified application accessibility.

<img width="1821" height="992" alt="Running Devatrix Linux service" src="https://github.com/user-attachments/assets/23cd371a-380d-4cf5-9f4d-c20597a27191" />

### 1.3 Service Health

Verified process identity, TCP listening port, HTTP 200 response and expected application content.

<img width="1835" height="363" alt="Successful service health validation" src="https://github.com/user-attachments/assets/bae40cfb-3813-4c92-84e0-3223d0a653a1" />

## 2. Networking & Troubleshooting

### 2.1 Network Investigation

Investigated hostname resolution, DNS, TCP connectivity and the HTTP request-response flow using Linux networking utilities.

<img width="1835" height="1022" alt="DNS TCP and HTTP networking investigation" src="https://github.com/user-attachments/assets/ca426ca7-14fe-402e-9c92-5fed446cf359" />

### 2.2 Wrong-Port Recovery

Diagnosed a connection refusal on port 8081 and restored access by targeting the correct listening port, 8080.

<img width="1835" height="446" alt="Wrong-port fault diagnosis and recovery" src="https://github.com/user-attachments/assets/4f3ff09b-dc31-4576-b38c-75f14fced6c1" />

### 2.3 Stopped-Service Recovery

Simulated a controlled service shutdown, identified the connectivity failure and restored HTTP 200 through a successful restart.

<img width="1835" height="545" alt="Stopped-service diagnosis and restart recovery" src="https://github.com/user-attachments/assets/108d17d6-f8dc-4489-93e7-455c13a71f69" />

### 2.4 File Permission Recovery

Identified a file access failure caused by restricted permissions. Restoring permission mode 644 recovered access and HTTP 200.

<img width="1835" height="628" alt="File permission fault diagnosis and recovery" src="https://github.com/user-attachments/assets/fa0f795b-9ead-4cef-90fb-10dcda96e3d5" />

## 3. Safety & Quality Assurance

### 3.1 Process Safety & Protection

Validated occupied-port conflict handling and stale PID protection. Both unrelated test processes remained running during the respective protection tests.

<img width="1835" height="732" alt="Occupied-port and stale PID process safety testing" src="https://github.com/user-attachments/assets/80ecd7e4-41eb-423e-803b-2b4731e50789" />

## Validation Summary

| Validation area | Observed result |
|---|---|
| Setup integrity | 3/3 checksum checks passed |
| Service accessibility | HTTP 200 OK |
| Fault recovery | 3/3 scenarios resolved |
| Health-check scenarios | 3/3 passed |
| Process safety | Both unrelated test processes preserved |
| Functional, safety and reproducibility QA | 17/17 technical cases passed |

The screenshots complement the recorded text evidence and QA report. Repository security review and Git collaboration are tracked separately.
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
| qa-security-review.txt | Initial tracked-file and ignore-rule reviewed |
