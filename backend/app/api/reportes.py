from typing import List

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.dependencias import usuario_actual
from app.core.database import obtener_sesion
from app.models.modelos import Alerta, Reporte, Usuario
from app.schemas.esquemas import ReporteCrear, ReporteRespuesta

enrutador = APIRouter(prefix="/report", tags=["Reportes"])


@enrutador.post("/create", response_model=ReporteRespuesta, status_code=201)
def crear_reporte(
    datos: ReporteCrear,
    db: Session = Depends(obtener_sesion),
    usuario: Usuario = Depends(usuario_actual),
):
    reporte = Reporte(
        usuario_id=usuario.id,
        tipo=datos.tipo,
        descripcion=datos.descripcion,
    )
    db.add(reporte)
    db.commit()
    db.refresh(reporte)
    return reporte


@enrutador.get("/mine", response_model=List[ReporteRespuesta])
def mis_reportes(
    db: Session = Depends(obtener_sesion),
    usuario: Usuario = Depends(usuario_actual),
):
    return (
        db.query(Reporte)
        .filter(Reporte.usuario_id == usuario.id)
        .order_by(Reporte.id.desc())
        .all()
    )


@enrutador.get("/alerts")
def listar_alertas(
    db: Session = Depends(obtener_sesion),
    usuario: Usuario = Depends(usuario_actual),
):
    # Solo moderadores y administradores pueden ver todas las alertas.
    if usuario.rol not in ("moderador", "admin"):
        return (
            db.query(Alerta)
            .filter(Alerta.usuario_id == usuario.id)
            .order_by(Alerta.id.desc())
            .all()
        )
    return db.query(Alerta).order_by(Alerta.id.desc()).all()
