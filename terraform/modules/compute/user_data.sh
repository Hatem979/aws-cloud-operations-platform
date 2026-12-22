#!/bin/bash
set -Eeuo pipefail

# Install only the packages required to make the application available.
dnf install -y python3.12 python3.12-pip awscli logrotate

if ! id -u app >/dev/null 2>&1; then
  useradd --system --user-group --home-dir /opt/app --shell /sbin/nologin app
fi

install -d -o app -g app -m 0750 /opt/app /var/log/app
artifact_dir=$(mktemp -d)
trap 'rm -rf "$artifact_dir"' EXIT
if ! release_key=$(aws ssm get-parameter \
  --name "${release_parameter_name}" \
  --query 'Parameter.Value' \
  --output text \
  --region "${aws_region}"); then
  echo "Failed to retrieve the active application release key from SSM Parameter Store" >&2
  exit 1
fi
if [[ -z "$release_key" ]]; then
  echo "The active application release key from SSM Parameter Store is empty" >&2
  exit 1
fi
if [[ ! "$release_key" =~ ^artifacts/releases/[^/]+/app\.tar\.gz$ ]]; then
  echo "The active application release key has an invalid format: $release_key" >&2
  exit 1
fi
if ! aws s3 cp "s3://${artifact_bucket_name}/$${release_key}" "$artifact_dir/app.tar.gz" --region "${aws_region}"; then
  echo "Failed to download application artifact: $release_key" >&2
  exit 1
fi
tar -xzf "$artifact_dir/app.tar.gz" -C "$artifact_dir"

# Releases may contain the application directory itself or its contents.
if [[ -f "$artifact_dir/application/requirements.txt" ]]; then
  application_source="$artifact_dir/application"
elif [[ -f "$artifact_dir/requirements.txt" ]]; then
  application_source="$artifact_dir"
else
  echo "Application artifact does not contain requirements.txt" >&2
  exit 1
fi

find /opt/app -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
cp -a "$application_source"/. /opt/app/
python3.12 -m venv /opt/app/.venv
/opt/app/.venv/bin/pip install --no-cache-dir -r /opt/app/requirements.txt
chown -R app:app /opt/app

# The secret ARN is configuration, not a credential. The password stays in Secrets Manager.
cat > /etc/app.env <<'ENVIRONMENT'
AWS_REGION=${aws_region}
DB_SECRET_ARN=${db_secret_arn}
APP_ENV=production
STRESS_TEST_ENABLED=false
APPLICATION_LOG_FILE=/var/log/app/application.log
ENVIRONMENT
chown root:root /etc/app.env
chmod 0600 /etc/app.env

cat > /etc/systemd/system/app.service <<'SERVICE'
[Unit]
Description=AWS Cloud Operations Flask Application
Wants=network-online.target
After=network-online.target

[Service]
Type=simple
User=app
Group=app
UMask=0027
WorkingDirectory=/opt/app
EnvironmentFile=/etc/app.env
ExecStart=/opt/app/.venv/bin/gunicorn --config /opt/app/gunicorn.conf.py wsgi:app
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true
ProtectHome=true
ProtectSystem=full

[Install]
WantedBy=multi-user.target
SERVICE

cat > /etc/logrotate.d/app <<'LOGROTATE'
/var/log/app/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    copytruncate
    create 0640 app app
}
LOGROTATE
chmod 0644 /etc/logrotate.d/app

install -d -o root -g root -m 0755 /opt/aws/amazon-cloudwatch-agent/etc
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json <<'AGENT_CONFIG'
{
  "agent": {
    "metrics_collection_interval": 60,
    "region": "${aws_region}"
  },
  "metrics": {
    "namespace": "CWAgent",
    "append_dimensions": {
      "InstanceId": "$${aws:InstanceId}",
      "InstanceType": "$${aws:InstanceType}",
      "AutoScalingGroupName": "$${aws:AutoScalingGroupName}"
    },
    "aggregation_dimensions": [["AutoScalingGroupName"]],
    "metrics_collected": {
      "mem": {
        "measurement": ["mem_used_percent"]
      },
      "disk": {
        "resources": ["/"],
        "measurement": ["disk_used_percent"]
      },
      "diskio": {
        "resources": ["*"],
        "measurement": ["reads", "writes", "read_bytes", "write_bytes"]
      },
      "net": {
        "resources": ["*"],
        "measurement": ["bytes_sent", "bytes_recv"]
      }
    }
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/app/gunicorn-access.log",
            "log_group_name": "${log_group_names.gunicorn_access}",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/app/gunicorn-error.log",
            "log_group_name": "${log_group_names.gunicorn_error}",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/app/application.log",
            "log_group_name": "${log_group_names.application}",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/cloud-init.log",
            "log_group_name": "${log_group_names.system}",
            "log_stream_name": "{instance_id}-cloud-init"
          },
          {
            "file_path": "/var/log/cloud-init-output.log",
            "log_group_name": "${log_group_names.system}",
            "log_stream_name": "{instance_id}-cloud-init-output"
          }
        ]
      },
      "journald": {
        "collect_list": [
          {
            "units": ["app.service"],
            "log_group_name": "${log_group_names.system}",
            "log_stream_name": "{instance_id}-app-service"
          }
        ]
      }
    }
  }
}
AGENT_CONFIG
chown root:root /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
chmod 0644 /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json

# Start the application first so monitoring setup cannot block ALB health checks.
systemctl daemon-reload
systemctl enable --now app.service

# Monitoring setup runs after the application is serving health checks. A
# CloudWatch Agent package or configuration error must not leave the ALB
# target without the application process.
for attempt in 1 2 3; do
  if dnf install -y amazon-cloudwatch-agent; then
    break
  fi
  if [[ "$attempt" -eq 3 ]]; then
    echo "CloudWatch Agent installation failed after 3 attempts" >&2
    exit 1
  fi
  sleep 10
done

systemctl enable amazon-cloudwatch-agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json -s
