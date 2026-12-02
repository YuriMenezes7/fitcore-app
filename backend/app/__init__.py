"""Inicializacao do backend Flask do FitCore."""
import logging
import os

from flask import Flask, jsonify
from flask_cors import CORS
from pymysql import MySQLError
from werkzeug.exceptions import HTTPException

from .db import close_db, get_db
from .helpers import ApiError


def create_app():
    app = Flask(__name__)
    app.json.ensure_ascii = False

    origins = os.getenv('CORS_ORIGINS', '*')
    CORS(app, resources={r'/api/*': {'origins': origins.split(',') if origins != '*' else '*'}})
    app.teardown_appcontext(close_db)

    @app.errorhandler(ApiError)
    def handle_api_error(error):
        return jsonify({'erro': error.message}), error.status

    @app.errorhandler(MySQLError)
    def handle_mysql_error(error):
        app.logger.exception('Falha ao acessar o MySQL')
        return jsonify({'erro': 'Erro de banco de dados. Verifique a conexão e as tabelas.'}), 503

    @app.errorhandler(HTTPException)
    def handle_http_error(error):
        return jsonify({'erro': error.description}), error.code

    @app.errorhandler(Exception)
    def handle_unexpected_error(error):
        app.logger.exception('Erro inesperado na API')
        return jsonify({'erro': 'Erro interno no servidor.'}), 500

    @app.get('/api/health')
    def health():
        with get_db().cursor() as cursor:
            cursor.execute('SELECT 1 AS status')
            cursor.fetchone()
        return jsonify({'status': 'ok', 'aplicacao': 'FitCore', 'banco': 'conectado'})

    from .routes.auth_routes import bp as auth_bp
    from .routes.user_routes import bp as user_bp
    from .routes.exercicio_routes import bp as exercicio_bp
    from .routes.treino_routes import bp as treino_bp
    from .routes.historico_routes import bp as historico_bp
    for bp in (auth_bp, user_bp, exercicio_bp, treino_bp, historico_bp):
        app.register_blueprint(bp)

    if os.getenv('CORS_ORIGINS', '*') == '*':
        app.logger.warning('CORS=* habilitado; use apenas no desenvolvimento local.')
    return app
