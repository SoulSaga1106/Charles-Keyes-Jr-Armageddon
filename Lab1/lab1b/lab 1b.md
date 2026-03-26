Lab 1b Incident Final Analysis
==============================

Incident Summary
----------------
- Incident title: Database Connectivity Failure — Production Application Unavailable
- Impact: Application `/list` intermittently failed or timed out due to DB connectivity issues.
- Scope: EC2 app host + RDS MySQL instance in us-east-1.

What Failed
-----------
- Database connectivity for the application.
- Root causes were simulated via incident injections:
- Secret drift: Secrets Manager password updated without matching RDS password.
- Network isolation: EC2 security group access to RDS removed on port 3306.
- Database interruption: RDS instance stopped.

How It Was Detected
------------------
- CloudWatch Logs showed ERROR entries for DB connection failures.
- CloudWatch Alarm `lab-db-connection-failure` transitioned to ALARM.
- Application endpoint `/list` failed or hung.

Root Cause
----------
- Primary causes were injected for lab validation:
- Credentials mismatch (secret drift).
- Missing EC2 -> RDS security group rule (network isolation).
- RDS instance not running (DB interruption).

Recovery Actions Taken
----------------------
- Verified configuration sources in Parameter Store and Secrets Manager.
- Restored correct DB credentials alignment (Secrets Manager vs RDS).
- Re-added EC2 -> RDS SG rule on port 3306.
- Restarted RDS instance and waited for availability.
- Verified application recovery via `/list` endpoint.

Time to Recovery
----------------
- Recovery time depends on scenario:
- Secret drift: ~2-3 minutes (update RDS password).
- Network isolation: ~1-2 minutes (restore SG rule).
- DB interruption: ~3-5 minutes (start RDS).

Preventive Actions
------------------
- Enable or validate secret rotation workflow end-to-end (update DB and app together).
- Add guardrails to detect or block the SG rule drift on RDS.
 
Reflection Q &A
------------------
**A) Why might Parameter Store still exist alongside Secrets Manager?**  

Parameter Store holds normal configuration like endpoints and ports, while Secrets Manager holds sensitive passwords. They exist together because not everything needs secret-level protection or rotation.

---

**B) What breaks first during secret rotation?**  

The application breaks first because it tries to log in with an old password. The database rejects it and users start seeing errors.

---

**C) Why should alarms be based on symptoms instead of causes?**  

Because symptoms show what users are actually experiencing. You may not know the cause yet, but you know something is broken.

---

**D) How does this lab reduce mean time to recovery (MTTR)?**  

It teaches you where everything is stored and how to check logs fast. That means you can fix problems quickly without guessing.

---

**E) What would you automate next?**  

I would automate secret rotation so passwords stay in sync automatically. I would also add automatic alerts if the app cannot connect to the database.

Incident A — Secret Drift (Final Analysis)
------------------------------------------
Summary:
- Trigger: Secrets Manager password changed; RDS password unchanged.
- Impact: Application authentication failed with "Access denied" errors.

Detection:
- CloudWatch Logs showed DB auth failures.
- Alarm transitioned to ALARM after repeated errors.

Root Cause:
- Credential drift between Secrets Manager and RDS.

Recovery:
- Updated RDS password to match Secrets Manager value.
- Verified connectivity and `/list` returns data.

Recovery Time:
- ~2-3 minutes (update RDS password)


Incident B — Network Isolation (Final Analysis)
-----------------------------------------------
Summary:
- Trigger: EC2 security group rule removed from RDS inbound on TCP 3306.
- Impact: Connection timeouts to the database.

Detection:
- CloudWatch Logs showed connection timeout errors.
- Alarm transitioned to ALARM from DB connection failures.

Root Cause:
- Missing EC2 -> RDS security group rule.

Recovery:
- Re-authorized EC2 SG access to RDS on port 3306.
- Verified DB connectivity and `/list` returns data.

Recovery Time:
- ~1-2 minutes (restore SG rule)


Incident C — Database Interruption (Final Analysis)
---------------------------------------------------
Summary:
- Trigger: RDS instance stopped.
- Impact: Database endpoint unreachable; application fails immediately.

Detection:
- CloudWatch Logs showed connection errors to the DB endpoint.
- Alarm transitioned to ALARM after repeated failures.

Root Cause:
- RDS instance in stopped state.

Recovery:
- Started the RDS instance and waited for available.
- Verified application recovery via `/list`.

Recovery Time:
- ~3-5 minutes (start RDS and wait for available)