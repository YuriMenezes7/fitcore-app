"""Execute: python run.py"""
import os
from dotenv import load_dotenv

load_dotenv()

from app import create_app  # noqa: E402

app = create_app()

if __name__ == '__main__':
    if os.environ.get('DB_PASSWORD', '').startswith('COLOQUE_'):
        raise RuntimeError('Edite a senha DB_PASSWORD no arquivo .env antes de executar.')
    app.run(host=os.getenv('HOST', '0.0.0.0'), port=int(os.getenv('PORT', '5000')),
            debug=os.getenv('DEBUG', 'false').lower() == 'true')
