
"""Envio dos códigos de recuperação de senha do FitCore."""

import os
import smtplib
import ssl

from email.message import EmailMessage
from email.utils import formataddr

import requests

from .helpers import ApiError


def send_recovery_code(to_email, code):
    mode = os.getenv("EMAIL_MODE", "console").strip().lower()

    # Modo de teste: mostra o código no terminal Flask.
    if mode == "console":
        print(
            f"\n[FITCORE DEV] Código para {to_email}: {code}\n",
            flush=True
        )
        return

    # Envio real pelo Gmail.
    if mode == "gmail":
        email = os.getenv("GMAIL_ADDRESS", "").strip()

        senha_app = os.getenv(
            "GMAIL_APP_PASSWORD", ""
        ).replace(" ", "")

        if not email or not senha_app:
            raise ApiError(
                "Configure o Gmail no arquivo .env.",
                503
            )

        mensagem = EmailMessage()
        mensagem["Subject"] = "FitCore - Código de recuperação"
        mensagem["From"] = formataddr(("FitCore", email))
        mensagem["To"] = to_email

        mensagem.set_content(
            f"Seu código de recuperação do FitCore é: {code}\n\n"
            "Este código é válido por 15 minutos.\n"
            "Não compartilhe este código com ninguém."
        )

        try:
            with smtplib.SMTP(
                "smtp.gmail.com", 587, timeout=20
            ) as servidor:

                servidor.ehlo()

                servidor.starttls(
                    context=ssl.create_default_context()
                )

                servidor.ehlo()
                servidor.login(email, senha_app)
                servidor.send_message(mensagem)

        except (smtplib.SMTPException, OSError) as erro:
            raise ApiError(
                "Não foi possível enviar o e-mail pelo Gmail.",
                502
            ) from erro

        return

    # Mantém compatibilidade com o modo Brevo anterior.
    if mode == "brevo":
        chave = os.getenv("BREVO_API_KEY", "")
        remetente = os.getenv("BREVO_FROM_EMAIL", "")

        if not chave or not remetente:
            raise ApiError(
                "Configure as credenciais do Brevo.",
                503
            )

        try:
            resposta = requests.post(
                "https://api.brevo.com/v3/smtp/email",
                headers={
                    "api-key": chave,
                    "Content-Type": "application/json",
                    "accept": "application/json",
                },
                json={
                    "sender": {
                        "name": os.getenv(
                            "BREVO_FROM_NAME", "FitCore"
                        ),
                        "email": remetente,
                    },
                    "to": [{"email": to_email}],
                    "subject": "FitCore - Código de recuperação",
                    "textContent": (
                        f"Seu código de recuperação é: {code}. "
                        "Válido por 15 minutos."
                    ),
                },
                timeout=15,
            )

            resposta.raise_for_status()

        except requests.RequestException as erro:
            raise ApiError(
                "Não foi possível enviar o e-mail.",
                502
            ) from erro

        return

    raise ApiError("EMAIL_MODE inválido.", 503)
