"""Gunicorn configuration. Invoke with this file as the working directory."""

import os

bind = "0.0.0.0:8080"
workers = max(1, min(int(os.getenv("GUNICORN_WORKERS", "2")), 4))
worker_class = "gthread"
threads = 4
timeout = max(60, min(int(os.getenv("GUNICORN_TIMEOUT", "60")), 120))
graceful_timeout = 10
accesslog = "/var/log/app/gunicorn-access.log"
errorlog = "/var/log/app/gunicorn-error.log"
access_log_format = '%(h)s %(m)s %(U)s %(H)s %(s)s %(L)s'
capture_output = True
