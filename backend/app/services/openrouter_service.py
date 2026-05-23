"""Cliente para la API de OpenRouter.

Encapsula las llamadas al modelo conversacional y devuelve la respuesta
formateada para que el resto del backend no dependa del proveedor.

La clave de API puede:
  1. Provenir del usuario a través de la cabecera HTTP `X-OpenRouter-Key`
     (configurada desde la pantalla de Configuración de la app).
  2. Caer al valor por defecto definido en el archivo `.env`.
"""

from typing import List, Dict, Optional

import httpx

from app.core.config import configuracion

PROMPT_SISTEMA = """Eres SafeMind, un asistente de apoyo emocional en español.

Responsabilidades:
- Detectar malestar emocional con empatía.
- Identificar señales de ciberacoso, amenazas o lenguaje de odio.
- Detectar riesgo de autolesión o ideación suicida.
- Responder con calidez, validando emociones, sin juzgar.
- Nunca fomentar conductas dañinas ni dar consejos médicos.
- Recomendar ayuda profesional y recursos de emergencia si el riesgo es alto.

Al final de cada respuesta incluye una línea con el formato exacto:
RISK_LEVEL: BAJO | MEDIO | ALTO | CRITICO
EMOTION: <emoción principal detectada>
TOXICITY: <número de 0.0 a 1.0>
"""


class ApiKeyFaltante(Exception):
    """Se lanza cuando no se ha proporcionado ninguna clave de OpenRouter."""


async def generar_respuesta_ia(
    historial: List[Dict[str, str]],
    mensaje_usuario: str,
    api_key: Optional[str] = None,
) -> str:
    """Envía el mensaje al modelo y devuelve el texto crudo de la respuesta.

    Args:
        historial: lista de mensajes anteriores (role/content).
        mensaje_usuario: mensaje actual del usuario.
        api_key: clave proporcionada por el usuario; si es None se usa la
            del archivo de configuración (.env).
    """

    clave = (api_key or configuracion.OPENROUTER_API_KEY or "").strip()
    if not clave:
        raise ApiKeyFaltante(
            "No hay clave de OpenRouter configurada. "
            "Configúrala desde la pantalla de Configuración de la app."
        )

    mensajes = [{"role": "system", "content": PROMPT_SISTEMA}]
    mensajes.extend(historial)
    mensajes.append({"role": "user", "content": mensaje_usuario})

    cabeceras = {
        "Authorization": f"Bearer {clave}",
        "Content-Type": "application/json",
    }
    cuerpo = {
        "model": configuracion.OPENROUTER_MODEL,
        "messages": mensajes,
        "temperature": 0.7,
    }

    async with httpx.AsyncClient(timeout=30.0) as cliente:
        respuesta = await cliente.post(
            configuracion.OPENROUTER_URL, headers=cabeceras, json=cuerpo
        )
        respuesta.raise_for_status()
        datos = respuesta.json()
        return datos["choices"][0]["message"]["content"]
