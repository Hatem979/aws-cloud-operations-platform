"""Flask application factory."""

import logging

from flask import Flask, jsonify
from flask.logging import default_handler
from werkzeug.exceptions import HTTPException

from app.config import Config
from app.routes import register_routes


def create_app(config_object=Config):
    """Create the Flask app, keeping external AWS calls out of startup."""
    app = Flask(__name__)
    app.config.from_object(config_object)
    application_log_file = app.config.get("APPLICATION_LOG_FILE")
    if application_log_file:
        application_logger = app.logger
        if default_handler in application_logger.handlers:
            application_logger.removeHandler(default_handler)
        file_handler = logging.FileHandler(application_log_file)
        file_handler.setFormatter(logging.Formatter(
            "%(asctime)s %(levelname)s %(name)s %(message)s"
        ))
        application_logger.addHandler(file_handler)
        application_logger.setLevel(logging.INFO)
        application_logger.propagate = False
    register_routes(app)

    @app.errorhandler(Exception)
    def handle_unexpected_error(error):
        if isinstance(error, HTTPException):
            return jsonify({"status": "error", "message": error.description}), error.code
        # Keep exception text and tracebacks out of logs in case a dependency
        # includes request or credential data in an unexpected error.
        app.logger.error("Unhandled application error (%s)", type(error).__name__)
        return jsonify({"status": "error", "message": "Internal server error"}), 500

    return app
