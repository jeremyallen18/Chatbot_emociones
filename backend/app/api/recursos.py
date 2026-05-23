from typing import List, Optional

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.database import obtener_sesion
from app.models.modelos import RecursoAyuda

enrutador = APIRouter(prefix="/resources", tags=["Recursos"])


@enrutador.get("")
def listar(
    pais: Optional[str] = Query(None),
    categoria: Optional[str] = Query(None),
    db: Session = Depends(obtener_sesion),
) -> List[dict]:
    consulta = db.query(RecursoAyuda)
    if pais:
        consulta = consulta.filter(RecursoAyuda.pais == pais)
    if categoria:
        consulta = consulta.filter(RecursoAyuda.categoria == categoria)

    return [
        {
            "id": r.id,
            "titulo": r.titulo,
            "descripcion": r.descripcion,
            "telefono": r.telefono,
            "url": r.url,
            "pais": r.pais,
            "categoria": r.categoria,
        }
        for r in consulta.all()
    ]
