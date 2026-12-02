"""Perfil do usuario autenticado e exclusao da propria conta."""
from flask import Blueprint, g, jsonify
from pymysql.err import IntegrityError
from werkzeug.security import check_password_hash

from ..db import get_db, one, run
from ..helpers import ApiError, body, email_value, serialize, text_value
from ..security import auth_required

bp = Blueprint('usuarios', __name__, url_prefix='/api/users')


@bp.get('/me')
@auth_required
def me():
    return jsonify({'usuario': serialize({key: g.user[key] for key in
                   ('id', 'nome_completo', 'email', 'criado_em')})})


@bp.put('/me')
@auth_required
def update_me():
    data = body()
    name = text_value(data.get('nome_completo', g.user['nome_completo']), 'Nome completo', 3, 120)
    email = email_value(data.get('email', g.user['email']))
    try:
        run('UPDATE usuarios SET nome_completo=%s, email=%s WHERE id=%s',
            (name, email, g.user['id']))
    except IntegrityError:
        get_db().rollback()
        raise ApiError('Este e-mail ja esta cadastrado.', 409)
    return jsonify({'mensagem': 'Perfil atualizado.', 'usuario': {
        'id': g.user['id'], 'nome_completo': name, 'email': email}})


@bp.delete('/me')
@auth_required
def delete_me():
    data = body()
    password = data.get('senha')
    account = one('SELECT senha_hash FROM usuarios WHERE id=%s', (g.user['id'],))
    if not isinstance(password, str) or not account or not check_password_hash(account['senha_hash'], password):
        raise ApiError('Confirme sua senha para excluir a conta.', 403)
    # Remove as fichas e exercicios pessoais antes da conta, na mesma transacao.
    # Caso contrario, o SET NULL do criador tornaria exercicios pessoais publicos.
    conn = get_db()
    with conn.cursor() as cursor:
        cursor.execute('DELETE FROM treinos WHERE usuario_id=%s', (g.user['id'],))
        cursor.execute('DELETE FROM exercicios WHERE criado_por_usuario_id=%s', (g.user['id'],))
        cursor.execute('DELETE FROM usuarios WHERE id=%s', (g.user['id'],))
    conn.commit()
    return jsonify({'mensagem': 'Conta excluida.'})
