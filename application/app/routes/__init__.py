"""Route registration."""

from app.routes.database import database_blueprint
from app.routes.health import health_blueprint
from app.routes.instance import instance_blueprint
from app.routes.main import main_blueprint
from app.routes.stress import stress_blueprint
from app.routes.system import system_blueprint


def register_routes(app):
    for blueprint in (
        main_blueprint,
        health_blueprint,
        database_blueprint,
        instance_blueprint,
        system_blueprint,
        stress_blueprint,
    ):
        app.register_blueprint(blueprint)
