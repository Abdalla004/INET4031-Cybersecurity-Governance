# Week 10, End-to-End Performance Investigation

## What this does
- `week-10/smoke-test.js` and `week-10/ramped-test.js` are k6 load tests of the web app.
- `week-10/run-k6.sh` runs tests and saves results.
- `week-10/k6-stat.sh` and `week-10/throttle.sh` read saved performance measurements.
- `week-5/db.tf` loads `pg_stat_statements` when Postgres starts.
- `week-10/sql.sh` runs SQL in the database pod.
- `.github/workflows/load-test.yml` defines a performance smoke test with a p95 threshold.
- `week-10/check.sh` validates the setup.

## What lives where
| Where | What | Survives deleting the VM? |
| --- | --- | --- |
| This repository | Test scripts, workflow, app and OpenTofu changes, README | Yes |
| GitHub | Performance workflow | Yes |
| The VM | k6, saved results, manually created database index | No |
| Prometheus | CPU, memory and throttling history | No, it is lost when its pod restarts |

## Runbook 1: The home page asks for every ticket
- **Symptom:** The p95 of the smoke test is over 500 ms after the table grows, the home page is several megabytes, and the web pods are throttled.
- **Root cause:** The home page originally queried every ticket using `SELECT * FROM tickets ORDER BY id DESC` without a `LIMIT`.
- **Fix:**
  1. Confirm the query with `pg_stat_statements`.
  2. Add `LIMIT 50` to the query in `week-4/app/app.py`.
  3. Build a new image tag, import it into k3s, and point `week-5/web.tf` at it.
  4. Run the fixed smoke test.
- **Measured:**
  - p95 with 10,000 extra tickets: 1011 ms
  - p95 after the fix: 36 ms
  - CPU periods throttled during the slow test: 12%
  - Target: p95 under 500 ms

## Runbook 2: The web CPU limit is too low
- **Symptom:** The ramped test fails its p95 threshold, throughput drops, and Prometheus shows CPU throttling.
- **Root cause:** The web Deployment CPU limit was manually lowered from 500m to 50m using `kubectl set resources`.
- **Fix:**
  1. Confirm the CPU limit with `kubectl get deployment web`.
  2. Use `tofu plan` to identify drift.
  3. Restore the limit to 500m through OpenTofu.
  4. Run the restored ramped test and measure throttling.
- **Measured:**
  - p95 with the 50m limit: 6153 ms
  - p95 after restoring 500m: 39 ms
  - CPU periods throttled with 50m: 84%
  - CPU periods throttled after restoring 500m: 2%
  - Target: p95 under 500 ms

## Known limitations
The home page shows only the newest 50 tickets and has no pagination. Nothing limits how often the page can be requested, and nothing alerts me about throttling. The index `idx_tickets_status_created` exists only in my database, not in code. The k6 tests run on the same VM as the cluster, so they compete with it.

GitHub Actions is disabled by the university organization, so the workflow could not be executed or used to demonstrate a passing CI check.
