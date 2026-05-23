from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy.orm import Session

from app.core.database import obtener_sesion
from app.core.seguridad import decodificar_token
from app.models.modelos import Usuario

esquema_oauth = OAuth2PasswordBearer(tokenUrl="/auth/login")


def usuario_actual(
    token: str = Depends(esquema_oauth),
    db: Session = Depends(obtener_sesion),
) -> Usuario:
    credenciales_invalidas = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="No autorizado",
        headers={"WWW-Authenticate": "Bearer"},
    )

    datos = decodificar_token(token)
    if not datos or "sub" not in datos:
        raise credenciales_invalidas

    usuario = db.query(Usuario).filter(Usuario.id == int(datos["sub"])).first()
    if not usuario:
        raise credenciales_invalidas
    return usuario
