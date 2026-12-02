"""Cadastro, login, logout e recuperacao de senha."""
from datetime import datetime, timedelta
import hmac
import secrets

from flask import Blueprint, g, jsonify
from pymysql.err import IntegrityError
from werkzeug.security import check_password_hash, generate_password_hash

from ..db import get_db, one, run
from ..email_sender import send_recovery_code
from ..helpers import ApiError, body, email_value, password_value, serialize, text_value
from ..security import auth_required, code_hash, create_session, sha256

bp = Blueprint('auth', __name__, url_prefix='/api/auth')


@bp.post('/register')
def register():
    data = body()
    name = text_value(data.get('nome_completo'), 'Nome completo', 3, 120)
    email = email_value(data.get('email'))
    password = password_value(data.get('senha'))
    if one('SELECT id FROM usuarios WHERE email = %s', (email,)):
        raise ApiError('Este e-mail ja esta cadastrado.', 409)
    try:
        user_id, _ = run('INSERT INTO usuarios (nome_completo, email, senha_hash) VALUES (%s, %s, %s)',
                         (name, email, generate_password_hash(password)))
    except IntegrityError:
        get_db().rollback()
        raise ApiError('Este e-mail ja esta cadastrado.', 409)
    return jsonify({'mensagem': 'Usuario cadastrado com sucesso.',
                    'usuario': {'id': user_id, 'nome_completo': name, 'email': email}}), 201


@bp.post('/login')
def login():
    data = body()
    email = email_value(data.get('email'))
    password = data.get('senha')
    if not isinstance(password, str):
        raise ApiError('Informe sua senha.')
    user = one('SELECT id, nome_completo, email, senha_hash FROM usuarios WHERE email=%s', (email,))
    if not user or not check_password_hash(user['senha_hash'], password):
        raise ApiError('E-mail ou senha incorretos.', 401)
    token = create_session(user['id'])
    return jsonify({'mensagem': 'Login realizado.', 'token': token, 'token_tipo': 'Bearer',
                    'expira_em_segundos': 7 * 24 * 3600,
                    'usuario': {'id': user['id'], 'nome_completo': user['nome_completo'],
                                'email': user['email']}})


@bp.post('/logout')
@auth_required
def logout():
    run('UPDATE sessoes SET revogado_em = NOW() WHERE id = %s AND revogado_em IS NULL',
        (g.user['sessao_id'],))
    return jsonify({'mensagem': 'Logout realizado. Sessao encerrada.'})


@bp.post('/forgot-password')
def forgot_password():
    data = body()
    email = email_value(data.get('email'))
    user = one('SELECT id FROM usuarios WHERE email = %s', (email,))
    message = {'mensagem': 'Se o e-mail estiver cadastrado, um codigo sera enviado.'}
    if not user:
        return jsonify(message)
    recent = one('''SELECT criado_em FROM recuperacoes_senha
                    WHERE usuario_id = %s ORDER BY id DESC LIMIT 1''', (user['id'],))
    if recent and recent['criado_em'] > datetime.now() - timedelta(seconds=60):
        raise ApiError('Aguarde 60 segundos antes de solicitar outro codigo.', 429)

    code = f'{secrets.randbelow(1_000_000):06d}'
    # Invalidar codigos antigos antes de gerar outro.
    conn = get_db()
    with conn.cursor() as cursor:
        cursor.execute('''UPDATE recuperacoes_senha SET utilizado_em=NOW()
                          WHERE usuario_id=%s AND utilizado_em IS NULL''', (user['id'],))
        cursor.execute('''INSERT INTO recuperacoes_senha
                          (usuario_id, codigo_hash, expira_em) VALUES (%s,%s,%s)''',
                       (user['id'], code_hash(user['id'], code), datetime.now() + timedelta(minutes=15)))
        recovery_id = cursor.lastrowid
    conn.commit()
    try:
        send_recovery_code(email, code)
    except ApiError:
        run('UPDATE recuperacoes_senha SET utilizado_em=NOW() WHERE id=%s', (recovery_id,))
        raise
    return jsonify(message)


@bp.post('/verify-code')
def verify_code():
    data = body()
    email = email_value(data.get('email'))
    code = data.get('codigo')
    if not isinstance(code, str) or len(code) != 6 or not code.isascii() or not code.isdigit():
        raise ApiError('Informe o codigo de 6 digitos.')
    user = one('SELECT id FROM usuarios WHERE email=%s', (email,))
    if not user:
        raise ApiError('Codigo invalido ou expirado.', 400)
    row = one('''SELECT id, codigo_hash, expira_em, tentativas FROM recuperacoes_senha
                 WHERE usuario_id=%s AND utilizado_em IS NULL
                 ORDER BY id DESC LIMIT 1''', (user['id'],))
    if not row or row['expira_em'] <= datetime.now():
        raise ApiError('Codigo invalido ou expirado.', 400)
    if row['tentativas'] >= 5:
        raise ApiError('Limite de tentativas atingido. Solicite um novo codigo.', 429)
    if not hmac.compare_digest(code_hash(user['id'], code), row['codigo_hash']):
        run('UPDATE recuperacoes_senha SET tentativas=tentativas+1 WHERE id=%s', (row['id'],))
        raise ApiError('Codigo invalido ou expirado.', 400)
    # Este token curto de recuperacao precisa ser enviado na etapa de troca da senha.
    reset_token = secrets.token_urlsafe(40)
    run('''UPDATE recuperacoes_senha SET reset_token_hash=%s, verificado_em=NOW()
           WHERE id=%s''', (sha256(reset_token), row['id']))
    return jsonify({'mensagem': 'Codigo validado.', 'reset_token': reset_token})


@bp.post('/reset-password')
def reset_password():
    data = body()
    email = email_value(data.get('email'))
    reset_token = data.get('reset_token')
    password = password_value(data.get('nova_senha'))
    if not isinstance(reset_token, str) or len(reset_token) < 30:
        raise ApiError('Token de recuperacao invalido.', 401)
    conn = get_db()
    with conn.cursor() as cursor:
        cursor.execute('''SELECT r.id, u.id AS usuario_id, r.expira_em
                          FROM recuperacoes_senha r JOIN usuarios u ON u.id=r.usuario_id
                          WHERE u.email=%s AND r.reset_token_hash=%s
                            AND r.verificado_em IS NOT NULL AND r.utilizado_em IS NULL
                          ORDER BY r.id DESC LIMIT 1 FOR UPDATE''',
                       (email, sha256(reset_token)))
        row = cursor.fetchone()
        if not row or row['expira_em'] <= datetime.now():
            raise ApiError('Recuperacao invalida ou expirada.', 401)
        cursor.execute('UPDATE usuarios SET senha_hash=%s WHERE id=%s',
                       (generate_password_hash(password), row['usuario_id']))
        cursor.execute('UPDATE recuperacoes_senha SET utilizado_em=NOW() WHERE id=%s', (row['id'],))
        cursor.execute('UPDATE sessoes SET revogado_em=NOW() WHERE usuario_id=%s AND revogado_em IS NULL',
                       (row['usuario_id'],))
    conn.commit()
    return jsonify({'mensagem': 'Senha alterada com sucesso. Faca login novamente.'})
