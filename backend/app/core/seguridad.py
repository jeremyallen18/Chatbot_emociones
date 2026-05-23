from datetime import datetime, timedelta, timezone
from typing import Optional

from jose import JWTError, jwt
from passlib.context import CryptContext

from app.core.config import configuracion

contexto_pwd = CryptContext(schemes=["bcrypt"], deprecated="auto")


def hashear_contrasena(contrasena: str) -> str:
    return contexto_pwd.hash(contrasena)


def verificar_contrasena(plana: str, hasheada: str) -> bool:
    return contexto_pwd.verify(plana, hasheada)


def crear_token_acceso(datos: dict, expira_en: Optional[timedelta] = None) -> str:
    a_codificar = datos.copy()
    expira = datetime.now(timezone.utc) + (
        expira_en or timedelta(minutes=configuracion.ACCESS_TOKEN_EXPIRE_MINUTES)
    )
    a_codificar.update({"exp": expira})
    return jwt.encode(a_codificar, configuracion.SECRET_KEY, algorithm=configuracion.ALGORITHM)


def decodificar_token(token: str) -> Optional[dict]:
    try:
        return jwt.decode(token, configuracion.SECRET_KEY, algorithms=[configuracion.ALGORITHM])
    except JWTError:
        return None
