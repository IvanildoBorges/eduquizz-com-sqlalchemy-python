from __future__ import annotations
from collections.abc import Sequence
from typing import Any
from sqlalchemy import desc, func, select
from sqlalchemy.engine import Row
from sqlalchemy.orm import Session
from src.models import Pergunta, Quiz, QuizPergunta, Tema, Tentativa, Usuario

def consulta_quizzes_com_professor(session: Session):
    stmt = (
        select(
            Quiz.id,
            Quiz.titulo,
            Usuario.nome.label("professor"),
            func.count(QuizPergunta.id_pergunta).label("total_perguntas"),
        )
        .join(Quiz.professor)
        .outerjoin(Quiz.quiz_links)
        .group_by(Quiz.id, Quiz.titulo, Usuario.nome)
        .order_by(Quiz.titulo.asc())
    )
    return session.execute(stmt).all()


def consulta_tentativas_concluidas(session: Session):
    stmt = (
        select(
            Tentativa.id,
            Usuario.nome.label("aluno"),
            Quiz.titulo.label("quiz"),
            Tentativa.pontuacao_total,
            Tentativa.status,
        )
        .join(Tentativa.aluno)
        .join(Tentativa.quiz)
        .where(Tentativa.status == "CONCLUIDO")
        .order_by(desc(Tentativa.pontuacao_total), Tentativa.id.asc())
    )
    return session.execute(stmt).all()


def consulta_desempenho_por_tema(session: Session):
    stmt = (
        select(
            Tema.nome_tema,
            func.count(func.distinct(Tentativa.id)).label("total_tentativas"),
            func.coalesce(func.round(func.avg(Tentativa.pontuacao_total), 2), 0.0).label(
                "media_pontuacao"
            ),
        )
        .join(Tema.perguntas)
        .join(Pergunta.quiz_links)
        .join(QuizPergunta.quiz)
        .join(Quiz.tentativas)
        .where(Tentativa.status == "CONCLUIDO")
        .group_by(Tema.nome_tema)
        .order_by(desc("media_pontuacao"), Tema.nome_tema.asc())
    )
    return session.execute(stmt).all()


def consulta_top_tentativas(session: Session, limite: int = 10):
    stmt = (
        select(
            Tentativa.id,
            Usuario.nome.label("aluno"),
            Quiz.titulo.label("quiz"),
            Tentativa.pontuacao_total,
            Tentativa.data_inicio_tentativa,
        )
        .join(Tentativa.aluno)
        .join(Tentativa.quiz)
        .where(Tentativa.status == "CONCLUIDO")
        .order_by(desc(Tentativa.pontuacao_total), desc(Tentativa.data_inicio_tentativa))
        .limit(limite)
    )
    return session.execute(stmt).all()
