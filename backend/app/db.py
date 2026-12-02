"""Uma conexao MySQL por requisicao, encerrada automaticamente."""
import os

import pymysql
from flask import g


def get_db():
    if 'mysql' not in g:
        g.mysql = pymysql.connect(
            host=os.getenv('DB_HOST', '127.0.0.1'),
            port=int(os.getenv('DB_PORT', '3306')),
            user=os.getenv('DB_USER', 'root'),
            password=os.getenv('DB_PASSWORD', ''),
            database=os.getenv('DB_NAME', 'fitcore'),
            charset='utf8mb4',
            cursorclass=pymysql.cursors.DictCursor,
            autocommit=False,
            connect_timeout=5,
            read_timeout=10,
            write_timeout=10,
        )
    return g.mysql


def close_db(error=None):
    connection = g.pop('mysql', None)
    if connection is not None:
        # O PyMySQL descarta transacoes nao confirmadas ao fechar.
        connection.close()


def one(query, params=()):
    with get_db().cursor() as cursor:
        cursor.execute(query, params)
        return cursor.fetchone()


def all_rows(query, params=()):
    with get_db().cursor() as cursor:
        cursor.execute(query, params)
        return cursor.fetchall()


def run(query, params=()):
    """Executa SQL e devolve (id_inserido, linhas_afetadas). Commit explicito."""
    conn = get_db()
    with conn.cursor() as cursor:
        cursor.execute(query, params)
        result = (cursor.lastrowid, cursor.rowcount)
    conn.commit()
    return result
