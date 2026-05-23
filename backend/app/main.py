# Si se ejecuta este archivo directamente (python app/main.py),
# añadimos la carpeta "backend/" al sys.path para que el paquete "app"
# se pueda importar correctamente.
import sys
from pathlib import Path

_DIR_BACKEND = Path(__file__).resolve().parent.parent
if str(_DIR_BACKEND) not in sys.path:
    sys.path.insert(0, str(_DIR_BACKEND))

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api import auth, chat, recursos, reportes
from app.core.config import configuracion
from app.core.database import Base, motor

# Crear tablas si no existen (en producción se recomienda migraciones).
Base.metadata.create_all(bind=motor)

app = FastAPI(
    title=configuracion.APP_NAME,
    description="API de apoyo emocional y prevención del ciberacoso.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    # Permitir explícitamente la cabecera personalizada con la API key.
    allow_headers=["*", "X-OpenRouter-Key", "Authorization", "Content-Type"],
    expose_headers=["*"],
)

app.include_router(auth.enrutador)
app.include_router(chat.enrutador)
app.include_router(reportes.enrutador)
app.include_router(recursos.enrutador)


@app.get("/", tags=["Salud"])
def raiz():
    return {
        "aplicacion": configuracion.APP_NAME,
        "entorno": configuracion.APP_ENV,
        "mensaje": "SafeMind AI funcionando correctamente.",
    }


@app.get("/health", tags=["Salud"])
def salud():
    return {"estado": "ok"}


def _obtener_ips_locales() -> list[str]:
    """Devuelve todas las direcciones IPv4 del equipo (excluye loopback)."""
    import socket

    ips: list[str] = []
    try:
        nombre_host = socket.gethostname()
        for info in socket.getaddrinfo(nombre_host, None, socket.AF_INET):
            ip = info[4][0]
            if ip and not ip.startswith("127.") and ip not in ips:
                ips.append(ip)
    except socket.gaierror:
        pass

    # Método alternativo (más fiable en algunas redes): conexión UDP "ficticia".
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.connect(("8.8.8.8", 80))
            ip = s.getsockname()[0]
            if ip not in ips:
                ips.insert(0, ip)
    except OSError:
        pass

    return ips


def _imprimir_banner(puerto: int) -> None:
    ips = _obtener_ips_locales()
    barra = "=" * 60
    print(f"\n{barra}")
    print(f"  {configuracion.APP_NAME}  ·  servidor iniciado")
    print(barra)
    print(f"  Local:        http://127.0.0.1:{puerto}")
    if ips:
        print("  Red local:")
        for ip in ips:
            print(f"     http://{ip}:{puerto}")
        print()
        print("  Usa una de las IPs anteriores en la app Flutter:")
        print(f"     Configuración → Host: {ips[0]} · Puerto: {puerto}")
    else:
        print("  (No se detectaron interfaces de red locales)")
    print(f"  Docs:         http://127.0.0.1:{puerto}/docs")
    print(f"{barra}\n")


if __name__ == "__main__":
    import uvicorn

    HOST = "0.0.0.0"
    PUERTO = 8000

    _imprimir_banner(PUERTO)

    uvicorn.run(
        "app.main:app",
        host=HOST,
        port=PUERTO,
        reload=True,
    )
