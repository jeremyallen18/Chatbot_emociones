from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import obtener_sesion
from app.core.seguridad import crear_token_acceso, hashear_contrasena, verificar_contrasena
from app.models.modelos import Usuario
from app.schemas.esquemas import (
    LoginEntrada, TokenRespuesta, UsuarioCrear, UsuarioRespuesta,
)

enrutador = APIRouter(prefix="/auth", tags=["Autenticación"])


@enrutador.post("/register", response_model=UsuarioRespuesta, status_code=201)
def registrar(datos: UsuarioCrear, db: Session = Depends(obtener_sesion)):
    if db.query(Usuario).filter(Usuario.correo == datos.correo).first():
        raise HTTPException(status_code=400, detail="El correo ya está registrado")
    if db.query(Usuario).filter(Usuario.nombre_usuario == datos.nombre_usuario).first():
        raise HTTPException(status_code=400, detail="El nombre de usuario ya existe")

    usuario = Usuario(
        nombre_usuario=datos.nombre_usuario,
        correo=datos.correo,
        hash_contrasena=hashear_contrasena(datos.contrasena),
    )
    db.add(usuario)
    db.commit()
    db.refresh(usuario)
    return usuario


@enrutador.post("/login", response_model=TokenRespuesta)
def iniciar_sesion(datos: LoginEntrada, db: Session = Depends(obtener_sesion)):
    usuario = db.query(Usuario).filter(Usuario.correo == datos.correo).first()
    if not usuario or not verificar_contrasena(datos.contrasena, usuario.hash_contrasena):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Credenciales inválidas",
        )
    token = crear_token_acceso({"sub": str(usuario.id), "rol": usuario.rol})
    return TokenRespuesta(access_token=token)
