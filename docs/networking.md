# Networking investigation

Status: executed successfully on 4 December 2026. Run in the lab VM after setup and start. Default port 8080.

## Hostname resolution

```bash
getent hosts localhost
getent ahostsv4 localhost
cat /etc/hosts
```

`getent` uses the system name-service configuration. `localhost` normally resolves locally (often via `/etc/hosts`); this is not proof of an external DNS query. DNS maps domain names to resource records such as IP addresses. If the VM has internet access, `getent ahostsv4 example.com` can demonstrate resolution of a public hostname (no request to its web service is necessary). Do not claim an external DNS lookup was performed if it was not observed.

## TCP listener and process

```bash
ss -ltnp 'sport = :8080'
ps -p "$(head -n 1 run/service.pid)" -o pid,user,stat,args
```

`ss` shows listening TCP sockets; the expected local endpoint is 127.0.0.1:8080. The PID record has four lines: PID, process start ticks, boot ID and port. The first line alone is the numeric PID.

## HTTP request trace

```bash
curl --noproxy '*' -4 -v --max-time 5 http://localhost:8080/
curl --noproxy '*' -I --max-time 5 http://127.0.0.1:8080/
curl --noproxy '*' -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/not-found.txt
tail -n 20 logs/service.log
```

Expected: 200 for the page, 404 for the missing file. A TCP connection failure is not an HTTP status response. Request flow: hostname resolution -> IPv4 loopback address -> TCP connection on port 8080 -> HTTP GET / -> Python server reads index.html -> HTTP response -> request recorded in logs. Record the actual address, port, status and corresponding log entry in `evidence/networking-outputs.txt`. Remove personal or sensitive details before publishing.

## Observed results

- `getent` resolved localhost to ::1 and 127.0.0.1; /etc/hosts contained loopback entries.
- `nslookup example.com` used resolver 127.0.0.53:53 and returned IPv4 and IPv6 addresses. This is separate from local hostname resolution.
- `ss` showed Python PID 110973 listening on 127.0.0.1:8080.
- The traced TCP connection used source port 53550 and destination port 8080. curl sent GET / HTTP/1.1; the server returned HTTP/1.0 200 OK and 1,162 bytes of HTML.
- HEAD and status-code checks returned 200. A connection refusal on an unused port has no HTTP response.

Evidence: [networking outputs](../evidence/networking-outputs.txt).
