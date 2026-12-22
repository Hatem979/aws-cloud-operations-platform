# AWS Production Cloud Operations & Reliability Platform

A small Flask operations dashboard intended for the existing private EC2 Auto Scaling Group. It uses the EC2 instance profile for AWS API access, reads the application database secret, performs a read-only MySQL health check, and reports host-local system metrics. It does not create AWS resources.

## Architecture

Gunicorn serves the Flask app on `0.0.0.0:8080`, matching the existing ALB target group. The ALB's `/health` check only tests that Flask can answer a request. The dashboard separately calls the database, EC2 metadata, and local metrics APIs. Secrets Manager calls use Boto3's default credential chain, which resolves the EC2 IAM role on EC2. Metadata requests use IMDSv2. `psutil` metrics come from the local EC2 host, not CloudWatch.

## Project structure

```text
application/
├── app/
│   ├── __init__.py                 # App factory and safe error responses
│   ├── config.py                   # Environment-based configuration
│   ├── routes/                     # Dashboard and API endpoints
│   ├── services/                   # Secrets, DB, metadata, metrics, stress
│   ├── static/                     # Dashboard CSS and vanilla JavaScript
│   └── templates/index.html
├── tests/                          # AWS-independent pytest tests
├── requirements.txt
├── gunicorn.conf.py
├── wsgi.py                         # Gunicorn entry point
├── .env.example
└── README.md
```

## Python and dependencies

Use Python 3.12. The EC2 deployment installs Amazon Linux 2023's `python3.12` and `python3.12-pip` packages and creates `/opt/app/.venv` with `python3.12`. The requirements file sets compatible major-version ranges for Flask, Boto3, PyMySQL, Gunicorn, psutil, python-dotenv, and pytest. Install into a virtual environment rather than system Python.

## Local development

From the `application/` directory:

```bash
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
cp .env.example .env
```

The example has no secret values. For local dashboard work, leave `DB_SECRET_ARN` blank; database checks then show unavailable without preventing the app from starting. For an AWS-backed local run, configure your normal AWS CLI profile outside the repository and set the actual secret identifier in your local, ignored `.env`. Never commit `.env`. The app loads `.env` only when `APP_ENV=development`.

Run the development server with `flask --app wsgi:app run --port 8080`. Flask's development server is for local development only. `/health` is usable with no AWS credentials, metadata service, or database.

## Environment configuration

| Variable | Default | Purpose |
| --- | --- | --- |
| `AWS_REGION` | `us-east-1` | Region for Secrets Manager Boto3 client |
| `DB_SECRET_ARN` | empty | Secret ARN or name holding application DB credentials |
| `APPLICATION_LOG_FILE` | empty | Optional application log file; set to `/var/log/app/application.log` on EC2 |
| `SECRET_CACHE_TTL` | `300` | In-memory secret cache lifetime in seconds |
| `AWS_API_TIMEOUT` | `3` | Secrets Manager connect/read timeout in seconds |
| `APP_ENV` | `production` | Set `development` to load local `.env` |
| `DB_CONNECT_TIMEOUT` | `3` | MySQL connect/read/write timeout in seconds |
| `METADATA_TIMEOUT` | `1` | Timeout for each IMDSv2 request |
| `STRESS_TEST_ENABLED` | `false` | Explicit opt-in to the controlled CPU test |
| `STRESS_TEST_TOKEN` | empty | Bearer token required by the stress API |
| `STRESS_TEST_MAX_DURATION` | `30` | Maximum allowed run duration in seconds |
| `STRESS_TEST_MAX_WORKERS` | `2` | Maximum allowed worker threads |
| `GUNICORN_WORKERS` | `2` | Gunicorn worker processes, capped at 4 |
| `GUNICORN_TIMEOUT` | `60` | Gunicorn request timeout, constrained to 60–120 seconds |

In production set variables through the host's protected environment file or deployment mechanism, not a committed file. For the systemd example below, keep the environment file root-owned with mode `0600`; systemd reads it before starting the service as `app`.

## IAM permissions

The application requires only `secretsmanager:GetSecretValue` on the exact application secret ARN. The current Terraform database module already attaches that action scoped to the application secret to the EC2 role. The role also needs the existing SSM managed policy for Session Manager. No application permission for RDS is needed: network access is controlled by the existing security groups, and MySQL authentication comes from the secret. If the secret uses a customer-managed KMS key, the role additionally needs `kms:Decrypt` scoped to that key and the key policy must allow it. The application does not need `Describe*`, secret write actions, or RDS administrative permissions.

## Secret structure and RDS connection

Store the application user's credentials (never the RDS master user's credentials) as a Secrets Manager `SecretString` JSON object:

```json
{
  "username": "app_user",
  "password": "REPLACE_WITH_SECRET_VALUE",
  "host": "database-endpoint.example.us-east-1.rds.amazonaws.com",
  "port": 3306,
  "database": "appdb"
}
```

The expected secret keys are `username`, `password`, `host`, `port`, and `database`. The `database` key must be `appdb`, matching the existing RDS configuration; `dbname` is not read by the application. The EC2 role fetches this secret through Boto3. PyMySQL opens a short-timeout connection to the configured private RDS endpoint and executes only `SELECT 1`; it closes the connection in all normal outcomes. The endpoint returns status and elapsed milliseconds, never connection settings or exception text. Provision the restricted `app_user` and grants manually; the app never creates users or changes grants.

## API endpoints

| Method and path | Purpose | Normal response |
| --- | --- | --- |
| `GET /` | Dashboard HTML | `200` |
| `GET /health` | Lightweight process check for the ALB | `200 {"status":"healthy"}` |
| `GET /api/database` | Secrets Manager + `SELECT 1` check | `200 {"status":"connected","response_time_ms":4.2}` or `503 {"status":"unavailable",...}` |
| `GET /api/instance` | Selected IMDSv2 identity fields | `200` with `instance_id`, `availability_zone`, `private_ip`, `instance_type`; `503` when metadata is unavailable |
| `GET /api/system` | Local psutil metrics | `200` with CPU, memory, disk percentages and available/free bytes |
| `POST /api/stress` | Run bounded CPU test; disabled by default | `200` with completion status, measured execution duration and workers; `401` unauthorized, `404` disabled, `409` already running, `400` invalid limits |

Stress request example (only after an operator intentionally enables it):

```bash
curl --fail-with-body -X POST http://INSTANCE_OR_PRIVATE_ALB/api/stress \
  -H 'Authorization: Bearer REPLACE_WITH_OPERATOR_TOKEN' \
  -H 'Content-Type: application/json' \
  -d '{"duration_seconds":10,"workers":1}'
```

The CPU endpoint runs a fixed arithmetic loop, accepts no commands or code, and enforces hard duration (30 seconds) and thread (2) ceilings even if configuration is higher. It holds the bounded request open and returns the measured execution duration after completion. A shared advisory file lock prevents concurrent runs across Gunicorn workers in this systemd service instance. The 60-second minimum Gunicorn timeout allows the maximum workload to finish. Python threads are limited by the GIL, so this workload is intended to raise CPU usage on one core. Do not enable it on a public listener. Restrict operator access using private network/VPN access controls and ALB listener/security-group rules; keep the bearer token out of URLs and browser code. Since the token is a shared bearer credential, rotate it after controlled demonstrations.

## Tests

Tests mock database, AWS secret responses, and metrics; they do not contact AWS or RDS:

```bash
python -m pytest -q
```

## Gunicorn

From the `application/` directory:

```bash
gunicorn --config gunicorn.conf.py wsgi:app
```

Gunicorn binds to `0.0.0.0:8080`, uses a configurable worker count and bounded request timeout, and writes access and error logs to `/var/log/app/`. Do not set Flask debug mode in production.

## Amazon Linux 2023 deployment

The existing Terraform User Data retrieves the configured release object from the private artifacts bucket using the EC2 instance role, extracts the Flask application, installs `requirements.txt` in `/opt/app/.venv`, and starts `wsgi:app` with Gunicorn through systemd on port 8080. The release archive may contain either the application files at its root or an `application/` directory containing those files. The configured key follows `artifacts/releases/<version>/app.tar.gz`.

`DB_SECRET_ARN` is passed to the service environment by User Data. It is a secret identifier, not a database password; the password remains in Secrets Manager. User Data sets `APP_ENV=production` and keeps stress testing disabled. Boot failures are recorded by cloud-init and `/var/log/messages`; Gunicorn and application logs are written to `/var/log/app/`. The systemd journal remains available through `journalctl -u app`.

The artifact must be present at the configured S3 key before instances can start the service. No artifact is included in this repository and this project does not upload one. Existing running instances do not receive changed User Data automatically; instance rollout remains part of the existing ASG deployment process.

## CloudWatch monitoring

The EC2 User Data installs and starts the CloudWatch Agent with a local configuration. It publishes memory used percentage, root disk used percentage, disk I/O, and network byte metrics in the `CWAgent` namespace every 60 seconds. Metrics retain per-instance dimensions and are also aggregated by Auto Scaling Group. EC2 CPU comes from standard `AWS/EC2` metrics.

Gunicorn access and error logs are written to `/var/log/app/`; Flask application and database health-check warnings are written to `application.log`. The application logger emits only redacted failure messages, and the Gunicorn access format excludes query strings. The CloudWatch Agent sends these files and `/var/log/messages` to Terraform-managed log groups with configurable retention (30 days by default). Application log files rotate daily and retain seven compressed rotations.

The CloudWatch dashboard and alarms use native EC2, ALB, and RDS metrics plus the `CWAgent` host metrics. CloudWatch Agent custom metrics, log ingestion and storage, alarms, dashboard use, and SNS notifications may incur AWS charges; review current regional pricing for expected volume. Set the root Terraform variable `alert_email` before planning. SNS email subscriptions remain pending until the recipient confirms the AWS subscription email.

## Security notes

- `/health` does not call AWS, RDS, or metadata.
- Secret values and DB error details are never returned or logged; secret values are cached in memory for the configured TTL.
- IMDS calls first obtain an IMDSv2 session token. No public IP is requested.
- The database check uses a restricted application DB user, `SELECT 1`, short timeouts, and connection cleanup.
- Stress testing is off by default, requires an operator bearer token, caps duration/workers, rejects concurrent runs across workers in the same service instance, and accepts no executable input. Protect it with private operator access controls; do not expose it to an unrestricted public audience.
- Keep Flask debug disabled. No credentials or AWS keys belong in source control or `.env.example`.
- The app's EC2 role should retain only permissions needed by the app and existing SSM management.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| `/health` works but DB is unavailable | Confirm secret identifier, secret JSON keys, `GetSecretValue` permission, app user credentials, database name, RDS security group ingress, and private DNS/network path. Review redacted service logs. |
| Secret retrieval is denied | Verify the EC2 instance profile has `secretsmanager:GetSecretValue` on the exact secret. If using a customer KMS key, review its decrypt permission and key policy. |
| Instance values show unavailable | Confirm the request runs on EC2 with IMDS enabled and IMDSv2 required; the metadata API times out safely off-instance. |
| ALB target is unhealthy | Confirm systemd service is active, Gunicorn binds port 8080, target group health path is `/health`, and the existing security group permits ALB-to-app traffic. |
| Dependencies fail on boot | Inspect `journalctl -u app` and User Data output under `/var/log/cloud-init-output.log`; verify package installation and the release artifact are reachable. |
| Stress endpoint reports disabled/unauthorized | It is intentionally off by default. Only for a controlled demo, set enabled and a strong token via protected host configuration and limit network access to operators. |
