"""Bounded, opt-in CPU workload endpoint."""

import hmac

from flask import Blueprint, current_app, jsonify, request

from app.services.stress_service import stress_manager

stress_blueprint = Blueprint("stress", __name__)


@stress_blueprint.post("/api/stress")
def start_stress():
    config = current_app.config
    if not config["STRESS_TEST_ENABLED"]:
        return jsonify({"status": "disabled"}), 404

    expected = config["STRESS_TEST_TOKEN"]
    supplied = request.headers.get("Authorization", "")
    supplied = supplied[7:] if supplied.startswith("Bearer ") else ""
    if not expected or not hmac.compare_digest(supplied, expected):
        return jsonify({"status": "unauthorized"}), 401

    payload = request.get_json(silent=True) or {}
    duration = payload.get("duration_seconds", 10)
    workers = payload.get("workers", 1)
    if (not isinstance(duration, int) or isinstance(duration, bool)
            or not 1 <= duration <= config["STRESS_TEST_MAX_DURATION"]):
        return jsonify({"status": "error", "message": "Invalid duration_seconds"}), 400
    if (not isinstance(workers, int) or isinstance(workers, bool)
            or not 1 <= workers <= config["STRESS_TEST_MAX_WORKERS"]):
        return jsonify({"status": "error", "message": "Invalid workers"}), 400

    result = stress_manager.start(duration, workers)
    if result["status"] == "completed":
        return jsonify(result), 200
    if result["status"] == "unavailable":
        return jsonify(result), 503
    return jsonify(result), 409
