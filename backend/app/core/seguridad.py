from datetime import datetime, timedelta, timezone
from typing import Optional

import bcrypt
from jose import JWTError, jwt

from app.core.config import configuracion


def hashear_contrasena(contrasena: str) -> str:
    secret = contrasena.encode("utf-8")[:72]
    return bcrypt.hashpw(secret, bcrypt.gensalt()).decode("utf-8")


def verificar_contrasena(plana: str, hasheada: str) -> bool:
    secret = plana.encode("utf-8")[:72]
    return bcrypt.checkpw(secret, hasheada.encode("utf-8"))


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
