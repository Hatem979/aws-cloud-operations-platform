"""Database connectivity endpoint."""

from flask import Blueprint, current_app, jsonify

from app.services.database_service import check_database

database_blueprint = Blueprint("database", __name__)


@database_blueprint.get("/api/database")
def database_health():
    result = check_database(current_app.config)
    return jsonify(result), 200 if result["status"] == "connected" else 503
