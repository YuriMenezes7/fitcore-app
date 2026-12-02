"""Teste fim a fim: execute com `python testar_api.py` apos subir o Flask.

Cria um usuario exclusivo de teste, verifica cadastro/login/CRUD/historico,
encerra sessao e apaga a conta de teste ao final.
Nao toca nos dados dos usuarios reais.
"""
import os
import secrets
import sys

import requests

API = os.getenv('API_URL', 'http://127.0.0.1:5000/api')
EMAIL = f'teste-backend-{secrets.token_hex(5)}@example.com'
PASSWORD = 'SenhaForte123!'


def call(method, path, token=None, data=None, expected=200):
    headers = {'Authorization': f'Bearer {token}'} if token else {}
    response = requests.request(method, API + path, headers=headers, json=data, timeout=10)
    if response.status_code != expected:
        raise AssertionError(
            f'{method} {path}: esperado {expected}, recebido {response.status_code}: {response.text}'
        )
    print(f'  OK {response.status_code} {method} {path}')
    return response.json()


def main():
    print('Iniciando teste da API FitCore em', API)
    call('GET', '/health')
    call('POST', '/auth/register', data={
        'nome_completo': 'Usuario Teste Backend', 'email': EMAIL, 'senha': PASSWORD
    }, expected=201)
    login = call('POST', '/auth/login', data={'email': EMAIL, 'senha': PASSWORD})
    token = login['token']
    call('GET', '/users/me', token=token)
    call('GET', '/exercicios', token=token)
    exercise_id = call('POST', '/exercicios', token=token, expected=201, data={
        'nome': 'Exercicio Avaliacao', 'grupo_muscular': 'Peito',
        'descricao': 'Registro temporario de teste'
    })['exercicio']['id']
    call('PUT', f'/exercicios/{exercise_id}', token=token, data={
        'nome': 'Exercicio Avaliacao Alterado', 'grupo_muscular': 'Peito'
    })
    workout_id = call('POST', '/treinos', token=token, expected=201, data={
        'nome': 'Treino de teste', 'duracao_estimada_minutos': 35
    })['treino']['id']
    association = call('POST', f'/treinos/{workout_id}/exercicios', token=token,
                       expected=201, data={
        'exercicio_id': exercise_id, 'ordem': 1, 'series': 3,
        'repeticoes': '12', 'descanso_segundos': 60, 'carga_kg': 10.5
    })
    association_id = association['associacao_id']
    call('PUT', f'/treinos/{workout_id}/exercicios/{association_id}', token=token,
         data={'series': 4})
    call('GET', f'/treinos/{workout_id}', token=token)
    call('GET', '/treinos', token=token)
    call('POST', f'/treinos/{workout_id}/concluir', token=token, expected=201,
         data={'duracao_real_minutos': 40})
    call('GET', '/historico', token=token)
    call('GET', '/dashboard', token=token)
    call('DELETE', f'/treinos/{workout_id}/exercicios/{association_id}', token=token)
    call('DELETE', f'/treinos/{workout_id}', token=token)
    call('DELETE', f'/exercicios/{exercise_id}', token=token)
    call('POST', '/auth/logout', token=token, data={})
    call('GET', '/users/me', token=token, expected=401)
    token2 = call('POST', '/auth/login', data={
        'email': EMAIL, 'senha': PASSWORD
    })['token']
    call('DELETE', '/users/me', token=token2, data={'senha': PASSWORD})
    print('\nSUCESSO: o backend passou pelo fluxo integrado. Conta de teste excluida.')


if __name__ == '__main__':
    try:
        main()
    except (AssertionError, requests.RequestException, KeyError) as error:
        print('\nFALHA:', error)
        sys.exit(1)
