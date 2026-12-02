"""Validacoes reutilizaveis, erros e formatacao de respostas JSON."""
from datetime import date, datetime
from decimal import Decimal
import re

from flask import request


class ApiError(Exception):
    def __init__(self, message, status=400):
        self.message = message
        self.status = status
        super().__init__(message)


def body():
    if not request.is_json:
        raise ApiError('Envie os dados como JSON (Content-Type: application/json).', 415)
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        raise ApiError('O corpo JSON deve ser um objeto.')
    return data


def text_value(value, label, minimum=1, maximum=120):
    if not isinstance(value, str):
        raise ApiError(f'{label} deve ser um texto.')
    value = value.strip()
    if not minimum <= len(value) <= maximum:
        raise ApiError(f'{label} deve ter entre {minimum} e {maximum} caracteres.')
    return value


def optional_text(value, label, maximum=1000):
    if value is None or value == '':
        return None
    return text_value(value, label, 1, maximum)


def positive_int(value, label, maximum=65535, minimum=1, nullable=False):
    if value is None and nullable:
        return None
    if isinstance(value, bool) or not isinstance(value, int) or not minimum <= value <= maximum:
        raise ApiError(f'{label} deve ser um numero inteiro entre {minimum} e {maximum}.')
    return value


def optional_date(value):
    if value is None or value == '':
        return None
    if isinstance(value, date):
        return value.isoformat()
    if not isinstance(value, str):
        raise ApiError('data_planejada deve ser uma data no formato AAAA-MM-DD.')
    try:
        return date.fromisoformat(value).isoformat()
    except ValueError:
        raise ApiError('data_planejada deve ser uma data valida (AAAA-MM-DD).')


def optional_decimal(value, label, maximum='9999.99'):
    if value is None or value == '':
        return None
    try:
        number = Decimal(str(value))
    except Exception:
        raise ApiError(f'{label} deve ser um numero valido.')
    if not number.is_finite() or number < 0 or number > Decimal(maximum):
        raise ApiError(f'{label} deve estar entre 0 e {maximum}.')
    if number.as_tuple().exponent < -2:
        raise ApiError(f'{label} aceita no maximo duas casas decimais.')
    return number


def email_value(value):
    email = text_value(value, 'E-mail', 5, 191).lower()
    if not re.fullmatch(r'[^\s@]+@[^\s@]+\.[^\s@]+', email):
        raise ApiError('Informe um e-mail valido.')
    return email


def password_value(value):
    if not isinstance(value, str) or not 8 <= len(value) <= 128:
        raise ApiError('A senha deve ter entre 8 e 128 caracteres.')
    return value


def serialize(value):
    if isinstance(value, (date, datetime)):
        return value.isoformat()
    if isinstance(value, Decimal):
        return float(value)
    if isinstance(value, dict):
        return {key: serialize(item) for key, item in value.items()}
    if isinstance(value, list):
        return [serialize(item) for item in value]
    return value
