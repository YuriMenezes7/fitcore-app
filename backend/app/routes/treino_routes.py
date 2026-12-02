"""CRUD dos treinos e vinculacao de exercicios com series/carga."""
from flask import Blueprint, g, jsonify
from pymysql.err import IntegrityError

from ..db import all_rows, get_db, one, run
from ..helpers import (ApiError, body, optional_date, optional_decimal,
                       optional_text, positive_int, serialize, text_value)
from ..security import auth_required
from .exercicio_routes import allowed_exercise

bp = Blueprint('treinos', __name__, url_prefix='/api/treinos')


def owned_workout(workout_id):
    workout = one('SELECT * FROM treinos WHERE id=%s AND usuario_id=%s',
                  (workout_id, g.user['id']))
    if not workout:
        raise ApiError('Treino inexistente ou sem permissao.', 404)
    return workout


def workout_fields(data, previous=None):
    previous = previous or {}
    return (
        text_value(data.get('nome', previous.get('nome')), 'Nome do treino', 2, 120),
        optional_text(data.get('descricao', previous.get('descricao')), 'Descricao', 2000),
        positive_int(data.get('duracao_estimada_minutos', previous.get('duracao_estimada_minutos')),
                     'Duracao estimada', 1440, nullable=True),
        optional_date(data.get('data_planejada', previous.get('data_planejada'))),
    )


def workout_detail(workout_id):
    workout = owned_workout(workout_id)
    exercises = all_rows('''SELECT te.id AS associacao_id, te.exercicio_id, e.nome,
                            e.grupo_muscular, te.ordem, te.series, te.repeticoes,
                            te.descanso_segundos, te.carga_kg
                            FROM treino_exercicios te JOIN exercicios e ON e.id=te.exercicio_id
                            WHERE te.treino_id=%s ORDER BY te.ordem''', (workout_id,))
    workout['exercicios'] = exercises
    return serialize(workout)


def association_fields(data, previous=None):
    previous = previous or {}
    exercise_id = positive_int(data.get('exercicio_id', previous.get('exercicio_id')),
                               'exercicio_id', 2**63 - 1)
    allowed_exercise(exercise_id)
    order = positive_int(data.get('ordem', previous.get('ordem')), 'ordem')
    series = positive_int(data.get('series', previous.get('series')), 'series', 255)
    reps = text_value(data.get('repeticoes', previous.get('repeticoes')),
                      'repeticoes', 1, 30)
    rest = positive_int(data.get('descanso_segundos', previous.get('descanso_segundos', 60)),
                        'descanso_segundos', 65535, minimum=0)
    weight = optional_decimal(data.get('carga_kg', previous.get('carga_kg')),
                              'carga_kg')
    return exercise_id, order, series, reps, rest, weight


def owned_association(workout_id, association_id):
    owned_workout(workout_id)
    row = one('SELECT * FROM treino_exercicios WHERE id=%s AND treino_id=%s',
              (association_id, workout_id))
    if not row:
        raise ApiError('Associacao nao encontrada.', 404)
    return row


@bp.get('')
@auth_required
def list_workouts():
    workouts = all_rows('SELECT * FROM treinos WHERE usuario_id=%s ORDER BY id DESC',
                        (g.user['id'],))
    return jsonify({'treinos': serialize(workouts)})


@bp.get('/<int:workout_id>')
@auth_required
def get_workout(workout_id):
    return jsonify({'treino': workout_detail(workout_id)})


@bp.post('')
@auth_required
def create_workout():
    name, description, duration, planned = workout_fields(body())
    workout_id, _ = run('''INSERT INTO treinos
                            (usuario_id, nome, descricao, duracao_estimada_minutos, data_planejada)
                            VALUES (%s,%s,%s,%s,%s)''',
                        (g.user['id'], name, description, duration, planned))
    return jsonify({'mensagem': 'Treino criado.', 'treino': workout_detail(workout_id)}), 201


@bp.put('/<int:workout_id>')
@auth_required
def update_workout(workout_id):
    previous = owned_workout(workout_id)
    name, description, duration, planned = workout_fields(body(), previous)
    run('''UPDATE treinos SET nome=%s, descricao=%s,
           duracao_estimada_minutos=%s, data_planejada=%s WHERE id=%s''',
        (name, description, duration, planned, workout_id))
    return jsonify({'mensagem': 'Treino atualizado.', 'treino': workout_detail(workout_id)})


@bp.delete('/<int:workout_id>')
@auth_required
def delete_workout(workout_id):
    owned_workout(workout_id)
    run('DELETE FROM treinos WHERE id=%s AND usuario_id=%s', (workout_id, g.user['id']))
    return jsonify({'mensagem': 'Treino excluido. Historico preservado.'})


@bp.post('/<int:workout_id>/exercicios')
@auth_required
def add_exercise_to_workout(workout_id):
    owned_workout(workout_id)
    fields = association_fields(body())
    try:
        association_id, _ = run('''INSERT INTO treino_exercicios
                (treino_id, exercicio_id, ordem, series, repeticoes, descanso_segundos, carga_kg)
                VALUES (%s,%s,%s,%s,%s,%s,%s)''', (workout_id, *fields))
    except IntegrityError:
        get_db().rollback()
        raise ApiError('Exercicio ou ordem ja utilizados neste treino.', 409)
    return jsonify({'mensagem': 'Exercicio incluido no treino.', 'associacao_id': association_id,
                    'treino': workout_detail(workout_id)}), 201


@bp.put('/<int:workout_id>/exercicios/<int:association_id>')
@auth_required
def update_association(workout_id, association_id):
    previous = owned_association(workout_id, association_id)
    fields = association_fields(body(), previous)
    try:
        run('''UPDATE treino_exercicios SET exercicio_id=%s, ordem=%s, series=%s,
               repeticoes=%s, descanso_segundos=%s, carga_kg=%s WHERE id=%s AND treino_id=%s''',
            (*fields, association_id, workout_id))
    except IntegrityError:
        get_db().rollback()
        raise ApiError('Exercicio ou ordem ja utilizados neste treino.', 409)
    return jsonify({'mensagem': 'Exercicio do treino atualizado.', 'treino': workout_detail(workout_id)})


@bp.delete('/<int:workout_id>/exercicios/<int:association_id>')
@auth_required
def delete_association(workout_id, association_id):
    owned_association(workout_id, association_id)
    run('DELETE FROM treino_exercicios WHERE id=%s AND treino_id=%s',
        (association_id, workout_id))
    return jsonify({'mensagem': 'Exercicio removido do treino.'})


@bp.post('/<int:workout_id>/concluir')
@auth_required
def complete_workout(workout_id):
    workout = owned_workout(workout_id)
    data = body()
    duration = positive_int(data.get('duracao_real_minutos'), 'Duracao real', 1440, nullable=True)
    notes = optional_text(data.get('observacoes'), 'Observacoes', 2000)
    history_id, _ = run('''INSERT INTO historico_treinos
                (usuario_id, treino_id, nome_treino, duracao_real_minutos, observacoes)
                VALUES (%s,%s,%s,%s,%s)''',
                (g.user['id'], workout_id, workout['nome'], duration, notes))
    return jsonify({'mensagem': 'Treino concluido e salvo no historico.',
                    'historico_id': history_id}), 201
