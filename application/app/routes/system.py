"""Local host system metrics endpoint."""

from flask import Blueprint, jsonify

from app.services.system_metrics import get_system_metrics

system_blueprint = Blueprint("system", __name__)


@system_blueprint.get("/api/system")
def system():
    result = get_system_metrics()
    return jsonify(result), 200 if result["status"] == "available" else 503
