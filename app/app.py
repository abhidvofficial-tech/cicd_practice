from flask import Flask, jsonify


def create_app():
    app = Flask(__name__)

    @app.get("/")
    def index():
        return jsonify(service="cicd-practice", status="ok")

    @app.get("/health")
    def health():
        return jsonify(status="healthy")

    return app


app = create_app()
