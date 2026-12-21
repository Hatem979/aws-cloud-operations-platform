"""Dashboard page."""

from flask import Blueprint, render_template

main_blueprint = Blueprint("main", __name__)


@main_blueprint.get("/")
def dashboard():
    return render_template("index.html")
