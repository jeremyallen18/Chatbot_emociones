from typing import List

from fastapi import APIRouter, Depends, Header, HTTPException
from sqlalchemy.orm import Session

from app.api.dependencias import usuario_actual
from app.core.database import obtener_sesion
from app.models.modelos import Alerta, Chat, Emocion, Usuario
from app.schemas.esquemas import MensajeEntrada, MensajeRespuesta
from app.services import analizador_riesgo, openrouter_service
from app.services.openrouter_service import ApiKeyFaltante

enrutador = APIRouter(prefix="/chat", tags=["Chat"])


@enrutador.post("/send", response_model=MensajeRespuesta)
async def enviar_mensaje(
    entrada: MensajeEntrada,
    db: Session = Depends(obtener_sesion),
    usuario: Usuario = Depends(usuario_actual),
    x_openrouter_key: str | None = Header(default=None, alias="X-OpenRouter-Key"),
):
    # Historial corto: últimos 6 intercambios del usuario.
    ultimos = (
        db.query(Chat)
        .filter(Chat.usuario_id == usuario.id)
        .order_by(Chat.id.desc())
        .limit(6)
        .all()
    )
    historial = []
    for c in reversed(ultimos):
        historial.append({"role": "user", "content": c.mensaje_usuario})
        historial.append({"role": "assistant", "content": c.respuesta_ia})

    try:
        respuesta_cruda = await openrouter_service.generar_respuesta_ia(
            historial, entrada.mensaje, api_key=x_openrouter_key
        )
    except ApiKeyFaltante as exc:
        raise HTTPException(status_code=400, detail=str(exc))
    except Exception as exc:
        raise HTTPException(status_code=502, detail=f"Error de IA: {exc}")

    resultado = analizador_riesgo.analizar(entrada.mensaje, respuesta_cruda)

    chat = Chat(
        usuario_id=usuario.id,
        mensaje_usuario=entrada.mensaje,
        respuesta_ia=resultado.respuesta_limpia,
        nivel_riesgo=resultado.nivel,
        emocion_detectada=resultado.emocion,
        puntaje_toxicidad=resultado.toxicidad,
    )
    db.add(chat)

    db.add(Emocion(
        usuario_id=usuario.id,
        emocion=resultado.emocion,
        intensidad=resultado.toxicidad,
        contexto=entrada.mensaje[:300],
    ))

    if resultado.nivel in ("ALTO", "CRITICO"):
        db.add(Alerta(
            usuario_id=usuario.id,
            nivel=resultado.nivel,
            mensaje=f"Riesgo detectado en conversación: {entrada.mensaje[:200]}",
        ))

    db.commit()
    db.refresh(chat)
    return chat


@enrutador.get("/history", response_model=List[MensajeRespuesta])
def historial(
    db: Session = Depends(obtener_sesion),
    usuario: Usuario = Depends(usuario_actual),
):
    return (
        db.query(Chat)
        .filter(Chat.usuario_id == usuario.id)
        .order_by(Chat.id.asc())
        .all()
    )
