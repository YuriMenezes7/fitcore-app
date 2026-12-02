"""CRUD do catalogo de exercicios; padroes sao somente leitura."""
from flask import Blueprint, g, jsonify
from pymysql.err import IntegrityError

from ..db import all_rows, get_db, one, run
from ..helpers import ApiError, body, optional_text, serialize, text_value
from ..security import auth_required

bp = Blueprint('exercicios', __name__, url_prefix='/api/exercicios')
GROUPS = {'Peito', 'Costas', 'Pernas', 'Ombros', 'Bíceps', 'Tríceps', 'Abdômen'}


def valid_fields(data, existing=None):
    existing = existing or {}
    name = text_value(data.get('nome', existing.get('nome')), 'Nome do exercicio', 2, 120)
    group = text_value(data.get('grupo_muscular', existing.get('grupo_muscular')),
                       'Grupo muscular', 2, 50)
    if group not in GROUPS:
        raise ApiError('Grupo muscular invalido. Use: ' + ', '.join(sorted(GROUPS)))
    description = optional_text(data.get('descricao', existing.get('descricao')), 'Descricao', 2000)
    return name, group, description


def allowed_exercise(exercise_id, only_owner=False):
    exercise = one('SELECT * FROM exercicios WHERE id=%s', (exercise_id,))
    if not exercise or (only_owner and exercise['criado_por_usuario_id'] != g.user['id']):
        raise ApiError('Exercicio inexistente ou sem permissao.', 404)
    if exercise['criado_por_usuario_id'] not in (None, g.user['id']):
        raise ApiError('Exercicio inexistente ou sem permissao.', 404)
    return exercise


@bp.get('')
@auth_required
def list_exercises():
    exercises = all_rows('''SELECT * FROM exercicios
                            WHERE criado_por_usuario_id IS NULL OR criado_por_usuario_id=%s
                            ORDER BY grupo_muscular, nome''', (g.user['id'],))
    return jsonify({'exercicios': serialize(exercises)})


@bp.get('/<int:exercise_id>')
@auth_required
def get_exercise(exercise_id):
    return jsonify({'exercicio': serialize(allowed_exercise(exercise_id))})


@bp.post('')
@auth_required
def create_exercise():
    name, group, description = valid_fields(body())
    new_id, _ = run('''INSERT INTO exercicios
                       (nome, grupo_muscular, descricao, criado_por_usuario_id)
                       VALUES (%s,%s,%s,%s)''', (name, group, description, g.user['id']))
    return jsonify({'mensagem': 'Exercicio criado.', 'exercicio':
                    serialize(allowed_exercise(new_id))}), 201


@bp.put('/<int:exercise_id>')
@auth_required
def update_exercise(exercise_id):
    exercise = allowed_exercise(exercise_id, only_owner=True)
    name, group, description = valid_fields(body(), exercise)
    run('UPDATE exercicios SET nome=%s, grupo_muscular=%s, descricao=%s WHERE id=%s',
        (name, group, description, exercise_id))
    return jsonify({'mensagem': 'Exercicio atualizado.',
                    'exercicio': serialize(allowed_exercise(exercise_id))})


@bp.delete('/<int:exercise_id>')
@auth_required
def delete_exercise(exercise_id):
    allowed_exercise(exercise_id, only_owner=True)
    try:
        run('DELETE FROM exercicios WHERE id=%s', (exercise_id,))
    except IntegrityError:
        get_db().rollback()
        raise ApiError('Remova o exercicio dos treinos antes de exclui-lo.', 409)
    return jsonify({'mensagem': 'Exercicio excluido.'})
