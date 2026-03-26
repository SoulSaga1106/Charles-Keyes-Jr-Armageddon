
### 1. Why is DB inbound source restricted to the EC2 security group?

The database is locked down so only the EC2 app server can talk to it. If it allowed traffic from everywhere (`0.0.0.0/0`), anyone on the internet could try to attack it. Using the EC2 security group as the source keeps the database private and limits access to just what’s needed.

---

### 2.  What port does MySQL use?

MySQL uses port 3306. The app server connects to the database through that port  so it has to be open between EC2 and RDS.

---

### 3.  Why is Secrets Manager better than storing credentials in code or user-data?

Secrets Manager keeps passwords out of your code so they don’t get leaked in Git or logs. It uses IAM roles to control who can read the secret and can automatically rotate the password. If you store credentials in code or user-data anyone who sees that file could steal them.