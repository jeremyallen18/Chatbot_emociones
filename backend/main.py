"""Punto de entrada del servidor SafeMind AI.

Ejecutar desde la carpeta `backend/` con:

    python main.py

Muestra en consola las direcciones IP locales para que puedas
configurarlas en la app Flutter (pantalla de Configuración).
"""

import socket

import uvicorn

from app.core.config import configuracion


HOST = "0.0.0.0"
PUERTO = 8000


def obtener_ips_locales() -> list[str]:
    """Devuelve todas las direcciones IPv4 del equipo (sin loopback)."""
    ips: list[str] = []

    # 1) Método principal: conexión UDP ficticia hacia un host externo.
    #    Devuelve la IP de la interfaz que usaría el sistema operativo.
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.connect(("8.8.8.8", 80))
            ips.append(s.getsockname()[0])
    except OSError:
        pass

    # 2) Método secundario: todas las IPv4 asociadas al hostname.
    try:
        nombre = socket.gethostname()
        for info in socket.getaddrinfo(nombre, None, socket.AF_INET):
            ip = info[4][0]
            if ip and not ip.startswith("127.") and ip not in ips:
                ips.append(ip)
    except socket.gaierror:
        pass

    return ips


def imprimir_banner() -> None:
    ips = obtener_ips_locales()
    barra = "=" * 64
    print(f"\n{barra}")
    print(f"  {configuracion.APP_NAME}  ·  servidor iniciado")
    print(f"  Entorno: {configuracion.APP_ENV}")
    print(barra)
    print(f"  Local:         http://127.0.0.1:{PUERTO}")
    print(f"  Documentación: http://127.0.0.1:{PUERTO}/docs")
    if ips:
        print("\n  Accesible en red local desde otros dispositivos:")
        for ip in ips:
            print(f"     ► http://{ip}:{PUERTO}")
        print("\n  En la app Flutter → ⚙ Configuración:")
        print(f"     Host:   {ips[0]}")
        print(f"     Puerto: {PUERTO}")
        print("     HTTPS:  desactivado")
    else:
        print("\n  (No se detectaron interfaces de red locales)")
    print(f"{barra}\n")


if __name__ == "__main__":
    imprimir_banner()
    uvicorn.run(
        "app.main:app",
        host=HOST,
        port=PUERTO,
        reload=True,
    )
