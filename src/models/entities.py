from __future__ import annotations
import uuid
from datetime import datetime
from decimal import Decimal
from typing import List, Optional
from sqlalchemy import (
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Identity,
    Integer,
    Numeric,
    String,
    Text,
    UniqueConstraint,
    func,
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship
from src.models.base import Base


class Tema(Base):
    __tablename__ = "temas"

    id: Mapped[int] = mapped_column(Integer, Identity(always=True), primary_key=True)
    nome_tema: Mapped[str] = mapped_column(String(100), nullable=False, unique=True)

    perguntas: Mapped[List["Pergunta"]] = relationship(
        back_populates="tema", cascade="all, delete-orphan"
    )


class Usuario(Base):
    __tablename__ = "usuarios"

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    nome: Mapped[str] = mapped_column(String(150), nullable=False)
    email: Mapped[str] = mapped_column(String(255), nullable=False, unique=True)
    matricula: Mapped[str] = mapped_column(String(50), nullable=False, unique=True)
    senha_hash: Mapped[str] = mapped_column(Text, nullable=False)
    tipo_usuario: Mapped[str] = mapped_column(String(20), nullable=False)
    criado_em: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.current_timestamp()
    )

    __table_args__ = (
        CheckConstraint("tipo_usuario IN ('PROFESSOR', 'ALUNO')", name="ck_usuario_tipo"),
    )

    quizzes_criados: Mapped[List["Quiz"]] = relationship(back_populates="professor")
    tentativas: Mapped[List["Tentativa"]] = relationship(back_populates="aluno")


class Pergunta(Base):
    __tablename__ = "perguntas"

    id: Mapped[int] = mapped_column(Integer, Identity(always=True), primary_key=True)
    enunciado: Mapped[str] = mapped_column(Text, nullable=False)
    nivel_dificuldade: Mapped[str] = mapped_column(String(10), nullable=False)
    id_tema: Mapped[int] = mapped_column(
        ForeignKey("temas.id", ondelete="CASCADE"), nullable=False
    )

    __table_args__ = (
        CheckConstraint(
            "nivel_dificuldade IN ('FÁCIL', 'MÉDIO', 'DIFÍCIL')",
            name="ck_pergunta_nivel",
        ),
        UniqueConstraint("enunciado", "id_tema", name="uq_enunciado_tema"),
    )

    tema: Mapped["Tema"] = relationship(back_populates="perguntas")
    alternativas: Mapped[List["Alternativa"]] = relationship(
        back_populates="pergunta", cascade="all, delete-orphan"
    )
    quiz_links: Mapped[List["QuizPergunta"]] = relationship(
        back_populates="pergunta", cascade="all, delete-orphan"
    )
    quizzes: Mapped[List["Quiz"]] = relationship(
        secondary="quiz_perguntas",
        back_populates="perguntas",
        overlaps="quiz_links,quiz,pergunta",
    )


class Alternativa(Base):
    __tablename__ = "alternativas"

    id: Mapped[int] = mapped_column(Integer, Identity(always=True), primary_key=True)
    id_pergunta: Mapped[int] = mapped_column(
        ForeignKey("perguntas.id", ondelete="CASCADE"), nullable=False
    )
    texto_alternativa: Mapped[str] = mapped_column(Text, nullable=False)
    eh_correta: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)

    __table_args__ = (
        UniqueConstraint("id_pergunta", "texto_alternativa", name="uq_alternativa_por_pergunta"),
    )

    pergunta: Mapped["Pergunta"] = relationship(back_populates="alternativas")
    respostas: Mapped[List["RespostaTentativa"]] = relationship(back_populates="alternativa")


class Quiz(Base):
    __tablename__ = "quiz"

    id: Mapped[int] = mapped_column(Integer, Identity(always=True), primary_key=True)
    titulo: Mapped[str] = mapped_column(String(200), nullable=False)
    tempo_limite: Mapped[Optional[int]] = mapped_column(Integer)
    max_tentativas: Mapped[int] = mapped_column(Integer, nullable=False, default=1)
    id_professor: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("usuarios.id", ondelete="RESTRICT"), nullable=False
    )
    criado_em: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.current_timestamp()
    )

    __table_args__ = (
        CheckConstraint("tempo_limite > 0", name="ck_quiz_tempo_limite"),
        CheckConstraint("max_tentativas >= 1", name="ck_quiz_max_tentativas"),
    )

    professor: Mapped["Usuario"] = relationship(back_populates="quizzes_criados")
    quiz_links: Mapped[List["QuizPergunta"]] = relationship(
        back_populates="quiz", cascade="all, delete-orphan"
    )
    perguntas: Mapped[List["Pergunta"]] = relationship(
        secondary="quiz_perguntas",
        back_populates="quizzes",
        overlaps="quiz_links,pergunta,quiz",
    )
    tentativas: Mapped[List["Tentativa"]] = relationship(
        back_populates="quiz", cascade="all, delete-orphan"
    )


class QuizPergunta(Base):
    __tablename__ = "quiz_perguntas"

    id_quiz: Mapped[int] = mapped_column(
        ForeignKey("quiz.id", ondelete="CASCADE"), primary_key=True
    )
    id_pergunta: Mapped[int] = mapped_column(
        ForeignKey("perguntas.id", ondelete="CASCADE"), primary_key=True
    )

    quiz: Mapped["Quiz"] = relationship(back_populates="quiz_links", overlaps="perguntas,quizzes")
    pergunta: Mapped["Pergunta"] = relationship(
        back_populates="quiz_links", overlaps="perguntas,quizzes"
    )


class Tentativa(Base):
    __tablename__ = "tentativas"

    id: Mapped[int] = mapped_column(Integer, Identity(always=True), primary_key=True)
    id_quiz: Mapped[int] = mapped_column(ForeignKey("quiz.id", ondelete="CASCADE"), nullable=False)
    id_aluno: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("usuarios.id", ondelete="RESTRICT"), nullable=False
    )
    data_inicio_tentativa: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.current_timestamp()
    )
    data_fim_tentativa: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True))
    pontuacao_total: Mapped[Decimal] = mapped_column(Numeric(5, 2), nullable=False, default=0.00)
    status: Mapped[str] = mapped_column(String(20), nullable=False, default="EM_ANDAMENTO")

    __table_args__ = (
        CheckConstraint("pontuacao_total >= 0", name="ck_tentativas_pontuacao"),
        CheckConstraint(
            "status IN ('EM_ANDAMENTO', 'CONCLUIDO', 'EXPIRADO')", name="ck_tentativas_status"
        ),
        CheckConstraint(
            "data_fim_tentativa IS NULL OR data_fim_tentativa >= data_inicio_tentativa",
            name="ck_tentativas_datas",
        ),
    )

    quiz: Mapped["Quiz"] = relationship(back_populates="tentativas")
    aluno: Mapped["Usuario"] = relationship(back_populates="tentativas")
    respostas: Mapped[List["RespostaTentativa"]] = relationship(
        back_populates="tentativa", cascade="all, delete-orphan"
    )


class RespostaTentativa(Base):
    __tablename__ = "respostas_tentativa"

    id: Mapped[int] = mapped_column(Integer, Identity(always=True), primary_key=True)
    id_tentativa: Mapped[int] = mapped_column(
        ForeignKey("tentativas.id", ondelete="CASCADE"), nullable=False
    )
    id_pergunta: Mapped[int] = mapped_column(ForeignKey("perguntas.id"), nullable=False)
    id_alternativa: Mapped[int] = mapped_column(
        ForeignKey("alternativas.id", ondelete="CASCADE"), nullable=False
    )

    tentativa: Mapped["Tentativa"] = relationship(back_populates="respostas")
    pergunta: Mapped["Pergunta"] = relationship()
    alternativa: Mapped["Alternativa"] = relationship(back_populates="respostas")
