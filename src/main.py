from __future__ import annotations
import argparse
from pprint import pprint
from sqlalchemy import text
from src.crud import CrudDemoResult, run_crud_demo
from src.database import SessionLocal
from src.queries import (
    consulta_desempenho_por_tema,
    consulta_quizzes_com_professor,
    consulta_tentativas_concluidas,
    consulta_top_tentativas,
)

def cmd_test_connection():
    with SessionLocal() as session:
        session.execute(text("SELECT 1"))
    print("Conexao com PostgreSQL realizada com sucesso.")

def cmd_crud_demo():
    with SessionLocal() as session:
        resultado: CrudDemoResult = run_crud_demo(session)

    print("\n=== CREATE (3 registros em temas) ===")
    for tema in resultado["created"]:
        print(f"id={tema.id} nome={tema.nome_tema}")

    print("\n=== READ (listagem ordenada/paginada) ===")
    for tema in resultado["listed"]:
        print(f"id={tema.id} nome={tema.nome_tema}")

    print("\n=== UPDATE (1 registro) ===")
    tema_atualizado = resultado["updated"]
    if tema_atualizado:
        print(f"id={tema_atualizado.id} nome={tema_atualizado.nome_tema}")

    print("\n=== DELETE (1 registro) ===")
    print(f"remocao_executada={resultado['deleted_ok']}")

def cmd_queries():
    with SessionLocal() as session:
        print("\n=== Consulta 1: Quizzes com professor e total de perguntas (JOIN) ===")
        pprint(consulta_quizzes_com_professor(session))

        print("\n=== Consulta 2: Tentativas concluidas com aluno e quiz (JOIN) ===")
        pprint(consulta_tentativas_concluidas(session))

        print("\n=== Consulta 3: Desempenho medio por tema (agregacao com relacionamento) ===")
        pprint(consulta_desempenho_por_tema(session))

        print("\n=== Consulta 4: Top tentativas (filtro + ordenacao) ===")
        pprint(consulta_top_tentativas(session, limite=10))

def build_parser():
    parser = argparse.ArgumentParser(description="Projeto ORM SQLAlchemy - Eduq")
    parser.add_argument(
        "command",
        choices=["test-connection", "crud-demo", "queries"],
        help="Comando a executar",
    )
    return parser

def main():
    parser = build_parser()
    args = parser.parse_args()

    if args.command == "test-connection":
        cmd_test_connection()
    elif args.command == "crud-demo":
        cmd_crud_demo()
    elif args.command == "queries":
        cmd_queries()

if __name__ == "__main__":
    main()
