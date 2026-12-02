"""Sessao persistida no MySQL. Nunca guardamos o token puro no banco."""
from datetime import datetime, timedelta
from functools import wraps
import hashlib
import hmac
import os
import secrets

from flask import g, request

from .db import one, run
from .helpers import ApiError


def sha256(value):
    return hashlib.sha256(value.encode('utf-8')).hexdigest()


def code_hash(user_id, code):
    secret = os.environ.get('APP_SECRET', '')
    if len(secret) < 32:
        raise RuntimeError('APP_SECRET precisa conter no minimo 32 caracteres.')
    return hmac.new(secret.encode('utf-8'), f'{user_id}:{code}'.encode('utf-8'), hashlib.sha256).hexdigest()


def create_session(user_id):
    token = secrets.token_urlsafe(48)
    expires = datetime.now() + timedelta(days=7)
    run('INSERT INTO sessoes (usuario_id, token_hash, expira_em) VALUES (%s, %s, %s)',
        (user_id, sha256(token), expires))
    return token


def auth_required(func):
    @wraps(func)
    def wrapper(*args, **kwargs):
        authorization = request.headers.get('Authorization', '')
        parts = authorization.split(' ', 1)
        if len(parts) != 2 or parts[0].lower() != 'bearer' or not parts[1].strip():
            raise ApiError('Autenticacao necessaria. Envie Authorization: Bearer TOKEN.', 401)
        row = one('''SELECT s.id AS sessao_id, u.id, u.nome_completo, u.email, u.criado_em
                     FROM sessoes s JOIN usuarios u ON u.id = s.usuario_id
                     WHERE s.token_hash = %s AND s.revogado_em IS NULL
                       AND s.expira_em > NOW()''', (sha256(parts[1].strip()),))
        if not row:
            raise ApiError('Sessao invalida ou expirada. Entre novamente.', 401)
        g.user = row
        return func(*args, **kwargs)
    return wrapper
