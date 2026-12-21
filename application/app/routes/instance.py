"""EC2 instance metadata endpoint."""

from flask import Blueprint, current_app, jsonify

from app.services.instance_metadata import get_instance_metadata

instance_blueprint = Blueprint("instance", __name__)


@instance_blueprint.get("/api/instance")
def instance():
    result = get_instance_metadata(current_app.config["METADATA_TIMEOUT"])
    return jsonify(result), 200 if result["status"] == "available" else 503
