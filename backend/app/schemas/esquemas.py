from datetime import datetime
from typing import Optional

from pydantic import BaseModel, EmailStr, Field


# ---- Usuarios ----
class UsuarioCrear(BaseModel):
    nombre_usuario: str = Field(min_length=3, max_length=100)
    correo: EmailStr
    contrasena: str = Field(min_length=6)


class UsuarioRespuesta(BaseModel):
    id: int
    nombre_usuario: str
    correo: EmailStr
    rol: str
    creado_en: datetime

    class Config:
        from_attributes = True


class LoginEntrada(BaseModel):
    correo: EmailStr
    contrasena: str


class TokenRespuesta(BaseModel):
    access_token: str
    token_type: str = "bearer"


# ---- Chat ----
class MensajeEntrada(BaseModel):
    mensaje: str = Field(min_length=1, max_length=2000)


class MensajeRespuesta(BaseModel):
    id: int
    mensaje_usuario: str
    respuesta_ia: str
    nivel_riesgo: str
    emocion_detectada: Optional[str] = None
    puntaje_toxicidad: float
    creado_en: datetime

    class Config:
        from_attributes = True


# ---- Reportes ----
class ReporteCrear(BaseModel):
    tipo: str
    descripcion: Optional[str] = None


class ReporteRespuesta(BaseModel):
    id: int
    tipo: str
    descripcion: Optional[str]
    estado: str
    creado_en: datetime

    class Config:
        from_attributes = True
