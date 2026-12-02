"""Historico de treino e estatisticas reais para a dashboard."""
from flask import Blueprint, g, jsonify

from ..db import all_rows, one
from ..helpers import serialize
from ..security import auth_required

bp = Blueprint('historico', __name__, url_prefix='/api')


@bp.get('/historico')
@auth_required
def history():
    rows = all_rows('''SELECT * FROM historico_treinos WHERE usuario_id=%s
                       ORDER BY concluido_em DESC, id DESC''', (g.user['id'],))
    return jsonify({'historico': serialize(rows)})


@bp.get('/dashboard')
@auth_required
def dashboard():
    # Nao confundir "realizados" com treinos distintos: cada conclusao conta.
    completed = one('SELECT COUNT(*) AS total FROM historico_treinos WHERE usuario_id=%s',
                    (g.user['id'],))['total']
    week = one('''SELECT COUNT(*) AS total FROM historico_treinos
                   WHERE usuario_id=%s AND YEARWEEK(concluido_em, 1)=YEARWEEK(NOW(), 1)''',
               (g.user['id'],))['total']
    planned = one('SELECT COUNT(*) AS total FROM treinos WHERE usuario_id=%s',
                  (g.user['id'],))['total']
    # Pendente = ficha nunca concluida (e nao treinos por semana).
    pending = one('''SELECT COUNT(*) AS total FROM treinos t
                     WHERE t.usuario_id=%s
                       AND NOT EXISTS (SELECT 1 FROM historico_treinos h
                                       WHERE h.treino_id=t.id AND h.usuario_id=t.usuario_id)''',
                  (g.user['id'],))['total']
    return jsonify({'resumo': {'realizados': completed, 'planejados': planned,
                               'pendentes': pending, 'realizados_na_semana': week}})
