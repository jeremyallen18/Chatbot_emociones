from datetime import datetime

from sqlalchemy import (
    Column, Integer, String, Text, DateTime, ForeignKey, Float, Boolean
)
from sqlalchemy.orm import relationship

from app.core.database import Base


class Usuario(Base):
    __tablename__ = "usuarios"

    id = Column(Integer, primary_key=True, index=True)
    nombre_usuario = Column(String(100), unique=True, nullable=False, index=True)
    correo = Column(String(150), unique=True, nullable=False, index=True)
    hash_contrasena = Column(Text, nullable=False)
    rol = Column(String(20), default="usuario")  # usuario, moderador, admin
    creado_en = Column(DateTime, default=datetime.utcnow)

    chats = relationship("Chat", back_populates="usuario", cascade="all, delete-orphan")
    reportes = relationship("Reporte", back_populates="usuario")


class Chat(Base):
    __tablename__ = "chats"

    id = Column(Integer, primary_key=True, index=True)
    usuario_id = Column(Integer, ForeignKey("usuarios.id"), nullable=False)
    mensaje_usuario = Column(Text, nullable=False)
    respuesta_ia = Column(Text, nullable=False)
    nivel_riesgo = Column(String(20), default="BAJO")  # BAJO, MEDIO, ALTO, CRITICO
    emocion_detectada = Column(String(50))
    puntaje_toxicidad = Column(Float, default=0.0)
    creado_en = Column(DateTime, default=datetime.utcnow)

    usuario = relationship("Usuario", back_populates="chats")


class Emocion(Base):
    __tablename__ = "emociones"

    id = Column(Integer, primary_key=True, index=True)
    usuario_id = Column(Integer, ForeignKey("usuarios.id"), nullable=False)
    emocion = Column(String(50), nullable=False)
    intensidad = Column(Float, default=0.0)
    contexto = Column(Text)
    creado_en = Column(DateTime, default=datetime.utcnow)


class Reporte(Base):
    __tablename__ = "reportes"

    id = Column(Integer, primary_key=True, index=True)
    usuario_id = Column(Integer, ForeignKey("usuarios.id"), nullable=False)
    tipo = Column(String(50), nullable=False)  # acoso, amenaza, odio, etc.
    descripcion = Column(Text)
    estado = Column(String(20), default="abierto")
    creado_en = Column(DateTime, default=datetime.utcnow)

    usuario = relationship("Usuario", back_populates="reportes")


class Alerta(Base):
    __tablename__ = "alertas"

    id = Column(Integer, primary_key=True, index=True)
    usuario_id = Column(Integer, ForeignKey("usuarios.id"), nullable=False)
    nivel = Column(String(20), nullable=False)
    mensaje = Column(Text, nullable=False)
    atendida = Column(Boolean, default=False)
    creado_en = Column(DateTime, default=datetime.utcnow)


class RecursoAyuda(Base):
    __tablename__ = "recursos"

    id = Column(Integer, primary_key=True, index=True)
    titulo = Column(String(200), nullable=False)
    descripcion = Column(Text)
    telefono = Column(String(50))
    url = Column(String(300))
    pais = Column(String(50))
    categoria = Column(String(50))  # suicidio, acoso, ansiedad...
