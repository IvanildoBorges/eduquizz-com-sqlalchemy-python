from __future__ import annotations
from datetime import datetime
from typing import Sequence
from typing import TypedDict
from sqlalchemy import select
from sqlalchemy.orm import Session
from src.models import Tema

class CrudDemoResult(TypedDict):
    created: list[Tema]
    listed: list[Tema]
    updated: Tema | None
    deleted_ok: bool

def create_temas(session: Session, nomes: Sequence[str]):
    temas = [Tema(nome_tema=nome) for nome in nomes]
    session.add_all(temas)
    session.commit()
    for tema in temas:
        session.refresh(tema)
    return temas

def list_temas(session: Session, page: int = 1, page_size: int = 10):
    offset = max(page - 1, 0) * page_size
    stmt = select(Tema).order_by(Tema.nome_tema.asc()).offset(offset).limit(page_size)
    return list(session.scalars(stmt))

def update_tema_nome(session: Session, tema_id: int, novo_nome: str):
    tema = session.get(Tema, tema_id)
    if tema is None:
        return None
    tema.nome_tema = novo_nome
    session.commit()
    session.refresh(tema)
    return tema

def delete_tema(session: Session, tema_id: int):
    tema = session.get(Tema, tema_id)
    if tema is None:
        return False
    session.delete(tema)
    session.commit()
    return True

def run_crud_demo(session: Session) -> CrudDemoResult:
    base_name = datetime.now().strftime("Tema ORM %Y%m%d%H%M%S")

    created = create_temas(
        session,
        [
            f"{base_name} - 01",
            f"{base_name} - 02",
            f"{base_name} - 03",
        ],
    )

    listed = list_temas(session, page=1, page_size=10)

    updated = update_tema_nome(session, created[0].id, f"{created[0].nome_tema} (ATUALIZADO)")

    deleted_ok = delete_tema(session, created[2].id)

    return {
        "created": created,
        "listed": listed,
        "updated": updated,
        "deleted_ok": deleted_ok,
    }
