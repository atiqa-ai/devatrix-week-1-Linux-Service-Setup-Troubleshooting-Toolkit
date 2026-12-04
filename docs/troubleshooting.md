# Troubleshooting notes

Status: planned scenarios; actual symptoms, outputs and recovery results pending. Use only the personal lab VM, non-root user, default port 8080. Run setup/start first. Use the evidence file named for each scenario and replace pending entries with observations.

## Fault 01 — Wrong port

Confirm 8081 is unused with `ss -ltn 'sport = :8081'`. If occupied, select another unused non-privileged port and record it; do not stop the unrelated listener.

```bash
curl --noproxy '*' -v --max-time 5 http://127.0.0.1:8081/
ss -ltn 'sport = :8080'
ss -ltn 'sport = :8081'
curl --noproxy '*' -i --max-time 5 http://127.0.0.1:8080/
```

Expected symptom: connection failure on unused port. Expected root cause: incorrect destination port. Fix: use actual port. Validate HTTP 200 on 8080. Actual result: pending.

## Fault 02 — Stopped service

```bash
./src/stop.sh
curl --noproxy '*' -v --max-time 5 http://127.0.0.1:8080/
ss -ltn 'sport = :8080'
tail -n 20 logs/service.log
./src/start.sh
curl --noproxy '*' -i --max-time 5 http://127.0.0.1:8080/
```

Expected symptom: connection failure. Expected root cause: no managed process listening. Fix: restart using start script. Validate HTTP 200 and record PID. Actual result: pending.

## Fault 03 — File permission problem

Only change the dedicated runtime test file. Never use root or modify system files. Keep service running.

```bash
curl --noproxy '*' -i http://127.0.0.1:8080/permission-test.txt
chmod 000 run/www/permission-test.txt
ls -l run/www/permission-test.txt
stat -c '%a %n' run/www/permission-test.txt
cat run/www/permission-test.txt
curl --noproxy '*' -i http://127.0.0.1:8080/permission-test.txt
tail -n 20 logs/service.log
chmod 644 run/www/permission-test.txt
cat run/www/permission-test.txt
curl --noproxy '*' -i http://127.0.0.1:8080/permission-test.txt
```

Expected symptom: permission denied for cat and an HTTP error (Python http.server commonly returns 404 for an unreadable file; record actual status). Expected root cause: read permission removed for the service's unprivileged user. Fix: restore mode 644. Validate successful file read and HTTP 200. Actual result: pending. If interrupted, restore permissions before further tests.

For each fault, record symptom, exact command, actual output, root cause, fix and recovery result in its evidence file. Do not publish hypothetical output as execution evidence.
